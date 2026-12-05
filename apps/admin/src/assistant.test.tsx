import { cleanup, render, screen, within } from "@testing-library/react";
import userEvent from "@testing-library/user-event";
import { afterEach, expect, it, vi } from "vitest";
import { AssistantText } from "./AssistantText";
import { clearAssistantHistory, WebsiteAssistant } from "./WorkspaceTools";

afterEach(() => {
  cleanup();
  localStorage.clear();
});

it("formats agent answers and turns ticket IDs into links", async () => {
  const openTicket = vi.fn();
  const { container } = render(
    <AssistantText
      openTicket={openTicket}
      text={[
        "Handle these first:",
        "",
        "1. **ANV-b378529e-44ec** (Critical, reviewed)",
        "   - **Summary:** Fake VP video asked for MFA codes.",
        "2. ANV-ebff9ff9-e660 (High)",
        "",
        "<img src=x onerror=alert(1)> stays text.",
      ].join("\n")}
    />,
  );
  const list = container.querySelector("ol")!;
  expect(list.children).toHaveLength(2);
  expect(
    within(list.children[0] as HTMLElement).getByText("Summary:").tagName,
  ).toBe("STRONG");
  expect(container.querySelector("img")).toBeNull();
  expect(screen.getByText(/stays text/)).toBeTruthy();
  await userEvent.click(screen.getByTitle("ANV-b378529e-44ec"));
  expect(openTicket).toHaveBeenCalledWith("ANV-b378529e-44ec");
});

it("keeps chats, starts new ones, reopens and deletes them", async () => {
  const user = userEvent.setup();
  const ask = vi.fn(async (message: string, _history: unknown[]) => ({
    text: `Answer to ${message}`,
    source: "security_desk",
  }));
  const view = render(<WebsiteAssistant ask={ask} openTicket={() => {}} />);
  await user.click(
    screen.getByRole("button", { name: "Security Desk assistant" }),
  );
  await user.click(
    screen.getByRole("button", { name: "What should I handle first?" }),
  );
  expect(
    await screen.findByText("Answer to What should I handle first?"),
  ).toBeTruthy();
  expect(
    screen.getByText("Security Desk agent · Gemini Enterprise Agent Platform"),
  ).toBeTruthy();

  await user.click(screen.getByRole("button", { name: "New chat" }));
  await user.type(screen.getByRole("textbox"), "Second question");
  await user.click(screen.getByRole("button", { name: "Send question" }));
  expect(await screen.findByText("Answer to Second question")).toBeTruthy();
  // A new chat starts without the earlier chat's turns.
  expect(ask.mock.calls[1][1]).toEqual([]);

  // Chats survive closing the page.
  view.unmount();
  render(<WebsiteAssistant ask={ask} openTicket={() => {}} />);
  await user.click(
    screen.getByRole("button", { name: "Security Desk assistant" }),
  );
  await user.click(screen.getByRole("button", { name: "Chat history" }));
  const history = screen.getByRole("heading", {
    name: "Chat history",
  }).parentElement!;
  expect(within(history).getAllByRole("listitem")).toHaveLength(2);
  await user.click(within(history).getByText("What should I handle first?"));
  expect(
    screen.getByText("Answer to What should I handle first?"),
  ).toBeTruthy();

  // Continuing an old chat sends its turns as history.
  await user.type(screen.getByRole("textbox"), "And then?");
  await user.click(screen.getByRole("button", { name: "Send question" }));
  await screen.findByText("Answer to And then?");
  expect(ask.mock.calls[2][1]).toEqual([
    { role: "user", text: "What should I handle first?" },
    { role: "assistant", text: "Answer to What should I handle first?" },
  ]);

  await user.click(screen.getByRole("button", { name: "Chat history" }));
  await user.click(
    screen.getByRole("button", { name: "Delete chat: Second question" }),
  );
  const remaining = screen.getByRole("heading", {
    name: "Chat history",
  }).parentElement!;
  expect(within(remaining).getAllByRole("listitem")).toHaveLength(1);

  clearAssistantHistory();
  expect(localStorage.getItem("anuvach.assistant.chats.v1")).toBeNull();
});

it("talks to the Security Desk by voice and keeps the spoken turns", async () => {
  const user = userEvent.setup();
  const track = { stop: vi.fn() };
  vi.stubGlobal("navigator", {
    ...navigator,
    mediaDevices: {
      getUserMedia: vi.fn(async () => ({ getTracks: () => [track] })),
    },
  });
  const node = () => ({ connect: vi.fn(), disconnect: vi.fn() });
  vi.stubGlobal(
    "AudioContext",
    class {
      sampleRate = 48000;
      currentTime = 0;
      destination = {};
      createMediaStreamSource = node;
      createScriptProcessor = node;
      close = vi.fn(async () => {});
    },
  );
  let polls = 0;
  const transport = {
    start: vi.fn(async () => "voice-1"),
    poll: vi.fn(async () =>
      polls++ === 0
        ? [
            {
              type: "transcript",
              role: "admin",
              text: "Anything ",
              partial: true,
            },
            {
              type: "transcript",
              role: "admin",
              text: "critical?",
              partial: true,
            },
            {
              type: "transcript",
              role: "agent",
              text: "Yes, ANV-b378529e-44ec is critical.",
              partial: false,
            },
            { type: "state", state: "listening" },
          ]
        : [],
    ),
    stop: vi.fn(async () => {}),
  };
  render(
    <WebsiteAssistant ask={vi.fn()} openTicket={() => {}} voice={transport} />,
  );
  await user.click(
    screen.getByRole("button", { name: "Security Desk assistant" }),
  );
  await user.click(
    screen.getByRole("button", { name: "Talk to the Security Desk" }),
  );
  expect(transport.start).toHaveBeenCalledWith("en");
  expect(await screen.findByText("Anything critical?")).toBeTruthy();
  expect(await screen.findByTitle("ANV-b378529e-44ec")).toBeTruthy();
  expect(
    screen.getByText("Security Desk voice · Gemini 3.8 Live"),
  ).toBeTruthy();

  await user.click(screen.getByRole("button", { name: "Stop talking" }));
  expect(transport.stop).toHaveBeenCalledWith("voice-1");
  expect(track.stop).toHaveBeenCalled();
  const saved = JSON.parse(localStorage.getItem("anuvach.assistant.chats.v1")!);
  expect(saved[0].title).toBe("Anything critical?");
  vi.unstubAllGlobals();
});

it("explains a blocked microphone", async () => {
  const user = userEvent.setup();
  vi.stubGlobal("navigator", {
    ...navigator,
    mediaDevices: {
      getUserMedia: vi.fn(async () => {
        throw new Error("denied");
      }),
    },
  });
  const transport = { start: vi.fn(), poll: vi.fn(), stop: vi.fn() };
  render(
    <WebsiteAssistant ask={vi.fn()} openTicket={() => {}} voice={transport} />,
  );
  await user.click(
    screen.getByRole("button", { name: "Security Desk assistant" }),
  );
  await user.click(
    screen.getByRole("button", { name: "Talk to the Security Desk" }),
  );
  expect(await screen.findByRole("alert")).toHaveProperty(
    "textContent",
    "Microphone access is blocked. Allow it in your browser to talk.",
  );
  expect(transport.start).not.toHaveBeenCalled();
  vi.unstubAllGlobals();
});

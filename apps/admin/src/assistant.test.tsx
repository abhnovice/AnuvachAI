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

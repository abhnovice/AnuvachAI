import { afterEach, beforeAll, expect, it, vi } from "vitest";
import { cleanup, render, screen, waitFor } from "@testing-library/react";
import userEvent from "@testing-library/user-event";
import { KnowledgeBase } from "./KnowledgeBase";

beforeAll(() => {
  // jsdom does not implement modal dialogs.
  HTMLDialogElement.prototype.showModal = function () {
    this.open = true;
  };
  HTMLDialogElement.prototype.close = function () {
    this.open = false;
  };
});
afterEach(cleanup);

const item = {
  id: "acceptable-use",
  title: "acceptable-use.md",
  source_type: "external_template",
  issuer: "Inblade",
  source_url: null,
  applicability: "Reference only",
  status: "active",
  added_on: "2026-12-01",
  passages: 2,
  indexed: 2,
  searchable: true,
};
const faq = { ...item, id: "faq", title: "faq.pdf", issuer: "CERT-In", source_type: "public" };

function setup(fail = false) {
  const calls: [string, string, unknown][] = [];
  const request = vi.fn(
    async (path: string, method = "GET", body?: unknown) => {
      if (method !== "GET") calls.push([method, path, body]);
      if (fail && method === "PATCH") throw new Error("Not accepted.");
      if (method === "PATCH") {
        const { active } = body as { active: boolean };
        return { ...item, status: active ? "active" : "inactive", searchable: active };
      }
      if (path.endsWith("/index")) return { embedded: 1, failed: 0 };
      if (path.endsWith("/acceptable-use"))
        return { ...item, sections: [{ id: "1", heading: "Accounts", text: "Never share." }] };
      return { documents: [item, faq] };
    },
  );
  render(<KnowledgeBase request={request as never} />);
  return { calls, user: userEvent.setup() };
}
const acceptableSwitch = () =>
  screen.findByRole("switch", { name: /acceptable-use/ });

it("opens a document and switches it off and on", async () => {
  const { calls, user } = setup();
  await user.click(await screen.findByRole("button", { name: "Preview: acceptable-use.md" }));
  expect(await screen.findByText("Never share.")).toBeTruthy();
  await user.click(screen.getByRole("button", { name: "Close document" }));
  expect(screen.queryByText("Never share.")).toBeNull();
  const toggle = await acceptableSwitch();
  for (const active of [false, true]) {
    await user.click(toggle);
    await waitFor(() =>
      expect(toggle.getAttribute("aria-checked")).toBe(String(active)),
    );
    expect(calls.at(-1)).toEqual(["PATCH", "/admin/knowledge/acceptable-use", { active }]);
  }
});

it("keeps the switch where it was when the server refuses", async () => {
  const { user } = setup(true);
  const toggle = await acceptableSwitch();
  await user.click(toggle);
  expect((await screen.findByRole("alert")).textContent).toContain("Not accepted.");
  expect(toggle.getAttribute("aria-checked")).toBe("true");
});

it("searches and filters", async () => {
  const { user } = setup();
  await acceptableSwitch();
  const names = () =>
    screen.queryAllByRole("switch").map((node) => node.getAttribute("aria-label"));
  await user.type(screen.getByRole("searchbox"), "cert");
  expect(names()).toEqual(["Use in answers: faq.pdf"]);
  await user.selectOptions(screen.getByLabelText("Type"), "company_policy");
  expect(screen.getByText("No documents match.")).toBeTruthy();
  await user.click(screen.getByRole("button", { name: "Clear filters" }));
  expect(names()).toHaveLength(2);
  await user.selectOptions(screen.getByLabelText("Use in answers"), "off");
  expect(names()).toHaveLength(0);
});

it("adds an approved company policy from the form, then indexes it", async () => {
  const { calls, user } = setup();
  await acceptableSwitch();
  await user.click(screen.getByRole("button", { name: "Add document" }));
  const submit = screen.getAllByRole<HTMLButtonElement>("button", { name: "Add document" }).at(-1)!;
  const choose = screen.getByLabelText("Choose file");
  await user.upload(choose, new File(["x"], "FAQ.pdf"));
  expect(screen.getByRole("alert").textContent).toContain("already exists");
  await user.upload(choose, new File(["Text"], "it.md"));
  expect(screen.queryByRole("alert")).toBeNull();
  await user.selectOptions(screen.getByLabelText("Issued by"), "other");
  expect(submit.disabled).toBe(true);
  await user.type(screen.getByRole("textbox", { name: "Other issuer" }), "IT");
  expect(submit.disabled).toBe(true);
  await user.click(screen.getByRole("checkbox"));
  await user.click(submit);
  await screen.findByText("The document is ready for employee questions.");
  expect(screen.queryByRole("dialog")).toBeNull();
  expect(calls).toEqual([
    [
      "POST",
      "/admin/knowledge",
      { filename: "it.md", kind: "company_policy", issuer: "IT", data: "VGV4dA==" },
    ],
    ["POST", "/admin/knowledge/index", {}],
  ]);
});

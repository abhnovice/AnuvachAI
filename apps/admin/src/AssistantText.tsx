import type { ReactNode } from "react";

// Renders the small Markdown subset the agents write: paragraphs, headings, bullet and
// numbered lists (one level of nesting), **bold**, `code`, and ticket IDs as buttons.
// It builds React elements, never HTML, so agent text cannot inject markup.

const INLINE = /(\*\*[^*\n]+\*\*|`[^`\n]+`|\bANV-[A-Za-z0-9-]{4,60}\b)/g;

function inline(text: string, openTicket?: (id: string) => void): ReactNode[] {
  return text.split(INLINE).map((part, index) => {
    if (part.startsWith("**") && part.endsWith("**") && part.length > 4)
      return (
        <strong key={index}>{inline(part.slice(2, -2), openTicket)}</strong>
      );
    if (part.startsWith("`") && part.endsWith("`") && part.length > 2)
      return <code key={index}>{part.slice(1, -1)}</code>;
    if (/^ANV-[A-Za-z0-9-]{4,60}$/.test(part) && openTicket)
      return (
        <button
          key={index}
          type="button"
          className="assistant-ticket"
          title={part}
          onClick={() => openTicket(part)}
        >
          {part.length > 16 ? `${part.slice(0, 12)}…` : part}
        </button>
      );
    return part;
  });
}

type Item = { text: string; children: string[] };
type Block =
  | { kind: "p"; text: string }
  | { kind: "h"; text: string }
  | { kind: "ul" | "ol"; items: Item[] };

const BULLET = /^(\s*)(?:[-*•]|(\d+)[.)])\s+(.*)$/;

function blocks(source: string): Block[] {
  const result: Block[] = [];
  let paragraph: string[] = [];
  const flush = () => {
    if (paragraph.length) result.push({ kind: "p", text: paragraph.join(" ") });
    paragraph = [];
  };
  for (const raw of source.replace(/\r/g, "").split("\n")) {
    const line = raw.trimEnd();
    if (!line.trim()) {
      flush();
      continue;
    }
    const heading = /^#{1,4}\s+(.*)$/.exec(line.trim());
    if (heading) {
      flush();
      result.push({ kind: "h", text: heading[1] });
      continue;
    }
    const bullet = BULLET.exec(line);
    const last = result.at(-1);
    if (bullet) {
      flush();
      const [, indent, number, text] = bullet;
      const list =
        last && (last.kind === "ul" || last.kind === "ol") ? last : null;
      if (indent.length >= 2 && list?.items.length) {
        list.items.at(-1)!.children.push(text);
      } else if (list && list.kind === (number ? "ol" : "ul")) {
        list.items.push({ text, children: [] });
      } else {
        result.push({
          kind: number ? "ol" : "ul",
          items: [{ text, children: [] }],
        });
      }
      continue;
    }
    // A wrapped line under a list item continues that item.
    if (
      !paragraph.length &&
      last &&
      (last.kind === "ul" || last.kind === "ol") &&
      /^\s/.test(raw)
    ) {
      const item = last.items.at(-1)!;
      if (item.children.length)
        item.children[item.children.length - 1] += " " + line.trim();
      else item.text += " " + line.trim();
      continue;
    }
    paragraph.push(line.trim());
  }
  flush();
  return result;
}

export function AssistantText({
  text,
  openTicket,
}: {
  text: string;
  openTicket?: (id: string) => void;
}) {
  return (
    <div className="assistant-rich" dir="auto">
      {blocks(text).map((block, index) => {
        if (block.kind === "p")
          return <p key={index}>{inline(block.text, openTicket)}</p>;
        if (block.kind === "h")
          return <h3 key={index}>{inline(block.text, openTicket)}</h3>;
        const List = block.kind;
        return (
          <List key={index}>
            {block.items.map((item, position) => (
              <li key={position}>
                {inline(item.text, openTicket)}
                {item.children.length > 0 && (
                  <ul>
                    {item.children.map((child, childIndex) => (
                      <li key={childIndex}>{inline(child, openTicket)}</li>
                    ))}
                  </ul>
                )}
              </li>
            ))}
          </List>
        );
      })}
    </div>
  );
}

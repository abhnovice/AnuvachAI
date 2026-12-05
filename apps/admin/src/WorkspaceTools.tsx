import { useEffect, useRef, useState, type FormEvent } from "react";
import { AssistantText } from "./AssistantText";
import { useDeskVoice, type VoiceTransport } from "./deskVoice";
import { Icon } from "./Icon";
import { useLocalization } from "./localization";

type Notice = { id: string; summary: string; createdAt: string };
type Turn = { role: "user" | "assistant"; text: string };
// Which agent answered: the Security Desk agent or the workspace fallback.
type Answer = { text: string; source?: string };

export function IncidentNotifications({
  load,
  openReport,
}: {
  load: () => Promise<Notice[]>;
  openReport: (id: string) => void;
}) {
  const { t } = useLocalization();
  const [notices, setNotices] = useState<Notice[]>([]);
  const [open, setOpen] = useState(false);
  const [failed, setFailed] = useState(false);
  const [seen, setSeen] = useState(() => {
    try {
      return localStorage.getItem("anuvach-notice-seen") ?? "";
    } catch {
      return "";
    }
  });
  const anchor = useRef<HTMLDivElement>(null);
  const trigger = useRef<HTMLButtonElement>(null);

  useEffect(() => {
    let active = true;
    let pending = false;
    const refresh = async () => {
      if (pending || document.visibilityState === "hidden") return;
      pending = true;
      try {
        const next = await load();
        if (active) {
          setNotices(next);
          setFailed(false);
        }
      } catch {
        if (active) setFailed(true);
      } finally {
        pending = false;
      }
    };
    void refresh();
    const timer = window.setInterval(refresh, 30000);
    document.addEventListener("visibilitychange", refresh);
    return () => {
      active = false;
      window.clearInterval(timer);
      document.removeEventListener("visibilitychange", refresh);
    };
  }, [load]);

  useEffect(() => {
    if (!open) return;
    const outside = (event: PointerEvent) => {
      if (
        event.target instanceof Node &&
        !anchor.current?.contains(event.target)
      )
        setOpen(false);
    };
    const escape = (event: KeyboardEvent) => {
      if (event.key !== "Escape") return;
      setOpen(false);
      trigger.current?.focus();
    };
    document.addEventListener("pointerdown", outside);
    document.addEventListener("keydown", escape);
    return () => {
      document.removeEventListener("pointerdown", outside);
      document.removeEventListener("keydown", escape);
    };
  }, [open]);

  const unread = notices.filter(({ createdAt }) => createdAt > seen).length;
  if (!failed && unread === 0 && !open) return null;
  return (
    <div ref={anchor} className="incident-notifications">
      <button
        ref={trigger}
        type="button"
        className="workspace-icon-button"
        aria-label={
          unread ? `${t("notifications")} (${unread})` : t("notifications")
        }
        aria-expanded={open}
        aria-controls="incident-notices"
        onClick={() => {
          if (!open && notices[0]) {
            const latest = notices[0].createdAt;
            setSeen(latest);
            try {
              localStorage.setItem("anuvach-notice-seen", latest);
            } catch {
              // Keep read state for this session when storage is unavailable.
            }
          }
          setOpen(!open);
        }}
      >
        <Icon name="bell" size={20} />
        {unread > 0 && (
          <span className="notification-count" aria-hidden>
            {unread}
          </span>
        )}
      </button>
      {open && (
        <section
          id="incident-notices"
          className="workspace-popover"
          aria-label={t("notifications")}
        >
          <h2>{t("recentIncidents")}</h2>
          {notices.map((notice) => (
            <button
              key={notice.id}
              className="incident-notice"
              onClick={() => {
                setOpen(false);
                openReport(notice.id);
              }}
            >
              <span className="incident-excerpt">{notice.summary}</span>
              <small>{notice.id}</small>
              <time dateTime={notice.createdAt}>
                {new Date(notice.createdAt).toLocaleString()}
              </time>
            </button>
          ))}
          {notices.length === 0 && (
            <p>{t(failed ? "noticesUnavailable" : "noNotices")}</p>
          )}
        </section>
      )}
    </div>
  );
}

type ChatTurn = Turn & { source?: string };
type Chat = { id: string; title: string; updatedAt: string; turns: ChatTurn[] };

// Chats stay in this browser only and are removed on sign-out.
const CHATS_KEY = "anuvach.assistant.chats.v1";
const MAX_CHATS = 20;
const MAX_TURNS = 40;

function loadChats(): Chat[] {
  try {
    const parsed: unknown = JSON.parse(localStorage.getItem(CHATS_KEY) ?? "[]");
    return Array.isArray(parsed)
      ? parsed.filter(
          (chat): chat is Chat =>
            typeof chat?.id === "string" &&
            typeof chat?.title === "string" &&
            Array.isArray(chat?.turns),
        )
      : [];
  } catch {
    return [];
  }
}

function saveChats(chats: Chat[]) {
  try {
    localStorage.setItem(CHATS_KEY, JSON.stringify(chats.slice(0, MAX_CHATS)));
  } catch {
    /* storage full or blocked: chats last for this visit only */
  }
}

export function clearAssistantHistory() {
  try {
    localStorage.removeItem(CHATS_KEY);
  } catch {
    /* nothing stored */
  }
}

const SUGGESTIONS = [
  "assistantSuggestFirst",
  "assistantSuggestTrends",
  "assistantSuggestLaptop",
] as const;

export function WebsiteAssistant({
  ask,
  openTicket,
  voice: transport,
}: {
  ask: (message: string, history: Turn[]) => Promise<Answer>;
  openTicket: (id: string) => void;
  voice?: VoiceTransport;
}) {
  const { t, locale } = useLocalization();
  const [open, setOpen] = useState(false);
  const [view, setView] = useState<"chat" | "history">("chat");
  const [chats, setChats] = useState<Chat[]>(loadChats);
  const [activeId, setActiveId] = useState<string | null>(null);
  const [text, setText] = useState("");
  const [pending, setPending] = useState(false);
  const [failed, setFailed] = useState(false);
  const input = useRef<HTMLInputElement>(null);
  const trigger = useRef<HTMLButtonElement>(null);
  const transcript = useRef<HTMLDivElement>(null);
  const active = chats.find((chat) => chat.id === activeId) ?? null;
  const turns = active?.turns ?? [];
  // Voice turns arrive from an async loop, so they read the open chat from a ref.
  const current = useRef<string | null>(null);
  current.current = active ? active.id : null;
  const voice = useDeskVoice({
    transport,
    language: locale,
    onTurn: (role, spoken) => {
      const id = ensureChat(spoken);
      addTurn(id, {
        role,
        text: spoken,
        ...(role === "assistant" ? { source: "security_desk_voice" } : {}),
      });
    },
  });

  useEffect(() => {
    if (open && view === "chat") input.current?.focus();
  }, [open, view, activeId]);
  useEffect(() => {
    const node = transcript.current;
    if (node) node.scrollTop = node.scrollHeight;
  }, [turns.length, pending, open, view, voice.caption]);

  function update(next: (current: Chat[]) => Chat[]) {
    setChats((current) => {
      const result = next(current);
      saveChats(result);
      return result;
    });
  }

  function addTurn(id: string, turn: ChatTurn) {
    update((current) => {
      const chat = current.find((item) => item.id === id);
      if (!chat) return current;
      const changed = {
        ...chat,
        updatedAt: new Date().toISOString(),
        turns: [...chat.turns, turn].slice(-MAX_TURNS),
      };
      return [changed, ...current.filter((item) => item.id !== id)];
    });
  }

  function ensureChat(firstMessage: string) {
    if (current.current) return current.current;
    const id = `chat-${Date.now().toString(36)}-${Math.random().toString(36).slice(2, 7)}`;
    const chat: Chat = {
      id,
      title:
        firstMessage.length > 60
          ? `${firstMessage.slice(0, 57)}…`
          : firstMessage,
      updatedAt: new Date().toISOString(),
      turns: [],
    };
    update((current) => [chat, ...current]);
    current.current = id;
    setActiveId(id);
    return id;
  }

  async function submit(message: string) {
    message = message.trim();
    if (!message || pending) return;
    const history = turns.slice(-6).map(({ role, text }) => ({ role, text }));
    const id = ensureChat(message);
    setText("");
    addTurn(id, { role: "user", text: message });
    setPending(true);
    setFailed(false);
    try {
      const reply = await ask(message, history);
      addTurn(id, {
        role: "assistant",
        text: reply.text,
        source: reply.source,
      });
    } catch {
      setFailed(true);
    } finally {
      setPending(false);
    }
  }

  function startNew() {
    voice.stop();
    current.current = null;
    setActiveId(null);
    setFailed(false);
    setView("chat");
  }

  function close() {
    voice.stop();
    setOpen(false);
    requestAnimationFrame(() => trigger.current?.focus());
  }

  const when = (iso: string) =>
    new Date(iso).toLocaleString(locale, {
      day: "numeric",
      month: "short",
      hour: "numeric",
      minute: "2-digit",
    });

  return (
    <div className="workspace-assistant">
      {open && (
        <section
          id="website-assistant"
          className="workspace-popover assistant-window"
          aria-label={t("websiteAssistant")}
          onKeyDown={(event) => {
            if (event.key === "Escape") close();
          }}
        >
          <header className="assistant-header">
            <span className="assistant-avatar" aria-hidden="true">
              <Icon name="shield" size={18} />
            </span>
            <div className="assistant-heading">
              <h2>{t("websiteAssistant")}</h2>
              <p>{t("assistantPlatform")}</p>
            </div>
            <button
              className="workspace-icon-button"
              onClick={() => setView(view === "history" ? "chat" : "history")}
              aria-label={t("chatHistory")}
              aria-pressed={view === "history"}
              title={t("chatHistory")}
            >
              <Icon name="clock" size={18} />
            </button>
            <button
              className="workspace-icon-button"
              onClick={startNew}
              aria-label={t("newChat")}
              title={t("newChat")}
            >
              <Icon name="plus" size={18} />
            </button>
            <button
              className="workspace-icon-button"
              onClick={close}
              aria-label={t("closeAssistant")}
              title={t("closeAssistant")}
            >
              <Icon name="close" size={18} />
            </button>
          </header>

          {view === "history" ? (
            <div className="assistant-history">
              <h3>{t("chatHistory")}</h3>
              {chats.length === 0 && (
                <p className="assistant-empty-note">{t("noChats")}</p>
              )}
              <ul>
                {chats.map((chat) => (
                  <li
                    key={chat.id}
                    className={chat.id === activeId ? "current" : undefined}
                  >
                    <button
                      className="assistant-history-open"
                      onClick={() => {
                        voice.stop();
                        setActiveId(chat.id);
                        setFailed(false);
                        setView("chat");
                      }}
                    >
                      <span>{chat.title}</span>
                      <small>
                        {when(chat.updatedAt)} ·{" "}
                        {(() => {
                          const asked = chat.turns.filter(
                            (turn) => turn.role === "user",
                          ).length;
                          return `${asked} ${t(asked === 1 ? "questionOne" : "questionsCount")}`;
                        })()}
                      </small>
                    </button>
                    <button
                      className="workspace-icon-button"
                      aria-label={`${t("deleteChat")}: ${chat.title}`}
                      title={t("deleteChat")}
                      onClick={() => {
                        update((current) =>
                          current.filter((item) => item.id !== chat.id),
                        );
                        if (chat.id === activeId) setActiveId(null);
                      }}
                    >
                      <Icon name="close" size={16} />
                    </button>
                  </li>
                ))}
              </ul>
            </div>
          ) : (
            <>
              <div
                ref={transcript}
                className="assistant-transcript"
                role="log"
                aria-live="polite"
              >
                {turns.length === 0 && !pending && (
                  <div className="assistant-welcome">
                    <p>{t("assistantGreeting")}</p>
                    <div className="assistant-suggestions">
                      {SUGGESTIONS.map((key) => (
                        <button key={key} onClick={() => void submit(t(key))}>
                          {t(key)}
                        </button>
                      ))}
                    </div>
                  </div>
                )}
                {turns.map((turn, index) =>
                  turn.role === "user" ? (
                    <p
                      key={index}
                      className="assistant-question"
                      data-role="user"
                      dir="auto"
                    >
                      {turn.text}
                    </p>
                  ) : (
                    <div
                      key={index}
                      className="assistant-answer"
                      data-role="assistant"
                    >
                      <AssistantText text={turn.text} openTicket={openTicket} />
                      {turn.source === "security_desk" && (
                        <small className="assistant-source">
                          {t("answeredBySecurityDesk")}
                        </small>
                      )}
                      {turn.source === "security_desk_voice" && (
                        <small className="assistant-source">
                          {t("answeredByVoice")}
                        </small>
                      )}
                    </div>
                  ),
                )}
                {pending && (
                  <p className="assistant-thinking">
                    <span className="assistant-dots" aria-hidden="true">
                      <i />
                      <i />
                      <i />
                    </span>
                    {t("assistantThinking")}
                  </p>
                )}
                {voice.caption && (
                  <p
                    className={
                      voice.caption.role === "user"
                        ? "assistant-question assistant-caption"
                        : "assistant-caption"
                    }
                    dir="auto"
                  >
                    {voice.caption.text}
                  </p>
                )}
                {failed && <p role="alert">{t("assistantUnavailable")}</p>}
                {voice.error && (
                  <p role="alert">
                    {t(
                      voice.error === "blocked"
                        ? "micBlocked"
                        : "voiceUnavailable",
                    )}
                  </p>
                )}
              </div>
              {voice.state !== "off" && (
                <p className="assistant-voice-status" data-state={voice.state}>
                  <span className="assistant-voice-wave" aria-hidden="true">
                    <i />
                    <i />
                    <i />
                    <i />
                  </span>
                  {t(
                    (
                      {
                        connecting: "voiceConnecting",
                        listening: "voiceListening",
                        speaking: "voiceSpeaking",
                        checking: "assistantThinking",
                        off: "voiceListening",
                      } as const
                    )[voice.state],
                  )}
                </p>
              )}
              <form
                onSubmit={(event: FormEvent) => {
                  event.preventDefault();
                  void submit(text);
                }}
              >
                <input
                  ref={input}
                  value={text}
                  maxLength={800}
                  aria-label={t("askWebsite")}
                  placeholder={t("askWebsite")}
                  onChange={(event) => setText(event.target.value)}
                  autoComplete="off"
                />
                {voice.available && (
                  <button
                    type="button"
                    className="assistant-mic"
                    data-active={voice.state !== "off" || undefined}
                    aria-pressed={voice.state !== "off"}
                    aria-label={t(
                      voice.state === "off" ? "startVoice" : "stopVoice",
                    )}
                    title={t(
                      voice.state === "off" ? "startVoice" : "stopVoice",
                    )}
                    onClick={voice.toggle}
                  >
                    <Icon
                      name={voice.state === "off" ? "mic" : "stop"}
                      size={18}
                    />
                  </button>
                )}
                <button
                  type="submit"
                  disabled={pending || !text.trim()}
                  aria-label={t("sendQuestion")}
                >
                  <Icon name="arrow" size={18} />
                </button>
              </form>
            </>
          )}
        </section>
      )}
      {!open && (
        <button
          ref={trigger}
          className="assistant-launcher"
          aria-controls="website-assistant"
          aria-expanded={open}
          aria-label={t("websiteAssistant")}
          onClick={() => setOpen(true)}
        >
          <Icon name="shield" size={22} />
        </button>
      )}
    </div>
  );
}

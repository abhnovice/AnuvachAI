import { useState } from "react";
import { Icon } from "./Icon";
import type { Request } from "./KnowledgeBase";
import { useLocalization, type TranslationKey } from "./localization";

export type Recommendation = {
  title: string;
  priority: "high" | "medium" | "low";
  change_type: "update_section" | "add_section" | "new_policy";
  policy_title: string;
  section: string;
  finding: string;
  proposed_text: string;
  details_to_gather: string[];
  evidence_ticket_ids: string[];
};
type Result = {
  ticketCount: number;
  summary: string;
  recommendations: Recommendation[];
  generatedAt: string;
};

const storageKey = "anuvach-policy-recommendations";
const priorities: Record<Recommendation["priority"], TranslationKey> = {
  high: "prPriorityHigh",
  medium: "prPriorityMedium",
  low: "prPriorityLow",
};
const changeTypes: Record<Recommendation["change_type"], TranslationKey> = {
  update_section: "prUpdateSection",
  add_section: "prAddSection",
  new_policy: "prNewPolicy",
};

/** The draft saved to the knowledge base. It keeps the SOP layout the agent reads. */
export function draftDocument(item: Recommendation) {
  const details = item.details_to_gather.length
    ? "\n\nDetails to gather for the report:\n" +
      item.details_to_gather.map((detail) => "- " + detail).join("\n")
    : "";
  return (
    `# ${item.title}\n\n` +
    `Proposed ${item.change_type === "new_policy" ? "policy" : "change to " + item.policy_title}` +
    (item.section && item.change_type !== "new_policy"
      ? `, section "${item.section}"`
      : "") +
    `.\n\n${item.proposed_text.trim()}${details}\n`
  );
}

const draftName = (item: Recommendation) =>
  `${
    item.title
      .toLowerCase()
      .replace(/[^a-z0-9]+/g, "-")
      .replace(/^-|-$/g, "")
      .slice(0, 80) || "policy"
  }-draft-${new Date().toISOString().slice(0, 10)}.md`;

const base64 = (text: string) => {
  let binary = "";
  for (const byte of new TextEncoder().encode(text))
    binary += String.fromCharCode(byte);
  return btoa(binary);
};

function saved(): Result | null {
  try {
    return JSON.parse(sessionStorage.getItem(storageKey) ?? "null");
  } catch {
    return null;
  }
}

export function PolicyRecommendations({
  request,
  openTicket,
  openKnowledge,
}: {
  request: Request;
  openTicket: (id: string) => void;
  openKnowledge: () => void;
}) {
  const { t, locale } = useLocalization();
  const [result, setResult] = useState<Result | null>(saved);
  const [busy, setBusy] = useState(false);
  const [error, setError] = useState("");
  const [states, setStates] = useState<
    Record<number, "saving" | "saved" | "dismissed" | string>
  >({});

  async function analyse() {
    setBusy(true);
    setError("");
    try {
      const next = {
        ...(await request<Omit<Result, "generatedAt">>(
          "/admin/policy-recommendations",
          "POST",
          { language: locale },
        )),
        generatedAt: new Date().toISOString(),
      };
      setResult(next);
      setStates({});
      sessionStorage.setItem(storageKey, JSON.stringify(next));
    } catch (e) {
      setError((e as Error).message);
    } finally {
      setBusy(false);
    }
  }

  async function saveDraft(index: number, item: Recommendation) {
    setStates((s) => ({ ...s, [index]: "saving" }));
    try {
      await request("/admin/knowledge", "POST", {
        filename: draftName(item),
        kind: "company_policy",
        issuer: "Policy recommendations",
        data: base64(draftDocument(item)),
        active: false,
      });
      setStates((s) => ({ ...s, [index]: "saved" }));
    } catch (e) {
      setStates((s) => ({ ...s, [index]: (e as Error).message }));
    }
  }

  const shown =
    result?.recommendations
      .map((item, index) => ({ item, index }))
      .filter(({ index }) => states[index] !== "dismissed") ?? [];

  return (
    <div className="knowledge-grid policy-recommendations">
      <section className="panel" aria-labelledby="pr-heading">
        <div className="knowledge-heading">
          <div>
            <h2 id="pr-heading">{t("policyRecommendations")}</h2>
            <p>{t("prIntro")}</p>
          </div>
          <button
            className="knowledge-add"
            disabled={busy}
            onClick={() => void analyse()}
          >
            {busy
              ? t("prAnalysing")
              : result
                ? t("prAnalyseAgain")
                : t("prAnalyse")}
          </button>
        </div>
        {error && (
          <div role="alert" className="error">
            {error}
          </div>
        )}
        {busy && (
          <p className="knowledge-notice" role="status">
            {t("prAnalysingNote")}
          </p>
        )}
        {!result && !busy && <p className="pr-empty">{t("prNotRun")}</p>}
        {result && (
          <div className="pr-summary">
            <p className="pr-basis">
              {result.ticketCount
                ? t("prBasis").replace("{count}", String(result.ticketCount))
                : t("prNoResolved")}
            </p>
            {result.summary && <p>{result.summary}</p>}
            {result.ticketCount > 0 && result.recommendations.length === 0 && (
              <p>{t("prNone")}</p>
            )}
          </div>
        )}
      </section>

      {shown.map(({ item, index }) => {
        const state = states[index];
        return (
          <article
            className="panel pr-card"
            key={index}
            aria-labelledby={"pr-" + index}
          >
            <header>
              <span className={"pr-priority pr-" + item.priority}>
                {t(priorities[item.priority])}
              </span>
              <span className="pr-change">{t(changeTypes[item.change_type])}</span>
            </header>
            <h3 id={"pr-" + index}>{item.title}</h3>
            <p className="pr-target">
              {item.policy_title}
              {item.section && item.change_type !== "new_policy" && (
                <> · {item.section}</>
              )}
            </p>
            <h4>{t("prWhy")}</h4>
            <p>{item.finding}</p>
            <h4>{t("prEvidence")}</h4>
            <div className="pr-evidence">
              {item.evidence_ticket_ids.map((id) => (
                <button
                  key={id}
                  className="knowledge-link"
                  onClick={() => openTicket(id)}
                >
                  {id.length > 14 ? id.slice(0, 12) + "…" : id}
                </button>
              ))}
            </div>
            {item.details_to_gather.length > 0 && (
              <>
                <h4>{t("prDetails")}</h4>
                <ul>
                  {item.details_to_gather.map((detail) => (
                    <li key={detail}>{detail}</li>
                  ))}
                </ul>
              </>
            )}
            <h4>{t("prProposed")}</h4>
            <pre className="pr-text">{item.proposed_text}</pre>
            <div className="pr-actions">
              {state === "saved" ? (
                <p role="status">
                  <Icon name="check" size={18} /> {t("prSaved")}{" "}
                  <button className="knowledge-link" onClick={openKnowledge}>
                    {t("knowledgeBase")}
                  </button>
                </p>
              ) : (
                <>
                  <button
                    disabled={state === "saving"}
                    onClick={() => void saveDraft(index, item)}
                  >
                    {state === "saving" ? t("prSaving") : t("prSaveDraft")}
                  </button>
                  <button
                    className="secondary"
                    disabled={state === "saving"}
                    onClick={() =>
                      setStates((s) => ({ ...s, [index]: "dismissed" }))
                    }
                  >
                    {t("prDismiss")}
                  </button>
                </>
              )}
              {state && !["saving", "saved", "dismissed"].includes(state) && (
                <p role="alert" className="error">
                  {state}
                </p>
              )}
            </div>
          </article>
        );
      })}
    </div>
  );
}

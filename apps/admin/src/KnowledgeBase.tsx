import { useEffect, useState } from "react";
import { AddDocument } from "./AddDocument";
import { DocumentPreview } from "./DocumentPreview";
import { Icon } from "./Icon";
import { useLocalization, type TranslationKey } from "./localization";

export type Request = <T>(
  path: string,
  method?: string,
  body?: unknown,
) => Promise<T>;
export type Document = {
  id: string;
  title: string;
  source_type: string;
  issuer: string | null;
  source_url: string | null;
  applicability: string | null;
  status: string;
  added_on: string | null;
  passages: number;
  indexed: number;
  searchable: boolean;
};
const sourceTypes: Record<string, TranslationKey> = {
  company_policy: "kbCompanyPolicy",
  external_template: "kbReference",
  public: "kbPublicSource",
};
// The triage agent reads its severity ladder from this template.
const rubricTitle = "incident-management.md";
export const documentPath = (id: string) =>
  "/admin/knowledge/" + encodeURIComponent(id);

export function KnowledgeBase({ request }: { request: Request }) {
  const { t } = useLocalization();
  const [documents, setDocuments] = useState<Document[] | null>(null);
  const [preview, setPreview] = useState<Document | null>(null);
  const [error, setError] = useState("");
  const [ready, setReady] = useState(false);
  const [indexing, setIndexing] = useState(false);
  const [switching, setSwitching] = useState<string[]>([]);
  const [adding, setAdding] = useState(false);
  const [search, setSearch] = useState("");
  const [type, setType] = useState("");
  const [state, setState] = useState("");

  async function load() {
    setError("");
    try {
      setDocuments(
        (await request<{ documents: Document[] }>("/admin/knowledge"))
          .documents,
      );
    } catch (e) {
      setError((e as Error).message);
    }
  }
  useEffect(() => void load(), []);

  async function index() {
    setIndexing(true);
    let problem = "";
    try {
      const { failed } = await request<{ failed: number }>(
        "/admin/knowledge/index",
        "POST",
        {},
      );
      if (failed) problem = t("kbIndexIncomplete");
    } catch (e) {
      problem = (e as Error).message;
    }
    await load();
    if (problem) setError(problem);
    setIndexing(false);
    return !problem;
  }

  async function toggle(item: Document) {
    setSwitching((ids) => [...ids, item.id]);
    setError("");
    setReady(false);
    try {
      const next = await request<Document>(documentPath(item.id), "PATCH", {
        active: item.status !== "active",
      });
      setDocuments(
        (rows) =>
          rows?.map((row) => (row.id === next.id ? { ...row, ...next } : row)) ??
          null,
      );
      // A document that was off during indexing has no embeddings yet.
      if (next.searchable && next.indexed < next.passages) await index();
    } catch (e) {
      setError((e as Error).message);
    } finally {
      setSwitching((ids) => ids.filter((id) => id !== item.id));
    }
  }

  const words = search.toLocaleLowerCase().split(/\s+/).filter(Boolean);
  const shown = documents?.filter((item) => {
    const text = `${item.title} ${item.issuer ?? ""}`.toLocaleLowerCase();
    return (
      words.every((word) => text.includes(word)) &&
      (!type || item.source_type === type) &&
      (!state || (item.status === "active") === (state === "on"))
    );
  });
  const filtered = Boolean(words.length || type || state);
  const pending = documents?.some(
    (item) => item.searchable && item.indexed < item.passages,
  );
  const clear = () => {
    setSearch("");
    setType("");
    setState("");
  };
  return (
    <div className="knowledge-grid">
      <section className="panel" aria-labelledby="kb-documents">
        <div className="knowledge-heading">
          <div>
            <h2 id="kb-documents">{t("kbDocuments")}</h2>
            <p>{t("kbIntro")}</p>
          </div>
          {pending && !indexing && (
            <button onClick={() => void index()}>
              {t("kbFinishIndexing")}
            </button>
          )}
        </div>
        <div className="knowledge-toolbar">
          <div className="knowledge-search">
            <Icon name="search" size={18} />
            <input
              type="search"
              value={search}
              aria-label={t("kbSearch")}
              placeholder={t("kbSearch")}
              onChange={(e) => setSearch(e.target.value)}
            />
          </div>
          <select
            aria-label={t("kbType")}
            value={type}
            onChange={(e) => setType(e.target.value)}
          >
            <option value="">{t("kbAllTypes")}</option>
            {Object.entries(sourceTypes).map(([value, key]) => (
              <option key={value} value={value}>
                {t(key)}
              </option>
            ))}
          </select>
          <select
            aria-label={t("kbUseInAnswers")}
            value={state}
            onChange={(e) => setState(e.target.value)}
          >
            <option value="">{t("kbOnAndOff")}</option>
            <option value="on">{t("kbOn")}</option>
            <option value="off">{t("kbOff")}</option>
          </select>
          <button
            className="knowledge-add"
            onClick={() => {
              setReady(false);
              setAdding(true);
            }}
          >
            {t("kbAdd")}
            <Icon name="plus" size={18} />
          </button>
        </div>
        {error && (
          <div role="alert" className="error">
            {error}
            <button onClick={() => void load()}>{t("kbRefresh")}</button>
          </div>
        )}
        <p className="knowledge-notice" role="status">
          {indexing ? t("kbIndexing") : ready && t("kbReady")}
        </p>
        {!documents && !error && <p>{t("kbLoading")}</p>}
        {documents?.length === 0 && <p>{t("kbEmpty")}</p>}
        {documents && documents.length > 0 && filtered && (
          <div className="knowledge-count">
            <span>
              {shown?.length
                ? `${shown.length} / ${documents.length}`
                : t("kbNoMatches")}
            </span>
            <button className="knowledge-link" onClick={clear}>
              {t("kbClearFilters")}
            </button>
          </div>
        )}
        {shown && shown.length > 0 && (
          <div className="table-scroll">
            <table>
              <thead>
                <tr>
                  <th>{t("kbDocument")}</th>
                  <th>{t("kbType")}</th>
                  <th>{t("kbPassages")}</th>
                  <th>{t("kbUseInAnswers")}</th>
                  <th>{t("kbPreview")}</th>
                </tr>
              </thead>
              <tbody>
                {shown.map((item) => {
                  const on = item.status === "active";
                  return (
                    <tr
                      key={item.id}
                    >
                      <td>
                        <button
                          className="ticket knowledge-title"
                          onClick={() => setPreview(item)}
                        >
                          {item.title}
                        </button>
                        <small>
                          {[item.issuer, item.added_on]
                            .filter(Boolean)
                            .join(" · ")}
                        </small>
                        {!on && item.title === rubricTitle && (
                          <small className="knowledge-warning">
                            {t("kbRubricOff")}
                          </small>
                        )}
                      </td>
                      <td>
                        {sourceTypes[item.source_type]
                          ? t(sourceTypes[item.source_type])
                          : item.source_type}
                      </td>
                      <td>{item.passages}</td>
                      <td>
                        <button
                          type="button"
                          role="switch"
                          className="knowledge-switch"
                          aria-checked={on}
                          aria-label={`${t("kbUseInAnswers")}: ${item.title}`}
                          disabled={switching.includes(item.id)}
                          onClick={() => void toggle(item)}
                        >
                          <span aria-hidden />
                        </button>
                        {on && !item.searchable && (
                          <small>{t("kbNotUsed")}</small>
                        )}
                        {item.searchable && item.indexed < item.passages && (
                          <small>
                            {t(indexing ? "kbIndexing" : "kbNotIndexed")}{" "}
                            {item.indexed}/{item.passages}
                          </small>
                        )}
                      </td>
                      <td>
                        <button
                          type="button"
                          className="workspace-icon-button"
                          title={t("kbPreview")}
                          aria-label={`${t("kbPreview")}: ${item.title}`}
                          onClick={() => setPreview(item)}
                        >
                          <Icon name="eye" size={18} />
                        </button>
                      </td>
                    </tr>
                  );
                })}
              </tbody>
            </table>
          </div>
        )}
      </section>

      {preview && (
        <DocumentPreview
          request={request}
          document={preview}
          close={() => setPreview(null)}
        />
      )}

      {adding && (
        <AddDocument
          request={request}
          titles={documents?.map(({ title }) => title) ?? []}
          issuers={
            documents
              ?.filter(({ source_type }) => source_type === "company_policy")
              .flatMap(({ issuer }) => issuer ?? []) ?? []
          }
          close={() => setAdding(false)}
          added={async () => {
            setAdding(false);
            // Filters could otherwise hide the new document.
            clear();
            await load();
            setReady(await index());
          }}
        />
      )}
    </div>
  );
}

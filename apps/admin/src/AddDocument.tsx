import { useEffect, useRef, useState, type FormEvent } from "react";
import { Icon } from "./Icon";
import type { Request } from "./KnowledgeBase";
import { useLocalization } from "./localization";

const maxBytes = 5 * 1024 * 1024;
const kinds = [
  ["company_policy", "kbCompanyPolicy", "kbPolicyHint"],
  ["external_template", "kbReference", "kbReferenceHint"],
  ["public", "kbPublicSource", "kbPublicHint"],
] as const;

const departments = [
  "IT Security",
  "IT Support",
  "Human Resources",
  "Legal and Compliance",
  "Data Protection Office",
  "Risk and Audit",
];
const otherIssuer = "other";

const readBase64 = (file: File) =>
  new Promise<string>((resolve, reject) => {
    const reader = new FileReader();
    reader.onload = () => resolve(String(reader.result).split(",")[1] ?? "");
    reader.onerror = () => reject(reader.error);
    reader.readAsDataURL(file);
  });
const fileSize = (bytes: number) =>
  bytes < 1024 * 1024
    ? `${Math.max(1, Math.round(bytes / 1024))} KB`
    : `${(bytes / 1024 / 1024).toFixed(1)} MB`;

export function AddDocument({
  request,
  titles,
  issuers,
  close,
  added,
}: {
  request: Request;
  titles: string[];
  issuers: string[];
  close: () => void;
  added: () => Promise<void>;
}) {
  const { t } = useLocalization();
  const [file, setFile] = useState<File | null>(null);
  const [kind, setKind] = useState<string>("company_policy");
  const [issuerChoice, setIssuerChoice] = useState("");
  const [customIssuer, setCustomIssuer] = useState("");
  const issuer = (
    issuerChoice === otherIssuer ? customIssuer : issuerChoice
  ).trim();
  const [approved, setApproved] = useState(false);
  const [error, setError] = useState("");
  const [busy, setBusy] = useState(false);
  const [dragging, setDragging] = useState(false);
  const dialog = useRef<HTMLDialogElement>(null);
  useEffect(() => {
    const node = dialog.current;
    if (node && !node.open) node.showModal();
    return () => node?.close();
  }, []);

  function choose(next: File | undefined) {
    if (!next || busy) return;
    const problem = !/\.(pdf|docx|md|txt)$/i.test(next.name)
      ? t("kbWrongType")
      : next.size > maxBytes
        ? t("kbTooLarge")
        : titles.some(
              (title) => title.toLowerCase() === next.name.toLowerCase(),
            )
          ? t("kbDuplicate")
          : "";
    setError(problem);
    setFile(problem ? null : next);
  }

  const complete =
    file && issuer && (kind !== "company_policy" || approved);
  async function submit(event: FormEvent) {
    event.preventDefault();
    if (!file || !complete || busy) return;
    setBusy(true);
    setError("");
    try {
      await request("/admin/knowledge", "POST", {
        filename: file.name,
        kind,
        issuer,
        data: await readBase64(file),
      });
    } catch (e) {
      setError((e as Error).message);
      setBusy(false);
      return;
    }
    await added();
  }

  return (
    <dialog
      ref={dialog}
      className="panel knowledge-dialog"
      aria-labelledby="kb-add"
      onCancel={(event) => {
        // The file input also fires cancel events, which bubble in React.
        if (event.target !== event.currentTarget) return;
        event.preventDefault();
        if (!busy) close();
      }}
    >
      <form onSubmit={(event) => void submit(event)}>
        <div className="knowledge-heading">
          <h2 id="kb-add">{t("kbAdd")}</h2>
          <button
            type="button"
            className="workspace-icon-button"
            aria-label={t("cancel")}
            disabled={busy}
            onClick={close}
          >
            <Icon name="close" size={18} />
          </button>
        </div>
        <label
          className={"knowledge-drop" + (dragging ? " dragging" : "")}
          onDragOver={(event) => {
            event.preventDefault();
            setDragging(true);
          }}
          onDragLeave={() => setDragging(false)}
          onDrop={(event) => {
            event.preventDefault();
            setDragging(false);
            choose(event.dataTransfer.files[0]);
          }}
        >
          <input
            type="file"
            accept=".pdf,.docx,.md,.txt"
            disabled={busy}
            aria-label={t("kbChooseFile")}
            onChange={(event) => {
              choose(event.target.files?.[0]);
              // Allow the same file to be chosen again after a correction.
              event.target.value = "";
            }}
          />
          <Icon name={file ? "check" : "upload"} size={24} />
          <strong>{file ? file.name : t("kbDrop")}</strong>
          <small>
            {file
              ? `${fileSize(file.size)} · ${t("kbChangeFile")}`
              : t("kbFileHint")}
          </small>
        </label>
        <fieldset disabled={busy}>
          <legend>{t("kbType")}</legend>
          <div className="knowledge-kinds">
            {kinds.map(([value, name, hint]) => (
              <label key={value}>
                <input
                  type="radio"
                  name="kind"
                  value={value}
                  checked={kind === value}
                  onChange={() => setKind(value)}
                />
                <span>
                  <strong>{t(name)}</strong>
                  <small>{t(hint)}</small>
                </span>
              </label>
            ))}
          </div>
          <label>
            {t("kbIssuer")}
            <select
              value={issuerChoice}
              required
              onChange={(event) => setIssuerChoice(event.target.value)}
            >
              <option value="" disabled>
                {t("kbChooseIssuer")}
              </option>
              {[...new Set([...departments, ...issuers])].map((name) => (
                <option key={name}>{name}</option>
              ))}
              <option value={otherIssuer}>{t("kbOtherIssuer")}</option>
            </select>
          </label>
          {issuerChoice === otherIssuer && (
            <input
              autoFocus
              value={customIssuer}
              maxLength={120}
              required
              aria-label={t("kbOtherIssuer")}
              placeholder={t("kbOtherIssuer")}
              onChange={(event) => setCustomIssuer(event.target.value)}
            />
          )}
          {kind === "company_policy" && (
            <label className="knowledge-approve">
              <input
                type="checkbox"
                checked={approved}
                onChange={(event) => setApproved(event.target.checked)}
              />
              <span>{t("kbApproved")}</span>
            </label>
          )}
        </fieldset>
        {error && (
          <p role="alert" className="error">
            {error}
          </p>
        )}
        <div className="knowledge-actions">
          <button
            type="button"
            className="knowledge-secondary"
            disabled={busy}
            onClick={close}
          >
            {t("cancel")}
          </button>
          <button disabled={!complete || busy}>
            {busy ? t("kbUploading") : t("kbAdd")}
          </button>
        </div>
      </form>
    </dialog>
  );
}

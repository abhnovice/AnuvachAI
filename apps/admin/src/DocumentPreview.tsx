import { useEffect, useRef, useState } from "react";
import { Icon } from "./Icon";
import { documentPath, type Document, type Request } from "./KnowledgeBase";
import { useLocalization } from "./localization";

type Section = { id: string; heading: string | null; text: string };

export function DocumentPreview({
  request,
  document,
  close,
}: {
  request: Request;
  document: Document;
  close: () => void;
}) {
  const { t } = useLocalization();
  const [sections, setSections] = useState<Section[] | null>(null);
  const [error, setError] = useState("");
  const dialog = useRef<HTMLDialogElement>(null);
  useEffect(() => {
    const node = dialog.current;
    if (node && !node.open) node.showModal();
    return () => node?.close();
  }, []);
  useEffect(() => {
    let active = true;
    request<{ sections: Section[] }>(documentPath(document.id)).then(
      (detail) => active && setSections(detail.sections),
      (e: Error) => active && setError(e.message),
    );
    return () => {
      active = false;
    };
  }, [document.id, request]);

  return (
    <dialog
      ref={dialog}
      className="panel knowledge-dialog knowledge-preview"
      aria-labelledby="kb-preview"
      onCancel={(event) => {
        event.preventDefault();
        close();
      }}
      onClick={(event) => {
        // Only the backdrop and the dialog's own padding target the dialog itself.
        if (event.target === event.currentTarget) close();
      }}
    >
      <div className="knowledge-heading">
        <div>
          <h2 id="kb-preview">{document.title}</h2>
          <p>{document.applicability}</p>
          <p>{t("kbPreviewNote")}</p>
          {document.source_url?.startsWith("https://") && (
            <a href={document.source_url} target="_blank" rel="noreferrer">
              {t("kbOpenSource")}
            </a>
          )}
        </div>
        <button
          className="workspace-icon-button"
          aria-label={t("kbClose")}
          onClick={close}
        >
          <Icon name="close" size={18} />
        </button>
      </div>
      {error && (
        <p role="alert" className="error">
          {error}
        </p>
      )}
      {!sections && !error && <p>{t("kbLoading")}</p>}
      {sections?.map((section) => (
        <article key={section.id}>
          <h3 dir="auto">{section.heading}</h3>
          <p className="knowledge-text" dir="auto">
            {section.text}
          </p>
        </article>
      ))}
    </dialog>
  );
}

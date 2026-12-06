import { Fragment, useEffect, useRef, useState } from "react";
import { flushSync } from "react-dom";
import { usePageScroll } from "./usePageScroll";
import { KnowledgeBase } from "./KnowledgeBase";
import { PolicyRecommendations } from "./PolicyRecommendations";
import { AnalyticsOverview, type DashboardData } from "./AnalyticsOverview";
import { Icon } from "./Icon";
import {
  clearAssistantHistory,
  IncidentNotifications,
  WebsiteAssistant,
} from "./WorkspaceTools";
import { incidentGroups } from "../../../services/api/src/incident-groups";
import {
  GroundedAssessment,
  SeverityReview,
  TriageReview,
  type LocalTriage,
} from "./TriageReview";
import { TicketJourney } from "./TicketJourney";
import { ThemePicker } from "./ThemePicker";
import { MaterialNavIcon } from "./MaterialNavIcon";
import { adminToken } from "./AuthGate";
import type { VoiceEvent } from "./deskVoice";
import {
  incidentCategories,
  LanguagePicker,
  useLocalization,
} from "./localization";
export type Report = {
  id: string;
  status: string;
  createdAt: string;
  updatedAt: string;
  version: number;
  triage?: LocalTriage;
  reviewedSeverity?: string;
  assessment?: Pick<LocalTriage, "result" | "evidence">;
  assessmentFailure?: "not_configured" | "unavailable" | "invalid_analysis";
  autoClosure?: { at: string; reason: string };
  incidentCategory?: string;
  queueSeverity?: { severity: string; source: "reviewed" | "suggested" | null };
  facts: {
    employeeId: string;
    description: string;
    language: string;
    incidentType: string;
    appName: string;
    evidenceNotes: string;
    workDetails?: Partial<Record<(typeof workDetailKeys)[number], string>>;
    observations: {
      check: string;
      value: boolean;
      checkedAt: string;
      source: string;
      platform: string;
    }[];
  };
  assignment: { team: string; reviewer: string } | null;
  audit?: {
    sequence: number;
    actor: string;
    action: string;
    at: string;
    data: Record<string, unknown>;
  }[];
};
const workDetailKeys = ["department", "location", "jobRole", "device"] as const;
const statuses = [
  "submitted",
  "in_review",
  "awaiting_employee",
  "escalated",
  "closed",
];
const pageFromHash = () =>
  location.hash === "#dashboard"
    ? "dashboard"
    : location.hash === "#knowledge"
      ? "knowledge"
      : location.hash === "#policy"
        ? "policy"
        : "reports";
const label = (s: string) => s.replaceAll("_", " ");
const apiBase = (import.meta.env.VITE_API_BASE_URL ?? "").replace(/\/+$/, "");

const elapsedSince = (createdAt: string) => {
  const minutes = Math.max(
    0,
    Math.floor((Date.now() - Date.parse(createdAt)) / 60000),
  );
  return minutes < 60
    ? minutes + " min"
    : minutes < 1440
      ? (minutes / 60).toFixed(1) + " h"
      : (minutes / 1440).toFixed(1) + " d";
};
export async function request<T>(
  path: string,
  method = "GET",
  body?: unknown,
): Promise<T> {
  const token = await adminToken();
  const response = await fetch(apiBase + "/api/v1" + path, {
    method,
    headers: {
      "Content-Type": "application/json",
      ...(token ? { Authorization: "Bearer " + token } : {}),
    },
    body: body === undefined ? undefined : JSON.stringify(body),
  });
  if (!response.ok) {
    const error = await response.json().catch(() => ({}));
    throw new Error(error.error ?? "API unavailable. Please retry.");
  }
  return response.json();
}
async function translateAssessment(language: string, texts: string[]) {
  const result = await request<{ texts: string[] }>(
    "/admin/assessment-translation",
    "POST",
    {
      language,
      texts,
    },
  );
  return result.texts;
}

const loadNotices = () =>
  request<{ id: string; summary: string; createdAt: string }[]>(
    "/admin/notifications",
  );
const severityLabels = {
  low: "severityLow",
  moderate: "severityModerate",
  high: "severityHigh",
  critical: "severityCritical",
} as const;

export function App({ onSignOut }: { onSignOut?: () => void } = {}) {
  const { t, enumLabel, locale } = useLocalization();
  const statusLabel = (value: string) => {
    switch (value) {
      case "submitted":
        return t("submitted");
      case "in_review":
        return t("inReview");
      case "awaiting_employee":
        return t("awaitingEmployee");
      case "escalated":
        return t("escalations");
      case "closed":
        return t("closed");
      case "open":
        return t("allOpen");
      default:
        return label(value);
    }
  };
  const [collapsed, setCollapsed] = useState(false);
  const [reportsExpanded, setReportsExpanded] = useState(true);
  const [page, setPage] = useState(pageFromHash);
  useEffect(() => {
    const sync = () => {
      setPage(pageFromHash());
      window.scrollTo({ top: 0, behavior: "instant" });
    };
    window.addEventListener("hashchange", sync);
    return () => window.removeEventListener("hashchange", sync);
  }, []);
  const transitionBusy = useRef(false);
  async function navigate(next: string) {
    if (transitionBusy.current) return;
    const commit = () => {
      flushSync(() => setPage(next as typeof page));
      if (location.hash !== "#" + next) history.pushState(null, "", "#" + next);
      window.scrollTo({ top: 0, behavior: "instant" });
    };
    if (
      next === page ||
      window.matchMedia?.("(prefers-reduced-motion: reduce)").matches
    ) {
      commit();
      return;
    }
    transitionBusy.current = true;
    const root = document.documentElement;
    root.dataset.flow = next === "reports" ? "forward" : "back";
    root.dataset.transitioning = "true";
    try {
      const api = document as Document & {
        startViewTransition?: (update: () => void) => {
          finished: Promise<void>;
        };
      };
      if (api.startViewTransition) {
        await api.startViewTransition(commit).finished;
      } else {
        const surface = document.getElementById("workspace");
        const direction = next === "reports" ? 1 : -1;
        await surface?.animate(
          [
            { opacity: 1, transform: "translateY(0)" },
            { opacity: 0, transform: "translateY(" + -direction * 32 + "px)" },
          ],
          { duration: 180, easing: "ease-in", fill: "none" },
        ).finished;
        commit();
        await surface?.animate(
          [
            { opacity: 0, transform: "translateY(" + direction * 32 + "px)" },
            { opacity: 1, transform: "translateY(0)" },
          ],
          { duration: 420, easing: "cubic-bezier(.16,1,.3,1)" },
        ).finished;
      }
    } catch {
      // View transitions and animations can be cancelled by the browser.
      // Ensure the requested destination still becomes active.
      commit();
    } finally {
      transitionBusy.current = false;
      delete root.dataset.transitioning;
      delete root.dataset.flow;
    }
  }
  usePageScroll(page, navigate);
  const [reports, setReports] = useState<Report[]>([]),
    [detail, setDetail] = useState<Report | null>(null);
  const [status, setStatus] = useState(""),
    [type, setType] = useState(""),
    [error, setError] = useState(""),
    [loading, setLoading] = useState(false);
  const [dashboardRange, setDashboardRange] = useState<{
    start: string;
    end: string;
  } | null>(null);
  const [severitySaving, setSeveritySaving] = useState<string | null>(null);
  const [severityEditorId, setSeverityEditorId] = useState<string | null>(null);
  const [busy, setBusy] = useState(false),
    [team, setTeam] = useState("security"),
    [reviewer, setReviewer] = useState(""),
    [note, setNote] = useState("");
  const [newStatus, setNewStatus] = useState("in_review"),
    [decision, setDecision] = useState("escalate"),
    [reason, setReason] = useState(""),
    [confirm, setConfirm] = useState(false);
  const [message, setMessage] = useState("");
  const [days, setDays] = useState("90");
  const [overview, setOverview] = useState<DashboardData | null>(null);
  const [overviewLoading, setOverviewLoading] = useState(true);
  const [queuePage, setQueuePage] = useState(0);
  const [noticeTicket, setNoticeTicket] = useState<string | null>(null);
  const requestGeneration = useRef(0);
  const pageSize = 10;
  const scopedReports = dashboardRange
    ? reports.filter((report) => {
        const day = new Date(report.createdAt).toISOString().slice(0, 10);
        return day >= dashboardRange.start && day <= dashboardRange.end;
      })
    : reports;
  const effectivePage = Math.min(
    queuePage,
    Math.max(0, Math.ceil(scopedReports.length / pageSize) - 1),
  );
  const visibleReports = scopedReports.slice(
    effectivePage * pageSize,
    (effectivePage + 1) * pageSize,
  );
  const translationCache = useRef(new Map<string, Promise<string>>());
  const [translations, setTranslations] = useState<Record<string, string>>({});
  const translationIds =
    page === "reports"
      ? [
          ...new Set([
            ...(detail ? [detail.id] : []),
            ...visibleReports.map((report) => report.id),
          ]),
        ].join(",")
      : "";
  useEffect(() => {
    if (!translationIds) return;
    let active = true;
    const ids = translationIds.split(",");
    const query = new URLSearchParams({ view: "admin", translate: locale });
    async function translate() {
      while (active && ids.length) {
        const id = ids.shift()!;
        const key = `${locale}:${id}`;
        const cache = translationCache.current;
        let pending = cache.get(key);
        if (!pending) {
          pending = request<{ translation: string }>(
            `/reports/${encodeURIComponent(id)}?${query}`,
          ).then(({ translation }) =>
            typeof translation === "string" ? translation.trim() : "",
          );
          cache.set(key, pending);
        }
        try {
          const text = await pending;
          if (text && active)
            setTranslations((current) =>
              current[key] === text ? current : { ...current, [key]: text },
            );
        } catch {
          if (cache.get(key) === pending) cache.delete(key);
        }
      }
    }
    const concurrency = Math.min(3, ids.length);
    for (let worker = 0; worker < concurrency; worker++) {
      void translate();
    }
    return () => {
      active = false;
    };
  }, [locale, translationIds]);
  const description = (report: Report) =>
    translations[`${locale}:${report.id}`] || report.facts.description;
  async function load() {
    const generation = ++requestGeneration.current;
    setLoading(true);
    setOverviewLoading(true);
    setOverview(null);
    setError("");
    try {
      const q = new URLSearchParams({ days });
      if (status && status !== "open") q.set("status", status);
      const metricsQuery = new URLSearchParams({ days });
      if (type) {
        const [key, value] = type.startsWith("group:")
          ? ["incidentGroup", type.slice(6)]
          : ["incidentType", type];
        q.set(key, value);
        metricsQuery.set(key, value);
      }
      const [rows, metrics] = await Promise.all([
        request<Report[]>("/reports?" + q),
        request<DashboardData>("/dashboard?" + metricsQuery),
      ]);
      if (generation !== requestGeneration.current) return;
      setReports(
        status === "open"
          ? rows.filter((row) => row.status !== "closed")
          : rows,
      );
      setQueueAssessmentEpoch((epoch) => epoch + 1);
      setOverview(metrics);
    } catch (e) {
      if (generation === requestGeneration.current) {
        setError((e as Error).message);
        setReports([]);
      }
    } finally {
      if (generation === requestGeneration.current) {
        setLoading(false);
        setOverviewLoading(false);
      }
    }
  }
  useEffect(() => {
    setDetail(null);
    setQueuePage(0);
    void load();
  }, [status, type, days]);
  // Assess queue items independently of opening the report/RCA panel.
  const [queueAssessmentEpoch, setQueueAssessmentEpoch] = useState(0);
  const queueAssessmentKey = JSON.stringify(reports.map(({ id }) => id));
  useEffect(() => {
    let active = true;
    const waiting = reports.filter((row) => !row.queueSeverity?.source);
    const updateSeverity = (
      id: string,
      queueSeverity: Report["queueSeverity"],
      updated?: Report,
    ) => {
      if (!active) return;
      setReports((rows) =>
        rows.map((row) =>
          row.id === id &&
          row.queueSeverity?.source !== "reviewed" &&
          (!updated || row.version <= updated.version)
            ? { ...row, ...updated, queueSeverity }
            : row,
        ),
      );
      if (updated)
        setDetail((current) =>
          current?.id === id && current.version <= updated.version
            ? { ...current, ...updated }
            : current,
        );
    };
    for (const row of waiting) {
      updateSeverity(row.id, {
        severity: "loading",
        source: null,
      });
    }
    async function assessQueue() {
      while (active && waiting.length) {
        const row = waiting.shift()!;
        try {
          let updated: Report;
          do {
            updated = await request<Report>(
              "/reports/" +
                encodeURIComponent(row.id) +
                "?view=admin&assess=true",
            );
            if (!active) return;
            if (updated.triage?.status === "pending") {
              await new Promise((resolve) => window.setTimeout(resolve, 3000));
            }
          } while (active && updated.triage?.status === "pending");
          const proposal =
            updated.assessment?.result?.proposal ??
            updated.triage?.result?.proposal;
          const reviewed =
            updated.reviewedSeverity ?? updated.triage?.review?.severity;
          updateSeverity(
            row.id,
            reviewed
              ? { severity: reviewed, source: "reviewed" }
              : proposal?.severity_explanation
                ? { severity: proposal.proposed_severity, source: "suggested" }
                : { severity: "unassessed", source: null },
            updated,
          );
        } catch {
          updateSeverity(row.id, {
            severity: "unassessed",
            source: null,
          });
        }
      }
    }
    const concurrency = Math.min(3, waiting.length);
    for (let worker = 0; worker < concurrency; worker++) {
      void assessQueue();
    }
    return () => {
      active = false;
    };
  }, [queueAssessmentKey, queueAssessmentEpoch]);

  const pendingTriageId =
    detail?.triage?.status === "pending" ? detail.id : undefined;
  useEffect(() => {
    if (!pendingTriageId || busy) return;
    let active = true;
    let checking = false;
    const timer = window.setInterval(async () => {
      if (checking) return;
      checking = true;
      try {
        const updated = await request<Report>(
          "/reports/" + pendingTriageId + "?view=admin",
        );
        if (active) {
          setDetail((current) =>
            current?.id === updated.id && current.version < updated.version
              ? updated
              : current,
          );
          if (updated.autoClosure) void load();
        }
      } catch {
        // The existing manual refresh remains available during a network failure.
      } finally {
        checking = false;
      }
    }, 3000);
    return () => {
      active = false;
      window.clearInterval(timer);
    };
  }, [pendingTriageId, busy]);

  const assessmentId =
    detail &&
    !detail.assessment &&
    detail.triage?.status !== "pending" &&
    (!detail.triage?.result?.proposal.root_cause ||
      detail.triage?.result?.proposal.analysis_version !== 2)
      ? detail.id
      : undefined;
  const assessmentVersion = detail?.version;
  const [assessmentLoading, setAssessmentLoading] = useState(false);
  useEffect(() => {
    if (!assessmentId) {
      setAssessmentLoading(false);
      return;
    }
    let active = true;
    setAssessmentLoading(true);
    void request<Report>(
      "/reports/" +
        encodeURIComponent(assessmentId) +
        "?view=admin&assess=true",
    )
      .then((updated) => {
        if (!active) return;
        const assessment = updated.assessment;
        const proposal = assessment?.result?.proposal;
        if (proposal?.severity_explanation) {
          const reviewed =
            updated.reviewedSeverity ?? updated.triage?.review?.severity;
          setReports((rows) =>
            rows.map((row) =>
              row.id === assessmentId &&
              row.version <= updated.version &&
              row.queueSeverity?.source !== "reviewed"
                ? {
                    ...row,
                    ...updated,
                    queueSeverity: {
                      severity: reviewed ?? proposal.proposed_severity,
                      source: reviewed ? "reviewed" : "suggested",
                    },
                  }
                : row,
            ),
          );
        }
        setDetail((current) =>
          current?.id === assessmentId && current.version === assessmentVersion
            ? { ...current, ...updated }
            : current,
        );
      })
      .catch(() => {
        // An older backend or unavailable analysis must leave the ticket usable.
      })
      .finally(() => {
        if (active) setAssessmentLoading(false);
      });
    return () => {
      active = false;
    };
  }, [assessmentId, assessmentVersion]);
  const detailRequestGeneration = useRef(0);

  useEffect(() => {
    if (!severityEditorId || detail?.id !== severityEditorId) return;
    const editor = document.getElementById("severity-editor");
    editor?.scrollIntoView?.({ behavior: "smooth", block: "center" });
    editor?.focus();
    setSeverityEditorId(null);
  }, [severityEditorId, detail?.id]);

  async function confirmSeverity(report: Report) {
    const suggested =
      report.queueSeverity?.severity ??
      report.assessment?.result?.proposal.proposed_severity ??
      report.triage?.result?.proposal.proposed_severity;
    if (!suggested || ["loading", "unassessed"].includes(suggested)) return;
    setSeveritySaving(report.id);
    setError("");
    try {
      const updated = await request<Report>(
        "/reports/" + encodeURIComponent(report.id) + "/severity-review",
        "POST",
        {
          expectedVersion: report.version,
          severity: suggested,
        },
      );
      setReports((rows) =>
        rows.map((row) =>
          row.id === updated.id
            ? {
                ...row,
                ...updated,
                queueSeverity: { severity: suggested, source: "reviewed" },
              }
            : row,
        ),
      );
      setDetail((current) =>
        current?.id === updated.id ? { ...current, ...updated } : current,
      );
      setMessage("Severity confirmed and saved.");
    } catch (error) {
      setError((error as Error).message);
    } finally {
      setSeveritySaving(null);
    }
  }

  function severityActions(report: Report) {
    const reviewed =
      report.reviewedSeverity ??
      report.triage?.review?.severity ??
      (report.queueSeverity?.source === "reviewed"
        ? report.queueSeverity.severity
        : undefined);
    if (reviewed)
      return (
        <small className="severity-confirmed">
          <Icon name="check" size={14} /> Confirmed
        </small>
      );
    const suggested =
      report.queueSeverity?.severity ??
      report.assessment?.result?.proposal.proposed_severity ??
      report.triage?.result?.proposal.proposed_severity;
    return (
      <span className="severity-actions">
        {suggested && !["loading", "unassessed"].includes(suggested) && (
          <button
            type="button"
            aria-label={`Confirm severity for ${report.id}`}
            title="Confirm and save severity"
            disabled={busy || severitySaving !== null}
            onClick={() => void confirmSeverity(report)}
          >
            <Icon name="check" size={15} />
          </button>
        )}
        <button
          type="button"
          aria-label={`Change severity for ${report.id}`}
          title="Assign a different severity"
          disabled={busy || severitySaving !== null}
          onClick={() => {
            setSeverityEditorId(report.id);
            if (detail?.id !== report.id) void open(report.id);
          }}
        >
          <Icon name="close" size={15} />
        </button>
      </span>
    );
  }

  async function open(id: string) {
    const generation = ++detailRequestGeneration.current;
    setLoading(true);
    setError("");
    setDetail(null);
    setConfirm(false);
    setReason("");
    setNote("");
    setMessage("");
    try {
      const r = await request<Report>(
        "/reports/" + encodeURIComponent(id) + "?view=admin",
      );
      if (generation !== detailRequestGeneration.current) return;
      setDetail(r);
      setTeam(r.assignment?.team ?? "security");
      setReviewer(r.assignment?.reviewer ?? "");
      setNewStatus(r.status === "escalated" ? "in_review" : r.status);
    } catch (e) {
      if (generation === detailRequestGeneration.current) {
        setError((e as Error).message);
      }
    } finally {
      if (generation === detailRequestGeneration.current) setLoading(false);
    }
  }
  useEffect(() => {
    if (!noticeTicket || page !== "reports" || status || type) return;
    setNoticeTicket(null);
    void open(noticeTicket);
  }, [noticeTicket, page, status, type]);
  async function mutate(kind: string, body: Record<string, unknown>) {
    if (!detail) return;
    setBusy(true);
    setError("");
    setMessage("");
    try {
      setDetail(
        await request<Report>(
          "/reports/" + detail.id + "/" + kind,
          ["status", "assignment"].includes(kind) ? "PATCH" : "POST",
          { expectedVersion: detail.version, ...body },
        ),
      );
      setConfirm(false);
      setNote("");
      setReason("");
      setMessage("Change saved and audited.");
      await load();
    } catch (e) {
      setError((e as Error).message);
    } finally {
      setBusy(false);
    }
  }
  return (
    <>
      <aside
        className={"sidebar" + (collapsed ? " collapsed" : "")}
        aria-label="Workspace navigation"
      >
        <a className="brand" href="#reports" aria-label="Anuvach incident desk">
          <img
            className="logo"
            src={"/anuvach-logo.png"}
            alt=""
            width={46}
            height={46}
          />
        </a>
        <button
          className="nav-toggle"
          aria-expanded={!collapsed}
          aria-controls="workspace-navigation"
          onClick={() => setCollapsed(!collapsed)}
          aria-label={collapsed ? "Expand navigation" : "Collapse navigation"}
        >
          {collapsed ? "☰" : "←"}
        </button>
        <p className="nav-label">WORKSPACE</p>
        <nav id="workspace-navigation" aria-label="Report views">
          <button
            className={page === "dashboard" ? "nav-item active" : "nav-item"}
            aria-current={page === "dashboard" ? "page" : undefined}
            aria-label={t("dashboard")}
            title={t("dashboard")}
            onClick={() => navigate("dashboard")}
          >
            <MaterialNavIcon name="dashboard" />
            <span>{t("dashboard")}</span>
          </button>
          <div className="report-nav-row">
            <button
              className={
                page === "reports" && status === ""
                  ? "nav-item active"
                  : "nav-item"
              }
              aria-current={
                page === "reports" && status === "" ? "page" : undefined
              }
              onClick={() => {
                navigate("reports");
                setStatus("");
              }}
            >
              <MaterialNavIcon name="reports" />
              <span>{t("allReports")}</span>
            </button>
            <button
              className="report-group-toggle"
              aria-label={
                reportsExpanded
                  ? "Collapse report views"
                  : "Expand report views"
              }
              aria-expanded={reportsExpanded}
              aria-controls="report-subnav"
              onClick={() => setReportsExpanded(!reportsExpanded)}
            >
              {reportsExpanded ? "⌃" : "⌄"}
            </button>
          </div>
          <div
            id="report-subnav"
            hidden={!reportsExpanded}
            className="report-subnav"
            role="group"
            aria-label="All reports views"
          >
            <button
              className={
                page === "reports" && status === "in_review"
                  ? "nav-item active"
                  : "nav-item"
              }
              aria-current={
                page === "reports" && status === "in_review"
                  ? "page"
                  : undefined
              }
              onClick={() => {
                navigate("reports");
                setStatus("in_review");
              }}
            >
              <MaterialNavIcon name="review" />
              <span>{t("inReview")}</span>
            </button>
            <button
              className={
                page === "reports" && status === "escalated"
                  ? "nav-item active"
                  : "nav-item"
              }
              aria-current={
                page === "reports" && status === "escalated"
                  ? "page"
                  : undefined
              }
              onClick={() => {
                navigate("reports");
                setStatus("escalated");
              }}
            >
              <MaterialNavIcon name="escalations" />
              <span>{t("escalations")}</span>
            </button>
            <button
              className={
                page === "reports" && status === "closed"
                  ? "nav-item active"
                  : "nav-item"
              }
              aria-current={
                page === "reports" && status === "closed" ? "page" : undefined
              }
              onClick={() => {
                navigate("reports");
                setStatus("closed");
              }}
            >
              <MaterialNavIcon name="closed" />
              <span>{t("closed")}</span>
            </button>
          </div>
          <button
            className={page === "knowledge" ? "nav-item active" : "nav-item"}
            aria-current={page === "knowledge" ? "page" : undefined}
            aria-label={t("knowledgeBase")}
            title={t("knowledgeBase")}
            onClick={() => navigate("knowledge")}
          >
            <MaterialNavIcon name="knowledge" />
            <span>{t("knowledgeBase")}</span>
          </button>
          <button
            className={page === "policy" ? "nav-item active" : "nav-item"}
            aria-current={page === "policy" ? "page" : undefined}
            aria-label={t("policyRecommendations")}
            title={t("policyRecommendations")}
            onClick={() => navigate("policy")}
          >
            <MaterialNavIcon name="policy" />
            <span>{t("policyRecommendations")}</span>
          </button>
        </nav>
        <div className="sidebar-preferences">
          <LanguagePicker />
          {onSignOut && (
            <button
              className="sidebar-sign-out"
              onClick={() => {
                clearAssistantHistory();
                onSignOut();
              }}
            >
              {t("signOut")}
            </button>
          )}
        </div>
      </aside>

      <main
        id="workspace"
        className="page-dashboard isolated-workspace"
        data-view={page}
      >
        <div className="intro">
          <div>
            <h1 className="page-heading">
              {t(
                page === "knowledge"
                  ? "knowledgeBase"
                  : page === "policy"
                    ? "policyRecommendations"
                    : "workspaceTitle",
              )}
            </h1>
          </div>
          <div className="workspace-actions">
            <IncidentNotifications
              load={loadNotices}
              openReport={(id) => {
                setStatus("");
                setType("");
                setDashboardRange(null);
                setNoticeTicket(id);
                if (!status && !type) void load();
                void navigate("reports");
              }}
            />
            <ThemePicker />
            {page === "dashboard" && (
              <button
                className="dashboard-reports-link"
                onClick={() => {
                  setStatus("");
                  setDashboardRange(null);
                  navigate("reports");
                }}
              >
                {t("viewReports")} <Icon name="arrow" size={16} />
              </button>
            )}
            {page !== "knowledge" && page !== "policy" && (
              <button
                className="refresh-button"
                onClick={() => void load()}
                disabled={loading}
              >
                <Icon name="refresh" size={18} />
                {t("refreshQueue")}
              </button>
            )}
          </div>
        </div>
        <div
          id="dashboard"
          className="dashboard-page"
          hidden={page !== "dashboard"}
          inert={page !== "dashboard"}
        >
          <AnalyticsOverview
            data={overview}
            loading={overviewLoading}
            days={days}
            type={type}
            onDays={(value) => {
              setDashboardRange(null);
              setDays(value);
            }}
            onType={(value) => {
              setDashboardRange(null);
              setType(value);
            }}
            onStatus={(next, category) => {
              setDashboardRange(null);
              navigate("reports");
              setStatus(next);
              if (category) setType(category);
            }}
            onPeriod={(start, end) => {
              setDashboardRange({ start, end });
              setQueuePage(0);
              setDetail(null);
              navigate("reports");
            }}
          />
        </div>
        <div
          id="reports"
          className="reports-page"
          hidden={page !== "reports"}
          inert={page !== "reports"}
        >
          {error && (
            <div role="alert" className="error">
              {error}{" "}
              <button
                onClick={() => (detail ? void open(detail.id) : void load())}
              >
                Retry / refresh
              </button>
            </div>
          )}
          {message && <p role="status">{message}</p>}
          <div
            className={
              "workspace analytics-workspace" + (detail ? " has-detail" : "")
            }
          >
            <section className="panel queue" id="report-queue">
              <h2>
                {t("reportQueue")}{" "}
                <span className="count">{scopedReports.length}</span>
              </h2>
              <div className="filters">
                <label>
                  {t("status")}
                  <select
                    aria-label={t("status")}
                    value={status}
                    onChange={(e) => setStatus(e.target.value)}
                  >
                    <option value="">{t("allStatuses")}</option>
                    <option value="open">{t("allOpen")}</option>
                    {statuses.map((s) => (
                      <option key={s} value={s}>
                        {statusLabel(s)}
                      </option>
                    ))}
                  </select>
                </label>
                <label>
                  {t("incidentType")}
                  <select
                    aria-label={t("incidentType")}
                    value={type}
                    onChange={(e) => {
                      setDashboardRange(null);
                      setType(e.target.value);
                    }}
                  >
                    <option value="">{t("allTypes")}</option>
                    {incidentGroups.map((group) => (
                      <option key={group} value={`group:${group}`}>
                        {enumLabel(`group:${group}`)}
                      </option>
                    ))}
                    {incidentCategories.map((t) => (
                      <option key={t} value={t}>
                        {enumLabel(t)}
                      </option>
                    ))}
                  </select>
                </label>
              </div>
              {(status || type || dashboardRange) && (
                <p className="queue-scope-note">
                  Showing {status ? statusLabel(status) : t("allStatuses")} ·{" "}
                  {type ? enumLabel(type) : t("allTypes")}
                  {dashboardRange &&
                    ` · ${dashboardRange.start} to ${dashboardRange.end} UTC`}
                  <button
                    className="queue-reset"
                    onClick={() => {
                      setStatus("");
                      setType("");
                      setDashboardRange(null);
                    }}
                  >
                    {t("clearFilters")}
                  </button>
                </p>
              )}
              {loading && <p role="status">{t("loadingReports")}</p>}
              {!loading && !scopedReports.length && !error && (
                <p>{t("emptyReports")}</p>
              )}
              <div className="table-scroll">
                <table>
                  <thead>
                    <tr>
                      <th>{t("issueDescription")}</th>
                      <th title="Receipt times use your browser’s local time zone">
                        {t("ticketReceived")}
                      </th>
                      <th>{t("type")}</th>
                      <th>{t("status")}</th>
                      <th>{t("queueSeverity")}</th>
                      <th>{t("assignment")}</th>
                      <th>{t("elapsed")}</th>
                    </tr>
                  </thead>
                  <tbody>
                    {visibleReports.map((r) => {
                      const severity = r.queueSeverity;
                      const value =
                        severity?.severity as keyof typeof severityLabels;
                      return (
                        <tr
                          key={r.id}
                          className={
                            detail?.id === r.id ? "selected" : undefined
                          }
                        >
                          <td className="queue-description">
                            <span dir="auto" title={description(r)}>
                              {description(r)}
                            </span>
                          </td>
                          <td>
                            <button
                              className="ticket"
                              aria-label={r.id}
                              title={r.id}
                              onClick={() => void open(r.id)}
                            >
                              <span className="ticket-icon">
                                <Icon name="reports" size={16} />
                              </span>{" "}
                              ANV-…{r.id.slice(-8)}
                            </button>
                            <small>
                              {new Date(r.createdAt).toLocaleString()}
                            </small>
                          </td>
                          <td>
                            {enumLabel(
                              r.incidentCategory ?? r.facts.incidentType,
                            )}
                          </td>
                          <td>
                            <span className={"badge status-" + r.status}>
                              {r.autoClosure
                                ? "Automatically closed"
                                : statusLabel(r.status)}
                            </span>
                          </td>
                          <td className="queue-severity-cell">
                            <div className="queue-severity-line">
                              <span
                                className={`badge queue-severity severity-${severity?.severity ?? "unassessed"}`}
                              >
                                {severity?.severity === "loading"
                                  ? "Loading…"
                                  : t(
                                      severityLabels[value] ??
                                        "severityUnassessed",
                                    )}
                              </span>
                              {severityActions(r)}
                            </div>
                            {severity?.source === "suggested" && (
                              <small className="muted">AI suggestion</small>
                            )}
                            {r.assessmentFailure && (
                              <small className="muted">
                                {r.assessmentFailure === "not_configured"
                                  ? "Analysis not configured"
                                  : "Analysis unavailable"}
                              </small>
                            )}
                          </td>
                          <td>
                            {r.assignment?.team
                              ? enumLabel(r.assignment.team)
                              : t("unassigned")}
                            {r.assignment?.reviewer && (
                              <small>{r.assignment.reviewer}</small>
                            )}
                          </td>
                          <td>
                            <span title="Time since receipt, including time after closure">
                              {elapsedSince(r.createdAt)}
                            </span>
                          </td>
                        </tr>
                      );
                    })}
                  </tbody>
                </table>
              </div>
              {scopedReports.length > 0 && (
                <div className="queue-pagination">
                  <span>
                    Showing {effectivePage * pageSize + 1}–
                    {Math.min(
                      (effectivePage + 1) * pageSize,
                      scopedReports.length,
                    )}{" "}
                    of {scopedReports.length}
                  </span>
                  <div>
                    <button
                      aria-label="Previous reports"
                      disabled={effectivePage === 0}
                      onClick={() => setQueuePage(effectivePage - 1)}
                    >
                      ← Previous
                    </button>
                    <button
                      aria-label="Next reports"
                      disabled={
                        (effectivePage + 1) * pageSize >= scopedReports.length
                      }
                      onClick={() => setQueuePage(effectivePage + 1)}
                    >
                      Next →
                    </button>
                  </div>
                </div>
              )}
            </section>
            <section className="panel detail" aria-label={t("reportDetail")}>
              {detail && (
                <>
                  <div className="detail-top">
                    <h2>{t("reportDetail")}</h2>
                    <button
                      onClick={() => void open(detail.id)}
                      disabled={busy}
                    >
                      {t("refreshDetail")}
                    </button>
                  </div>
                  <p className="id">{detail.id}</p>
                  <p>
                    <span className={"badge status-" + detail.status}>
                      {statusLabel(detail.status)}
                    </span>
                  </p>
                  <small>
                    Received {new Date(detail.createdAt).toLocaleString()}
                    <br />
                    Updated {new Date(detail.updatedAt).toLocaleString()}
                  </small>
                  {detail.autoClosure && (
                    <p>
                      <strong>Automatically closed.</strong>{" "}
                      {detail.autoClosure.reason}
                    </p>
                  )}
                  <GroundedAssessment
                    triage={detail.triage}
                    assessment={detail.assessment}
                    loading={assessmentLoading}
                    failure={detail.assessmentFailure}
                    severityActions={severityActions(detail)}
                    reviewedSeverity={
                      detail.reviewedSeverity ?? detail.triage?.review?.severity
                    }
                    language={locale}
                    translate={translateAssessment}
                  />
                  <TicketJourney report={detail} />
                  <section
                    className="reported-facts"
                    aria-labelledby="reported-facts-heading"
                  >
                    <h3 id="reported-facts-heading">
                      <Icon name="message" size={18} />
                      {t("employeeStatements")}
                    </h3>
                    <p className="statement" dir="auto">
                      {description(detail)}
                    </p>
                    <dl>
                      <dt>{t("reportLanguage")}</dt>
                      <dd>{detail.facts.language}</dd>
                      <dt>{t("incidentType")}</dt>
                      <dd>
                        {enumLabel(
                          detail.incidentCategory ?? detail.facts.incidentType,
                        )}
                      </dd>
                      {detail.incidentCategory &&
                        detail.incidentCategory !==
                          detail.facts.incidentType && (
                          <>
                            <dt>{t("reportedIncidentType")}</dt>
                            <dd>{enumLabel(detail.facts.incidentType)}</dd>
                          </>
                        )}
                      <dt>{t("appName")}</dt>
                      <dd>{detail.facts.appName || t("notSupplied")}</dd>
                      <dt>{t("evidenceNotes")}</dt>
                      <dd>{detail.facts.evidenceNotes || t("notSupplied")}</dd>
                      {workDetailKeys.map(
                        (key) =>
                          detail.facts.workDetails?.[key] && (
                            <Fragment key={key}>
                              <dt>{t(`work_${key}`)}</dt>
                              <dd dir="auto">
                                {detail.facts.workDetails[key]}
                              </dd>
                            </Fragment>
                          ),
                      )}
                    </dl>
                    <h3>
                      <Icon name="shield" size={18} />
                      {t("deviceObservations")}
                    </h3>
                    {!detail.facts.observations.length ? (
                      <p>{t("noChecks")}</p>
                    ) : (
                      detail.facts.observations.map((o, i) => (
                        <p key={i}>
                          {label(o.check)}:{" "}
                          {o.value ? "configured" : "not configured"}
                          <br />
                          <small>
                            {o.platform} · {o.source} · {o.checkedAt}
                          </small>
                        </p>
                      ))
                    )}
                    <p className="muted">
                      Client-reported observations do not establish remote
                      access, compromise, or permission use.
                    </p>
                  </section>
                  <fieldset disabled={busy}>
                    <legend>{t("adminActions")}</legend>
                    <div id="severity-review-section">
                      <SeverityReview
                        key={`${detail.id}:${detail.version}:${detail.assessment?.result?.proposal.proposed_severity ?? ""}`}
                        severity={
                          detail.reviewedSeverity ??
                          detail.triage?.review?.severity ??
                          detail.assessment?.result?.proposal
                            .proposed_severity ??
                          detail.triage?.result?.proposal.proposed_severity
                        }
                        save={(severity) =>
                          void mutate("severity-review", { severity })
                        }
                      />
                    </div>
                    {detail.triage && (
                      <TriageReview
                        key={`${detail.id}:${detail.version}:${detail.assessment?.result?.proposal.proposed_severity ?? ""}`}
                        triage={detail.triage}
                        reviewedSeverity={detail.reviewedSeverity}
                        assessedSeverity={
                          detail.assessment?.result?.proposal.proposed_severity
                        }
                        automaticallyClosed={!!detail.autoClosure}
                        save={(review) => void mutate("triage-review", review)}
                      />
                    )}
                    <form
                      onSubmit={(e) => {
                        e.preventDefault();
                        void mutate("status", { status: newStatus });
                      }}
                    >
                      <label>
                        {t("newStatus")}
                        <select
                          aria-label={t("newStatus")}
                          value={newStatus}
                          onChange={(e) => setNewStatus(e.target.value)}
                        >
                          {statuses
                            .filter((s) => s !== "escalated")
                            .map((s) => (
                              <option key={s} value={s}>
                                {statusLabel(s)}
                              </option>
                            ))}
                        </select>
                      </label>
                      <button>{t("saveStatus")}</button>
                      {["in_review", "awaiting_employee", "escalated"].includes(
                        detail.status,
                      ) && (
                        <button
                          type="button"
                          disabled={busy}
                          onClick={() =>
                            void mutate("status", { status: "closed" })
                          }
                        >
                          {t("closeReport")}
                        </button>
                      )}
                    </form>
                    <form
                      onSubmit={(e) => {
                        e.preventDefault();
                        void mutate("assignment", { team, reviewer });
                      }}
                    >
                      <label>
                        {t("responsibleTeam")}
                        <select
                          aria-label={t("responsibleTeam")}
                          value={team}
                          onChange={(e) => setTeam(e.target.value)}
                        >
                          <option value="security">{t("security")}</option>
                          <option value="data_protection">
                            {t("dataProtection")}
                          </option>
                        </select>
                      </label>
                      <label>
                        {t("reviewer")}
                        <input
                          maxLength={100}
                          value={reviewer}
                          onChange={(e) => setReviewer(e.target.value)}
                        />
                      </label>
                      <button>{t("saveAssignment")}</button>
                    </form>
                    <form
                      onSubmit={(e) => {
                        e.preventDefault();
                        void mutate("notes", { text: note });
                      }}
                    >
                      <label>
                        {t("adminNote")}
                        <textarea
                          required
                          maxLength={5000}
                          value={note}
                          onChange={(e) => setNote(e.target.value)}
                        />
                      </label>
                      <button>{t("addNote")}</button>
                    </form>
                    <form
                      onSubmit={(e) => {
                        e.preventDefault();
                        setConfirm(true);
                      }}
                    >
                      <label>
                        {t("escalationDecision")}
                        <select
                          aria-label={t("escalationDecision")}
                          value={decision}
                          onChange={(e) => setDecision(e.target.value)}
                        >
                          <option value="escalate">
                            {t("escalateForReview")}
                          </option>
                          <option value="do_not_escalate">
                            {t("doNotEscalate")}
                          </option>
                        </select>
                      </label>
                      <label>
                        {t("decisionReason")}
                        <textarea
                          required
                          minLength={3}
                          maxLength={5000}
                          value={reason}
                          onChange={(e) => setReason(e.target.value)}
                        />
                      </label>
                      <button>{t("reviewEscalation")}</button>
                    </form>
                  </fieldset>
                </>
              )}
            </section>
          </div>
        </div>

        {page === "knowledge" && <KnowledgeBase request={request} />}
        {page === "policy" && (
          <PolicyRecommendations
            request={request}
            openKnowledge={() => void navigate("knowledge")}
            openTicket={(id) => {
              setStatus("");
              setType("");
              setDashboardRange(null);
              setNoticeTicket(id);
              if (!status && !type) void load();
              void navigate("reports");
            }}
          />
        )}
      </main>
      <WebsiteAssistant
        openTicket={(id) => {
          setStatus("");
          setType("");
          setDashboardRange(null);
          setNoticeTicket(id);
          if (!status && !type) void load();
          void navigate("reports");
        }}
        ask={async (message, history) => {
          const result = await request<{ reply: string; source?: string }>(
            "/admin/assistant",
            "POST",
            {
              message,
              history,
              view: page === "dashboard" ? "dashboard" : "reports",
              language: locale,
              scope: {
                days: Number(days),
                ...(type
                  ? type.startsWith("group:")
                    ? { group: type.slice(6) }
                    : { category: type }
                  : {}),
                ...(page === "reports" && status ? { status } : {}),
              },
              ...(page === "reports" && detail ? { ticketId: detail.id } : {}),
            },
          );
          return { text: result.reply, source: result.source };
        }}
        voice={{
          start: async (language) =>
            (
              await request<{ id: string }>("/admin/assistant/voice", "POST", {
                language,
              })
            ).id,
          poll: async (id, frames, end) =>
            (
              await request<{ events: VoiceEvent[] }>(
                `/admin/assistant/voice/${encodeURIComponent(id)}`,
                "POST",
                { frames, end },
              )
            ).events,
          stop: async (id) => {
            await request<unknown>(
              `/admin/assistant/voice/${encodeURIComponent(id)}`,
              "DELETE",
              {},
            ).catch(() => undefined);
          },
        }}
      />
      {confirm && detail && (
        <div className="modal-backdrop">
          <section
            role="dialog"
            aria-modal="true"
            aria-labelledby="confirm-title"
            className="panel modal"
          >
            <h2 id="confirm-title">{t("confirmEscalation")}</h2>
            <p>{detail.id}</p>
            <p>
              {label(decision)}: {reason}
            </p>
            <p>{t("decisionAudited")}</p>
            <button autoFocus disabled={busy} onClick={() => setConfirm(false)}>
              {t("cancel")}
            </button>{" "}
            <button
              disabled={busy}
              onClick={() =>
                void mutate("escalations", {
                  decision,
                  reason,
                  confirmed: true,
                })
              }
            >
              {t("confirmDecision")}
            </button>
          </section>
        </div>
      )}
    </>
  );
}

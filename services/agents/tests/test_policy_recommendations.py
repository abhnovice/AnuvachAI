from pathlib import Path

from anuvach_agents.policy_recommendations import (
    Recommendation,
    RecommendationResult,
    keep_supported,
    policy_context,
)
from anuvach_agents.reporting_agent import DETAILS_TO_GATHER, build_reporting_agent

SOPS = Path(__file__).resolve().parents[3] / "docs" / "Grounding_Sources" / "company"


def recommendation(ids):
    return Recommendation(
        title="Lost laptops at client sites",
        priority="high",
        change_type="add_section",
        policy_title="lost-or-stolen-device-sop.md",
        section="Report a lost or stolen laptop, phone or device",
        finding="Three laptops were lost at client sites.",
        proposed_text="## Client sites\nKeep laptops locked away.",
        details_to_gather=["The client site name"],
        evidence_ticket_ids=ids,
    )


def test_recommendations_keep_only_tickets_the_model_was_given():
    result = RecommendationResult(
        summary="One gap.",
        recommendations=[recommendation(["ANV-1", "ANV-9", "ANV-1"]), recommendation(["ANV-7"])],
    )
    kept = keep_supported(result, {"ANV-1", "ANV-2"})
    assert len(kept.recommendations) == 1
    assert kept.recommendations[0].evidence_ticket_ids == ["ANV-1"]


def test_policy_context_lists_titles_and_sections():
    text = policy_context([{
        "title": "lost-or-stolen-device-sop.md",
        "sections": [{"heading": "Report a lost device", "text": "Report it in the app."}],
    }])
    assert "# lost-or-stolen-device-sop.md" in text
    assert "## Report a lost device\nReport it in the app." in text
    assert policy_context([]) == "No company policies are available."


def test_company_sops_ask_for_details_instead_of_an_extension():
    files = sorted(SOPS.glob("*.md"))
    assert len(files) == 12
    for path in files:
        text = path.read_text()
        assert "4417" not in text, path.name
        assert "Details to gather for the report:" in text, path.name
        assert "Anuvach app" in text, path.name


def test_agent_asks_for_sop_details_and_puts_them_in_the_ticket():
    def search_policy(query: str) -> dict:
        """Search policy."""
        return {}

    def prepare_ticket(description: str) -> dict:
        """Prepare a ticket."""
        return {}

    def update_draft_unknowns(unknowns: list[str]) -> dict:
        """Update unknowns."""
        return {}

    voice = build_reporting_agent(
        spoken_language="Hindi", draft_tool=prepare_ticket, policy_tool=search_policy,
    )
    text = build_reporting_agent(
        "gemini-3.8-flash", draft_tool=update_draft_unknowns,
        ticket_draft_tool=prepare_ticket, policy_tool=search_policy,
    )
    for agent in (voice, text):
        assert DETAILS_TO_GATHER in agent.instruction
        assert "evidence_notes" in agent.instruction
    # Without the policy search there is no SOP to read the details from.
    plain = build_reporting_agent(spoken_language="Hindi", draft_tool=prepare_ticket)
    assert DETAILS_TO_GATHER not in plain.instruction

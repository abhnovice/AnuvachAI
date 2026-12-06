"""The reporting agent on Agent Runtime must behave like the backend's own agent."""

import pytest

pytest.importorskip("agentplatform")

from anuvach_agents.reporting_agent import build_reporting_agent  # noqa: E402
from reporting_runtime import agent as runtime  # noqa: E402


async def search_policy(question: str) -> dict:
    return {"ok": True}


def local_agent(language_name, drafts, preview=True):
    """How workbench.py builds the voice agent for the app."""
    def tool(name):
        def fn():
            return {}
        fn.__name__ = name
        return fn

    return build_reporting_agent(
        spoken_language=language_name,
        draft_tool=tool("prepare_ticket") if drafts else None,
        chat_title_tool=tool("name_chat") if drafts else None,
        end_voice_tool=tool("end_voice") if preview else None,
        device_review_tool=tool("request_device_review") if drafts else None,
        policy_tool=search_policy,
    )


@pytest.mark.parametrize("drafts", [True, False])
def test_live_agent_matches_the_app_agent(drafts):
    remote = runtime.live_agent(
        {"language": "hi", "preview": True, "ticket_draft": drafts}, search_policy, {}
    )
    local = local_agent("Hindi", drafts)
    assert remote.instruction == local.instruction
    assert remote.model == "gemini-3.8-live"
    assert [t.__name__ for t in remote.tools] == [t.__name__ for t in local.tools]


def test_ticket_rule_matches_the_app_agent():
    turn = {"has_attachment": True}
    prepare = runtime.ticket_tool(turn)
    args = dict(description="Caller asked for my OTP code", app_name="", evidence_notes="",
                incident_type="support_call", unknowns=[])
    assert "error" in prepare(**args)
    turn["has_attachment"] = False
    assert prepare(**args)["draft"]["incident_type"] == "support_call"
    assert "error" in prepare(**{**args, "description": "short"})


def test_live_settings_match_the_app():
    config = runtime.live_run_config({"language": "pa", "voice": "male", "preview": True})
    assert config.session_resumption is not None
    assert config.history_config.initial_history_in_client_content is True
    assert config.input_audio_transcription.language_codes == ["pa"]
    assert config.speech_config.voice_config.prebuilt_voice_config.voice_name == "Charon"
    assert config.save_live_blob is False


def test_text_agent_uses_the_same_instruction_and_knowledge_search():
    app = runtime.build_runtime()
    agent = app._tmpl_attrs["agent"]
    assert agent.instruction == build_reporting_agent(policy_tool=search_policy).instruction
    assert [t.__name__ for t in agent.tools] == ["search_policy"]
    assert agent.model.model == "gemini-3.8-flash"

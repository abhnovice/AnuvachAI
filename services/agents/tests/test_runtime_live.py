import asyncio
import json

from google.genai import types

from anuvach_agents.runtime_live import RemoteLive, _endpoint


class FakeSocket:
    def __init__(self, replies):
        self.sent = []
        self.replies = replies
        self.closed = False

    async def send(self, message):
        self.sent.append(json.loads(message))

    async def close(self):
        self.closed = True

    def __aiter__(self):
        return self._iter()

    async def _iter(self):
        for reply in self.replies:
            await asyncio.sleep(0)
            yield json.dumps(reply)


def test_remote_live_sends_setup_and_inputs_and_yields_adk_events():
    async def run():
        socket = FakeSocket([
            {"bidiStreamOutput": {
                "author": "employee_reporting_agent",
                "outputTranscription": {"text": "Namaste", "finished": True},
            }},
            {"bidiStreamOutput": {"turnComplete": True}},
        ])

        async def connector(engine):
            return socket

        engine = "projects/p/locations/us-central1/reasoningEngines/1"
        live = await RemoteLive.connect(engine, {"language": "hi"}, connector=connector)
        live.send_realtime(types.Blob(data=b"\x01\x00", mime_type="audio/pcm;rate=16000"))
        live.send_realtime(types.Blob(data=b"img", mime_type="image/png"))
        live.send_content(types.Content(role="user", parts=[types.Part.from_text(text="hi")]))
        live.send_audio_stream_end()
        events = [event async for event in live.events()]
        await asyncio.sleep(0.01)
        return socket, events, engine

    socket, events, engine = asyncio.run(run())
    assert socket.sent[0] == {"setup": {"name": engine, "class_method": "bidi_stream_query"}}
    assert socket.sent[1] == {"bidi_stream_input": {"setup": {"language": "hi"}}}
    inputs = [message["bidi_stream_input"] for message in socket.sent[2:]]
    assert inputs[0] == {"audio": "AQA="}
    assert inputs[1] == {"image": {"mime_type": "image/png", "data": "aW1n"}}
    assert inputs[2] == {"text": "hi"}
    assert inputs[3] == {"audio_end": True}
    assert events[0].output_transcription.text == "Namaste"
    assert events[1].turn_complete is True
    assert socket.closed


def test_endpoint_uses_the_engine_region():
    assert _endpoint("projects/p/locations/europe-west4/reasoningEngines/9").startswith(
        "wss://europe-west4-aiplatform.googleapis.com/ws/"
    )


def test_text_turn_sends_the_app_turn_and_maps_the_result():
    from anuvach_agents.runtime_live import runtime_text_turn

    sent = []

    async def post(body):
        sent.append(body)
        return {"output": {"ok": True, "reply": "Do not share it.", "unknowns": ["when"],
                           "ticket_draft": None}}

    result = asyncio.run(runtime_text_turn(
        "projects/p/locations/us-central1/reasoningEngines/1", "integration-1", "hi", "OTP?",
        [{"speaker": "employee", "text": "A call"}], allow_ticket_draft=False,
        attachment=("image/png", b"img"), post=post,
    ))
    assert result == ("Do not share it.", ["when"], None)
    assert sent[0]["class_method"] == "app_turn"
    assert sent[0]["input"]["attachment"] == {"mime_type": "image/png", "data": "aW1n"}
    assert sent[0]["input"]["context"] == [{"speaker": "employee", "text": "A call"}]


def test_text_turn_returns_none_so_the_backend_falls_back():
    from anuvach_agents.runtime_live import runtime_text_turn

    async def failing(body):
        raise TimeoutError

    async def empty(body):
        return {"output": {"ok": False, "error": "model_event_failed"}}

    for post in (failing, empty):
        assert asyncio.run(runtime_text_turn(
            "projects/p/locations/us-central1/reasoningEngines/1", "s", "en", "hi", None,
            allow_ticket_draft=False, attachment=None, post=post,
        )) is None

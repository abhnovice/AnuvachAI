import { useEffect, useRef, useState } from "react";

// Talks to the Security Desk on Gemini Live through the API's polling relay
// (Firebase Hosting cannot carry WebSockets). Microphone audio goes up as 16 kHz
// 16-bit PCM in 100 ms frames; the agent's 24 kHz PCM is played as it arrives.

export type VoiceEvent = {
  type?: string;
  state?: string;
  role?: string;
  text?: string;
  partial?: boolean;
  data?: string;
  mime_type?: string;
  message?: string;
};

export type VoiceTransport = {
  start: (language: string) => Promise<string>;
  poll: (id: string, frames: string[], end: boolean) => Promise<VoiceEvent[]>;
  stop: (id: string) => Promise<void>;
};

export type VoiceState =
  "off" | "connecting" | "listening" | "speaking" | "checking";

const FRAME_SAMPLES = 1600;
const POLL_MS = 120;

function toBase64(bytes: Uint8Array) {
  let binary = "";
  for (let i = 0; i < bytes.length; i += 0x8000)
    binary += String.fromCharCode(...bytes.subarray(i, i + 0x8000));
  return btoa(binary);
}

function fromBase64(data: string) {
  const binary = atob(data);
  const bytes = new Uint8Array(binary.length);
  for (let i = 0; i < binary.length; i++) bytes[i] = binary.charCodeAt(i);
  return bytes;
}

/** Downsamples float audio to 16 kHz 16-bit little-endian PCM. */
export function toPcm16k(input: Float32Array, rate: number): Int16Array {
  const ratio = rate / 16000;
  const length = Math.floor(input.length / ratio);
  const output = new Int16Array(length);
  for (let i = 0; i < length; i++) {
    const start = Math.floor(i * ratio);
    const end = Math.max(start + 1, Math.floor((i + 1) * ratio));
    let sum = 0;
    for (let j = start; j < end && j < input.length; j++) sum += input[j];
    const sample = Math.max(-1, Math.min(1, sum / (end - start)));
    output[i] = sample < 0 ? sample * 0x8000 : sample * 0x7fff;
  }
  return output;
}

export function useDeskVoice({
  transport,
  language,
  onTurn,
}: {
  transport?: VoiceTransport;
  language: string;
  onTurn: (role: "user" | "assistant", text: string) => void;
}) {
  const [state, setState] = useState<VoiceState>("off");
  const [caption, setCaption] = useState<{ role: string; text: string } | null>(
    null,
  );
  const [error, setError] = useState<"" | "blocked" | "unavailable">("");
  const session = useRef<{ stop: () => Promise<void> } | null>(null);
  const turnHandler = useRef(onTurn);
  turnHandler.current = onTurn;

  useEffect(() => () => void session.current?.stop(), []);

  async function start() {
    if (!transport || session.current) return;
    setError("");
    setState("connecting");
    let stream: MediaStream;
    try {
      stream = await navigator.mediaDevices.getUserMedia({
        audio: {
          echoCancellation: true,
          noiseSuppression: true,
          channelCount: 1,
        },
      });
    } catch {
      setState("off");
      setError("blocked");
      return;
    }
    let id: string;
    try {
      id = await transport.start(language);
    } catch {
      stream.getTracks().forEach((track) => track.stop());
      setState("off");
      setError("unavailable");
      return;
    }

    const context = new AudioContext();
    const source = context.createMediaStreamSource(stream);
    const processor = context.createScriptProcessor(4096, 1, 1);
    const frames: string[] = [];
    let pcm = new Int16Array(0);
    processor.onaudioprocess = (event) => {
      const chunk = toPcm16k(
        event.inputBuffer.getChannelData(0),
        context.sampleRate,
      );
      const joined = new Int16Array(pcm.length + chunk.length);
      joined.set(pcm);
      joined.set(chunk, pcm.length);
      let offset = 0;
      for (; offset + FRAME_SAMPLES <= joined.length; offset += FRAME_SAMPLES)
        frames.push(
          toBase64(
            new Uint8Array(
              joined.buffer,
              offset * 2,
              FRAME_SAMPLES * 2,
            ).slice(),
          ),
        );
      pcm = joined.slice(offset);
      // Keep at most ~3 s queued if the network stalls.
      if (frames.length > 30) frames.splice(0, frames.length - 30);
    };
    source.connect(processor);
    processor.connect(context.destination);

    let playhead = 0;
    const playing = new Set<AudioBufferSourceNode>();
    let speakingTimer: ReturnType<typeof setTimeout> | undefined;
    const said = { user: "", assistant: "" };
    let active = true;

    const commit = (role: "user" | "assistant", text?: string) => {
      const final = (text ?? said[role]).trim();
      said[role] = "";
      if (final) turnHandler.current(role, final);
      setCaption(null);
    };
    const play = (data: string) => {
      const bytes = fromBase64(data);
      const samples = new Int16Array(
        bytes.buffer,
        0,
        Math.floor(bytes.length / 2),
      );
      if (!samples.length) return;
      const buffer = context.createBuffer(1, samples.length, 24000);
      const channel = buffer.getChannelData(0);
      for (let i = 0; i < samples.length; i++) channel[i] = samples[i] / 0x8000;
      const node = context.createBufferSource();
      node.buffer = buffer;
      node.connect(context.destination);
      playhead = Math.max(playhead, context.currentTime + 0.05);
      node.start(playhead);
      playhead += buffer.duration;
      playing.add(node);
      node.onended = () => playing.delete(node);
      setState("speaking");
    };
    const silence = () => {
      for (const node of playing) node.stop();
      playing.clear();
      playhead = 0;
    };
    const listenAfterPlayback = () => {
      clearTimeout(speakingTimer);
      const wait = Math.max(0, playhead - context.currentTime) * 1000;
      speakingTimer = setTimeout(() => active && setState("listening"), wait);
    };

    const handle = (event: VoiceEvent) => {
      if (event.type === "error") throw new Error("voice");
      if (event.type === "audio" && event.data) {
        if (said.user) commit("user");
        play(event.data);
      } else if (event.type === "transcript" && event.text) {
        const role = event.role === "agent" ? "assistant" : "user";
        if (role === "assistant" && said.user) commit("user");
        if (event.partial) {
          said[role] += event.text;
          setCaption({ role, text: said[role] });
        } else commit(role, event.text);
      } else if (event.state === "interrupted") {
        silence();
        commit("assistant");
        setState("listening");
      } else if (event.state === "checking") {
        if (said.user) commit("user");
        setState("checking");
      } else if (event.state === "listening") {
        commit("user");
        commit("assistant");
        listenAfterPlayback();
      }
    };

    const stop = async () => {
      if (!active) return;
      active = false;
      session.current = null;
      clearTimeout(speakingTimer);
      processor.disconnect();
      source.disconnect();
      stream.getTracks().forEach((track) => track.stop());
      silence();
      commit("user");
      commit("assistant");
      void context.close();
      setState("off");
      await transport.stop(id).catch(() => undefined);
    };
    session.current = { stop };
    setState("listening");

    void (async () => {
      while (active) {
        try {
          const events = await transport.poll(id, frames.splice(0, 8), false);
          if (!active) break;
          events.forEach(handle);
        } catch {
          if (!active) break;
          setError("unavailable");
          await stop();
          break;
        }
        if (frames.length < 2)
          await new Promise((resolve) => setTimeout(resolve, POLL_MS));
      }
    })();
  }

  return {
    available: Boolean(transport),
    state,
    caption,
    error,
    toggle: () =>
      session.current ? void session.current.stop() : void start(),
    stop: () => void session.current?.stop(),
  };
}

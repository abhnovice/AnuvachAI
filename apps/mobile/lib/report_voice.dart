import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'local_features.dart';
import 'l10n/app_localizations.dart';
import 'reporting.dart';

enum VoicePhase {
  idle,
  connecting,
  listening,
  thinking,
  speaking,
  ending,
  error,
}

typedef VoiceView = ({
  VoicePhase phase,
  bool active,
  VoidCallback? microphone,
  VoidCallback? end,
  void Function(String)? sendText,
  String employeePreview,
  String assistantPreview,
  VoidCallback? reviewDraft,
  bool hasDraft,
  bool permissionDenied,
  String? error,
});

class ReportVoice extends StatefulWidget {
  const ReportVoice({
    super.key,
    required this.api,
    required this.language,
    required this.enabled,
    required this.reviewTicket,
    this.conversation,
    this.onTurn,
    this.onDeviceReview,
    this.onTitle,
    this.autoStart = false,
    this.claimWelcome,
    this.contextForVoice,
  });
  final Api api;
  final bool autoStart;
  final bool Function()? claimWelcome;
  final List<Json> Function()? contextForVoice;
  final String language;
  final bool enabled;
  final Future<void> Function(Json, String) reviewTicket;
  final Widget Function(VoiceView voice)? conversation;
  final void Function(String role, String text)? onTurn;
  final ValueChanged<String>? onTitle;
  final Future<String> Function()? onDeviceReview;

  @override
  State<ReportVoice> createState() => _ReportVoiceState();
}

class _ReportVoiceState extends State<ReportVoice>
    with AutomaticKeepAliveClientMixin<ReportVoice>, WidgetsBindingObserver {
  @override
  bool get wantKeepAlive => true;
  static const channel = LocalFeatures.channel;
  static const trace = bool.fromEnvironment('VOICE_TRACE');
  Json? ticketDraft;
  String? ticketLanguage;
  bool openingDraft = false;
  bool suppressReplyAudio = false;
  bool serverTurnComplete = true;
  final clock = Stopwatch();
  WebSocket? socket;
  StreamSubscription<dynamic>? subscription;
  Timer? finishDelay;
  Timer? deadline;
  Object? attempt;
  bool playing = false;
  bool starting = false;
  bool finishing = false;
  bool stopping = false;
  bool closed = false;
  bool startedMic = false;
  bool welcomeOnly = false;
  String? pendingText;
  bool get ready => attempt != null && !starting && socket != null;
  bool preparingMic = false;
  bool finishAfterDrain = false;
  int? lastAudioMs;
  int maxArrivalGapMs = 0;
  int interruptions = 0;
  int? firstCaptureMs;
  int? firstUploadMs;
  String status = '';
  String output = '';
  String partial = '';
  String agentPartial = '';
  bool thinking = false;
  bool voiceError = false;
  bool supportsVoiceCues = false;
  bool supportsVoiceContext = false;
  bool permissionDenied = false;
  bool typedDraftAllowed = false;
  bool typedTurn = false;
  bool checkingDevice = false;
  bool micStoppedForGoodbye = false;

  static final _ticketRequest = RegExp(
    r'^\s*(?:(?:can|could|would) you |please |i (?:want|need) (?:you )?to )*(?:prepare|draft|create|raise|file|open|submit|log) (?:me |a |an |the |this )*(?:security |incident |support )*(?:ticket|report)\b',
    caseSensitive: false,
  );
  static final _deviceRequest = RegExp(
    r'^\s*(?:(?:can|could|would) you |please )*(?:check|review|scan|inspect|run|invoke|open) (?:my |the |android )*(?:accessibility|settings|security settings|device settings|device security|device)\b',
    caseSensitive: false,
  );
  static final _goodbye = RegExp(
    r"^\s*(?:i(?: am|'m) (?:all )?done|that(?: is|'s) all|nothing else|goodbye|bye|stop listening|end (?:the|this) (?:chat|call|session)|(?:thank you|thanks)[,.! ]+(?:goodbye|bye|that(?: is|'s) all))[.! ]*$",
    caseSensitive: false,
  );

  Future<void> runDeviceReview({String? role, String? text}) async {
    final review = widget.onDeviceReview;
    if (review == null || checkingDevice) return;
    setState(() => checkingDevice = true);
    if (role != null && text != null) widget.onTurn?.call(role, text);
    try {
      await stop('');
      if (!mounted || !widget.enabled) return;
      final briefing = await review();
      if (mounted) widget.onTurn?.call('local', briefing);
    } finally {
      if (mounted) setState(() => checkingDevice = false);
    }
  }

  Future<void> stopCaptureForGoodbye() async {
    if (!startedMic || finishing || micStoppedForGoodbye) return;
    setState(() {
      micStoppedForGoodbye = true;
      finishing = true;
      status = 'Finishing the voice turn…';
    });
    deadline?.cancel();
    deadline = Timer(const Duration(seconds: 8), () {
      unawaited(stop('Voice stopped.'));
    });
    try {
      await channel.invokeMethod<void>('stopMic');
    } catch (_) {
      await stop('Voice stopped.');
    }
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    if (widget.autoStart && canRecord) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted &&
            widget.enabled &&
            attempt == null &&
            (widget.claimWelcome?.call() ?? true)) {
          unawaited(start(welcome: true));
        }
      });
    }
  }

  bool get canRecord =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused && attempt != null && !preparingMic) {
      unawaited(stop('Voice paused. Start again or continue with text.'));
    }
  }

  void sendText(String text) {
    if (text.trim().isEmpty || !widget.enabled || stopping || finishing) return;
    if (widget.onDeviceReview != null && _deviceRequest.hasMatch(text)) {
      unawaited(runDeviceReview(role: 'typed', text: text));
      return;
    }
    // Typed input uses the same live audio session; it never opens the mic.
    welcomeOnly = false;
    finishAfterDrain = false;
    finishDelay?.cancel();
    if (ready) {
      submitText(text);
    } else {
      unawaited(start(text: text));
    }
  }

  void submitText(String text) {
    typedTurn = true;
    typedDraftAllowed = _ticketRequest.hasMatch(text);
    widget.onTurn?.call('typed', text);
    socket?.add(jsonEncode({'text': text}));
    deadline?.cancel();
    deadline = Timer(const Duration(seconds: 30), () {
      unawaited(stop('Voice reply timed out. Try sending another message.'));
    });
    setState(() => thinking = true);
    if (_goodbye.hasMatch(text.replaceAll('’', "'"))) {
      unawaited(stopCaptureForGoodbye());
    }
  }

  Future<void> start({bool welcome = false, String? text}) async {
    welcomeOnly = welcome;
    pendingText = text;
    final current = Object();
    attempt = current;
    final language = widget.language;
    clock
      ..reset()
      ..start();
    firstCaptureMs = firstUploadMs = lastAudioMs = null;
    maxArrivalGapMs = interruptions = 0;
    setState(() {
      starting = true;
      typedTurn = typedDraftAllowed = micStoppedForGoodbye = false;
      finishing = false;
      output = agentPartial = partial = '';
      suppressReplyAudio = false;
      serverTurnComplete = true;
      status = 'Connecting to voice…';
      thinking = voiceError = permissionDenied = false;
      supportsVoiceCues = false;
    });
    deadline = Timer(const Duration(seconds: 40), () {
      unawaited(stop('Voice connection timed out. Continue with text.'));
    });
    try {
      final connected = await widget.api.openVoice(language);
      if (attempt != current) {
        unawaited(connected.close());
        return;
      }
      socket = connected;
      subscription = connected.listen(
        (message) {
          if (attempt != current) return;
          try {
            handleEvent(jsonDecode(message as String) as Json, current);
          } catch (_) {
            unawaited(
              stop('Voice disconnected. Start again or continue with text.'),
            );
          }
        },
        onDone: () {
          if (attempt == current) {
            unawaited(
              stop(
                connected.closeCode == 4001
                    ? 'Voice session expired. Start again or continue with text.'
                    : 'Voice disconnected. Start again or continue with text.',
              ),
            );
          }
        },
        onError: (Object _) {
          if (attempt == current) {
            unawaited(
              stop('Voice disconnected. Start again or continue with text.'),
            );
          }
        },
        cancelOnError: true,
      );
    } catch (_) {
      if (attempt == current) {
        await stop('Voice unavailable. Start again or continue with text.');
      }
    }
  }

  void listenForPlayback(Object current) {
    channel.setMethodCallHandler((call) async {
      if (attempt != current) return;
      if (call.method == 'voicePcm' && !finishing) {
        firstCaptureMs ??= clock.elapsedMilliseconds;
        socket?.add(call.arguments as Uint8List);
        firstUploadMs ??= clock.elapsedMilliseconds;
      } else if (call.method == 'voicePlayback') {
        final active = call.arguments == true;
        setState(() {
          playing = active;
          if (active) thinking = false;
          if (!finishing) status = active ? 'Speaking' : 'Listening';
        });
        if (!active && finishAfterDrain) scheduleFinish();
      } else if (call.method == 'voicePlaybackError') {
        playbackFailed();
      } else if (call.method == 'voiceFocusLost' ||
          (call.method == 'voiceMicStopped' && !finishing)) {
        unawaited(
          stop('Microphone stopped. Start again or continue with text.'),
        );
      }
    });
  }

  Future<void> startMic(Object current) async {
    welcomeOnly = false;
    finishAfterDrain = false;
    finishDelay?.cancel();
    deadline?.cancel();
    try {
      preparingMic = true;
      final ready = await channel.invokeMethod<bool>('startVoice', {
        'language': widget.language,
        'trace': trace,
      });
      if (attempt != current) {
        if (ready == true) await channel.invokeMethod<void>('stopMic');
        return;
      }
      if (ready != true) {
        permissionDenied = true;
        await stop('Microphone unavailable. Continue with text.');
        return;
      }
      startedMic = true;
      setState(() {
        starting = false;
        status = 'Listening';
      });
    } catch (_) {
      if (attempt == current) {
        await stop('Microphone unavailable. Continue with text.');
      }
    } finally {
      preparingMic = false;
      if (mounted && !closed) setState(() {});
    }
  }

  void handleEvent(Json event, Object current) {
    switch (event['type']) {
      case 'timing':
        if (trace) {
          debugPrint(
            'VOICE_TRACE proxy_upload_ms=${event['proxy_first_upload_ms']} '
            'proxy_audio_ms=${event['proxy_first_audio_ms']} '
            'gemini_input_to_audio_ms=${event['input_to_audio_ms']}',
          );
        }
      case 'error':
        unawaited(
          stop('The voice service could not complete the reply. Please retry.'),
        );
      case 'state':
        switch (event['state']) {
          case 'ready':
            if (!starting || preparingMic) return;
            supportsVoiceCues = event['voice_cues'] == true;
            supportsVoiceContext = event['voice_context'] == true;
            listenForPlayback(current);
            deadline?.cancel();
            setState(() => starting = false);
            final text = pendingText;
            pendingText = null;
            if (welcomeOnly) {
              if (supportsVoiceCues) {
                socket?.add('greet');
                deadline = Timer(const Duration(seconds: 40), () {
                  unawaited(stop('Voice reply timed out. Please retry.'));
                });
              } else {
                unawaited(stop(''));
              }
              return;
            }
            final history = supportsVoiceContext
                ? widget.contextForVoice?.call()
                : null;
            if (history != null && history.isNotEmpty) {
              socket?.add(jsonEncode({'context': history, 'quiet': true}));
            }
            deadline?.cancel();
            if (text != null) {
              setState(() => starting = false);
              submitText(text);
            } else {
              unawaited(startMic(current));
            }
          case 'interrupted':
            suppressReplyAudio = false;
            serverTurnComplete = true;
            interruptions++;
            lastAudioMs = null;
            finishDelay?.cancel();
            unawaited(channel.invokeMethod<void>('clearVoice'));
            setState(() {
              output = agentPartial = '';
              playing = false;
              thinking = false;
              if (!finishing) status = 'Listening';
            });
          case 'device_review':
            unawaited(runDeviceReview());
          case 'stop_capture':
            unawaited(stopCaptureForGoodbye());
          case 'listening':
          case 'closed_turn':
            if (!finishing) deadline?.cancel();
            suppressReplyAudio = false;
            serverTurnComplete = true;
            lastAudioMs = null;
            setState(() => thinking = false);
            if (welcomeOnly) {
              welcomeOnly = false;
            }
            if (finishing &&
                (micStoppedForGoodbye ||
                    !supportsVoiceCues ||
                    event['state'] == 'closed_turn')) {
              finishAfterDrain = true;
              if (!playing) scheduleFinish();
            }
        }
      case 'chat_title':
        if (!welcomeOnly && !finishing) {
          widget.onTitle?.call(event['title'] as String);
        }
      case 'ticket_draft':
        if (finishing || (typedTurn && !typedDraftAllowed)) return;
        setState(() {
          ticketDraft = event['draft'] as Json;
          ticketLanguage = widget.language;
        });
      case 'transcript':
        final text = event['text'] as String;
        final role = event['role'] as String;
        if (role == 'employee' &&
            event['partial'] != true &&
            text.trim().isNotEmpty) {
          typedTurn = false;
          if (widget.onDeviceReview != null && _deviceRequest.hasMatch(text)) {
            unawaited(runDeviceReview(role: role, text: text.trim()));
            return;
          }
          if (_goodbye.hasMatch(text.trim().replaceAll('’', "'"))) {
            unawaited(stopCaptureForGoodbye());
          }
        }
        if (!welcomeOnly &&
            event['partial'] != true &&
            text.trim().isNotEmpty) {
          widget.onTurn?.call(role, text.trim());
        }
        setState(() {
          if (event['role'] == 'agent') {
            if (event['partial'] == true) {
              agentPartial += text;
              output = agentPartial;
            } else {
              if (text.isNotEmpty) output = text;
              agentPartial = '';
            }
          } else if (event['partial'] == true) {
            partial += text;
          } else {
            partial = '';
            thinking = text.trim().isNotEmpty;
          }
        });
      case 'audio':
        if (!canRecord || suppressReplyAudio) return;
        serverTurnComplete = false;
        final mime = event['mime_type'] as String;
        if (!RegExp(
          r'^audio/pcm(?:;\s*rate=24000)?$',
          caseSensitive: false,
        ).hasMatch(mime)) {
          throw StateError('Unexpected output format');
        }
        final pcm = base64Decode(event['data'] as String);
        if (pcm.isEmpty || pcm.length.isOdd) throw StateError('Invalid PCM');
        final now = clock.elapsedMilliseconds;
        if (lastAudioMs case final last?) {
          if (now - last > maxArrivalGapMs) maxArrivalGapMs = now - last;
        } else if (trace) {
          debugPrint('VOICE_TRACE response_audio_received_ms=$now');
        }
        lastAudioMs = now;
        finishDelay?.cancel();
        playing = true;
        unawaited(playAudio(pcm, current));
    }
  }

  Future<void> playAudio(Uint8List pcm, Object current) async {
    try {
      await channel.invokeMethod<void>('playVoice', {'pcm': pcm});
    } catch (_) {
      if (attempt == current) {
        playbackFailed();
      }
    }
  }

  void playbackFailed() {
    suppressReplyAudio = !serverTurnComplete;
    setState(() {
      playing = false;
      voiceError = true;
      if (!finishing) status = 'Reply audio stopped. Still listening…';
    });
    if (finishAfterDrain) scheduleFinish();
  }

  Future<void> openDraft() async {
    final proposal = ticketDraft;
    final language = ticketLanguage;
    if (proposal == null || language == null) return;
    setState(() => openingDraft = true);
    try {
      await stop('Voice stopped. Review your ticket draft.');
      await widget.reviewTicket(proposal, language);
      if (mounted && ticketDraft == proposal) {
        setState(() => ticketDraft = null);
      }
    } catch (error) {
      if (mounted) setState(() => status = error.toString());
    } finally {
      if (mounted) setState(() => openingDraft = false);
    }
  }

  void scheduleFinish() {
    finishDelay?.cancel();
    finishDelay = Timer(const Duration(milliseconds: 250), () {
      unawaited(stop('Voice stopped. Review captured statements.'));
    });
  }

  Future<void> finish() async {
    deadline?.cancel();
    setState(() {
      finishing = true;
      status = 'Finishing the voice turn…';
    });
    final current = attempt;
    try {
      if (startedMic) await channel.invokeMethod<void>('stopMic');
      if (attempt != current) return;
      socket?.add('end');
      deadline = Timer(const Duration(seconds: 15), () {
        unawaited(stop('Voice stopped. Review captured statements.'));
      });
    } catch (_) {
      await stop('Microphone stopped. Continue with text.');
    }
  }

  Future<void> stop(String message) async {
    if (attempt == null) return;
    attempt = null;
    stopping = true;
    deadline?.cancel();
    finishDelay?.cancel();
    final connected = socket;
    socket = null;
    unawaited(subscription?.cancel());
    subscription = null;
    unawaited(connected?.close());
    channel.setMethodCallHandler(null);
    if (trace) {
      debugPrint(
        'VOICE_TRACE capture_ms=$firstCaptureMs upload_ms=$firstUploadMs '
        'max_arrival_gap_ms=$maxArrivalGapMs interruptions=$interruptions',
      );
    }
    if (mounted && !closed) {
      setState(() {
        starting = finishing = startedMic = finishAfterDrain = playing = false;
        partial = agentPartial = '';
        status = message;
        voiceError =
            message.contains('unavailable') ||
            message.contains('disconnected') ||
            message.contains('timed out') ||
            message.contains('failed') ||
            message.contains('could not');
        thinking = false;
      });
    }
    try {
      await channel.invokeMethod<void>('stopMic');
      await channel.invokeMethod<void>('clearVoice');
      await channel.invokeMethod<void>('releaseVoice');
    } catch (_) {
      // Android also releases audio on activity pause.
    } finally {
      stopping = false;
      if (mounted && !closed) setState(() {});
    }
  }

  @override
  void didUpdateWidget(ReportVoice oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.language != widget.language) {
      output = '';
      unawaited(
        stop(
          'Language changed. Start a new voice session or continue with text.',
        ),
      );
    } else if (!widget.enabled && attempt != null) {
      unawaited(stop('Voice stopped. Continue with text or start again.'));
    }
  }

  @override
  void dispose() {
    closed = true;
    WidgetsBinding.instance.removeObserver(this);
    unawaited(stop(''));
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final controlsEnabled =
        widget.enabled &&
        !starting &&
        !finishing &&
        !stopping &&
        !preparingMic &&
        !checkingDevice;
    final VoidCallback? microphone = !canRecord || !controlsEnabled
        ? null
        : startedMic
        ? finish
        : attempt == null
        ? () => start()
        : () => startMic(attempt!);
    final phase = finishing
        ? VoicePhase.ending
        : starting || preparingMic
        ? VoicePhase.connecting
        : playing
        ? VoicePhase.speaking
        : thinking
        ? VoicePhase.thinking
        : voiceError
        ? VoicePhase.error
        : startedMic
        ? VoicePhase.listening
        : VoicePhase.idle;
    if (widget.conversation case final conversation?) {
      return conversation((
        phase: phase,
        active: startedMic,
        end: controlsEnabled && ready && !startedMic ? finish : null,
        sendText: controlsEnabled && !thinking && !checkingDevice
            ? sendText
            : null,
        microphone: microphone,
        employeePreview: partial,
        assistantPreview: agentPartial,
        reviewDraft: ticketDraft != null && widget.enabled && !openingDraft
            ? openDraft
            : null,
        hasDraft: ticketDraft != null,
        permissionDenied: permissionDenied,
        error: voiceError ? status : null,
      ));
    }
    final strings = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (canRecord)
          FilledButton.icon(
            onPressed: microphone,
            icon: Icon(attempt == null ? Icons.mic : Icons.call_end),
            label: Text(
              attempt == null
                  ? strings?.voiceStart ?? 'Start voice'
                  : strings?.voiceEnd ?? 'End voice',
            ),
          ),
        if (status.isNotEmpty)
          Semantics(
            liveRegion: true,
            child: Text(status, textAlign: TextAlign.center),
          ),
        if (partial.isNotEmpty) Text('Live preview: $partial'),
        if (output.isNotEmpty) Text('Assistant: $output'),
        if (ticketDraft != null)
          OutlinedButton(
            onPressed: widget.enabled && !openingDraft ? openDraft : null,
            child: Text(strings?.voiceDraft ?? 'Review ticket draft'),
          ),
      ],
    );
  }
}

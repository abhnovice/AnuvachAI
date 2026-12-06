import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:uuid/uuid.dart';

import 'local_features.dart';
import 'l10n/app_localizations.dart';
import 'localized_message.dart';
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
  bool Function(String, {Json? attachment, String? filename})? sendText,
  VoidCallback? retryAudio,
  String employeePreview,
  String assistantPreview,
  VoidCallback? reviewDraft,
  bool hasDraft,
  bool permissionDenied,
  String? error,
});

class _LiveTurn {
  _LiveTurn(this.text, this.context, {this.attachment, this.filename});
  final String id = const Uuid().v4();
  final String text;
  final List<Json>? context;
  final Json? attachment;
  bool get hasDocument =>
      attachment != null &&
      !(attachment!['mimeType'] as String).startsWith('image/');
  final String? filename;
  bool recorded = false;
  bool sent = false;
  bool accepted = false;
  bool retried = false;
  bool answered = false;
}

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
    this.pickerOpen,
    this.sessionId,
  });
  final Api api;
  final String? sessionId;
  final bool autoStart;
  final bool Function()? claimWelcome;
  final List<Json> Function()? contextForVoice;
  final bool Function()? pickerOpen;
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

/// A voice conversation closes on its own after this long.
const voiceSessionLimit = Duration(minutes: 5);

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
  Timer? sessionLimit;
  Object? attempt;
  bool pausingMic = false;
  bool playing = false;
  bool starting = false;
  bool finishing = false;
  bool stopping = false;
  bool closed = false;
  bool startedMic = false;
  bool welcomeOnly = false;
  _LiveTurn? pendingTurn;
  bool supportsLiveMedia = false;
  bool supportsLiveDocuments = false;
  bool resumeCapture = false;
  bool textFallback = false;
  bool replyHadAudio = false;
  bool employeeSpeaking = false;
  bool pickerPaused = false;
  bool restoreMicAfterPicker = false;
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
    widget.api.voice.addListener(voiceChanged);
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

  /// Gemini fixes the voice when a session opens, so the next one uses it.
  void voiceChanged() {
    if (attempt != null) {
      unawaited(stop('Voice stopped. Continue with text or start again.'));
    }
  }

  bool get canRecord =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused && attempt != null && !preparingMic) {
      if (widget.pickerOpen?.call() == true) {
        // Android pauses native audio for the picker, but keep Live context.
        pickerPaused = true;
        restoreMicAfterPicker = startedMic;
        suppressReplyAudio = !serverTurnComplete;
        clearQueuedAudio(clearTranscript: false);
        setState(() => startedMic = false);
      } else {
        unawaited(stop('Voice paused. Start again or continue with text.'));
      }
    } else if (state == AppLifecycleState.resumed && pickerPaused) {
      pickerPaused = false;
      if (restoreMicAfterPicker && ready && widget.enabled) {
        unawaited(startMic(attempt!));
      }
      restoreMicAfterPicker = false;
    }
  }

  bool sendText(String text, {Json? attachment, String? filename}) {
    if (text.trim().isEmpty ||
        !widget.enabled ||
        stopping ||
        finishing ||
        pendingTurn != null ||
        textFallback ||
        checkingDevice) {
      return false;
    }
    if (attachment == null &&
        widget.onDeviceReview != null &&
        _deviceRequest.hasMatch(text)) {
      unawaited(runDeviceReview(role: 'typed', text: text));
      return true;
    }
    // Typed input uses the same live audio session; it never opens the mic.
    final turn = _LiveTurn(
      text,
      widget.contextForVoice?.call(),
      attachment: attachment,
      filename: filename,
    );
    setState(() {
      pendingTurn = turn;
      voiceError = false;
    });
    if (ready && (welcomeOnly ? !supportsLiveMedia : !thinking)) {
      welcomeOnly = false;
      submitText(turn);
    } else if (attempt == null) {
      unawaited(start());
    }
    return true;
  }

  void recordTurn(_LiveTurn turn) {
    if (turn.recorded) return;
    turn.recorded = true;
    widget.onTurn?.call(
      'typed',
      turn.filename == null
          ? turn.text
          : '${turn.text}\nAttachment: ${turn.filename}',
    );
  }

  void clearQueuedAudio({bool clearTranscript = true}) {
    if (canRecord) {
      unawaited(
        channel.invokeMethod<void>('clearVoice').catchError((Object _) {}),
      );
    }
    playing = false;
    if (clearTranscript) agentPartial = '';
  }

  void submitText(_LiveTurn turn) {
    final attachment = turn.attachment;
    if (attachment != null &&
        (!supportsLiveMedia || (turn.hasDocument && !supportsLiveDocuments))) {
      recordTurn(turn);
      unawaited(
        fallback(
          turn,
          'This attachment was answered in text. You can continue with voice.',
        ),
      );
      return;
    }
    typedTurn = true;
    typedDraftAllowed = voiceDraftAllowed(turn);
    if (playing) clearQueuedAudio();
    recordTurn(turn);
    turn.sent = true;
    if (!supportsLiveMedia) turn.accepted = true;
    replyHadAudio = false;
    serverTurnComplete = false;
    socket?.add(
      jsonEncode({
        'text': turn.text,
        if (supportsLiveMedia) 'id': turn.id,
        'attachment': ?attachment,
      }),
    );
    deadline?.cancel();
    deadline = Timer(const Duration(seconds: 30), () {
      unawaited(connectionLost('Live voice timed out.'));
    });
    setState(() => thinking = true);
    if (_goodbye.hasMatch(turn.text.replaceAll('’', "'"))) {
      unawaited(stopCaptureForGoodbye());
    }
  }

  Future<void> fallback(_LiveTurn turn, String message) async {
    final sessionId = widget.sessionId;
    if (!mounted || textFallback || pendingTurn != turn) return;
    setState(() {
      textFallback = true;
      thinking = true;
    });
    final language = widget.language;
    try {
      if (sessionId == null) throw StateError('Text fallback unavailable');
      if (turn.attachment != null && turn.sent) {
        throw StateError('Image already sent to Live');
      }
      final response = await widget.api.reportingTurn({
        'sessionId': sessionId,
        'language': language,
        'text': turn.text,
        if (turn.context != null) 'context': turn.context,
        if (turn.attachment != null) 'attachment': turn.attachment,
      });
      if (!mounted ||
          !widget.enabled ||
          pendingTurn != turn ||
          widget.language != language) {
        return;
      }
      recordTurn(turn);
      widget.onTurn?.call(
        turn.attachment == null ? 'agent' : 'evidence',
        response['reply'] as String,
      );
      if (response['ticketDraft'] case final Json draft
          when voiceDraftAllowed(turn)) {
        ticketDraft = draft;
        ticketLanguage = language;
      }
      setState(() {
        voiceError = true;
        status = message;
      });
    } catch (_) {
      if (!mounted || pendingTurn != turn) return;
      setState(() {
        voiceError = true;
        status = turn.attachment != null
            ? 'Voice stopped before the image reply finished. Reattach it to try again.'
            : 'The reply could not be completed. Retry voice or resend your message.';
      });
    } finally {
      if (mounted && pendingTurn == turn) {
        setState(() {
          pendingTurn = null;
          textFallback = thinking = false;
        });
      }
    }
  }

  bool voiceDraftAllowed(_LiveTurn turn) =>
      turn.attachment == null && _ticketRequest.hasMatch(turn.text);

  Future<void> connectionLost(String message, {bool retry = true}) async {
    if (stopping || attempt == null) return;
    final turn = pendingTurn;
    final resumeMic = startedMic;
    final partialReply = agentPartial.trim();
    await stop(message, preserveTurn: true);
    if (!mounted || !widget.enabled || pendingTurn != turn) return;
    if (turn == null) {
      if (resumeMic && retry && !resumeCapture && widget.sessionId != null) {
        await start(resumeMic: true);
      }
      return;
    }
    if (turn.sent && !turn.answered && partialReply.isNotEmpty) {
      widget.onTurn?.call('agent', partialReply);
      setState(() {
        pendingTurn = null;
        voiceError = true;
        status = 'Voice disconnected. The partial reply is shown in text.';
      });
      return;
    }
    if (turn.answered) {
      setState(() => pendingTurn = null);
    } else if (retry &&
        !turn.accepted &&
        !turn.retried &&
        (!turn.sent || turn.attachment == null)) {
      turn.retried = true;
      await start(resumeMic: resumeMic);
    } else {
      await fallback(turn, 'Voice unavailable. The reply is shown in text.');
    }
  }

  Future<void> start({bool welcome = false, bool resumeMic = false}) async {
    welcomeOnly = welcome;
    resumeCapture = resumeMic;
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
      typedTurn = typedDraftAllowed = micStoppedForGoodbye = employeeSpeaking =
          false;
      finishing = false;
      output = agentPartial = partial = '';
      suppressReplyAudio = false;
      serverTurnComplete = true;
      status = 'Connecting to voice…';
      thinking = voiceError = permissionDenied = false;
      supportsVoiceCues = supportsLiveMedia = supportsLiveDocuments = false;
    });
    deadline = Timer(const Duration(seconds: 40), () {
      unawaited(connectionLost('Voice connection timed out.'));
    });
    sessionLimit?.cancel();
    sessionLimit = Timer(voiceSessionLimit, () {
      if (attempt != current || finishing || stopping) return;
      if (ready) {
        unawaited(finish());
      } else {
        unawaited(stop('Voice stopped. Continue with text or start again.'));
      }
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
            unawaited(connectionLost('Voice disconnected.'));
          }
        },
        onDone: () {
          if (attempt == current) {
            unawaited(
              connectionLost(
                connected.closeCode == 4001
                    ? 'Voice session expired. Start again or continue with text.'
                    : 'Voice disconnected. Start again or continue with text.',
              ),
            );
          }
        },
        onError: (Object _) {
          if (attempt == current) {
            unawaited(connectionLost('Voice disconnected.'));
          }
        },
        cancelOnError: true,
      );
    } catch (_) {
      if (attempt == current) {
        await connectionLost('Voice unavailable.');
      }
    }
  }

  void listenForPlayback(Object current) {
    channel.setMethodCallHandler((call) async {
      if (attempt != current) return;
      if (call.method == 'voicePcm' && !finishing) {
        if (pendingTurn?.sent == true && pendingTurn?.attachment != null) {
          return;
        }
        firstCaptureMs ??= clock.elapsedMilliseconds;
        socket?.add(call.arguments as Uint8List);
        firstUploadMs ??= clock.elapsedMilliseconds;
      } else if (call.method == 'voicePlayback') {
        final active = call.arguments == true;
        setState(() {
          playing = active;
          if (active && !serverTurnComplete) thinking = true;
          if (!finishing) status = active ? 'Speaking' : 'Listening';
        });
        if (!active && finishAfterDrain) scheduleFinish();
      } else if (call.method == 'voicePlaybackError') {
        playbackFailed();
      } else if (((call.method == 'voiceFocusLost' &&
                  (startedMic || playing)) ||
              // Ignore a stale report from an earlier session's microphone.
              (call.method == 'voiceMicStopped' &&
                  startedMic &&
                  !finishing &&
                  !pausingMic)) &&
          !pickerPaused &&
          widget.pickerOpen?.call() != true) {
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
    if (trace && event['type'] != 'audio') {
      debugPrint('VOICE_TRACE event: ${event['type']} ${event['state'] ?? ''}');
    }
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
          connectionLost(
            'The voice service could not complete the reply.',
            retry: false,
          ),
        );
      case 'state':
        switch (event['state']) {
          case 'ready':
            if (!starting || preparingMic) return;
            supportsVoiceCues = event['voice_cues'] == true;
            supportsVoiceContext = event['voice_context'] == true;
            supportsLiveMedia = event['voice_media'] == true;
            supportsLiveDocuments = event['voice_documents'] == true;
            listenForPlayback(current);
            deadline?.cancel();
            setState(() => starting = false);
            final turn = pendingTurn;
            if (welcomeOnly && turn == null) {
              if (supportsVoiceCues) {
                socket?.add('greet');
                setState(() => thinking = true);
                deadline = Timer(const Duration(seconds: 40), () {
                  unawaited(stop('Voice reply timed out. Please retry.'));
                });
              } else {
                unawaited(stop(''));
              }
              return;
            }
            welcomeOnly = false;
            final history = supportsVoiceContext
                ? (turn == null ? widget.contextForVoice?.call() : turn.context)
                : null;
            if (history != null && history.isNotEmpty) {
              socket?.add(jsonEncode({'context': history, 'quiet': true}));
            }
            deadline?.cancel();
            if (turn != null) {
              if (resumeCapture && canRecord) unawaited(startMic(current));
              submitText(turn);
            } else {
              unawaited(startMic(current));
            }
          case 'user_speaking':
            employeeSpeaking = true;
            replyHadAudio = false;
            continue interruptPlayback;
          interruptPlayback:
          case 'interrupted':
            suppressReplyAudio = false;
            serverTurnComplete = true;
            interruptions++;
            lastAudioMs = null;
            finishDelay?.cancel();
            clearQueuedAudio();
            setState(() {
              output = agentPartial = '';
              playing = false;
              thinking = employeeSpeaking || pendingTurn != null;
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
            final turn = pendingTurn;
            if (welcomeOnly || (turn != null && !turn.sent)) {
              welcomeOnly = false;
              if (turn != null && !textFallback && !finishing) submitText(turn);
            } else if (turn != null && !textFallback) {
              setState(() {
                if (turn.answered && !replyHadAudio && canRecord) {
                  voiceError = true;
                  status =
                      'Voice audio unavailable. The reply is shown in text.';
                }
                pendingTurn = null;
              });
            }
            if (finishing &&
                (micStoppedForGoodbye ||
                    !supportsVoiceCues ||
                    event['state'] == 'closed_turn')) {
              finishAfterDrain = true;
              if (!playing) scheduleFinish();
            }
        }
      case 'turn_accepted':
        if (pendingTurn?.id == event['id']) pendingTurn!.accepted = true;
      case 'turn_duplicate':
        if (pendingTurn?.id == event['id']) {
          pendingTurn!.accepted = true;
          unawaited(connectionLost('Voice was interrupted.', retry: false));
        }
      case 'chat_title':
        if (!welcomeOnly && !finishing) {
          widget.onTitle?.call(event['title'] as String);
        }
      case 'ticket_draft':
        if (finishing ||
            (typedTurn &&
                !typedDraftAllowed &&
                !(event['typed'] == true && pendingTurn?.attachment == null))) {
          return;
        }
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
          typedTurn = employeeSpeaking = false;
          if (pendingTurn?.sent == true) pendingTurn = null;
          if (pendingTurn == null && widget.sessionId != null) {
            pendingTurn = _LiveTurn(text.trim(), widget.contextForVoice?.call())
              ..recorded = true
              ..sent = true
              ..accepted = true;
          }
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
          final turn = pendingTurn;
          final fromAttachment =
              role == 'agent' && turn?.sent == true && turn?.attachment != null;
          widget.onTurn?.call(fromAttachment ? 'evidence' : role, text.trim());
          if (role == 'agent' && turn?.sent == true) turn!.answered = true;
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
        if (!canRecord || suppressReplyAudio || pickerPaused) return;
        serverTurnComplete = false;
        final mime = event['mime_type'] as String;
        if (!RegExp(
          r'^audio/pcm(?:;\s*rate=24000)?$',
          caseSensitive: false,
        ).hasMatch(mime)) {
          playbackFailed();
          return;
        }
        final Uint8List pcm;
        try {
          pcm = base64Decode(event['data'] as String);
        } catch (_) {
          playbackFailed();
          return;
        }
        if (pcm.isEmpty || pcm.length.isOdd) {
          playbackFailed();
          return;
        }
        final now = clock.elapsedMilliseconds;
        if (lastAudioMs case final last?) {
          if (now - last > maxArrivalGapMs) maxArrivalGapMs = now - last;
        } else if (trace) {
          debugPrint('VOICE_TRACE response_audio_received_ms=$now');
        }
        lastAudioMs = now;
        replyHadAudio = true;
        finishDelay?.cancel();
        setState(() => playing = true);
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
    clearQueuedAudio(clearTranscript: false);
    setState(() {
      playing = false;
      voiceError = true;
      if (!finishing) {
        status =
            'Voice playback failed. The reply is shown in text if available.';
      }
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

  /// Stops recording but keeps the conversation open for more voice or text.
  Future<void> pauseMic() async {
    final current = attempt;
    if (current == null || !startedMic) return;
    pausingMic = true;
    setState(() => startedMic = false);
    try {
      await channel.invokeMethod<void>('stopMic');
    } catch (_) {
      // The recorder is already gone.
    } finally {
      pausingMic = false;
    }
    if (attempt != current) return;
    // Tell Gemini the employee stopped talking so it answers what it heard.
    socket?.add('pause');
    if (mounted && !closed) setState(() => status = 'Listening paused');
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

  Future<void> stop(String message, {bool preserveTurn = false}) async {
    if (trace) debugPrint('VOICE_TRACE stop: $message');
    if (!preserveTurn) {
      pendingTurn = null;
      textFallback = false;
    }
    if (attempt == null) return;
    attempt = null;
    stopping = true;
    deadline?.cancel();
    finishDelay?.cancel();
    sessionLimit?.cancel();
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
    widget.api.voice.removeListener(voiceChanged);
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
    final VoidCallback? resume = !canRecord || !controlsEnabled
        ? null
        : attempt == null
        ? () => start()
        : () => startMic(attempt!);
    final VoidCallback? microphone = startedMic && controlsEnabled
        ? finish
        : resume;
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
        sendText:
            widget.enabled &&
                !finishing &&
                !stopping &&
                !textFallback &&
                pendingTurn == null &&
                !checkingDevice
            ? sendText
            : null,
        retryAudio: voiceError && controlsEnabled
            ? () {
                setState(() => voiceError = false);
                if (!ready) unawaited(start());
              }
            : null,
        // In the chat, the mic button only stops recording; End closes the chat.
        microphone: startedMic && controlsEnabled ? pauseMic : resume,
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
            child: Text(
              localizeMessage(strings, status),
              textAlign: TextAlign.center,
            ),
          ),
        if (partial.isNotEmpty)
          Text('${strings?.uiLivePreview ?? 'Live preview'}: $partial'),
        if (output.isNotEmpty)
          Text('${strings?.uiAssistant ?? 'Assistant'}: $output'),
        if (ticketDraft != null)
          OutlinedButton(
            onPressed: widget.enabled && !openingDraft ? openDraft : null,
            child: Text(strings?.voiceDraft ?? 'Review ticket draft'),
          ),
      ],
    );
  }
}

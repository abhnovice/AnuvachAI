import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'report_voice.dart';
import 'design.dart';
import 'reporting.dart';
import 'language.dart';
import 'local_features.dart';
import 'l10n/app_localizations.dart';
import 'localized_message.dart';
import 'device_review.dart';

class CheckTab extends StatefulWidget {
  const CheckTab({
    super.key,
    required this.language,
    required this.messages,
    required this.api,
    required this.sessionId,
    required this.reviewStatement,
    required this.reviewVoiceTicket,
    this.active = true,
    this.autoStartVoice = false,
    this.claimWelcome,
    this.onMessagesChanged,
    this.onTitle,
    this.restoreContext = false,
    this.profileContext,
  });

  final String language;
  final List<Json> messages;
  final Api api;
  final bool active;
  final bool autoStartVoice;
  final bool Function()? claimWelcome;
  final bool restoreContext;
  final List<Json> Function()? profileContext;
  final Future<void> Function()? onMessagesChanged;
  final ValueChanged<String>? onTitle;
  final String sessionId;
  final Future<void> Function(String) reviewStatement;
  final Future<void> Function(Json, String) reviewVoiceTicket;

  @override
  State<CheckTab> createState() => _CheckTabState();
}

class _CheckTabState extends State<CheckTab>
    with AutomaticKeepAliveClientMixin<CheckTab> {
  @override
  bool get wantKeepAlive => true;

  final composerFocus = FocusNode();
  final controller = TextEditingController();
  final scroll = ScrollController();
  bool reviewing = false;
  String? error;
  String lastPreview = '';
  PlatformFile? attachment;
  bool pickingAttachment = false;
  bool sendingAttachment = false;
  static const maxAttachmentBytes = 8 * 1024 * 1024;
  static const attachmentTypes = {
    'jpg': 'image/jpeg',
    'jpeg': 'image/jpeg',
    'png': 'image/png',
    'webp': 'image/webp',
    'mp4': 'video/mp4',
    'mov': 'video/quicktime',
    'pdf': 'application/pdf',
  };

  Future<void> chooseAttachment() async {
    setState(() => pickingAttachment = true);
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: attachmentTypes.keys.toList(),
        withData: false,
      );
      if (!mounted || result == null) return;
      final file = result.files.single;
      if (file.path == null ||
          !attachmentTypes.containsKey(file.extension?.toLowerCase()) ||
          file.size <= 0 ||
          file.size > maxAttachmentBytes) {
        setState(() => error = 'Choose an image, video, or PDF up to 8 MB.');
        return;
      }
      setState(() {
        attachment = file;
        error = null;
      });
    } catch (_) {
      if (mounted) setState(() => error = 'Could not open the selected file.');
    } finally {
      if (mounted) setState(() => pickingAttachment = false);
    }
  }

  Future<void> sendAttachment(
    PlatformFile file,
    String text,
    VoiceView voice,
  ) async {
    if (sendingAttachment) return;
    setState(() {
      sendingAttachment = true;
      error = null;
    });
    try {
      final source = await File(file.path!).open();
      final List<int> bytes;
      try {
        bytes = await source.read(maxAttachmentBytes + 1);
      } finally {
        await source.close();
      }
      if (bytes.isEmpty || bytes.length > maxAttachmentBytes) {
        throw const FormatException('Invalid attachment size');
      }
      var media = bytes;
      var mimeType = attachmentTypes[file.extension!.toLowerCase()]!;
      if (Platform.isAndroid && mimeType.startsWith('image/')) {
        final jpeg = await LocalFeatures.channel.invokeMethod<Uint8List>(
          'encodeLiveImage', {'bytes': Uint8List.fromList(bytes)},
        );
        if (jpeg == null || jpeg.isEmpty) {
          throw const FormatException('Invalid image');
        }
        media = jpeg;
        mimeType = 'image/jpeg';
      }
      if (!mounted || !widget.active) return;
      final question = text.isEmpty
          ? AppLocalizations.of(context)!.uiAttachmentQuestion
          : text;
      final queued = voice.sendText?.call(
        question,
        attachment: {
          'mimeType': mimeType,
          'data': base64Encode(media),
        },
        filename: file.name,
      );
      if (queued == true) setState(() => attachment = null);
    } catch (_) {
      if (mounted) {
        setState(() => error = 'Could not send the attachment. Try again.');
      }
    } finally {
      if (mounted) setState(() => sendingAttachment = false);
    }
  }

  @override
  void initState() {
    super.initState();
    if (widget.messages.isNotEmpty) scrollToLatest();
  }

  @override
  void dispose() {
    composerFocus.dispose();
    controller.dispose();
    scroll.dispose();
    super.dispose();
  }

  void scrollToLatest() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && scroll.hasClients) {
        scroll.jumpTo(scroll.position.minScrollExtent);
      }
    });
  }

  Future<void> persist(Future<void> Function()? changed) async {
    try {
      await changed?.call();
    } catch (failure) {
      if (mounted) setState(() => error = failure.toString());
    }
  }

  Future<void> review(String statement) async {
    if (reviewing) return;
    setState(() => reviewing = true);
    try {
      await widget.reviewStatement(statement);
    } catch (e) {
      if (mounted) setState(() => error = e.toString());
    } finally {
      if (mounted) setState(() => reviewing = false);
    }
  }

  void addVoiceTurn(String role, String text) {
    if (role == 'typed') controller.clear();
    if (!['typed', 'employee', 'agent', 'local', 'evidence'].contains(role)) return;
    setState(
      () => widget.messages.add({
        'speaker': switch (role) {
          'typed' => 'employee',
          'evidence' => 'agent',
          _ => role,
        },
        if (role == 'evidence') 'attachmentObservation': true,
        'text': text,
        'captured': role == 'employee',
      }),
    );
    unawaited(persist(widget.onMessagesChanged));
    scrollToLatest();
  }

  Future<String> reviewDeviceSettings() async {
    if (!Platform.isAndroid) {
      return localizeMessage(AppLocalizations.of(context), 'Device settings review is available on Android.');
    }
    final approved = await showDialog<bool>(
      context: context,
      builder: (dialog) => AlertDialog(
        title: Text(AppLocalizations.of(context)!.uiReviewDeviceQuestion),
        content: Text(AppLocalizations.of(context)!.uiReviewDeviceExplain),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialog, false),
            child: Text(AppLocalizations.of(context)!.cancelAction),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialog, true),
            child: Text(AppLocalizations.of(context)!.uiReviewSettings),
          ),
        ],
      ),
    );
    if (!mounted) return '';
    final strings = AppLocalizations.of(context);
    if (approved != true) return localizeMessage(strings, 'Device settings review canceled.');
    try {
      return await LocalFeatures().securityBriefing((text) => localizeMessage(strings, text));
    } catch (_) {
      return localizeMessage(strings, 'Device settings are unavailable. Review them in Android Settings.');
    }
  }

  Future<void> correct(Json turn) async {
    final strings = AppLocalizations.of(context)!;
    var text = turn['text'] as String;
    final revised = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        scrollable: true,
        title: Text(strings.voiceCorrect),
        content: TextFormField(
          initialValue: text,
          autofocus: true,
          minLines: 3,
          maxLines: 6,
          maxLength: 5000,
          onChanged: (value) => text = value,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(strings.cancelAction),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, text.trim()),
            child: Text(strings.voiceApply),
          ),
        ],
      ),
    );
    if (mounted && revised != null && revised.isNotEmpty) {
      setState(() => turn['text'] = revised);
      await persist(widget.onMessagesChanged);
    }
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return ReportVoice(
      api: widget.api,
      language: widget.language,
      enabled: widget.active && !reviewing,
      sessionId: widget.sessionId,
      pickerOpen: () => pickingAttachment,
      autoStart: widget.autoStartVoice,
      claimWelcome: widget.claimWelcome,
      contextForVoice: widget.restoreContext
          ? () => reportingContext(
              widget.messages,
              profile: widget.profileContext?.call() ?? const [],
            )
          : null,
      reviewTicket: widget.reviewVoiceTicket,
      onTurn: addVoiceTurn,
      onDeviceReview: reviewDeviceSettings,
      onTitle: widget.onTitle,
      conversation: buildConversation,
    );
  }

  Widget buildConversation(VoiceView voice) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final strings = AppLocalizations.of(context)!;
    final preview = voice.employeePreview + voice.assistantPreview;
    if (preview != lastPreview) {
      lastPreview = preview;
      if (preview.isNotEmpty &&
          (!scroll.hasClients || scroll.position.extentBefore < 120)) {
        scrollToLatest();
      }
    }
    final statements = widget.messages.where(
      (turn) =>
          turn['speaker'] == 'employee' &&
          (turn['text'] as String).trim().isNotEmpty,
    );
    final latestStatement = statements.lastOrNull;
    final empty = widget.messages.isEmpty && preview.isEmpty && !voice.hasDraft;
    final showWelcome =
        voice.employeePreview.isEmpty &&
        !voice.hasDraft &&
        !widget.messages.any((turn) => turn['speaker'] == 'employee');
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final motion = reduceMotion
        ? Duration.zero
        : const Duration(milliseconds: 220);
    final phase = voice.phase;
    void send(String value) {
      final text = value.trim();
      if (sendingAttachment || pickingAttachment) return;
      if (attachment case final file?) {
        if (voice.sendText != null) {
          unawaited(sendAttachment(file, text, voice));
        }
      } else if (text.isNotEmpty) {
        voice.sendText?.call(text);
      }
    }

    final stateLabel = switch (phase) {
      VoicePhase.idle => strings.voiceReady,
      VoicePhase.connecting => strings.voiceConnecting,
      VoicePhase.listening => strings.voiceListening,
      VoicePhase.thinking => strings.voiceThinking,
      VoicePhase.speaking => strings.voiceSpeaking,
      VoicePhase.ending => strings.voiceEnding,
      VoicePhase.error =>
        voice.permissionDenied ? strings.micDenied : strings.voiceUnavailable,
    };

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 680),
        child: Column(
          children: [
            Expanded(
              child: LayoutBuilder(
                builder: (context, viewport) => ListView(
                  controller: scroll,
                  reverse: true,
                  padding: const EdgeInsetsDirectional.fromSTEB(20, 12, 20, 12),
                  children: [
                    if (showWelcome)
                      ConstrainedBox(
                        constraints: BoxConstraints(
                          minHeight: empty
                              ? math.max(0, viewport.maxHeight - 24)
                              : 0,
                        ),
                        child: Center(
                          child: welcome(strings, theme, reduceMotion, voice),
                        ),
                      ),
                    for (final turn in widget.messages)
                      _ConversationReveal(
                        key: ObjectKey(turn),
                        duration: motion,
                        child: _ConversationBubble(
                          speaker: turn['speaker'] != 'employee'
                              ? strings.voiceAssistant
                              : strings.voiceYou,
                          text: turn['text'] as String,
                          employee: turn['speaker'] == 'employee',
                          onUse: !reviewing && statements.contains(turn)
                              ? () => review(turn['text'] as String)
                              : null,
                          showUse:
                              identical(turn, latestStatement) &&
                              !voice.hasDraft,
                          useLabel: strings.voiceUse,
                          actions: [
                            if (turn['speaker'] == 'employee' &&
                                turn['captured'] == true)
                              TextButton(
                                onPressed: reviewing
                                    ? null
                                    : () => correct(turn),
                                child: Text(strings.voiceCorrect),
                              ),
                          ],
                        ),
                      ),
                    if (voice.employeePreview.isNotEmpty)
                      _ConversationBubble(
                        speaker: strings.voicePartial,
                        text: voice.employeePreview,
                        employee: true,
                      ),
                    if (voice.assistantPreview.isNotEmpty &&
                        voice.assistantPreview !=
                            widget.messages.lastOrNull?['text'])
                      _ConversationBubble(
                        speaker: strings.voiceAssistant,
                        text: voice.assistantPreview,
                        employee: false,
                      ),
                    if (error != null)
                      Text(localizeMessage(strings, error!), style: TextStyle(color: colors.error)),
                  ].reversed.toList(),
                ),
              ),
            ),
            Material(
              color: colors.surfaceContainerLow,
              shape: Border(top: BorderSide(color: colors.outlineVariant)),
              child: Padding(
                padding: const EdgeInsetsDirectional.fromSTEB(18, 6, 18, 6),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (voice.hasDraft)
                      Align(
                        alignment: AlignmentDirectional.centerStart,
                        child: OutlinedButton.icon(
                          onPressed: voice.reviewDraft,
                          icon: const Icon(Icons.edit_note_rounded, size: 20),
                          label: Text(strings.voiceDraft),
                        ),
                      ),
                    Semantics(
                      liveRegion: true,
                      child: AnimatedSwitcher(
                        duration: motion,
                        // Labels share one spot, so drop the old one at once.
                        reverseDuration: Duration.zero,
                        child: Wrap(
                          key: ValueKey(stateLabel),
                          alignment: WrapAlignment.center,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          spacing: 8,
                          children: [
                            if (phase == VoicePhase.connecting ||
                                phase == VoicePhase.thinking ||
                                phase == VoicePhase.speaking ||
                                phase == VoicePhase.listening)
                              _VoiceActivity(
                                key: ValueKey(phase),
                                animate: !reduceMotion,
                              ),
                            Text(
                              stateLabel,
                              textAlign: TextAlign.center,
                              style: theme.textTheme.labelLarge?.copyWith(
                                color: phase == VoicePhase.error
                                    ? colors.error
                                    : colors.primary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    if (voice.error != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 6),
                        child: Text(
                          localizeMessage(strings, voice.error!),
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: colors.error,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    const SizedBox(height: 8),
                    if (attachment case final file?)
                      Align(
                        alignment: AlignmentDirectional.centerStart,
                        child: InputChip(
                          avatar: const Icon(Icons.attach_file, size: 18),
                          tooltip: strings.uiAttachmentIncluded,
                          label: Text(
                            file.name,
                            overflow: TextOverflow.ellipsis,
                          ),
                          onDeleted: sendingAttachment
                              ? null
                              : () => setState(() => attachment = null),
                        ),
                      ),
                    if (voice.retryAudio case final retry?)
                      TextButton(
                        onPressed: retry,
                        child: Text(strings.uiRetryVoice),
                      ),
                    if (sendingAttachment)
                      const LinearProgressIndicator(minHeight: 2),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        _VoiceControl(
                          phase: voice.phase,
                          duration: motion,
                          label: voice.active
                              ? strings.voicePause
                              : strings.voiceStart,
                          onPressed: voice.microphone,
                        ),
                        const SizedBox(width: 8),
                        if (voice.end != null)
                          IconButton(
                            tooltip: strings.voiceEnd,
                            onPressed: voice.end,
                            icon: const Icon(Icons.stop_circle_outlined),
                          ),
                        Expanded(
                          child: TextField(
                            controller: controller,
                            focusNode: composerFocus,
                            readOnly: sendingAttachment,
                            maxLength: 5000,
                            minLines: 1,
                            maxLines: 3,
                            textInputAction: TextInputAction.send,
                            decoration: InputDecoration(
                              hintText: strings.voiceType,
                              counterText: '',
                              isDense: true,
                              contentPadding:
                                  const EdgeInsetsDirectional.fromSTEB(
                                    16,
                                    13,
                                    16,
                                    13,
                                  ),
                            ),
                            onSubmitted: send,
                          ),
                        ),
                        IconButton(
                          tooltip: strings.uiAttachFile,
                          onPressed:
                              pickingAttachment || sendingAttachment
                              ? null
                              : chooseAttachment,
                          icon: const Icon(Icons.attach_file_rounded),
                        ),
                        ListenableBuilder(
                          listenable: controller,
                          builder: (context, _) => IconButton.filled(
                            onPressed:
                                sendingAttachment ||
                                    pickingAttachment ||
                                    voice.sendText == null ||
                                    (attachment == null &&
                                        controller.text.trim().isEmpty)
                                ? null
                                : () => send(controller.text),
                            tooltip: strings.send,
                            style: IconButton.styleFrom(
                              minimumSize: const Size.square(48),
                            ),
                            icon: const Icon(Icons.arrow_upward_rounded),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget welcome(
    AppLocalizations strings,
    ThemeData theme,
    bool reduceMotion,
    VoiceView voice,
  ) {
    return _ConversationReveal(
      duration: reduceMotion
          ? Duration.zero
          : const Duration(milliseconds: 540),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _VoiceEmphasis(
            animate: !reduceMotion && voice.microphone != null && !voice.active,
            child: IconButton(
              tooltip: strings.voiceLogoStart,
              onPressed: voice.active ? null : voice.microphone,
              icon: const ExcludeSemantics(child: BrandMark(size: 68)),
            ),
          ),
          const SizedBox(height: 18),
          Semantics(
            header: true,
            child: _TypingTitle(
              key: ValueKey(strings.voiceWelcome),
              text: strings.voiceWelcome,
              style: theme.textTheme.headlineMedium,
              animate: !reduceMotion,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            strings.voiceWelcomeHint,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyLarge?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 14),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 8,
            runSpacing: 6,
            children: [
              for (final (label, prompt) in [
                (strings.supportCall, strings.callPrompt),
                (strings.suspiciousMessage, strings.messagePrompt),
              ])
                ActionChip(
                  label: Text(label),
                  onPressed: () {
                    if (controller.text.trim().isEmpty) {
                      controller.text = '$prompt ';
                      controller.selection = TextSelection.collapsed(
                        offset: controller.text.length,
                      );
                    }
                    composerFocus.requestFocus();
                  },
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _TypingTitle extends StatelessWidget {
  const _TypingTitle({
    super.key,
    required this.text,
    this.style,
    required this.animate,
  });
  final String text;
  final TextStyle? style;
  final bool animate;

  @override
  Widget build(BuildContext context) {
    if (!animate) return Text(text, style: style, textAlign: TextAlign.center);
    return Semantics(
      label: text,
      excludeSemantics: true,
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: 1),
        duration: const Duration(milliseconds: 650),
        child: Opacity(
          opacity: 0,
          child: Text(text, style: style, textAlign: TextAlign.center),
        ),
        builder: (context, value, child) => Stack(
          alignment: Alignment.topCenter,
          children: [
            child!,
            Text(
              text.characters
                  .take((text.characters.length * value).ceil())
                  .join(),
              style: style,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

class _VoiceEmphasis extends StatelessWidget {
  const _VoiceEmphasis({required this.animate, required this.child});
  final bool animate;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.primary;
    return TweenAnimationBuilder<double>(
      key: ValueKey(animate),
      tween: Tween(begin: animate ? 0 : 1, end: 1),
      duration: animate ? const Duration(milliseconds: 1050) : Duration.zero,
      child: child,
      builder: (context, value, child) => DecoratedBox(
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: color.withValues(alpha: math.sin(value * math.pi) * .26),
              blurRadius: 12,
              spreadRadius: 4,
            ),
          ],
        ),
        child: child,
      ),
    );
  }
}

class _VoiceActivity extends StatelessWidget {
  const _VoiceActivity({super.key, required this.animate});
  final bool animate;

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.primary;
    return ExcludeSemantics(
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: 1),
        duration: animate ? const Duration(milliseconds: 780) : Duration.zero,
        builder: (context, progress, _) => Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (var i = 0; i < 3; i++)
              Container(
                width: 3,
                height: progress == 1
                    ? [5.0, 10.0, 7.0][i]
                    : 5 + 7 * math.sin((progress * 2 + i / 3) * math.pi).abs(),
                margin: const EdgeInsets.symmetric(horizontal: 1.5),
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _ConversationReveal extends StatelessWidget {
  const _ConversationReveal({
    super.key,
    required this.duration,
    required this.child,
  });

  final Duration duration;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (duration == Duration.zero) return child;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: duration,
      curve: Curves.easeOutCubic,
      builder: (context, progress, child) => Opacity(
        opacity: progress,
        child: Transform.translate(
          offset: Offset(0, (1 - progress) * 8),
          child: child,
        ),
      ),
      child: child,
    );
  }
}

class _ConversationBubble extends StatelessWidget {
  const _ConversationBubble({
    required this.speaker,
    required this.text,
    required this.employee,
    this.actions = const [],
    this.onUse,
    this.showUse = false,
    this.useLabel,
  });

  final String speaker;
  final String text;
  final bool employee;
  final List<Widget> actions;
  final VoidCallback? onUse;
  final bool showUse;
  final String? useLabel;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Align(
      alignment: employee
          ? AlignmentDirectional.centerEnd
          : AlignmentDirectional.centerStart,
      child: LayoutBuilder(
        builder: (context, constraints) => ConstrainedBox(
          constraints: BoxConstraints(maxWidth: constraints.maxWidth * .9),
          child: Container(
            margin: const EdgeInsets.only(bottom: 6),
            padding: const EdgeInsetsDirectional.fromSTEB(12, 8, 12, 8),
            decoration: BoxDecoration(
              color: employee
                  ? colors.primaryContainer
                  : colors.surfaceContainerLow,
              borderRadius: BorderRadiusDirectional.only(
                topStart: const Radius.circular(23),
                topEnd: const Radius.circular(23),
                bottomStart: Radius.circular(employee ? 23 : 7),
                bottomEnd: Radius.circular(employee ? 7 : 23),
              ),
              border: employee
                  ? null
                  : Border.all(color: colors.outlineVariant),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  speaker,
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: employee
                        ? colors.onPrimaryContainer
                        : colors.primary,
                  ),
                ),
                const SizedBox(height: 4),
                SelectableText(
                  text,
                  contextMenuBuilder: (context, state) =>
                      AdaptiveTextSelectionToolbar.buttonItems(
                        anchors: state.contextMenuAnchors,
                        buttonItems: [
                          ...state.contextMenuButtonItems,
                          if (onUse != null && !showUse)
                            ContextMenuButtonItem(
                              label: useLabel!,
                              onPressed: () {
                                ContextMenuController.removeAny();
                                onUse!();
                              },
                            ),
                        ],
                      ),
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: employee
                        ? colors.onPrimaryContainer
                        : colors.onSurface,
                  ),
                ),
                if (actions.isNotEmpty || showUse)
                  Wrap(
                    children: [
                      ...actions,
                      if (showUse)
                        TextButton(
                          onPressed: onUse,
                          child: Text(
                            useLabel!,
                            style: theme.textTheme.labelMedium,
                          ),
                        ),
                    ],
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _VoiceControl extends StatelessWidget {
  const _VoiceControl({
    required this.phase,
    required this.duration,
    required this.label,
    this.onPressed,
  });

  final VoicePhase phase;
  final Duration duration;
  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final tint = phase == VoicePhase.error ? colors.error : colors.primary;
    final icon = switch (phase) {
      VoicePhase.idle => Icons.mic_rounded,
      VoicePhase.connecting => Icons.link_rounded,
      VoicePhase.listening => Icons.stop_rounded,
      VoicePhase.thinking => Icons.more_horiz_rounded,
      VoicePhase.speaking => Icons.graphic_eq_rounded,
      VoicePhase.ending => Icons.call_end_rounded,
      VoicePhase.error => Icons.refresh_rounded,
    };
    return _VoiceEmphasis(
      animate:
          duration != Duration.zero &&
          phase == VoicePhase.idle &&
          onPressed != null,
      child: IconButton.filledTonal(
        onPressed: onPressed,
        tooltip: label,
        style: IconButton.styleFrom(
          minimumSize: const Size.square(48),
          backgroundColor: phase == VoicePhase.error
              ? colors.errorContainer
              : colors.primaryContainer,
          foregroundColor: tint,
        ),
        icon: AnimatedSwitcher(
          duration: duration,
          child: Icon(icon, key: ValueKey(icon)),
        ),
      ),
    );
  }
}

class AccessTab extends StatefulWidget {
  const AccessTab({super.key, required this.language, required this.api});
  final Api api;
  final String language;
  @override
  State<AccessTab> createState() => _AccessTabState();
}

class _AccessTabState extends State<AccessTab>
    with AutomaticKeepAliveClientMixin<AccessTab> {
  @override
  bool get wantKeepAlive => true;
  bool showLauncherApps = false;
  bool showNonLauncherApps = false;
  String? briefing;
  bool briefingBusy = false;

  static const sensitive = {
    'CAMERA': ('Camera', Icons.camera_alt_outlined),
    'RECORD_AUDIO': ('Microphone', Icons.mic_none_rounded),
    'ACCESS_FINE_LOCATION': ('Location', Icons.location_on_outlined),
    'READ_CONTACTS': ('Contacts', Icons.contacts_outlined),
    'READ_SMS': ('Messages', Icons.message_outlined),
  };

  bool granted(Json app, String permission) => (app['permissions'] as List).any(
    (entry) =>
        entry['name'] == 'android.permission.$permission' &&
        entry['granted'] == true,
  );

  @override
  void didUpdateWidget(AccessTab oldWidget) {
    super.didUpdateWidget(oldWidget);
    // The saved briefing is in the previous language.
    if (oldWidget.language != widget.language) briefing = null;
  }

  Future<void> loadBriefing() async {
    final inventory = apps;
    if (briefingBusy) return;
    setState(() => briefingBusy = true);
    try {
      final strings = AppLocalizations.of(context);
      final result = await features.securityBriefing(
        (text) => localizeMessage(strings, text),
      );
      if (mounted && identical(apps, inventory)) {
        setState(() => briefing = result);
      }
    } catch (_) {
      if (mounted) {
        setState(() => briefing = AppLocalizations.of(context)!.accessBriefingUnavailable);
      }
    } finally {
      if (mounted) setState(() => briefingBusy = false);
    }
  }

  final features = LocalFeatures();
  List<Map<String, dynamic>>? apps;
  String search = '';
  String? error;
  bool loading = false;
  Future<void> scan() async {
    setState(() {
      loading = true;
      error = null;
    });
    try {
      final data = await features.apps();
      if (mounted) setState(() { apps = data; briefing = null; });
    } catch (e) {
      if (mounted) {
        setState(() => error = AppLocalizations.of(context)!.accessUnavailable);
      }
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final strings = AppLocalizations.of(context)!;
    if (!Platform.isAndroid) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                AppLocalizations.of(context)!.unavailable,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 12),
              Text(
                AppLocalizations.of(context)!.iosGuide,
                textAlign: TextAlign.center,
              ),
              TextButton(
                onPressed: () async {
                  try {
                    await PlatformDeviceReview().openSettings();
                  } catch (e) {
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            AppLocalizations.of(context)!.settingsUnavailable,
                          ),
                        ),
                      );
                    }
                  }
                },
                child: Text(AppLocalizations.of(context)!.openSettings),
              ),
            ],
          ),
        ),
      );
    }
    final results = (apps ?? [])
        .where(
          (a) => ('${a['name']} ${a['package']}').toLowerCase().contains(
            search.toLowerCase(),
          ),
        )
        .toList();
    return RefreshIndicator(
      onRefresh: scan,
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          heading(strings.accessOverview),
          const SizedBox(height: 4),
          Text(strings.appInventoryCoverage, style: theme.textTheme.bodyMedium),
          const SizedBox(height: 16),
          Card(
            color: scheme.primaryContainer,
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    Icons.auto_awesome_outlined,
                    color: scheme.onPrimaryContainer,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    strings.accessBriefing,
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: scheme.onPrimaryContainer,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    briefing ??
                        strings.uiBriefingHint,
                    style: TextStyle(color: scheme.onPrimaryContainer),
                  ),
                  TextButton(
                    onPressed: briefingBusy || loading ? null : loadBriefing,
                    child: Text(
                      briefingBusy
                          ? strings.checking
                          : strings.uiReviewDeviceSettings,
                    ),
                  ),
                  if (briefing != null)
                    TextButton(
                      onPressed: () async {
                        try {
                          await features.openAccessibility();
                        } catch (_) {
                          if (context.mounted) {
                            setState(
                              () => briefing = strings.accessBriefingUnavailable,
                            );
                          }
                        }
                      },
                      child: Text(strings.openAccessibilitySettings),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),
          if (apps case final inventory?) sensitiveOverview(inventory),
          const SizedBox(height: 14),
          OutlinedButton.icon(
            onPressed: loading ? null : scan,
            icon: const Icon(Icons.manage_search),
            label: Text(strings.scan),
          ),
          const SizedBox(height: 12),
          if (loading) const LinearProgressIndicator(),
          if (error != null)
            Text(error!, style: TextStyle(color: scheme.error)),
          if (apps != null) ...[
            SurfaceCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  heading(strings.uiAppsView),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(strings.launcherApps),
                    value: showLauncherApps,
                    onChanged: (value) =>
                        setState(() => showLauncherApps = value),
                  ),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(strings.nonLauncherApps),
                    value: showNonLauncherApps,
                    onChanged: (value) =>
                        setState(() => showNonLauncherApps = value),
                  ),
                ],
              ),
            ),
            if (showLauncherApps || showNonLauncherApps) ...[
              const SizedBox(height: 12),
              TextFormField(
                initialValue: search,
                decoration: InputDecoration(
                  prefixIcon: const Icon(Icons.search),
                  labelText: strings.search,
                ),
                onChanged: (value) => setState(() => search = value),
              ),
              if (showLauncherApps)
                appGroup(
                  strings.launcherApps,
                  results.where((app) => app['launcherVisible'] == true),
                  strings,
                ),
              if (showNonLauncherApps)
                appGroup(
                  strings.nonLauncherApps,
                  results.where((app) => app['launcherVisible'] == false),
                  strings,
                ),
            ],
          ],
        ],
      ),
    );
  }

  Widget sensitiveOverview(List<Json> inventory) {
    final entries = sensitive.entries.toList();
    return SurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          heading(AppLocalizations.of(context)!.uiSensitivePermissions),
          Text('${inventory.length} · ${AppLocalizations.of(context)!.uiVisibleAppsExplore}'),
          for (var i = 0; i < entries.length; i += 2)
            Row(
              children: [
                for (final entry in entries.skip(i).take(2))
                  Expanded(child: permissionSummary(entry, inventory)),
                if (i + 1 == entries.length) const Spacer(),
              ],
            ),
          Text(AppLocalizations.of(context)!.uiCountsGranted),
        ],
      ),
    );
  }

  Widget permissionSummary(
    MapEntry<String, (String, IconData)> entry,
    List<Json> inventory,
  ) {
    final requested = inventory.where(
      (app) => (app['permissions'] as List).any(
        (permission) => permission['name'] == 'android.permission.${entry.key}',
      ),
    );
    final count = requested.where((app) => granted(app, entry.key)).length;
    final label = localizeMessage(AppLocalizations.of(context), entry.value.$1);
    return ListTile(
      contentPadding: const EdgeInsetsDirectional.only(end: 8),
      leading: Icon(entry.value.$2),
      title: Text(label),
      subtitle: Text(requested.isEmpty ? AppLocalizations.of(context)!.uiNotObserved : '${AppLocalizations.of(context)!.apps}: $count'),
      onTap: () => showApps(label, requested.toList(), permission: entry.key),
    );
  }

  void showApps(String title, List<Json> entries, {String? permission}) {
    const batchSize = 12;
    var visibleCount = math.min(batchSize, entries.length);
    Navigator.push<void>(
      context,
      MaterialPageRoute(
        builder: (context) {
          final strings = AppLocalizations.of(context)!;
          return Scaffold(
            appBar: AppBar(title: Text(title)),
            body: SafeArea(
              child: entries.isEmpty
                  ? Center(child: Text(strings.noMatchingApps))
                  : StatefulBuilder(
                      builder: (context, setListState) {
                        final hasMore = visibleCount < entries.length;
                        return ListView.builder(
                          itemCount: visibleCount + (hasMore ? 1 : 0),
                          itemBuilder: (context, index) {
                            if (index == visibleCount) {
                              return TextButton(
                                onPressed: () => setListState(() {
                                  visibleCount = math.min(
                                    visibleCount + batchSize,
                                    entries.length,
                                  );
                                }),
                                child: Text(strings.uiShowMoreApps),
                              );
                            }

                            final app = entries[index];
                            if (permission != null) {
                              final details = (app['permissions'] as List)
                                  .firstWhere(
                                    (item) =>
                                        item['name'] ==
                                        'android.permission.$permission',
                                  );
                              final state = switch (details['granted']) {
                                true => strings.granted,
                                false => strings.notGranted,
                                _ => strings.unknown,
                              };
                              return ListTile(
                                title: Text(app['name'] as String),
                                subtitle: Text('${app['package']} · $state'),
                              );
                            }
                            return _InstalledAppTile(
                              key: ValueKey(app['package']),
                              app: app,
                              features: features,
                            );
                          },
                        );
                      },
                    ),
            ),
          );
        },
      ),
    );
  }

  Widget appGroup(String title, Iterable<Json> apps, AppLocalizations strings) {
    final categories = <String, List<Json>>{};
    for (final app in apps) {
      final category =
          app['category'] as String? ??
          (app['systemApp'] == true
              ? strings.systemApps
              : strings.uncategorizedApps);
      categories.putIfAbsent(category, () => []).add(app);
    }
    final ordered = categories.keys.toList()..sort();
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          heading(title),
          if (categories.isEmpty) Text(strings.noMatchingApps),
          for (final category in ordered)
            Card(
              child: ListTile(
                key: ValueKey((title, category)),
                title: Text('$category · ${categories[category]!.length}'),
                subtitle: Wrap(
                  spacing: 5,
                  children: [
                    for (final app in categories[category]!.take(5))
                      _AppPreview(
                        key: ValueKey(app['package']),
                        features: features,
                        package: app['package'] as String,
                      ),
                    if (categories[category]!.length > 5)
                      Text('+${categories[category]!.length - 5}'),
                  ],
                ),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: () => showApps(category, categories[category]!),
              ),
            ),
        ],
      ),
    );
  }
}

class _AppPreview extends StatefulWidget {
  const _AppPreview({super.key, required this.features, required this.package});
  final LocalFeatures features;
  final String package;
  @override
  State<_AppPreview> createState() => _AppPreviewState();
}

class _AppPreviewState extends State<_AppPreview> {
  late final icon = widget.features.appIcon(widget.package);
  @override
  Widget build(BuildContext context) => FutureBuilder<Uint8List?>(
    future: icon,
    builder: (_, snapshot) => snapshot.data == null
      ? const Icon(Icons.android_rounded, size: 22)
      : Image.memory(snapshot.data!, width: 22, height: 22, excludeFromSemantics: true),
  );
}

class _InstalledAppTile extends StatefulWidget {
  const _InstalledAppTile({
    super.key,
    required this.app,
    required this.features,
  });
  final Json app;
  final LocalFeatures features;

  @override
  State<_InstalledAppTile> createState() => _InstalledAppTileState();
}

class _InstalledAppTileState extends State<_InstalledAppTile> {
  late final icon = widget.features.appIcon(widget.app['package'] as String);

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    final groups = <String, List<Json>>{};
    for (final raw in widget.app['permissions'] as List) {
      final permission = Map<String, dynamic>.from(raw as Map);
      final group = permission['group'] as String? ?? strings.otherPermissions;
      groups.putIfAbsent(group, () => []).add(permission);
    }
    return ExpansionTile(
      leading: FutureBuilder<Uint8List?>(
        future: icon,
        builder: (context, snapshot) => snapshot.data == null
            ? const Icon(Icons.android_rounded)
            : Image.memory(
                snapshot.data!,
                height: 34,
                width: 34,
                excludeFromSemantics: true,
              ),
      ),
      title: Text('${widget.app['name']}'),
      subtitle: Text('${widget.app['package']} · ${widget.app['version']}'),
      children: [
        for (final group in groups.entries)
          ExpansionTile(
            title: Text(group.key),
            children: [
              for (final permission in group.value)
                ListTile(
                  title: Text(
                    '${permission['name']}',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  subtitle: Text(switch (permission['granted']) {
                    true => strings.granted,
                    false => strings.notGranted,
                    _ => strings.unknown,
                  }),
                ),
            ],
          ),
        TextButton(
          onPressed: () async {
            try {
              await widget.features.openApp(widget.app['package'] as String);
            } catch (_) {
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(strings.settingsUnavailable)),
                );
              }
            }
          },
          child: Text(strings.openAppSettings),
        ),
      ],
    );
  }
}

/// Opens the language picker from any screen, including before sign-in.
class LanguageButton extends StatelessWidget {
  const LanguageButton({
    super.key,
    required this.language,
    required this.onLanguage,
    required this.voice,
    this.onRefresh,
  });
  final String language;
  final ValueChanged<String> onLanguage;
  final ValueNotifier<String?> voice;
  final Future<bool> Function()? onRefresh;

  @override
  Widget build(BuildContext context) => IconButton(
    tooltip: AppLocalizations.of(context)!.language,
    icon: const Icon(Icons.translate_rounded),
    onPressed: () => showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (_) => PreferencesSheet(
        language: language,
        onLanguage: onLanguage,
        voice: voice,
        onRefresh: onRefresh,
      ),
    ),
  );
}

class VoicePicker extends StatelessWidget {
  const VoicePicker({super.key, required this.voice});
  final ValueNotifier<String?> voice;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    return ValueListenableBuilder(
      valueListenable: voice,
      builder: (context, value, _) => Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(strings.uiAssistantVoice),
          const SizedBox(height: 8),
          SegmentedButton<String>(
            showSelectedIcon: false,
            segments: [
              ButtonSegment(value: 'female', label: Text(strings.uiVoiceFemale)),
              ButtonSegment(value: 'male', label: Text(strings.uiVoiceMale)),
            ],
            selected: {value ?? 'female'},
            onSelectionChanged: (choice) => voice.value = choice.first,
          ),
        ],
      ),
    );
  }
}

/// Asks for a language and voice once, before anything else in the app loads.
class LanguageGate extends StatefulWidget {
  const LanguageGate({
    super.key,
    required this.prefs,
    required this.language,
    required this.onLanguage,
    required this.voice,
    required this.child,
  });
  final SharedPreferences prefs;
  final String language;
  final ValueChanged<String> onLanguage;
  final ValueNotifier<String?> voice;
  final Widget child;

  @override
  State<LanguageGate> createState() => _LanguageGateState();
}

class _LanguageGateState extends State<LanguageGate> {
  late bool chosen = widget.prefs.getBool('language_chosen') ?? false;

  @override
  Widget build(BuildContext context) {
    if (chosen) return widget.child;
    final strings = AppLocalizations.of(context)!;
    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.surfaceContainerHighest,
      body: AlertDialog(
        scrollable: true,
        title: Text(strings.uiChooseLanguage),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Wrap(
              spacing: 8,
              runSpacing: 4,
              children: [
                for (final entry in languages.entries)
                  ChoiceChip(
                    label: Text(entry.value),
                    selected: widget.language == entry.key,
                    onSelected: (_) => widget.onLanguage(entry.key),
                  ),
              ],
            ),
            const SizedBox(height: 20),
            VoicePicker(voice: widget.voice),
          ],
        ),
        actions: [
          FilledButton(
            onPressed: () async {
              await widget.prefs.setBool('language_chosen', true);
              if (mounted) setState(() => chosen = true);
            },
            child: Text(MaterialLocalizations.of(context).continueButtonLabel),
          ),
        ],
      ),
    );
  }
}

class PreferencesSheet extends StatefulWidget {
  const PreferencesSheet({
    super.key,
    required this.language,
    required this.onLanguage,
    required this.voice,
    this.onRefresh,
  });
  final String language;
  final ValueChanged<String> onLanguage;
  final ValueNotifier<String?> voice;
  final Future<bool> Function()? onRefresh;
  @override
  State<PreferencesSheet> createState() => _PreferencesSheetState();
}

class _PreferencesSheetState extends State<PreferencesSheet> {
  late String language = widget.language;
  @override
  Widget build(BuildContext context) => SafeArea(
    child: SingleChildScrollView(
      padding: const EdgeInsets.all(22),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            AppLocalizations.of(context)!.settings,
            style: Theme.of(context).textTheme.titleLarge,
          ),
          DropdownButtonFormField<String>(
            isExpanded: true,
            itemHeight: null,
            initialValue: language,
            decoration: InputDecoration(
              labelText: AppLocalizations.of(context)!.language,
            ),
            items: languages.entries
                .map(
                  (e) => DropdownMenuItem(value: e.key, child: Text(e.value)),
                )
                .toList(),
            onChanged: (v) {
              if (v != null) {
                setState(() => language = v);
                widget.onLanguage(v);
              }
            },
          ),
          const SizedBox(height: 16),
          VoicePicker(voice: widget.voice),
          if (widget.onRefresh case final refresh?)
            TextButton(
              onPressed: refresh,
              child: const Text('Refresh translations (debug)'),
            ),
        ],
      ),
    ),
  );
}

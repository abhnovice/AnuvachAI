import 'l10n/app_localizations.dart';

/// Translates app-generated status and error text when it is displayed.
/// Voice logic keeps the English text internally; unknown text is unchanged.
String localizeMessage(AppLocalizations? strings, String message) {
  if (strings == null || strings.localeName.startsWith('en')) return message;
  final text = message.replaceFirst(RegExp(r'^(Exception|Bad state): '), '');
  if (text.startsWith('Could not reach or complete the API request.')) {
    return strings.msgNetwork;
  }
  if (text.startsWith('Request failed (HTTP ')) return strings.msgRequestFailed;
  if (text.startsWith('Check unavailable: ')) return strings.msgCheckUnavailable;
  return switch (text) {
    'Google sign-in is unavailable. Use Firebase demo sign-in or contact your administrator.' => strings.msgGoogleSignInUnavailable,
    'Could not sign in. Check your demo account details.' => strings.msgSignInFailed,
    'Reporting assistant unavailable. You can continue with text.' => strings.msgAssistantUnavailable,
    'Finish the pending submission before adding to this report.' => strings.msgFinishPending,
    'Shorten the current report draft before adding this statement.' => strings.msgShortenDraft,
    'Finish the pending submission before adding a voice draft.' => strings.msgFinishPendingVoice,
    'Shorten the existing draft before adding the voice draft.' => strings.msgShortenVoiceDraft,
    'Saved draft could not be read. Please re-enter synthetic details.' => strings.msgDraftUnreadable,
    'Draft could not be saved locally.' => strings.msgDraftNotSaved,
    'Chat could not be saved on this device.' => strings.msgChatNotSaved,
    'Review and confirm this report first.' => strings.msgReviewFirst,
    'Ticket saved, but local draft cleanup failed. Retry safely.' => strings.msgCleanupFailed,
    'Choose an image, video, or PDF up to 8 MB.' => strings.msgAttachmentType,
    'Could not open the selected file.' => strings.msgFileOpen,
    'Could not send the attachment. Try again.' => strings.msgAttachmentSend,
    'Device settings review is available on Android.' => strings.msgDeviceAndroidOnly,
    'Device settings review canceled.' => strings.msgDeviceCanceled,
    'Device settings are unavailable. Review them in Android Settings.' => strings.msgDeviceUnavailable,
    'A secure screen lock is configured.' => strings.msgLockOn,
    'Set a PIN, pattern, or password in Android Settings to protect this device.' => strings.msgLockOff,
    'Android reports no enabled accessibility services.' => strings.msgNoServices,
    'Enabled accessibility services:' => strings.msgServicesOn,
    'can read screen content and perform gestures.' => strings.msgServiceBoth,
    'can read screen content.' => strings.msgServiceRead,
    'can perform gestures.' => strings.msgServiceGesture,
    'Review unfamiliar services in Settings → Accessibility, especially those that can read screen content or perform gestures. Keep any services you rely on.' => strings.msgReviewServices,
    'These checks cover screen lock and accessibility only. An enabled service alone does not establish misuse.' => strings.msgBriefingLimits,
    'Finishing the voice turn…' => strings.msgVoiceFinishing,
    'Voice stopped.' => strings.msgVoiceStopped,
    'Voice paused. Start again or continue with text.' => strings.msgVoicePaused,
    'Live voice timed out.' => strings.msgVoiceLiveTimeout,
    'Voice disconnected. The partial reply is shown in text.' => strings.msgVoicePartial,
    'Connecting to voice…' => strings.msgVoiceConnecting,
    'Voice connection timed out.' => strings.msgVoiceConnTimeout,
    'Voice disconnected.' => strings.msgVoiceDisconnected,
    'Voice unavailable.' => strings.msgVoiceUnavailableShort,
    'Voice unavailable. The reply is shown in text.' => strings.msgVoiceUnavailableText,
    'Microphone stopped. Start again or continue with text.' => strings.msgMicStopped,
    'Microphone unavailable. Continue with text.' => strings.msgMicUnavailable,
    'Voice reply timed out. Please retry.' => strings.msgVoiceReplyTimeout,
    'Voice audio unavailable. The reply is shown in text.' => strings.msgVoiceNoAudio,
    'Voice was interrupted.' => strings.msgVoiceInterrupted,
    'Voice playback failed. The reply is shown in text if available.' => strings.msgPlaybackFailed,
    'Voice stopped. Review your ticket draft.' => strings.msgVoiceReviewDraft,
    'Voice stopped. Review captured statements.' => strings.msgVoiceReviewStatements,
    'Microphone stopped. Continue with text.' => strings.msgMicStoppedText,
    'Voice stopped. Continue with text or start again.' => strings.msgVoiceContinue,
    'This attachment was answered in text. You can continue with voice.' => strings.msgAttachmentAnswered,
    'Voice stopped before the image reply finished. Reattach it to try again.' => strings.msgImageInterrupted,
    'The reply could not be completed. Retry voice or resend your message.' => strings.msgReplyFailed,
    'Voice session expired. Start again or continue with text.' => strings.msgVoiceExpired,
    'Voice disconnected. Start again or continue with text.' => strings.msgVoiceDisconnectedRetry,
    'The voice service could not complete the reply.' => strings.msgVoiceServiceError,
    'Language changed. Start a new voice session or continue with text.' => strings.msgLanguageChanged,
    'Camera' => strings.uiCamera,
    'Microphone' => strings.uiMicrophone,
    'Location' => strings.uiLocation,
    'Contacts' => strings.uiContacts,
    'Messages' => strings.uiMessages,
    'National Cyber Crime Reporting Portal' => strings.uiCyberCrimePortal,
    _ => text,
  };
}

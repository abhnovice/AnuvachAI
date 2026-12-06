// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get unknown => 'Unknown';

  @override
  String get check => 'Check';

  @override
  String get reports => 'Reports';

  @override
  String get apps => 'Access';

  @override
  String get settings => 'Settings';

  @override
  String get language => 'Language';

  @override
  String get theme => 'Appearance';

  @override
  String get system => 'System';

  @override
  String get light => 'Light';

  @override
  String get dark => 'Dark';

  @override
  String get message => 'Message';

  @override
  String get send => 'Send';

  @override
  String get start => 'Start microphone';

  @override
  String get stop => 'Stop microphone';

  @override
  String get local => 'Microphone on · no audio saved or sent';

  @override
  String get soon => 'AI conversation coming later';

  @override
  String get scan => 'Review apps';

  @override
  String get search => 'Search apps';

  @override
  String get permissions => 'Permissions';

  @override
  String get granted => 'Granted';

  @override
  String get notGranted => 'Not granted';

  @override
  String get openSettings => 'Open settings';

  @override
  String get unavailable => 'Unavailable on iOS';

  @override
  String get micDenied => 'Microphone permission not granted.';

  @override
  String get micUnavailable => 'Microphone unavailable.';

  @override
  String get iosGuide => 'Review permissions in iOS Settings.';

  @override
  String get visibilityNote =>
      'Visible launcher apps only · Permission grants do not prove use.';

  @override
  String welcomeName(String name) {
    return 'Hello, $name';
  }

  @override
  String reportCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count reports',
      one: '1 report',
      zero: 'No reports',
    );
    return '$_temp0';
  }

  @override
  String get accessUnavailable => 'Could not load apps.';

  @override
  String get settingsUnavailable => 'Could not open settings.';

  @override
  String get consentEyebrow => 'EMPLOYEE INCIDENT REPORTING';

  @override
  String get consentHeadline => 'A clear account.\nA safer next step.';

  @override
  String get consentIntro =>
      'Something felt wrong? Start here.\nDescribe it in your words, then review before sharing.';

  @override
  String get consentWordsTitle => 'Your words, your report';

  @override
  String get consentWordsText =>
      'Description, language, incident type, and optional app and evidence notes.';

  @override
  String get consentChoiceTitle => 'You choose what to share';

  @override
  String get consentChoiceText =>
      'Device checks are optional. Nothing is submitted until you review and confirm.';

  @override
  String get consentStorageTitle => 'Where your information goes';

  @override
  String get consentStorageText =>
      'Drafts and your profile are saved on this device. What you tell the assistant, and your saved work details, are processed by Google Gemini. Reports you submit are stored on the Anuvach server for administrators to review.';

  @override
  String get consentNotice =>
      'Demonstration only. Do not enter real employee information. No sign-in or production access controls. Microphone audio is not saved, sent or analysed.';

  @override
  String get consentContinue => 'I understand · Continue';

  @override
  String get describeIncident => 'Describe the incident';

  @override
  String get whatHappened => 'What happened?';

  @override
  String get reviewReport => 'Review report';

  @override
  String get reviewBeforeSending => 'Review before sending';

  @override
  String get reviewFactsDescription =>
      'These are the exact report facts to be sent. The API adds a ticket ID, timestamps and initial status.';

  @override
  String get reviewConfirmationIncluded =>
      'Submission includes your explicit confirmation: true.';

  @override
  String get reviewConfirmFacts =>
      'I confirm these facts and want to create this ticket.';

  @override
  String get submitting => 'Submitting…';

  @override
  String get confirmAndSubmit => 'Confirm and submit';

  @override
  String get backDraftPreserved => 'Back · draft preserved';

  @override
  String get backToEdit => 'Back to edit';

  @override
  String get sampleExample =>
      'Use sample details only. Example: an unexpected IT-support caller asked you to install a remote-access app or share a code.';

  @override
  String get pendingSubmission =>
      'A submission may already have reached the API. Retry the preserved reviewed report to retrieve its ticket safely. Editing is paused until this is resolved.';

  @override
  String get appNameOptional => 'App name (optional)';

  @override
  String get evidenceNotesOptional => 'Evidence notes (optional)';

  @override
  String get descriptionTooShort =>
      'Describe the incident in at least 10 characters.';

  @override
  String get reportLanguageLabel => 'Report language';

  @override
  String get englishLanguage => 'English';

  @override
  String get hindiLanguage => 'Hindi';

  @override
  String get mixedLanguage => 'Mixed English / Hindi';

  @override
  String get incidentTypeLabel => 'Incident type';

  @override
  String get supportCall => 'Support call';

  @override
  String get suspiciousMessage => 'Suspicious message';

  @override
  String get mistakenReport => 'Mistaken report';

  @override
  String get otherIncident => 'Other';

  @override
  String get optionalDeviceReview => 'Optional device review';

  @override
  String get androidDeviceReview =>
      'With your consent, check whether Android reports a secure screen lock. This does not check installed remote-access apps or permission use.';

  @override
  String get iosDeviceReview =>
      'Automatic device checks are unavailable on iOS in this stage. Review installed apps and permissions manually in Settings, or contact your known helpdesk.';

  @override
  String get allowOneCheck => 'Allow this one check?';

  @override
  String get checkExplanation =>
      'Read secure screen-lock configuration now and include its result and timestamp in your report. No runtime permission is needed.';

  @override
  String get cancelAction => 'Cancel';

  @override
  String get checkAndInclude => 'Check and include';

  @override
  String get checking => 'Checking…';

  @override
  String get reviewDeviceCheck => 'Review and consent to device check';

  @override
  String get removeObservation => 'Remove device observation';

  @override
  String get detailTitle => 'Report detail';

  @override
  String get ticketDetails => 'TICKET DETAILS';

  @override
  String get refreshStatus => 'Refresh status';

  @override
  String get latestUpdate => 'LATEST UPDATE';

  @override
  String get statusLabel => 'Status';

  @override
  String get statusSubmitted => 'Submitted';

  @override
  String get statusInReview => 'In review';

  @override
  String get statusAwaitingEmployee => 'Awaiting employee';

  @override
  String get statusEscalated => 'Escalated';

  @override
  String get statusClosed => 'Closed';

  @override
  String get submittedAt => 'Submitted';

  @override
  String get updatedAt => 'Updated';

  @override
  String get timesInUtc => 'Times shown in UTC.';

  @override
  String get helpTitle => 'Help, privacy and settings';

  @override
  String get stayInControl => 'You stay in control.';

  @override
  String get helpIntro =>
      'Know what is shared, what is stored, and what this stage can check.';

  @override
  String get reportExplained => 'Your report, explained';

  @override
  String get demoConnection => 'Demo connection';

  @override
  String get openAppSettings => 'Open this app’s settings';

  @override
  String get stepDescribe => 'Describe';

  @override
  String get stepReview => 'Review';

  @override
  String get stepSubmit => 'Submit';

  @override
  String get submittedStatements => 'SUBMITTED STATEMENTS';

  @override
  String get employeeReported => 'Employee reported';

  @override
  String get descriptionLabel => 'Description';

  @override
  String get appNameLabel => 'App name';

  @override
  String get evidenceNotesLabel => 'Evidence notes';

  @override
  String get notSupplied => 'Not supplied';

  @override
  String get demoEmployeeIdentity => 'Employee identity: demo-employee';

  @override
  String get optionalChecks => 'OPTIONAL CHECKS';

  @override
  String get deviceObserved => 'Device observed';

  @override
  String get noDeviceFacts => 'No automatic device facts included.';

  @override
  String get secureScreenLock => 'Secure screen lock';

  @override
  String get configured => 'configured';

  @override
  String get notConfigured => 'not configured';

  @override
  String get publicApiClientReported => 'Android public API · client-reported';

  @override
  String get checkedAt => 'Checked';

  @override
  String get observationDisclaimer =>
      'These observations do not establish remote access, compromise, or whether a permission was used.';

  @override
  String get helpStorage =>
      'Use sample data only. Drafts are stored locally in app preferences, without encryption. Submitted facts are stored by the local API in SQLite. Administrator notes stay in the administrator view. This demonstration has no authentication.';

  @override
  String get helpSettings =>
      'Opening settings does not change any setting. On Android you can inspect this app’s settings; on iOS you can open this app’s Settings page. Review other apps and permissions manually through system Settings. A visible permission does not prove it was used.';

  @override
  String get helpRoles =>
      'Security and data protection are separate reviewer roles in the demonstration model. Real employee data requires server-enforced access control and a defined retention policy.';

  @override
  String get settingsOpenError =>
      'Could not open settings. Open system Settings manually.';

  @override
  String get apiAddressLabel => 'API address';

  @override
  String get apiBuildHint => 'Set API_BASE_URL at build/run time.';

  @override
  String get voiceWelcome => 'Talk it through.';

  @override
  String get voiceWelcomeHint =>
      'Tell me what happened. You can speak or type.';

  @override
  String get voiceAssistant => 'Anuvach assistant';

  @override
  String get voiceYou => 'You';

  @override
  String get voiceReady => 'Ready to listen';

  @override
  String get voiceConnecting => 'Connecting…';

  @override
  String get voiceListening => 'Listening';

  @override
  String get voiceThinking => 'Thinking…';

  @override
  String get voiceSpeaking => 'Speaking';

  @override
  String get voiceEnding => 'Wrapping up…';

  @override
  String get voiceUnavailable => 'Voice unavailable. You can still type.';

  @override
  String get voicePartial => 'Live transcript';

  @override
  String get voiceCorrect => 'Correct transcript';

  @override
  String get voiceUse => 'Use in report';

  @override
  String get voiceDraft => 'Review ticket draft';

  @override
  String get voiceStart => 'Start voice';

  @override
  String get voiceEnd => 'End voice';

  @override
  String get voicePause => 'Stop recording';

  @override
  String get voiceApply => 'Apply correction';

  @override
  String get voiceType => 'Type a message';

  @override
  String get noReports => 'No reports yet';

  @override
  String get reportHistoryHint =>
      'Submitted tickets and their latest status will appear here.';

  @override
  String get refreshReports => 'Refresh reports';

  @override
  String get tryAgain => 'Try again';

  @override
  String get showReports => 'Show reports';

  @override
  String get callPrompt => 'I got a call from someone claiming to be';

  @override
  String get messagePrompt => 'I received a message asking me to';

  @override
  String get voiceLogoStart => 'Start voice with the Anuvach logo';

  @override
  String get accessOverview => 'Your access overview';

  @override
  String get accessBriefing => 'Accessibility briefing';

  @override
  String get accessBriefingUnavailable =>
      'Gemini briefing is unavailable here. You can still review apps and settings locally.';

  @override
  String get voiceStartupNotice =>
      'Use sample details only. On Android, recording starts when you tap Start voice. Live voice sends microphone audio to the reporting assistant until you stop voice or leave Check.';

  @override
  String get chats => 'Chats';

  @override
  String get newChat => 'New chat';

  @override
  String get reportsOverview => 'Reports overview';

  @override
  String get reportCountsUnavailable => 'Report counts are unavailable.';

  @override
  String get scamTips => 'Scam safety tips';

  @override
  String get protectCodes =>
      'Keep OTPs and PINs private. If someone calls asking for a code, end the call and contact the organisation directly.';

  @override
  String get verifyRequests =>
      'If a message tells you to act urgently or tap a link, verify it through the organisation’s official app or website first.';

  @override
  String get reportFraudPrompt =>
      'In India, call 1930 promptly for financial cyber fraud, or file a report on the official portal.';

  @override
  String get descriptionTranslation => 'Translate description';

  @override
  String get descriptionTranslationUnavailable =>
      'Translation is unavailable. The original description is below.';

  @override
  String get launcherApps => 'Apps you see';

  @override
  String get nonLauncherApps => 'Apps you don’t see';

  @override
  String get appInventoryCoverage =>
      'Android shows only packages it makes visible to this app. A missing launcher icon or a granted permission alone does not establish misuse.';

  @override
  String get openAccessibilitySettings => 'Open Android Accessibility settings';

  @override
  String get systemApps => 'System apps';

  @override
  String get uncategorizedApps => 'Uncategorized apps';

  @override
  String get noMatchingApps => 'No matching apps.';

  @override
  String get otherPermissions => 'Other permissions';

  @override
  String get uiReportUpdates => 'Report updates';

  @override
  String get uiRenameChat => 'Rename chat';

  @override
  String get uiDeleteChat => 'Delete chat';

  @override
  String get uiDeleteChatConfirm => 'Delete this chat?';

  @override
  String get uiReportingTranscript => 'Reporting transcript';

  @override
  String get uiReportingAssistant => 'Reporting assistant';

  @override
  String get uiEmployee => 'Employee';

  @override
  String get uiRemainingQuestions => 'Remaining questions';

  @override
  String get uiAskingAssistant => 'Asking reporting assistant…';

  @override
  String get uiAskAssistant => 'Ask reporting assistant';

  @override
  String get uiIncludedLockCheck => 'Included check: secure screen lock';

  @override
  String get uiReviewDeviceQuestion => 'Review device settings?';

  @override
  String get uiReviewDeviceExplain =>
      'Anuvach will check your screen lock and enabled accessibility services. The results stay on this device.';

  @override
  String get uiReviewSettings => 'Review settings';

  @override
  String get uiAttachmentIncluded => 'Included when you send this message';

  @override
  String get uiRetryVoice => 'Retry voice';

  @override
  String get uiAttachFile => 'Attach a file';

  @override
  String get uiAttachmentQuestion => 'What should I notice in this attachment?';

  @override
  String get uiBriefingHint =>
      'Review your screen lock and enabled accessibility services for settings you don’t recognize.';

  @override
  String get uiReviewDeviceSettings => 'Review device settings';

  @override
  String get uiAppsView => 'Apps view';

  @override
  String get uiSensitivePermissions => 'Sensitive permissions';

  @override
  String get uiVisibleAppsExplore => 'Visible apps · tap to explore';

  @override
  String get uiCountsGranted => 'Counts show granted access.';

  @override
  String get uiNotObserved => 'Not observed';

  @override
  String get uiShowMoreApps => 'Show more apps';

  @override
  String get uiCamera => 'Camera';

  @override
  String get uiMicrophone => 'Microphone';

  @override
  String get uiLocation => 'Location';

  @override
  String get uiContacts => 'Contacts';

  @override
  String get uiMessages => 'Messages';

  @override
  String get uiCyberCrimePortal => 'National Cyber Crime Reporting Portal';

  @override
  String get uiLivePreview => 'Live preview';

  @override
  String get uiAssistant => 'Assistant';

  @override
  String get uiSignInTagline => 'Get security guidance and report incidents.';

  @override
  String get uiSignInGoogle => 'Sign in with Google';

  @override
  String get uiHideDemoSignIn => 'Hide demo sign-in';

  @override
  String get uiShowDemoSignIn => 'Firebase demo sign-in';

  @override
  String get uiEmail => 'Email';

  @override
  String get uiPassword => 'Password';

  @override
  String get uiSignInDemo => 'Sign in to demo';

  @override
  String get msgGoogleSignInUnavailable =>
      'Google sign-in is unavailable. Use Firebase demo sign-in or contact your administrator.';

  @override
  String get msgSignInFailed =>
      'Could not sign in. Check your demo account details.';

  @override
  String get msgAssistantUnavailable =>
      'Reporting assistant unavailable. You can continue with text.';

  @override
  String get msgFinishPending =>
      'Finish the pending submission before adding to this report.';

  @override
  String get msgShortenDraft =>
      'Shorten the current report draft before adding this statement.';

  @override
  String get msgFinishPendingVoice =>
      'Finish the pending submission before adding a voice draft.';

  @override
  String get msgShortenVoiceDraft =>
      'Shorten the existing draft before adding the voice draft.';

  @override
  String get msgDraftUnreadable =>
      'Saved draft could not be read. Please re-enter the details.';

  @override
  String get msgDraftNotSaved => 'Draft could not be saved locally.';

  @override
  String get msgChatNotSaved => 'Chat could not be saved on this device.';

  @override
  String get msgReviewFirst => 'Review and confirm this report first.';

  @override
  String get msgCleanupFailed =>
      'Ticket saved, but local draft cleanup failed. Retry safely.';

  @override
  String get msgNetwork =>
      'Could not reach or complete the request. Your draft is preserved. Check your connection and retry.';

  @override
  String get msgRequestFailed => 'The request failed. Your draft is preserved.';

  @override
  String get msgCheckUnavailable => 'Check unavailable.';

  @override
  String get msgAttachmentType => 'Choose an image, video, or PDF up to 8 MB.';

  @override
  String get msgFileOpen => 'Could not open the selected file.';

  @override
  String get msgAttachmentSend => 'Could not send the attachment. Try again.';

  @override
  String get msgDeviceAndroidOnly =>
      'Device settings review is available on Android.';

  @override
  String get msgDeviceCanceled => 'Device settings review canceled.';

  @override
  String get msgDeviceUnavailable =>
      'Device settings are unavailable. Review them in Android Settings.';

  @override
  String get msgLockOn => 'A secure screen lock is configured.';

  @override
  String get msgLockOff =>
      'Set a PIN, pattern, or password in Android Settings to protect this device.';

  @override
  String get msgNoServices =>
      'Android reports no enabled accessibility services.';

  @override
  String get msgServicesOn => 'Enabled accessibility services:';

  @override
  String get msgServiceBoth => 'can read screen content and perform gestures.';

  @override
  String get msgServiceRead => 'can read screen content.';

  @override
  String get msgServiceGesture => 'can perform gestures.';

  @override
  String get msgReviewServices =>
      'Review unfamiliar services in Settings → Accessibility, especially those that can read screen content or perform gestures. Keep any services you rely on.';

  @override
  String get msgBriefingLimits =>
      'These checks cover screen lock and accessibility only. An enabled service alone does not establish misuse.';

  @override
  String get msgVoiceFinishing => 'Finishing the voice turn…';

  @override
  String get msgVoiceStopped => 'Voice stopped.';

  @override
  String get msgVoicePaused =>
      'Voice paused. Start again or continue with text.';

  @override
  String get msgVoiceLiveTimeout => 'Live voice timed out.';

  @override
  String get msgVoicePartial =>
      'Voice disconnected. The partial reply is shown in text.';

  @override
  String get msgVoiceConnecting => 'Connecting to voice…';

  @override
  String get msgVoiceConnTimeout => 'Voice connection timed out.';

  @override
  String get msgVoiceDisconnected => 'Voice disconnected.';

  @override
  String get msgVoiceUnavailableShort => 'Voice unavailable.';

  @override
  String get msgVoiceUnavailableText =>
      'Voice unavailable. The reply is shown in text.';

  @override
  String get msgMicStopped =>
      'Microphone stopped. Start again or continue with text.';

  @override
  String get msgMicUnavailable => 'Microphone unavailable. Continue with text.';

  @override
  String get msgVoiceReplyTimeout => 'Voice reply timed out. Please retry.';

  @override
  String get msgVoiceNoAudio =>
      'Voice audio unavailable. The reply is shown in text.';

  @override
  String get msgVoiceInterrupted => 'Voice was interrupted.';

  @override
  String get msgPlaybackFailed =>
      'Voice playback failed. The reply is shown in text if available.';

  @override
  String get msgVoiceReviewDraft => 'Voice stopped. Review your ticket draft.';

  @override
  String get msgVoiceReviewStatements =>
      'Voice stopped. Review captured statements.';

  @override
  String get msgMicStoppedText => 'Microphone stopped. Continue with text.';

  @override
  String get msgVoiceContinue =>
      'Voice stopped. Continue with text or start again.';

  @override
  String get msgAttachmentAnswered =>
      'This attachment was answered in text. You can continue with voice.';

  @override
  String get msgImageInterrupted =>
      'Voice stopped before the image reply finished. Reattach it to try again.';

  @override
  String get msgReplyFailed =>
      'The reply could not be completed. Retry voice or resend your message.';

  @override
  String get msgVoiceExpired =>
      'Voice session expired. Start again or continue with text.';

  @override
  String get msgVoiceDisconnectedRetry =>
      'Voice disconnected. Start again or continue with text.';

  @override
  String get msgVoiceServiceError =>
      'The voice service could not complete the reply.';

  @override
  String get msgLanguageChanged =>
      'Language changed. Start a new voice session or continue with text.';

  @override
  String get uiChooseLanguage => 'Choose your language';

  @override
  String get uiAssistantVoice => 'Assistant voice';

  @override
  String get uiVoiceFemale => 'Female';

  @override
  String get uiVoiceMale => 'Male';

  @override
  String get profileTitle => 'Profile';

  @override
  String get profileMyReports => 'My reports';

  @override
  String get profileWorkDetails => 'Work details';

  @override
  String get profileNotice =>
      'Saved on this device. Your department, location, job role and device are shared with the AI assistant and added to reports you submit. Your name is not.';

  @override
  String get profileName => 'Name';

  @override
  String get profileDepartment => 'Department';

  @override
  String get profileLocation => 'Work location';

  @override
  String get profileJobRole => 'Job role';

  @override
  String get profileDevice => 'Work device';

  @override
  String get profileSave => 'Save profile';

  @override
  String get profileSaved => 'Profile saved.';

  @override
  String get profileNotSaved => 'Profile could not be saved on this device.';

  @override
  String get profileSignOut => 'Sign out';

  @override
  String get profileSignOutFailed => 'Could not sign out. Try again.';
}

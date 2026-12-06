// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Kannada (`kn`).
class AppLocalizationsKn extends AppLocalizations {
  AppLocalizationsKn([String locale = 'kn']) : super(locale);

  @override
  String get unknown => 'ಅಜ್ಞಾತ';

  @override
  String get check => 'ಪರಿಶೀಲನೆ';

  @override
  String get reports => 'ವರದಿಗಳು';

  @override
  String get apps => 'ಪ್ರವೇಶ';

  @override
  String get settings => 'ಸೆಟ್ಟಿಂಗ್‌ಗಳು';

  @override
  String get language => 'ಭಾಷೆ';

  @override
  String get theme => 'ಗೋಚರತೆ';

  @override
  String get system => 'ಸಿಸ್ಟಮ್';

  @override
  String get light => 'ಲೈಟ್';

  @override
  String get dark => 'ಡಾರ್ಕ್';

  @override
  String get message => 'ಸಂದೇಶ';

  @override
  String get send => 'ಕಳುಹಿಸಿ';

  @override
  String get start => 'ಮೈಕ್ರೊಫೋನ್ ಪ್ರಾರಂಭಿಸಿ';

  @override
  String get stop => 'ಮೈಕ್ರೊಫೋನ್ ನಿಲ್ಲಿಸಿ';

  @override
  String get local =>
      'ಮೈಕ್ರೊಫೋನ್ ಆನ್ · ಧ್ವನಿ ಉಳಿಸಲಾಗುವುದಿಲ್ಲ ಅಥವಾ ಕಳುಹಿಸಲಾಗುವುದಿಲ್ಲ';

  @override
  String get soon => 'AI ಸಂಭಾಷಣೆ ನಂತರ ಬರಲಿದೆ';

  @override
  String get scan => 'ಆ್ಯಪ್ ಪರಿಶೀಲಿಸಿ';

  @override
  String get search => 'ಆ್ಯಪ್ ಹುಡುಕಿ';

  @override
  String get permissions => 'ಅನುಮತಿಗಳು';

  @override
  String get granted => 'ಅನುಮತಿಸಲಾಗಿದೆ';

  @override
  String get notGranted => 'ಅನುಮತಿ ಇಲ್ಲ';

  @override
  String get openSettings => 'ಸೆಟ್ಟಿಂಗ್‌ಗಳನ್ನು ತೆರೆಯಿರಿ';

  @override
  String get unavailable => 'iOS ನಲ್ಲಿ ಲಭ್ಯವಿಲ್ಲ';

  @override
  String get micDenied => 'ಮೈಕ್ರೊಫೋನ್ ಅನುಮತಿ ನೀಡಿಲ್ಲ.';

  @override
  String get micUnavailable => 'ಮೈಕ್ರೊಫೋನ್ ಲಭ್ಯವಿಲ್ಲ.';

  @override
  String get iosGuide => 'iOS ಸೆಟ್ಟಿಂಗ್‌ಗಳಲ್ಲಿ ಅನುಮತಿಗಳನ್ನು ನೋಡಿ.';

  @override
  String get visibilityNote =>
      'ಗೋಚರ ಲಾಂಚರ್ ಆ್ಯಪ್‌ಗಳು ಮಾತ್ರ · ಅನುಮತಿ ಬಳಕೆಯ ಪುರಾವೆಯಲ್ಲ.';

  @override
  String welcomeName(String name) {
    return 'ನಮಸ್ಕಾರ, $name';
  }

  @override
  String reportCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ವರದಿಗಳು',
      one: '1 ವರದಿ',
      zero: 'ವರದಿಗಳಿಲ್ಲ',
    );
    return '$_temp0';
  }

  @override
  String get accessUnavailable => 'ಆ್ಯಪ್‌ಗಳನ್ನು ಲೋಡ್ ಮಾಡಲು ಸಾಧ್ಯವಾಗಲಿಲ್ಲ.';

  @override
  String get settingsUnavailable => 'ಸೆಟ್ಟಿಂಗ್‌ಗಳನ್ನು ತೆರೆಯಲು ಸಾಧ್ಯವಾಗಲಿಲ್ಲ.';

  @override
  String get consentEyebrow => 'ಗೌಪ್ಯತೆ ಮತ್ತು ಸಮ್ಮತಿ';

  @override
  String get consentHeadline => 'ವರದಿ ಮಾಡುವ ಮೊದಲು ಪರಿಶೀಲಿಸಿ';

  @override
  String get consentIntro =>
      'ನಿಮ್ಮ ವರದಿಯು ಉದ್ಯೋಗಿ ಭದ್ರತಾ ತಂಡಕ್ಕೆ ತಲುಪುತ್ತದೆ. ಏನನ್ನು ಹಂಚಿಕೊಳ್ಳಲಾಗುತ್ತದೆ ಎಂಬುದನ್ನು ಪರಿಶೀಲಿಸಿ.';

  @override
  String get consentWordsTitle => 'ನಿಮ್ಮ ಮಾತುಗಳು';

  @override
  String get consentWordsText =>
      'ನೀವು ನೀಡಿದ ವಿವರಣೆ ಮತ್ತು ಟಿಪ್ಪಣಿಗಳನ್ನು ಹಂಚಿಕೊಳ್ಳಲಾಗುತ್ತದೆ.';

  @override
  String get consentChoiceTitle => 'ನಿಮ್ಮ ಆಯ್ಕೆಗಳು';

  @override
  String get consentChoiceText =>
      'ಸಾಧನದ ಪರಿಶೀಲನೆಗಳು ಐಚ್ಛಿಕವಾಗಿವೆ ಮತ್ತು ನೀವು ಅನುಮತಿಸಿದರೆ ಮಾತ್ರ ಒಳಗೊಂಡಿರುತ್ತವೆ.';

  @override
  String get consentStorageTitle => 'ನಿಮ್ಮ ಮಾಹಿತಿ ಎಲ್ಲಿಗೆ ಹೋಗುತ್ತದೆ';

  @override
  String get consentStorageText =>
      'ಡ್ರಾಫ್ಟ್‌ಗಳು ಮತ್ತು ನಿಮ್ಮ ಪ್ರೊಫೈಲ್ ಅನ್ನು ಈ ಸಾಧನದಲ್ಲಿ ಉಳಿಸಲಾಗುತ್ತದೆ. ನೀವು ಅಸಿಸ್ಟೆಂಟ್‌ಗೆ ಹೇಳುವ ವಿಷಯಗಳು ಮತ್ತು ನಿಮ್ಮ ಉಳಿಸಲಾದ ಕೆಲಸದ ವಿವರಗಳನ್ನು Google Gemini ಪ್ರಕ್ರಿಯೆಗೊಳಿಸುತ್ತದೆ. ನಿರ್ವಾಹಕರು ಪರಿಶೀಲಿಸುವುದಕ್ಕಾಗಿ, ನೀವು ಸಲ್ಲಿಸುವ ವರದಿಗಳನ್ನು Anuvach ಸರ್ವರ್‌ನಲ್ಲಿ ಸಂಗ್ರಹಿಸಲಾಗುತ್ತದೆ.';

  @override
  String get consentNotice =>
      'ಸಲ್ಲಿಸುವ ಮೂಲಕ, ನೀವು ನೀತಿ ಉಲ್ಲೇಖಗಳು ಮತ್ತು ವರದಿ ಮಾಡುವ ಮಾರ್ಗಸೂಚಿಗಳನ್ನು ಒಪ್ಪುತ್ತೀರಿ.';

  @override
  String get consentContinue => 'ಮುಂದುವರಿಯಿರಿ';

  @override
  String get describeIncident => 'ಘಟನೆಯನ್ನು ವಿವರಿಸಿ';

  @override
  String get whatHappened => 'ಏನಾಯಿತು?';

  @override
  String get reviewReport => 'ವರದಿಯನ್ನು ಪರಿಶೀಲಿಸಿ';

  @override
  String get reviewBeforeSending => 'ಕಳುಹಿಸುವ ಮೊದಲು ಪರಿಶೀಲಿಸಿ';

  @override
  String get reviewFactsDescription =>
      'ನೀವು ನಮೂದಿಸಿದ ವಿವರಗಳು ಮತ್ತು ಐಚ್ಛಿಕ ತಪಾಸಣೆಗಳು ಕೆಳಗೆ ಪಟ್ಟಿಮಾಡಲಾಗಿದೆ.';

  @override
  String get reviewConfirmationIncluded => 'ದೃಢೀಕರಣವನ್ನು ಸೇರಿಸಲಾಗಿದೆ';

  @override
  String get reviewConfirmFacts =>
      'ನಾನು ಈ ಮಾಹಿತಿಯನ್ನು ಪರಿಶೀಲಿಸಿದ್ದೇನೆ ಮತ್ತು ದೃಢೀಕರಿಸುತ್ತೇನೆ.';

  @override
  String get submitting => 'ಸಲ್ಲಿಸಲಾಗುತ್ತಿದೆ…';

  @override
  String get confirmAndSubmit => 'ದೃಢೀಕರಿಸಿ ಮತ್ತು ಸಲ್ಲಿಸಿ';

  @override
  String get backDraftPreserved => 'ಕರಡು ಉಳಿಸಲಾಗಿದೆ';

  @override
  String get backToEdit => 'ಸಂಪಾದಿಸಲು ಹಿಂತಿರುಗಿ';

  @override
  String get sampleExample => 'ಮಾದರಿ ಪ್ರದರ್ಶನ ಉದಾಹರಣೆ';

  @override
  String get pendingSubmission => 'ಸಲ್ಲಿಕೆ ಬಾಕಿ ಇದೆ';

  @override
  String get appNameOptional => 'ಆ್ಯಪ್ ಹೆಸರು (ಐಚ್ಛಿಕ)';

  @override
  String get evidenceNotesOptional => 'ಪುರಾವೆ ಟಿಪ್ಪಣಿಗಳು (ಐಚ್ಛಿಕ)';

  @override
  String get descriptionTooShort => 'ವಿವರಣೆ ತುಂಬಾ ಚಿಕ್ಕದಾಗಿದೆ.';

  @override
  String get reportLanguageLabel => 'ವರದಿಯ ಭಾಷೆ';

  @override
  String get englishLanguage => 'ಇಂಗ್ಲಿಷ್';

  @override
  String get hindiLanguage => 'ಹಿಂದಿ';

  @override
  String get mixedLanguage => 'ಮಿಶ್ರ ಭಾಷೆ';

  @override
  String get incidentTypeLabel => 'ಘಟನೆಯ ಪ್ರಕಾರ';

  @override
  String get supportCall => 'ಬೆಂಬಲ ಕರೆ';

  @override
  String get suspiciousMessage => 'ಅನುಮಾನಾಸ್ಪದ ಸಂದೇಶ';

  @override
  String get mistakenReport => 'ತಪ್ಪಾದ ವರದಿ';

  @override
  String get otherIncident => 'ಇತರ ಘಟನೆ';

  @override
  String get optionalDeviceReview => 'ಐಚ್ಛಿಕ ಸಾಧನ ಪರಿಶೀಲನೆ';

  @override
  String get androidDeviceReview => 'Android ಸಾಧನ ಪರಿಶೀಲನೆ';

  @override
  String get iosDeviceReview => 'iOS ಸಾಧನ ಪರಿಶೀಲನೆ';

  @override
  String get allowOneCheck => 'ಒಂದು ಪರಿಶೀಲನೆಯನ್ನು ಅನುಮತಿಸಿ';

  @override
  String get checkExplanation =>
      'ಸಾಧನದ ಭದ್ರತಾ ಸ್ಥಿತಿಯನ್ನು ಪರಿಶೀಲಿಸಲು ಅನುಮತಿಸಿ.';

  @override
  String get cancelAction => 'ರದ್ದುಮಾಡಿ';

  @override
  String get checkAndInclude => 'ಪರಿಶೀಲಿಸಿ ಮತ್ತು ಸೇರಿಸಿ';

  @override
  String get checking => 'ಪರಿಶೀಲಿಸಲಾಗುತ್ತಿದೆ…';

  @override
  String get reviewDeviceCheck => 'ಸಾಧನ ಪರಿಶೀಲನೆ';

  @override
  String get removeObservation => 'ತೆಗೆದುಹಾಕಿ';

  @override
  String get detailTitle => 'ವರದಿಯ ವಿವರ';

  @override
  String get ticketDetails => 'ಟಿಕೆಟ್ ವಿವರಗಳು';

  @override
  String get refreshStatus => 'ಸ್ಥಿತಿಯನ್ನು ನವೀಕರಿಸಿ';

  @override
  String get latestUpdate => 'ಇತ್ತೀಚಿನ ಮಾಹಿತಿ';

  @override
  String get statusLabel => 'ಸ್ಥಿತಿ';

  @override
  String get statusSubmitted => 'ಸಲ್ಲಿಸಲಾಗಿದೆ';

  @override
  String get statusInReview => 'ಪರಿಶೀಲನೆಯಲ್ಲಿದೆ';

  @override
  String get statusAwaitingEmployee => 'ಉದ್ಯೋಗಿಯ ಪ್ರತಿಕ್ರಿಯೆಗಾಗಿ ಕಾಯುತ್ತಿದೆ';

  @override
  String get statusEscalated => 'ಹೆಚ್ಚಿನ ಪರಿಶೀಲನೆಗೆ ಕಳುಹಿಸಲಾಗಿದೆ';

  @override
  String get statusClosed => 'ಮುಚ್ಚಲಾಗಿದೆ';

  @override
  String get submittedAt => 'ಸಲ್ಲಿಸಲಾಗಿದೆ';

  @override
  String get updatedAt => 'ನವೀಕರಿಸಲಾಗಿದೆ';

  @override
  String get timesInUtc => 'ಸಮಯಗಳನ್ನು UTCಯಲ್ಲಿ ತೋರಿಸಲಾಗಿದೆ.';

  @override
  String get helpTitle => 'ಸಹಾಯ, ಗೌಪ್ಯತೆ ಮತ್ತು ಸೆಟ್ಟಿಂಗ್‌ಗಳು';

  @override
  String get stayInControl => 'ನಿಯಂತ್ರಣ ನಿಮ್ಮ ಕೈಯಲ್ಲಿದೆ.';

  @override
  String get helpIntro =>
      'ಏನನ್ನು ಹಂಚಿಕೊಳ್ಳಲಾಗುತ್ತದೆ, ಸಂಗ್ರಹಿಸಲಾಗುತ್ತದೆ ಮತ್ತು ಈ ಹಂತದಲ್ಲಿ ಏನನ್ನು ಪರಿಶೀಲಿಸಬಹುದು ಎಂಬುದನ್ನು ತಿಳಿಯಿರಿ.';

  @override
  String get reportExplained => 'ನಿಮ್ಮ ವರದಿಯ ವಿವರಣೆ';

  @override
  String get demoConnection => 'ಪ್ರದರ್ಶನ ಸಂಪರ್ಕ';

  @override
  String get openAppSettings => 'ಈ ಆ್ಯಪ್‌ನ ಸೆಟ್ಟಿಂಗ್‌ಗಳನ್ನು ತೆರೆಯಿರಿ';

  @override
  String get stepDescribe => 'ವಿವರಿಸಿ';

  @override
  String get stepReview => 'ಪರಿಶೀಲಿಸಿ';

  @override
  String get stepSubmit => 'ಸಲ್ಲಿಸಿ';

  @override
  String get submittedStatements => 'ಸಲ್ಲಿಸಲಾದ ಹೇಳಿಕೆಗಳು';

  @override
  String get employeeReported => 'ಉದ್ಯೋಗಿ ವರದಿ ಮಾಡಿದ್ದಾರೆ';

  @override
  String get descriptionLabel => 'ವಿವರಣೆ';

  @override
  String get appNameLabel => 'ಆ್ಯಪ್ ಹೆಸರು';

  @override
  String get evidenceNotesLabel => 'ಪುರಾವೆ ಟಿಪ್ಪಣಿಗಳು';

  @override
  String get notSupplied => 'ನೀಡಲಾಗಿಲ್ಲ';

  @override
  String get demoEmployeeIdentity => 'ಡೆಮೊ ಉದ್ಯೋಗಿ ಗುರುತು';

  @override
  String get optionalChecks => 'ಐಚ್ಛಿಕ ತಪಾಸಣೆಗಳು';

  @override
  String get deviceObserved => 'ಸಾಧನ ಅವಲೋಕನಗಳು';

  @override
  String get noDeviceFacts => 'ಯಾವುದೇ ಸಾಧನ ಮಾಹಿತಿ ಲಭ್ಯವಿಲ್ಲ.';

  @override
  String get secureScreenLock => 'ಸುರಕ್ಷಿತ ಸ್ಕ್ರೀನ್ ಲಾಕ್';

  @override
  String get configured => 'ಕಾನ್ಫಿಗರ್ ಮಾಡಲಾಗಿದೆ';

  @override
  String get notConfigured => 'ಕಾನ್ಫಿಗರ್ ಮಾಡಲಾಗಿಲ್ಲ';

  @override
  String get publicApiClientReported => 'ಸಾರ್ವಜನಿಕ API ಕ್ಲೈಂಟ್ ವರದಿ ಮಾಡಿದೆ';

  @override
  String get checkedAt => 'ಪರಿಶೀಲಿಸಿದ ಸಮಯ';

  @override
  String get observationDisclaimer =>
      'ಅವಲೋಕನಗಳು ಸಾಧನದ ಭದ್ರತಾ ಸ್ಥಿತಿಯನ್ನು ಮಾತ್ರ ತೋರಿಸುತ್ತವೆ.';

  @override
  String get helpStorage => 'ಸಂಗ್ರಹಣೆ ಮತ್ತು ಗೌಪ್ಯತೆ';

  @override
  String get helpSettings => 'ಸೆಟ್ಟಿಂಗ್‌ಗಳು ಮತ್ತು ನಿಯಂತ್ರಣಗಳು';

  @override
  String get helpRoles => 'ಪಾತ್ರಗಳು ಮತ್ತು ಜವಾಬ್ದಾರಿಗಳು';

  @override
  String get settingsOpenError => 'ಸೆಟ್ಟಿಂಗ್‌ಗಳನ್ನು ತೆರೆಯಲು ಸಾಧ್ಯವಾಗಲಿಲ್ಲ.';

  @override
  String get apiAddressLabel => 'API ವಿಳಾಸ';

  @override
  String get apiBuildHint => 'ನಿರ್ಮಾಣ ಆವೃತ್ತಿ ಮತ್ತು API ಮಾಹಿತಿ';

  @override
  String get voiceWelcome => 'ಮಾತನಾಡೋಣ.';

  @override
  String get voiceWelcomeHint =>
      'ಏನಾಯಿತು ಎಂದು ಹೇಳಿ. ಮಾತನಾಡಬಹುದು ಅಥವಾ ಟೈಪ್ ಮಾಡಬಹುದು.';

  @override
  String get voiceAssistant => 'ಅನುವಾಚ್ ಸಹಾಯಕ';

  @override
  String get voiceYou => 'ನೀವು';

  @override
  String get voiceReady => 'ಕೇಳಲು ಸಿದ್ಧ';

  @override
  String get voiceConnecting => 'ಸಂಪರ್ಕಿಸುತ್ತಿದೆ…';

  @override
  String get voiceListening => 'ಕೇಳುತ್ತಿದೆ';

  @override
  String get voiceThinking => 'ಯೋಚಿಸುತ್ತಿದೆ…';

  @override
  String get voiceSpeaking => 'ಮಾತನಾಡುತ್ತಿದೆ';

  @override
  String get voiceEnding => 'ಮುಗಿಸುತ್ತಿದೆ…';

  @override
  String get voiceUnavailable => 'ಧ್ವನಿ ಸೌಲಭ್ಯ ಲಭ್ಯವಿಲ್ಲ. ಟೈಪ್ ಮಾಡಬಹುದು.';

  @override
  String get voicePartial => 'ನೇರ ಪ್ರತಿಲಿಪಿ';

  @override
  String get voiceCorrect => 'ಪ್ರತಿಲಿಪಿ ತಿದ್ದಿ';

  @override
  String get voiceUse => 'ವರದಿಗೆ ಸೇರಿಸಿ';

  @override
  String get voiceDraft => 'ವರದಿಯ ಕರಡು ನೋಡಿ';

  @override
  String get voiceStart => 'ಧ್ವನಿ ಪ್ರಾರಂಭಿಸಿ';

  @override
  String get voiceEnd => 'ಧ್ವನಿ ನಿಲ್ಲಿಸಿ';

  @override
  String get voicePause => 'ರೆಕಾರ್ಡಿಂಗ್ ನಿಲ್ಲಿಸಿ';

  @override
  String get voiceApply => 'ತಿದ್ದುಪಡಿ ಅನ್ವಯಿಸಿ';

  @override
  String get voiceType => 'ಸಂದೇಶ ಟೈಪ್ ಮಾಡಿ';

  @override
  String get noReports => 'ಇನ್ನೂ ವರದಿಗಳಿಲ್ಲ';

  @override
  String get reportHistoryHint =>
      'ಸಲ್ಲಿಸಿದ ಟಿಕೆಟ್‌ಗಳು ಮತ್ತು ಅವುಗಳ ಇತ್ತೀಚಿನ ಸ್ಥಿತಿ ಇಲ್ಲಿ ಕಾಣಿಸುತ್ತವೆ.';

  @override
  String get refreshReports => 'ವರದಿಗಳನ್ನು ರಿಫ್ರೆಶ್ ಮಾಡಿ';

  @override
  String get tryAgain => 'ಮತ್ತೆ ಪ್ರಯತ್ನಿಸಿ';

  @override
  String get showReports => 'ವರದಿಗಳನ್ನು ತೋರಿಸಿ';

  @override
  String get callPrompt => 'ನನಗೆ ಕರೆ ಮಾಡಿದವರು ತಮ್ಮನ್ನು ಹೀಗೆ ಪರಿಚಯಿಸಿಕೊಂಡರು';

  @override
  String get messagePrompt => 'ನನಗೆ ಬಂದ ಸಂದೇಶದಲ್ಲಿ ಹೀಗೆ ಮಾಡಲು ಕೇಳಿದರು';

  @override
  String get voiceLogoStart => 'ಅನುವಾಚ್ ಲೋಗೋ ಮೂಲಕ ಧ್ವನಿ ಪ್ರಾರಂಭಿಸಿ';

  @override
  String get accessOverview => 'ಅಪ್ಲಿಕೇಶನ್ ಪ್ರವೇಶದ ಅವಲೋಕನ';

  @override
  String get accessBriefing => 'ಪ್ರವೇಶಿಸುವಿಕೆ ಸಾರಾಂಶ';

  @override
  String get accessBriefingUnavailable =>
      'Gemini ಸಾರಾಂಶ ಇಲ್ಲಿ ಲಭ್ಯವಿಲ್ಲ. ಅಪ್ಲಿಕೇಶನ್‌ಗಳು ಮತ್ತು ಸೆಟ್ಟಿಂಗ್‌ಗಳನ್ನು ಸಾಧನದಲ್ಲಿ ನೋಡಬಹುದು.';

  @override
  String get voiceStartupNotice =>
      'ಮಾದರಿ ವಿವರಗಳನ್ನು ಮಾತ್ರ ಬಳಸಿ. Android ನಲ್ಲಿ ಧ್ವನಿಯನ್ನು ಪ್ರಾರಂಭಿಸುವ ಗುಂಡಿಯನ್ನು ಒತ್ತಿದಾಗ ರೆಕಾರ್ಡಿಂಗ್ ಪ್ರಾರಂಭವಾಗುತ್ತದೆ. ಧ್ವನಿಯನ್ನು ನಿಲ್ಲಿಸುವವರೆಗೆ ಅಥವಾ ಪರಿಶೀಲನೆ ಪರದೆಯಿಂದ ಹೊರಡುವವರೆಗೆ ಮೈಕ್ರೊಫೋನ್ ಆಡಿಯೊ ವರದಿ ಸಹಾಯಕನಿಗೆ ಕಳುಹಿಸಲಾಗುತ್ತದೆ.';

  @override
  String get chats => 'ಚಾಟ್‌ಗಳು';

  @override
  String get newChat => 'ಹೊಸ ಚಾಟ್';

  @override
  String get reportsOverview => 'ವರದಿಗಳ ಅವಲೋಕನ';

  @override
  String get reportCountsUnavailable => 'ವರದಿಗಳ ಸಂಖ್ಯೆ ಲಭ್ಯವಿಲ್ಲ.';

  @override
  String get scamTips => 'ವಂಚನೆ ತಡೆಯುವ ಸಲಹೆಗಳು';

  @override
  String get protectCodes =>
      'OTP ಮತ್ತು PIN ಅನ್ನು ಖಾಸಗಿಯಾಗಿ ಇಡಿ. ಯಾರಾದರೂ ಕೋಡ್ ಕೇಳಿದರೆ ಕರೆ ಮುಗಿಸಿ ಸಂಸ್ಥೆಯನ್ನು ನೇರವಾಗಿ ಸಂಪರ್ಕಿಸಿ.';

  @override
  String get verifyRequests =>
      'ತಕ್ಷಣ ಕ್ರಮ ಕೈಗೊಳ್ಳಲು ಅಥವಾ ಲಿಂಕ್ ತೆರೆಯಲು ಸಂದೇಶ ಹೇಳಿದರೆ ಸಂಸ್ಥೆಯ ಅಧಿಕೃತ ಆ್ಯಪ್ ಅಥವಾ ವೆಬ್‌ಸೈಟ್‌ನಲ್ಲಿ ಪರಿಶೀಲಿಸಿ.';

  @override
  String get reportFraudPrompt =>
      'ಭಾರತದಲ್ಲಿ ಆರ್ಥಿಕ ಸೈಬರ್ ವಂಚನೆಗೆ ತಕ್ಷಣ 1930ಕ್ಕೆ ಕರೆ ಮಾಡಿ ಅಥವಾ ಅಧಿಕೃತ ಪೋರ್ಟಲ್‌ನಲ್ಲಿ ವರದಿ ಮಾಡಿ.';

  @override
  String get descriptionTranslation => 'ವಿವರಣೆಯನ್ನು ಅನುವಾದಿಸಿ';

  @override
  String get descriptionTranslationUnavailable =>
      'ಅನುವಾದ ಲಭ್ಯವಿಲ್ಲ. ಮೂಲ ವಿವರಣೆ ಕೆಳಗಿದೆ.';

  @override
  String get launcherApps => 'ಕಾಣಿಸುವ ಆ್ಯಪ್‌ಗಳು';

  @override
  String get nonLauncherApps => 'ಕಾಣಿಸದ ಆ್ಯಪ್‌ಗಳು';

  @override
  String get appInventoryCoverage =>
      'Android ತೋರಿಸುವ ಆ್ಯಪ್‌ಗಳು ಮಾತ್ರ ಪಟ್ಟಿಯಲ್ಲಿವೆ. ಐಕಾನ್ ಇಲ್ಲದಿರುವುದು ಅಥವಾ ಅನುಮತಿ ಇರುವುದು ದುರ್ಬಳಕೆಯ ಪುರಾವೆಯಲ್ಲ.';

  @override
  String get openAccessibilitySettings =>
      'Android ಪ್ರವೇಶಿಸುವಿಕೆ ಸೆಟ್ಟಿಂಗ್‌ಗಳನ್ನು ತೆರೆಯಿರಿ';

  @override
  String get systemApps => 'ಸಿಸ್ಟಮ್ ಆ್ಯಪ್‌ಗಳು';

  @override
  String get uncategorizedApps => 'ವರ್ಗೀಕರಿಸದ ಆ್ಯಪ್‌ಗಳು';

  @override
  String get noMatchingApps => 'ಹೊಂದುವ ಆ್ಯಪ್‌ಗಳಿಲ್ಲ.';

  @override
  String get otherPermissions => 'ಇತರ ಅನುಮತಿಗಳು';

  @override
  String get uiReportUpdates => 'ವರದಿಯ ಅಪ್‌ಡೇಟ್‌ಗಳು';

  @override
  String get uiRenameChat => 'ಚಾಟ್ ಹೆಸರು ಬದಲಾಯಿಸಿ';

  @override
  String get uiDeleteChat => 'ಚಾಟ್ ಡಿಲೀಟ್ ಮಾಡಿ';

  @override
  String get uiDeleteChatConfirm => 'ಈ ಚಾಟ್ ಡಿಲೀಟ್ ಮಾಡಬೇಕೇ?';

  @override
  String get uiReportingTranscript => 'ವರದಿಯ ಟ್ರಾನ್ಸ್‌ಕ್ರಿಪ್ಟ್';

  @override
  String get uiReportingAssistant => 'ವರದಿ ಅಸಿಸ್ಟೆಂಟ್';

  @override
  String get uiEmployee => 'ಉದ್ಯೋಗಿ';

  @override
  String get uiRemainingQuestions => 'ಉಳಿದ ಪ್ರಶ್ನೆಗಳು';

  @override
  String get uiAskingAssistant => 'ವರದಿ ಅಸಿಸ್ಟೆಂಟ್ ಅನ್ನು ಕೇಳಲಾಗುತ್ತಿದೆ…';

  @override
  String get uiAskAssistant => 'ವರದಿ ಅಸಿಸ್ಟೆಂಟ್ ಅನ್ನು ಕೇಳಿ';

  @override
  String get uiIncludedLockCheck =>
      'ಒಳಗೊಂಡಿರುವ ಪರಿಶೀಲನೆ: ಸುರಕ್ಷಿತ ಸ್ಕ್ರೀನ್ ಲಾಕ್';

  @override
  String get uiReviewDeviceQuestion => 'ಡಿವೈಸ್ ಸೆಟ್ಟಿಂಗ್‌ಗಳನ್ನು ಪರಿಶೀಲಿಸಬೇಕೇ?';

  @override
  String get uiReviewDeviceExplain =>
      'Anuvach ನಿಮ್ಮ ಸ್ಕ್ರೀನ್ ಲಾಕ್ ಮತ್ತು ಸಕ್ರಿಯಗೊಳಿಸಲಾದ ಆಕ್ಸೆಸಿಬಿಲಿಟಿ ಸೇವೆಗಳನ್ನು ಪರಿಶೀಲಿಸುತ್ತದೆ. ಫಲಿತಾಂಶಗಳು ಇದೇ ಡಿವೈಸ್‌ನಲ್ಲಿ ಉಳಿಯುತ್ತವೆ.';

  @override
  String get uiReviewSettings => 'ಸೆಟ್ಟಿಂಗ್‌ಗಳನ್ನು ಪರಿಶೀಲಿಸಿ';

  @override
  String get uiAttachmentIncluded => 'ನೀವು ಈ ಮೆಸೇಜ್ ಕಳುಹಿಸಿದಾಗ ಸೇರಿಸಲಾಗುತ್ತದೆ';

  @override
  String get uiRetryVoice => 'ವಾಯ್ಸ್ ಮತ್ತೆ ಪ್ರಯತ್ನಿಸಿ';

  @override
  String get uiAttachFile => 'ಫೈಲ್ ಅಟ್ಯಾಚ್ ಮಾಡಿ';

  @override
  String get uiAttachmentQuestion =>
      'ಈ ಅಟ್ಯಾಚ್‌ಮೆಂಟ್‌ನಲ್ಲಿ ನಾನು ಏನನ್ನು ಗಮನಿಸಬೇಕು?';

  @override
  String get uiBriefingHint =>
      'ನಿಮಗೆ ತಿಳಿಯದ ಯಾವುದೇ ಸೆಟ್ಟಿಂಗ್‌ಗಳಿವೆಯೇ ಎಂದು ತಿಳಿಯಲು ನಿಮ್ಮ ಸ್ಕ್ರೀನ್ ಲಾಕ್ ಮತ್ತು ಆಕ್ಸೆಸಿಬಿಲಿಟಿ ಸೇವೆಗಳನ್ನು ಪರಿಶೀಲಿಸಿ.';

  @override
  String get uiReviewDeviceSettings => 'ಡಿವೈಸ್ ಸೆಟ್ಟಿಂಗ್‌ಗಳನ್ನು ಪರಿಶೀಲಿಸಿ';

  @override
  String get uiAppsView => 'ಆ್ಯಪ್ಸ್ ವೀಕ್ಷಣೆ';

  @override
  String get uiSensitivePermissions => 'ಸೂಕ್ಷ್ಮ ಅನುಮತಿಗಳು';

  @override
  String get uiVisibleAppsExplore =>
      'ಕಾಣಿಸುವ ಆ್ಯಪ್‌ಗಳು · ಇನ್ನಷ್ಟು ತಿಳಿಯಲು ಟ್ಯಾಪ್ ಮಾಡಿ';

  @override
  String get uiCountsGranted => 'ನೀಡಲಾದ ಅನುಮತಿಗಳ ಸಂಖ್ಯೆಯನ್ನು ತೋರಿಸುತ್ತದೆ.';

  @override
  String get uiNotObserved => 'ಕಂಡುಬಂದಿಲ್ಲ';

  @override
  String get uiShowMoreApps => 'ಇನ್ನಷ್ಟು ಆ್ಯಪ್‌ಗಳನ್ನು ತೋರಿಸಿ';

  @override
  String get uiCamera => 'ಕ್ಯಾಮೆರಾ';

  @override
  String get uiMicrophone => 'ಮೈಕ್ರೊಫೋನ್';

  @override
  String get uiLocation => 'ಲೊಕೇಶನ್';

  @override
  String get uiContacts => 'ಕಾಂಟ್ಯಾಕ್ಟ್‌ಗಳು';

  @override
  String get uiMessages => 'ಮೆಸೇಜ್‌ಗಳು';

  @override
  String get uiCyberCrimePortal => 'ರಾಷ್ಟ್ರೀಯ ಸೈಬರ್ ಕ್ರೈಮ್ ರಿಪೋರ್ಟಿಂಗ್ ಪೋರ್ಟಲ್';

  @override
  String get uiLivePreview => 'ಲೈವ್ ಪ್ರಿವ್ಯೂ';

  @override
  String get uiAssistant => 'ಅಸಿಸ್ಟೆಂಟ್';

  @override
  String get uiSignInTagline =>
      'ಸುರಕ್ಷತಾ ಮಾರ್ಗದರ್ಶನ ಪಡೆಯಿರಿ ಮತ್ತು ಘಟನೆಗಳನ್ನು ವರದಿ ಮಾಡಿ.';

  @override
  String get uiSignInGoogle => 'Google ಮೂಲಕ ಸೈನ್ ಇನ್ ಮಾಡಿ';

  @override
  String get uiHideDemoSignIn => 'ಡೆಮೊ ಸೈನ್-ಇನ್ ಮರೆಮಾಡಿ';

  @override
  String get uiShowDemoSignIn => 'Firebase ಡೆಮೊ ಸೈನ್-ಇನ್';

  @override
  String get uiEmail => 'ಇಮೇಲ್';

  @override
  String get uiPassword => 'ಪಾಸ್‌ವರ್ಡ್';

  @override
  String get uiSignInDemo => 'ಡೆಮೊಗೆ ಸೈನ್ ಇನ್ ಮಾಡಿ';

  @override
  String get msgGoogleSignInUnavailable =>
      'Google ಸೈನ್-ಇನ್ ಲಭ್ಯವಿಲ್ಲ. Firebase ಡೆಮೊ ಸೈನ್-ಇನ್ ಬಳಸಿ ಅಥವಾ ನಿಮ್ಮ ನಿರ್ವಾಹಕರನ್ನು ಸಂಪರ್ಕಿಸಿ.';

  @override
  String get msgSignInFailed =>
      'ಸೈನ್ ಇನ್ ಮಾಡಲು ಸಾಧ್ಯವಾಗಲಿಲ್ಲ. ನಿಮ್ಮ ಡೆಮೊ ಖಾತೆಯ ವಿವರಗಳನ್ನು ಪರಿಶೀಲಿಸಿ.';

  @override
  String get msgAssistantUnavailable =>
      'ವರದಿ ಅಸಿಸ್ಟೆಂಟ್ ಲಭ್ಯವಿಲ್ಲ. ನೀವು ಟೆಕ್ಸ್ಟ್ ಮೂಲಕ ಮುಂದುವರಿಯಬಹುದು.';

  @override
  String get msgFinishPending =>
      'ಈ ವರದಿಗೆ ಸೇರಿಸುವ ಮೊದಲು ಬಾಕಿ ಇರುವ ಸಲ್ಲಿಕೆಯನ್ನು ಪೂರ್ಣಗೊಳಿಸಿ.';

  @override
  String get msgShortenDraft =>
      'ಈ ಹೇಳಿಕೆಯನ್ನು ಸೇರಿಸುವ ಮೊದಲು ದಯವಿಟ್ಟು ಪ್ರಸ್ತುತ ರಿಪೋರ್ಟ್ ಡ್ರಾಫ್ಟ್ ಅನ್ನು ಚಿಕ್ಕದಾಗಿಸಿ.';

  @override
  String get msgFinishPendingVoice =>
      'ವಾಯ್ಸ್ ಡ್ರಾಫ್ಟ್ ಸೇರಿಸುವ ಮೊದಲು ಬಾಕಿ ಇರುವ ಸಲ್ಲಿಕೆಯನ್ನು ಪೂರ್ಣಗೊಳಿಸಿ.';

  @override
  String get msgShortenVoiceDraft =>
      'ವಾಯ್ಸ್ ಡ್ರಾಫ್ಟ್ ಸೇರಿಸುವ ಮೊದಲು ಈಗಿರುವ ಡ್ರಾಫ್ಟ್ ಅನ್ನು ಚಿಕ್ಕದಾಗಿಸಿ.';

  @override
  String get msgDraftUnreadable =>
      'ಉಳಿಸಲಾದ ಡ್ರಾಫ್ಟ್ ಅನ್ನು ಓದಲು ಸಾಧ್ಯವಾಗಲಿಲ್ಲ. ದಯವಿಟ್ಟು ವಿವರಗಳನ್ನು ಮತ್ತೆ ನಮೂದಿಸಿ.';

  @override
  String get msgDraftNotSaved =>
      'ಡ್ರಾಫ್ಟ್ ಅನ್ನು ಲೋಕಲ್ ಆಗಿ ಉಳಿಸಲು ಸಾಧ್ಯವಾಗಲಿಲ್ಲ.';

  @override
  String get msgChatNotSaved => 'ಈ ಸಾಧನದಲ್ಲಿ ಚಾಟ್ ಉಳಿಸಲು ಸಾಧ್ಯವಾಗಲಿಲ್ಲ.';

  @override
  String get msgReviewFirst =>
      'ಮೊದಲು ಈ ರಿಪೋರ್ಟ್ ಅನ್ನು ಪರಿಶೀಲಿಸಿ ಮತ್ತು ಖಚಿತಪಡಿಸಿ.';

  @override
  String get msgCleanupFailed =>
      'ಟಿಕೆಟ್ ಉಳಿಸಲಾಗಿದೆ, ಆದರೆ ಲೋಕಲ್ ಡ್ರಾಫ್ಟ್ ತೆರವುಗೊಳಿಸಲು ಸಾಧ್ಯವಾಗಲಿಲ್ಲ. ಸುರಕ್ಷಿತವಾಗಿ ಪುನಃ ಪ್ರಯತ್ನಿಸಿ.';

  @override
  String get msgNetwork =>
      'ವಿನಂತಿಯನ್ನು ತಲುಪಲು ಅಥವಾ ಪೂರ್ಣಗೊಳಿಸಲು ಸಾಧ್ಯವಾಗಲಿಲ್ಲ. ನಿಮ್ಮ ಡ್ರಾಫ್ಟ್ ಸುರಕ್ಷಿತವಾಗಿದೆ. ನಿಮ್ಮ ಇಂಟರ್ನೆಟ್ ಕನೆಕ್ಷನ್ ಪರಿಶೀಲಿಸಿ ಪುನಃ ಪ್ರಯತ್ನಿಸಿ.';

  @override
  String get msgRequestFailed =>
      'ವಿನಂತಿ ವಿಫಲವಾಗಿದೆ. ನಿಮ್ಮ ಡ್ರಾಫ್ಟ್ ಸುರಕ್ಷಿತವಾಗಿದೆ.';

  @override
  String get msgCheckUnavailable => 'ಪರಿಶೀಲನೆ ಲಭ್ಯವಿಲ್ಲ.';

  @override
  String get msgAttachmentType =>
      '8 MB ವರೆಗಿನ ಚಿತ್ರ, ವೀಡಿಯೊ ಅಥವಾ PDF ಅನ್ನು ಆಯ್ಕೆಮಾಡಿ.';

  @override
  String get msgFileOpen => 'ಆಯ್ಕೆಮಾಡಿದ ಫೈಲ್ ಅನ್ನು ತೆರೆಯಲು ಸಾಧ್ಯವಾಗಲಿಲ್ಲ.';

  @override
  String get msgAttachmentSend =>
      'ಅಟ್ಯಾಚ್‌ಮೆಂಟ್ ಕಳುಹಿಸಲು ಸಾಧ್ಯವಾಗಲಿಲ್ಲ. ದಯವಿಟ್ಟು ಪುನಃ ಪ್ರಯತ್ನಿಸಿ.';

  @override
  String get msgDeviceAndroidOnly =>
      'ಸಾಧನದ ಸೆಟ್ಟಿಂಗ್ಸ್ ಪರಿಶೀಲನೆಯು Android ನಲ್ಲಿ ಲಭ್ಯವಿದೆ.';

  @override
  String get msgDeviceCanceled =>
      'ಸಾಧನದ ಸೆಟ್ಟಿಂಗ್ಸ್ ಪರಿಶೀಲನೆಯನ್ನು ರದ್ದುಗೊಳಿಸಲಾಗಿದೆ.';

  @override
  String get msgDeviceUnavailable =>
      'ಸಾಧನದ ಸೆಟ್ಟಿಂಗ್ಸ್ ಲಭ್ಯವಿಲ್ಲ. ದಯವಿಟ್ಟು Android Settings ನಲ್ಲಿ ಪರಿಶೀಲಿಸಿ.';

  @override
  String get msgLockOn => 'ಸುರಕ್ಷಿತ ಸ್ಕ್ರೀನ್ ಲಾಕ್ ಅನ್ನು ಕಾನ್ಫಿಗರ್ ಮಾಡಲಾಗಿದೆ.';

  @override
  String get msgLockOff =>
      'ಈ ಸಾಧನವನ್ನು ರಕ್ಷಿಸಲು Android Settings ನಲ್ಲಿ PIN, ಪ್ಯಾಟರ್ನ್ ಅಥವಾ ಪಾಸ್‌ವರ್ಡ್ ಹೊಂದಿಸಿ.';

  @override
  String get msgNoServices =>
      'ಯಾವುದೇ accessibility ಸೇವೆಗಳು ಸಕ್ರಿಯವಾಗಿಲ್ಲ ಎಂದು Android ವರದಿ ಮಾಡಿದೆ.';

  @override
  String get msgServicesOn => 'ಸಕ್ರಿಯವಾಗಿರುವ accessibility ಸೇವೆಗಳು:';

  @override
  String get msgServiceBoth =>
      'ಸ್ಕ್ರೀನ್ ವಿಷಯವನ್ನು ಓದಬಹುದು ಮತ್ತು ಗೆಸ್ಚರ್‌ಗಳನ್ನು ನಿರ್ವಹಿಸಬಹುದು.';

  @override
  String get msgServiceRead => 'ಸ್ಕ್ರೀನ್ ವಿಷಯವನ್ನು ಓದಬಹುದು.';

  @override
  String get msgServiceGesture => 'ಗೆಸ್ಚರ್‌ಗಳನ್ನು ನಿರ್ವಹಿಸಬಹುದು.';

  @override
  String get msgReviewServices =>
      'Settings → Accessibility ನಲ್ಲಿ ಅಪರಿಚಿತ ಸೇವೆಗಳನ್ನು ಪರಿಶೀಲಿಸಿ, ವಿಶೇಷವಾಗಿ ಸ್ಕ್ರೀನ್ ವಿಷಯವನ್ನು ಓದುವ ಅಥವಾ ಗೆಸ್ಚರ್‌ಗಳನ್ನು ನಿರ್ವಹಿಸುವ ಸೇವೆಗಳನ್ನು ಗಮನಿಸಿ. ನೀವು ಅವಲಂಬಿಸಿರುವ ಸೇವೆಗಳನ್ನು ಹಾಗೆಯೇ ಇರಿಸಿ.';

  @override
  String get msgBriefingLimits =>
      'ಈ ಪರಿಶೀಲನೆಗಳು ಸ್ಕ್ರೀನ್ ಲಾಕ್ ಮತ್ತು accessibility ಗೆ ಮಾತ್ರ ಸೀಮಿತವಾಗಿವೆ. ಸೇವೆಯೊಂದು ಸಕ್ರಿಯವಾಗಿರುವ ಮಾತ್ರಕ್ಕೆ ಅದು ದುರುಪಯೋಗ ಎಂದು ಪರಿಗಣಿಸಲಾಗುವುದಿಲ್ಲ.';

  @override
  String get msgVoiceFinishing => 'ಧ್ವನಿಯನ್ನು ಮುಕ್ತಾಯಗೊಳಿಸಲಾಗುತ್ತಿದೆ…';

  @override
  String get msgVoiceStopped => 'ಧ್ವನಿ ನಿಂತಿದೆ.';

  @override
  String get msgVoicePaused =>
      'ಧ್ವನಿ ವಿರಾಮಗೊಂಡಿದೆ. ಪುನಃ ಪ್ರಾರಂಭಿಸಿ ಅಥವಾ ಟೆಕ್ಸ್ಟ್ ಮೂಲಕ ಮುಂದುವರಿಯಿರಿ.';

  @override
  String get msgVoiceLiveTimeout => 'ಲೈವ್ ವಾಯ್ಸ್ ಸಮಯ ಮೀರಿದೆ.';

  @override
  String get msgVoicePartial =>
      'ಧ್ವನಿ ಸಂಪರ್ಕ ಕಡಿತಗೊಂಡಿದೆ. ಭಾಗಶಃ ಉತ್ತರವನ್ನು ಟೆಕ್ಸ್ಟ್ ರೂಪದಲ್ಲಿ ತೋರಿಸಲಾಗಿದೆ.';

  @override
  String get msgVoiceConnecting => 'ಧ್ವನಿಗೆ ಕನೆಕ್ಟ್ ಆಗುತ್ತಿದೆ…';

  @override
  String get msgVoiceConnTimeout => 'ಧ್ವನಿ ಸಂಪರ್ಕದ ಸಮಯ ಮೀರಿದೆ.';

  @override
  String get msgVoiceDisconnected => 'ಧ್ವನಿ ಸಂಪರ್ಕ ಕಡಿತಗೊಂಡಿದೆ.';

  @override
  String get msgVoiceUnavailableShort => 'ಧ್ವನಿ ಲಭ್ಯವಿಲ್ಲ.';

  @override
  String get msgVoiceUnavailableText =>
      'ಧ್ವನಿ ಲಭ್ಯವಿಲ್ಲ. ಉತ್ತರವನ್ನು ಟೆಕ್ಸ್ಟ್ ರೂಪದಲ್ಲಿ ತೋರಿಸಲಾಗಿದೆ.';

  @override
  String get msgMicStopped =>
      'ಮೈಕ್ರೊಫೋನ್ ನಿಂತಿದೆ. ಪುನಃ ಪ್ರಾರಂಭಿಸಿ ಅಥವಾ ಟೆಕ್ಸ್ಟ್ ಮೂಲಕ ಮುಂದುವರಿಯಿರಿ.';

  @override
  String get msgMicUnavailable =>
      'ಮೈಕ್ರೊಫೋನ್ ಲಭ್ಯವಿಲ್ಲ. ಟೆಕ್ಸ್ಟ್ ಮೂಲಕ ಮುಂದುವರಿಯಿರಿ.';

  @override
  String get msgVoiceReplyTimeout =>
      'ಧ್ವನಿ ಪ್ರತ್ಯುತ್ತರದ ಸಮಯ ಮೀರಿದೆ. ದಯವಿಟ್ಟು ಪುನಃ ಪ್ರಯತ್ನಿಸಿ.';

  @override
  String get msgVoiceNoAudio =>
      'ಧ್ವನಿ ಆಡಿಯೋ ಲಭ್ಯವಿಲ್ಲ. ಉತ್ತರವನ್ನು ಟೆಕ್ಸ್ಟ್ ರೂಪದಲ್ಲಿ ತೋರಿಸಲಾಗಿದೆ.';

  @override
  String get msgVoiceInterrupted => 'ಧ್ವನಿಗೆ ಅಡಚಣೆಯಾಗಿದೆ.';

  @override
  String get msgPlaybackFailed =>
      'ಧ್ವನಿ ಪ್ಲೇಬ್ಯಾಕ್ ವಿಫಲವಾಗಿದೆ. ಲಭ್ಯವಿದ್ದಲ್ಲಿ ಉತ್ತರವನ್ನು ಟೆಕ್ಸ್ಟ್ ರೂಪದಲ್ಲಿ ತೋರಿಸಲಾಗುತ್ತದೆ.';

  @override
  String get msgVoiceReviewDraft =>
      'ಧ್ವನಿ ನಿಂತಿದೆ. ನಿಮ್ಮ ಟಿಕೆಟ್ ಡ್ರಾಫ್ಟ್ ಅನ್ನು ಪರಿಶೀಲಿಸಿ.';

  @override
  String get msgVoiceReviewStatements =>
      'ಧ್ವನಿ ನಿಂತಿದೆ. ದಾಖಲಾದ ಹೇಳಿಕೆಗಳನ್ನು ಪರಿಶೀಲಿಸಿ.';

  @override
  String get msgMicStoppedText =>
      'ಮೈಕ್ರೊಫೋನ್ ನಿಂತಿದೆ. ಟೆಕ್ಸ್ಟ್ ಮೂಲಕ ಮುಂದುವರಿಯಿರಿ.';

  @override
  String get msgVoiceContinue =>
      'ವಾಯ್ಸ್ ನಿಂತಿದೆ. ಟೆಕ್ಸ್ಟ್ ಮೂಲಕ ಮುಂದುವರಿಯಿರಿ ಅಥವಾ ಮತ್ತೆ ಪ್ರಾರಂಭಿಸಿ.';

  @override
  String get msgAttachmentAnswered =>
      'ಈ ಅಟ್ಯಾಚ್‌ಮೆಂಟ್‌ಗೆ ಟೆಕ್ಸ್ಟ್ ಮೂಲಕ ಉತ್ತರಿಸಲಾಗಿದೆ. ನೀವು ವಾಯ್ಸ್ ಮೂಲಕ ಮುಂದುವರಿಯಬಹುದು.';

  @override
  String get msgImageInterrupted =>
      'ಇಮೇಜ್ ರಿಪ್ಲೈ ಪೂರ್ಣಗೊಳ್ಳುವ ಮೊದಲೇ ವಾಯ್ಸ್ ನಿಂತಿದೆ. ಮತ್ತೆ ಪ್ರಯತ್ನಿಸಲು ಅದನ್ನು ಪುನಃ ಅಟ್ಯಾಚ್ ಮಾಡಿ.';

  @override
  String get msgReplyFailed =>
      'ರಿಪ್ಲೈ ಪೂರ್ಣಗೊಳಿಸಲು ಸಾಧ್ಯವಾಗಲಿಲ್ಲ. ವಾಯ್ಸ್ ಅನ್ನು ಮತ್ತೆ ಪ್ರಯತ್ನಿಸಿ ಅಥವಾ ನಿಮ್ಮ ಮೆಸೇಜ್ ಅನ್ನು ಮರುಕಳುಹಿಸಿ.';

  @override
  String get msgVoiceExpired =>
      'ವಾಯ್ಸ್ ಸೆಷನ್ ಅವಧಿ ಮುಗಿದಿದೆ. ಮತ್ತೆ ಪ್ರಾರಂಭಿಸಿ ಅಥವಾ ಟೆಕ್ಸ್ಟ್ ಮೂಲಕ ಮುಂದುವರಿಯಿರಿ.';

  @override
  String get msgVoiceDisconnectedRetry =>
      'ವಾಯ್ಸ್ ಡಿಸ್‌ಕನೆಕ್ಟ್ ಆಗಿದೆ. ಮತ್ತೆ ಪ್ರಾರಂಭಿಸಿ ಅಥವಾ ಟೆಕ್ಸ್ಟ್ ಮೂಲಕ ಮುಂದುವರಿಯಿರಿ.';

  @override
  String get msgVoiceServiceError =>
      'ವಾಯ್ಸ್ ಸರ್ವಿಸ್‌ಗೆ ರಿಪ್ಲೈ ಪೂರ್ಣಗೊಳಿಸಲು ಸಾಧ್ಯವಾಗಲಿಲ್ಲ.';

  @override
  String get msgLanguageChanged =>
      'ಭಾಷೆ ಬದಲಾಗಿದೆ. ಹೊಸ ವಾಯ್ಸ್ ಸೆಷನ್ ಪ್ರಾರಂಭಿಸಿ ಅಥವಾ ಟೆಕ್ಸ್ಟ್ ಮೂಲಕ ಮುಂದುವರಿಯಿರಿ.';

  @override
  String get uiChooseLanguage => 'ನಿಮ್ಮ ಭಾಷೆಯನ್ನು ಆರಿಸಿ';

  @override
  String get uiAssistantVoice => 'ಸಹಾಯಕರ ಧ್ವನಿ';

  @override
  String get uiVoiceFemale => 'ಮಹಿಳೆ';

  @override
  String get uiVoiceMale => 'ಪುರುಷ';

  @override
  String get profileTitle => 'ಪ್ರೊಫೈಲ್';

  @override
  String get profileMyReports => 'ನನ್ನ ವರದಿಗಳು';

  @override
  String get profileWorkDetails => 'ಕೆಲಸದ ವಿವರಗಳು';

  @override
  String get profileNotice =>
      'ಈ ಸಾಧನದಲ್ಲಿ ಉಳಿಸಲಾಗಿದೆ. ನಿಮ್ಮ ಇಲಾಖೆ, ಸ್ಥಳ, ಹುದ್ದೆ ಮತ್ತು ಸಾಧನದ ವಿವರಗಳನ್ನು AI ಅಸಿಸ್ಟೆಂಟ್ ಜೊತೆ ಹಂಚಿಕೊಳ್ಳಲಾಗುತ್ತದೆ ಮತ್ತು ನೀವು ಸಲ್ಲಿಸುವ ವರದಿಗಳಿಗೆ ಸೇರಿಸಲಾಗುತ್ತದೆ. ನಿಮ್ಮ ಹೆಸರನ್ನು ಸೇರಿಸಲಾಗುವುದಿಲ್ಲ.';

  @override
  String get profileName => 'ಹೆಸರು';

  @override
  String get profileDepartment => 'ಇಲಾಖೆ';

  @override
  String get profileLocation => 'ಕೆಲಸದ ಸ್ಥಳ';

  @override
  String get profileJobRole => 'ಹುದ್ದೆ';

  @override
  String get profileDevice => 'ಕೆಲಸದ ಸಾಧನ';

  @override
  String get profileSave => 'ಪ್ರೊಫೈಲ್ ಉಳಿಸಿ';

  @override
  String get profileSaved => 'ಪ್ರೊಫೈಲ್ ಉಳಿಸಲಾಗಿದೆ.';

  @override
  String get profileNotSaved => 'ಈ ಸಾಧನದಲ್ಲಿ ಪ್ರೊಫೈಲ್ ಉಳಿಸಲು ಸಾಧ್ಯವಾಗಲಿಲ್ಲ.';

  @override
  String get profileSignOut => 'ಸೈನ್ ಔಟ್';

  @override
  String get profileSignOutFailed =>
      'ಸೈನ್ ಔಟ್ ಮಾಡಲು ಸಾಧ್ಯವಾಗಲಿಲ್ಲ. ಮತ್ತೆ ಪ್ರಯತ್ನಿಸಿ.';
}

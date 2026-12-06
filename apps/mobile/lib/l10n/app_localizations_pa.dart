// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Panjabi Punjabi (`pa`).
class AppLocalizationsPa extends AppLocalizations {
  AppLocalizationsPa([String locale = 'pa']) : super(locale);

  @override
  String get unknown => 'ਅਣਜਾਣ';

  @override
  String get check => 'ਜਾਂਚ';

  @override
  String get reports => 'ਰਿਪੋਰਟਾਂ';

  @override
  String get apps => 'ਪਹੁੰਚ';

  @override
  String get settings => 'ਸੈਟਿੰਗਾਂ';

  @override
  String get language => 'ਭਾਸ਼ਾ';

  @override
  String get theme => 'ਦਿੱਖ';

  @override
  String get system => 'ਸਿਸਟਮ';

  @override
  String get light => 'ਹਲਕਾ';

  @override
  String get dark => 'ਗੂੜ੍ਹਾ';

  @override
  String get message => 'ਸੁਨੇਹਾ';

  @override
  String get send => 'ਭੇਜੋ';

  @override
  String get start => 'ਮਾਈਕ੍ਰੋਫ਼ੋਨ ਚਾਲੂ ਕਰੋ';

  @override
  String get stop => 'ਮਾਈਕ੍ਰੋਫ਼ੋਨ ਬੰਦ ਕਰੋ';

  @override
  String get local => 'ਮਾਈਕ੍ਰੋਫ਼ੋਨ ਚਾਲੂ · ਆਡੀਓ ਸੰਭਾਲੀ ਜਾਂ ਭੇਜੀ ਨਹੀਂ ਜਾਂਦੀ';

  @override
  String get soon => 'AI ਗੱਲਬਾਤ ਬਾਅਦ ਵਿੱਚ ਆਵੇਗੀ';

  @override
  String get scan => 'ਐਪਾਂ ਦੀ ਸਮੀਖਿਆ';

  @override
  String get search => 'ਐਪਾਂ ਖੋਜੋ';

  @override
  String get permissions => 'ਇਜਾਜ਼ਤਾਂ';

  @override
  String get granted => 'ਮਨਜ਼ੂਰ';

  @override
  String get notGranted => 'ਮਨਜ਼ੂਰ ਨਹੀਂ';

  @override
  String get openSettings => 'ਸੈਟਿੰਗਾਂ ਖੋਲ੍ਹੋ';

  @override
  String get unavailable => 'iOS ਤੇ ਉਪਲਬਧ ਨਹੀਂ';

  @override
  String get micDenied => 'ਮਾਈਕ੍ਰੋਫ਼ੋਨ ਦੀ ਇਜਾਜ਼ਤ ਨਹੀਂ ਦਿੱਤੀ ਗਈ।';

  @override
  String get micUnavailable => 'ਮਾਈਕ੍ਰੋਫ਼ੋਨ ਉਪਲਬਧ ਨਹੀਂ ਹੈ।';

  @override
  String get iosGuide => 'iOS ਸੈਟਿੰਗਾਂ ਵਿੱਚ ਇਜਾਜ਼ਤਾਂ ਦੇਖੋ।';

  @override
  String get visibilityNote =>
      'ਕੇਵਲ ਦਿਸਣ ਵਾਲੀਆਂ ਲਾਂਚਰ ਐਪਾਂ · ਇਜਾਜ਼ਤ ਵਰਤੋਂ ਦਾ ਸਬੂਤ ਨਹੀਂ।';

  @override
  String welcomeName(String name) {
    return 'ਸਤ ਸ੍ਰੀ ਅਕਾਲ, $name';
  }

  @override
  String reportCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ਰਿਪੋਰਟਾਂ',
      one: '1 ਰਿਪੋਰਟ',
      zero: 'ਕੋਈ ਰਿਪੋਰਟ ਨਹੀਂ',
    );
    return '$_temp0';
  }

  @override
  String get accessUnavailable => 'ਐਪਾਂ ਲੋਡ ਨਹੀਂ ਹੋ ਸਕੀਆਂ।';

  @override
  String get settingsUnavailable => 'ਸੈਟਿੰਗਾਂ ਖੋਲ੍ਹੀਆਂ ਨਹੀਂ ਜਾ ਸਕੀਆਂ।';

  @override
  String get consentEyebrow => 'ਗੋਪਨੀਯਤਾ ਅਤੇ ਸਹਿਮਤੀ';

  @override
  String get consentHeadline => 'ਰਿਪੋਰਟ ਕਰਨ ਤੋਂ ਪਹਿਲਾਂ ਸਮੀਖਿਆ ਕਰੋ';

  @override
  String get consentIntro =>
      'ਤੁਹਾਡੀ ਰਿਪੋਰਟ ਕਰਮਚਾਰੀ ਸੁਰੱਖਿਆ ਟੀਮ ਕੋਲ ਜਾਵੇਗੀ। ਸਮੀਖਿਆ ਕਰੋ ਕਿ ਕੀ ਸਾਂਝਾ ਕੀਤਾ ਜਾ ਰਿਹਾ ਹੈ।';

  @override
  String get consentWordsTitle => 'ਤੁਹਾਡੇ ਸ਼ਬਦ';

  @override
  String get consentWordsText =>
      'ਤੁਹਾਡੇ ਵੱਲੋਂ ਦਿੱਤੇ ਗਏ ਵੇਰਵੇ ਅਤੇ ਸਬੂਤ ਨੋਟ ਸਾਂਝੇ ਕੀਤੇ ਜਾਣਗੇ।';

  @override
  String get consentChoiceTitle => 'ਤੁਹਾਡੀਆਂ ਚੋਣਾਂ';

  @override
  String get consentChoiceText =>
      'ਡਿਵਾਈਸ ਜਾਂਚਾਂ ਵਿਕਲਪਿਕ ਹਨ ਅਤੇ ਕੇਵਲ ਤੁਹਾਡੀ ਇਜਾਜ਼ਤ ਨਾਲ ਹੀ ਸ਼ਾਮਲ ਕੀਤੀਆਂ ਜਾਂਦੀਆਂ ਹਨ।';

  @override
  String get consentStorageTitle => 'ਤੁਹਾਡੀ ਜਾਣਕਾਰੀ ਕਿੱਥੇ ਜਾਂਦੀ ਹੈ';

  @override
  String get consentStorageText =>
      'ਡਰਾਫਟ ਅਤੇ ਤੁਹਾਡੀ ਪ੍ਰੋਫਾਈਲ ਇਸ ਡਿਵਾਈਸ \'ਤੇ ਸੇਵ ਕੀਤੇ ਜਾਂਦੇ ਹਨ। ਤੁਸੀਂ ਅਸਿਸਟੈਂਟ ਨੂੰ ਜੋ ਕੁਝ ਦੱਸਦੇ ਹੋ, ਅਤੇ ਤੁਹਾਡੇ ਕੰਮ ਦੇ ਸੇਵ ਕੀਤੇ ਵੇਰਵੇ, Google Gemini ਦੁਆਰਾ ਪ੍ਰੋਸੈਸ ਕੀਤੇ ਜਾਂਦੇ ਹਨ। ਤੁਹਾਡੇ ਵੱਲੋਂ ਸਬਮਿਟ ਕੀਤੀਆਂ ਗਈਆਂ ਰਿਪੋਰਟਾਂ ਐਡਮਿਨਿਸਟ੍ਰੇਟਰਾਂ ਦੀ ਸਮੀਖਿਆ ਲਈ Anuvach ਸਰਵਰ \'ਤੇ ਸਟੋਰ ਕੀਤੀਆਂ ਜਾਂਦੀਆਂ ਹਨ।';

  @override
  String get consentNotice =>
      'ਜਮ੍ਹਾਂ ਕਰਕੇ, ਤੁਸੀਂ ਨੀਤੀ ਅਤੇ ਰਿਪੋਰਟਿੰਗ ਦਿਸ਼ਾ-ਨਿਰਦੇਸ਼ਾਂ ਨਾਲ ਸਹਿਮਤ ਹੁੰਦੇ ਹੋ।';

  @override
  String get consentContinue => 'ਜਾਰੀ ਰੱਖੋ';

  @override
  String get describeIncident => 'ਘਟਨਾ ਦਾ ਵੇਰਵਾ ਦਿਓ';

  @override
  String get whatHappened => 'ਕੀ ਹੋਇਆ ਸੀ?';

  @override
  String get reviewReport => 'ਰਿਪੋਰਟ ਦੀ ਸਮੀਖਿਆ ਕਰੋ';

  @override
  String get reviewBeforeSending => 'ਭੇਜਣ ਤੋਂ ਪਹਿਲਾਂ ਸਮੀਖਿਆ ਕਰੋ';

  @override
  String get reviewFactsDescription =>
      'ਤੁਹਾਡੇ ਦਰਜ ਕੀਤੇ ਵੇਰਵੇ ਅਤੇ ਵਿਕਲਪਿਕ ਜਾਂਚਾਂ ਹੇਠਾਂ ਦਿੱਤੀਆਂ ਗਈਆਂ ਹਨ।';

  @override
  String get reviewConfirmationIncluded => 'ਪੁਸ਼ਟੀਕਰਨ ਸ਼ਾਮਲ ਹੈ';

  @override
  String get reviewConfirmFacts =>
      'ਮੈਂ ਇਸ ਜਾਣਕਾਰੀ ਦੀ ਸਮੀਖਿਆ ਕੀਤੀ ਹੈ ਅਤੇ ਪੁਸ਼ਟੀ ਕਰਦਾ ਹਾਂ।';

  @override
  String get submitting => 'ਜਮ੍ਹਾਂ ਹੋ ਰਿਹਾ ਹੈ…';

  @override
  String get confirmAndSubmit => 'ਪੁਸ਼ਟੀ ਕਰੋ ਅਤੇ ਜਮ੍ਹਾਂ ਕਰੋ';

  @override
  String get backDraftPreserved => 'ਡਰਾਫਟ ਸੁਰੱਖਿਅਤ ਹੈ';

  @override
  String get backToEdit => 'ਸੋਧਣ ਲਈ ਵਾਪਸ ਜਾਓ';

  @override
  String get sampleExample => 'ਨਮੂਨਾ ਪ੍ਰਦਰਸ਼ਨ ਉਦਾਹਰਨ';

  @override
  String get pendingSubmission => 'ਜਮ੍ਹਾਂ ਕਰਨਾ ਬਾਕੀ ਹੈ';

  @override
  String get appNameOptional => 'ਐਪ ਦਾ ਨਾਮ (ਵਿਕਲਪਿਕ)';

  @override
  String get evidenceNotesOptional => 'ਸਬੂਤ ਨੋਟ (ਵਿਕਲਪਿਕ)';

  @override
  String get descriptionTooShort => 'ਵੇਰਵਾ ਬਹੁਤ ਛੋਟਾ ਹੈ।';

  @override
  String get reportLanguageLabel => 'ਰਿਪੋਰਟ ਦੀ ਭਾਸ਼ਾ';

  @override
  String get englishLanguage => 'ਅੰਗਰੇਜ਼ੀ';

  @override
  String get hindiLanguage => 'ਹਿੰਦੀ';

  @override
  String get mixedLanguage => 'ਰਲੀ-ਮਿਲੀ ਭਾਸ਼ਾ';

  @override
  String get incidentTypeLabel => 'ਘਟਨਾ ਦੀ ਕਿਸਮ';

  @override
  String get supportCall => 'ਸਹਾਇਤਾ ਕਾਲ';

  @override
  String get suspiciousMessage => 'ਸ਼ੱਕੀ ਸੁਨੇਹਾ';

  @override
  String get mistakenReport => 'ਗਲਤੀ ਨਾਲ ਦਿੱਤੀ ਰਿਪੋਰਟ';

  @override
  String get otherIncident => 'ਹੋਰ ਘਟਨਾ';

  @override
  String get optionalDeviceReview => 'ਵਿਕਲਪਿਕ ਡਿਵਾਈਸ ਸਮੀਖਿਆ';

  @override
  String get androidDeviceReview => 'Android ਡਿਵਾਈਸ ਸਮੀਖਿਆ';

  @override
  String get iosDeviceReview => 'iOS ਡਿਵਾਈਸ ਸਮੀਖਿਆ';

  @override
  String get allowOneCheck => 'ਇੱਕ ਜਾਂਚ ਦੀ ਇਜਾਜ਼ਤ ਦਿਓ';

  @override
  String get checkExplanation =>
      'ਡਿਵਾਈਸ ਦੀ ਸੁਰੱਖਿਆ ਸਥਿਤੀ ਦੀ ਜਾਂਚ ਕਰਨ ਦੀ ਇਜਾਜ਼ਤ ਦਿਓ।';

  @override
  String get cancelAction => 'ਰੱਦ ਕਰੋ';

  @override
  String get checkAndInclude => 'ਜਾਂਚੋ ਅਤੇ ਸ਼ਾਮਲ ਕਰੋ';

  @override
  String get checking => 'ਜਾਂਚ ਹੋ ਰਹੀ ਹੈ…';

  @override
  String get reviewDeviceCheck => 'ਡਿਵਾਈਸ ਜਾਂਚ ਦੀ ਸਮੀਖਿਆ';

  @override
  String get removeObservation => 'ਹਟਾਓ';

  @override
  String get detailTitle => 'ਰਿਪੋਰਟ ਦੇ ਵੇਰਵੇ';

  @override
  String get ticketDetails => 'ਟਿਕਟ ਦੇ ਵੇਰਵੇ';

  @override
  String get refreshStatus => 'ਸਥਿਤੀ ਤਾਜ਼ਾ ਕਰੋ';

  @override
  String get latestUpdate => 'ਤਾਜ਼ਾ ਜਾਣਕਾਰੀ';

  @override
  String get statusLabel => 'ਸਥਿਤੀ';

  @override
  String get statusSubmitted => 'ਜਮ੍ਹਾਂ ਕਰ ਦਿੱਤੀ ਗਈ';

  @override
  String get statusInReview => 'ਸਮੀਖਿਆ ਅਧੀਨ';

  @override
  String get statusAwaitingEmployee => 'ਕਰਮਚਾਰੀ ਦੇ ਜਵਾਬ ਦੀ ਉਡੀਕ ਹੈ';

  @override
  String get statusEscalated => 'ਅਗਲੀ ਸਮੀਖਿਆ ਲਈ ਭੇਜੀ ਗਈ';

  @override
  String get statusClosed => 'ਬੰਦ';

  @override
  String get submittedAt => 'ਜਮ੍ਹਾਂ ਕਰਨ ਦਾ ਸਮਾਂ';

  @override
  String get updatedAt => 'ਤਾਜ਼ਾ ਕਰਨ ਦਾ ਸਮਾਂ';

  @override
  String get timesInUtc => 'ਸਮਾਂ UTC ਫਾਰਮੈਟ ਵਿੱਚ ਹੈ।';

  @override
  String get helpTitle => 'ਮਦਦ, ਗੋਪਨੀਯਤਾ ਅਤੇ ਸੈਟਿੰਗਾਂ';

  @override
  String get stayInControl => 'ਨਿਯੰਤਰਣ ਤੁਹਾਡੇ ਹੱਥ ਵਿੱਚ ਹੈ।';

  @override
  String get helpIntro =>
      'ਜਾਣੋ ਕਿ ਕੀ ਸਾਂਝਾ ਕੀਤਾ ਜਾਂਦਾ ਹੈ, ਕੀ ਸੁਰੱਖਿਅਤ ਹੁੰਦਾ ਹੈ ਅਤੇ ਇਸ ਪੜਾਅ ਵਿੱਚ ਕੀ ਜਾਂਚਿਆ ਜਾ ਸਕਦਾ ਹੈ।';

  @override
  String get reportExplained => 'ਤੁਹਾਡੀ ਰਿਪੋਰਟ ਦੀ ਵਿਆਖਿਆ';

  @override
  String get demoConnection => 'ਡੈਮੋ ਕਨੈਕਸ਼ਨ';

  @override
  String get openAppSettings => 'ਇਸ ਐਪ ਦੀਆਂ ਸੈਟਿੰਗਾਂ ਖੋਲ੍ਹੋ';

  @override
  String get stepDescribe => 'ਵੇਰਵਾ';

  @override
  String get stepReview => 'ਸਮੀਖਿਆ';

  @override
  String get stepSubmit => 'ਜਮ੍ਹਾਂ ਕਰੋ';

  @override
  String get submittedStatements => 'ਜਮ੍ਹਾਂ ਕੀਤੇ ਬਿਆਨ';

  @override
  String get employeeReported => 'ਕਰਮਚਾਰੀ ਦੁਆਰਾ ਰਿਪੋਰਟ ਕੀਤਾ ਗਿਆ';

  @override
  String get descriptionLabel => 'ਵੇਰਵਾ';

  @override
  String get appNameLabel => 'ਐਪ ਦਾ ਨਾਮ';

  @override
  String get evidenceNotesLabel => 'ਸਬੂਤ ਨੋਟ';

  @override
  String get notSupplied => 'ਨਹੀਂ ਦਿੱਤਾ ਗਿਆ';

  @override
  String get demoEmployeeIdentity => 'ਡੈਮੋ ਕਰਮਚਾਰੀ ਦੀ ਪਛਾਣ';

  @override
  String get optionalChecks => 'ਵਿਕਲਪਿਕ ਜਾਂਚਾਂ';

  @override
  String get deviceObserved => 'ਡਿਵਾਈਸ ਨਿਰੀਖਣ';

  @override
  String get noDeviceFacts => 'ਕੋਈ ਡਿਵਾਈਸ ਜਾਣਕਾਰੀ ਉਪਲਬਧ ਨਹੀਂ ਹੈ।';

  @override
  String get secureScreenLock => 'ਸੁਰੱਖਿਅਤ ਸਕ੍ਰੀਨ ਲੌਕ';

  @override
  String get configured => 'ਕੌਂਫਿਗਰ ਕੀਤਾ ਗਿਆ ਹੈ';

  @override
  String get notConfigured => 'ਕੌਂਫਿਗਰ ਨਹੀਂ ਕੀਤਾ ਗਿਆ';

  @override
  String get publicApiClientReported =>
      'ਪਬਲਿਕ API ਕਲਾਇੰਟ ਦੁਆਰਾ ਰਿਪੋਰਟ ਕੀਤਾ ਗਿਆ';

  @override
  String get checkedAt => 'ਜਾਂਚ ਦਾ ਸਮਾਂ';

  @override
  String get observationDisclaimer =>
      'ਨਿਰੀਖਣ ਕੇਵਲ ਡਿਵਾਈਸ ਦੀ ਸੁਰੱਖਿਆ ਸਥਿਤੀ ਨੂੰ ਦਰਸਾਉਂਦੇ ਹਨ।';

  @override
  String get helpStorage => 'ਸਟੋਰੇਜ ਅਤੇ ਗੋਪਨੀਯਤਾ';

  @override
  String get helpSettings => 'ਸੈਟਿੰਗਾਂ ਅਤੇ ਨਿਯੰਤਰਣ';

  @override
  String get helpRoles => 'ਭੂਮਿਕਾਵਾਂ ਅਤੇ ਜ਼ਿੰਮੇਵਾਰੀਆਂ';

  @override
  String get settingsOpenError => 'ਸੈਟਿੰਗਾਂ ਖੋਲ੍ਹੀਆਂ ਨਹੀਂ ਜਾ ਸਕੀਆਂ।';

  @override
  String get apiAddressLabel => 'API ਪਤਾ';

  @override
  String get apiBuildHint => 'ਬਿਲਡ ਸੰਸਕਰਣ ਅਤੇ API ਜਾਣਕਾਰੀ';

  @override
  String get voiceWelcome => 'ਆਓ ਗੱਲ ਕਰੀਏ।';

  @override
  String get voiceWelcomeHint =>
      'ਦੱਸੋ ਕੀ ਹੋਇਆ। ਤੁਸੀਂ ਬੋਲ ਸਕਦੇ ਹੋ ਜਾਂ ਲਿਖ ਸਕਦੇ ਹੋ।';

  @override
  String get voiceAssistant => 'ਅਨੁਵਾਚ ਸਹਾਇਕ';

  @override
  String get voiceYou => 'ਤੁਸੀਂ';

  @override
  String get voiceReady => 'ਸੁਣਨ ਲਈ ਤਿਆਰ';

  @override
  String get voiceConnecting => 'ਜੁੜ ਰਿਹਾ ਹੈ…';

  @override
  String get voiceListening => 'ਸੁਣ ਰਿਹਾ ਹੈ';

  @override
  String get voiceThinking => 'ਸੋਚ ਰਿਹਾ ਹੈ…';

  @override
  String get voiceSpeaking => 'ਬੋਲ ਰਿਹਾ ਹੈ';

  @override
  String get voiceEnding => 'ਗੱਲ ਮੁਕਾ ਰਿਹਾ ਹੈ…';

  @override
  String get voiceUnavailable => 'ਆਵਾਜ਼ ਉਪਲਬਧ ਨਹੀਂ। ਤੁਸੀਂ ਲਿਖ ਸਕਦੇ ਹੋ।';

  @override
  String get voicePartial => 'ਲਾਈਵ ਲਿਖਤ';

  @override
  String get voiceCorrect => 'ਲਿਖਤ ਠੀਕ ਕਰੋ';

  @override
  String get voiceUse => 'ਰਿਪੋਰਟ ਵਿੱਚ ਸ਼ਾਮਲ ਕਰੋ';

  @override
  String get voiceDraft => 'ਰਿਪੋਰਟ ਦਾ ਖਰੜਾ ਵੇਖੋ';

  @override
  String get voiceStart => 'ਆਵਾਜ਼ ਸ਼ੁਰੂ ਕਰੋ';

  @override
  String get voiceEnd => 'ਆਵਾਜ਼ ਬੰਦ ਕਰੋ';

  @override
  String get voicePause => 'ਰਿਕਾਰਡਿੰਗ ਰੋਕੋ';

  @override
  String get voiceApply => 'ਸੋਧ ਲਾਗੂ ਕਰੋ';

  @override
  String get voiceType => 'ਸੁਨੇਹਾ ਲਿਖੋ';

  @override
  String get noReports => 'ਹਾਲੇ ਕੋਈ ਰਿਪੋਰਟ ਨਹੀਂ ਹੈ';

  @override
  String get reportHistoryHint =>
      'ਜਮ੍ਹਾਂ ਕੀਤੀਆਂ ਟਿਕਟਾਂ ਅਤੇ ਉਨ੍ਹਾਂ ਦੀ ਨਵੀਨਤਮ ਸਥਿਤੀ ਇੱਥੇ ਦਿਸੇਗੀ।';

  @override
  String get refreshReports => 'ਰਿਪੋਰਟਾਂ ਤਾਜ਼ਾ ਕਰੋ';

  @override
  String get tryAgain => 'ਮੁੜ ਕੋਸ਼ਿਸ਼ ਕਰੋ';

  @override
  String get showReports => 'ਰਿਪੋਰਟਾਂ ਦਿਖਾਓ';

  @override
  String get callPrompt => 'ਮੈਨੂੰ ਫ਼ੋਨ ਕਰਨ ਵਾਲੇ ਨੇ ਆਪਣੀ ਪਛਾਣ ਇੰਝ ਦੱਸੀ';

  @override
  String get messagePrompt => 'ਮੈਨੂੰ ਇੱਕ ਸੁਨੇਹਾ ਆਇਆ ਜਿਸ ਵਿੱਚ ਮੈਨੂੰ ਕਿਹਾ ਗਿਆ';

  @override
  String get voiceLogoStart => 'ਅਨੁਵਾਚ ਲੋਗੋ ਤੋਂ ਵੌਇਸ ਸ਼ੁਰੂ ਕਰੋ';

  @override
  String get accessOverview => 'ਐਪ ਪਹੁੰਚ ਦੀ ਝਲਕ';

  @override
  String get accessBriefing => 'ਪਹੁੰਚਯੋਗਤਾ ਦਾ ਸਾਰ';

  @override
  String get accessBriefingUnavailable =>
      'Gemini ਸਾਰ ਇੱਥੇ ਉਪਲਬਧ ਨਹੀਂ। ਐਪਾਂ ਅਤੇ ਸੈਟਿੰਗਾਂ ਡਿਵਾਈਸ ਤੇ ਵੇਖ ਸਕਦੇ ਹੋ।';

  @override
  String get voiceStartupNotice =>
      'ਸਿਰਫ਼ ਕਲਪਿਤ ਵੇਰਵੇ ਵਰਤੋ। Android ’ਤੇ ਰਿਕਾਰਡਿੰਗ ਉਦੋਂ ਸ਼ੁਰੂ ਹੁੰਦੀ ਹੈ ਜਦੋਂ ਤੁਸੀਂ ਵੌਇਸ ਸ਼ੁਰੂ ਕਰਨ ਵਾਲਾ ਬਟਨ ਦਬਾਉਂਦੇ ਹੋ। ਵੌਇਸ ਬੰਦ ਕਰਨ ਜਾਂ ਚੈੱਕ ਸਕ੍ਰੀਨ ਛੱਡਣ ਤੱਕ ਮਾਈਕ ਦੀ ਆਡੀਓ ਰਿਪੋਰਟਿੰਗ ਸਹਾਇਕ ਨੂੰ ਜਾਂਦੀ ਹੈ।';

  @override
  String get chats => 'ਚੈਟਾਂ';

  @override
  String get newChat => 'ਨਵੀਂ ਚੈਟ';

  @override
  String get reportsOverview => 'ਰਿਪੋਰਟਾਂ ਦੀ ਝਲਕ';

  @override
  String get reportCountsUnavailable => 'ਰਿਪੋਰਟਾਂ ਦੀ ਗਿਣਤੀ ਉਪਲਬਧ ਨਹੀਂ।';

  @override
  String get scamTips => 'ਧੋਖਾਧੜੀ ਤੋਂ ਬਚਣ ਦੇ ਸੁਝਾਅ';

  @override
  String get protectCodes =>
      'OTP ਅਤੇ PIN ਗੁਪਤ ਰੱਖੋ। ਕੋਈ ਕੋਡ ਮੰਗੇ ਤਾਂ ਕਾਲ ਬੰਦ ਕਰਕੇ ਸੰਸਥਾ ਨਾਲ ਸਿੱਧਾ ਸੰਪਰਕ ਕਰੋ।';

  @override
  String get verifyRequests =>
      'ਜੇ ਸੁਨੇਹਾ ਤੁਰੰਤ ਕਾਰਵਾਈ ਜਾਂ ਲਿੰਕ ਖੋਲ੍ਹਣ ਲਈ ਕਹੇ ਤਾਂ ਸੰਸਥਾ ਦੀ ਅਧਿਕਾਰਤ ਐਪ ਜਾਂ ਵੈੱਬਸਾਈਟ ਤੋਂ ਜਾਂਚ ਕਰੋ।';

  @override
  String get reportFraudPrompt =>
      'ਭਾਰਤ ਵਿੱਚ ਵਿੱਤੀ ਸਾਈਬਰ ਧੋਖਾਧੜੀ ਲਈ ਤੁਰੰਤ 1930 ’ਤੇ ਕਾਲ ਕਰੋ ਜਾਂ ਅਧਿਕਾਰਤ ਪੋਰਟਲ ’ਤੇ ਰਿਪੋਰਟ ਕਰੋ।';

  @override
  String get descriptionTranslation => 'ਵੇਰਵੇ ਦਾ ਅਨੁਵਾਦ ਕਰੋ';

  @override
  String get descriptionTranslationUnavailable =>
      'ਅਨੁਵਾਦ ਉਪਲਬਧ ਨਹੀਂ। ਅਸਲ ਵੇਰਵਾ ਹੇਠਾਂ ਹੈ।';

  @override
  String get launcherApps => 'ਦਿਸਣ ਵਾਲੀਆਂ ਐਪਾਂ';

  @override
  String get nonLauncherApps => 'ਨਾ ਦਿਸਣ ਵਾਲੀਆਂ ਐਪਾਂ';

  @override
  String get appInventoryCoverage =>
      'ਸਿਰਫ਼ Android ਵੱਲੋਂ ਦਿਖਾਈਆਂ ਐਪਾਂ ਸੂਚੀ ਵਿੱਚ ਹਨ। ਆਈਕਨ ਨਾ ਹੋਣਾ ਜਾਂ ਇਜਾਜ਼ਤ ਹੋਣਾ ਗਲਤ ਵਰਤੋਂ ਦਾ ਸਬੂਤ ਨਹੀਂ।';

  @override
  String get openAccessibilitySettings =>
      'Android ਦੀਆਂ ਪਹੁੰਚਯੋਗਤਾ ਸੈਟਿੰਗਾਂ ਖੋਲ੍ਹੋ';

  @override
  String get systemApps => 'ਸਿਸਟਮ ਐਪਾਂ';

  @override
  String get uncategorizedApps => 'ਬਿਨਾਂ ਸ਼੍ਰੇਣੀ ਵਾਲੀਆਂ ਐਪਾਂ';

  @override
  String get noMatchingApps => 'ਕੋਈ ਮਿਲਦੀ ਐਪ ਨਹੀਂ।';

  @override
  String get otherPermissions => 'ਹੋਰ ਇਜਾਜ਼ਤਾਂ';

  @override
  String get uiReportUpdates => 'ਰਿਪੋਰਟ ਅੱਪਡੇਟ';

  @override
  String get uiRenameChat => 'ਚੈਟ ਦਾ ਨਾਮ ਬਦਲੋ';

  @override
  String get uiDeleteChat => 'ਚੈਟ ਡਿਲੀਟ ਕਰੋ';

  @override
  String get uiDeleteChatConfirm => 'ਕੀ ਇਹ ਚੈਟ ਡਿਲੀਟ ਕਰਨੀ ਹੈ?';

  @override
  String get uiReportingTranscript => 'ਰਿਪੋਰਟਿੰਗ ਟ੍ਰਾਂਸਕ੍ਰਿਪਟ';

  @override
  String get uiReportingAssistant => 'ਰਿਪੋਰਟਿੰਗ ਅਸਿਸਟੈਂਟ';

  @override
  String get uiEmployee => 'ਕਰਮਚਾਰੀ';

  @override
  String get uiRemainingQuestions => 'ਬਾਕੀ ਸਵਾਲ';

  @override
  String get uiAskingAssistant => 'ਰਿਪੋਰਟਿੰਗ ਅਸਿਸਟੈਂਟ ਤੋਂ ਪੁੱਛਿਆ ਜਾ ਰਿਹਾ ਹੈ…';

  @override
  String get uiAskAssistant => 'ਰਿਪੋਰਟਿੰਗ ਅਸਿਸਟੈਂਟ ਨੂੰ ਪੁੱਛੋ';

  @override
  String get uiIncludedLockCheck => 'ਸ਼ਾਮਲ ਜਾਂਚ: ਸੁਰੱਖਿਅਤ ਸਕ੍ਰੀਨ ਲੌਕ';

  @override
  String get uiReviewDeviceQuestion => 'ਡਿਵਾਈਸ ਸੈਟਿੰਗਾਂ ਦੀ ਸਮੀਖਿਆ ਕਰਨੀ ਹੈ?';

  @override
  String get uiReviewDeviceExplain =>
      'Anuvach ਤੁਹਾਡੇ ਸਕ੍ਰੀਨ ਲੌਕ ਅਤੇ ਚਾਲੂ ਕੀਤੀਆਂ accessibility services ਦੀ ਜਾਂਚ ਕਰੇਗਾ। ਨਤੀਜੇ ਇਸੇ ਡਿਵਾਈਸ \'ਤੇ ਰਹਿਣਗੇ।';

  @override
  String get uiReviewSettings => 'ਸੈਟਿੰਗਾਂ ਦੀ ਸਮੀਖਿਆ ਕਰੋ';

  @override
  String get uiAttachmentIncluded => 'ਇਹ ਸੁਨੇਹਾ ਭੇਜਣ ਵੇਲੇ ਸ਼ਾਮਲ ਕੀਤਾ ਜਾਵੇਗਾ';

  @override
  String get uiRetryVoice => 'ਦੁਬਾਰਾ ਬੋਲੋ';

  @override
  String get uiAttachFile => 'ਫਾਈਲ ਅਟੈਚ ਕਰੋ';

  @override
  String get uiAttachmentQuestion =>
      'ਇਸ ਅਟੈਚਮੈਂਟ ਵਿੱਚ ਮੈਨੂੰ ਕੀ ਧਿਆਨ ਦੇਣਾ ਚਾਹੀਦਾ ਹੈ?';

  @override
  String get uiBriefingHint =>
      'ਆਪਣੇ ਸਕ੍ਰੀਨ ਲੌਕ ਅਤੇ ਚਾਲੂ ਕੀਤੀਆਂ accessibility services ਦੀ ਸਮੀਖਿਆ ਕਰੋ ਤਾਂ ਜੋ ਅਣਪਛਾਤੀਆਂ ਸੈਟਿੰਗਾਂ ਦਾ ਪਤਾ ਲੱਗ ਸਕੇ।';

  @override
  String get uiReviewDeviceSettings => 'ਡਿਵਾਈਸ ਸੈਟਿੰਗਾਂ ਦੀ ਸਮੀਖਿਆ ਕਰੋ';

  @override
  String get uiAppsView => 'ਐਪਸ ਵਿਊ';

  @override
  String get uiSensitivePermissions => 'ਸੰਵੇਦਨਸ਼ੀਲ ਪਰਮਿਸ਼ਨਾਂ';

  @override
  String get uiVisibleAppsExplore => 'ਦਿਸ ਰਹੀਆਂ ਐਪਸ · ਦੇਖਣ ਲਈ ਟੈਪ ਕਰੋ';

  @override
  String get uiCountsGranted => 'ਗਿਣਤੀ ਦਿੱਤੀ ਗਈ ਐਕਸੈਸ ਦਿਖਾਉਂਦੀ ਹੈ।';

  @override
  String get uiNotObserved => 'ਨਹੀਂ ਦੇਖਿਆ ਗਿਆ';

  @override
  String get uiShowMoreApps => 'ਹੋਰ ਐਪਸ ਦਿਖਾਓ';

  @override
  String get uiCamera => 'ਕੈਮਰਾ';

  @override
  String get uiMicrophone => 'ਮਾਈਕ੍ਰੋਫੋਨ';

  @override
  String get uiLocation => 'ਲੋਕੇਸ਼ਨ';

  @override
  String get uiContacts => 'ਕੰਟੈਕਟਸ';

  @override
  String get uiMessages => 'ਮੈਸੇਜ';

  @override
  String get uiCyberCrimePortal => 'ਨੈਸ਼ਨਲ ਸਾਈਬਰ ਕ੍ਰਾਈਮ ਰਿਪੋਰਟਿੰਗ ਪੋਰਟਲ';

  @override
  String get uiLivePreview => 'ਲਾਈਵ ਪ੍ਰੀਵਿਊ';

  @override
  String get uiAssistant => 'ਅਸਿਸਟੈਂਟ';

  @override
  String get uiSignInTagline =>
      'ਸੁਰੱਖਿਆ ਸੰਬੰਧੀ ਮਾਰਗਦਰਸ਼ਨ ਲਵੋ ਅਤੇ ਘਟਨਾਵਾਂ ਦੀ ਰਿਪੋਰਟ ਕਰੋ।';

  @override
  String get uiSignInGoogle => 'Google ਨਾਲ ਸਾਈਨ-ਇਨ ਕਰੋ';

  @override
  String get uiHideDemoSignIn => 'ਡੈਮੋ ਸਾਈਨ-ਇਨ ਲੁਕਾਓ';

  @override
  String get uiShowDemoSignIn => 'Firebase ਡੈਮੋ ਸਾਈਨ-ਇਨ';

  @override
  String get uiEmail => 'ਈਮੇਲ';

  @override
  String get uiPassword => 'ਪਾਸਵਰਡ';

  @override
  String get uiSignInDemo => 'ਡੈਮੋ ਵਿੱਚ ਸਾਈਨ-ਇਨ ਕਰੋ';

  @override
  String get msgGoogleSignInUnavailable =>
      'Google ਸਾਈਨ-ਇਨ ਉਪਲਬਧ ਨਹੀਂ ਹੈ। Firebase ਡੈਮੋ ਸਾਈਨ-ਇਨ ਵਰਤੋ ਜਾਂ ਆਪਣੇ ਐਡਮਿਨ ਨਾਲ ਸੰਪਰਕ ਕਰੋ।';

  @override
  String get msgSignInFailed =>
      'ਸਾਈਨ-ਇਨ ਨਹੀਂ ਹੋ ਸਕਿਆ। ਆਪਣੇ ਡੈਮੋ ਖਾਤੇ ਦੇ ਵੇਰਵਿਆਂ ਦੀ ਜਾਂਚ ਕਰੋ।';

  @override
  String get msgAssistantUnavailable =>
      'ਰਿਪੋਰਟਿੰਗ ਅਸਿਸਟੈਂਟ ਉਪਲਬਧ ਨਹੀਂ ਹੈ। ਤੁਸੀਂ ਲਿਖ ਕੇ ਜਾਰੀ ਰੱਖ ਸਕਦੇ ਹੋ।';

  @override
  String get msgFinishPending =>
      'ਇਸ ਰਿਪੋਰਟ ਵਿੱਚ ਹੋਰ ਜੋੜਨ ਤੋਂ ਪਹਿਲਾਂ ਬਕਾਇਆ ਸਬਮਿਸ਼ਨ ਪੂਰੀ ਕਰੋ।';

  @override
  String get msgShortenDraft =>
      'ਇਹ ਬਿਆਨ ਜੋੜਨ ਤੋਂ ਪਹਿਲਾਂ ਮੌਜੂਦਾ ਰਿਪੋਰਟ ਡਰਾਫਟ ਨੂੰ ਛੋਟਾ ਕਰੋ ਜੀ।';

  @override
  String get msgFinishPendingVoice =>
      'ਵੌਇਸ ਡਰਾਫਟ ਜੋੜਨ ਤੋਂ ਪਹਿਲਾਂ ਪੈਂਡਿੰਗ ਸਬਮਿਸ਼ਨ ਪੂਰੀ ਕਰੋ ਜੀ।';

  @override
  String get msgShortenVoiceDraft =>
      'ਵੌਇਸ ਡਰਾਫਟ ਜੋੜਨ ਤੋਂ ਪਹਿਲਾਂ ਮੌਜੂਦਾ ਡਰਾਫਟ ਨੂੰ ਛੋਟਾ ਕਰੋ ਜੀ।';

  @override
  String get msgDraftUnreadable =>
      'ਸੇਵ ਕੀਤਾ ਡਰਾਫਟ ਪੜ੍ਹਿਆ ਨਹੀਂ ਜਾ ਸਕਿਆ। ਕਿਰਪਾ ਕਰਕੇ ਵੇਰਵੇ ਦੁਬਾਰਾ ਦਰਜ ਕਰੋ।';

  @override
  String get msgDraftNotSaved => 'ਡਰਾਫਟ ਇਸ ਡਿਵਾਈਸ \'ਤੇ ਸੇਵ ਨਹੀਂ ਹੋ ਸਕਿਆ।';

  @override
  String get msgChatNotSaved => 'ਚੈਟ ਇਸ ਡਿਵਾਈਸ \'ਤੇ ਸੇਵ ਨਹੀਂ ਹੋ ਸਕੀ।';

  @override
  String get msgReviewFirst =>
      'ਪਹਿਲਾਂ ਇਸ ਰਿਪੋਰਟ ਦੀ ਸਮੀਖਿਆ ਕਰੋ ਅਤੇ ਪੁਸ਼ਟੀ ਕਰੋ ਜੀ।';

  @override
  String get msgCleanupFailed =>
      'ਟਿਕਟ ਸੇਵ ਹੋ ਗਈ ਹੈ, ਪਰ ਲੋਕਲ ਡਰਾਫਟ ਹਟਾਇਆ ਨਹੀਂ ਜਾ ਸਕਿਆ। ਕਿਰਪਾ ਕਰਕੇ ਦੁਬਾਰਾ ਕੋਸ਼ਿਸ਼ ਕਰੋ।';

  @override
  String get msgNetwork =>
      'ਬੇਨਤੀ ਪੂਰੀ ਨਹੀਂ ਹੋ ਸਕੀ। ਤੁਹਾਡਾ ਡਰਾਫਟ ਸੁਰੱਖਿਅਤ ਹੈ। ਕਿਰਪਾ ਕਰਕੇ ਆਪਣਾ ਇੰਟਰਨੈੱਟ ਚੈੱਕ ਕਰੋ ਅਤੇ ਦੁਬਾਰਾ ਕੋਸ਼ਿਸ਼ ਕਰੋ।';

  @override
  String get msgRequestFailed => 'ਬੇਨਤੀ ਅਸਫ਼ਲ ਰਹੀ। ਤੁਹਾਡਾ ਡਰਾਫਟ ਸੁਰੱਖਿਅਤ ਹੈ।';

  @override
  String get msgCheckUnavailable => 'ਜਾਂਚ ਉਪਲਬਧ ਨਹੀਂ ਹੈ।';

  @override
  String get msgAttachmentType => '8 MB ਤੱਕ ਦੀ ਕੋਈ ਫੋਟੋ, ਵੀਡੀਓ ਜਾਂ PDF ਚੁਣੋ।';

  @override
  String get msgFileOpen => 'ਚੁਣੀ ਗਈ ਫ਼ਾਈਲ ਖੋਲ੍ਹੀ ਨਹੀਂ ਜਾ ਸਕੀ।';

  @override
  String get msgAttachmentSend =>
      'ਅਟੈਚਮੈਂਟ ਭੇਜੀ ਨਹੀਂ ਜਾ ਸਕੀ। ਕਿਰਪਾ ਕਰਕੇ ਦੁਬਾਰਾ ਕੋਸ਼ਿਸ਼ ਕਰੋ।';

  @override
  String get msgDeviceAndroidOnly =>
      'ਡਿਵਾਈਸ ਸੈਟਿੰਗਜ਼ ਦੀ ਸਮੀਖਿਆ Android \'ਤੇ ਉਪਲਬਧ ਹੈ।';

  @override
  String get msgDeviceCanceled => 'ਡਿਵਾਈਸ ਸੈਟਿੰਗਜ਼ ਦੀ ਸਮੀਖਿਆ ਰੱਦ ਕਰ ਦਿੱਤੀ ਗਈ।';

  @override
  String get msgDeviceUnavailable =>
      'ਡਿਵਾਈਸ ਸੈਟਿੰਗਜ਼ ਉਪਲਬਧ ਨਹੀਂ ਹਨ। ਕਿਰਪਾ ਕਰਕੇ Android Settings ਵਿੱਚ ਜਾ ਕੇ ਦੇਖੋ।';

  @override
  String get msgLockOn => 'ਸੁਰੱਖਿਅਤ ਸਕ੍ਰੀਨ ਲੌਕ ਲੱਗਾ ਹੋਇਆ ਹੈ।';

  @override
  String get msgLockOff =>
      'ਇਸ ਡਿਵਾਈਸ ਨੂੰ ਸੁਰੱਖਿਅਤ ਰੱਖਣ ਲਈ Android Settings ਵਿੱਚ ਜਾ ਕੇ PIN, ਪੈਟਰਨ ਜਾਂ ਪਾਸਵਰਡ ਸੈੱਟ ਕਰੋ।';

  @override
  String get msgNoServices =>
      'Android ਅਨੁਸਾਰ ਕੋਈ ਵੀ accessibility ਸਰਵਿਸ ਚਾਲੂ ਨਹੀਂ ਹੈ।';

  @override
  String get msgServicesOn => 'ਚਾਲੂ accessibility ਸਰਵਿਸਿਜ਼:';

  @override
  String get msgServiceBoth =>
      'ਸਕ੍ਰੀਨ ਦਾ ਕੰਟੈਂਟ ਪੜ੍ਹ ਸਕਦੀ ਹੈ ਅਤੇ ਜੈਸਚਰ (gestures) ਕਰ ਸਕਦੀ ਹੈ।';

  @override
  String get msgServiceRead => 'ਸਕ੍ਰੀਨ ਦਾ ਕੰਟੈਂਟ ਪੜ੍ਹ ਸਕਦੀ ਹੈ।';

  @override
  String get msgServiceGesture => 'ਜੈਸਚਰ (gestures) ਕਰ ਸਕਦੀ ਹੈ।';

  @override
  String get msgReviewServices =>
      'Settings → Accessibility ਵਿੱਚ ਜਾ ਕੇ ਅਣਜਾਣ ਸਰਵਿਸਿਜ਼ ਦੀ ਜਾਂਚ ਕਰੋ, ਖ਼ਾਸ ਕਰਕੇ ਉਹ ਜੋ ਸਕ੍ਰੀਨ ਪੜ੍ਹ ਸਕਦੀਆਂ ਹਨ ਜਾਂ ਜੈਸਚਰ ਕਰ ਸਕਦੀਆਂ ਹਨ। ਜਿਨ੍ਹਾਂ \'ਤੇ ਤੁਹਾਨੂੰ ਭਰੋਸਾ ਹੈ, ਸਿਰਫ਼ ਉਨ੍ਹਾਂ ਨੂੰ ਹੀ ਚਾਲੂ ਰੱਖੋ।';

  @override
  String get msgBriefingLimits =>
      'ਇਹ ਜਾਂਚ ਸਿਰਫ਼ ਸਕ੍ਰੀਨ ਲੌਕ ਅਤੇ accessibility ਤੱਕ ਸੀਮਿਤ ਹੈ। ਕਿਸੇ ਸਰਵਿਸ ਦੇ ਚਾਲੂ ਹੋਣ ਦਾ ਮਤਲਬ ਇਹ ਨਹੀਂ ਕਿ ਉਸਦੀ ਗ਼ਲਤ ਵਰਤੋਂ ਹੋ ਰਹੀ ਹੈ।';

  @override
  String get msgVoiceFinishing => 'ਵੌਇਸ ਪ੍ਰਕਿਰਿਆ ਪੂਰੀ ਹੋ ਰਹੀ ਹੈ…';

  @override
  String get msgVoiceStopped => 'ਵੌਇਸ ਬੰਦ ਹੋ ਗਈ।';

  @override
  String get msgVoicePaused =>
      'ਵੌਇਸ ਰੋਕੀ ਗਈ ਹੈ। ਦੁਬਾਰਾ ਸ਼ੁਰੂ ਕਰੋ ਜਾਂ ਟੈਕਸਟ ਨਾਲ ਜਾਰੀ ਰੱਖੋ।';

  @override
  String get msgVoiceLiveTimeout => 'ਲਾਈਵ ਵੌਇਸ ਦਾ ਸਮਾਂ ਸਮਾਪਤ ਹੋ ਗਿਆ ਹੈ।';

  @override
  String get msgVoicePartial =>
      'ਵੌਇਸ ਡਿਸਕਨੈਕਟ ਹੋ ਗਈ ਹੈ। ਅਧੂਰਾ ਜਵਾਬ ਟੈਕਸਟ ਵਿੱਚ ਦਿਖਾਇਆ ਗਿਆ ਹੈ।';

  @override
  String get msgVoiceConnecting => 'ਵੌਇਸ ਨਾਲ ਕਨੈਕਟ ਕੀਤਾ ਜਾ ਰਿਹਾ ਹੈ…';

  @override
  String get msgVoiceConnTimeout => 'ਵੌਇਸ ਕਨੈਕਸ਼ਨ ਦਾ ਸਮਾਂ ਸਮਾਪਤ ਹੋ ਗਿਆ।';

  @override
  String get msgVoiceDisconnected => 'ਵੌਇਸ ਡਿਸਕਨੈਕਟ ਹੋ ਗਈ।';

  @override
  String get msgVoiceUnavailableShort => 'ਵੌਇਸ ਉਪਲਬਧ ਨਹੀਂ ਹੈ।';

  @override
  String get msgVoiceUnavailableText =>
      'ਵੌਇਸ ਉਪਲਬਧ ਨਹੀਂ ਹੈ। ਜਵਾਬ ਟੈਕਸਟ ਵਿੱਚ ਦਿਖਾਇਆ ਗਿਆ ਹੈ।';

  @override
  String get msgMicStopped =>
      'ਮਾਈਕ੍ਰੋਫ਼ੋਨ ਬੰਦ ਹੋ ਗਿਆ ਹੈ। ਦੁਬਾਰਾ ਸ਼ੁਰੂ ਕਰੋ ਜਾਂ ਟੈਕਸਟ ਨਾਲ ਜਾਰੀ ਰੱਖੋ।';

  @override
  String get msgMicUnavailable =>
      'ਮਾਈਕ੍ਰੋਫ਼ੋਨ ਉਪਲਬਧ ਨਹੀਂ ਹੈ। ਟੈਕਸਟ ਨਾਲ ਜਾਰੀ ਰੱਖੋ ਜੀ।';

  @override
  String get msgVoiceReplyTimeout =>
      'ਵੌਇਸ ਜਵਾਬ ਦਾ ਸਮਾਂ ਸਮਾਪਤ ਹੋ ਗਿਆ। ਕਿਰਪਾ ਕਰਕੇ ਦੁਬਾਰਾ ਕੋਸ਼ਿਸ਼ ਕਰੋ।';

  @override
  String get msgVoiceNoAudio =>
      'ਵੌਇਸ ਆਡੀਓ ਉਪਲਬਧ ਨਹੀਂ ਹੈ। ਜਵਾਬ ਟੈਕਸਟ ਵਿੱਚ ਦਿਖਾਇਆ ਗਿਆ ਹੈ।';

  @override
  String get msgVoiceInterrupted => 'ਵੌਇਸ ਵਿੱਚ ਰੁਕਾਵਟ ਆਈ ਹੈ।';

  @override
  String get msgPlaybackFailed =>
      'ਵੌਇਸ ਪਲੇਬੈਕ ਅਸਫ਼ਲ ਰਿਹਾ। ਜੇਕਰ ਉਪਲਬਧ ਹੋਵੇ, ਤਾਂ ਜਵਾਬ ਟੈਕਸਟ ਵਿੱਚ ਦਿਖਾਇਆ ਜਾਂਦਾ ਹੈ।';

  @override
  String get msgVoiceReviewDraft =>
      'ਵੌਇਸ ਬੰਦ ਹੋ ਗਈ। ਆਪਣੇ ਟਿਕਟ ਡਰਾਫਟ ਦੀ ਸਮੀਖਿਆ ਕਰੋ ਜੀ।';

  @override
  String get msgVoiceReviewStatements =>
      'ਵੌਇਸ ਬੰਦ ਹੋ ਗਈ। ਦਰਜ ਕੀਤੇ ਬਿਆਨਾਂ ਦੀ ਸਮੀਖਿਆ ਕਰੋ ਜੀ।';

  @override
  String get msgMicStoppedText =>
      'ਮਾਈਕ੍ਰੋਫ਼ੋਨ ਬੰਦ ਹੋ ਗਿਆ ਹੈ। ਟੈਕਸਟ ਨਾਲ ਜਾਰੀ ਰੱਖੋ ਜੀ।';

  @override
  String get msgVoiceContinue =>
      'ਵੌਇਸ ਰੁਕ ਗਈ ਹੈ। ਟੈਕਸਟ ਰਾਹੀਂ ਜਾਰੀ ਰੱਖੋ ਜਾਂ ਦੁਬਾਰਾ ਸ਼ੁਰੂ ਕਰੋ।';

  @override
  String get msgAttachmentAnswered =>
      'ਇਸ ਅਟੈਚਮੈਂਟ ਦਾ ਜਵਾਬ ਟੈਕਸਟ ਵਿੱਚ ਦਿੱਤਾ ਗਿਆ ਹੈ। ਤੁਸੀਂ ਵੌਇਸ ਨਾਲ ਜਾਰੀ ਰੱਖ ਸਕਦੇ ਹੋ।';

  @override
  String get msgImageInterrupted =>
      'ਇਮੇਜ ਦਾ ਜਵਾਬ ਪੂਰਾ ਹੋਣ ਤੋਂ ਪਹਿਲਾਂ ਵੌਇਸ ਰੁਕ ਗਈ। ਦੁਬਾਰਾ ਕੋਸ਼ਿਸ਼ ਕਰਨ ਲਈ ਇਸਨੂੰ ਮੁੜ ਅਟੈਚ ਕਰੋ।';

  @override
  String get msgReplyFailed =>
      'ਜਵਾਬ ਪੂਰਾ ਨਹੀਂ ਹੋ ਸਕਿਆ। ਵੌਇਸ ਨਾਲ ਦੁਬਾਰਾ ਕੋਸ਼ਿਸ਼ ਕਰੋ ਜਾਂ ਆਪਣਾ ਮੈਸੇਜ ਮੁੜ ਭੇਜੋ।';

  @override
  String get msgVoiceExpired =>
      'ਵੌਇਸ ਸੈਸ਼ਨ ਐਕਸਪਾਇਰ ਹੋ ਗਿਆ ਹੈ। ਦੁਬਾਰਾ ਸ਼ੁਰੂ ਕਰੋ ਜਾਂ ਟੈਕਸਟ ਰਾਹੀਂ ਜਾਰੀ ਰੱਖੋ।';

  @override
  String get msgVoiceDisconnectedRetry =>
      'ਵੌਇਸ ਡਿਸਕਨੈਕਟ ਹੋ ਗਈ ਹੈ। ਦੁਬਾਰਾ ਸ਼ੁਰੂ ਕਰੋ ਜਾਂ ਟੈਕਸਟ ਰਾਹੀਂ ਜਾਰੀ ਰੱਖੋ।';

  @override
  String get msgVoiceServiceError => 'ਵੌਇਸ ਸਰਵਿਸ ਜਵਾਬ ਪੂਰਾ ਨਹੀਂ ਕਰ ਸਕੀ।';

  @override
  String get msgLanguageChanged =>
      'ਭਾਸ਼ਾ ਬਦਲ ਗਈ ਹੈ। ਨਵਾਂ ਵੌਇਸ ਸੈਸ਼ਨ ਸ਼ੁਰੂ ਕਰੋ ਜਾਂ ਟੈਕਸਟ ਰਾਹੀਂ ਜਾਰੀ ਰੱਖੋ।';

  @override
  String get uiChooseLanguage => 'ਆਪਣੀ ਭਾਸ਼ਾ ਚੁਣੋ';

  @override
  String get uiAssistantVoice => 'ਸਹਾਇਕ ਦੀ ਆਵਾਜ਼';

  @override
  String get uiVoiceFemale => 'ਔਰਤ';

  @override
  String get uiVoiceMale => 'ਮਰਦ';

  @override
  String get profileTitle => 'ਪ੍ਰੋਫ਼ਾਈਲ';

  @override
  String get profileMyReports => 'ਮੇਰੀਆਂ ਰਿਪੋਰਟਾਂ';

  @override
  String get profileWorkDetails => 'ਕੰਮ ਦੇ ਵੇਰਵੇ';

  @override
  String get profileNotice =>
      'ਇਸ ਡਿਵਾਈਸ \'ਤੇ ਸੇਵ ਰਹਿੰਦਾ ਹੈ। ਤੁਹਾਡਾ ਵਿਭਾਗ, ਕੰਮ ਦੀ ਥਾਂ, ਅਹੁਦਾ ਅਤੇ ਡਿਵਾਈਸ AI ਅਸਿਸਟੈਂਟ ਨਾਲ ਸਾਂਝੇ ਕੀਤੇ ਜਾਂਦੇ ਹਨ ਅਤੇ ਤੁਹਾਡੇ ਵੱਲੋਂ ਜਮ੍ਹਾਂ ਕੀਤੀਆਂ ਰਿਪੋਰਟਾਂ ਵਿੱਚ ਸ਼ਾਮਲ ਕੀਤੇ ਜਾਂਦੇ ਹਨ। ਤੁਹਾਡਾ ਨਾਮ ਨਹੀਂ।';

  @override
  String get profileName => 'ਨਾਮ';

  @override
  String get profileDepartment => 'ਵਿਭਾਗ';

  @override
  String get profileLocation => 'ਕੰਮ ਦੀ ਥਾਂ';

  @override
  String get profileJobRole => 'ਅਹੁਦਾ';

  @override
  String get profileDevice => 'ਕੰਮ ਦਾ ਡਿਵਾਈਸ';

  @override
  String get profileSave => 'ਪ੍ਰੋਫ਼ਾਈਲ ਸੇਵ ਕਰੋ';

  @override
  String get profileSaved => 'ਪ੍ਰੋਫ਼ਾਈਲ ਸੇਵ ਹੋ ਗਈ।';

  @override
  String get profileNotSaved => 'ਇਸ ਡਿਵਾਈਸ \'ਤੇ ਪ੍ਰੋਫ਼ਾਈਲ ਸੇਵ ਨਹੀਂ ਹੋ ਸਕੀ।';

  @override
  String get profileSignOut => 'ਸਾਈਨ ਆਊਟ';

  @override
  String get profileSignOutFailed =>
      'ਸਾਈਨ ਆਊਟ ਨਹੀਂ ਹੋ ਸਕਿਆ। ਦੁਬਾਰਾ ਕੋਸ਼ਿਸ਼ ਕਰੋ।';
}

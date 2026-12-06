// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Tamil (`ta`).
class AppLocalizationsTa extends AppLocalizations {
  AppLocalizationsTa([String locale = 'ta']) : super(locale);

  @override
  String get unknown => 'தெரியாது';

  @override
  String get check => 'சரிபார்';

  @override
  String get reports => 'அறிக்கைகள்';

  @override
  String get apps => 'அணுகல்';

  @override
  String get settings => 'அமைப்புகள்';

  @override
  String get language => 'மொழி';

  @override
  String get theme => 'தோற்றம்';

  @override
  String get system => 'கணினி';

  @override
  String get light => 'வெளிர்';

  @override
  String get dark => 'இருண்ட';

  @override
  String get message => 'செய்தி';

  @override
  String get send => 'அனுப்பு';

  @override
  String get start => 'மைக்ரோஃபோனைத் தொடங்கு';

  @override
  String get stop => 'மைக்ரோஃபோனை நிறுத்து';

  @override
  String get local => 'மைக்ரோஃபோன் இயக்கத்தில் · ஒலி சேமிக்கவோ அனுப்பவோ இல்லை';

  @override
  String get soon => 'AI உரையாடல் பின்னர் வரும்';

  @override
  String get scan => 'செயலிகளைப் பார்வையிடு';

  @override
  String get search => 'செயலிகளைத் தேடு';

  @override
  String get permissions => 'அனுமதிகள்';

  @override
  String get granted => 'அனுமதிக்கப்பட்டது';

  @override
  String get notGranted => 'அனுமதி இல்லை';

  @override
  String get openSettings => 'அமைப்புகளைத் திற';

  @override
  String get unavailable => 'iOS இல் கிடைக்காது';

  @override
  String get micDenied => 'மைக்ரோஃபோன் அனுமதி வழங்கப்படவில்லை.';

  @override
  String get micUnavailable => 'மைக்ரோஃபோன் கிடைக்கவில்லை.';

  @override
  String get iosGuide => 'iOS அமைப்புகளில் அனுமதிகளைப் பாருங்கள்.';

  @override
  String get visibilityNote =>
      'காணக்கூடிய தொடக்கச் செயலிகள் மட்டும் · அனுமதி பயன்பாட்டை நிரூபிக்காது.';

  @override
  String welcomeName(String name) {
    return 'வணக்கம், $name';
  }

  @override
  String reportCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count அறிக்கைகள்',
      one: '1 அறிக்கை',
      zero: 'அறிக்கைகள் இல்லை',
    );
    return '$_temp0';
  }

  @override
  String get accessUnavailable => 'செயலிகளை ஏற்ற முடியவில்லை.';

  @override
  String get settingsUnavailable => 'அமைப்புகளைத் திறக்க முடியவில்லை.';

  @override
  String get consentEyebrow => 'பணியாளர் சம்பவ அறிக்கை';

  @override
  String get consentHeadline => 'தெளிவான விளக்கம்.\nபாதுகாப்பான அடுத்த படி.';

  @override
  String get consentIntro =>
      'ஏதோ தவறாகத் தோன்றியதா? இங்கே தொடங்குங்கள்.\nஉங்கள் சொற்களில் விவரித்து, பகிர்வதற்கு முன் மதிப்பாய்வு செய்யுங்கள்.';

  @override
  String get consentWordsTitle => 'உங்கள் சொற்கள், உங்கள் அறிக்கை';

  @override
  String get consentWordsText =>
      'விளக்கம், மொழி, சம்பவ வகை மற்றும் விருப்பமான செயலி மற்றும் ஆதாரக் குறிப்புகள்.';

  @override
  String get consentChoiceTitle =>
      'எதைப் பகிர வேண்டும் என்பதை நீங்களே தேர்வுசெய்கிறீர்கள்';

  @override
  String get consentChoiceText =>
      'சாதனச் சோதனைகள் விருப்பமானவை. நீங்கள் மதிப்பாய்வு செய்து உறுதிப்படுத்தும் வரை எதுவும் சமர்ப்பிக்கப்படாது.';

  @override
  String get consentStorageTitle => 'உங்கள் தகவல் எங்கு செல்கிறது';

  @override
  String get consentStorageText =>
      'வரைவுகளும் உங்கள் சுயவிவரமும் இந்தச் சாதனத்தில் சேமிக்கப்படுகின்றன. நீங்கள் உதவியாளரிடம் கூறுபவை மற்றும் சேமிக்கப்பட்ட உங்கள் பணி விவரங்கள் Google Gemini மூலம் செயலாக்கப்படுகின்றன. நிர்வாகிகள் மதிப்பாய்வு செய்வதற்காக, நீங்கள் சமர்ப்பிக்கும் அறிக்கைகள் Anuvach சர்வரில் சேமிக்கப்படுகின்றன.';

  @override
  String get consentNotice =>
      'மாதிரி விளக்கத்திற்காக மட்டும். உண்மையான பணியாளர் தகவலை உள்ளிட வேண்டாம். உள்நுழைவு அல்லது பயன்பாட்டிற்கான அணுகல் கட்டுப்பாடுகள் இல்லை. மைக்ரோஃபோன் ஒலி சேமிக்கப்படவோ, அனுப்பப்படவோ, பகுப்பாய்வு செய்யப்படவோ இல்லை.';

  @override
  String get consentContinue => 'புரிந்தது · தொடரவும்';

  @override
  String get describeIncident => 'சம்பவத்தை விவரிக்கவும்';

  @override
  String get whatHappened => 'என்ன நடந்தது?';

  @override
  String get reviewReport => 'அறிக்கையை மதிப்பாய்வு செய்க';

  @override
  String get reviewBeforeSending => 'அனுப்பும் முன் மதிப்பாய்வு செய்யவும்';

  @override
  String get reviewFactsDescription =>
      'அனுப்பப்படும் அறிக்கை விவரங்கள் இவை. API புகார் எண், நேரங்கள் மற்றும் ஆரம்ப நிலையைச் சேர்க்கும்.';

  @override
  String get reviewConfirmationIncluded =>
      'சமர்ப்பிப்பில் உங்கள் வெளிப்படையான உறுதிப்படுத்தல் அடங்கும்: true.';

  @override
  String get reviewConfirmFacts =>
      'இந்த விவரங்களை உறுதிசெய்து புகாரை உருவாக்க விரும்புகிறேன்.';

  @override
  String get submitting => 'சமர்ப்பிக்கப்படுகிறது…';

  @override
  String get confirmAndSubmit => 'உறுதிசெய்து சமர்ப்பிக்கவும்';

  @override
  String get backDraftPreserved => 'திரும்பு · வரைவு பாதுகாக்கப்பட்டது';

  @override
  String get backToEdit => 'திருத்தத் திரும்பு';

  @override
  String get sampleExample =>
      'மாதிரி விவரங்களை மட்டும் பயன்படுத்தவும். உதாரணம்: எதிர்பாராத தகவல் தொழில்நுட்ப ஆதரவு அழைப்பாளர் தொலைநிலை அணுகல் செயலியை நிறுவ அல்லது குறியீட்டைப் பகிரக் கேட்டார்.';

  @override
  String get pendingSubmission =>
      'ஒரு சமர்ப்பிப்பு ஏற்கனவே API-ஐ அடைந்திருக்கலாம். புகாரைப் பாதுகாப்பாகப் பெற, சேமிக்கப்பட்ட மதிப்பாய்வு அறிக்கையை மீண்டும் முயற்சிக்கவும். இது தீரும் வரை திருத்தம் நிறுத்தப்படும்.';

  @override
  String get appNameOptional => 'செயலியின் பெயர் (விருப்பமானது)';

  @override
  String get evidenceNotesOptional => 'ஆதாரக் குறிப்புகள் (விருப்பமானவை)';

  @override
  String get descriptionTooShort =>
      'சம்பவத்தை குறைந்தது 10 எழுத்துகளில் விவரிக்கவும்.';

  @override
  String get reportLanguageLabel => 'அறிக்கை மொழி';

  @override
  String get englishLanguage => 'ஆங்கிலம்';

  @override
  String get hindiLanguage => 'இந்தி';

  @override
  String get mixedLanguage => 'ஆங்கிலம் / இந்தி கலப்பு';

  @override
  String get incidentTypeLabel => 'சம்பவ வகை';

  @override
  String get supportCall => 'ஆதரவு அழைப்பு';

  @override
  String get suspiciousMessage => 'சந்தேகத்திற்குரிய செய்தி';

  @override
  String get mistakenReport => 'தவறான அறிக்கை';

  @override
  String get otherIncident => 'மற்றவை';

  @override
  String get optionalDeviceReview => 'விருப்பமான சாதன மதிப்பாய்வு';

  @override
  String get androidDeviceReview =>
      'உங்கள் ஒப்புதலுடன், பாதுகாப்பான திரைப் பூட்டு இருப்பதாக Android தெரிவிக்கிறதா எனச் சரிபார்க்கவும். நிறுவப்பட்ட தொலைநிலை அணுகல் செயலிகளையோ அனுமதிப் பயன்பாட்டையோ இது சரிபார்க்காது.';

  @override
  String get iosDeviceReview =>
      'இந்த நிலையில் iOS-இல் தானியக்க சாதனச் சோதனைகள் கிடைக்காது. அமைப்புகளில் நிறுவப்பட்ட செயலிகளையும் அனுமதிகளையும் கைமுறையாக மதிப்பாய்வு செய்யவும் அல்லது தெரிந்த உதவி மையத்தைத் தொடர்புகொள்ளவும்.';

  @override
  String get allowOneCheck => 'இந்த ஒரு சோதனையை அனுமதிக்கவா?';

  @override
  String get checkExplanation =>
      'பாதுகாப்பான திரைப் பூட்டு அமைப்பை இப்போது படித்து, அதன் முடிவையும் நேரத்தையும் உங்கள் அறிக்கையில் சேர்க்கவும். இயக்கநேர அனுமதி தேவையில்லை.';

  @override
  String get cancelAction => 'ரத்துசெய்';

  @override
  String get checkAndInclude => 'சரிபார்த்துச் சேர்';

  @override
  String get checking => 'சரிபார்க்கப்படுகிறது…';

  @override
  String get reviewDeviceCheck =>
      'சாதனச் சோதனையை மதிப்பாய்வு செய்து ஒப்புதல் அளிக்கவும்';

  @override
  String get removeObservation => 'சாதனக் கண்காணிப்பை நீக்கு';

  @override
  String get detailTitle => 'அறிக்கை விவரம்';

  @override
  String get ticketDetails => 'புகார் விவரங்கள்';

  @override
  String get refreshStatus => 'நிலையைப் புதுப்பி';

  @override
  String get latestUpdate => 'சமீபத்திய புதுப்பிப்பு';

  @override
  String get statusLabel => 'நிலை';

  @override
  String get statusSubmitted => 'சமர்ப்பிக்கப்பட்டது';

  @override
  String get statusInReview => 'மதிப்பாய்வில் உள்ளது';

  @override
  String get statusAwaitingEmployee => 'பணியாளருக்காகக் காத்திருக்கிறது';

  @override
  String get statusEscalated => 'மேலாய்வுக்கு அனுப்பப்பட்டது';

  @override
  String get statusClosed => 'மூடப்பட்டது';

  @override
  String get submittedAt => 'சமர்ப்பிக்கப்பட்டது';

  @override
  String get updatedAt => 'புதுப்பிக்கப்பட்டது';

  @override
  String get timesInUtc => 'நேரங்கள் UTC-இல் காட்டப்படுகின்றன.';

  @override
  String get helpTitle => 'உதவி, தனியுரிமை மற்றும் அமைப்புகள்';

  @override
  String get stayInControl => 'கட்டுப்பாடு உங்களிடமே உள்ளது.';

  @override
  String get helpIntro =>
      'எது பகிரப்படுகிறது, சேமிக்கப்படுகிறது மற்றும் இந்த நிலையில் எதைச் சரிபார்க்கலாம் என்பதை அறியவும்.';

  @override
  String get reportExplained => 'உங்கள் அறிக்கை பற்றிய விளக்கம்';

  @override
  String get demoConnection => 'மாதிரி இணைப்பு';

  @override
  String get openAppSettings => 'இந்தச் செயலியின் அமைப்புகளைத் திற';

  @override
  String get stepDescribe => 'விவரி';

  @override
  String get stepReview => 'மதிப்பாய்வு';

  @override
  String get stepSubmit => 'சமர்ப்பி';

  @override
  String get submittedStatements => 'சமர்ப்பிக்கப்பட்ட தகவல்கள்';

  @override
  String get employeeReported => 'பணியாளர் தெரிவித்தவை';

  @override
  String get descriptionLabel => 'விளக்கம்';

  @override
  String get appNameLabel => 'செயலியின் பெயர்';

  @override
  String get evidenceNotesLabel => 'ஆதாரக் குறிப்புகள்';

  @override
  String get notSupplied => 'வழங்கப்படவில்லை';

  @override
  String get demoEmployeeIdentity => 'பணியாளர் அடையாளம்: demo-employee';

  @override
  String get optionalChecks => 'விருப்பச் சோதனைகள்';

  @override
  String get deviceObserved => 'சாதனத்தில் கண்டவை';

  @override
  String get noDeviceFacts =>
      'தானியக்கச் சாதனத் தகவல்கள் எதுவும் சேர்க்கப்படவில்லை.';

  @override
  String get secureScreenLock => 'பாதுகாப்பான திரைப் பூட்டு';

  @override
  String get configured => 'அமைக்கப்பட்டுள்ளது';

  @override
  String get notConfigured => 'அமைக்கப்படவில்லை';

  @override
  String get publicApiClientReported =>
      'Android பொதுப் பயன்பாட்டு இடைமுகம் · சாதனம் தெரிவித்தது';

  @override
  String get checkedAt => 'சரிபார்க்கப்பட்ட நேரம்';

  @override
  String get observationDisclaimer =>
      'இந்தக் கண்காணிப்புகள் தொலைநிலை அணுகல், ஊடுருவல் அல்லது அனுமதி பயன்படுத்தப்பட்டதா என்பதை உறுதிப்படுத்தாது.';

  @override
  String get helpStorage =>
      'மாதிரித் தரவை மட்டும் பயன்படுத்தவும். வரைவுகள் குறியாக்கமின்றி செயலியின் உள்ளூர் விருப்பத்தேர்வுகளில் சேமிக்கப்படும். சமர்ப்பிக்கப்பட்ட தகவல்கள் உள்ளூர் API மூலம் SQLite-இல் சேமிக்கப்படும். நிர்வாகிக் குறிப்புகள் நிர்வாகி பார்வையில் மட்டுமே இருக்கும். இந்த விளக்கத்தில் அங்கீகாரம் இல்லை.';

  @override
  String get helpSettings =>
      'அமைப்புகளைத் திறப்பது எந்த அமைப்பையும் மாற்றாது. Android மற்றும் iOS-இல் இந்தச் செயலியின் அமைப்புகளைத் திறக்கலாம். பிற செயலிகளையும் அனுமதிகளையும் கணினி அமைப்புகளில் கைமுறையாக மதிப்பாய்வு செய்யவும். காணப்படும் அனுமதி பயன்படுத்தப்பட்டதை நிரூபிக்காது.';

  @override
  String get helpRoles =>
      'இந்த விளக்கத்தில் பாதுகாப்பு மற்றும் தரவுப் பாதுகாப்பு தனித்தனி மதிப்பாய்வாளர் பொறுப்புகள். உண்மையான பணியாளர் தரவிற்குச் சேவையக அணுகல் கட்டுப்பாடும் வரையறுக்கப்பட்ட தரவுத் தக்கவைப்பு கொள்கையும் தேவை.';

  @override
  String get settingsOpenError =>
      'அமைப்புகளைத் திறக்க முடியவில்லை. கணினி அமைப்புகளைக் கைமுறையாகத் திறக்கவும்.';

  @override
  String get apiAddressLabel => 'API முகவரி';

  @override
  String get apiBuildHint =>
      'உருவாக்கும் அல்லது இயக்கும் போது API_BASE_URL அமைக்கவும்.';

  @override
  String get voiceWelcome => 'பேசித் தீர்ப்போம்.';

  @override
  String get voiceWelcomeHint =>
      'என்ன நடந்தது என்று சொல்லுங்கள். பேசலாம் அல்லது தட்டச்சு செய்யலாம்.';

  @override
  String get voiceAssistant => 'அனுவாச் உதவியாளர்';

  @override
  String get voiceYou => 'நீங்கள்';

  @override
  String get voiceReady => 'கேட்கத் தயார்';

  @override
  String get voiceConnecting => 'இணைக்கிறது…';

  @override
  String get voiceListening => 'கேட்கிறது';

  @override
  String get voiceThinking => 'சிந்திக்கிறது…';

  @override
  String get voiceSpeaking => 'பேசுகிறது';

  @override
  String get voiceEnding => 'முடிக்கிறது…';

  @override
  String get voiceUnavailable =>
      'குரல் வசதி கிடைக்கவில்லை. தட்டச்சு செய்யலாம்.';

  @override
  String get voicePartial => 'நேரடி உரை';

  @override
  String get voiceCorrect => 'உரையைத் திருத்தவும்';

  @override
  String get voiceUse => 'அறிக்கையில் சேர்க்கவும்';

  @override
  String get voiceDraft => 'வரைவு அறிக்கையைப் பார்க்கவும்';

  @override
  String get voiceStart => 'குரலைத் தொடங்கவும்';

  @override
  String get voiceEnd => 'குரலை நிறுத்தவும்';

  @override
  String get voicePause => 'பதிவை நிறுத்தவும்';

  @override
  String get voiceApply => 'திருத்தத்தைப் பயன்படுத்தவும்';

  @override
  String get voiceType => 'செய்தியைத் தட்டச்சு செய்யவும்';

  @override
  String get noReports => 'இன்னும் அறிக்கைகள் இல்லை';

  @override
  String get reportHistoryHint =>
      'சமர்ப்பித்த டிக்கெட்டுகளும் அவற்றின் தற்போதைய நிலையும் இங்கே தெரியும்.';

  @override
  String get refreshReports => 'அறிக்கைகளைப் புதுப்பிக்கவும்';

  @override
  String get tryAgain => 'மீண்டும் முயலவும்';

  @override
  String get showReports => 'அறிக்கைகளைக் காட்டு';

  @override
  String get callPrompt => 'என்னை அழைத்தவர் தன்னை இவ்வாறு அறிமுகப்படுத்தினார்';

  @override
  String get messagePrompt =>
      'எனக்கு வந்த செய்தியில் இவ்வாறு செய்யச் சொன்னார்கள்';

  @override
  String get voiceLogoStart => 'அனுவாச் சின்னத்தைத் தொட்டு குரலைத் தொடங்கவும்';

  @override
  String get accessOverview => 'அணுகல் கண்ணோட்டம்';

  @override
  String get accessBriefing => 'அணுகல்தன்மைச் சுருக்கம்';

  @override
  String get accessBriefingUnavailable =>
      'Gemini சுருக்கம் இங்கே கிடைக்கவில்லை. செயலிகளையும் அமைப்புகளையும் சாதனத்தில் பார்க்கலாம்.';

  @override
  String get voiceStartupNotice =>
      'மாதிரி விவரங்களை மட்டும் பயன்படுத்தவும். Android-இல் குரலைத் தொடங்கும் பொத்தானைத் தட்டும்போது பதிவு தொடங்கும். குரலை நிறுத்தும் வரை அல்லது சரிபார்ப்பிலிருந்து வெளியேறும் வரை மைக்ரோஃபோன் ஒலி அறிக்கையிடும் உதவியாளருக்கு அனுப்பப்படும்.';

  @override
  String get chats => 'உரையாடல்கள்';

  @override
  String get newChat => 'புதிய உரையாடல்';

  @override
  String get reportsOverview => 'அறிக்கைகளின் கண்ணோட்டம்';

  @override
  String get reportCountsUnavailable => 'அறிக்கைகளின் எண்ணிக்கை கிடைக்கவில்லை.';

  @override
  String get scamTips => 'மோசடித் தடுப்புக் குறிப்புகள்';

  @override
  String get protectCodes =>
      'OTP மற்றும் PIN ஆகியவற்றைப் பகிர வேண்டாம். அழைப்பவர் குறியீட்டைக் கேட்டால், அழைப்பை முடித்து நிறுவனத்தை நேரடியாகத் தொடர்புகொள்ளவும்.';

  @override
  String get verifyRequests =>
      'உடனடியாகச் செயல்பட அல்லது இணைப்பைத் திறக்கச் சொன்னால், நிறுவனத்தின் அதிகாரப்பூர்வ செயலி அல்லது தளத்தில் முதலில் சரிபார்க்கவும்.';

  @override
  String get reportFraudPrompt =>
      'இந்தியாவில் நிதி இணைய மோசடிக்கு உடனே 1930ஐ அழைக்கவும் அல்லது அதிகாரப்பூர்வ தளத்தில் புகாரளிக்கவும்.';

  @override
  String get descriptionTranslation => 'விவரத்தை மொழிபெயர்';

  @override
  String get descriptionTranslationUnavailable =>
      'மொழிபெயர்ப்பு கிடைக்கவில்லை. அசல் விவரம் கீழே உள்ளது.';

  @override
  String get launcherApps => 'காணக்கூடிய செயலிகள்';

  @override
  String get nonLauncherApps => 'காண முடியாத செயலிகள்';

  @override
  String get appInventoryCoverage =>
      'Android காட்டும் செயலிகள் மட்டுமே பட்டியலிடப்படுகின்றன. சின்னம் இல்லாததும் அனுமதி இருப்பதும் தவறான பயன்பாட்டுக்குச் சான்றல்ல.';

  @override
  String get openAccessibilitySettings =>
      'Android அணுகல்தன்மை அமைப்புகளைத் திற';

  @override
  String get systemApps => 'கணினிச் செயலிகள்';

  @override
  String get uncategorizedApps => 'வகைப்படுத்தாத செயலிகள்';

  @override
  String get noMatchingApps => 'பொருந்தும் செயலிகள் இல்லை.';

  @override
  String get otherPermissions => 'பிற அனுமதிகள்';

  @override
  String get uiReportUpdates => 'புகார் புதுப்பிப்புகள்';

  @override
  String get uiRenameChat => 'Chat பெயரை மாற்றவும்';

  @override
  String get uiDeleteChat => 'Chat-ஐ நீக்கவும்';

  @override
  String get uiDeleteChatConfirm => 'இந்த Chat-ஐ நீக்கவா?';

  @override
  String get uiReportingTranscript => 'புகார் விவரப் பதிவு';

  @override
  String get uiReportingAssistant => 'புகார் உதவியாளர்';

  @override
  String get uiEmployee => 'பணியாளர்';

  @override
  String get uiRemainingQuestions => 'மீதமுள்ள கேள்விகள்';

  @override
  String get uiAskingAssistant => 'புகார் உதவியாளரிடம் கேட்கிறது…';

  @override
  String get uiAskAssistant => 'புகார் உதவியாளரிடம் கேட்கவும்';

  @override
  String get uiIncludedLockCheck =>
      'சேர்க்கப்பட்ட சோதனை: பாதுகாப்பான screen lock';

  @override
  String get uiReviewDeviceQuestion => 'சாதன அமைப்புகளைச் சரிபார்க்கவா?';

  @override
  String get uiReviewDeviceExplain =>
      'Anuvach உங்கள் screen lock மற்றும் இயக்கப்பட்ட accessibility சேவைகளைச் சரிபார்க்கும். முடிவுகள் இந்தச் சாதனத்திலேயே இருக்கும்.';

  @override
  String get uiReviewSettings => 'அமைப்புகளைச் சரிபார்க்கவும்';

  @override
  String get uiAttachmentIncluded =>
      'இந்தச் செய்தியை அனுப்பும்போது இணைக்கப்படும்';

  @override
  String get uiRetryVoice => 'மீண்டும் பேச முயற்சிக்கவும்';

  @override
  String get uiAttachFile => 'கோப்பை இணைக்கவும்';

  @override
  String get uiAttachmentQuestion =>
      'இந்த இணைப்பில் நான் எதைக் கவனிக்க வேண்டும்?';

  @override
  String get uiBriefingHint =>
      'உங்களுக்குத் தெரியாத அமைப்புகள் ஏதேனும் உள்ளதா என உங்கள் screen lock மற்றும் இயக்கப்பட்ட accessibility சேவைகளைச் சரிபார்க்கவும்.';

  @override
  String get uiReviewDeviceSettings => 'சாதன அமைப்புகளைச் சரிபார்க்கவும்';

  @override
  String get uiAppsView => 'ஆப்ஸ் பார்வை';

  @override
  String get uiSensitivePermissions => 'முக்கிய அனுமதிகள்';

  @override
  String get uiVisibleAppsExplore => 'காணப்படும் ஆப்ஸ்கள் · பார்க்க தட்டவும்';

  @override
  String get uiCountsGranted =>
      'வழங்கப்பட்ட அனுமதிகளின் எண்ணிக்கையைக் காட்டுகிறது.';

  @override
  String get uiNotObserved => 'கவனிக்கப்படவில்லை';

  @override
  String get uiShowMoreApps => 'கூடுதல் ஆப்ஸ்களைக் காட்டவும்';

  @override
  String get uiCamera => 'கேமரா';

  @override
  String get uiMicrophone => 'மைக்ரோஃபோன்';

  @override
  String get uiLocation => 'இருப்பிடம்';

  @override
  String get uiContacts => 'தொடர்புகள்';

  @override
  String get uiMessages => 'செய்திகள்';

  @override
  String get uiCyberCrimePortal => 'தேசிய சைபர் கிரைம் புகார் போர்டல்';

  @override
  String get uiLivePreview => 'நேரலை முன்னோட்டம்';

  @override
  String get uiAssistant => 'உதவியாளர்';

  @override
  String get uiSignInTagline =>
      'பாதுகாப்பு வழிகாட்டுதலைப் பெற்று, சம்பவங்களைப் புகாரளிக்கவும்.';

  @override
  String get uiSignInGoogle => 'Google மூலம் உள்நுழையவும்';

  @override
  String get uiHideDemoSignIn => 'டெமோ உள்நுழைவை மறைக்கவும்';

  @override
  String get uiShowDemoSignIn => 'Firebase டெமோ உள்நுழைவு';

  @override
  String get uiEmail => 'மின்னஞ்சல்';

  @override
  String get uiPassword => 'கடவுச்சொல்';

  @override
  String get uiSignInDemo => 'டெமோவில் உள்நுழையவும்';

  @override
  String get msgGoogleSignInUnavailable =>
      'Google உள்நுழைவு தற்போது கிடைக்கவில்லை. Firebase டெமோ உள்நுழைவைப் பயன்படுத்தவும் அல்லது உங்கள் நிர்வாகியைத் தொடர்பு கொள்ளவும்.';

  @override
  String get msgSignInFailed =>
      'உள்நுழைய முடியவில்லை. உங்கள் டெமோ கணக்கு விவரங்களைச் சரிபார்க்கவும்.';

  @override
  String get msgAssistantUnavailable =>
      'புகார் உதவியாளர் தற்போது செயல்படவில்லை. நீங்கள் தட்டச்சு செய்து தொடரலாம்.';

  @override
  String get msgFinishPending =>
      'இந்தப் புகாரில் கூடுதலாகச் சேர்ப்பதற்கு முன், நிலுவையில் உள்ள சமர்ப்பிப்பை முடிக்கவும்.';

  @override
  String get msgShortenDraft =>
      'இந்தத் தகவலைச் சேர்ப்பதற்கு முன், தற்போதைய வரைவைச் சுருக்கவும்.';

  @override
  String get msgFinishPendingVoice =>
      'வாய்ஸ் வரைவைச் சேர்ப்பதற்கு முன், நிலுவையில் உள்ள சமர்ப்பிப்பை முடிக்கவும்.';

  @override
  String get msgShortenVoiceDraft =>
      'வாய்ஸ் வரைவைச் சேர்ப்பதற்கு முன், ஏற்கனவே உள்ள வரைவைச் சுருக்கவும்.';

  @override
  String get msgDraftUnreadable =>
      'சேமிக்கப்பட்ட வரைவை வாசிக்க முடியவில்லை. விவரங்களை மீண்டும் உள்ளிடவும்.';

  @override
  String get msgDraftNotSaved => 'வரைவை இந்தச் சாதனத்தில் சேமிக்க முடியவில்லை.';

  @override
  String get msgChatNotSaved =>
      'இந்தச் சாதனத்தில் சேட்டைச் சேமிக்க முடியவில்லை.';

  @override
  String get msgReviewFirst =>
      'முதலில் இந்த ரிப்போர்ட்டைச் சரிபார்த்து உறுதிப்படுத்தவும்.';

  @override
  String get msgCleanupFailed =>
      'டிக்கெட் சேமிக்கப்பட்டது, ஆனால் சாதனத்தில் உள்ள வரைவை நீக்க முடியவில்லை. மீண்டும் முயற்சிக்கவும்.';

  @override
  String get msgNetwork =>
      'கோரிக்கையை முடிக்க முடியவில்லை. உங்கள் வரைவு பாதுகாப்பாக உள்ளது. இணைய இணைப்பைச் சரிபார்த்து மீண்டும் முயற்சிக்கவும்.';

  @override
  String get msgRequestFailed =>
      'கோரிக்கை தோல்வியடைந்தது. உங்கள் வரைவு பாதுகாப்பாக உள்ளது.';

  @override
  String get msgCheckUnavailable => 'சரிபார்ப்பு வசதி தற்போது கிடைக்கவில்லை.';

  @override
  String get msgAttachmentType =>
      '8 MB வரை உள்ள படம், வீடியோ அல்லது PDF-ஐத் தேர்ந்தெடுக்கவும்.';

  @override
  String get msgFileOpen => 'தேர்ந்தெடுக்கப்பட்ட ஃபைலைத் திறக்க முடியவில்லை.';

  @override
  String get msgAttachmentSend =>
      'இணைப்பை அனுப்ப முடியவில்லை. மீண்டும் முயற்சிக்கவும்.';

  @override
  String get msgDeviceAndroidOnly =>
      'சாதன அமைப்புகளைச் சரிபார்க்கும் வசதி Android-ல் மட்டுமே உள்ளது.';

  @override
  String get msgDeviceCanceled =>
      'சாதன அமைப்புகள் சரிபார்ப்பு ரத்துசெய்யப்பட்டது.';

  @override
  String get msgDeviceUnavailable =>
      'சாதன அமைப்புகளைப் பெற முடியவில்லை. அவற்றை Android Settings-ல் பார்க்கவும்.';

  @override
  String get msgLockOn => 'பாதுகாப்பான ஸ்கிரீன் லாக் அமைக்கப்பட்டுள்ளது.';

  @override
  String get msgLockOff =>
      'இந்தச் சாதனத்தைப் பாதுகாக்க Android Settings-ல் PIN, pattern அல்லது password-ஐ அமைக்கவும்.';

  @override
  String get msgNoServices =>
      'இயக்கப்பட்ட accessibility சேவைகள் எதுவும் இல்லை என Android தெரிவிக்கிறது.';

  @override
  String get msgServicesOn => 'இயக்கப்பட்டுள்ள accessibility சேவைகள்:';

  @override
  String get msgServiceBoth =>
      'திரையின் உள்ளடக்கத்தைப் படிக்கவும் சைகைகளை (gestures) செய்யவும் முடியும்.';

  @override
  String get msgServiceRead => 'திரையின் உள்ளடக்கத்தைப் படிக்க முடியும்.';

  @override
  String get msgServiceGesture => 'சைகைகளை (gestures) செய்ய முடியும்.';

  @override
  String get msgReviewServices =>
      'Settings → Accessibility-ல் உங்களுக்குத் தெரியாத சேவைகளைச் சரிபார்க்கவும், குறிப்பாக திரையைப் படிக்க அல்லது சைகைகள் செய்ய அனுமதி உள்ளவற்றை. நீங்கள் வழக்கமாகப் பயன்படுத்தும் சேவைகளை அப்படியே வைத்திருக்கலாம்.';

  @override
  String get msgBriefingLimits =>
      'இந்தச் சோதனைகள் ஸ்கிரீன் லாக் மற்றும் accessibility-யை மட்டுமே சரிபார்க்கின்றன. ஒரு சேவை இயக்கத்தில் இருப்பதால் மட்டுமே அது தவறாகப் பயன்படுத்தப்படுகிறது என்று அர்த்தமல்ல.';

  @override
  String get msgVoiceFinishing => 'குரல் பதிவு முடிக்கப்படுகிறது…';

  @override
  String get msgVoiceStopped => 'வாய்ஸ் நிறுத்தப்பட்டது.';

  @override
  String get msgVoicePaused =>
      'வாய்ஸ் இடைநிறுத்தப்பட்டது. மீண்டும் தொடங்கவும் அல்லது டெக்ஸ்ட் மூலம் தொடரவும்.';

  @override
  String get msgVoiceLiveTimeout => 'லைவ் வாய்ஸ் காலாவதியானது.';

  @override
  String get msgVoicePartial =>
      'வாய்ஸ் துண்டிக்கப்பட்டது. பகுதிப் பதில் டெக்ஸ்ட்டாகக் காட்டப்பட்டுள்ளது.';

  @override
  String get msgVoiceConnecting => 'வாய்ஸ் உடன் இணைகிறது…';

  @override
  String get msgVoiceConnTimeout => 'வாய்ஸ் இணைப்புக்கான நேரம் முடிந்தது.';

  @override
  String get msgVoiceDisconnected => 'வாய்ஸ் துண்டிக்கப்பட்டது.';

  @override
  String get msgVoiceUnavailableShort => 'வாய்ஸ் வசதி கிடைக்கவில்லை.';

  @override
  String get msgVoiceUnavailableText =>
      'வாய்ஸ் வசதி கிடைக்கவில்லை. பதில் டெக்ஸ்ட்டாகக் காட்டப்பட்டுள்ளது.';

  @override
  String get msgMicStopped =>
      'மைக்ரோஃபோன் நிறுத்தப்பட்டது. மீண்டும் தொடங்கவும் அல்லது டெக்ஸ்ட் மூலம் தொடரவும்.';

  @override
  String get msgMicUnavailable =>
      'மைக்ரோஃபோன் கிடைக்கவில்லை. டெக்ஸ்ட் மூலம் தொடரவும்.';

  @override
  String get msgVoiceReplyTimeout =>
      'வாய்ஸ் பதிலுக்கான நேரம் முடிந்தது. மீண்டும் முயற்சிக்கவும்.';

  @override
  String get msgVoiceNoAudio =>
      'வாய்ஸ் ஆடியோ கிடைக்கவில்லை. பதில் டெக்ஸ்ட்டாகக் காட்டப்பட்டுள்ளது.';

  @override
  String get msgVoiceInterrupted => 'வாய்ஸ் உரையாடலில் தடை ஏற்பட்டது.';

  @override
  String get msgPlaybackFailed =>
      'வாய்ஸ் பிளேபேக் தோல்வியடைந்தது. பதில் இருந்தால் டெக்ஸ்ட்டாகக் காட்டப்படும்.';

  @override
  String get msgVoiceReviewDraft =>
      'வாய்ஸ் நிறுத்தப்பட்டது. உங்கள் டிக்கெட் வரைவைச் சரிபார்க்கவும்.';

  @override
  String get msgVoiceReviewStatements =>
      'வாய்ஸ் நிறுத்தப்பட்டது. பதிவுசெய்யப்பட்ட விவரங்களைச் சரிபார்க்கவும்.';

  @override
  String get msgMicStoppedText =>
      'மைக்ரோஃபோன் நிறுத்தப்பட்டது. டெக்ஸ்ட் மூலம் தொடரவும்.';

  @override
  String get msgVoiceContinue =>
      'Voice நின்றுவிட்டது. Text மூலம் தொடரவும் அல்லது மீண்டும் தொடங்கவும்.';

  @override
  String get msgAttachmentAnswered =>
      'இந்த attachment-க்கு text மூலம் பதில் அளிக்கப்பட்டுள்ளது. நீங்கள் voice மூலம் தொடரலாம்.';

  @override
  String get msgImageInterrupted =>
      'Image-க்கான பதில் முடிவதற்குள் voice நின்றுவிட்டது. மீண்டும் முயற்சிக்க அதை மீண்டும் attach செய்யவும்.';

  @override
  String get msgReplyFailed =>
      'பதிலை முடிக்க முடியவில்லை. Voice-ஐ மீண்டும் முயற்சிக்கவும் அல்லது உங்கள் message-ஐ மீண்டும் அனுப்பவும்.';

  @override
  String get msgVoiceExpired =>
      'Voice session காலாவதியாகிவிட்டது. மீண்டும் தொடங்கவும் அல்லது text மூலம் தொடரவும்.';

  @override
  String get msgVoiceDisconnectedRetry =>
      'Voice இணைப்பு துண்டிக்கப்பட்டது. மீண்டும் தொடங்கவும் அல்லது text மூலம் தொடரவும்.';

  @override
  String get msgVoiceServiceError =>
      'Voice சேவையால் பதிலை முடிக்க முடியவில்லை.';

  @override
  String get msgLanguageChanged =>
      'மொழி மாற்றப்பட்டது. புதிய voice session-ஐத் தொடங்கவும் அல்லது text மூலம் தொடரவும்.';

  @override
  String get uiChooseLanguage => 'உங்கள் மொழியைத் தேர்ந்தெடுக்கவும்';

  @override
  String get uiAssistantVoice => 'உதவியாளரின் குரல்';

  @override
  String get uiVoiceFemale => 'பெண்';

  @override
  String get uiVoiceMale => 'ஆண்';

  @override
  String get profileTitle => 'சுயவிவரம்';

  @override
  String get profileMyReports => 'எனது அறிக்கைகள்';

  @override
  String get profileWorkDetails => 'பணி விவரங்கள்';

  @override
  String get profileNotice =>
      'இந்தச் சாதனத்தில் சேமிக்கப்பட்டது. உங்கள் துறை, பணியிடம், பதவி மற்றும் சாதனம் ஆகியவை AI உதவியாளருடன் பகிரப்பட்டு, நீங்கள் சமர்ப்பிக்கும் அறிக்கைகளில் சேர்க்கப்படும். உங்கள் பெயர் சேர்க்கப்படாது.';

  @override
  String get profileName => 'பெயர்';

  @override
  String get profileDepartment => 'துறை';

  @override
  String get profileLocation => 'பணியிடம்';

  @override
  String get profileJobRole => 'பதவி';

  @override
  String get profileDevice => 'பணிச் சாதனம்';

  @override
  String get profileSave => 'சுயவிவரத்தைச் சேமி';

  @override
  String get profileSaved => 'சுயவிவரம் சேமிக்கப்பட்டது.';

  @override
  String get profileNotSaved =>
      'இந்தச் சாதனத்தில் சுயவிவரத்தைச் சேமிக்க முடியவில்லை.';

  @override
  String get profileSignOut => 'வெளியேறு';

  @override
  String get profileSignOutFailed => 'வெளியேற முடியவில்லை. மீண்டும் முயலவும்.';
}

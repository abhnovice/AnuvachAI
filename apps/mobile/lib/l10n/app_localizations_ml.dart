// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Malayalam (`ml`).
class AppLocalizationsMl extends AppLocalizations {
  AppLocalizationsMl([String locale = 'ml']) : super(locale);

  @override
  String get unknown => 'അജ്ഞാതം';

  @override
  String get check => 'പരിശോധന';

  @override
  String get reports => 'റിപ്പോർട്ടുകൾ';

  @override
  String get apps => 'ആക്സസ്';

  @override
  String get settings => 'ക്രമീകരണങ്ങൾ';

  @override
  String get language => 'ഭാഷ';

  @override
  String get theme => 'രൂപം';

  @override
  String get system => 'സിസ്റ്റം';

  @override
  String get light => 'ലൈറ്റ്';

  @override
  String get dark => 'ഡാർക്ക്';

  @override
  String get message => 'സന്ദേശം';

  @override
  String get send => 'അയയ്ക്കുക';

  @override
  String get start => 'മൈക്രോഫോൺ ആരംഭിക്കുക';

  @override
  String get stop => 'മൈക്രോഫോൺ നിർത്തുക';

  @override
  String get local => 'മൈക്രോഫോൺ ഓൺ · ഓഡിയോ സേവ് ചെയ്യുകയോ അയയ്ക്കുകയോ ഇല്ല';

  @override
  String get soon => 'AI സംഭാഷണം പിന്നീട് വരും';

  @override
  String get scan => 'ആപ്പുകൾ പരിശോധിക്കുക';

  @override
  String get search => 'ആപ്പുകൾ തിരയുക';

  @override
  String get permissions => 'അനുമതികൾ';

  @override
  String get granted => 'അനുവദിച്ചു';

  @override
  String get notGranted => 'അനുവദിച്ചിട്ടില്ല';

  @override
  String get openSettings => 'ക്രമീകരണങ്ങൾ തുറക്കുക';

  @override
  String get unavailable => 'iOS-ൽ ലഭ്യമല്ല';

  @override
  String get micDenied => 'മൈക്രോഫോൺ അനുമതി നൽകിയിട്ടില്ല.';

  @override
  String get micUnavailable => 'മൈക്രോഫോൺ ലഭ്യമല്ല.';

  @override
  String get iosGuide => 'iOS ക്രമീകരണങ്ങളിൽ അനുമതികൾ പരിശോധിക്കുക.';

  @override
  String get visibilityNote =>
      'ദൃശ്യമാകുന്ന ലോഞ്ചർ ആപ്പുകൾ മാത്രം · അനുമതി ഉപയോഗത്തിന് തെളിവല്ല.';

  @override
  String welcomeName(String name) {
    return 'നമസ്കാരം, $name';
  }

  @override
  String reportCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count റിപ്പോർട്ടുകൾ',
      one: '1 റിപ്പോർട്ട്',
      zero: 'റിപ്പോർട്ടുകളില്ല',
    );
    return '$_temp0';
  }

  @override
  String get accessUnavailable => 'ആപ്പുകൾ ലോഡ് ചെയ്യാനായില്ല.';

  @override
  String get settingsUnavailable => 'ക്രമീകരണങ്ങൾ തുറക്കാനായില്ല.';

  @override
  String get consentEyebrow => 'സ്വകാര്യതയും സമ്മതവും';

  @override
  String get consentHeadline => 'റിപ്പോർട്ട് ചെയ്യുന്നതിന് മുമ്പ് പരിശോധിക്കുക';

  @override
  String get consentIntro =>
      'നിങ്ങളുടെ റിപ്പോർട്ട് സുരക്ഷാ ടീമിലേക്ക് എത്തും. എന്താണ് പങ്കിടുന്നതെന്ന് അവലോകനം ചെയ്യുക.';

  @override
  String get consentWordsTitle => 'നിങ്ങളുടെ വാക്കുകൾ';

  @override
  String get consentWordsText =>
      'നിങ്ങൾ നൽകിയ വിവരണവും കുറിപ്പുകളും പങ്കിടപ്പെടും.';

  @override
  String get consentChoiceTitle => 'നിങ്ങളുടെ തിരഞ്ഞെടുപ്പുകൾ';

  @override
  String get consentChoiceText =>
      'ഉപകരണ പരിശോധനകൾ ഓപ്ഷണലാണ്, നിങ്ങൾ അനുവദിച്ചാൽ മാത്രമേ ഉൾപ്പെടുത്തൂ.';

  @override
  String get consentStorageTitle => 'നിങ്ങളുടെ വിവരങ്ങൾ എവിടെ സൂക്ഷിക്കുന്നു';

  @override
  String get consentStorageText =>
      'ഡ്രാഫ്റ്റുകളും നിങ്ങളുടെ പ്രൊഫൈലും ഈ ഡിവൈസിലാണ് സേവ് ചെയ്തിരിക്കുന്നത്. നിങ്ങൾ അസിസ്റ്റന്റിനോട് പറയുന്ന കാര്യങ്ങളും സേവ് ചെയ്ത നിങ്ങളുടെ ജോലി വിവരങ്ങളും Google Gemini ആണ് പ്രോസസ്സ് ചെയ്യുന്നത്. അഡ്മിനിസ്ട്രേറ്റർമാർക്ക് പരിശോധിക്കാനായി, നിങ്ങൾ സമർപ്പിക്കുന്ന റിപ്പോർട്ടുകൾ Anuvach സെർവറിലാണ് സൂക്ഷിക്കുന്നത്.';

  @override
  String get consentNotice =>
      'സമർപ്പിക്കുന്നതിലൂടെ, നിങ്ങൾ നയ മാർഗ്ഗനിർദ്ദേശങ്ങൾ അംഗീകരിക്കുന്നു.';

  @override
  String get consentContinue => 'തുടരുക';

  @override
  String get describeIncident => 'സംഭവം വിവരിക്കുക';

  @override
  String get whatHappened => 'എന്താണ് സംഭവിച്ചത്?';

  @override
  String get reviewReport => 'റിപ്പോർട്ട് പരിശോധിക്കുക';

  @override
  String get reviewBeforeSending => 'അയയ്ക്കുന്നതിന് മുമ്പ് പരിശോധിക്കുക';

  @override
  String get reviewFactsDescription =>
      'നിങ്ങൾ നൽകിയ വിവരങ്ങളും ഓപ്ഷണൽ പരിശോധനകളും താഴെ നൽകിയിരിക്കുന്നു.';

  @override
  String get reviewConfirmationIncluded => 'സ്ഥിരീകരണം ഉൾപ്പെടുത്തിയിട്ടുണ്ട്';

  @override
  String get reviewConfirmFacts =>
      'ഞാൻ ഈ വിവരങ്ങൾ പരിശോധിച്ച് സ്ഥിരീകരിക്കുന്നു.';

  @override
  String get submitting => 'സമർപ്പിക്കുന്നു…';

  @override
  String get confirmAndSubmit => 'സ്ഥിരീകരിച്ച് സമർപ്പിക്കുക';

  @override
  String get backDraftPreserved => 'ഡ്രാഫ്റ്റ് സംരക്ഷിച്ചിരിക്കുന്നു';

  @override
  String get backToEdit => 'തിരുത്താൻ മടങ്ങുക';

  @override
  String get sampleExample => 'സാമ്പിൾ ഡെമോ ഉദാഹരണം';

  @override
  String get pendingSubmission => 'സമർപ്പിക്കാൻ ബാക്കിയുണ്ട്';

  @override
  String get appNameOptional => 'ആപ്പിൻ്റെ പേര് (ഓപ്ഷണൽ)';

  @override
  String get evidenceNotesOptional => 'തെളിവ് കുറിപ്പുകൾ (ഓപ്ഷണൽ)';

  @override
  String get descriptionTooShort => 'വിവരണം വളരെ ചെറുതാണ്.';

  @override
  String get reportLanguageLabel => 'റിപ്പോർട്ടിൻ്റെ ഭാഷ';

  @override
  String get englishLanguage => 'ഇംഗ്ലീഷ്';

  @override
  String get hindiLanguage => 'ഹിന്ദി';

  @override
  String get mixedLanguage => 'മിശ്ര ഭാഷ';

  @override
  String get incidentTypeLabel => 'സംഭവത്തിന്റെ തരം';

  @override
  String get supportCall => 'സപ്പോർട്ട് കോൾ';

  @override
  String get suspiciousMessage => 'സംശയാസ്പദമായ സന്ദേശം';

  @override
  String get mistakenReport => 'അബദ്ധത്തിൽ നൽകിയ റിപ്പോർട്ട്';

  @override
  String get otherIncident => 'മറ്റ് സംഭവം';

  @override
  String get optionalDeviceReview => 'ഓപ്ഷണൽ ഉപകരണ പരിശോധന';

  @override
  String get androidDeviceReview => 'Android ഉപകരണ പരിശോധന';

  @override
  String get iosDeviceReview => 'iOS ഉപകരണ പരിശോധന';

  @override
  String get allowOneCheck => 'ഒരു പരിശോധന അനുവദിക്കുക';

  @override
  String get checkExplanation => 'ഉപകരണ സുരക്ഷാ നില പരിശോധിക്കാൻ അനുവദിക്കുക.';

  @override
  String get cancelAction => 'റദ്ദാക്കുക';

  @override
  String get checkAndInclude => 'പരിശോധിച്ച് ഉൾപ്പെടുത്തുക';

  @override
  String get checking => 'പരിശോധിക്കുന്നു…';

  @override
  String get reviewDeviceCheck => 'ഉപകരണ പരിശോധന അവലോകനം ചെയ്യുക';

  @override
  String get removeObservation => 'നീക്കം ചെയ്യുക';

  @override
  String get detailTitle => 'റിപ്പോർട്ട് വിശദാംശങ്ങൾ';

  @override
  String get ticketDetails => 'ടിക്കറ്റ് വിശദാംശങ്ങൾ';

  @override
  String get refreshStatus => 'സ്റ്റാറ്റസ് പുതുക്കുക';

  @override
  String get latestUpdate => 'ഏറ്റവും പുതിയ വിവരങ്ങൾ';

  @override
  String get statusLabel => 'സ്റ്റാറ്റസ്';

  @override
  String get statusSubmitted => 'സമർപ്പിച്ചു';

  @override
  String get statusInReview => 'പരിശോധനയിലാണ്';

  @override
  String get statusAwaitingEmployee =>
      'ജീവനക്കാരൻ്റെ പ്രതികരണത്തിനായി കാത്തിരിക്കുന്നു';

  @override
  String get statusEscalated => 'ഉയർന്ന പരിശോധനയ്ക്കായി കൈമാറി';

  @override
  String get statusClosed => 'അടച്ചു';

  @override
  String get submittedAt => 'സമർപ്പിച്ചത്';

  @override
  String get updatedAt => 'അവസാനം പുതുക്കിയത്';

  @override
  String get timesInUtc => 'സമയങ്ങൾ UTC ഫോർമാറ്റിലാണ് നൽകിയിരിക്കുന്നത്.';

  @override
  String get helpTitle => 'സഹായം, സ്വകാര്യത, ക്രമീകരണങ്ങൾ';

  @override
  String get stayInControl => 'നിയന്ത്രണം നിങ്ങളുടെ കൈകളിലാണ്.';

  @override
  String get helpIntro =>
      'എന്താണ് പങ്കിടുന്നത്, സംഭരിക്കുന്നത്, പരിശോധിക്കുന്നത് എന്ന് മനസ്സിലാക്കുക.';

  @override
  String get reportExplained => 'നിങ്ങളുടെ റിപ്പോർട്ടിൻ്റെ വിശദീകരണം';

  @override
  String get demoConnection => 'ഡെമോ കണക്ഷൻ';

  @override
  String get openAppSettings => 'ഈ ആപ്പിൻ്റെ ക്രമീകരണങ്ങൾ തുറക്കുക';

  @override
  String get stepDescribe => 'വിവരിക്കുക';

  @override
  String get stepReview => 'പരിശോധിക്കുക';

  @override
  String get stepSubmit => 'സമർപ്പിക്കുക';

  @override
  String get submittedStatements => 'സമർപ്പിച്ച വിവരങ്ങൾ';

  @override
  String get employeeReported => 'ജീവനക്കാരൻ റിപ്പോർട്ട് ചെയ്തത്';

  @override
  String get descriptionLabel => 'വിവരണം';

  @override
  String get appNameLabel => 'ആപ്പിൻ്റെ പേര്';

  @override
  String get evidenceNotesLabel => 'തെളിവ് കുറിപ്പുകൾ';

  @override
  String get notSupplied => 'നൽകിയിട്ടില്ല';

  @override
  String get demoEmployeeIdentity => 'ഡെമോ ജീവനക്കാരന്റെ ഐഡന്റിറ്റി';

  @override
  String get optionalChecks => 'ഓപ്ഷണൽ പരിശോധനകൾ';

  @override
  String get deviceObserved => 'ഉപകരണ നിരീക്ഷണങ്ങൾ';

  @override
  String get noDeviceFacts => 'ഉപകരണ വിവരങ്ങൾ ലഭ്യമല്ല.';

  @override
  String get secureScreenLock => 'സുരക്ഷിത സ്ക്രീൻ ലോക്ക്';

  @override
  String get configured => 'ക്രമീകരിച്ചിട്ടുണ്ട്';

  @override
  String get notConfigured => 'ക്രമീകരിച്ചിട്ടില്ല';

  @override
  String get publicApiClientReported =>
      'പബ്ലിക് API ക്ലയൻ്റ് റിപ്പോർട്ട് ചെയ്തത്';

  @override
  String get checkedAt => 'പരിശോധിച്ച സമയം';

  @override
  String get observationDisclaimer =>
      'നിരീക്ഷണങ്ങൾ ഉപകരണത്തിന്റെ സുരക്ഷാ നിലയെ മാത്രമാണ് സൂചിപ്പിക്കുന്നത്.';

  @override
  String get helpStorage => 'സംഭരണവും സ്വകാര്യതയും';

  @override
  String get helpSettings => 'ക്രമീകരണങ്ങളും നിയന്ത്രണങ്ങളും';

  @override
  String get helpRoles => 'റോളുകളും ഉത്തരവാദിത്തങ്ങളും';

  @override
  String get settingsOpenError => 'ക്രമീകരണങ്ങൾ തുറക്കാനായില്ല.';

  @override
  String get apiAddressLabel => 'API വിലാസം';

  @override
  String get apiBuildHint => 'ബിൽഡ് പതിപ്പും API വിവരങ്ങളും';

  @override
  String get voiceWelcome => 'സംസാരിക്കാം.';

  @override
  String get voiceWelcomeHint =>
      'എന്താണ് സംഭവിച്ചതെന്ന് പറയൂ. സംസാരിക്കുകയോ ടൈപ്പ് ചെയ്യുകയോ ചെയ്യാം.';

  @override
  String get voiceAssistant => 'അനുവാച് സഹായി';

  @override
  String get voiceYou => 'നിങ്ങൾ';

  @override
  String get voiceReady => 'കേൾക്കാൻ തയ്യാറാണ്';

  @override
  String get voiceConnecting => 'ബന്ധിപ്പിക്കുന്നു…';

  @override
  String get voiceListening => 'കേൾക്കുന്നു';

  @override
  String get voiceThinking => 'ആലോചിക്കുന്നു…';

  @override
  String get voiceSpeaking => 'സംസാരിക്കുന്നു';

  @override
  String get voiceEnding => 'അവസാനിപ്പിക്കുന്നു…';

  @override
  String get voiceUnavailable => 'ശബ്ദസേവനം ലഭ്യമല്ല. ടൈപ്പ് ചെയ്യാം.';

  @override
  String get voicePartial => 'തത്സമയ പകർപ്പ്';

  @override
  String get voiceCorrect => 'പകർപ്പ് തിരുത്തുക';

  @override
  String get voiceUse => 'റിപ്പോർട്ടിൽ ചേർക്കുക';

  @override
  String get voiceDraft => 'റിപ്പോർട്ട് കരട് കാണുക';

  @override
  String get voiceStart => 'ശബ്ദം ആരംഭിക്കുക';

  @override
  String get voiceEnd => 'ശബ്ദം നിർത്തുക';

  @override
  String get voicePause => 'റെക്കോർഡിംഗ് നിർത്തുക';

  @override
  String get voiceApply => 'തിരുത്തൽ ഉപയോഗിക്കുക';

  @override
  String get voiceType => 'സന്ദേശം ടൈപ്പ് ചെയ്യുക';

  @override
  String get noReports => 'ഇതുവരെ റിപ്പോർട്ടുകളില്ല';

  @override
  String get reportHistoryHint =>
      'സമർപ്പിച്ച ടിക്കറ്റുകളും അവയുടെ ഏറ്റവും പുതിയ നിലയും ഇവിടെ കാണാം.';

  @override
  String get refreshReports => 'റിപ്പോർട്ടുകൾ പുതുക്കുക';

  @override
  String get tryAgain => 'വീണ്ടും ശ്രമിക്കുക';

  @override
  String get showReports => 'റിപ്പോർട്ടുകൾ കാണിക്കുക';

  @override
  String get callPrompt => 'എന്നെ വിളിച്ചയാൾ സ്വയം ഇങ്ങനെ പരിചയപ്പെടുത്തി';

  @override
  String get messagePrompt =>
      'എനിക്ക് ലഭിച്ച സന്ദേശത്തിൽ ഇങ്ങനെ ചെയ്യാൻ ആവശ്യപ്പെട്ടു';

  @override
  String get voiceLogoStart => 'അനുവാച് ലോഗോ ഉപയോഗിച്ച് ശബ്ദം തുടങ്ങുക';

  @override
  String get accessOverview => 'ആപ്പ് ആക്‌സസ് അവലോകനം';

  @override
  String get accessBriefing => 'ആക്‌സസിബിലിറ്റി സംഗ്രഹം';

  @override
  String get accessBriefingUnavailable =>
      'Gemini സംഗ്രഹം ഇവിടെ ലഭ്യമല്ല. ആപ്പുകളും ക്രമീകരണങ്ങളും ഉപകരണത്തിൽ കാണാം.';

  @override
  String get voiceStartupNotice =>
      'സാമ്പിൾ വിവരങ്ങൾ മാത്രം ഉപയോഗിക്കുക. Android-ൽ ശബ്ദം ആരംഭിക്കാനുള്ള ബട്ടൺ അമർത്തുമ്പോൾ റെക്കോർഡിങ് തുടങ്ങും. ശബ്ദം നിർത്തുകയോ ചെക്ക് സ്ക്രീൻ വിടുകയോ ചെയ്യുന്നതുവരെ മൈക്രോഫോൺ ഓഡിയോ റിപ്പോർട്ടിങ് സഹായിയിലേക്ക് അയയ്ക്കും.';

  @override
  String get chats => 'ചാറ്റുകൾ';

  @override
  String get newChat => 'പുതിയ ചാറ്റ്';

  @override
  String get reportsOverview => 'റിപ്പോർട്ടുകളുടെ അവലോകനം';

  @override
  String get reportCountsUnavailable => 'റിപ്പോർട്ടുകളുടെ എണ്ണം ലഭ്യമല്ല.';

  @override
  String get scamTips => 'തട്ടിപ്പ് തടയാനുള്ള നിർദേശങ്ങൾ';

  @override
  String get protectCodes =>
      'OTP, PIN എന്നിവ രഹസ്യമായി സൂക്ഷിക്കുക. കോഡ് ചോദിച്ചാൽ കോൾ അവസാനിപ്പിച്ച് സ്ഥാപനവുമായി നേരിട്ട് ബന്ധപ്പെടുക.';

  @override
  String get verifyRequests =>
      'ഉടൻ നടപടി എടുക്കാനോ ലിങ്ക് തുറക്കാനോ ആവശ്യപ്പെട്ടാൽ സ്ഥാപനത്തിന്റെ ഔദ്യോഗിക ആപ്പിലോ വെബ്‌സൈറ്റിലോ സ്ഥിരീകരിക്കുക.';

  @override
  String get reportFraudPrompt =>
      'ഇന്ത്യയിൽ സാമ്പത്തിക സൈബർ തട്ടിപ്പ് ഉണ്ടായാൽ ഉടൻ 1930-ൽ വിളിക്കുകയോ ഔദ്യോഗിക പോർട്ടലിൽ റിപ്പോർട്ട് ചെയ്യുകയോ ചെയ്യുക.';

  @override
  String get descriptionTranslation => 'വിവരണം വിവർത്തനം ചെയ്യുക';

  @override
  String get descriptionTranslationUnavailable =>
      'വിവർത്തനം ലഭ്യമല്ല. യഥാർഥ വിവരണം താഴെയുണ്ട്.';

  @override
  String get launcherApps => 'കാണുന്ന ആപ്പുകൾ';

  @override
  String get nonLauncherApps => 'കാണാത്ത ആപ്പുകൾ';

  @override
  String get appInventoryCoverage =>
      'Android കാണിക്കുന്ന ആപ്പുകൾ മാത്രമാണ് പട്ടികയിൽ. ഐക്കൺ ഇല്ലായ്മയോ അനുമതിയോ ദുരുപയോഗത്തിന്റെ തെളിവല്ല.';

  @override
  String get openAccessibilitySettings =>
      'Android ആക്‌സസിബിലിറ്റി ക്രമീകരണങ്ങൾ തുറക്കുക';

  @override
  String get systemApps => 'സിസ്റ്റം ആപ്പുകൾ';

  @override
  String get uncategorizedApps => 'വർഗീകരിക്കാത്ത ആപ്പുകൾ';

  @override
  String get noMatchingApps => 'പൊരുത്തപ്പെടുന്ന ആപ്പുകളില്ല.';

  @override
  String get otherPermissions => 'മറ്റ് അനുമതികൾ';

  @override
  String get uiReportUpdates => 'റിപ്പോർട്ട് അപ്‌ഡേറ്റുകൾ';

  @override
  String get uiRenameChat => 'ചാറ്റിന്റെ പേര് മാറ്റുക';

  @override
  String get uiDeleteChat => 'ചാറ്റ് ഡിലീറ്റ് ചെയ്യുക';

  @override
  String get uiDeleteChatConfirm => 'ഈ ചാറ്റ് ഡിലീറ്റ് ചെയ്യണോ?';

  @override
  String get uiReportingTranscript => 'റിപ്പോർട്ടിംഗ് ട്രാൻസ്ക്രിപ്റ്റ്';

  @override
  String get uiReportingAssistant => 'റിപ്പോർട്ടിംഗ് അസിസ്റ്റന്റ്';

  @override
  String get uiEmployee => 'എംപ്ലോയി';

  @override
  String get uiRemainingQuestions => 'ബാക്കിയുള്ള ചോദ്യങ്ങൾ';

  @override
  String get uiAskingAssistant =>
      'റിപ്പോർട്ടിംഗ് അസിസ്റ്റന്റിനോട് ചോദിക്കുന്നു…';

  @override
  String get uiAskAssistant => 'റിപ്പോർട്ടിംഗ് അസിസ്റ്റന്റിനോട് ചോദിക്കുക';

  @override
  String get uiIncludedLockCheck =>
      'ഉൾപ്പെടുത്തിയിട്ടുള്ള പരിശോധന: സുരക്ഷിതമായ സ്ക്രീൻ ലോക്ക്';

  @override
  String get uiReviewDeviceQuestion => 'ഡിവൈസ് സെറ്റിംഗ്സ് പരിശോധിക്കണോ?';

  @override
  String get uiReviewDeviceExplain =>
      'Anuvach നിങ്ങളുടെ സ്ക്രീൻ ലോക്കും ഓണാക്കിയിട്ടുള്ള accessibility സർവീസുകളും പരിശോധിക്കും. വിവരങ്ങൾ ഈ ഡിവൈസിൽ തന്നെ സൂക്ഷിക്കുന്നതാണ്.';

  @override
  String get uiReviewSettings => 'സെറ്റിംഗ്സ് പരിശോധിക്കുക';

  @override
  String get uiAttachmentIncluded =>
      'ഈ മെസ്സേജ് അയക്കുമ്പോൾ ഇതും ഉൾപ്പെടുത്തും';

  @override
  String get uiRetryVoice => 'വോയ്സ് വീണ്ടും ശ്രമിക്കുക';

  @override
  String get uiAttachFile => 'ഒരു ഫയൽ അറ്റാച്ച് ചെയ്യുക';

  @override
  String get uiAttachmentQuestion =>
      'ഈ അറ്റാച്ച്‌മെന്റിൽ ഞാൻ എന്താണ് ശ്രദ്ധിക്കേണ്ടത്?';

  @override
  String get uiBriefingHint =>
      'നിങ്ങൾക്ക് പരിചയമില്ലാത്ത എന്തെങ്കിലും മാറ്റങ്ങൾ ഉണ്ടോ എന്ന് അറിയാൻ സ്ക്രീൻ ലോക്കും accessibility സർവീസുകളും പരിശോധിക്കുക.';

  @override
  String get uiReviewDeviceSettings => 'ഡിവൈസ് സെറ്റിംഗ്സ് പരിശോധിക്കുക';

  @override
  String get uiAppsView => 'ആപ്പുകൾ കാണുക';

  @override
  String get uiSensitivePermissions => 'സെൻസിറ്റീവ് പെർമിഷനുകൾ';

  @override
  String get uiVisibleAppsExplore =>
      'കാണാൻ കഴിയുന്ന ആപ്പുകൾ · കൂടുതൽ വിവരങ്ങൾക്ക് ടാപ്പ് ചെയ്യുക';

  @override
  String get uiCountsGranted =>
      'നൽകിയിട്ടുള്ള പെർമിഷനുകളുടെ എണ്ണമാണിത് കാണിക്കുന്നത്.';

  @override
  String get uiNotObserved => 'കണ്ടെത്തിയിട്ടില്ല';

  @override
  String get uiShowMoreApps => 'കൂടുതൽ ആപ്പുകൾ കാണിക്കുക';

  @override
  String get uiCamera => 'ക്യാമറ';

  @override
  String get uiMicrophone => 'മൈക്രോഫോൺ';

  @override
  String get uiLocation => 'ലൊക്കേഷൻ';

  @override
  String get uiContacts => 'കോൺടാക്റ്റുകൾ';

  @override
  String get uiMessages => 'മെസ്സേജുകൾ';

  @override
  String get uiCyberCrimePortal => 'National Cyber Crime Reporting Portal';

  @override
  String get uiLivePreview => 'ലൈവ് പ്രിവ്യൂ';

  @override
  String get uiAssistant => 'അസിസ്റ്റന്റ്';

  @override
  String get uiSignInTagline =>
      'സുരക്ഷാ നിർദ്ദേശങ്ങൾ നേടുകയും പ്രശ്നങ്ങൾ റിപ്പോർട്ട് ചെയ്യുകയും ചെയ്യുക.';

  @override
  String get uiSignInGoogle => 'Google ഉപയോഗിച്ച് സൈൻ ഇൻ ചെയ്യുക';

  @override
  String get uiHideDemoSignIn => 'ഡെമോ സൈൻ ഇൻ മറയ്ക്കുക';

  @override
  String get uiShowDemoSignIn => 'Firebase ഡെമോ സൈൻ ഇൻ';

  @override
  String get uiEmail => 'ഇമെയിൽ';

  @override
  String get uiPassword => 'പാസ്‌വേഡ്';

  @override
  String get uiSignInDemo => 'ഡെമോയിലേക്ക് സൈൻ ഇൻ ചെയ്യുക';

  @override
  String get msgGoogleSignInUnavailable =>
      'Google സൈൻ ഇൻ ലഭ്യമല്ല. Firebase ഡെമോ സൈൻ ഇൻ ഉപയോഗിക്കുക അല്ലെങ്കിൽ അഡ്മിനിസ്ട്രേറ്ററെ ബന്ധപ്പെടുക.';

  @override
  String get msgSignInFailed =>
      'സൈൻ ഇൻ ചെയ്യാൻ കഴിഞ്ഞില്ല. നിങ്ങളുടെ ഡെമോ അക്കൗണ്ട് വിവരങ്ങൾ പരിശോധിക്കുക.';

  @override
  String get msgAssistantUnavailable =>
      'റിപ്പോർട്ടിംഗ് അസിസ്റ്റന്റ് ലഭ്യമല്ല. നിങ്ങൾക്ക് ടെക്സ്റ്റ് ഉപയോഗിച്ച് തുടരാവുന്നതാണ്.';

  @override
  String get msgFinishPending =>
      'ഈ റിപ്പോർട്ടിലേക്ക് കൂടുതൽ ചേർക്കുന്നതിന് മുൻപ് ബാക്കിയുള്ള സമർപ്പണം പൂർത്തിയാക്കുക.';

  @override
  String get msgShortenDraft =>
      'ഈ സ്റ്റേറ്റ്‌മെന്റ് ചേർക്കുന്നതിന് മുൻപ് നിലവിലെ റിപ്പോർട്ട് ഡ്രാഫ്റ്റ് ചുരുക്കുക.';

  @override
  String get msgFinishPendingVoice =>
      'വോയ്‌സ് ഡ്രാഫ്റ്റ് ചേർക്കുന്നതിന് മുൻപ് ബാക്കിയുള്ള സബ്മിഷൻ പൂർത്തിയാക്കുക.';

  @override
  String get msgShortenVoiceDraft =>
      'വോയ്‌സ് ഡ്രാഫ്റ്റ് ചേർക്കുന്നതിന് മുൻപ് നിലവിലുള്ള ഡ്രാഫ്റ്റ് ചുരുക്കുക.';

  @override
  String get msgDraftUnreadable =>
      'സേവ് ചെയ്ത ഡ്രാഫ്റ്റ് വായിക്കാൻ കഴിഞ്ഞില്ല. ദയവായി വിവരങ്ങൾ വീണ്ടും നൽകുക.';

  @override
  String get msgDraftNotSaved =>
      'ഡ്രാഫ്റ്റ് ഈ ഡിവൈസിൽ സേവ് ചെയ്യാൻ കഴിഞ്ഞില്ല.';

  @override
  String get msgChatNotSaved => 'ചാറ്റ് ഈ ഡിവൈസിൽ സേവ് ചെയ്യാൻ കഴിഞ്ഞില്ല.';

  @override
  String get msgReviewFirst => 'ആദ്യം ഈ റിപ്പോർട്ട് പരിശോധിച്ച് ഉറപ്പാക്കുക.';

  @override
  String get msgCleanupFailed =>
      'ടിക്കറ്റ് സേവ് ചെയ്തു, എന്നാൽ ലോക്കൽ ഡ്രാഫ്റ്റ് നീക്കം ചെയ്യാൻ കഴിഞ്ഞില്ല. വീണ്ടും ശ്രമിക്കാവുന്നതാണ്.';

  @override
  String get msgNetwork =>
      'റിക്വസ്റ്റ് പൂർത്തിയാക്കാൻ കഴിഞ്ഞില്ല. നിങ്ങളുടെ ഡ്രാഫ്റ്റ് സുരക്ഷിതമാണ്. കണക്ഷൻ പരിശോധിച്ച് വീണ്ടും ശ്രമിക്കുക.';

  @override
  String get msgRequestFailed =>
      'റിക്വസ്റ്റ് പരാജയപ്പെട്ടു. നിങ്ങളുടെ ഡ്രാഫ്റ്റ് സുരക്ഷിതമാണ്.';

  @override
  String get msgCheckUnavailable => 'പരിശോധന ലഭ്യമല്ല.';

  @override
  String get msgAttachmentType =>
      '8 MB വരെയുള്ള ഇമേജ്, വീഡിയോ അല്ലെങ്കിൽ PDF തിരഞ്ഞെടുക്കുക.';

  @override
  String get msgFileOpen => 'തിരഞ്ഞെടുത്ത ഫയൽ തുറക്കാൻ കഴിഞ്ഞില്ല.';

  @override
  String get msgAttachmentSend =>
      'അറ്റാച്ച്‌മെന്റ് അയക്കാൻ കഴിഞ്ഞില്ല. വീണ്ടും ശ്രമിക്കുക.';

  @override
  String get msgDeviceAndroidOnly =>
      'ഡിവൈസ് സെറ്റിംഗ്സ് പരിശോധന Android-ൽ ലഭ്യമാണ്.';

  @override
  String get msgDeviceCanceled => 'ഡിവൈസ് സെറ്റിംഗ്സ് പരിശോധന റദ്ദാക്കി.';

  @override
  String get msgDeviceUnavailable =>
      'ഡിവൈസ് സെറ്റിംഗ്സ് ലഭ്യമല്ല. Android Settings-ൽ ഇവ പരിശോധിക്കുക.';

  @override
  String get msgLockOn => 'സുരക്ഷിതമായ സ്‌ക്രീൻ ലോക്ക് സെറ്റ് ചെയ്തിട്ടുണ്ട്.';

  @override
  String get msgLockOff =>
      'ഈ ഡിവൈസ് സുരക്ഷിതമാക്കാൻ Android Settings-ൽ PIN, പാറ്റേൺ അല്ലെങ്കിൽ പാസ്‌വേഡ് സെറ്റ് ചെയ്യുക.';

  @override
  String get msgNoServices =>
      'പ്രവർത്തനക്ഷമമായ accessibility services ഒന്നും Android-ൽ കണ്ടെത്തിയില്ല.';

  @override
  String get msgServicesOn => 'പ്രവർത്തനക്ഷമമായ accessibility services:';

  @override
  String get msgServiceBoth =>
      'സ്‌ക്രീനിലെ വിവരങ്ങൾ വായിക്കാനും ജെസ്റ്ററുകൾ ചെയ്യാനും കഴിയും.';

  @override
  String get msgServiceRead => 'സ്‌ക്രീനിലെ വിവരങ്ങൾ വായിക്കാൻ കഴിയും.';

  @override
  String get msgServiceGesture => 'ജെസ്റ്ററുകൾ ചെയ്യാൻ കഴിയും.';

  @override
  String get msgReviewServices =>
      'Settings → Accessibility എന്നതിൽ പരിചിതമല്ലാത്ത സർവീസുകൾ പരിശോധിക്കുക, പ്രത്യേകിച്ചും സ്‌ക്രീനിലെ വിവരങ്ങൾ വായിക്കാനോ ജെസ്റ്ററുകൾ ചെയ്യാനോ കഴിയുന്നവ. നിങ്ങൾ സ്ഥിരമായി ഉപയോഗിക്കുന്നവ നിലനിർത്താം.';

  @override
  String get msgBriefingLimits =>
      'ഈ പരിശോധനകൾ സ്‌ക്രീൻ ലോക്കും accessibility-യും മാത്രമേ ഉൾക്കൊള്ളുന്നുള്ളൂ. ഒരു സർവീസ് ഓൺ ആയിരിക്കുന്നത് കൊണ്ട് മാത്രം ദുരുപയോഗം നടന്നു എന്ന് അർത്ഥമില്ല.';

  @override
  String get msgVoiceFinishing => 'വോയ്‌സ് പൂർത്തിയാക്കുന്നു…';

  @override
  String get msgVoiceStopped => 'വോയ്‌സ് നിർത്തി.';

  @override
  String get msgVoicePaused =>
      'വോയ്‌സ് താൽക്കാലികമായി നിർത്തി. വീണ്ടും ആരംഭിക്കുകയോ ടെക്‌സ്റ്റ് ഉപയോഗിച്ച് തുടരുകയോ ചെയ്യാം.';

  @override
  String get msgVoiceLiveTimeout => 'ലൈവ് വോയ്‌സ് ടൈം ഔട്ടായി.';

  @override
  String get msgVoicePartial =>
      'വോയ്‌സ് വിച്ഛേദിക്കപ്പെട്ടു. ഭാഗികമായ മറുപടി ടെക്‌സ്റ്റായി കാണിച്ചിരിക്കുന്നു.';

  @override
  String get msgVoiceConnecting => 'വോയ്‌സുമായി കണക്റ്റ് ചെയ്യുന്നു…';

  @override
  String get msgVoiceConnTimeout => 'വോയ്‌സ് കണക്ഷൻ ടൈം ഔട്ടായി.';

  @override
  String get msgVoiceDisconnected => 'വോയ്‌സ് വിച്ഛേദിക്കപ്പെട്ടു.';

  @override
  String get msgVoiceUnavailableShort => 'വോയ്‌സ് ലഭ്യമല്ല.';

  @override
  String get msgVoiceUnavailableText =>
      'വോയ്‌സ് ലഭ്യമല്ല. മറുപടി ടെക്‌സ്റ്റായി കാണിച്ചിരിക്കുന്നു.';

  @override
  String get msgMicStopped =>
      'മൈക്രോഫോൺ നിർത്തി. വീണ്ടും ആരംഭിക്കുകയോ ടെക്‌സ്റ്റ് ഉപയോഗിച്ച് തുടരുകയോ ചെയ്യാം.';

  @override
  String get msgMicUnavailable =>
      'മൈക്രോഫോൺ ലഭ്യമല്ല. ടെക്‌സ്റ്റ് ഉപയോഗിച്ച് തുടരുക.';

  @override
  String get msgVoiceReplyTimeout =>
      'വോയ്‌സ് മറുപടി ടൈം ഔട്ടായി. ദയവായി വീണ്ടും ശ്രമിക്കുക.';

  @override
  String get msgVoiceNoAudio =>
      'വോയ്‌സ് ഓഡിയോ ലഭ്യമല്ല. മറുപടി ടെക്‌സ്റ്റായി കാണിച്ചിരിക്കുന്നു.';

  @override
  String get msgVoiceInterrupted => 'വോയ്‌സിന് തടസ്സം നേരിട്ടു.';

  @override
  String get msgPlaybackFailed =>
      'വോയ്‌സ് പ്ലേബാക്ക് പരാജയപ്പെട്ടു. സാധ്യമെങ്കിൽ മറുപടി ടെക്‌സ്റ്റായി കാണിക്കാം.';

  @override
  String get msgVoiceReviewDraft =>
      'വോയ്‌സ് നിർത്തി. നിങ്ങളുടെ ടിക്കറ്റ് ഡ്രാഫ്റ്റ് പരിശോധിക്കുക.';

  @override
  String get msgVoiceReviewStatements =>
      'വോയ്‌സ് നിർത്തി. രേഖപ്പെടുത്തിയ വിവരങ്ങൾ പരിശോധിക്കുക.';

  @override
  String get msgMicStoppedText =>
      'മൈക്രോഫോൺ നിർത്തി. ടെക്‌സ്റ്റ് ഉപയോഗിച്ച് തുടരുക.';

  @override
  String get msgVoiceContinue =>
      'വോയ്‌സ് നിന്നുപോയി. ടെക്സ്റ്റ് വഴി തുടരുകയോ വീണ്ടും ആരംഭിക്കുകയോ ചെയ്യാം.';

  @override
  String get msgAttachmentAnswered =>
      'ഈ അറ്റാച്ച്‌മെന്റിന് ടെക്സ്റ്റിൽ മറുപടി നൽകിയിട്ടുണ്ട്. നിങ്ങൾക്ക് വോയ്‌സ് വഴി തുടരാവുന്നതാണ്.';

  @override
  String get msgImageInterrupted =>
      'ചിത്രത്തിനുള്ള മറുപടി പൂർത്തിയാകുന്നതിന് മുൻപ് വോയ്‌സ് നിന്നുപോയി. വീണ്ടും ശ്രമിക്കാൻ ചിത്രം ഒന്നുകൂടി അറ്റാച്ച് ചെയ്യുക.';

  @override
  String get msgReplyFailed =>
      'മറുപടി നൽകാൻ സാധിച്ചില്ല. വോയ്‌സ് വീണ്ടും ശ്രമിക്കുകയോ മെസ്സേജ് വീണ്ടും അയക്കുകയോ ചെയ്യുക.';

  @override
  String get msgVoiceExpired =>
      'വോയ്‌സ് സെഷന്റെ കാലാവധി കഴിഞ്ഞു. വീണ്ടും ആരംഭിക്കുകയോ ടെക്സ്റ്റ് വഴി തുടരുകയോ ചെയ്യാം.';

  @override
  String get msgVoiceDisconnectedRetry =>
      'വോയ്‌സ് കണക്ഷൻ വിച്ഛേദിക്കപ്പെട്ടു. വീണ്ടും ആരംഭിക്കുകയോ ടെക്സ്റ്റ് വഴി തുടരുകയോ ചെയ്യാം.';

  @override
  String get msgVoiceServiceError =>
      'വോയ്‌സ് സർവീസിന് മറുപടി പൂർത്തിയാക്കാൻ സാധിച്ചില്ല.';

  @override
  String get msgLanguageChanged =>
      'ഭാഷ മാറ്റിയിരിക്കുന്നു. പുതിയൊരു വോയ്‌സ് സെഷൻ ആരംഭിക്കുകയോ ടെക്സ്റ്റ് വഴി തുടരുകയോ ചെയ്യാം.';

  @override
  String get uiChooseLanguage => 'നിങ്ങളുടെ ഭാഷ തിരഞ്ഞെടുക്കുക';

  @override
  String get uiAssistantVoice => 'സഹായിയുടെ ശബ്ദം';

  @override
  String get uiVoiceFemale => 'സ്ത്രീ';

  @override
  String get uiVoiceMale => 'പുരുഷൻ';

  @override
  String get profileTitle => 'പ്രൊഫൈൽ';

  @override
  String get profileMyReports => 'എന്റെ റിപ്പോർട്ടുകൾ';

  @override
  String get profileWorkDetails => 'ജോലി വിവരങ്ങൾ';

  @override
  String get profileNotice =>
      'ഈ ഉപകരണത്തിൽ സേവ് ചെയ്തിരിക്കുന്നു. നിങ്ങളുടെ ഡിപ്പാർട്ട്‌മെന്റ്, ജോലിസ്ഥലം, ജോലി തസ്തിക, ഉപകരണം എന്നിവ AI അസിസ്റ്റന്റുമായി പങ്കിടുകയും നിങ്ങൾ സമർപ്പിക്കുന്ന റിപ്പോർട്ടുകളിൽ ചേർക്കുകയും ചെയ്യും. നിങ്ങളുടെ പേര് ഇതിൽ ഉൾപ്പെടില്ല.';

  @override
  String get profileName => 'പേര്';

  @override
  String get profileDepartment => 'ഡിപ്പാർട്ട്‌മെന്റ്';

  @override
  String get profileLocation => 'ജോലിസ്ഥലം';

  @override
  String get profileJobRole => 'ജോലി തസ്തിക';

  @override
  String get profileDevice => 'ജോലി ഉപകരണം';

  @override
  String get profileSave => 'പ്രൊഫൈൽ സേവ് ചെയ്യുക';

  @override
  String get profileSaved => 'പ്രൊഫൈൽ സേവ് ചെയ്തു.';

  @override
  String get profileNotSaved => 'ഈ ഉപകരണത്തിൽ പ്രൊഫൈൽ സേവ് ചെയ്യാനായില്ല.';

  @override
  String get profileSignOut => 'സൈൻ ഔട്ട്';

  @override
  String get profileSignOutFailed =>
      'സൈൻ ഔട്ട് ചെയ്യാനായില്ല. വീണ്ടും ശ്രമിക്കുക.';
}

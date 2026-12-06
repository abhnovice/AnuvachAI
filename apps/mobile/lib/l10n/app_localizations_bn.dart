// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Bengali Bangla (`bn`).
class AppLocalizationsBn extends AppLocalizations {
  AppLocalizationsBn([String locale = 'bn']) : super(locale);

  @override
  String get unknown => 'অজানা';

  @override
  String get check => 'পরীক্ষা';

  @override
  String get reports => 'রিপোর্ট';

  @override
  String get apps => 'অ্যাক্সেস';

  @override
  String get settings => 'সেটিংস';

  @override
  String get language => 'ভাষা';

  @override
  String get theme => 'চেহারা';

  @override
  String get system => 'সিস্টেম';

  @override
  String get light => 'হালকা';

  @override
  String get dark => 'গাঢ়';

  @override
  String get message => 'বার্তা';

  @override
  String get send => 'পাঠান';

  @override
  String get start => 'মাইক্রোফোন চালু করুন';

  @override
  String get stop => 'মাইক্রোফোন বন্ধ করুন';

  @override
  String get local => 'মাইক্রোফোন চালু · অডিও সংরক্ষণ বা পাঠানো হয় না';

  @override
  String get soon => 'AI কথোপকথন পরে আসছে';

  @override
  String get scan => 'অ্যাপ পর্যালোচনা';

  @override
  String get search => 'অ্যাপ খুঁজুন';

  @override
  String get permissions => 'অনুমতি';

  @override
  String get granted => 'অনুমোদিত';

  @override
  String get notGranted => 'অনুমোদিত নয়';

  @override
  String get openSettings => 'সেটিংস খুলুন';

  @override
  String get unavailable => 'iOS-এ উপলব্ধ নয়';

  @override
  String get micDenied => 'মাইক্রোফোনের অনুমতি দেওয়া হয়নি।';

  @override
  String get micUnavailable => 'মাইক্রোফোন উপলব্ধ নয়।';

  @override
  String get iosGuide => 'iOS সেটিংসে অনুমতি দেখুন।';

  @override
  String get visibilityNote =>
      'শুধু দৃশ্যমান লঞ্চার অ্যাপ · অনুমতি ব্যবহার প্রমাণ করে না।';

  @override
  String welcomeName(String name) {
    return 'নমস্কার, $name';
  }

  @override
  String reportCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countটি রিপোর্ট',
      one: '১টি রিপোর্ট',
      zero: 'কোনো রিপোর্ট নেই',
    );
    return '$_temp0';
  }

  @override
  String get accessUnavailable => 'অ্যাপ লোড করা যায়নি।';

  @override
  String get settingsUnavailable => 'সেটিংস খোলা যায়নি।';

  @override
  String get consentEyebrow => 'গোপনীয়তা ও সম্মতি';

  @override
  String get consentHeadline => 'রিপোর্ট করার আগে পর্যালোচনা করুন';

  @override
  String get consentIntro =>
      'আপনার রিপোর্ট কর্মী সুরক্ষা দলের কাছে পৌঁছাবে। কী শেয়ার করা হচ্ছে তা দেখে নিন।';

  @override
  String get consentWordsTitle => 'আপনার বক্তব্য';

  @override
  String get consentWordsText =>
      'আপনার প্রদত্ত বিবরণ এবং প্রমাণ নোট শেয়ার করা হবে।';

  @override
  String get consentChoiceTitle => 'আপনার পছন্দ';

  @override
  String get consentChoiceText =>
      'ডিভাইস পরীক্ষা ঐচ্ছিক এবং আপনার অনুমতি পেলেই অন্তর্ভুক্ত করা হয়।';

  @override
  String get consentStorageTitle => 'আপনার তথ্য যেখানে যায়';

  @override
  String get consentStorageText =>
      'ড্রাফট এবং আপনার প্রোফাইল এই ডিভাইসে সংরক্ষিত থাকে। আপনি অ্যাসিস্ট্যান্টকে যা বলেন এবং আপনার সংরক্ষিত কাজের বিবরণ Google Gemini দ্বারা প্রসেস করা হয়। আপনার জমা দেওয়া রিপোর্ট অ্যাডমিনিস্ট্রেটরদের পর্যালোচনার জন্য Anuvach সার্ভারে সংরক্ষিত থাকে।';

  @override
  String get consentNotice =>
      'জমা দেওয়ার মাধ্যমে, আপনি নীতি উদ্ধৃতি এবং রিপোর্টিং নির্দেশিকা মেনে নিচ্ছেন।';

  @override
  String get consentContinue => 'চালিয়ে যান';

  @override
  String get describeIncident => 'ঘটনার বিবরণ দিন';

  @override
  String get whatHappened => 'কী ঘটেছিল?';

  @override
  String get reviewReport => 'রিপোর্ট পর্যালোচনা করুন';

  @override
  String get reviewBeforeSending => 'পাঠানোর আগে পর্যালোচনা করুন';

  @override
  String get reviewFactsDescription =>
      'আপনার প্রবেশ করানো বিবরণ এবং ঐচ্ছিক পরীক্ষা নিচে তালিকাভুক্ত করা হয়েছে।';

  @override
  String get reviewConfirmationIncluded => 'নিশ্চিতকরণ অন্তর্ভুক্ত রয়েছে';

  @override
  String get reviewConfirmFacts =>
      'আমি এই তথ্য পর্যালোচনা করেছি এবং নিশ্চিত করছি।';

  @override
  String get submitting => 'জমা দেওয়া হচ্ছে…';

  @override
  String get confirmAndSubmit => 'নিশ্চিত করুন এবং জমা দিন';

  @override
  String get backDraftPreserved => 'খসড়া সংরক্ষিত আছে';

  @override
  String get backToEdit => 'সম্পাদনায় ফিরে যান';

  @override
  String get sampleExample => 'নমুনা প্রদর্শনী উদাহরণ';

  @override
  String get pendingSubmission => 'জমা দেওয়া বাকি আছে';

  @override
  String get appNameOptional => 'অ্যাপের নাম (ঐচ্ছিক)';

  @override
  String get evidenceNotesOptional => 'প্রমাণ নোট (ঐচ্ছিক)';

  @override
  String get descriptionTooShort => 'বিবরণটি খুব সংক্ষিপ্ত।';

  @override
  String get reportLanguageLabel => 'রিপোর্টের ভাষা';

  @override
  String get englishLanguage => 'ইংরেজি';

  @override
  String get hindiLanguage => 'হিন্দি';

  @override
  String get mixedLanguage => 'মিশ্র ভাষা';

  @override
  String get incidentTypeLabel => 'ঘটনার ধরন';

  @override
  String get supportCall => 'সাপোর্ট কল';

  @override
  String get suspiciousMessage => 'সন্দেহজনক বার্তা';

  @override
  String get mistakenReport => 'ভুলবশত রিপোর্ট';

  @override
  String get otherIncident => 'অন্যান্য ঘটনা';

  @override
  String get optionalDeviceReview => 'ঐচ্ছিক ডিভাইস পর্যালোচনা';

  @override
  String get androidDeviceReview => 'Android ডিভাইস পর্যালোচনা';

  @override
  String get iosDeviceReview => 'iOS ডিভাইস পর্যালোচনা';

  @override
  String get allowOneCheck => 'একটি পরীক্ষা করার অনুমতি দিন';

  @override
  String get checkExplanation =>
      'ডিভাইসের সুরক্ষা অবস্থা যাচাই করার অনুমতি দিন।';

  @override
  String get cancelAction => 'বাতিল করুন';

  @override
  String get checkAndInclude => 'পরীক্ষা করুন এবং অন্তর্ভুক্ত করুন';

  @override
  String get checking => 'পরীক্ষা করা হচ্ছে…';

  @override
  String get reviewDeviceCheck => 'ডিভাইস পরীক্ষা পর্যালোচনা';

  @override
  String get removeObservation => 'পর্যবেক্ষণ সরান';

  @override
  String get detailTitle => 'রিপোর্টের বিবরণ';

  @override
  String get ticketDetails => 'টিকিটের বিবরণ';

  @override
  String get refreshStatus => 'স্ট্যাটাস রিফ্রেশ করুন';

  @override
  String get latestUpdate => 'সর্বশেষ আপডেট';

  @override
  String get statusLabel => 'স্ট্যাটাস';

  @override
  String get statusSubmitted => 'জমা দেওয়া হয়েছে';

  @override
  String get statusInReview => 'পর্যালোচনাধীন';

  @override
  String get statusAwaitingEmployee => 'কর্মীর প্রতিক্রিয়ার জন্য প্রতীক্ষারত';

  @override
  String get statusEscalated => 'উচ্চতর পর্যালোচনায় পাঠানো হয়েছে';

  @override
  String get statusClosed => 'বন্ধ করা হয়েছে';

  @override
  String get submittedAt => 'জমা দেওয়ার সময়';

  @override
  String get updatedAt => 'আপডেটের সময়';

  @override
  String get timesInUtc => 'সময় UTC ফরম্যাটে দেখানো হয়েছে।';

  @override
  String get helpTitle => 'সহায়তা, গোপনীয়তা এবং সেটিংস';

  @override
  String get stayInControl => 'নিয়ন্ত্রণ আপনার হাতে।';

  @override
  String get helpIntro =>
      'কী শেয়ার করা হয়, কী সংরক্ষিত হয় এবং এই পর্যায়ে কী পর্যালোচনা করা যায় তা জানুন।';

  @override
  String get reportExplained => 'আপনার রিপোর্টের ব্যাখ্যা';

  @override
  String get demoConnection => 'ডেমো সংযোগ';

  @override
  String get openAppSettings => 'এই অ্যাপের সেটিংস খুলুন';

  @override
  String get stepDescribe => 'বিবরণ';

  @override
  String get stepReview => 'পর্যালোচনা';

  @override
  String get stepSubmit => 'জমা দিন';

  @override
  String get submittedStatements => 'জমা দেওয়া বক্তব্য';

  @override
  String get employeeReported => 'কর্মী দ্বারা রিপোর্ট করা';

  @override
  String get descriptionLabel => 'বিবরণ';

  @override
  String get appNameLabel => 'অ্যাপের নাম';

  @override
  String get evidenceNotesLabel => 'প্রমাণ নোট';

  @override
  String get notSupplied => 'প্রদান করা হয়নি';

  @override
  String get demoEmployeeIdentity => 'ডেমো কর্মীর পরিচয়';

  @override
  String get optionalChecks => 'ঐচ্ছিক পরীক্ষা';

  @override
  String get deviceObserved => 'ডিভাইস পর্যবেক্ষণ';

  @override
  String get noDeviceFacts => 'কোনো ডিভাইস তথ্য উপলব্ধ নেই।';

  @override
  String get secureScreenLock => 'সুরক্ষিত স্ক্রিন লক';

  @override
  String get configured => 'কনফিগার করা আছে';

  @override
  String get notConfigured => 'কনফিগার করা নেই';

  @override
  String get publicApiClientReported => 'পাবলিক API ক্লায়েন্ট রিপোর্ট করেছে';

  @override
  String get checkedAt => 'পরীক্ষার সময়';

  @override
  String get observationDisclaimer =>
      'পর্যবেক্ষণগুলি শুধুমাত্র ডিভাইসের সুরক্ষা অবস্থা নির্দেশ করে।';

  @override
  String get helpStorage => 'সঞ্চয়স্থান ও গোপনীয়তা';

  @override
  String get helpSettings => 'সেটিংস ও নিয়ন্ত্রণ';

  @override
  String get helpRoles => 'ভূমিকা ও দায়িত্ব';

  @override
  String get settingsOpenError => 'সেটিংস খোলা যায়নি।';

  @override
  String get apiAddressLabel => 'API ঠিকানা';

  @override
  String get apiBuildHint => 'বিল্ড সংস্করণ এবং API তথ্য';

  @override
  String get voiceWelcome => 'চলুন কথা বলি।';

  @override
  String get voiceWelcomeHint => 'কী ঘটেছে বলুন। বলতে বা লিখতে পারেন।';

  @override
  String get voiceAssistant => 'অনুবাচ সহকারী';

  @override
  String get voiceYou => 'আপনি';

  @override
  String get voiceReady => 'শুনতে প্রস্তুত';

  @override
  String get voiceConnecting => 'সংযোগ হচ্ছে…';

  @override
  String get voiceListening => 'শুনছে';

  @override
  String get voiceThinking => 'ভাবছে…';

  @override
  String get voiceSpeaking => 'বলছে';

  @override
  String get voiceEnding => 'শেষ করছে…';

  @override
  String get voiceUnavailable => 'ভয়েস উপলব্ধ নয়। আপনি লিখতে পারেন।';

  @override
  String get voicePartial => 'সরাসরি প্রতিলিপি';

  @override
  String get voiceCorrect => 'প্রতিলিপি সংশোধন করুন';

  @override
  String get voiceUse => 'রিপোর্টে যোগ করুন';

  @override
  String get voiceDraft => 'রিপোর্টের খসড়া দেখুন';

  @override
  String get voiceStart => 'ভয়েস চালু করুন';

  @override
  String get voiceEnd => 'ভয়েস বন্ধ করুন';

  @override
  String get voicePause => 'রেকর্ডিং বন্ধ করুন';

  @override
  String get voiceApply => 'সংশোধন প্রয়োগ করুন';

  @override
  String get voiceType => 'বার্তা লিখুন';

  @override
  String get noReports => 'এখনো কোনো রিপোর্ট নেই';

  @override
  String get reportHistoryHint =>
      'জমা দেওয়া টিকিট ও তাদের সর্বশেষ অবস্থা এখানে দেখা যাবে।';

  @override
  String get refreshReports => 'রিপোর্ট রিফ্রেশ করুন';

  @override
  String get tryAgain => 'আবার চেষ্টা করুন';

  @override
  String get showReports => 'রিপোর্ট দেখান';

  @override
  String get callPrompt =>
      'যিনি আমাকে ফোন করেছিলেন তিনি নিজের পরিচয় দিয়েছিলেন';

  @override
  String get messagePrompt => 'আমি একটি বার্তা পেয়েছি যেখানে আমাকে বলা হয়েছে';

  @override
  String get voiceLogoStart => 'অনুবাচ লোগো দিয়ে ভয়েস চালু করুন';

  @override
  String get accessOverview => 'অ্যাপ অ্যাক্সেসের সারাংশ';

  @override
  String get accessBriefing => 'অ্যাক্সেসিবিলিটি সারাংশ';

  @override
  String get accessBriefingUnavailable =>
      'Gemini সারাংশ এখানে পাওয়া যায় না। অ্যাপ ও সেটিংস ডিভাইসেই দেখা যায়।';

  @override
  String get voiceStartupNotice =>
      'শুধু নমুনা তথ্য ব্যবহার করুন। Android-এ ভয়েস চালু করার বোতামে ট্যাপ করলে রেকর্ডিং শুরু হয়। ভয়েস বন্ধ করা বা চেক ছেড়ে যাওয়ার আগ পর্যন্ত মাইক্রোফোনের অডিও রিপোর্টিং সহকারীর কাছে যায়।';

  @override
  String get chats => 'চ্যাট';

  @override
  String get newChat => 'নতুন চ্যাট';

  @override
  String get reportsOverview => 'রিপোর্টের সারাংশ';

  @override
  String get reportCountsUnavailable => 'রিপোর্টের সংখ্যা পাওয়া যাচ্ছে না।';

  @override
  String get scamTips => 'প্রতারণা থেকে বাঁচার পরামর্শ';

  @override
  String get protectCodes =>
      'OTP ও PIN গোপন রাখুন। কেউ কোড চাইলে কল কেটে প্রতিষ্ঠানের সঙ্গে সরাসরি কথা বলুন।';

  @override
  String get verifyRequests =>
      'বার্তায় তাড়াহুড়ো করতে বা লিঙ্ক খুলতে বললে প্রতিষ্ঠানের অফিসিয়াল অ্যাপ বা ওয়েবসাইটে যাচাই করুন।';

  @override
  String get reportFraudPrompt =>
      'ভারতে আর্থিক সাইবার প্রতারণা হলে দ্রুত 1930-তে ফোন করুন অথবা সরকারি পোর্টালে রিপোর্ট করুন।';

  @override
  String get descriptionTranslation => 'বিবরণ অনুবাদ করুন';

  @override
  String get descriptionTranslationUnavailable =>
      'অনুবাদ পাওয়া যায়নি। মূল বিবরণ নিচে আছে।';

  @override
  String get launcherApps => 'দেখা যায় এমন অ্যাপ';

  @override
  String get nonLauncherApps => 'দেখা যায় না এমন অ্যাপ';

  @override
  String get appInventoryCoverage =>
      'Android যে অ্যাপগুলো দেখায় শুধু সেগুলো তালিকায় আছে। আইকন না থাকা বা অনুমতি থাকা অপব্যবহারের প্রমাণ নয়।';

  @override
  String get openAccessibilitySettings =>
      'Android অ্যাক্সেসিবিলিটি সেটিংস খুলুন';

  @override
  String get systemApps => 'সিস্টেম অ্যাপ';

  @override
  String get uncategorizedApps => 'শ্রেণিবিহীন অ্যাপ';

  @override
  String get noMatchingApps => 'মিল আছে এমন অ্যাপ নেই।';

  @override
  String get otherPermissions => 'অন্যান্য অনুমতি';

  @override
  String get uiReportUpdates => 'রিপোর্টের আপডেট';

  @override
  String get uiRenameChat => 'চ্যাটের নাম পরিবর্তন করুন';

  @override
  String get uiDeleteChat => 'চ্যাট মুছুন';

  @override
  String get uiDeleteChatConfirm => 'এই চ্যাটটি কি মুছে ফেলতে চান?';

  @override
  String get uiReportingTranscript => 'রিপোর্টিং ট্রান্সক্রিপ্ট';

  @override
  String get uiReportingAssistant => 'রিপোর্টিং অ্যাসিস্ট্যান্ট';

  @override
  String get uiEmployee => 'কর্মী';

  @override
  String get uiRemainingQuestions => 'বাকি প্রশ্নগুলো';

  @override
  String get uiAskingAssistant =>
      'রিপোর্টিং অ্যাসিস্ট্যান্টকে জিজ্ঞাসা করা হচ্ছে…';

  @override
  String get uiAskAssistant => 'রিপোর্টিং অ্যাসিস্ট্যান্টকে জিজ্ঞাসা করুন';

  @override
  String get uiIncludedLockCheck => 'অন্তর্ভুক্ত যাচাই: সুরক্ষিত স্ক্রিন লক';

  @override
  String get uiReviewDeviceQuestion => 'ডিভাইসের সেটিংস পর্যালোচনা করবেন?';

  @override
  String get uiReviewDeviceExplain =>
      'Anuvach আপনার স্ক্রিন লক এবং সক্রিয় অ্যাক্সেসিবিলিটি সার্ভিসগুলো পরীক্ষা করবে। ফলাফল এই ডিভাইসেই থাকবে।';

  @override
  String get uiReviewSettings => 'সেটিংস পর্যালোচনা করুন';

  @override
  String get uiAttachmentIncluded => 'এই মেসেজটি পাঠানোর সময় সংযুক্ত করা হবে';

  @override
  String get uiRetryVoice => 'ভয়েস আবার চেষ্টা করুন';

  @override
  String get uiAttachFile => 'ফাইল সংযুক্ত করুন';

  @override
  String get uiAttachmentQuestion =>
      'এই সংযুক্ত ফাইলে আমার কী লক্ষ্য করা উচিত?';

  @override
  String get uiBriefingHint =>
      'অপরিচিত কোনো সেটিংস রয়েছে কিনা তা দেখতে স্ক্রিন লক এবং সক্রিয় অ্যাক্সেসিবিলিটি সার্ভিসগুলো পর্যালোচনা করুন।';

  @override
  String get uiReviewDeviceSettings => 'ডিভাইস সেটিংস পর্যালোচনা করুন';

  @override
  String get uiAppsView => 'অ্যাপস ভিউ';

  @override
  String get uiSensitivePermissions => 'সংবেদনশীল পারমিশন';

  @override
  String get uiVisibleAppsExplore =>
      'দৃশ্যমান অ্যাপসমূহ · বিস্তারিত দেখতে ট্যাপ করুন';

  @override
  String get uiCountsGranted => 'অনুমোদিত অ্যাক্সেসের সংখ্যা নির্দেশ করছে।';

  @override
  String get uiNotObserved => 'পরিলক্ষিত হয়নি';

  @override
  String get uiShowMoreApps => 'আরও অ্যাপ দেখুন';

  @override
  String get uiCamera => 'ক্যামেরা';

  @override
  String get uiMicrophone => 'মাইক্রোফোন';

  @override
  String get uiLocation => 'লোকেশন';

  @override
  String get uiContacts => 'কন্ট্যাক্টস';

  @override
  String get uiMessages => 'মেসেজ';

  @override
  String get uiCyberCrimePortal => 'ন্যাশনাল সাইবার ক্রাইম রিপোর্টিং পোর্টাল';

  @override
  String get uiLivePreview => 'লাইভ প্রিভিউ';

  @override
  String get uiAssistant => 'অ্যাসিস্ট্যান্ট';

  @override
  String get uiSignInTagline =>
      'নিরাপত্তা সংক্রান্ত সহায়তা পান এবং ঘটনার রিপোর্ট জানান।';

  @override
  String get uiSignInGoogle => 'Google দিয়ে সাইন ইন করুন';

  @override
  String get uiHideDemoSignIn => 'ডেমো সাইন-ইন লুকান';

  @override
  String get uiShowDemoSignIn => 'Firebase ডেমো সাইন-ইন';

  @override
  String get uiEmail => 'ইমেল';

  @override
  String get uiPassword => 'পাসওয়ার্ড';

  @override
  String get uiSignInDemo => 'ডেমোতে সাইন ইন করুন';

  @override
  String get msgGoogleSignInUnavailable =>
      'Google সাইন-ইন এই মুহূর্তে উপলব্ধ নয়। Firebase ডেমো সাইন-ইন ব্যবহার করুন বা আপনার অ্যাডমিনিস্ট্রেটরের সাথে যোগাযোগ করুন।';

  @override
  String get msgSignInFailed =>
      'সাইন ইন করা যায়নি। আপনার ডেমো অ্যাকাউন্টের বিবরণ যাচাই করে দেখুন।';

  @override
  String get msgAssistantUnavailable =>
      'রিপোর্টিং অ্যাসিস্ট্যান্ট অনুপলব্ধ। আপনি লিখে চালিয়ে যেতে পারেন।';

  @override
  String get msgFinishPending =>
      'এই রিপোর্টে আরও কিছু যোগ করার আগে অপেক্ষারত সাবমিশনটি সম্পন্ন করুন।';

  @override
  String get msgShortenDraft =>
      'এই বিবরণ যোগ করার আগে বর্তমান রিপোর্ট ড্রাফটটি সংক্ষেপ করুন।';

  @override
  String get msgFinishPendingVoice =>
      'ভয়েস ড্রাফট যোগ করার আগে পেন্ডিং সাবমিশনটি সম্পন্ন করুন।';

  @override
  String get msgShortenVoiceDraft =>
      'ভয়েস ড্রাফট যোগ করার আগে বর্তমান ড্রাফটটি সংক্ষেপ করুন।';

  @override
  String get msgDraftUnreadable =>
      'সংরক্ষিত ড্রাফটটি পড়া সম্ভব হয়নি। অনুগ্রহ করে বিবরণ পুনরায় লিখুন।';

  @override
  String get msgDraftNotSaved => 'ড্রাফটটি লোকালি সেভ করা যায়নি।';

  @override
  String get msgChatNotSaved => 'এই ডিভাইসে চ্যাট সেভ করা যায়নি।';

  @override
  String get msgReviewFirst => 'প্রথমে এই রিপোর্টটি রিভিউ এবং কনফার্ম করুন।';

  @override
  String get msgCleanupFailed =>
      'টিকেট সেভ হয়েছে, কিন্তু লোকাল ড্রাফট মুছে ফেলা যায়নি। পুনরায় চেষ্টা করুন।';

  @override
  String get msgNetwork =>
      'রিকোয়েস্ট পাঠানো বা সম্পন্ন করা যায়নি। আপনার ড্রাফট সুরক্ষিত আছে। সংযোগ পরীক্ষা করে পুনরায় চেষ্টা করুন।';

  @override
  String get msgRequestFailed =>
      'রিকোয়েস্টটি ব্যর্থ হয়েছে। আপনার ড্রাফট সুরক্ষিত আছে।';

  @override
  String get msgCheckUnavailable => 'চেক করা সম্ভব নয়।';

  @override
  String get msgAttachmentType =>
      'সর্বোচ্চ 8 MB সাইজের ছবি, ভিডিও বা PDF বেছে নিন।';

  @override
  String get msgFileOpen => 'নির্বাচিত ফাইলটি খোলা যায়নি।';

  @override
  String get msgAttachmentSend =>
      'অ্যাটাচমেন্টটি পাঠানো যায়নি। আবার চেষ্টা করুন।';

  @override
  String get msgDeviceAndroidOnly =>
      'ডিভাইস সেটিংস রিভিউ কেবল Android-এ পাওয়া যায়।';

  @override
  String get msgDeviceCanceled => 'ডিভাইস সেটিংস রিভিউ বাতিল করা হয়েছে।';

  @override
  String get msgDeviceUnavailable =>
      'ডিভাইস সেটিংস পাওয়া যাচ্ছে না। Android Settings-এ গিয়ে সেগুলি রিভিউ করুন।';

  @override
  String get msgLockOn => 'একটি সুরক্ষিত স্ক্রিন লক সেট করা আছে।';

  @override
  String get msgLockOff =>
      'এই ডিভাইসটি সুরক্ষিত রাখতে Android Settings-এ একটি PIN, প্যাটার্ন বা পাসওয়ার্ড সেট করুন।';

  @override
  String get msgNoServices =>
      'Android-এর তথ্য অনুযায়ী কোনো অ্যাক্সেসিবিলিটি সার্ভিস চালু নেই।';

  @override
  String get msgServicesOn => 'চালু থাকা অ্যাক্সেসিবিলিটি সার্ভিসসমূহ:';

  @override
  String get msgServiceBoth =>
      'স্ক্রিনের বিষয়বস্তু পড়তে পারে এবং জেসচার চালাতে পারে।';

  @override
  String get msgServiceRead => 'স্ক্রিনের বিষয়বস্তু পড়তে পারে।';

  @override
  String get msgServiceGesture => 'জেসচার চালাতে পারে।';

  @override
  String get msgReviewServices =>
      'Settings → Accessibility-তে গিয়ে অপরিচিত সার্ভিসগুলি রিভিউ করুন, বিশেষ করে যেগুলি স্ক্রিনের বিষয়বস্তু পড়তে পারে বা জেসচার চালাতে পারে। প্রয়োজনীয় সার্ভিসগুলি চালু রাখুন।';

  @override
  String get msgBriefingLimits =>
      'এই চেকিংয়ে শুধু স্ক্রিন লক এবং অ্যাক্সেসিবিলিটি অন্তর্ভুক্ত রয়েছে। কোনো সার্ভিস চালু থাকলেই তা অপব্যবহারের প্রমাণ নয়।';

  @override
  String get msgVoiceFinishing => 'ভয়েস সম্পন্ন করা হচ্ছে…';

  @override
  String get msgVoiceStopped => 'ভয়েস বন্ধ করা হয়েছে।';

  @override
  String get msgVoicePaused =>
      'ভয়েস পজ করা হয়েছে। আবার শুরু করুন বা টেক্সট দিয়ে এগিয়ে যান।';

  @override
  String get msgVoiceLiveTimeout => 'লাইভ ভয়েসের সময় শেষ হয়ে গেছে।';

  @override
  String get msgVoicePartial =>
      'ভয়েস সংযোগ বিচ্ছিন্ন হয়েছে। আংশিক উত্তরটি টেক্সটে দেখানো হয়েছে।';

  @override
  String get msgVoiceConnecting => 'ভয়েসের সাথে কানেক্ট করা হচ্ছে…';

  @override
  String get msgVoiceConnTimeout => 'ভয়েস কানেকশনের সময় শেষ হয়ে গেছে।';

  @override
  String get msgVoiceDisconnected => 'ভয়েস সংযোগ বিচ্ছিন্ন হয়েছে।';

  @override
  String get msgVoiceUnavailableShort => 'ভয়েস পাওয়া যাচ্ছে না।';

  @override
  String get msgVoiceUnavailableText =>
      'ভয়েস পাওয়া যাচ্ছে না। উত্তরটি টেক্সটে দেখানো হয়েছে।';

  @override
  String get msgMicStopped =>
      'মাইক্রোফোন বন্ধ করা হয়েছে। আবার শুরু করুন বা টেক্সট দিয়ে এগিয়ে যান।';

  @override
  String get msgMicUnavailable =>
      'মাইক্রোফোন পাওয়া যাচ্ছে না। টেক্সট দিয়ে এগিয়ে যান।';

  @override
  String get msgVoiceReplyTimeout =>
      'ভয়েস উত্তরের সময় শেষ হয়ে গেছে। অনুগ্রহ করে আবার চেষ্টা করুন।';

  @override
  String get msgVoiceNoAudio =>
      'ভয়েস অডিও পাওয়া যাচ্ছে না। উত্তরটি টেক্সটে দেখানো হয়েছে।';

  @override
  String get msgVoiceInterrupted => 'ভয়েসে বিঘ্ন ঘটেছে।';

  @override
  String get msgPlaybackFailed =>
      'ভয়েস প্লেব্যাক ব্যর্থ হয়েছে। উত্তর পাওয়া গেলে তা টেক্সটে দেখানো হয়েছে।';

  @override
  String get msgVoiceReviewDraft =>
      'ভয়েস বন্ধ করা হয়েছে। আপনার টিকেট ড্রাফট রিভিউ করুন।';

  @override
  String get msgVoiceReviewStatements =>
      'ভয়েস বন্ধ করা হয়েছে। রেকর্ড করা বিবরণগুলো রিভিউ করুন।';

  @override
  String get msgMicStoppedText =>
      'মাইক্রোফোন বন্ধ করা হয়েছে। টেক্সট দিয়ে এগিয়ে যান।';

  @override
  String get msgVoiceContinue =>
      'ভয়েস বন্ধ হয়ে গেছে। টেক্সট দিয়ে চালিয়ে যান বা আবার শুরু করুন।';

  @override
  String get msgAttachmentAnswered =>
      'এই অ্যাটাচমেন্টটির উত্তর টেক্সটে দেওয়া হয়েছে। আপনি ভয়েস দিয়ে চালিয়ে যেতে পারেন।';

  @override
  String get msgImageInterrupted =>
      'ছবির রিপ্লাই শেষ হওয়ার আগেই ভয়েস বন্ধ হয়ে গেছে। আবার চেষ্টা করতে এটি পুনরায় অ্যাটাচ করুন।';

  @override
  String get msgReplyFailed =>
      'রিপ্লাই সম্পূর্ণ করা যায়নি। ভয়েস দিয়ে আবার চেষ্টা করুন বা আপনার মেসেজটি পুনরায় পাঠান।';

  @override
  String get msgVoiceExpired =>
      'ভয়েস সেশনের মেয়াদ শেষ হয়ে গেছে। আবার শুরু করুন বা টেক্সট দিয়ে চালিয়ে যান।';

  @override
  String get msgVoiceDisconnectedRetry =>
      'ভয়েস ডিসকানেক্ট হয়ে গেছে। আবার শুরু করুন বা টেক্সট দিয়ে চালিয়ে যান।';

  @override
  String get msgVoiceServiceError =>
      'ভয়েস সার্ভিস রিপ্লাইটি সম্পূর্ণ করতে পারেনি।';

  @override
  String get msgLanguageChanged =>
      'ভাষা পরিবর্তন করা হয়েছে। নতুন ভয়েস সেশন শুরু করুন বা টেক্সট দিয়ে চালিয়ে যান।';

  @override
  String get uiChooseLanguage => 'আপনার ভাষা বেছে নিন';

  @override
  String get uiAssistantVoice => 'সহকারীর কণ্ঠ';

  @override
  String get uiVoiceFemale => 'মহিলা';

  @override
  String get uiVoiceMale => 'পুরুষ';

  @override
  String get profileTitle => 'প্রোফাইল';

  @override
  String get profileMyReports => 'আমার রিপোর্ট';

  @override
  String get profileWorkDetails => 'কাজের বিবরণ';

  @override
  String get profileNotice =>
      'এই ডিভাইসে সংরক্ষিত। আপনার বিভাগ, কাজের অবস্থান, পদের দায়িত্ব ও ডিভাইস AI সহকারীর সাথে শেয়ার করা হয় এবং আপনার জমা দেওয়া রিপোর্টে যোগ করা হয়। আপনার নাম নয়।';

  @override
  String get profileName => 'নাম';

  @override
  String get profileDepartment => 'বিভাগ';

  @override
  String get profileLocation => 'কাজের অবস্থান';

  @override
  String get profileJobRole => 'কাজের পদ';

  @override
  String get profileDevice => 'কাজের ডিভাইস';

  @override
  String get profileSave => 'প্রোফাইল সেভ করুন';

  @override
  String get profileSaved => 'প্রোফাইল সেভ হয়েছে।';

  @override
  String get profileNotSaved => 'এই ডিভাইসে প্রোফাইল সেভ করা যায়নি।';

  @override
  String get profileSignOut => 'সাইন আউট';

  @override
  String get profileSignOutFailed => 'সাইন আউট করা যায়নি। আবার চেষ্টা করুন।';
}

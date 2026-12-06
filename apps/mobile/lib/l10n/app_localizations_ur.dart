// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Urdu (`ur`).
class AppLocalizationsUr extends AppLocalizations {
  AppLocalizationsUr([String locale = 'ur']) : super(locale);

  @override
  String get unknown => 'نامعلوم';

  @override
  String get check => 'جانچ';

  @override
  String get reports => 'رپورٹس';

  @override
  String get apps => 'رسائی';

  @override
  String get settings => 'ترتیبات';

  @override
  String get language => 'زبان';

  @override
  String get theme => 'ظاہری شکل';

  @override
  String get system => 'سسٹم';

  @override
  String get light => 'ہلکا';

  @override
  String get dark => 'گہرا';

  @override
  String get message => 'پیغام';

  @override
  String get send => 'بھیجیں';

  @override
  String get start => 'مائیکروفون شروع کریں';

  @override
  String get stop => 'مائیکروفون بند کریں';

  @override
  String get local => 'مائیکروفون آن · آڈیو محفوظ یا ارسال نہیں ہوتی';

  @override
  String get soon => 'AI گفتگو بعد میں آئے گی';

  @override
  String get scan => 'ایپس کا جائزہ';

  @override
  String get search => 'ایپس تلاش کریں';

  @override
  String get permissions => 'اجازتیں';

  @override
  String get granted => 'منظور';

  @override
  String get notGranted => 'منظور نہیں';

  @override
  String get openSettings => 'ترتیبات کھولیں';

  @override
  String get unavailable => 'iOS پر دستیاب نہیں';

  @override
  String get micDenied => 'مائیکروفون کی اجازت نہیں دی گئی۔';

  @override
  String get micUnavailable => 'مائیکروفون دستیاب نہیں۔';

  @override
  String get iosGuide => 'iOS ترتیبات میں اجازتیں دیکھیں۔';

  @override
  String get visibilityNote =>
      'صرف نظر آنے والی لانچر ایپس · اجازت استعمال کا ثبوت نہیں۔';

  @override
  String welcomeName(String name) {
    return 'سلام، $name';
  }

  @override
  String reportCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count رپورٹس',
      one: '1 رپورٹ',
      zero: 'کوئی رپورٹ نہیں',
    );
    return '$_temp0';
  }

  @override
  String get accessUnavailable => 'ایپس لوڈ نہیں ہو سکیں۔';

  @override
  String get settingsUnavailable => 'ترتیبات نہیں کھل سکیں۔';

  @override
  String get consentEyebrow => 'رازداری اور رضامندی';

  @override
  String get consentHeadline => 'رپورٹ کرنے سے پہلے جائزہ لیں';

  @override
  String get consentIntro =>
      'آپ کی رپورٹ ملازمین کی سیکیورٹی ٹیم کو پہنچے گی۔ جائزہ لیں کہ کیا شیئر کیا جا رہا ہے۔';

  @override
  String get consentWordsTitle => 'آپ کے الفاظ';

  @override
  String get consentWordsText =>
      'آپ کی فراہم کردہ تفصیل اور شواہد کے نوٹس شیئر کیے جائیں گے۔';

  @override
  String get consentChoiceTitle => 'آپ کے اختیارات';

  @override
  String get consentChoiceText =>
      'ڈیوائس کی جانچ اختیاری ہے اور صرف آپ کی اجازت سے شامل کی جاتی ہے۔';

  @override
  String get consentStorageTitle => 'آپ کی معلومات کہاں جاتی ہیں';

  @override
  String get consentStorageText =>
      'ڈرافٹس اور آپ کا پروفائل اس ڈیوائس پر محفوظ کیے جاتے ہیں۔ آپ اسسٹنٹ کو جو کچھ بتاتے ہیں، اور آپ کے کام کی محفوظ شدہ تفصیلات، Google Gemini کے ذریعے پروسیس کی جاتی ہیں۔ آپ جو رپورٹس جمع کرواتے ہیں وہ Anuvach سرور پر محفوظ کی جاتی ہیں تاکہ ایڈمنسٹریٹرز ان کا جائزہ لے سکیں۔';

  @override
  String get consentNotice =>
      'ارسال کر کے، آپ پالیسی اور رپورٹنگ کے رہنما اصولوں سے اتفاق کرتے ہیں۔';

  @override
  String get consentContinue => 'جاری رکھیں';

  @override
  String get describeIncident => 'واقعے کی تفصیل بتائیں';

  @override
  String get whatHappened => 'کیا ہوا تھا؟';

  @override
  String get reviewReport => 'رپورٹ کا جائزہ لیں';

  @override
  String get reviewBeforeSending => 'ارسال کرنے سے پہلے جائزہ لیں';

  @override
  String get reviewFactsDescription =>
      'آپ کی درج کردہ تفصیلات اور اختیاری جانچ نیچے درج ہیں۔';

  @override
  String get reviewConfirmationIncluded => 'تصدیق شامل ہے';

  @override
  String get reviewConfirmFacts =>
      'میں نے ان معلومات کا جائزہ لیا ہے اور تصدیق کرتا ہوں۔';

  @override
  String get submitting => 'ارسال ہو رہا ہے…';

  @override
  String get confirmAndSubmit => 'تصدیق کریں اور ارسال کریں';

  @override
  String get backDraftPreserved => 'ڈرافٹ محفوظ ہے';

  @override
  String get backToEdit => 'ترمیم پر واپس جائیں';

  @override
  String get sampleExample => 'نمونہ ڈیمو مثال';

  @override
  String get pendingSubmission => 'ارسال زیر التواء';

  @override
  String get appNameOptional => 'ایپ کا نام (اختیاری)';

  @override
  String get evidenceNotesOptional => 'شواہد کے نوٹس (اختیاری)';

  @override
  String get descriptionTooShort => 'تفصیل بہت مختصر ہے۔';

  @override
  String get reportLanguageLabel => 'رپورٹ کی زبان';

  @override
  String get englishLanguage => 'انگریزی';

  @override
  String get hindiLanguage => 'ہندی';

  @override
  String get mixedLanguage => 'مخلوط زبان';

  @override
  String get incidentTypeLabel => 'واقعے کی نوعیت';

  @override
  String get supportCall => 'سپورٹ کال';

  @override
  String get suspiciousMessage => 'مشکوک پیغام';

  @override
  String get mistakenReport => 'غلطی سے بھیجی گئی رپورٹ';

  @override
  String get otherIncident => 'دیگر واقعہ';

  @override
  String get optionalDeviceReview => 'اختیاری ڈیوائس کا جائزہ';

  @override
  String get androidDeviceReview => 'Android ڈیوائس کا جائزہ';

  @override
  String get iosDeviceReview => 'iOS ڈیوائس کا جائزہ';

  @override
  String get allowOneCheck => 'ایک جانچ کی اجازت دیں';

  @override
  String get checkExplanation =>
      'ڈیوائس کی سیکیورٹی حیثیت کی جانچ کی اجازت دیں۔';

  @override
  String get cancelAction => 'منسوخ کریں';

  @override
  String get checkAndInclude => 'جانچیں اور شامل کریں';

  @override
  String get checking => 'جانچ ہو رہی ہے…';

  @override
  String get reviewDeviceCheck => 'ڈیوائس جانچ کا جائزہ';

  @override
  String get removeObservation => 'ہٹائیں';

  @override
  String get detailTitle => 'رپورٹ کی تفصیلات';

  @override
  String get ticketDetails => 'ٹکٹ کی تفصیلات';

  @override
  String get refreshStatus => 'حیثیت تازہ کریں';

  @override
  String get latestUpdate => 'تازہ ترین معلومات';

  @override
  String get statusLabel => 'حیثیت';

  @override
  String get statusSubmitted => 'ارسال کر دیا گیا';

  @override
  String get statusInReview => 'زیر جائزہ';

  @override
  String get statusAwaitingEmployee => 'ملازم کے جواب کا انتظار ہے';

  @override
  String get statusEscalated => 'اعلیٰ جائزے کے لیے منتقل';

  @override
  String get statusClosed => 'بند';

  @override
  String get submittedAt => 'ارسال کا وقت';

  @override
  String get updatedAt => 'تازہ کاری کا وقت';

  @override
  String get timesInUtc => 'اوقات UTC فارمیٹ میں ہیں۔';

  @override
  String get helpTitle => 'مدد، رازداری اور ترتیبات';

  @override
  String get stayInControl => 'اختیار آپ کے ہاتھ میں ہے۔';

  @override
  String get helpIntro =>
      'جانیں کہ کیا شیئر کیا جاتا ہے، کیا محفوظ ہوتا ہے اور اس مرحلے میں کیا چیک کیا جا سکتا ہے۔';

  @override
  String get reportExplained => 'آپ کی رپورٹ کی وضاحت';

  @override
  String get demoConnection => 'ڈیمو کنکشن';

  @override
  String get openAppSettings => 'اس ایپ کی ترتیبات کھولیں';

  @override
  String get stepDescribe => 'تفصیل';

  @override
  String get stepReview => 'جائزہ';

  @override
  String get stepSubmit => 'ارسال';

  @override
  String get submittedStatements => 'ارسال کردہ بیانات';

  @override
  String get employeeReported => 'ملازم کی رپورٹ کردہ';

  @override
  String get descriptionLabel => 'تفصیل';

  @override
  String get appNameLabel => 'ایپ کا نام';

  @override
  String get evidenceNotesLabel => 'شواہد کے نوٹس';

  @override
  String get notSupplied => 'فراہم نہیں کیا گیا';

  @override
  String get demoEmployeeIdentity => 'ڈیمو ملازم کی شناخت';

  @override
  String get optionalChecks => 'اختیاری جانچ';

  @override
  String get deviceObserved => 'ڈیوائس کے مشاہدات';

  @override
  String get noDeviceFacts => 'ڈیوائس کی کوئی معلومات فراہم نہیں کی گئیں۔';

  @override
  String get secureScreenLock => 'محفوظ اسکرین لاک';

  @override
  String get configured => 'کنفیگر شدہ';

  @override
  String get notConfigured => 'کنفیگر نہیں ہے';

  @override
  String get publicApiClientReported => 'پبلک API کلائنٹ کی رپورٹ';

  @override
  String get checkedAt => 'جانچ کا وقت';

  @override
  String get observationDisclaimer =>
      'مشاہدات صرف ڈیوائس کی سیکیورٹی حیثیت کو ظاہر کرتے ہیں۔';

  @override
  String get helpStorage => 'اسٹوریج اور رازداری';

  @override
  String get helpSettings => 'ترتیبات اور کنٹرولز';

  @override
  String get helpRoles => 'کردار اور ذمہ داریاں';

  @override
  String get settingsOpenError => 'ترتیبات نہیں کھل سکیں۔';

  @override
  String get apiAddressLabel => 'API کا پتہ';

  @override
  String get apiBuildHint => 'بلڈ ورژن اور API معلومات';

  @override
  String get voiceWelcome => 'آئیے بات کریں۔';

  @override
  String get voiceWelcomeHint =>
      'بتائیں کیا ہوا۔ آپ بول سکتے ہیں یا لکھ سکتے ہیں۔';

  @override
  String get voiceAssistant => 'انوواچ معاون';

  @override
  String get voiceYou => 'آپ';

  @override
  String get voiceReady => 'سننے کے لیے تیار';

  @override
  String get voiceConnecting => 'رابطہ ہو رہا ہے…';

  @override
  String get voiceListening => 'سن رہا ہے';

  @override
  String get voiceThinking => 'سوچ رہا ہے…';

  @override
  String get voiceSpeaking => 'بول رہا ہے';

  @override
  String get voiceEnding => 'گفتگو سمیٹ رہا ہے…';

  @override
  String get voiceUnavailable => 'آواز دستیاب نہیں۔ آپ لکھ سکتے ہیں۔';

  @override
  String get voicePartial => 'براہ راست نقل';

  @override
  String get voiceCorrect => 'نقل درست کریں';

  @override
  String get voiceUse => 'رپورٹ میں شامل کریں';

  @override
  String get voiceDraft => 'رپورٹ کا مسودہ دیکھیں';

  @override
  String get voiceStart => 'آواز شروع کریں';

  @override
  String get voiceEnd => 'آواز بند کریں';

  @override
  String get voicePause => 'ریکارڈنگ روکیں';

  @override
  String get voiceApply => 'درستی لاگو کریں';

  @override
  String get voiceType => 'پیغام لکھیں';

  @override
  String get noReports => 'ابھی کوئی رپورٹ نہیں ہے';

  @override
  String get reportHistoryHint =>
      'جمع کیے گئے ٹکٹ اور ان کی تازہ ترین حالت یہاں دکھائی دے گی۔';

  @override
  String get refreshReports => 'رپورٹس تازہ کریں';

  @override
  String get tryAgain => 'دوبارہ کوشش کریں';

  @override
  String get showReports => 'رپورٹس دکھائیں';

  @override
  String get callPrompt => 'مجھے فون کرنے والے نے اپنا تعارف یوں کروایا';

  @override
  String get messagePrompt => 'مجھے ایک پیغام ملا جس میں مجھ سے کہا گیا';

  @override
  String get voiceLogoStart => 'انوواچ لوگو سے آواز شروع کریں';

  @override
  String get accessOverview => 'ایپ رسائی کا جائزہ';

  @override
  String get accessBriefing => 'قابل رسائی ترتیبات کا خلاصہ';

  @override
  String get accessBriefingUnavailable =>
      'Gemini خلاصہ یہاں دستیاب نہیں۔ آپ ایپس اور ترتیبات اپنے آلے پر دیکھ سکتے ہیں۔';

  @override
  String get voiceStartupNotice =>
      'صرف فرضی تفصیلات استعمال کریں۔ Android پر ریکارڈنگ اس وقت شروع ہوتی ہے جب آپ آواز شروع کرنے کا بٹن دباتے ہیں۔ آواز بند کرنے یا چیک اسکرین چھوڑنے تک مائیک کا آڈیو رپورٹنگ اسسٹنٹ کو بھیجا جاتا ہے۔';

  @override
  String get chats => 'چیٹس';

  @override
  String get newChat => 'نئی چیٹ';

  @override
  String get reportsOverview => 'رپورٹس کا جائزہ';

  @override
  String get reportCountsUnavailable => 'رپورٹس کی تعداد دستیاب نہیں۔';

  @override
  String get scamTips => 'دھوکا دہی سے بچنے کی تجاویز';

  @override
  String get protectCodes =>
      'OTP اور PIN خفیہ رکھیں۔ کوئی کوڈ مانگے تو فون بند کر کے ادارے سے براہ راست رابطہ کریں۔';

  @override
  String get verifyRequests =>
      'اگر پیغام فوری اقدام یا لنک کھولنے کو کہے تو ادارے کی سرکاری ایپ یا ویب سائٹ سے پہلے تصدیق کریں۔';

  @override
  String get reportFraudPrompt =>
      'بھارت میں مالی سائبر دھوکا دہی کے لیے فوراً 1930 پر کال کریں یا سرکاری پورٹل پر رپورٹ کریں۔';

  @override
  String get descriptionTranslation => 'تفصیل کا ترجمہ کریں';

  @override
  String get descriptionTranslationUnavailable =>
      'ترجمہ دستیاب نہیں۔ اصل تفصیل نیچے ہے۔';

  @override
  String get launcherApps => 'نظر آنے والی ایپس';

  @override
  String get nonLauncherApps => 'نظر نہ آنے والی ایپس';

  @override
  String get appInventoryCoverage =>
      'صرف وہ ایپس درج ہیں جو Android دکھاتا ہے۔ آئیکن کا نہ ہونا یا اجازت ہونا غلط استعمال کا ثبوت نہیں۔';

  @override
  String get openAccessibilitySettings => 'Android کی رسائی کی ترتیبات کھولیں';

  @override
  String get systemApps => 'سسٹم ایپس';

  @override
  String get uncategorizedApps => 'بغیر زمرے کی ایپس';

  @override
  String get noMatchingApps => 'کوئی مماثل ایپ نہیں۔';

  @override
  String get otherPermissions => 'دیگر اجازتیں';

  @override
  String get uiReportUpdates => 'رپورٹ اپڈیٹس';

  @override
  String get uiRenameChat => 'چیٹ کا نام بدلیں';

  @override
  String get uiDeleteChat => 'چیٹ ڈیلیٹ کریں';

  @override
  String get uiDeleteChatConfirm => 'کیا یہ چیٹ ڈیلیٹ کریں؟';

  @override
  String get uiReportingTranscript => 'رپورٹنگ ٹرانسکرپٹ';

  @override
  String get uiReportingAssistant => 'رپورٹنگ اسسٹنٹ';

  @override
  String get uiEmployee => 'ملازم';

  @override
  String get uiRemainingQuestions => 'باقی سوالات';

  @override
  String get uiAskingAssistant => 'رپورٹنگ اسسٹنٹ سے پوچھ رہے ہیں…';

  @override
  String get uiAskAssistant => 'رپورٹنگ اسسٹنٹ سے پوچھیں';

  @override
  String get uiIncludedLockCheck => 'شامل جانچ: محفوظ اسکرین لاک';

  @override
  String get uiReviewDeviceQuestion => 'ڈیوائس سیٹنگز چیک کریں؟';

  @override
  String get uiReviewDeviceExplain =>
      'Anuvach آپ کے اسکرین لاک اور آن کی گئی accessibility سروسز کو چیک کرے گا۔ نتائج اسی ڈیوائس پر رہیں گے۔';

  @override
  String get uiReviewSettings => 'سیٹنگز چیک کریں';

  @override
  String get uiAttachmentIncluded => 'یہ میسج بھیجتے وقت شامل ہو جائے گا';

  @override
  String get uiRetryVoice => 'وائس دوبارہ آزمائیں';

  @override
  String get uiAttachFile => 'فائل اٹیچ کریں';

  @override
  String get uiAttachmentQuestion => 'مجھے اس اٹیچمنٹ میں کیا دیکھنا چاہیے؟';

  @override
  String get uiBriefingHint =>
      'اپنے اسکرین لاک اور آن کی گئی accessibility سروسز کو چیک کریں تاکہ ایسی سیٹنگز کا پتہ لگ سکے جنہیں آپ نہیں پہچانتے۔';

  @override
  String get uiReviewDeviceSettings => 'ڈیوائس سیٹنگز چیک کریں';

  @override
  String get uiAppsView => 'ایپس ویو';

  @override
  String get uiSensitivePermissions => 'حساس پرمیشنز';

  @override
  String get uiVisibleAppsExplore =>
      'موجودہ ایپس · تفصیل دیکھنے کے لیے ٹیپ کریں';

  @override
  String get uiCountsGranted => 'تعداد دی گئی رسائی (access) کو ظاہر کرتی ہے۔';

  @override
  String get uiNotObserved => 'نوٹس نہیں کیا گیا';

  @override
  String get uiShowMoreApps => 'مزید ایپس دیکھیں';

  @override
  String get uiCamera => 'کیمرہ';

  @override
  String get uiMicrophone => 'مائیکروفون';

  @override
  String get uiLocation => 'لوکیشن';

  @override
  String get uiContacts => 'کانٹیکٹس';

  @override
  String get uiMessages => 'میسجز';

  @override
  String get uiCyberCrimePortal => 'نیشنل سائبر کرائم رپورٹنگ پورٹل';

  @override
  String get uiLivePreview => 'لائیو پریویو';

  @override
  String get uiAssistant => 'اسسٹنٹ';

  @override
  String get uiSignInTagline =>
      'سیکیورٹی سے متعلق رہنمائی حاصل کریں اور واقعات کی رپورٹ کریں۔';

  @override
  String get uiSignInGoogle => 'Google کے ساتھ سائن ان کریں';

  @override
  String get uiHideDemoSignIn => 'ڈیمو سائن ان چھپائیں';

  @override
  String get uiShowDemoSignIn => 'Firebase ڈیمو سائن ان';

  @override
  String get uiEmail => 'ای میل';

  @override
  String get uiPassword => 'پاس ورڈ';

  @override
  String get uiSignInDemo => 'ڈیمو میں سائن ان کریں';

  @override
  String get msgGoogleSignInUnavailable =>
      'Google سائن ان دستیاب نہیں ہے۔ Firebase ڈیمو سائن ان استعمال کریں یا اپنے ایڈمنسٹریٹر سے رابطہ کریں۔';

  @override
  String get msgSignInFailed =>
      'سائن ان نہیں ہو سکا۔ برائے مہربانی اپنے ڈیمو اکاؤنٹ کی تفصیلات چیک کریں۔';

  @override
  String get msgAssistantUnavailable =>
      'رپورٹنگ اسسٹنٹ دستیاب نہیں ہے۔ آپ ٹیکسٹ کے ذریعے جاری رکھ سکتے ہیں۔';

  @override
  String get msgFinishPending =>
      'اس رپورٹ میں مزید معلومات شامل کرنے سے پہلے زیرِ التوا (pending) سبمیشن مکمل کریں۔';

  @override
  String get msgShortenDraft =>
      'اس بیان کو شامل کرنے سے پہلے موجودہ رپورٹ ڈرافٹ کو مختصر کریں۔';

  @override
  String get msgFinishPendingVoice =>
      'وائس ڈرافٹ شامل کرنے سے پہلے زیر التواء جمع کرائی گئی رپورٹ مکمل کریں۔';

  @override
  String get msgShortenVoiceDraft =>
      'وائس ڈرافٹ شامل کرنے سے پہلے موجودہ ڈرافٹ کو مختصر کریں۔';

  @override
  String get msgDraftUnreadable =>
      'محفوظ کردہ ڈرافٹ پڑھا نہیں جا سکا۔ براہ کرم تفصیلات دوبارہ درج کریں۔';

  @override
  String get msgDraftNotSaved => 'ڈرافٹ کو لوکل طور پر محفوظ نہیں کیا جا سکا۔';

  @override
  String get msgChatNotSaved => 'چیٹ اس ڈیوائس پر محفوظ نہیں کی جا سکی۔';

  @override
  String get msgReviewFirst => 'پہلے اس رپورٹ کا جائزہ لیں اور تصدیق کریں۔';

  @override
  String get msgCleanupFailed =>
      'ٹکٹ محفوظ ہو گیا، لیکن لوکل ڈرافٹ کو صاف کرنا ناکام رہا۔ محفوظ طریقے سے دوبارہ کوشش کریں۔';

  @override
  String get msgNetwork =>
      'درخواست تک رسائی یا تکمیل نہیں ہو سکی۔ آپ کا ڈرافٹ محفوظ ہے۔ اپنا کنکشن چیک کریں اور دوبارہ کوشش کریں۔';

  @override
  String get msgRequestFailed => 'درخواست ناکام ہو گئی۔ آپ کا ڈرافٹ محفوظ ہے۔';

  @override
  String get msgCheckUnavailable => 'جانچ دستیاب نہیں ہے۔';

  @override
  String get msgAttachmentType =>
      '8 MB تک کی کوئی تصویر، ویڈیو یا PDF منتخب کریں۔';

  @override
  String get msgFileOpen => 'منتخب کردہ فائل کو کھولا نہیں جا سکا۔';

  @override
  String get msgAttachmentSend =>
      'اٹیچمنٹ نہیں بھیجی جا سکی۔ دوبارہ کوشش کریں۔';

  @override
  String get msgDeviceAndroidOnly =>
      'ڈیوائس سیٹنگز کا جائزہ Android پر دستیاب ہے۔';

  @override
  String get msgDeviceCanceled => 'ڈیوائس سیٹنگز کا جائزہ منسوخ کر دیا گیا۔';

  @override
  String get msgDeviceUnavailable =>
      'ڈیوائس سیٹنگز دستیاب نہیں ہیں۔ Android Settings میں جا کر ان کا جائزہ لیں۔';

  @override
  String get msgLockOn => 'ایک محفوظ اسکرین لاک سیٹ ہے۔';

  @override
  String get msgLockOff =>
      'اس ڈیوائس کی حفاظت کے لیے Android Settings میں PIN، پیٹرن یا پاس ورڈ سیٹ کریں۔';

  @override
  String get msgNoServices =>
      'Android کی رپورٹ کے مطابق کوئی accessibility سروس آن نہیں ہے۔';

  @override
  String get msgServicesOn => 'فعال accessibility سروسز:';

  @override
  String get msgServiceBoth =>
      'اسکرین کا مواد پڑھ سکتی ہے اور gestures پرفارم کر سکتی ہے۔';

  @override
  String get msgServiceRead => 'اسکرین کا مواد پڑھ سکتی ہے۔';

  @override
  String get msgServiceGesture => 'gestures پرفارم کر سکتی ہے۔';

  @override
  String get msgReviewServices =>
      'Settings → Accessibility میں غیر مانوس سروسز کا جائزہ لیں، خاص طور پر وہ جو اسکرین کا مواد پڑھ سکتی ہیں یا gestures پرفارم کر سکتی ہیں۔ جن سروسز پر آپ انحصار کرتے ہیں انہیں جاری رکھیں۔';

  @override
  String get msgBriefingLimits =>
      'یہ جانچ صرف اسکرین لاک اور accessibility کا احاطہ کرتی ہے۔ کسی سروس کے آن ہونے کا مطلب لازمی طور پر غلط استعمال نہیں ہے۔';

  @override
  String get msgVoiceFinishing => 'وائس ٹرن مکمل ہو رہا ہے…';

  @override
  String get msgVoiceStopped => 'وائس بند ہو گئی۔';

  @override
  String get msgVoicePaused =>
      'وائس روک دی گئی۔ دوبارہ شروع کریں یا ٹیکسٹ کے ساتھ جاری رکھیں۔';

  @override
  String get msgVoiceLiveTimeout => 'لائیو وائس کا وقت ختم ہو گیا۔';

  @override
  String get msgVoicePartial =>
      'وائس منقطع ہو گئی۔ جزوی جواب ٹیکسٹ میں دکھایا گیا ہے۔';

  @override
  String get msgVoiceConnecting => 'وائس سے کنیکٹ ہو رہا ہے…';

  @override
  String get msgVoiceConnTimeout => 'وائس کنکشن کا وقت ختم ہو گیا۔';

  @override
  String get msgVoiceDisconnected => 'وائس منقطع ہو گئی۔';

  @override
  String get msgVoiceUnavailableShort => 'وائس دستیاب نہیں ہے۔';

  @override
  String get msgVoiceUnavailableText =>
      'وائس دستیاب نہیں ہے۔ جواب ٹیکسٹ میں دکھایا گیا ہے۔';

  @override
  String get msgMicStopped =>
      'مائیکروفون بند ہو گیا۔ دوبارہ شروع کریں یا ٹیکسٹ کے ساتھ جاری رکھیں۔';

  @override
  String get msgMicUnavailable =>
      'مائیکروفون دستیاب نہیں ہے۔ ٹیکسٹ کے ساتھ جاری رکھیں۔';

  @override
  String get msgVoiceReplyTimeout =>
      'وائس جوابی کارروائی کا وقت ختم ہو گیا۔ براہ کرم دوبارہ کوشش کریں۔';

  @override
  String get msgVoiceNoAudio =>
      'وائس آڈیو دستیاب نہیں ہے۔ جواب ٹیکسٹ میں دکھایا گیا ہے۔';

  @override
  String get msgVoiceInterrupted => 'وائس میں خلل پڑ گیا۔';

  @override
  String get msgPlaybackFailed =>
      'وائس پلے بیک ناکام رہا۔ اگر دستیاب ہو تو جواب ٹیکسٹ میں دکھایا گیا ہے۔';

  @override
  String get msgVoiceReviewDraft =>
      'وائس بند ہو گئی۔ اپنے ٹکٹ ڈرافٹ کا جائزہ لیں۔';

  @override
  String get msgVoiceReviewStatements =>
      'وائس بند ہو گئی۔ ریکارڈ شدہ بیانات کا جائزہ لیں۔';

  @override
  String get msgMicStoppedText =>
      'مائیکروفون بند ہو گیا۔ ٹیکسٹ کے ساتھ جاری رکھیں۔';

  @override
  String get msgVoiceContinue =>
      'وائس رک گئی۔ ٹیکسٹ کے ساتھ جاری رکھیں یا دوبارہ شروع کریں۔';

  @override
  String get msgAttachmentAnswered =>
      'اس اٹیچمنٹ کا جواب ٹیکسٹ میں دیا گیا تھا۔ آپ وائس کے ساتھ جاری رکھ سکتے ہیں۔';

  @override
  String get msgImageInterrupted =>
      'امیج کا جواب مکمل ہونے سے پہلے وائس رک گئی۔ دوبارہ کوشش کرنے کے لیے اسے پھر سے اٹیچ کریں۔';

  @override
  String get msgReplyFailed =>
      'جواب مکمل نہیں ہو سکا۔ وائس دوبارہ ٹرائی کریں یا اپنا میسج پھر سے بھیجیں۔';

  @override
  String get msgVoiceExpired =>
      'وائس سیشن ختم ہو گیا۔ دوبارہ شروع کریں یا ٹیکسٹ کے ساتھ جاری رکھیں۔';

  @override
  String get msgVoiceDisconnectedRetry =>
      'وائس ڈس کنیکٹ ہو گئی۔ دوبارہ شروع کریں یا ٹیکسٹ کے ساتھ جاری رکھیں۔';

  @override
  String get msgVoiceServiceError => 'وائس سروس جواب مکمل نہیں کر سکی۔';

  @override
  String get msgLanguageChanged =>
      'زبان تبدیل ہو گئی۔ نیا وائس سیشن شروع کریں یا ٹیکسٹ کے ساتھ جاری رکھیں۔';

  @override
  String get uiChooseLanguage => 'اپنی زبان منتخب کریں';

  @override
  String get uiAssistantVoice => 'معاون کی آواز';

  @override
  String get uiVoiceFemale => 'خاتون';

  @override
  String get uiVoiceMale => 'مرد';

  @override
  String get profileTitle => 'پروفائل';

  @override
  String get profileMyReports => 'میری رپورٹس';

  @override
  String get profileWorkDetails => 'کام کی تفصیلات';

  @override
  String get profileNotice =>
      'اس ڈیوائس پر محفوظ ہے۔ آپ کا شعبہ، کام کا مقام، عہدہ اور ڈیوائس AI اسسٹنٹ کے ساتھ شیئر کیے جاتے ہیں اور آپ کی جمع کردہ رپورٹس میں شامل کیے جاتے ہیں۔ آپ کا نام نہیں۔';

  @override
  String get profileName => 'نام';

  @override
  String get profileDepartment => 'شعبہ';

  @override
  String get profileLocation => 'کام کا مقام';

  @override
  String get profileJobRole => 'عہدہ';

  @override
  String get profileDevice => 'دفتری ڈیوائس';

  @override
  String get profileSave => 'پروفائل محفوظ کریں';

  @override
  String get profileSaved => 'پروفائل محفوظ ہو گیا۔';

  @override
  String get profileNotSaved => 'اس ڈیوائس پر پروفائل محفوظ نہیں ہو سکا۔';

  @override
  String get profileSignOut => 'سائن آؤٹ';

  @override
  String get profileSignOutFailed => 'سائن آؤٹ نہیں ہو سکا۔ دوبارہ کوشش کریں۔';
}

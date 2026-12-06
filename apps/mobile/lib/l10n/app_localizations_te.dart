// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Telugu (`te`).
class AppLocalizationsTe extends AppLocalizations {
  AppLocalizationsTe([String locale = 'te']) : super(locale);

  @override
  String get unknown => 'తెలియదు';

  @override
  String get check => 'తనిఖీ';

  @override
  String get reports => 'నివేదికలు';

  @override
  String get apps => 'యాక్సెస్';

  @override
  String get settings => 'సెట్టింగ్‌లు';

  @override
  String get language => 'భాష';

  @override
  String get theme => 'రూపం';

  @override
  String get system => 'సిస్టమ్';

  @override
  String get light => 'లైట్';

  @override
  String get dark => 'డార్క్';

  @override
  String get message => 'సందేశం';

  @override
  String get send => 'పంపు';

  @override
  String get start => 'మైక్రోఫోన్ ప్రారంభించు';

  @override
  String get stop => 'మైక్రోఫోన్ ఆపు';

  @override
  String get local => 'మైక్రోఫోన్ ఆన్ · ఆడియో సేవ్ లేదా పంపబడదు';

  @override
  String get soon => 'AI సంభాషణ తర్వాత వస్తుంది';

  @override
  String get scan => 'యాప్‌లను పరిశీలించు';

  @override
  String get search => 'యాప్‌లను వెతుకు';

  @override
  String get permissions => 'అనుమతులు';

  @override
  String get granted => 'అనుమతించబడింది';

  @override
  String get notGranted => 'అనుమతి లేదు';

  @override
  String get openSettings => 'సెట్టింగ్‌లు తెరువు';

  @override
  String get unavailable => 'iOS లో అందుబాటులో లేదు';

  @override
  String get micDenied => 'మైక్రోఫోన్ అనుమతి ఇవ్వలేదు.';

  @override
  String get micUnavailable => 'మైక్రోఫోన్ అందుబాటులో లేదు.';

  @override
  String get iosGuide => 'iOS సెట్టింగ్‌లలో అనుమతులను చూడండి.';

  @override
  String get visibilityNote =>
      'కనిపించే లాంచర్ యాప్‌లు మాత్రమే · అనుమతి వాడకానికి రుజువు కాదు.';

  @override
  String welcomeName(String name) {
    return 'నమస్కారం, $name';
  }

  @override
  String reportCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count నివేదికలు',
      one: '1 నివేదిక',
      zero: 'నివేదికలు లేవు',
    );
    return '$_temp0';
  }

  @override
  String get accessUnavailable => 'యాప్‌లను లోడ్ చేయలేకపోయాం.';

  @override
  String get settingsUnavailable => 'సెట్టింగ్‌లు తెరవలేకపోయాం.';

  @override
  String get consentEyebrow => 'ఉద్యోగుల ఇన్సిడెంట్ రిపోర్టింగ్';

  @override
  String get consentHeadline => 'స్పష్టమైన వివరణ.\nసురక్షితమైన తదుపరి అడుగు.';

  @override
  String get consentIntro =>
      'ఏదైనా అనుమానాస్పదంగా అనిపించిందా? ఇక్కడి నుండే ప్రారంభించండి.\nదాన్ని మీ మాటల్లో వివరించండి, ఆపై షేర్ చేసే ముందు review చేసుకోండి.';

  @override
  String get consentWordsTitle => 'మీ మాటలు, మీ రిపోర్ట్';

  @override
  String get consentWordsText =>
      'వివరణ, భాష, incident రకం, మరియు ఆప్షనల్ app అలాగే ఆధారాల వివరాలు.';

  @override
  String get consentChoiceTitle => 'ఏమి షేర్ చేయాలో మీరే ఎంచుకోండి';

  @override
  String get consentChoiceText =>
      'డివైస్ తనిఖీలు ఆప్షనల్. మీరు review చేసి confirm చేసేంత వరకు ఏదీ submit చేయబడదు.';

  @override
  String get consentStorageTitle => 'మీ సమాచారం ఎక్కడికి వెళ్తుంది';

  @override
  String get consentStorageText =>
      'డ్రాఫ్ట్‌లు మరియు మీ ప్రొఫైల్ ఈ పరికరంలో సేవ్ చేయబడతాయి. మీరు అసిస్టెంట్‌కు చెప్పే విషయాలు మరియు మీరు సేవ్ చేసిన పని వివరాలు Google Gemini ద్వారా ప్రాసెస్ చేయబడతాయి. అడ్మినిస్ట్రేటర్లు సమీక్షించడం కోసం మీరు సబ్‌మిట్ చేసే రిపోర్ట్‌లు Anuvach సర్వర్‌లో భద్రపరచబడతాయి.';

  @override
  String get consentNotice =>
      'ఇది డెమో ప్రదర్శన మాత్రమే. ఉద్యోగుల అసలైన వివరాలను నమోదు చేయవద్దు. సైన్-ఇన్ లేదా ప్రొడక్షన్ యాక్సెస్ నియంత్రణలు లేవు. మైక్రోఫోన్ ఆడియో సేవ్‌ చేయబడదు, పంపబడదు లేదా విశ్లేషించబడదు.';

  @override
  String get consentContinue => 'నాకు అర్థమైంది · కొనసాగించండి';

  @override
  String get describeIncident => 'घटना का विवरण दें';

  @override
  String get whatHappened => 'ఏమి జరిగింది?';

  @override
  String get reviewReport => 'రిపోర్ట్‌ను review చేయండి';

  @override
  String get reviewBeforeSending => 'పంపే ముందు review చేయండి';

  @override
  String get reviewFactsDescription =>
      'పంపబడే ఖచ్చితమైన రిపోర్ట్ వివరాలు ఇవే. API దీనికి ఒక టికెట్ ID, సమయం మరియు ప్రారంభ స్థితిని జోడిస్తుంది.';

  @override
  String get reviewConfirmationIncluded =>
      'Submissionలో మీ స్పష్టమైన ధృవీకరణ చేర్చబడుతుంది: true.';

  @override
  String get reviewConfirmFacts =>
      'నేను ఈ వివరాలను ధృవీకరిస్తున్నాను మరియు ఈ టికెట్‌ను క్రియేట్ చేయాలనుకుంటున్నాను.';

  @override
  String get submitting => 'సమర్పಿಸುತ್ತಿದೆ…';

  @override
  String get confirmAndSubmit => 'Confirm చేసి submit చేయండి';

  @override
  String get backDraftPreserved => 'వెనుకకు · draft భద్రపరచబడింది';

  @override
  String get backToEdit => 'Edit చేయడానికి వెనుకకు';

  @override
  String get sampleExample =>
      'డెమో వివరాలను మాత్రమే ఉపయోగించండి. ఉదాహరణ: ఒక అపరిచిత IT-support కాలర్ మిమ్మల్ని రిమోట్-యాక్సెస్ app ఇన్‌స్టాల్ చేయమని లేదా కోడ్ షేర్ చేయమని అడిగారు.';

  @override
  String get pendingSubmission =>
      'Submission ఇప్పటికే APIకి చేరి ఉండవచ్చు. టికెట్‌ను సురక్షితంగా పొందడానికి సేవ్ చేయబడిన రిపోర్ట్‌తో మళ్లీ ప్రయత్నించండి. ఇది పరిష్కారమయ్యే వరకు ఎడిటింగ్ నిలిపివేయబడింది.';

  @override
  String get appNameOptional => 'యాప్ పేరు (ఐచ్ఛికం)';

  @override
  String get evidenceNotesOptional => 'సాక్ష్య గమనికలు (ఐచ్ఛికం)';

  @override
  String get descriptionTooShort => 'కనీసం 10 అక్షరాలలో సంఘటనను వివరించండి.';

  @override
  String get reportLanguageLabel => 'నివేదిక భాష';

  @override
  String get englishLanguage => 'ఆంగ్లం';

  @override
  String get hindiLanguage => 'హిందీ';

  @override
  String get mixedLanguage => 'మిశ్రమ ఆంగ్లం / హిందీ';

  @override
  String get incidentTypeLabel => 'సంఘటన రకం';

  @override
  String get supportCall => 'మద్దతు కాల్';

  @override
  String get suspiciousMessage => 'అనుమానాస్పద సందేశం';

  @override
  String get mistakenReport => 'పొరపాటు నివేదిక';

  @override
  String get otherIncident => 'ఇతర';

  @override
  String get optionalDeviceReview => 'ఐచ్ఛిక పరికర సమీక్ష';

  @override
  String get androidDeviceReview =>
      'మీ సమ్మతితో, ఆండ్రాయిడ్ సురక్షిత స్క్రీన్ లాక్‌ని నివేదిస్తుందో లేదో తనిఖీ చేయండి.';

  @override
  String get iosDeviceReview =>
      'ఈ దశలో iOS లో ఆటోమేటిక్ పరికర తనిఖీలు అందుబాటులో లేవు.';

  @override
  String get allowOneCheck => 'ఈ ఒక్క తనిఖీని అనుమతించాలా?';

  @override
  String get checkExplanation =>
      'ఇப்போது സുരക്ഷിത സ്ക്രീൻ-ലോക്ക് കോൺഫിഗറേഷൻ വായിക്കുക.';

  @override
  String get cancelAction => 'రద్దు చేయి';

  @override
  String get checkAndInclude => 'తనిఖీ చేసి చేర్చు';

  @override
  String get checking => 'తనిఖీ చేస్తోంది…';

  @override
  String get reviewDeviceCheck => 'పరికర తనిఖీని సమీక్షించి సమ్మతి తెలపండి';

  @override
  String get removeObservation => 'పరికర పరిశీలనను తొలగించు';

  @override
  String get detailTitle => 'నివేదిక వివరాలు';

  @override
  String get ticketDetails => 'టికెట్ వివరాలు';

  @override
  String get refreshStatus => 'స్థితిని నవీకరించండి';

  @override
  String get latestUpdate => 'తాజా సమాచారం';

  @override
  String get statusLabel => 'స్థితి';

  @override
  String get statusSubmitted => 'సమర్పించబడింది';

  @override
  String get statusInReview => 'సమీక్షలో ఉంది';

  @override
  String get statusAwaitingEmployee => 'ఉద్యోగి స్పందన కోసం వేచి ఉంది';

  @override
  String get statusEscalated => 'ఉన్నత సమీక్షకు పంపబడింది';

  @override
  String get statusClosed => 'మూసివేయబడింది';

  @override
  String get submittedAt => 'సమర్పించబడింది';

  @override
  String get updatedAt => 'నవీకరించబడింది';

  @override
  String get timesInUtc => 'సమయాలు UTCలో చూపబడతాయి.';

  @override
  String get helpTitle => 'సహాయం, గోప్యత మరియు సెట్టింగ్‌లు';

  @override
  String get stayInControl => 'నియంత్రణ మీ చేతుల్లోనే ఉంటుంది.';

  @override
  String get helpIntro =>
      'ఏది పంచబడుతుంది, ఏది నిల్వ చేయబడుతుంది, ఈ దశలో ఏమి తనిఖీ చేయవచ్చో తెలుసుకోండి.';

  @override
  String get reportExplained => 'మీ నివేదిక గురించి';

  @override
  String get demoConnection => 'ప్రదర్శన కనెక్షన్';

  @override
  String get openAppSettings => 'ఈ యాప్ సెట్టింగ్‌లను తెరవండి';

  @override
  String get stepDescribe => 'వివరించు';

  @override
  String get stepReview => 'సమీక్షించు';

  @override
  String get stepSubmit => 'సమర్పించు';

  @override
  String get submittedStatements => 'సమర్పించిన ప్రకటనలు';

  @override
  String get employeeReported => 'ఉద్యోగి నివేదించారు';

  @override
  String get descriptionLabel => 'వివరణ';

  @override
  String get appNameLabel => 'యాప్ పేరు';

  @override
  String get evidenceNotesLabel => 'సాక్ష్య గమనికలు';

  @override
  String get notSupplied => 'అందించబడలేదు';

  @override
  String get demoEmployeeIdentity => 'ఉద్యోగి గుర్తింపు: demo-employee';

  @override
  String get optionalChecks => 'ఐచ్ఛిక తనిఖీలు';

  @override
  String get deviceObserved => 'పరికర పరిశీలన';

  @override
  String get noDeviceFacts => 'పరికర వాస్తవాలు ఏవీ చేర్చబడలేదు.';

  @override
  String get secureScreenLock => 'సురక్షిత స్క్రీన్ లాక్';

  @override
  String get configured => 'కాన్ఫిగర్ చేయబడింది';

  @override
  String get notConfigured => 'కాన్ఫిగర్ చేయబడలేదు';

  @override
  String get publicApiClientReported =>
      'ఆండ్రాయిడ్ పబ్లిక్ API · క్లయింట్ నివేదించింది';

  @override
  String get checkedAt => 'తనిఖీ చేసిన సమయం';

  @override
  String get observationDisclaimer =>
      'ఈ పరిశీలనలు రిమోట్ యాక్సెస్, భద్రతా ఉల్లంఘన లేదా అనుమతి භාවිතాన్ని ధృవీకరించవు.';

  @override
  String get helpStorage =>
      'నమూనా డెమో డేటా మాత్రమే. డ్రాఫ్ట్‌లు స్థానికంగా గుప్తీకరణ లేకుండా నిల్వ చేయబడతాయి. సమర్పించిన నివేదికలు స్థానిక API ద్వారా SQLite లో నిల్వ చేయబడతాయి. నిర్వాహక గమనికలు నిర్వాహక వీక్షణలోనే ఉంటాయి.';

  @override
  String get helpSettings =>
      'సెట్టింగ్‌లను తెరవడం వల్ల ఏ సెట్టింగ్‌లు మారవు. ఆండ్రాయిడ్ మరియు iOS లో మీరు ఈ యాప్ సెట్టింగ్‌లను సమీక్షించవచ్చు.';

  @override
  String get helpRoles =>
      'ఈ డెమోలో భద్రత మరియు డేటా రక్షణ వేర్వేరు సమీక్షకుల పాత్రలు.';

  @override
  String get settingsOpenError => 'సెట్టింగ్‌లను తెరవడం విఫలమైంది.';

  @override
  String get apiAddressLabel => 'API చిరునామా';

  @override
  String get apiBuildHint =>
      'బిల్డ్ లేదా రన్ చేస్తున్నప్పుడు API_BASE_URL ని సెట్ చేయండి.';

  @override
  String get voiceWelcome => 'మాట్లాడుకుందాం.';

  @override
  String get voiceWelcomeHint =>
      'ఏం జరిగిందో చెప్పండి. మాట్లాడవచ్చు లేదా టైప్ చేయవచ్చు.';

  @override
  String get voiceAssistant => 'అనువాచ్ సహాయకుడు';

  @override
  String get voiceYou => 'మీరు';

  @override
  String get voiceReady => 'వినడానికి సిద్ధం';

  @override
  String get voiceConnecting => 'కనెక్ట్ అవుతోంది…';

  @override
  String get voiceListening => 'వింటోంది';

  @override
  String get voiceThinking => 'ఆలోచిస్తోంది…';

  @override
  String get voiceSpeaking => 'మాట్లాడుతోంది';

  @override
  String get voiceEnding => 'ముగిస్తోంది…';

  @override
  String get voiceUnavailable => 'వాయిస్ అందుబాటులో లేదు. మీరు టైప్ చేయవచ్చు.';

  @override
  String get voicePartial => 'ప్రత్యక్ష లిప్యంతరీకరణ';

  @override
  String get voiceCorrect => 'లిప్యంతరీకరణను సరిచేయండి';

  @override
  String get voiceUse => 'నివేదికలో చేర్చండి';

  @override
  String get voiceDraft => 'నివేదిక ముసాయిదాను చూడండి';

  @override
  String get voiceStart => 'వాయిస్ ప్రారంభించండి';

  @override
  String get voiceEnd => 'వాయిస్ ఆపండి';

  @override
  String get voicePause => 'రికార్డింగ్ ఆపండి';

  @override
  String get voiceApply => 'సవరణను వర్తింపజేయండి';

  @override
  String get voiceType => 'సందేశాన్ని టైప్ చేయండి';

  @override
  String get noReports => 'ఇంకా నివేదికలు లేవు';

  @override
  String get reportHistoryHint =>
      'సమర్పించిన టికెట్లు, వాటి తాజా స్థితి ఇక్కడ కనిపిస్తాయి.';

  @override
  String get refreshReports => 'నివేదికలను నవీకరించండి';

  @override
  String get tryAgain => 'మళ్లీ ప్రయత్నించండి';

  @override
  String get showReports => 'నివేదికలు చూపించు';

  @override
  String get callPrompt =>
      'నాకు ఫోన్ చేసిన వ్యక్తి తనను ఇలా పరిచయం చేసుకున్నారు';

  @override
  String get messagePrompt => 'నాకు వచ్చిన సందేశం ఇలా చేయమని కోరింది';

  @override
  String get voiceLogoStart => 'అనువాచ్ లోగోతో వాయిస్ ప్రారంభించండి';

  @override
  String get accessOverview => 'యాప్ యాక్సెస్ అవలోకనం';

  @override
  String get accessBriefing => 'ప్రాప్యత సారాంశం';

  @override
  String get accessBriefingUnavailable =>
      'Gemini సారాంశం ఇక్కడ అందుబాటులో లేదు. యాప్‌లు, సెట్టింగ్‌లను పరికరంలో చూడవచ్చు.';

  @override
  String get voiceStartupNotice =>
      'నమూనా వివరాలను మాత్రమే ఉపయోగించండి. Android లో వాయిస్ ప్రారంభించే బటన్‌ను నొక్కినప్పుడు రికార్డింగ్ ప్రారంభమవుతుంది. మీరు వాయిస్ ఆపే వరకు లేదా చెక్ నుంచి బయటకు వెళ్లే వరకు మైక్రోఫోన్ ఆడియో రిపోర్టింగ్ సహాయకుడికి వెళ్తుంది.';

  @override
  String get chats => 'చాట్‌లు';

  @override
  String get newChat => 'కొత్త చాట్';

  @override
  String get reportsOverview => 'నివేదికల అవలోకనం';

  @override
  String get reportCountsUnavailable => 'నివేదికల సంఖ్య అందుబాటులో లేదు.';

  @override
  String get scamTips => 'మోసాల నివారణ చిట్కాలు';

  @override
  String get protectCodes =>
      'OTP, PIN గోప్యంగా ఉంచండి. కోడ్ అడిగితే కాల్ ముగించి సంస్థను నేరుగా సంప్రదించండి.';

  @override
  String get verifyRequests =>
      'వెంటనే చర్య తీసుకోమని లేదా లింక్ తెరవమని సందేశం చెబితే సంస్థ అధికారిక యాప్ లేదా వెబ్‌సైట్‌లో ధృవీకరించండి.';

  @override
  String get reportFraudPrompt =>
      'భారతదేశంలో ఆర్థిక సైబర్ మోసం జరిగితే వెంటనే 1930కి కాల్ చేయండి లేదా అధికారిక పోర్టల్‌లో నివేదించండి.';

  @override
  String get descriptionTranslation => 'వివరణను అనువదించండి';

  @override
  String get descriptionTranslationUnavailable =>
      'అనువాదం అందుబాటులో లేదు. అసలు వివరణ కింద ఉంది.';

  @override
  String get launcherApps => 'కనిపించే యాప్‌లు';

  @override
  String get nonLauncherApps => 'కనిపించని యాప్‌లు';

  @override
  String get appInventoryCoverage =>
      'Android చూపించే యాప్‌లు మాత్రమే జాబితాలో ఉంటాయి. ఐకాన్ లేకపోవడం లేదా అనుమతి ఉండటం దుర్వినియోగానికి రుజువు కాదు.';

  @override
  String get openAccessibilitySettings =>
      'Android ప్రాప్యత సెట్టింగ్‌లను తెరవండి';

  @override
  String get systemApps => 'సిస్టమ్ యాప్‌లు';

  @override
  String get uncategorizedApps => 'వర్గీకరించని యాప్‌లు';

  @override
  String get noMatchingApps => 'సరిపోలే యాప్‌లు లేవు.';

  @override
  String get otherPermissions => 'ఇతర అనుమతులు';

  @override
  String get uiReportUpdates => 'రిపోర్ట్ అప్‌డేట్‌లు';

  @override
  String get uiRenameChat => 'చాట్ పేరు మార్చండి';

  @override
  String get uiDeleteChat => 'చాట్ డిలీట్ చేయండి';

  @override
  String get uiDeleteChatConfirm => 'ఈ చాట్‌ను డిలీట్ చేయాలా?';

  @override
  String get uiReportingTranscript => 'రిపోర్టింగ్ ట్రాన్స్‌క్రిప్ట్';

  @override
  String get uiReportingAssistant => 'రిపోర్టింగ్ అసిస్టెంట్';

  @override
  String get uiEmployee => 'ఉద్యోగి';

  @override
  String get uiRemainingQuestions => 'మిగిలిన ప్రశ్నలు';

  @override
  String get uiAskingAssistant => 'రిపోర్టింగ్ అసిస్టెంట్‌ని అడుగుతోంది…';

  @override
  String get uiAskAssistant => 'రిపోర్టింగ్ అసిస్టెంట్‌ని అడగండి';

  @override
  String get uiIncludedLockCheck => 'చేర్చబడిన తనిఖీ: సెక్యూర్ స్క్రీన్ లాక్';

  @override
  String get uiReviewDeviceQuestion => 'డివైస్ సెట్టింగ్‌లను పరిశీలించాలా?';

  @override
  String get uiReviewDeviceExplain =>
      'Anuvach మీ స్క్రీన్ లాక్ మరియు ఎనేబుల్ చేసిన accessibility servicesను తనిఖీ చేస్తుంది. ఫలితాలు ఈ డివైస్‌లోనే ఉంటాయి.';

  @override
  String get uiReviewSettings => 'సెట్టింగ్‌లను పరిశీలించండి';

  @override
  String get uiAttachmentIncluded => 'మీరు ఈ మెసేజ్ పంపినప్పుడు జతచేయబడుతుంది';

  @override
  String get uiRetryVoice => 'వాయిస్‌ను మళ్లీ ప్రయత్నించండి';

  @override
  String get uiAttachFile => 'ఫైల్‌ను అటాచ్ చేయండి';

  @override
  String get uiAttachmentQuestion => 'ఈ అటాచ్‌మెంట్‌లో నేను దేనిని గమనించాలి?';

  @override
  String get uiBriefingHint =>
      'మీకు తెలియని సెట్టింగ్‌ల కోసం మీ స్క్రీన్ లాక్ మరియు ఎనేబుల్ చేసిన accessibility servicesను పరిశీలించండి.';

  @override
  String get uiReviewDeviceSettings => 'డివైస్ సెట్టింగ్‌లను పరిశీలించండి';

  @override
  String get uiAppsView => 'యాప్స్ వీక్షణ';

  @override
  String get uiSensitivePermissions => 'సున్నితమైన అనుమతులు';

  @override
  String get uiVisibleAppsExplore =>
      'కనిపించే యాప్‌లు · వివరాల కోసం ట్యాప్ చేయండి';

  @override
  String get uiCountsGranted => 'కౌంట్‌లు ఇచ్చిన యాక్సెస్‌ను చూపుతాయి.';

  @override
  String get uiNotObserved => 'గుర్తించబడలేదు';

  @override
  String get uiShowMoreApps => 'మరిన్ని యాప్‌లను చూపించండి';

  @override
  String get uiCamera => 'కెమెరా';

  @override
  String get uiMicrophone => 'మైక్రోఫోన్';

  @override
  String get uiLocation => 'లొకేషన్';

  @override
  String get uiContacts => 'కాంటాక్ట్స్';

  @override
  String get uiMessages => 'మెసేజ్‌లు';

  @override
  String get uiCyberCrimePortal => 'National Cyber Crime Reporting Portal';

  @override
  String get uiLivePreview => 'లైవ్ ప్రివ్యూ';

  @override
  String get uiAssistant => 'అసిస్టెంట్';

  @override
  String get uiSignInTagline =>
      'సెక్యూరిటీ మార్గదర్శకాలను పొందండి మరియు ఇన్సిడెంట్‌లను రిపోర్ట్ చేయండి.';

  @override
  String get uiSignInGoogle => 'Googleతో సైన్ ఇన్ చేయండి';

  @override
  String get uiHideDemoSignIn => 'డెమో సైన్-ఇన్‌ను దాచండి';

  @override
  String get uiShowDemoSignIn => 'Firebase డెమో సైన్-ఇన్';

  @override
  String get uiEmail => 'ఈమెయిల్';

  @override
  String get uiPassword => 'పాస్‌వర్డ్';

  @override
  String get uiSignInDemo => 'డెమోకి సైన్ ఇన్ చేయండి';

  @override
  String get msgGoogleSignInUnavailable =>
      'Google సైన్-ఇన్ అందుబాటులో లేదు. Firebase డెమో సైన్-ఇన్‌ను ఉపయోగించండి లేదా మీ అడ్మినిస్ట్రేటర్‌ను సంప్రదించండి.';

  @override
  String get msgSignInFailed =>
      'సైన్ ఇన్ చేయడం సాధ్యపడలేదు. మీ డెమో ఖాతా వివరాలను సరిచూసుకోండి.';

  @override
  String get msgAssistantUnavailable =>
      'రిపోర్టింగ్ అసిస్టెంట్ అందుబాటులో లేదు. మీరు టెక్స్ట్‌తో కొనసాగించవచ్చు.';

  @override
  String get msgFinishPending =>
      'ఈ రిపోర్ట్‌కు జోడించే ముందు పెండింగ్‌లో ఉన్న సమర్పణను పూర్తి చేయండి.';

  @override
  String get msgShortenDraft =>
      'ఈ స్టేట్‌మెంట్‌ను జోడించే ముందు ప్రస్తుత రిపోర్ట్ డ్రాఫ్ట్‌ను తగ్గించండి.';

  @override
  String get msgFinishPendingVoice =>
      'వాయిస్ డ్రాఫ్ట్‌ను జోడించే ముందు పెండింగ్‌లో ఉన్న సబ్మిషన్‌ను పూర్తి చేయండి.';

  @override
  String get msgShortenVoiceDraft =>
      'వాయిస్ డ్రాఫ్ట్‌ను జోడించే ముందు ఇప్పటికే ఉన్న డ్రాఫ్ట్‌ను తగ్గించండి.';

  @override
  String get msgDraftUnreadable =>
      'సేవ్ చేసిన డ్రాఫ్ట్‌ను చదవడం సాధ్యం కాలేదు. దయచేసి వివరాలను మళ్లీ నమోదు చేయండి.';

  @override
  String get msgDraftNotSaved =>
      'డ్రాఫ్ట్‌ను లోకల్‌గా సేవ్ చేయడం సాధ్యం కాలేదు.';

  @override
  String get msgChatNotSaved => 'ఈ డివైజ్‌లో చాట్ సేవ్ కాలేదు.';

  @override
  String get msgReviewFirst =>
      'ముందుగా ఈ రిపోర్ట్‌ను రివ్యూ చేసి కన్ఫర్మ్ చేయండి.';

  @override
  String get msgCleanupFailed =>
      'టికెట్ సేవ్ చేయబడింది, కానీ లోకల్ డ్రాఫ్ట్ క్లీనప్ విఫలమైంది. సురక్షితంగా మళ్లీ ప్రయత్నించండి.';

  @override
  String get msgNetwork =>
      'రిక్వెస్ట్ పూర్తి కాలేదు లేదా నెట్‌వర్క్ అందలేదు. మీ డ్రాఫ్ట్ భద్రంగా ఉంది. మీ ఇంటర్నెట్ కనెక్షన్‌ని చెక్ చేసి మళ్లీ ప్రయత్నించండి.';

  @override
  String get msgRequestFailed =>
      'రిక్వెస్ట్ విఫలమైంది. మీ డ్రాఫ్ట్ భద్రంగా ఉంది.';

  @override
  String get msgCheckUnavailable => 'చెక్ అందుబాటులో లేదు.';

  @override
  String get msgAttachmentType =>
      'గరిష్టంగా 8 MB వరకు ఉన్న ఇమేజ్, వీడియో లేదా PDFని ఎంచుకోండి.';

  @override
  String get msgFileOpen => 'ఎంచుకున్న ఫైల్‌ను ఓపెన్ చేయడం సాధ్యం కాలేదు.';

  @override
  String get msgAttachmentSend =>
      'అటాచ్‌మెంట్‌ను పంపడం సాధ్యం కాలేదు. మళ్లీ ప్రయత్నించండి.';

  @override
  String get msgDeviceAndroidOnly =>
      'డివైజ్ సెట్టింగ్‌ల రివ్యూ Androidలో అందుబాటులో ఉంది.';

  @override
  String get msgDeviceCanceled => 'డివైజ్ సెట్టింగ్‌ల రివ్యూ రద్దు చేయబడింది.';

  @override
  String get msgDeviceUnavailable =>
      'డివైజ్ సెట్టింగ్‌లు అందుబాటులో లేవు. వాటిని Android Settingsలో రివ్యూ చేయండి.';

  @override
  String get msgLockOn => 'సురక్షితమైన స్క్రీన్ లాక్ కాన్ఫిగర్ చేయబడింది.';

  @override
  String get msgLockOff =>
      'ఈ డివైజ్‌ను రక్షించడానికి Android Settingsలో PIN, ప్యాటర్న్ లేదా పాస్‌వర్డ్‌ను సెట్ చేయండి.';

  @override
  String get msgNoServices =>
      'ఎలాంటి యాక్సెసిబిలిటీ సర్వీసులు ఆన్‌లో లేవని Android రిపోర్ట్ చేస్తోంది.';

  @override
  String get msgServicesOn => 'ఆన్‌లో ఉన్న యాక్సెసిబిలిటీ సర్వీసులు:';

  @override
  String get msgServiceBoth =>
      'స్క్రీన్ కంటెంట్‌ను చదవగలదు మరియు సంజ్ఞలను (gestures) చేయగలదు.';

  @override
  String get msgServiceRead => 'స్క్రీన్ కంటెంట్‌ను చదవగలదు.';

  @override
  String get msgServiceGesture => 'సంజ్ఞలను (gestures) చేయగలదు.';

  @override
  String get msgReviewServices =>
      'Settings → Accessibility లో మీకు తెలియని సర్వీసులను రివ్యూ చేయండి, ముఖ్యంగా స్క్రీన్ కంటెంట్‌ను చదవగలిగే లేదా సంజ్ఞలను చేయగలిగే వాటిని పరిశీలించండి. మీకు నమ్మకమైన సర్వీసులను మాత్రమే ఉంచుకోండి.';

  @override
  String get msgBriefingLimits =>
      'ఈ తనిఖీలు స్క్రీన్ లాక్ మరియు యాక్సెసిబిలిటీకి మాత్రమే వర్తిస్తాయి. ఏదైనా సర్వీస్ ఆన్‌లో ఉన్నంత మాత్రాన దుర్వినియోగం జరిగినట్లు నిర్ధారించలేము.';

  @override
  String get msgVoiceFinishing => 'వాయిస్ ప్రాసెస్ పూర్తి చేస్తోంది…';

  @override
  String get msgVoiceStopped => 'వాయిస్ ఆగింది.';

  @override
  String get msgVoicePaused =>
      'వాయిస్ పాజ్ చేయబడింది. మళ్లీ ప్రారంభించండి లేదా టెక్స్ట్‌తో కొనసాగించండి.';

  @override
  String get msgVoiceLiveTimeout => 'లైవ్ వాయిస్ సమయం ముగిసింది.';

  @override
  String get msgVoicePartial =>
      'వాయిస్ డిస్‌కనెక్ట్ అయింది. పాక్షిక సమాధానం టెక్స్ట్ రూపంలో చూపబడింది.';

  @override
  String get msgVoiceConnecting => 'వాయిస్‌కి కనెక్ట్ అవుతోంది…';

  @override
  String get msgVoiceConnTimeout => 'వాయిస్ కనెక్షన్ సమయం ముగిసింది.';

  @override
  String get msgVoiceDisconnected => 'వాయిస్ డిస్‌కనెక్ట్ అయింది.';

  @override
  String get msgVoiceUnavailableShort => 'వాయిస్ అందుబాటులో లేదు.';

  @override
  String get msgVoiceUnavailableText =>
      'వాయిస్ అందుబాటులో లేదు. సమాధానం టెక్స్ట్ రూపంలో చూపబడింది.';

  @override
  String get msgMicStopped =>
      'మైక్రోఫోన్ ఆగింది. మళ్లీ ప్రారంభించండి లేదా టెక్స్ట్‌తో కొనసాగించండి.';

  @override
  String get msgMicUnavailable =>
      'మైక్రోఫోన్ అందుబాటులో లేదు. టెక్స్ట్‌తో కొనసాగించండి.';

  @override
  String get msgVoiceReplyTimeout =>
      'వాయిస్ రిప్లై సమయం ముగిసింది. దయచేసి మళ్లీ ప్రయత్నించండి.';

  @override
  String get msgVoiceNoAudio =>
      'వాయిస్ ఆడియో అందుబాటులో లేదు. సమాధానం టెక్స్ట్ రూపంలో చూపబడింది.';

  @override
  String get msgVoiceInterrupted => 'వాయిస్‌కి అంతరాయం కలిగింది.';

  @override
  String get msgPlaybackFailed =>
      'వాయిస్ ప్లేబ్యాక్ విఫలమైంది. సమాధానం అందుబాటులో ఉంటే టెక్స్ట్ రూపంలో చూపబడుతుంది.';

  @override
  String get msgVoiceReviewDraft =>
      'వాయిస్ ఆగింది. మీ టికెట్ డ్రాఫ్ట్‌ను రివ్యూ చేయండి.';

  @override
  String get msgVoiceReviewStatements =>
      'వాయిస్ ఆగింది. రికార్డ్ అయిన స్టేట్‌మెంట్‌లను రివ్యూ చేయండి.';

  @override
  String get msgMicStoppedText =>
      'మైక్రోఫోన్ ఆగింది. టెక్స్ట్‌తో కొనసాగించండి.';

  @override
  String get msgVoiceContinue =>
      'Voice ఆగింది. Textతో కొనసాగించండి లేదా మళ్లీ ప్రారంభించండి.';

  @override
  String get msgAttachmentAnswered =>
      'ఈ attachmentకి text ద్వారా సమాధానం ఇవ్వబడింది. మీరు voiceతో కొనసాగవచ్చు.';

  @override
  String get msgImageInterrupted =>
      'Image reply పూర్తి కావడానికి ముందే voice ఆగింది. మళ్లీ ప్రయత్నించడానికి దాన్ని మళ్లీ attach చేయండి.';

  @override
  String get msgReplyFailed =>
      'Reply పూర్తి కాలేదు. Voiceతో మళ్లీ ప్రయత్నించండి లేదా మీ మెసేజ్‌ను మళ్లీ పంపండి.';

  @override
  String get msgVoiceExpired =>
      'Voice session గడువు ముగిసింది. మళ్లీ ప్రారంభించండి లేదా textతో కొనసాగించండి.';

  @override
  String get msgVoiceDisconnectedRetry =>
      'Voice డిస్‌కనెక్ట్ అయింది. మళ్లీ ప్రారంభించండి లేదా textతో కొనసాగించండి.';

  @override
  String get msgVoiceServiceError =>
      'Voice సర్వీస్ replyని పూర్తి చేయలేకపోయింది.';

  @override
  String get msgLanguageChanged =>
      'భాష మార్చబడింది. కొత్త voice session ప్రారంభించండి లేదా textతో కొనసాగించండి.';

  @override
  String get uiChooseLanguage => 'మీ భాషను ఎంచుకోండి';

  @override
  String get uiAssistantVoice => 'సహాయకుని స్వరం';

  @override
  String get uiVoiceFemale => 'స్త్రీ';

  @override
  String get uiVoiceMale => 'పురుషుడు';

  @override
  String get profileTitle => 'ప్రొఫైల్';

  @override
  String get profileMyReports => 'నా నివేదికలు';

  @override
  String get profileWorkDetails => 'పని వివరాలు';

  @override
  String get profileNotice =>
      'ఈ పరికరంలో సేవ్ చేయబడుతుంది. మీ విభాగం, పనిచేసే ప్రదేశం, ఉద్యోగ హోదా మరియు పరికరం AI అసిస్టెంట్‌తో పంచుకోబడతాయి అలాగే మీరు సమర్పించే నివేదికలకు జోడించబడతాయి. మీ పేరు కాదు.';

  @override
  String get profileName => 'పేరు';

  @override
  String get profileDepartment => 'విభాగం';

  @override
  String get profileLocation => 'పనిచేసే ప్రదేశం';

  @override
  String get profileJobRole => 'ఉద్యోగ హోదా';

  @override
  String get profileDevice => 'పని పరికరం';

  @override
  String get profileSave => 'ప్రొఫైల్ సేవ్ చేయండి';

  @override
  String get profileSaved => 'ప్రొఫైల్ సేవ్ అయింది.';

  @override
  String get profileNotSaved => 'ఈ పరికరంలో ప్రొఫైల్ సేవ్ కాలేదు.';

  @override
  String get profileSignOut => 'సైన్ అవుట్';

  @override
  String get profileSignOutFailed => 'సైన్ అవుట్ కాలేదు. మళ్లీ ప్రయత్నించండి.';
}

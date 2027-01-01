// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'copy.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class CopyAr extends Copy {
  CopyAr([String locale = 'ar']) : super(locale);

  @override
  String get appName => 'Obelus';

  @override
  String get cancel => 'إلغاء';

  @override
  String get close => 'إغلاق';

  @override
  String get placeWhole => 'الملف بأكمله';

  @override
  String placeLine(int line) {
    return 'السطر $line';
  }

  @override
  String placeLines(int first, int last) {
    return 'الأسطر $first–$last';
  }

  @override
  String get projectMenu => 'المشاريع والإعدادات';

  @override
  String get projectOpen => 'فتح مشروع…';

  @override
  String get projectOpenRecent => 'فتح الأخيرة';

  @override
  String get projectRemove => 'إزالة من القائمة';

  @override
  String projectConfirmRemove(String name) {
    return 'هل تريد إزالة $name من القائمة؟';
  }

  @override
  String get projectConfirmRemoveText =>
      'يبقى مجلد المشروع وبيانات مراجعته كما هي. افتح المجلد مجددًا لتتابع من حيث توقفت.';

  @override
  String get projectGone => 'المجلد غير موجود';

  @override
  String get projectNone => 'افتح مجلد مشروع';

  @override
  String get projectEmptyTitle => 'افتح مجلد مشروع';

  @override
  String get projectEmptyText => 'اختر مجلد مشروع من جهازك، أو أفلته هنا.';

  @override
  String get projectFailed => 'تعذّر فتح المشروع. ربما نُقل مجلده أو حُذف.';

  @override
  String get projectGitMissing => 'لم يُعثر على git';

  @override
  String get projectGitMissingText =>
      'يعرض Obelus الملفات عبر git. ثبّته من git-scm.com ثم أعد المحاولة.';

  @override
  String get projectNotOpened => 'تعذّر فتح المشروع';

  @override
  String get projectNotOpenedText => 'ربما نُقل مجلده أو حُذف.';

  @override
  String get projectOpening => 'جارٍ فتح المشروع';

  @override
  String get projectDrop => 'أفلت مجلد المشروع لفتحه';

  @override
  String get settingLanguage => 'اللغة';

  @override
  String get settingTheme => 'السمة';

  @override
  String get settingThemeSystem => 'مزامنة مع نظام التشغيل';

  @override
  String get fileRootFolder => 'الجذر';

  @override
  String fileLineCount(int count) {
    final intl.NumberFormat countNumberFormat = intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString سطر',
      many: '$countString سطرًا',
      few: '$countString أسطر',
      two: 'سطران',
      one: 'سطر واحد',
      zero: 'لا أسطر',
    );
    return '$_temp0';
  }

  @override
  String get noteCodeApply => 'تطبيق';

  @override
  String get noteCodeUndo => 'تراجع';

  @override
  String get noteCodeChanged => 'تغيّرت هذه الأسطر، ولم يعد الكود الجديد مناسبًا.';

  @override
  String get noteCopied => 'تم النسخ';

  @override
  String get voiceTurnOff => 'إيقاف الميكروفون';

  @override
  String get voiceHush => 'إيقاف';

  @override
  String get voiceModelDownloadFailed => 'تعذّر تنزيل نماذج الكلام.';

  @override
  String get voiceModelRetry => 'إعادة المحاولة';

  @override
  String voiceModelProgress(String received, String total) {
    return 'جارٍ تنزيل نماذج الكلام، $received من $total';
  }

  @override
  String get voiceModelQuestion => 'هل تريد تنزيل نماذج الكلام؟';

  @override
  String voiceModelConsequence(String assistant, String size) {
    return 'يفهمك $assistant عبر Whisper ويتحدث عبر Supertonic. كلاهما يعمل محليًا ولا يغادر أي صوت هذا الجهاز. يشغلان $size من القرص ونحو 1 GB من ذاكرة RAM أثناء حديثك.';
  }

  @override
  String get voiceModelDownload => 'تنزيل';

  @override
  String get voiceModelRemoveQuestion => 'هل تريد حذف نماذج الكلام؟';

  @override
  String voiceModelRemoveConsequence(String size) {
    return 'سيؤدي هذا إلى تحرير $size من القرص. يمكنك تنزيلها مجددًا لاحقًا.';
  }

  @override
  String get menuFile => 'ملف';

  @override
  String get menuEdit => 'تحرير';

  @override
  String get menuView => 'عرض';

  @override
  String get menuWindow => 'نافذة';

  @override
  String get menuUndo => 'تراجع';

  @override
  String get menuRedo => 'إعادة';

  @override
  String get menuCut => 'قص';

  @override
  String get menuBack => 'رجوع';

  @override
  String get menuForward => 'تقدم';

  @override
  String get menuCopy => 'نسخ';

  @override
  String get menuPaste => 'لصق';

  @override
  String get menuSelectAll => 'تحديد الكل';

  @override
  String get menuLargerFont => 'تكبير حجم الخط';

  @override
  String get menuSmallerFont => 'تصغير حجم الخط';

  @override
  String get menuResetFont => 'إعادة تعيين حجم الخط';

  @override
  String get stageInvitation =>
      'لنستعرض هذا الكود معًا. اضغط على الميكروفون وتحدث، أو اكتب، أو انقر مجلدًا على الخريطة.';

  @override
  String stageInvitationChanged(int count) {
    final intl.NumberFormat countNumberFormat = intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'تغيّر $countString ملف وتنتظر موافقتك.',
      many: 'تغيّر $countString ملفًا وتنتظر موافقتك.',
      few: 'تغيّرت $countString ملفات وتنتظر موافقتك.',
      two: 'تغيّر ملفان وينتظران موافقتك.',
      one: 'تغيّر ملف واحد وينتظر موافقتك.',
      zero: 'لا ملفات متغيّرة تنتظر موافقتك.',
    );
    return '$_temp0 اضغط على الميكروفون ولنلقِ نظرة معًا.';
  }

  @override
  String get stageAsk => 'اسأل، أو اكتب أين تريد الذهاب';

  @override
  String stageTalk(String assistant) {
    return 'تحدث مع $assistant';
  }

  @override
  String get stageWrite => 'اسأل كتابةً';

  @override
  String get stageSpaceKey => 'مسافة';

  @override
  String get stageTalkHere => 'ناقش هذا';

  @override
  String get stageCode => 'الكود';

  @override
  String get stageMap => 'الخريطة';

  @override
  String get stageNotes => 'الملاحظات';

  @override
  String get stageConversation => 'المحادثة';

  @override
  String stageNoCode(String assistant) {
    return 'لا يوجد ملف مفتوح. اختر ملفًا من الخريطة، أو اسأل $assistant من أين تبدأ.';
  }

  @override
  String get stageNext => 'الخطوة التالية';

  @override
  String get mapLegend => 'كل شريط يمثل ملفًا، وارتفاعه هو عدد الأسطر.';

  @override
  String mapCount(int count) {
    final intl.NumberFormat countNumberFormat = intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString ملف',
      many: '$countString ملفًا',
      few: '$countString ملفات',
      two: 'ملفان',
      one: 'ملف واحد',
      zero: 'لا ملفات',
    );
    return '$_temp0';
  }

  @override
  String get standingChanged => 'تغيّرت';

  @override
  String get standingReviewed => 'تمت المراجعة';

  @override
  String get standingUnreviewed => 'بلا مراجعة';

  @override
  String standingGone(int count) {
    final intl.NumberFormat countNumberFormat = intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString محذوف',
      many: '$countString محذوفًا',
      few: '$countString محذوفة',
      two: 'محذوفان',
      one: 'محذوف واحد',
      zero: 'لا محذوفات',
    );
    return '$_temp0';
  }

  @override
  String get approve => 'موافقة';

  @override
  String get approveExplained => 'لقد راجعت هذا الملف';

  @override
  String get approvalWithdraw => 'سحب الموافقة';

  @override
  String get goBack => 'رجوع';

  @override
  String get goForward => 'تقدم';

  @override
  String get nextChange => 'التغيير التالي';

  @override
  String get previousChange => 'التغيير السابق';

  @override
  String get nextFile => 'الملف التالي';

  @override
  String changeLines(int count) {
    final intl.NumberFormat countNumberFormat = intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'تغيّر $countString سطر',
      many: 'تغيّر $countString سطرًا',
      few: 'تغيّرت $countString أسطر',
      two: 'تغيّر سطران',
      one: 'تغيّر سطر واحد',
      zero: 'لم يتغيّر أي سطر',
    );
    return '$_temp0';
  }

  @override
  String get changeBefore => 'قبل';

  @override
  String get changeAdded => 'سطر جديد';

  @override
  String get trialRunning => 'الاختبار قيد التشغيل';

  @override
  String get trialPassed => 'نجح الاختبار';

  @override
  String get trialFailed => 'فشل الاختبار';

  @override
  String get mapFolders => 'المجلدات';

  @override
  String get mapFiles => 'الملفات';

  @override
  String get mapOthers => 'أخرى';

  @override
  String get mapOwnFiles => 'ملفاته الخاصة';

  @override
  String get mapFileUnit => 'ملفات';

  @override
  String get mapLineUnit => 'أسطر';

  @override
  String noteNone(String assistant) {
    return 'لا ملاحظات بعد. قل «دوّن هذا» أثناء حديثك وسيكتبه $assistant. وقل «تذكّر هذا» لقاعدة دائمة.';
  }

  @override
  String get noteShow => 'إظهار في الكود';

  @override
  String get remove => 'حذف';

  @override
  String get noteConfirmRemove => 'هل تريد حذف هذه الملاحظة؟';

  @override
  String get removeIsFinal => 'لا يمكن التراجع عن هذا الإجراء.';

  @override
  String get noteNotWritten => 'لم يُكتب الكود الجديد في الملف';

  @override
  String memoryTitle(String assistant) {
    return 'ذاكرة $assistant';
  }

  @override
  String memoryConfirmRemove(String assistant) {
    return 'هل تريد أن ينسى $assistant هذا؟';
  }

  @override
  String get noteCopyAll => 'نسخ الكل بتنسيق Markdown';

  @override
  String get talkNone => 'لم تتحدثا بعد.';

  @override
  String companionSpeaking(String assistant) {
    return '$assistant يتحدث';
  }

  @override
  String get replyNotUnderstood => 'لم أفهم';

  @override
  String get replyExample => 'أعطني مثالًا';

  @override
  String get replyRepeat => 'أعد ما قلته';

  @override
  String companionThinking(String assistant) {
    return '$assistant يفكر';
  }

  @override
  String companionNotInstalled(String program, String homepage) {
    return '$program غير مثبّت على هذا الحاسوب. ثبّته من $homepage ثم حاول مجددًا.';
  }

  @override
  String companionNotSignedIn(String program) {
    return 'لم يتم تسجيل الدخول في $program. سجّل الدخول من الإعدادات > الذكاء الاصطناعي.';
  }

  @override
  String companionPaidLogin(String program) {
    return 'سُجّل الدخول في $program بمفتاح API، لذا كانت هذه المحادثة ستُحاسَب حسب الاستخدام. لم يبدأها Obelus. سجّل الدخول بخطتك من الإعدادات > الذكاء الاصطناعي.';
  }

  @override
  String companionLimitReached(String assistant, String time) {
    return 'بلغت حد خطة $assistant الخاصة بك. توقف Obelus حتى لا تُفرض أي رسوم إضافية. يتجدد الحد في $time.';
  }

  @override
  String companionStopped(String assistant, String message) {
    return 'تعذّر الوصول إلى $assistant. يمكنك السؤال مجددًا. $message';
  }

  @override
  String get settingVoice => 'الصوت';

  @override
  String get voiceWoman => 'أنثى';

  @override
  String get voiceMan => 'ذكر';

  @override
  String voiceNumbered(String kind, int number) {
    return '$kind $number';
  }

  @override
  String get voiceComputer => 'صوت النظام';

  @override
  String voiceSample(String assistant) {
    return 'مرحبًا، أنا $assistant. لنستعرض هذا الكود معًا.';
  }

  @override
  String get voiceModelLater => 'صوت النظام حاليًا';

  @override
  String get voiceProblemBlocked =>
      'لا يوجد إذن للميكروفون. اسمح لـ Obelus من «الخصوصية والأمن > الميكروفون» في إعدادات النظام.';

  @override
  String get voiceProblemNoMicrophone => 'لم يُعثر على ميكروفون. وصّل ميكروفونًا ثم أعد المحاولة.';

  @override
  String get voiceProblemInterrupted => 'انقطع الاستماع. اضغط على الميكروفون مجددًا.';

  @override
  String get voiceProblemModel => 'تعذّر تحميل نماذج الكلام. احذفها من الإعدادات ثم نزّلها مجددًا.';

  @override
  String get settingTitle => 'الإعدادات';

  @override
  String get settingOpen => 'الإعدادات…';

  @override
  String get settingFontSize => 'حجم الخط';

  @override
  String get settingDarkTheme => 'سمة داكنة';

  @override
  String get settingLightTheme => 'سمة فاتحة';

  @override
  String get settingFileIcons => 'أيقونات الملفات';

  @override
  String get settingNoFileIcons => 'بلا';

  @override
  String get settingFont => 'الخط';

  @override
  String get settingLineHeight => 'ارتفاع السطر';

  @override
  String get settingLineHeightMore => 'زيادة ارتفاع السطر';

  @override
  String get settingLineHeightLess => 'تقليل ارتفاع السطر';

  @override
  String get settingLigatures => 'تمكين الحروف المتصلة';

  @override
  String get settingModelSonnet => 'الافتراضي. ردود سريعة، الأنسب للمحادثة.';

  @override
  String get settingModelOpus => 'أعمق تحليل. يتأخر الرد الأول قليلًا.';

  @override
  String get settingModelHaiku => 'أخف نموذج، للأسئلة القصيرة.';

  @override
  String get settingAccount => 'الحساب';

  @override
  String get settingAccountPaid => 'مفتاح API';

  @override
  String get settingAccountNone => 'لم يتم تسجيل الدخول';

  @override
  String get settingAccountNote =>
      'تُحتسب المحادثات ضمن حد خطتك. لا يستخدم Obelus أي مفتاح API ويتوقف عند بلوغ الحد، فلا تُفرض رسوم إضافية.';

  @override
  String get statusShow => 'إظهار Obelus';

  @override
  String statusTalk(String assistant) {
    return 'تحدث مع $assistant';
  }

  @override
  String get statusSilence => 'إيقاف الميكروفون';

  @override
  String get statusQuit => 'إنهاء Obelus';

  @override
  String get settingAppearance => 'المظهر';

  @override
  String get settingEditor => 'المحرر';

  @override
  String get settingModel => 'النموذج';

  @override
  String get settingListening => 'تحويل الكلام إلى نص';

  @override
  String get settingSpeaking => 'تحويل النص إلى كلام';

  @override
  String get settingDisk => 'القرص';

  @override
  String get settingSpeechModels => 'نماذج الكلام';

  @override
  String get settingSpeechLocal => 'تعمل محليًا، ولا يغادر أي صوت هذا الجهاز.';

  @override
  String get voicePlay => 'تشغيل';

  @override
  String settingAssistantVoice(String assistant) {
    return 'صوت $assistant';
  }

  @override
  String get settingAssistantPage => 'الذكاء الاصطناعي';

  @override
  String get settingAssistant => 'المساعد';

  @override
  String settingAssistantNote(String assistant, String maker) {
    return 'يقرأ $assistant الملفات التي تتحدث عنها، لذا يُرسل نصها إلى $maker. تبقى موافقاتك وملاحظاتك وخريطتك عند التبديل.';
  }

  @override
  String get settingAccountChange => 'تغيير الحساب';

  @override
  String get settingSignIn => 'تسجيل الدخول';

  @override
  String get settingSignInWaiting =>
      'صفحة تسجيل الدخول مفتوحة في متصفحك. سجّل الدخول هناك وسيتابع Obelus تلقائيًا.';

  @override
  String get settingSignInFailed => 'لم يكتمل تسجيل الدخول.';

  @override
  String settingAccountChangeNote(String action, String program) {
    return 'يفتح «$action» صفحة تسجيل الدخول في متصفحك. سجّل الدخول هناك بالحساب الذي تريد استخدامه. ينتقل $program في الطرفية إليه أيضًا.';
  }

  @override
  String get settingLookAgain => 'تحقق مجددًا';

  @override
  String get reviewHistory => 'سجل المراجعات';

  @override
  String get reviewNow => 'كما هو الآن';

  @override
  String get reviewFirst => 'أول مراجعة';

  @override
  String get reviewBackToNow => 'العودة إلى الحالي';

  @override
  String reviewAt(String time) {
    return 'مراجعة $time';
  }

  @override
  String get tellingBack => 'الجملة السابقة';

  @override
  String get tellingForward => 'الجملة التالية';

  @override
  String get tellingPause => 'إيقاف مؤقت';

  @override
  String get tellingGoOn => 'متابعة';

  @override
  String get tellingGeneral => 'نظرة عامة';

  @override
  String get tellingQuestion => 'سؤال';

  @override
  String tellingStep(int step, int count) {
    return 'الخطوة $step من $count';
  }

  @override
  String tellingLeft(String time) {
    return 'بقي $time';
  }

  @override
  String tellingLeftAtLeast(String time) {
    return 'بقي $time على الأقل';
  }

  @override
  String get talkListen => 'استمع مجددًا';

  @override
  String get mapView => 'العرض';

  @override
  String get mapViewAutomatic => 'تلقائي';

  @override
  String get mapViewWave => 'موجة';

  @override
  String get mapViewSquares => 'مربعات';

  @override
  String get mapViewNames => 'قائمة';

  @override
  String get mapLegendSquares => 'كل مربع ملف.';
}

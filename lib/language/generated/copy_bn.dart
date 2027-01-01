// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'copy.dart';

// ignore_for_file: type=lint

/// The translations for Bengali Bangla (`bn`).
class CopyBn extends Copy {
  CopyBn([String locale = 'bn']) : super(locale);

  @override
  String get appName => 'Obelus';

  @override
  String get cancel => 'বাতিল';

  @override
  String get close => 'বন্ধ করুন';

  @override
  String get placeWhole => 'পুরো ফাইল';

  @override
  String placeLine(int line) {
    return 'লাইন $line';
  }

  @override
  String placeLines(int first, int last) {
    return 'লাইন $first–$last';
  }

  @override
  String get projectMenu => 'প্রজেক্ট ও সেটিংস';

  @override
  String get projectOpen => 'প্রজেক্ট খুলুন…';

  @override
  String get projectOpenRecent => 'সাম্প্রতিক খুলুন';

  @override
  String get projectRemove => 'তালিকা থেকে সরান';

  @override
  String projectConfirmRemove(String name) {
    return 'তালিকা থেকে $name সরাবেন?';
  }

  @override
  String get projectConfirmRemoveText =>
      'প্রজেক্ট ফোল্ডার ও এর রিভিউ ডেটা রেখে দেওয়া হবে। যেখানে থেমেছিলেন সেখান থেকে শুরু করতে ফোল্ডারটি আবার খুলুন।';

  @override
  String get projectGone => 'ফোল্ডার পাওয়া যায়নি';

  @override
  String get projectNone => 'একটি প্রজেক্ট ফোল্ডার খুলুন';

  @override
  String get projectEmptyTitle => 'একটি প্রজেক্ট ফোল্ডার খুলুন';

  @override
  String get projectEmptyText =>
      'আপনার কম্পিউটার থেকে একটি প্রজেক্ট ফোল্ডার বেছে নিন, অথবা এখানে ড্রপ করুন।';

  @override
  String get projectFailed => 'প্রজেক্টটি খোলা যায়নি। এর ফোল্ডার হয়তো সরানো বা মুছে ফেলা হয়েছে।';

  @override
  String get projectGitMissing => 'git পাওয়া যায়নি';

  @override
  String get projectGitMissingText =>
      'Obelus git দিয়ে ফাইলের তালিকা করে। git-scm.com থেকে ইনস্টল করে আবার চেষ্টা করুন।';

  @override
  String get projectNotOpened => 'প্রজেক্টটি খোলা যায়নি';

  @override
  String get projectNotOpenedText => 'এর ফোল্ডার হয়তো সরানো বা মুছে ফেলা হয়েছে।';

  @override
  String get projectOpening => 'প্রজেক্ট খোলা হচ্ছে';

  @override
  String get projectDrop => 'খুলতে প্রজেক্ট ফোল্ডারটি ড্রপ করুন';

  @override
  String get settingLanguage => 'ভাষা';

  @override
  String get settingTheme => 'থিম';

  @override
  String get settingThemeSystem => 'OS অনুযায়ী';

  @override
  String get fileRootFolder => 'রুট';

  @override
  String fileLineCount(int count) {
    final intl.NumberFormat countNumberFormat = intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countStringটি লাইন',
      one: '$countStringটি লাইন',
    );
    return '$_temp0';
  }

  @override
  String get noteCodeApply => 'প্রয়োগ করুন';

  @override
  String get noteCodeUndo => 'ফিরিয়ে নিন';

  @override
  String get noteCodeChanged => 'এই লাইনগুলো বদলে গেছে, নতুন কোড আর খাপ খায় না।';

  @override
  String get noteCopied => 'কপি হয়েছে';

  @override
  String get voiceTurnOff => 'মাইক্রোফোন বন্ধ করুন';

  @override
  String get voiceHush => 'থামান';

  @override
  String get voiceModelDownloadFailed => 'স্পিচ মডেল ডাউনলোড করা যায়নি।';

  @override
  String get voiceModelRetry => 'আবার চেষ্টা করুন';

  @override
  String voiceModelProgress(String received, String total) {
    return 'স্পিচ মডেল ডাউনলোড হচ্ছে, $total-এর মধ্যে $received';
  }

  @override
  String get voiceModelQuestion => 'স্পিচ মডেল ডাউনলোড করবেন?';

  @override
  String voiceModelConsequence(String assistant, String size) {
    return '$assistant Whisper দিয়ে আপনার কথা বোঝে এবং Supertonic দিয়ে কথা বলে। দুটিই এই কম্পিউটারে চলে, কোনো অডিও বাইরে যায় না। এগুলো ডিস্কে $size এবং কথা বলার সময় প্রায় 1 GB RAM নেয়।';
  }

  @override
  String get voiceModelDownload => 'ডাউনলোড';

  @override
  String get voiceModelRemoveQuestion => 'স্পিচ মডেল মুছে ফেলবেন?';

  @override
  String voiceModelRemoveConsequence(String size) {
    return 'এতে ডিস্কে $size জায়গা খালি হবে। পরে আবার ডাউনলোড করতে পারবেন।';
  }

  @override
  String get menuFile => 'ফাইল';

  @override
  String get menuEdit => 'সম্পাদনা';

  @override
  String get menuView => 'দেখুন';

  @override
  String get menuWindow => 'উইন্ডো';

  @override
  String get menuUndo => 'পূর্বাবস্থায় ফেরান';

  @override
  String get menuRedo => 'আবার করুন';

  @override
  String get menuCut => 'কাট';

  @override
  String get menuBack => 'পিছনে যান';

  @override
  String get menuForward => 'সামনে যান';

  @override
  String get menuCopy => 'কপি';

  @override
  String get menuPaste => 'পেস্ট';

  @override
  String get menuSelectAll => 'সব নির্বাচন করুন';

  @override
  String get menuLargerFont => 'ফন্টের আকার বাড়ান';

  @override
  String get menuSmallerFont => 'ফন্টের আকার কমান';

  @override
  String get menuResetFont => 'ফন্টের আকার রিসেট করুন';

  @override
  String get stageInvitation =>
      'চলুন একসাথে এই কোডটি দেখি। মাইক্রোফোন চেপে বলুন, টাইপ করুন, অথবা ম্যাপের কোনো ফোল্ডারে ক্লিক করুন।';

  @override
  String stageInvitationChanged(int count) {
    final intl.NumberFormat countNumberFormat = intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countStringটি ফাইল বদলেছে এবং আপনার অনুমোদনের অপেক্ষায় আছে।',
      one: '$countStringটি ফাইল বদলেছে এবং আপনার অনুমোদনের অপেক্ষায় আছে।',
    );
    return '$_temp0 মাইক্রোফোন চাপুন, একসাথে দেখি।';
  }

  @override
  String get stageAsk => 'জিজ্ঞাসা করুন, বা কোথায় যেতে চান লিখুন';

  @override
  String stageTalk(String assistant) {
    return '$assistant-এর সাথে কথা বলুন';
  }

  @override
  String get stageWrite => 'লিখে জিজ্ঞাসা করুন';

  @override
  String get stageSpaceKey => 'Space';

  @override
  String get stageTalkHere => 'এটি নিয়ে কথা বলুন';

  @override
  String get stageCode => 'কোড';

  @override
  String get stageMap => 'ম্যাপ';

  @override
  String get stageNotes => 'নোট';

  @override
  String get stageConversation => 'কথোপকথন';

  @override
  String stageNoCode(String assistant) {
    return 'কোনো ফাইল খোলা নেই। ম্যাপ থেকে একটি বেছে নিন, অথবা $assistant-কে জিজ্ঞাসা করুন কোথা থেকে শুরু করবেন।';
  }

  @override
  String get stageNext => 'পরবর্তী ধাপ';

  @override
  String get mapLegend => 'প্রতিটি বার একটি ফাইল, এর উচ্চতা হলো লাইনের সংখ্যা।';

  @override
  String mapCount(int count) {
    final intl.NumberFormat countNumberFormat = intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countStringটি ফাইল',
      one: '$countStringটি ফাইল',
    );
    return '$_temp0';
  }

  @override
  String get standingChanged => 'বদলেছে';

  @override
  String get standingReviewed => 'রিভিউ হয়েছে';

  @override
  String get standingUnreviewed => 'রিভিউ হয়নি';

  @override
  String standingGone(int count) {
    final intl.NumberFormat countNumberFormat = intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countStringটি মোছা হয়েছে',
      one: '$countStringটি মোছা হয়েছে',
    );
    return '$_temp0';
  }

  @override
  String get approve => 'অনুমোদন করুন';

  @override
  String get approveExplained => 'আমি এই ফাইলটি রিভিউ করেছি';

  @override
  String get approvalWithdraw => 'অনুমোদন ফিরিয়ে নিন';

  @override
  String get goBack => 'পিছনে';

  @override
  String get goForward => 'সামনে';

  @override
  String get nextChange => 'পরের পরিবর্তন';

  @override
  String get previousChange => 'আগের পরিবর্তন';

  @override
  String get nextFile => 'পরের ফাইল';

  @override
  String changeLines(int count) {
    final intl.NumberFormat countNumberFormat = intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countStringটি লাইন বদলেছে',
      one: '$countStringটি লাইন বদলেছে',
    );
    return '$_temp0';
  }

  @override
  String get changeBefore => 'আগে';

  @override
  String get changeAdded => 'নতুন লাইন';

  @override
  String get trialRunning => 'টেস্ট চলছে';

  @override
  String get trialPassed => 'টেস্ট পাস করেছে';

  @override
  String get trialFailed => 'টেস্ট ফেল করেছে';

  @override
  String get mapFolders => 'ফোল্ডার';

  @override
  String get mapFiles => 'ফাইল';

  @override
  String get mapOthers => 'অন্যান্য';

  @override
  String get mapOwnFiles => 'নিজস্ব ফাইল';

  @override
  String get mapFileUnit => 'ফাইল';

  @override
  String get mapLineUnit => 'লাইন';

  @override
  String noteNone(String assistant) {
    return 'এখনো কোনো নোট নেই। কথা বলার সময় বলুন “এটা নোট করো”, $assistant লিখে রাখবে। স্থায়ী নিয়মের জন্য বলুন “এটা মনে রাখো”।';
  }

  @override
  String get noteShow => 'কোডে দেখান';

  @override
  String get remove => 'মুছুন';

  @override
  String get noteConfirmRemove => 'এই নোটটি মুছবেন?';

  @override
  String get removeIsFinal => 'এটি আর ফেরানো যাবে না।';

  @override
  String get noteNotWritten => 'নতুন কোড ফাইলে লেখা হয়নি';

  @override
  String memoryTitle(String assistant) {
    return '$assistant-এর মেমরি';
  }

  @override
  String memoryConfirmRemove(String assistant) {
    return '$assistant কি এটি ভুলে যাবে?';
  }

  @override
  String get noteCopyAll => 'সব Markdown হিসেবে কপি করুন';

  @override
  String get talkNone => 'আপনি এখনো কথা বলেননি।';

  @override
  String companionSpeaking(String assistant) {
    return '$assistant কথা বলছে';
  }

  @override
  String get replyNotUnderstood => 'বুঝিনি';

  @override
  String get replyExample => 'উদাহরণ দিন';

  @override
  String get replyRepeat => 'আবার বলুন';

  @override
  String companionThinking(String assistant) {
    return '$assistant ভাবছে';
  }

  @override
  String companionNotInstalled(String program, String homepage) {
    return '$program এই কম্পিউটারে ইনস্টল করা নেই। $homepage থেকে ইনস্টল করে আবার চেষ্টা করুন।';
  }

  @override
  String companionNotSignedIn(String program) {
    return '$program-এ সাইন ইন করা নেই। সেটিংস > AI থেকে সাইন ইন করুন।';
  }

  @override
  String companionPaidLogin(String program) {
    return '$program একটি API কী দিয়ে সাইন ইন করা, তাই এই কথোপকথনের জন্য ব্যবহার অনুযায়ী চার্জ হতো। Obelus এটি শুরু করেনি। সেটিংস > AI থেকে আপনার প্ল্যান দিয়ে সাইন ইন করুন।';
  }

  @override
  String companionLimitReached(String assistant, String time) {
    return 'আপনার $assistant প্ল্যানের সীমা শেষ হয়েছে। যাতে বাড়তি কোনো চার্জ না হয়, তাই Obelus থেমে গেছে। সীমা $time-এ নবায়ন হবে।';
  }

  @override
  String companionStopped(String assistant, String message) {
    return '$assistant-এর সাথে যোগাযোগ করা যায়নি। আবার জিজ্ঞাসা করতে পারেন। $message';
  }

  @override
  String get settingVoice => 'কণ্ঠ';

  @override
  String get voiceWoman => 'নারী';

  @override
  String get voiceMan => 'পুরুষ';

  @override
  String voiceNumbered(String kind, int number) {
    return '$kind $number';
  }

  @override
  String get voiceComputer => 'সিস্টেমের কণ্ঠ';

  @override
  String voiceSample(String assistant) {
    return 'হ্যালো, আমি $assistant। চলুন একসাথে এই কোডটি দেখি।';
  }

  @override
  String get voiceModelLater => 'আপাতত সিস্টেমের কণ্ঠ';

  @override
  String get voiceProblemBlocked =>
      'মাইক্রোফোনের অনুমতি নেই। সিস্টেম সেটিংসে গোপনীয়তা ও নিরাপত্তা > মাইক্রোফোন থেকে Obelus-কে অনুমতি দিন।';

  @override
  String get voiceProblemNoMicrophone =>
      'কোনো মাইক্রোফোন পাওয়া যায়নি। একটি সংযুক্ত করে আবার চেষ্টা করুন।';

  @override
  String get voiceProblemInterrupted => 'শোনা বাধাগ্রস্ত হয়েছে। আবার মাইক্রোফোন চাপুন।';

  @override
  String get voiceProblemModel => 'স্পিচ মডেল লোড করা যায়নি। সেটিংস থেকে মুছে আবার ডাউনলোড করুন।';

  @override
  String get settingTitle => 'সেটিংস';

  @override
  String get settingOpen => 'সেটিংস…';

  @override
  String get settingFontSize => 'ফন্টের আকার';

  @override
  String get settingDarkTheme => 'ডার্ক থিম';

  @override
  String get settingLightTheme => 'লাইট থিম';

  @override
  String get settingFileIcons => 'ফাইল আইকন';

  @override
  String get settingNoFileIcons => 'কোনোটি নয়';

  @override
  String get settingFont => 'ফন্ট';

  @override
  String get settingLineHeight => 'লাইনের উচ্চতা';

  @override
  String get settingLineHeightMore => 'লাইনের উচ্চতা বাড়ান';

  @override
  String get settingLineHeightLess => 'লাইনের উচ্চতা কমান';

  @override
  String get settingLigatures => 'লিগেচার চালু করুন';

  @override
  String get settingModelSonnet => 'ডিফল্ট। দ্রুত উত্তর, কথোপকথনের জন্য সবচেয়ে ভালো।';

  @override
  String get settingModelOpus => 'সবচেয়ে গভীর বিশ্লেষণ। প্রথম উত্তর আসতে একটু বেশি সময় লাগে।';

  @override
  String get settingModelHaiku => 'সবচেয়ে হালকা মডেল, ছোট প্রশ্নের জন্য।';

  @override
  String get settingAccount => 'অ্যাকাউন্ট';

  @override
  String get settingAccountPaid => 'API কী';

  @override
  String get settingAccountNone => 'লগ ইন করা নেই';

  @override
  String get settingAccountNote =>
      'কথোপকথন আপনার প্ল্যানের সীমার মধ্যে গণনা হয়। Obelus কোনো API কী ব্যবহার করে না এবং সীমায় পৌঁছালে থেমে যায়, তাই বাড়তি কোনো চার্জ হয় না।';

  @override
  String get statusShow => 'Obelus দেখান';

  @override
  String statusTalk(String assistant) {
    return '$assistant-এর সাথে কথা বলুন';
  }

  @override
  String get statusSilence => 'মাইক্রোফোন বন্ধ করুন';

  @override
  String get statusQuit => 'Obelus থেকে প্রস্থান করুন';

  @override
  String get settingAppearance => 'চেহারা';

  @override
  String get settingEditor => 'এডিটর';

  @override
  String get settingModel => 'মডেল';

  @override
  String get settingListening => 'স্পিচ-টু-টেক্সট';

  @override
  String get settingSpeaking => 'টেক্সট-টু-স্পিচ';

  @override
  String get settingDisk => 'ডিস্ক';

  @override
  String get settingSpeechModels => 'স্পিচ মডেল';

  @override
  String get settingSpeechLocal => 'এগুলো এই কম্পিউটারেই চলে, কোনো অডিও বাইরে যায় না।';

  @override
  String get voicePlay => 'চালান';

  @override
  String settingAssistantVoice(String assistant) {
    return '$assistant-এর কণ্ঠ';
  }

  @override
  String get settingAssistantPage => 'AI';

  @override
  String get settingAssistant => 'অ্যাসিস্ট্যান্ট';

  @override
  String settingAssistantNote(String assistant, String maker) {
    return 'আপনি যে ফাইল নিয়ে কথা বলেন $assistant তা পড়ে, তাই সেগুলোর লেখা $maker-এর কাছে যায়। বদলালেও আপনার অনুমোদন, নোট ও ম্যাপ থেকে যায়।';
  }

  @override
  String get settingAccountChange => 'অ্যাকাউন্ট বদলান';

  @override
  String get settingSignIn => 'সাইন ইন করুন';

  @override
  String get settingSignInWaiting =>
      'সাইন ইন পেজ আপনার ব্রাউজারে খুলেছে। সেখানে সাইন ইন করুন, Obelus নিজেই এগিয়ে যাবে।';

  @override
  String get settingSignInFailed => 'সাইন ইন সম্পূর্ণ হয়নি।';

  @override
  String settingAccountChangeNote(String action, String program) {
    return '“$action” আপনার ব্রাউজারে সাইন ইন পেজ খোলে। যে অ্যাকাউন্ট ব্যবহার করতে চান সেটি দিয়ে সেখানে সাইন ইন করুন। টার্মিনালের $program-ও সেই অ্যাকাউন্টে চলে যায়।';
  }

  @override
  String get settingLookAgain => 'আবার দেখুন';

  @override
  String get reviewHistory => 'রিভিউর ইতিহাস';

  @override
  String get reviewNow => 'এখন যেমন আছে';

  @override
  String get reviewFirst => 'প্রথম রিভিউ';

  @override
  String get reviewBackToNow => 'এখনকার অবস্থায় ফিরুন';

  @override
  String reviewAt(String time) {
    return '$time-এর রিভিউ';
  }

  @override
  String get tellingBack => 'আগের বাক্য';

  @override
  String get tellingForward => 'পরের বাক্য';

  @override
  String get tellingPause => 'থামান';

  @override
  String get tellingGoOn => 'চালিয়ে যান';

  @override
  String get tellingGeneral => 'সংক্ষেপে';

  @override
  String get tellingQuestion => 'প্রশ্ন';

  @override
  String tellingStep(int step, int count) {
    return 'ধাপ $step / $count';
  }

  @override
  String tellingLeft(String time) {
    return 'আর $time বাকি';
  }

  @override
  String tellingLeftAtLeast(String time) {
    return 'অন্তত $time বাকি';
  }

  @override
  String get talkListen => 'আবার শুনুন';

  @override
  String get mapView => 'ভিউ';

  @override
  String get mapViewAutomatic => 'স্বয়ংক্রিয়';

  @override
  String get mapViewWave => 'তরঙ্গ';

  @override
  String get mapViewSquares => 'বর্গ';

  @override
  String get mapViewNames => 'তালিকা';

  @override
  String get mapLegendSquares => 'প্রতিটি বর্গ একটি ফাইল।';
}

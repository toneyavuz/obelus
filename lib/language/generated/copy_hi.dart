// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'copy.dart';

// ignore_for_file: type=lint

/// The translations for Hindi (`hi`).
class CopyHi extends Copy {
  CopyHi([String locale = 'hi']) : super(locale);

  @override
  String get appName => 'Obelus';

  @override
  String get cancel => 'रद्द करें';

  @override
  String get close => 'बंद करें';

  @override
  String get placeWhole => 'पूरी फ़ाइल';

  @override
  String placeLine(int line) {
    return 'लाइन $line';
  }

  @override
  String placeLines(int first, int last) {
    return 'लाइनें $first–$last';
  }

  @override
  String get projectMenu => 'प्रोजेक्ट और सेटिंग्स';

  @override
  String get projectOpen => 'प्रोजेक्ट खोलें…';

  @override
  String get projectOpenRecent => 'हाल का खोलें';

  @override
  String get projectRemove => 'सूची से हटाएँ';

  @override
  String projectConfirmRemove(String name) {
    return '$name को सूची से हटाएँ?';
  }

  @override
  String get projectConfirmRemoveText =>
      'प्रोजेक्ट फ़ोल्डर और उसका रिव्यू डेटा बना रहेगा। जहाँ छोड़ा था वहीं से शुरू करने के लिए फ़ोल्डर फिर से खोलें।';

  @override
  String get projectGone => 'फ़ोल्डर नहीं मिला';

  @override
  String get projectNone => 'प्रोजेक्ट फ़ोल्डर खोलें';

  @override
  String get projectEmptyTitle => 'प्रोजेक्ट फ़ोल्डर खोलें';

  @override
  String get projectEmptyText =>
      'अपने कंप्यूटर से कोई प्रोजेक्ट फ़ोल्डर चुनें, या उसे यहाँ ड्रॉप करें।';

  @override
  String get projectFailed =>
      'प्रोजेक्ट नहीं खुल सका। हो सकता है उसका फ़ोल्डर कहीं और ले जाया गया हो या मिटा दिया गया हो।';

  @override
  String get projectGitMissing => 'git नहीं मिला';

  @override
  String get projectGitMissingText =>
      'Obelus फ़ाइलों की सूची git से बनाता है। इसे git-scm.com से इंस्टॉल करें और फिर कोशिश करें।';

  @override
  String get projectNotOpened => 'प्रोजेक्ट नहीं खुल सका';

  @override
  String get projectNotOpenedText =>
      'हो सकता है उसका फ़ोल्डर कहीं और ले जाया गया हो या मिटा दिया गया हो।';

  @override
  String get projectOpening => 'प्रोजेक्ट खुल रहा है';

  @override
  String get projectDrop => 'खोलने के लिए प्रोजेक्ट फ़ोल्डर यहाँ ड्रॉप करें';

  @override
  String get settingLanguage => 'भाषा';

  @override
  String get settingTheme => 'थीम';

  @override
  String get settingThemeSystem => 'OS के अनुसार';

  @override
  String get fileRootFolder => 'रूट';

  @override
  String fileLineCount(int count) {
    final intl.NumberFormat countNumberFormat = intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString लाइनें',
      one: '$countString लाइन',
    );
    return '$_temp0';
  }

  @override
  String get noteCodeApply => 'लागू करें';

  @override
  String get noteCodeUndo => 'वापस करें';

  @override
  String get noteCodeChanged => 'ये लाइनें बदल गई हैं, नया कोड अब यहाँ फ़िट नहीं होता।';

  @override
  String get noteCopied => 'कॉपी हो गया';

  @override
  String get voiceTurnOff => 'माइक्रोफ़ोन बंद करें';

  @override
  String get voiceHush => 'रोकें';

  @override
  String get voiceModelDownloadFailed => 'स्पीच मॉडल डाउनलोड नहीं हो सके।';

  @override
  String get voiceModelRetry => 'फिर कोशिश करें';

  @override
  String voiceModelProgress(String received, String total) {
    return 'स्पीच मॉडल डाउनलोड हो रहे हैं, $total में से $received';
  }

  @override
  String get voiceModelQuestion => 'स्पीच मॉडल डाउनलोड करें?';

  @override
  String voiceModelConsequence(String assistant, String size) {
    return '$assistant आपको Whisper से समझता है और Supertonic से बोलता है। दोनों इसी कंप्यूटर पर चलते हैं और कोई ऑडियो इससे बाहर नहीं जाता। ये डिस्क पर $size जगह लेते हैं और बातचीत के दौरान लगभग 1 GB RAM।';
  }

  @override
  String get voiceModelDownload => 'डाउनलोड करें';

  @override
  String get voiceModelRemoveQuestion => 'स्पीच मॉडल मिटाएँ?';

  @override
  String voiceModelRemoveConsequence(String size) {
    return 'इससे डिस्क पर $size जगह खाली होगी। आप इन्हें बाद में फिर डाउनलोड कर सकते हैं।';
  }

  @override
  String get menuFile => 'फ़ाइल';

  @override
  String get menuEdit => 'संपादन';

  @override
  String get menuView => 'देखें';

  @override
  String get menuWindow => 'विंडो';

  @override
  String get menuUndo => 'पहले जैसा करें';

  @override
  String get menuRedo => 'फिर से करें';

  @override
  String get menuCut => 'काटें';

  @override
  String get menuBack => 'पीछे जाएँ';

  @override
  String get menuForward => 'आगे जाएँ';

  @override
  String get menuCopy => 'कॉपी करें';

  @override
  String get menuPaste => 'पेस्ट करें';

  @override
  String get menuSelectAll => 'सभी चुनें';

  @override
  String get menuLargerFont => 'फ़ॉन्ट आकार बढ़ाएँ';

  @override
  String get menuSmallerFont => 'फ़ॉन्ट आकार घटाएँ';

  @override
  String get menuResetFont => 'फ़ॉन्ट आकार रीसेट करें';

  @override
  String get stageInvitation =>
      'आइए, इस कोड को साथ मिलकर देखें। माइक्रोफ़ोन दबाकर बोलें, टाइप करें, या मैप पर किसी फ़ोल्डर पर क्लिक करें।';

  @override
  String stageInvitationChanged(int count) {
    final intl.NumberFormat countNumberFormat = intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString फ़ाइलें बदली हैं और आपके अप्रूवल का इंतज़ार कर रही हैं।',
      one: '$countString फ़ाइल बदली है और आपके अप्रूवल का इंतज़ार कर रही है।',
    );
    return '$_temp0 माइक्रोफ़ोन दबाएँ और साथ मिलकर देखें।';
  }

  @override
  String get stageAsk => 'पूछें, या लिखें कि कहाँ जाना है';

  @override
  String stageTalk(String assistant) {
    return '$assistant से बात करें';
  }

  @override
  String get stageWrite => 'लिखकर पूछें';

  @override
  String get stageSpaceKey => 'Space';

  @override
  String get stageTalkHere => 'इस पर बात करें';

  @override
  String get stageCode => 'कोड';

  @override
  String get stageMap => 'मैप';

  @override
  String get stageNotes => 'नोट्स';

  @override
  String get stageConversation => 'बातचीत';

  @override
  String stageNoCode(String assistant) {
    return 'कोई फ़ाइल खुली नहीं है। मैप से कोई चुनें, या $assistant से पूछें कि कहाँ से शुरू करें।';
  }

  @override
  String get stageNext => 'अगला कदम';

  @override
  String get mapLegend => 'हर पट्टी एक फ़ाइल है, उसकी ऊँचाई लाइनों की संख्या है।';

  @override
  String mapCount(int count) {
    final intl.NumberFormat countNumberFormat = intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString फ़ाइलें',
      one: '$countString फ़ाइल',
    );
    return '$_temp0';
  }

  @override
  String get standingChanged => 'बदली हुई';

  @override
  String get standingReviewed => 'रिव्यू पूरा';

  @override
  String get standingUnreviewed => 'बिना रिव्यू';

  @override
  String standingGone(int count) {
    final intl.NumberFormat countNumberFormat = intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString मिटाई गईं',
      one: '$countString मिटाई गई',
    );
    return '$_temp0';
  }

  @override
  String get approve => 'अप्रूव करें';

  @override
  String get approveExplained => 'मैंने इस फ़ाइल का रिव्यू कर लिया है';

  @override
  String get approvalWithdraw => 'अप्रूवल वापस लें';

  @override
  String get goBack => 'पीछे';

  @override
  String get goForward => 'आगे';

  @override
  String get nextChange => 'अगला बदलाव';

  @override
  String get previousChange => 'पिछला बदलाव';

  @override
  String get nextFile => 'अगली फ़ाइल';

  @override
  String changeLines(int count) {
    final intl.NumberFormat countNumberFormat = intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString लाइनें बदलीं',
      one: '$countString लाइन बदली',
    );
    return '$_temp0';
  }

  @override
  String get changeBefore => 'पहले';

  @override
  String get changeAdded => 'नई लाइन';

  @override
  String get trialRunning => 'टेस्ट चल रहा है';

  @override
  String get trialPassed => 'टेस्ट पास हुआ';

  @override
  String get trialFailed => 'टेस्ट फ़ेल हुआ';

  @override
  String get mapFolders => 'फ़ोल्डर';

  @override
  String get mapFiles => 'फ़ाइलें';

  @override
  String get mapOthers => 'अन्य';

  @override
  String get mapOwnFiles => 'अपनी फ़ाइलें';

  @override
  String get mapFileUnit => 'फ़ाइलें';

  @override
  String get mapLineUnit => 'लाइनें';

  @override
  String noteNone(String assistant) {
    return 'अभी कोई नोट नहीं है। बात करते हुए कहें “इसे नोट करो” और $assistant लिख लेगा। हमेशा लागू रहने वाले नियम के लिए कहें “इसे याद रखो”।';
  }

  @override
  String get noteShow => 'कोड में दिखाएँ';

  @override
  String get remove => 'मिटाएँ';

  @override
  String get noteConfirmRemove => 'यह नोट मिटाएँ?';

  @override
  String get removeIsFinal => 'इसे वापस नहीं लिया जा सकता।';

  @override
  String get noteNotWritten => 'नया कोड फ़ाइल में नहीं लिखा गया';

  @override
  String memoryTitle(String assistant) {
    return '$assistant की मेमोरी';
  }

  @override
  String memoryConfirmRemove(String assistant) {
    return 'क्या $assistant इसे भूल जाए?';
  }

  @override
  String get noteCopyAll => 'सब कुछ Markdown के रूप में कॉपी करें';

  @override
  String get talkNone => 'आपने अभी तक बात नहीं की है।';

  @override
  String companionSpeaking(String assistant) {
    return '$assistant बोल रहा है';
  }

  @override
  String get replyNotUnderstood => 'समझ नहीं आया';

  @override
  String get replyExample => 'उदाहरण दें';

  @override
  String get replyRepeat => 'फिर से बोलें';

  @override
  String companionThinking(String assistant) {
    return '$assistant सोच रहा है';
  }

  @override
  String companionNotInstalled(String program, String homepage) {
    return '$program इस कंप्यूटर पर इंस्टॉल नहीं है। इसे $homepage से इंस्टॉल करें, फिर दोबारा कोशिश करें।';
  }

  @override
  String companionNotSignedIn(String program) {
    return '$program में साइन इन नहीं है। सेटिंग्स > AI में साइन इन करें।';
  }

  @override
  String companionPaidLogin(String program) {
    return '$program API कुंजी से साइन इन है, इसलिए इस बातचीत का शुल्क उपयोग के हिसाब से लगता। Obelus ने इसे शुरू नहीं किया। सेटिंग्स > AI में अपने प्लान से साइन इन करें।';
  }

  @override
  String companionLimitReached(String assistant, String time) {
    return 'आपके $assistant प्लान की सीमा पूरी हो गई है। कोई अतिरिक्त शुल्क न लगे, इसलिए Obelus रुक गया। सीमा $time पर रीन्यू होगी।';
  }

  @override
  String companionStopped(String assistant, String message) {
    return '$assistant से संपर्क नहीं हो सका। आप दोबारा पूछ सकते हैं। $message';
  }

  @override
  String get settingVoice => 'आवाज़';

  @override
  String get voiceWoman => 'महिला';

  @override
  String get voiceMan => 'पुरुष';

  @override
  String voiceNumbered(String kind, int number) {
    return '$kind $number';
  }

  @override
  String get voiceComputer => 'सिस्टम की आवाज़';

  @override
  String voiceSample(String assistant) {
    return 'नमस्ते, मैं $assistant हूँ। आइए, इस कोड को साथ मिलकर देखें।';
  }

  @override
  String get voiceModelLater => 'फ़िलहाल सिस्टम की आवाज़';

  @override
  String get voiceProblemBlocked =>
      'माइक्रोफ़ोन की अनुमति नहीं है। सिस्टम सेटिंग्स में गोपनीयता और सुरक्षा > माइक्रोफ़ोन में Obelus को अनुमति दें।';

  @override
  String get voiceProblemNoMicrophone =>
      'कोई माइक्रोफ़ोन नहीं मिला। एक कनेक्ट करें और फिर कोशिश करें।';

  @override
  String get voiceProblemInterrupted => 'सुनना बीच में रुक गया। माइक्रोफ़ोन फिर दबाएँ।';

  @override
  String get voiceProblemModel =>
      'स्पीच मॉडल लोड नहीं हो सके। उन्हें सेटिंग्स में मिटाकर फिर डाउनलोड करें।';

  @override
  String get settingTitle => 'सेटिंग्स';

  @override
  String get settingOpen => 'सेटिंग्स…';

  @override
  String get settingFontSize => 'फ़ॉन्ट आकार';

  @override
  String get settingDarkTheme => 'डार्क थीम';

  @override
  String get settingLightTheme => 'लाइट थीम';

  @override
  String get settingFileIcons => 'फ़ाइल आइकन';

  @override
  String get settingNoFileIcons => 'कोई नहीं';

  @override
  String get settingFont => 'फ़ॉन्ट';

  @override
  String get settingLineHeight => 'लाइन की ऊँचाई';

  @override
  String get settingLineHeightMore => 'लाइन की ऊँचाई बढ़ाएँ';

  @override
  String get settingLineHeightLess => 'लाइन की ऊँचाई घटाएँ';

  @override
  String get settingLigatures => 'लिगेचर चालू करें';

  @override
  String get settingModelSonnet => 'डिफ़ॉल्ट। तेज़ जवाब, बातचीत के लिए सबसे अच्छा।';

  @override
  String get settingModelOpus => 'सबसे गहरा विश्लेषण। पहला जवाब थोड़ा देर से आता है।';

  @override
  String get settingModelHaiku => 'सबसे हल्का मॉडल, छोटे सवालों के लिए।';

  @override
  String get settingAccount => 'खाता';

  @override
  String get settingAccountPaid => 'API कुंजी';

  @override
  String get settingAccountNone => 'लॉग इन नहीं है';

  @override
  String get settingAccountNote =>
      'बातचीत आपके प्लान की सीमा में गिनी जाती है। Obelus कोई API कुंजी इस्तेमाल नहीं करता और सीमा पर रुक जाता है, इसलिए कोई अतिरिक्त शुल्क नहीं लगता।';

  @override
  String get statusShow => 'Obelus दिखाएँ';

  @override
  String statusTalk(String assistant) {
    return '$assistant से बात करें';
  }

  @override
  String get statusSilence => 'माइक्रोफ़ोन बंद करें';

  @override
  String get statusQuit => 'Obelus से बाहर निकलें';

  @override
  String get settingAppearance => 'रूप-रंग';

  @override
  String get settingEditor => 'एडिटर';

  @override
  String get settingModel => 'मॉडल';

  @override
  String get settingListening => 'स्पीच-टू-टेक्स्ट';

  @override
  String get settingSpeaking => 'टेक्स्ट-टू-स्पीच';

  @override
  String get settingDisk => 'डिस्क';

  @override
  String get settingSpeechModels => 'स्पीच मॉडल';

  @override
  String get settingSpeechLocal => 'ये इसी कंप्यूटर पर चलते हैं, कोई ऑडियो बाहर नहीं जाता।';

  @override
  String get voicePlay => 'चलाएँ';

  @override
  String settingAssistantVoice(String assistant) {
    return '$assistant की आवाज़';
  }

  @override
  String get settingAssistantPage => 'AI';

  @override
  String get settingAssistant => 'असिस्टेंट';

  @override
  String settingAssistantNote(String assistant, String maker) {
    return '$assistant उन फ़ाइलों को पढ़ता है जिन पर आप बात करते हैं, इसलिए उनका टेक्स्ट $maker को जाता है। बदलने पर आपकी स्वीकृतियाँ, नोट्स और मैप बने रहते हैं।';
  }

  @override
  String get settingAccountChange => 'अकाउंट बदलें';

  @override
  String get settingSignIn => 'साइन इन करें';

  @override
  String get settingSignInWaiting =>
      'साइन इन पेज आपके ब्राउज़र में खुल गया है। वहाँ साइन इन करें, Obelus अपने आप आगे बढ़ेगा।';

  @override
  String get settingSignInFailed => 'साइन इन पूरा नहीं हुआ।';

  @override
  String settingAccountChangeNote(String action, String program) {
    return '“$action” आपके ब्राउज़र में साइन इन पेज खोलता है। वहाँ उस अकाउंट से साइन इन करें जिसे आप इस्तेमाल करना चाहते हैं। टर्मिनल में $program भी उसी अकाउंट पर चला जाता है।';
  }

  @override
  String get settingLookAgain => 'फिर से जाँचें';

  @override
  String get reviewHistory => 'रिव्यू इतिहास';

  @override
  String get reviewNow => 'अभी जैसी है';

  @override
  String get reviewFirst => 'पहला रिव्यू';

  @override
  String get reviewBackToNow => 'अभी की स्थिति पर लौटें';

  @override
  String reviewAt(String time) {
    return '$time का रिव्यू';
  }

  @override
  String get tellingBack => 'पिछला वाक्य';

  @override
  String get tellingForward => 'अगला वाक्य';

  @override
  String get tellingPause => 'रोकें';

  @override
  String get tellingGoOn => 'जारी रखें';

  @override
  String get tellingGeneral => 'सार';

  @override
  String get tellingQuestion => 'सवाल';

  @override
  String tellingStep(int step, int count) {
    return 'चरण $step / $count';
  }

  @override
  String tellingLeft(String time) {
    return '$time बाकी';
  }

  @override
  String tellingLeftAtLeast(String time) {
    return 'कम से कम $time बाकी';
  }

  @override
  String get talkListen => 'फिर से सुनें';

  @override
  String get mapView => 'दृश्य';

  @override
  String get mapViewAutomatic => 'स्वचालित';

  @override
  String get mapViewWave => 'तरंग';

  @override
  String get mapViewSquares => 'वर्ग';

  @override
  String get mapViewNames => 'सूची';

  @override
  String get mapLegendSquares => 'हर वर्ग एक फ़ाइल है।';
}

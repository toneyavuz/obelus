// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'copy.dart';

// ignore_for_file: type=lint

/// The translations for Turkish (`tr`).
class CopyTr extends Copy {
  CopyTr([String locale = 'tr']) : super(locale);

  @override
  String get appName => 'Obelus';

  @override
  String get cancel => 'Vazgeç';

  @override
  String get close => 'Kapat';

  @override
  String get placeWhole => 'Tüm dosya';

  @override
  String placeLine(int line) {
    return 'Satır $line';
  }

  @override
  String placeLines(int first, int last) {
    return 'Satır $first–$last';
  }

  @override
  String get projectMenu => 'Projeler ve ayarlar';

  @override
  String get projectOpen => 'Proje aç…';

  @override
  String get projectOpenRecent => 'Son açılanlar';

  @override
  String get projectRemove => 'Listeden çıkar';

  @override
  String projectConfirmRemove(String name) {
    return '$name listeden çıkarılsın mı?';
  }

  @override
  String get projectConfirmRemoveText =>
      'Proje klasörü ve review kaydı silinmez. Klasörü yeniden açtığınızda kaldığınız yerden sürer.';

  @override
  String get projectGone => 'Klasör bulunamadı';

  @override
  String get projectNone => 'Bir proje klasörü açın';

  @override
  String get projectEmptyTitle => 'Bir proje klasörü açın';

  @override
  String get projectEmptyText =>
      'Bilgisayarınızdaki proje klasörünü seçin ya da buraya sürükleyin.';

  @override
  String get projectFailed => 'Proje açılamadı. Klasör taşınmış ya da silinmiş olabilir.';

  @override
  String get projectGitMissing => 'git bulunamadı';

  @override
  String get projectGitMissingText =>
      'Obelus dosya listesini git ile çıkarır. git-scm.com adresinden kurup yeniden deneyin.';

  @override
  String get projectNotOpened => 'Proje açılamadı';

  @override
  String get projectNotOpenedText => 'Klasör taşınmış ya da silinmiş olabilir.';

  @override
  String get projectOpening => 'Proje açılıyor';

  @override
  String get projectDrop => 'Açmak için proje klasörünü bırakın';

  @override
  String get settingLanguage => 'Dil';

  @override
  String get settingTheme => 'Tema';

  @override
  String get settingThemeSystem => 'Sistemle aynı';

  @override
  String get fileRootFolder => 'Kök dizin';

  @override
  String fileLineCount(int count) {
    final intl.NumberFormat countNumberFormat = intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return '$countString satır';
  }

  @override
  String get noteCodeApply => 'Uygula';

  @override
  String get noteCodeUndo => 'Geri al';

  @override
  String get noteCodeChanged => 'Bu satırlar değişmiş, yeni kod artık uymuyor.';

  @override
  String get noteCopied => 'Kopyalandı';

  @override
  String get voiceTurnOff => 'Mikrofonu kapat';

  @override
  String get voiceHush => 'Sustur';

  @override
  String get voiceModelDownloadFailed => 'Ses modelleri indirilemedi.';

  @override
  String get voiceModelRetry => 'Yeniden dene';

  @override
  String voiceModelProgress(String received, String total) {
    return 'Ses modelleri iniyor, $received / $total';
  }

  @override
  String get voiceModelQuestion => 'Ses modelleri indirilsin mi?';

  @override
  String voiceModelConsequence(String assistant, String size) {
    return '$assistant sizi Whisper ile anlar, Supertonic ile konuşur. İkisi de lokal çalışır, ses kaydı dışarı gönderilmez. $size disk, konuşurken yaklaşık 1 GB RAM kullanır.';
  }

  @override
  String get voiceModelDownload => 'İndir';

  @override
  String get voiceModelRemoveQuestion => 'Ses modelleri silinsin mi?';

  @override
  String voiceModelRemoveConsequence(String size) {
    return '$size disk alanı açılır. Sonra yeniden indirebilirsiniz.';
  }

  @override
  String get menuFile => 'Dosya';

  @override
  String get menuEdit => 'Düzen';

  @override
  String get menuView => 'Görünüm';

  @override
  String get menuWindow => 'Pencere';

  @override
  String get menuUndo => 'Geri Al';

  @override
  String get menuRedo => 'Yinele';

  @override
  String get menuCut => 'Kes';

  @override
  String get menuBack => 'Geri Dön';

  @override
  String get menuForward => 'İleri Git';

  @override
  String get menuCopy => 'Kopyala';

  @override
  String get menuPaste => 'Yapıştır';

  @override
  String get menuSelectAll => 'Tümünü Seç';

  @override
  String get menuLargerFont => 'Fontu Büyüt';

  @override
  String get menuSmallerFont => 'Fontu Küçült';

  @override
  String get menuResetFont => 'Fontu Sıfırla';

  @override
  String get stageInvitation =>
      'Bu kodu birlikte gezelim. Mikrofona basıp konuşun, yazın ya da haritada bir klasöre tıklayın.';

  @override
  String stageInvitationChanged(int count) {
    final intl.NumberFormat countNumberFormat = intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return '$countString dosya değişti, onayınızı bekliyor. Mikrofona basın, birlikte bakalım.';
  }

  @override
  String get stageAsk => 'Sorun ya da nereye gitmek istediğinizi yazın';

  @override
  String stageTalk(String assistant) {
    return '$assistant ile konuşun';
  }

  @override
  String get stageWrite => 'Yazarak sor';

  @override
  String get stageSpaceKey => 'Space';

  @override
  String get stageTalkHere => 'Burayı konuşalım';

  @override
  String get stageCode => 'Kod';

  @override
  String get stageMap => 'Harita';

  @override
  String get stageNotes => 'Notlar';

  @override
  String get stageConversation => 'Konuşma';

  @override
  String stageNoCode(String assistant) {
    String _temp0 = intl.Intl.selectLogic(assistant, {
      'Claude': 'Claude’a',
      'Codex': 'Codex’e',
      'other': 'Gemini’ye',
    });
    return 'Açık dosya yok. Haritadan bir dosya seçin ya da $_temp0 nereden başlayacağınızı sorun.';
  }

  @override
  String get stageNext => 'Sonraki adım';

  @override
  String get mapLegend => 'Her çubuk bir dosya, boyu satır sayısı.';

  @override
  String mapCount(int count) {
    final intl.NumberFormat countNumberFormat = intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return '$countString dosya';
  }

  @override
  String get standingChanged => 'değişti';

  @override
  String get standingReviewed => 'review edildi';

  @override
  String get standingUnreviewed => 'review edilmedi';

  @override
  String standingGone(int count) {
    final intl.NumberFormat countNumberFormat = intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return '$countString silindi';
  }

  @override
  String get approve => 'Onayla';

  @override
  String get approveExplained => 'Bu dosyayı review ettim';

  @override
  String get approvalWithdraw => 'Onayı geri al';

  @override
  String get goBack => 'Geri';

  @override
  String get goForward => 'İleri';

  @override
  String get nextChange => 'Sonraki değişiklik';

  @override
  String get previousChange => 'Önceki değişiklik';

  @override
  String get nextFile => 'Sonraki dosya';

  @override
  String changeLines(int count) {
    final intl.NumberFormat countNumberFormat = intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return '$countString satır değişti';
  }

  @override
  String get changeBefore => 'Önceki hâli';

  @override
  String get changeAdded => 'Yeni satır';

  @override
  String get trialRunning => 'Test çalışıyor';

  @override
  String get trialPassed => 'Test geçti';

  @override
  String get trialFailed => 'Test kaldı';

  @override
  String get mapFolders => 'Klasörler';

  @override
  String get mapFiles => 'Dosyalar';

  @override
  String get mapOthers => 'Diğer';

  @override
  String get mapOwnFiles => 'kendi dosyaları';

  @override
  String get mapFileUnit => 'dosya';

  @override
  String get mapLineUnit => 'satır';

  @override
  String noteNone(String assistant) {
    return 'Henüz not yok. Konuşurken “bunu not al” deyin, $assistant yazsın. Kalıcı bir kural için “bunu hatırla” deyin.';
  }

  @override
  String get noteShow => 'Kodda göster';

  @override
  String get remove => 'Sil';

  @override
  String get noteConfirmRemove => 'Bu not silinsin mi?';

  @override
  String get removeIsFinal => 'Bu işlem geri alınamaz.';

  @override
  String get noteNotWritten => 'Yeni kod dosyaya yazılamadı';

  @override
  String memoryTitle(String assistant) {
    String _temp0 = intl.Intl.selectLogic(assistant, {
      'Claude': 'Claude’un',
      'Codex': 'Codex’in',
      'other': 'Gemini’nin',
    });
    return '$_temp0 hafızası';
  }

  @override
  String memoryConfirmRemove(String assistant) {
    return '$assistant bunu unutsun mu?';
  }

  @override
  String get noteCopyAll => 'Tümünü Markdown olarak kopyala';

  @override
  String get talkNone => 'Henüz konuşmadınız.';

  @override
  String companionSpeaking(String assistant) {
    return '$assistant konuşuyor';
  }

  @override
  String get replyNotUnderstood => 'Anlamadım';

  @override
  String get replyExample => 'Örnekle anlat';

  @override
  String get replyRepeat => 'Tekrar söyle';

  @override
  String companionThinking(String assistant) {
    return '$assistant düşünüyor';
  }

  @override
  String companionNotInstalled(String program, String homepage) {
    return '$program bu bilgisayarda kurulu değil. $homepage adresinden kurun, sonra yeniden deneyin.';
  }

  @override
  String companionNotSignedIn(String program) {
    return '$program oturumu açık değil. Ayarlar > Yapay zekâ sayfasından oturum açın.';
  }

  @override
  String companionPaidLogin(String program) {
    return '$program bir API anahtarıyla açık, konuşma ücretli olurdu. Obelus bu yüzden başlatmadı. Ayarlar > Yapay zekâ sayfasından planınızla giriş yapın.';
  }

  @override
  String companionLimitReached(String assistant, String time) {
    return '$assistant planınızın limiti doldu. Ek ücret çıkmasın diye Obelus durdu. Limit $time itibarıyla yenileniyor.';
  }

  @override
  String companionStopped(String assistant, String message) {
    String _temp0 = intl.Intl.selectLogic(assistant, {
      'Claude': 'Claude’a',
      'Codex': 'Codex’e',
      'other': 'Gemini’ye',
    });
    return '$_temp0 ulaşılamadı. Yeniden sorabilirsiniz. $message';
  }

  @override
  String get settingVoice => 'Ses';

  @override
  String get voiceWoman => 'Kadın';

  @override
  String get voiceMan => 'Erkek';

  @override
  String voiceNumbered(String kind, int number) {
    return '$kind $number';
  }

  @override
  String get voiceComputer => 'Sistem sesi';

  @override
  String voiceSample(String assistant) {
    return 'Merhaba, ben $assistant. Bu kodu birlikte gezelim.';
  }

  @override
  String get voiceModelLater => 'Şimdilik sistem sesi';

  @override
  String get voiceProblemBlocked =>
      'Mikrofon izni yok. Sistem ayarlarında Gizlilik ve Güvenlik > Mikrofon altından Obelus’a izin verin.';

  @override
  String get voiceProblemNoMicrophone => 'Mikrofon bulunamadı. Bir mikrofon takıp yeniden deneyin.';

  @override
  String get voiceProblemInterrupted => 'Dinleme yarıda kesildi. Mikrofona yeniden dokunun.';

  @override
  String get voiceProblemModel => 'Ses modelleri yüklenemedi. Ayarlardan silip yeniden indirin.';

  @override
  String get settingTitle => 'Ayarlar';

  @override
  String get settingOpen => 'Ayarlar…';

  @override
  String get settingFontSize => 'Font size';

  @override
  String get settingDarkTheme => 'Dark tema';

  @override
  String get settingLightTheme => 'Light tema';

  @override
  String get settingFileIcons => 'Dosya ikonları';

  @override
  String get settingNoFileIcons => 'İkon yok';

  @override
  String get settingFont => 'Font';

  @override
  String get settingLineHeight => 'Line height';

  @override
  String get settingLineHeightMore => 'Line Height’ı Artır';

  @override
  String get settingLineHeightLess => 'Line Height’ı Azalt';

  @override
  String get settingLigatures => 'Ligature’ları kullan';

  @override
  String get settingModelSonnet => 'Default. Hızlı yanıt verir, konuşmaya en uygunu.';

  @override
  String get settingModelOpus => 'En derin analiz. İlk yanıt biraz geç gelir.';

  @override
  String get settingModelHaiku => 'En hafif model, kısa sorular için.';

  @override
  String get settingAccount => 'Hesap';

  @override
  String get settingAccountPaid => 'API anahtarı';

  @override
  String get settingAccountNone => 'Oturum açık değil';

  @override
  String get settingAccountNote =>
      'Konuşmalar planınızın limitinden düşer. Obelus API anahtarı kullanmaz ve limit dolunca durur, ek ücret çıkmaz.';

  @override
  String get statusShow => 'Obelus’u Göster';

  @override
  String statusTalk(String assistant) {
    return '$assistant ile Konuş';
  }

  @override
  String get statusSilence => 'Mikrofonu Kapat';

  @override
  String get statusQuit => 'Obelus’tan Çık';

  @override
  String get settingAppearance => 'Görünüm';

  @override
  String get settingEditor => 'Editör';

  @override
  String get settingModel => 'Model';

  @override
  String get settingListening => 'Speech-to-text';

  @override
  String get settingSpeaking => 'Text-to-speech';

  @override
  String get settingDisk => 'Disk';

  @override
  String get settingSpeechModels => 'Ses modelleri';

  @override
  String get settingSpeechLocal => 'Lokal çalışır, ses kaydı dışarı gönderilmez.';

  @override
  String get voicePlay => 'Dinle';

  @override
  String settingAssistantVoice(String assistant) {
    String _temp0 = intl.Intl.selectLogic(assistant, {
      'Claude': 'Claude’un',
      'Codex': 'Codex’in',
      'other': 'Gemini’nin',
    });
    return '$_temp0 sesi';
  }

  @override
  String get settingAssistantPage => 'Yapay zekâ';

  @override
  String get settingAssistant => 'Asistan';

  @override
  String settingAssistantNote(String assistant, String maker) {
    return '$assistant konuştuğunuz dosyaları okur, metinleri $maker sunucularına gider. Geçiş yaptığınızda onaylarınız, notlarınız ve haritanız aynen kalır.';
  }

  @override
  String get settingAccountChange => 'Hesap değiştir';

  @override
  String get settingSignIn => 'Oturum aç';

  @override
  String get settingSignInWaiting =>
      'Giriş sayfası tarayıcınızda açıldı. Orada giriş yapın, Obelus kendiliğinden devam eder.';

  @override
  String get settingSignInFailed => 'Giriş tamamlanmadı.';

  @override
  String settingAccountChangeNote(String action, String program) {
    return '“$action” giriş sayfasını tarayıcınızda açar. Kullanmak istediğiniz hesapla orada giriş yapın. Terminaldeki $program de aynı hesaba geçer.';
  }

  @override
  String get settingLookAgain => 'Yeniden kontrol et';

  @override
  String get reviewHistory => 'Review geçmişi';

  @override
  String get reviewNow => 'Şimdiki hâli';

  @override
  String get reviewFirst => 'ilk review';

  @override
  String get reviewBackToNow => 'Şimdiki hâline dön';

  @override
  String reviewAt(String time) {
    return '$time review’u';
  }

  @override
  String get tellingBack => 'Bir cümle geri';

  @override
  String get tellingForward => 'Sonraki cümle';

  @override
  String get tellingPause => 'Duraklat';

  @override
  String get tellingGoOn => 'Devam et';

  @override
  String get tellingGeneral => 'Genel';

  @override
  String get tellingQuestion => 'Soru';

  @override
  String tellingStep(int step, int count) {
    return 'Adım $step / $count';
  }

  @override
  String tellingLeft(String time) {
    return '$time kaldı';
  }

  @override
  String tellingLeftAtLeast(String time) {
    return 'en az $time kaldı';
  }

  @override
  String get talkListen => 'Yeniden dinle';

  @override
  String get mapView => 'Görünüm';

  @override
  String get mapViewAutomatic => 'Otomatik';

  @override
  String get mapViewWave => 'Dalga';

  @override
  String get mapViewSquares => 'Kareler';

  @override
  String get mapViewNames => 'Liste';

  @override
  String get mapLegendSquares => 'Her kare bir dosya.';
}

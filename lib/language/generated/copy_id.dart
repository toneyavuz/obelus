// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'copy.dart';

// ignore_for_file: type=lint

/// The translations for Indonesian (`id`).
class CopyId extends Copy {
  CopyId([String locale = 'id']) : super(locale);

  @override
  String get appName => 'Obelus';

  @override
  String get cancel => 'Batal';

  @override
  String get close => 'Tutup';

  @override
  String get placeWhole => 'Seluruh file';

  @override
  String placeLine(int line) {
    return 'Baris $line';
  }

  @override
  String placeLines(int first, int last) {
    return 'Baris $first–$last';
  }

  @override
  String get projectMenu => 'Proyek dan pengaturan';

  @override
  String get projectOpen => 'Buka proyek…';

  @override
  String get projectOpenRecent => 'Buka terbaru';

  @override
  String get projectRemove => 'Hapus dari daftar';

  @override
  String projectConfirmRemove(String name) {
    return 'Hapus $name dari daftar?';
  }

  @override
  String get projectConfirmRemoveText =>
      'Folder proyek dan data review-nya tetap disimpan. Buka lagi folder itu untuk melanjutkan dari tempat terakhir.';

  @override
  String get projectGone => 'Folder tidak ditemukan';

  @override
  String get projectNone => 'Buka folder proyek';

  @override
  String get projectEmptyTitle => 'Buka folder proyek';

  @override
  String get projectEmptyText => 'Pilih folder proyek di komputer Anda, atau jatuhkan di sini.';

  @override
  String get projectFailed =>
      'Proyek tidak dapat dibuka. Foldernya mungkin telah dipindahkan atau dihapus.';

  @override
  String get projectGitMissing => 'git tidak ditemukan';

  @override
  String get projectGitMissingText =>
      'Obelus mendaftar file lewat git. Instal dari git-scm.com lalu coba lagi.';

  @override
  String get projectNotOpened => 'Proyek tidak dapat dibuka';

  @override
  String get projectNotOpenedText => 'Foldernya mungkin telah dipindahkan atau dihapus.';

  @override
  String get projectOpening => 'Membuka proyek';

  @override
  String get projectDrop => 'Jatuhkan folder proyek untuk membukanya';

  @override
  String get settingLanguage => 'Bahasa';

  @override
  String get settingTheme => 'Tema';

  @override
  String get settingThemeSystem => 'Ikuti OS';

  @override
  String get fileRootFolder => 'Root';

  @override
  String fileLineCount(int count) {
    final intl.NumberFormat countNumberFormat = intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$countString baris');
    return '$_temp0';
  }

  @override
  String get noteCodeApply => 'Terapkan';

  @override
  String get noteCodeUndo => 'Kembalikan';

  @override
  String get noteCodeChanged => 'Baris ini sudah berubah, kode baru tidak lagi cocok.';

  @override
  String get noteCopied => 'Disalin';

  @override
  String get voiceTurnOff => 'Matikan mikrofon';

  @override
  String get voiceHush => 'Hentikan';

  @override
  String get voiceModelDownloadFailed => 'Model suara tidak dapat diunduh.';

  @override
  String get voiceModelRetry => 'Coba lagi';

  @override
  String voiceModelProgress(String received, String total) {
    return 'Mengunduh model suara, $received dari $total';
  }

  @override
  String get voiceModelQuestion => 'Unduh model suara?';

  @override
  String voiceModelConsequence(String assistant, String size) {
    return '$assistant memahami Anda lewat Whisper dan berbicara lewat Supertonic. Keduanya berjalan secara lokal dan tidak ada audio yang keluar dari komputer ini. Ukurannya $size di disk dan memakai sekitar 1 GB RAM selama Anda berbicara.';
  }

  @override
  String get voiceModelDownload => 'Unduh';

  @override
  String get voiceModelRemoveQuestion => 'Hapus model suara?';

  @override
  String voiceModelRemoveConsequence(String size) {
    return 'Ini mengosongkan $size ruang disk. Anda dapat mengunduhnya lagi nanti.';
  }

  @override
  String get menuFile => 'File';

  @override
  String get menuEdit => 'Edit';

  @override
  String get menuView => 'Lihat';

  @override
  String get menuWindow => 'Jendela';

  @override
  String get menuUndo => 'Urungkan';

  @override
  String get menuRedo => 'Ulangi';

  @override
  String get menuCut => 'Potong';

  @override
  String get menuBack => 'Kembali';

  @override
  String get menuForward => 'Maju';

  @override
  String get menuCopy => 'Salin';

  @override
  String get menuPaste => 'Tempel';

  @override
  String get menuSelectAll => 'Pilih Semua';

  @override
  String get menuLargerFont => 'Perbesar Ukuran Font';

  @override
  String get menuSmallerFont => 'Perkecil Ukuran Font';

  @override
  String get menuResetFont => 'Atur Ulang Ukuran Font';

  @override
  String get stageInvitation =>
      'Mari telusuri kode ini bersama. Tekan mikrofon lalu bicara, ketik, atau klik folder di peta.';

  @override
  String stageInvitationChanged(int count) {
    final intl.NumberFormat countNumberFormat = intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString file berubah dan menunggu persetujuan Anda.',
    );
    return '$_temp0 Tekan mikrofon dan mari kita lihat bersama.';
  }

  @override
  String get stageAsk => 'Tanyakan, atau tulis mau ke mana';

  @override
  String stageTalk(String assistant) {
    return 'Bicara dengan $assistant';
  }

  @override
  String get stageWrite => 'Tanya lewat tulisan';

  @override
  String get stageSpaceKey => 'Spasi';

  @override
  String get stageTalkHere => 'Bahas ini';

  @override
  String get stageCode => 'Kode';

  @override
  String get stageMap => 'Peta';

  @override
  String get stageNotes => 'Catatan';

  @override
  String get stageConversation => 'Percakapan';

  @override
  String stageNoCode(String assistant) {
    return 'Tidak ada file yang terbuka. Pilih satu di peta, atau tanyakan kepada $assistant harus mulai dari mana.';
  }

  @override
  String get stageNext => 'Langkah berikutnya';

  @override
  String get mapLegend => 'Setiap batang adalah satu file, tingginya adalah jumlah baris.';

  @override
  String mapCount(int count) {
    final intl.NumberFormat countNumberFormat = intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$countString file');
    return '$_temp0';
  }

  @override
  String get standingChanged => 'berubah';

  @override
  String get standingReviewed => 'sudah direview';

  @override
  String get standingUnreviewed => 'belum direview';

  @override
  String standingGone(int count) {
    final intl.NumberFormat countNumberFormat = intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return '$countString dihapus';
  }

  @override
  String get approve => 'Setujui';

  @override
  String get approveExplained => 'Saya sudah mereview file ini';

  @override
  String get approvalWithdraw => 'Tarik persetujuan';

  @override
  String get goBack => 'Kembali';

  @override
  String get goForward => 'Maju';

  @override
  String get nextChange => 'Perubahan berikutnya';

  @override
  String get previousChange => 'Perubahan sebelumnya';

  @override
  String get nextFile => 'File berikutnya';

  @override
  String changeLines(int count) {
    final intl.NumberFormat countNumberFormat = intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString baris berubah',
    );
    return '$_temp0';
  }

  @override
  String get changeBefore => 'Sebelumnya';

  @override
  String get changeAdded => 'Baris baru';

  @override
  String get trialRunning => 'Tes sedang berjalan';

  @override
  String get trialPassed => 'Tes lulus';

  @override
  String get trialFailed => 'Tes gagal';

  @override
  String get mapFolders => 'Folder';

  @override
  String get mapFiles => 'File';

  @override
  String get mapOthers => 'Lainnya';

  @override
  String get mapOwnFiles => 'file miliknya sendiri';

  @override
  String get mapFileUnit => 'file';

  @override
  String get mapLineUnit => 'baris';

  @override
  String noteNone(String assistant) {
    return 'Belum ada catatan. Ucapkan “catat ini” saat berbicara dan $assistant akan menulisnya. Ucapkan “ingat ini” untuk aturan yang tetap berlaku.';
  }

  @override
  String get noteShow => 'Tampilkan di kode';

  @override
  String get remove => 'Hapus';

  @override
  String get noteConfirmRemove => 'Hapus catatan ini?';

  @override
  String get removeIsFinal => 'Tindakan ini tidak dapat diurungkan.';

  @override
  String get noteNotWritten => 'Kode baru tidak ditulis ke file';

  @override
  String memoryTitle(String assistant) {
    return 'Memori $assistant';
  }

  @override
  String memoryConfirmRemove(String assistant) {
    return 'Apakah $assistant harus melupakan ini?';
  }

  @override
  String get noteCopyAll => 'Salin semua sebagai Markdown';

  @override
  String get talkNone => 'Anda belum berbicara.';

  @override
  String companionSpeaking(String assistant) {
    return '$assistant sedang berbicara';
  }

  @override
  String get replyNotUnderstood => 'Saya tidak paham';

  @override
  String get replyExample => 'Beri contoh';

  @override
  String get replyRepeat => 'Ulangi';

  @override
  String companionThinking(String assistant) {
    return '$assistant sedang berpikir';
  }

  @override
  String companionNotInstalled(String program, String homepage) {
    return '$program belum terpasang di komputer ini. Pasang dari $homepage, lalu coba lagi.';
  }

  @override
  String companionNotSignedIn(String program) {
    return '$program belum masuk. Masuklah di Pengaturan > AI.';
  }

  @override
  String companionPaidLogin(String program) {
    return '$program masuk dengan kunci API, jadi percakapan ini akan ditagih sesuai pemakaian. Obelus tidak memulainya. Masuklah dengan paket Anda di Pengaturan > AI.';
  }

  @override
  String companionLimitReached(String assistant, String time) {
    return 'Batas paket $assistant Anda sudah tercapai. Obelus berhenti agar tidak ada biaya tambahan. Batas diperbarui pada $time.';
  }

  @override
  String companionStopped(String assistant, String message) {
    return '$assistant tidak dapat dihubungi. Anda dapat bertanya lagi. $message';
  }

  @override
  String get settingVoice => 'Suara';

  @override
  String get voiceWoman => 'Perempuan';

  @override
  String get voiceMan => 'Laki-laki';

  @override
  String voiceNumbered(String kind, int number) {
    return '$kind $number';
  }

  @override
  String get voiceComputer => 'Suara sistem';

  @override
  String voiceSample(String assistant) {
    return 'Halo, saya $assistant. Mari telusuri kode ini bersama.';
  }

  @override
  String get voiceModelLater => 'Suara sistem dulu';

  @override
  String get voiceProblemBlocked =>
      'Tidak ada izin mikrofon. Izinkan Obelus di Privasi & Keamanan > Mikrofon pada pengaturan sistem.';

  @override
  String get voiceProblemNoMicrophone =>
      'Mikrofon tidak ditemukan. Sambungkan satu lalu coba lagi.';

  @override
  String get voiceProblemInterrupted => 'Pendengaran terputus. Tekan mikrofon lagi.';

  @override
  String get voiceProblemModel =>
      'Model suara tidak dapat dimuat. Hapus di pengaturan lalu unduh lagi.';

  @override
  String get settingTitle => 'Pengaturan';

  @override
  String get settingOpen => 'Pengaturan…';

  @override
  String get settingFontSize => 'Ukuran font';

  @override
  String get settingDarkTheme => 'Tema gelap';

  @override
  String get settingLightTheme => 'Tema terang';

  @override
  String get settingFileIcons => 'Ikon file';

  @override
  String get settingNoFileIcons => 'Tidak ada';

  @override
  String get settingFont => 'Font';

  @override
  String get settingLineHeight => 'Tinggi baris';

  @override
  String get settingLineHeightMore => 'Tambah Tinggi Baris';

  @override
  String get settingLineHeightLess => 'Kurangi Tinggi Baris';

  @override
  String get settingLigatures => 'Aktifkan ligatur';

  @override
  String get settingModelSonnet => 'Default. Respons cepat, paling cocok untuk mengobrol.';

  @override
  String get settingModelOpus => 'Analisis paling mendalam. Respons pertama sedikit lebih lama.';

  @override
  String get settingModelHaiku => 'Model paling ringan, untuk pertanyaan singkat.';

  @override
  String get settingAccount => 'Akun';

  @override
  String get settingAccountPaid => 'Kunci API';

  @override
  String get settingAccountNone => 'Belum login';

  @override
  String get settingAccountNote =>
      'Percakapan dihitung dalam batas paket Anda. Obelus tidak memakai kunci API dan berhenti saat mencapai batas, jadi tidak ada biaya tambahan.';

  @override
  String get statusShow => 'Tampilkan Obelus';

  @override
  String statusTalk(String assistant) {
    return 'Bicara dengan $assistant';
  }

  @override
  String get statusSilence => 'Matikan Mikrofon';

  @override
  String get statusQuit => 'Keluar dari Obelus';

  @override
  String get settingAppearance => 'Tampilan';

  @override
  String get settingEditor => 'Editor';

  @override
  String get settingModel => 'Model';

  @override
  String get settingListening => 'Ucapan ke teks';

  @override
  String get settingSpeaking => 'Teks ke ucapan';

  @override
  String get settingDisk => 'Disk';

  @override
  String get settingSpeechModels => 'Model suara';

  @override
  String get settingSpeechLocal =>
      'Model berjalan secara lokal, tidak ada audio yang keluar dari komputer ini.';

  @override
  String get voicePlay => 'Putar';

  @override
  String settingAssistantVoice(String assistant) {
    return 'Suara $assistant';
  }

  @override
  String get settingAssistantPage => 'AI';

  @override
  String get settingAssistant => 'Asisten';

  @override
  String settingAssistantNote(String assistant, String maker) {
    return '$assistant membaca file yang Anda bicarakan, jadi teksnya dikirim ke $maker. Persetujuan, catatan, dan peta Anda tetap ada saat berganti.';
  }

  @override
  String get settingAccountChange => 'Ganti akun';

  @override
  String get settingSignIn => 'Masuk';

  @override
  String get settingSignInWaiting =>
      'Halaman masuk terbuka di browser Anda. Masuklah di sana dan Obelus akan lanjut sendiri.';

  @override
  String get settingSignInFailed => 'Proses masuk tidak selesai.';

  @override
  String settingAccountChangeNote(String action, String program) {
    return '“$action” membuka halaman masuk di browser Anda. Masuklah di sana dengan akun yang ingin dipakai. $program di terminal juga beralih ke akun itu.';
  }

  @override
  String get settingLookAgain => 'Periksa lagi';

  @override
  String get reviewHistory => 'Riwayat review';

  @override
  String get reviewNow => 'Keadaan sekarang';

  @override
  String get reviewFirst => 'review pertama';

  @override
  String get reviewBackToNow => 'Kembali ke sekarang';

  @override
  String reviewAt(String time) {
    return 'Review $time';
  }

  @override
  String get tellingBack => 'Kalimat sebelumnya';

  @override
  String get tellingForward => 'Kalimat berikutnya';

  @override
  String get tellingPause => 'Jeda';

  @override
  String get tellingGoOn => 'Lanjutkan';

  @override
  String get tellingGeneral => 'Gambaran umum';

  @override
  String get tellingQuestion => 'Pertanyaan';

  @override
  String tellingStep(int step, int count) {
    return 'Langkah $step dari $count';
  }

  @override
  String tellingLeft(String time) {
    return 'Sisa $time';
  }

  @override
  String tellingLeftAtLeast(String time) {
    return 'Sisa minimal $time';
  }

  @override
  String get talkListen => 'Dengarkan lagi';

  @override
  String get mapView => 'Tampilan';

  @override
  String get mapViewAutomatic => 'Otomatis';

  @override
  String get mapViewWave => 'Gelombang';

  @override
  String get mapViewSquares => 'Kotak';

  @override
  String get mapViewNames => 'Daftar';

  @override
  String get mapLegendSquares => 'Setiap kotak adalah satu file.';
}

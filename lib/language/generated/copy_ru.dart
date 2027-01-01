// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'copy.dart';

// ignore_for_file: type=lint

/// The translations for Russian (`ru`).
class CopyRu extends Copy {
  CopyRu([String locale = 'ru']) : super(locale);

  @override
  String get appName => 'Obelus';

  @override
  String get cancel => 'Отмена';

  @override
  String get close => 'Закрыть';

  @override
  String get placeWhole => 'Весь файл';

  @override
  String placeLine(int line) {
    return 'Строка $line';
  }

  @override
  String placeLines(int first, int last) {
    return 'Строки $first–$last';
  }

  @override
  String get projectMenu => 'Проекты и параметры';

  @override
  String get projectOpen => 'Открыть проект…';

  @override
  String get projectOpenRecent => 'Открыть недавние';

  @override
  String get projectRemove => 'Убрать из списка';

  @override
  String projectConfirmRemove(String name) {
    return 'Убрать $name из списка?';
  }

  @override
  String get projectConfirmRemoveText =>
      'Папка проекта и данные ревью сохранятся. Откройте папку снова, чтобы продолжить с того же места.';

  @override
  String get projectGone => 'Папка не найдена';

  @override
  String get projectNone => 'Откройте папку проекта';

  @override
  String get projectEmptyTitle => 'Откройте папку проекта';

  @override
  String get projectEmptyText => 'Выберите папку проекта на компьютере или перетащите её сюда.';

  @override
  String get projectFailed =>
      'Не удалось открыть проект. Возможно, его папку переместили или удалили.';

  @override
  String get projectGitMissing => 'git не найден';

  @override
  String get projectGitMissingText =>
      'Obelus получает список файлов через git. Установите его с git-scm.com и повторите попытку.';

  @override
  String get projectNotOpened => 'Не удалось открыть проект';

  @override
  String get projectNotOpenedText => 'Возможно, его папку переместили или удалили.';

  @override
  String get projectOpening => 'Открытие проекта';

  @override
  String get projectDrop => 'Перетащите сюда папку проекта, чтобы открыть';

  @override
  String get settingLanguage => 'Язык';

  @override
  String get settingTheme => 'Тема';

  @override
  String get settingThemeSystem => 'Как в ОС';

  @override
  String get fileRootFolder => 'Корень';

  @override
  String fileLineCount(int count) {
    final intl.NumberFormat countNumberFormat = intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString строки',
      many: '$countString строк',
      few: '$countString строки',
      one: '$countString строка',
    );
    return '$_temp0';
  }

  @override
  String get noteCodeApply => 'Применить';

  @override
  String get noteCodeUndo => 'Откатить';

  @override
  String get noteCodeChanged => 'Эти строки изменились, новый код больше не подходит.';

  @override
  String get noteCopied => 'Скопировано';

  @override
  String get voiceTurnOff => 'Выключить микрофон';

  @override
  String get voiceHush => 'Остановить';

  @override
  String get voiceModelDownloadFailed => 'Не удалось скачать речевые модели.';

  @override
  String get voiceModelRetry => 'Повторить';

  @override
  String voiceModelProgress(String received, String total) {
    return 'Скачивание речевых моделей, $received из $total';
  }

  @override
  String get voiceModelQuestion => 'Скачать речевые модели?';

  @override
  String voiceModelConsequence(String assistant, String size) {
    return '$assistant понимает вас через Whisper и говорит через Supertonic. Обе модели работают локально, звук не покидает этот компьютер. Они занимают $size на диске и около 1 ГБ ОЗУ, пока вы разговариваете.';
  }

  @override
  String get voiceModelDownload => 'Скачать';

  @override
  String get voiceModelRemoveQuestion => 'Удалить речевые модели?';

  @override
  String voiceModelRemoveConsequence(String size) {
    return 'Освободится $size на диске. Модели можно скачать снова позже.';
  }

  @override
  String get menuFile => 'Файл';

  @override
  String get menuEdit => 'Правка';

  @override
  String get menuView => 'Вид';

  @override
  String get menuWindow => 'Окно';

  @override
  String get menuUndo => 'Отменить';

  @override
  String get menuRedo => 'Повторить';

  @override
  String get menuCut => 'Вырезать';

  @override
  String get menuBack => 'Назад';

  @override
  String get menuForward => 'Вперед';

  @override
  String get menuCopy => 'Копировать';

  @override
  String get menuPaste => 'Вставить';

  @override
  String get menuSelectAll => 'Выделить все';

  @override
  String get menuLargerFont => 'Увеличить размер шрифта';

  @override
  String get menuSmallerFont => 'Уменьшить размер шрифта';

  @override
  String get menuResetFont => 'Сбросить размер шрифта';

  @override
  String get stageInvitation =>
      'Давайте вместе пройдёмся по этому коду. Нажмите на микрофон и говорите, напишите или щёлкните папку на карте.';

  @override
  String stageInvitationChanged(int count) {
    final intl.NumberFormat countNumberFormat = intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString файла изменены и ждут',
      many: '$countString файлов изменены и ждут',
      few: '$countString файла изменены и ждут',
      one: '$countString файл изменён и ждёт',
    );
    return '$_temp0 вашего одобрения. Нажмите на микрофон, и посмотрим вместе.';
  }

  @override
  String get stageAsk => 'Спросите или напишите, куда перейти';

  @override
  String stageTalk(String assistant) {
    return 'Поговорить с $assistant';
  }

  @override
  String get stageWrite => 'Спросить письменно';

  @override
  String get stageSpaceKey => 'Пробел';

  @override
  String get stageTalkHere => 'Обсудить это';

  @override
  String get stageCode => 'Код';

  @override
  String get stageMap => 'Карта';

  @override
  String get stageNotes => 'Заметки';

  @override
  String get stageConversation => 'Беседа';

  @override
  String stageNoCode(String assistant) {
    return 'Нет открытого файла. Выберите файл на карте или спросите у $assistant, с чего начать.';
  }

  @override
  String get stageNext => 'Следующий шаг';

  @override
  String get mapLegend => 'Каждый столбец — это файл, его высота — число строк.';

  @override
  String mapCount(int count) {
    final intl.NumberFormat countNumberFormat = intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString файла',
      many: '$countString файлов',
      few: '$countString файла',
      one: '$countString файл',
    );
    return '$_temp0';
  }

  @override
  String get standingChanged => 'изменены';

  @override
  String get standingReviewed => 'ревью пройдено';

  @override
  String get standingUnreviewed => 'без ревью';

  @override
  String standingGone(int count) {
    final intl.NumberFormat countNumberFormat = intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString удалено',
      many: '$countString удалено',
      few: '$countString удалено',
      one: '$countString удалён',
    );
    return '$_temp0';
  }

  @override
  String get approve => 'Одобрить';

  @override
  String get approveExplained => 'Ревью этого файла выполнено';

  @override
  String get approvalWithdraw => 'Отозвать одобрение';

  @override
  String get goBack => 'Назад';

  @override
  String get goForward => 'Вперед';

  @override
  String get nextChange => 'Следующее изменение';

  @override
  String get previousChange => 'Предыдущее изменение';

  @override
  String get nextFile => 'Следующий файл';

  @override
  String changeLines(int count) {
    final intl.NumberFormat countNumberFormat = intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Изменено $countString строки',
      many: 'Изменено $countString строк',
      few: 'Изменены $countString строки',
      one: 'Изменена $countString строка',
    );
    return '$_temp0';
  }

  @override
  String get changeBefore => 'Было';

  @override
  String get changeAdded => 'Новая строка';

  @override
  String get trialRunning => 'Тест выполняется';

  @override
  String get trialPassed => 'Тест пройден';

  @override
  String get trialFailed => 'Тест не пройден';

  @override
  String get mapFolders => 'Папки';

  @override
  String get mapFiles => 'Файлы';

  @override
  String get mapOthers => 'Прочее';

  @override
  String get mapOwnFiles => 'собственные файлы';

  @override
  String get mapFileUnit => 'файлы';

  @override
  String get mapLineUnit => 'строки';

  @override
  String noteNone(String assistant) {
    return 'Заметок пока нет. Скажите во время разговора «запиши это», и $assistant запишет. Для постоянного правила скажите «запомни это».';
  }

  @override
  String get noteShow => 'Показать в коде';

  @override
  String get remove => 'Удалить';

  @override
  String get noteConfirmRemove => 'Удалить эту заметку?';

  @override
  String get removeIsFinal => 'Это действие нельзя отменить.';

  @override
  String get noteNotWritten => 'Новый код не записан в файл';

  @override
  String memoryTitle(String assistant) {
    return 'Память $assistant';
  }

  @override
  String memoryConfirmRemove(String assistant) {
    return '$assistant должен это забыть?';
  }

  @override
  String get noteCopyAll => 'Копировать всё как Markdown';

  @override
  String get talkNone => 'Вы ещё не разговаривали.';

  @override
  String companionSpeaking(String assistant) {
    return '$assistant говорит';
  }

  @override
  String get replyNotUnderstood => 'Не понимаю';

  @override
  String get replyExample => 'Приведите пример';

  @override
  String get replyRepeat => 'Повторите';

  @override
  String companionThinking(String assistant) {
    return '$assistant думает';
  }

  @override
  String companionNotInstalled(String program, String homepage) {
    return '$program не установлен на этом компьютере. Установите его с $homepage и попробуйте снова.';
  }

  @override
  String companionNotSignedIn(String program) {
    return 'В $program не выполнен вход. Войдите в разделе «Параметры > ИИ».';
  }

  @override
  String companionPaidLogin(String program) {
    return 'Вход в $program выполнен с ключом API, поэтому этот разговор оплачивался бы по расходу. Obelus не стал его начинать. Войдите со своим тарифным планом в разделе «Параметры > ИИ».';
  }

  @override
  String companionLimitReached(String assistant, String time) {
    return 'Достигнут лимит вашего тарифного плана $assistant. Obelus остановился, чтобы не было дополнительных списаний. Лимит обновится в $time.';
  }

  @override
  String companionStopped(String assistant, String message) {
    return 'Не удалось связаться с $assistant. Можно спросить ещё раз. $message';
  }

  @override
  String get settingVoice => 'Голос';

  @override
  String get voiceWoman => 'Женский';

  @override
  String get voiceMan => 'Мужской';

  @override
  String voiceNumbered(String kind, int number) {
    return '$kind $number';
  }

  @override
  String get voiceComputer => 'Системный голос';

  @override
  String voiceSample(String assistant) {
    return 'Здравствуйте, я $assistant. Давайте вместе пройдёмся по этому коду.';
  }

  @override
  String get voiceModelLater => 'Пока системный голос';

  @override
  String get voiceProblemBlocked =>
      'Нет доступа к микрофону. Разрешите его для Obelus в системных настройках: «Конфиденциальность и безопасность > Микрофон».';

  @override
  String get voiceProblemNoMicrophone => 'Микрофон не найден. Подключите его и повторите попытку.';

  @override
  String get voiceProblemInterrupted => 'Прослушивание прервано. Нажмите на микрофон ещё раз.';

  @override
  String get voiceProblemModel =>
      'Не удалось загрузить речевые модели. Удалите их в параметрах и скачайте снова.';

  @override
  String get settingTitle => 'Параметры';

  @override
  String get settingOpen => 'Параметры…';

  @override
  String get settingFontSize => 'Размер шрифта';

  @override
  String get settingDarkTheme => 'Тёмная тема';

  @override
  String get settingLightTheme => 'Светлая тема';

  @override
  String get settingFileIcons => 'Значки файлов';

  @override
  String get settingNoFileIcons => 'Нет';

  @override
  String get settingFont => 'Шрифт';

  @override
  String get settingLineHeight => 'Высота строки';

  @override
  String get settingLineHeightMore => 'Увеличить высоту строки';

  @override
  String get settingLineHeightLess => 'Уменьшить высоту строки';

  @override
  String get settingLigatures => 'Включить лигатуры';

  @override
  String get settingModelSonnet => 'По умолчанию. Быстрые ответы, лучше всего для разговора.';

  @override
  String get settingModelOpus => 'Самый глубокий анализ. Первый ответ приходит чуть дольше.';

  @override
  String get settingModelHaiku => 'Самая лёгкая модель, для коротких вопросов.';

  @override
  String get settingAccount => 'Учётная запись';

  @override
  String get settingAccountPaid => 'Ключ API';

  @override
  String get settingAccountNone => 'Вход не выполнен';

  @override
  String get settingAccountNote =>
      'Разговоры учитываются в лимите вашего тарифного плана. Obelus не использует ключ API и останавливается на лимите, так что дополнительных списаний нет.';

  @override
  String get statusShow => 'Показать Obelus';

  @override
  String statusTalk(String assistant) {
    return 'Поговорить с $assistant';
  }

  @override
  String get statusSilence => 'Выключить микрофон';

  @override
  String get statusQuit => 'Выйти из Obelus';

  @override
  String get settingAppearance => 'Внешний вид';

  @override
  String get settingEditor => 'Редактор';

  @override
  String get settingModel => 'Модель';

  @override
  String get settingListening => 'Распознавание речи';

  @override
  String get settingSpeaking => 'Синтез речи';

  @override
  String get settingDisk => 'Диск';

  @override
  String get settingSpeechModels => 'Речевые модели';

  @override
  String get settingSpeechLocal => 'Они работают локально, звук не покидает этот компьютер.';

  @override
  String get voicePlay => 'Прослушать';

  @override
  String settingAssistantVoice(String assistant) {
    return 'Голос $assistant';
  }

  @override
  String get settingAssistantPage => 'ИИ';

  @override
  String get settingAssistant => 'Ассистент';

  @override
  String settingAssistantNote(String assistant, String maker) {
    return '$assistant читает файлы, о которых вы говорите, поэтому их текст отправляется в $maker. При переключении ваши одобрения, заметки и карта сохраняются.';
  }

  @override
  String get settingAccountChange => 'Сменить аккаунт';

  @override
  String get settingSignIn => 'Войти';

  @override
  String get settingSignInWaiting =>
      'Страница входа открыта в браузере. Войдите там, и Obelus продолжит сам.';

  @override
  String get settingSignInFailed => 'Вход не завершён.';

  @override
  String settingAccountChangeNote(String action, String program) {
    return '«$action» открывает страницу входа в браузере. Войдите там с нужной учётной записью. $program в терминале тоже перейдёт на неё.';
  }

  @override
  String get settingLookAgain => 'Проверить снова';

  @override
  String get reviewHistory => 'История ревью';

  @override
  String get reviewNow => 'Как сейчас';

  @override
  String get reviewFirst => 'первое ревью';

  @override
  String get reviewBackToNow => 'Вернуться к текущему';

  @override
  String reviewAt(String time) {
    return 'Ревью от $time';
  }

  @override
  String get tellingBack => 'Предыдущая фраза';

  @override
  String get tellingForward => 'Следующая фраза';

  @override
  String get tellingPause => 'Пауза';

  @override
  String get tellingGoOn => 'Продолжить';

  @override
  String get tellingGeneral => 'В общем';

  @override
  String get tellingQuestion => 'Вопрос';

  @override
  String tellingStep(int step, int count) {
    return 'Шаг $step из $count';
  }

  @override
  String tellingLeft(String time) {
    return 'Ещё $time';
  }

  @override
  String tellingLeftAtLeast(String time) {
    return 'Ещё не менее $time';
  }

  @override
  String get talkListen => 'Прослушать снова';

  @override
  String get mapView => 'Вид';

  @override
  String get mapViewAutomatic => 'Автоматически';

  @override
  String get mapViewWave => 'Волна';

  @override
  String get mapViewSquares => 'Квадраты';

  @override
  String get mapViewNames => 'Список';

  @override
  String get mapLegendSquares => 'Каждый квадрат — это файл.';
}

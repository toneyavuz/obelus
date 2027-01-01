// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'copy.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class CopyEn extends Copy {
  CopyEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'Obelus';

  @override
  String get cancel => 'Cancel';

  @override
  String get close => 'Close';

  @override
  String get placeWhole => 'Whole file';

  @override
  String placeLine(int line) {
    return 'Line $line';
  }

  @override
  String placeLines(int first, int last) {
    return 'Lines $first–$last';
  }

  @override
  String get projectMenu => 'Projects and settings';

  @override
  String get projectOpen => 'Open project…';

  @override
  String get projectOpenRecent => 'Open recent';

  @override
  String get projectRemove => 'Remove from the list';

  @override
  String projectConfirmRemove(String name) {
    return 'Remove $name from the list?';
  }

  @override
  String get projectConfirmRemoveText =>
      'The project folder and its review data are kept. Open the folder again to pick up where you left off.';

  @override
  String get projectGone => 'Folder not found';

  @override
  String get projectNone => 'Open a project folder';

  @override
  String get projectEmptyTitle => 'Open a project folder';

  @override
  String get projectEmptyText => 'Pick a project folder on your computer, or drop it here.';

  @override
  String get projectFailed =>
      'The project could not be opened. Its folder may have been moved or deleted.';

  @override
  String get projectGitMissing => 'git not found';

  @override
  String get projectGitMissingText =>
      'Obelus lists files through git. Install it from git-scm.com and try again.';

  @override
  String get projectNotOpened => 'The project could not be opened';

  @override
  String get projectNotOpenedText => 'Its folder may have been moved or deleted.';

  @override
  String get projectOpening => 'Opening the project';

  @override
  String get projectDrop => 'Drop the project folder to open it';

  @override
  String get settingLanguage => 'Language';

  @override
  String get settingTheme => 'Theme';

  @override
  String get settingThemeSystem => 'Sync with OS';

  @override
  String get fileRootFolder => 'Root';

  @override
  String fileLineCount(int count) {
    final intl.NumberFormat countNumberFormat = intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString lines',
      one: '$countString line',
    );
    return '$_temp0';
  }

  @override
  String get noteCodeApply => 'Apply';

  @override
  String get noteCodeUndo => 'Revert';

  @override
  String get noteCodeChanged => 'These lines have changed, the new code no longer fits.';

  @override
  String get noteCopied => 'Copied';

  @override
  String get voiceTurnOff => 'Turn the microphone off';

  @override
  String get voiceHush => 'Stop';

  @override
  String get voiceModelDownloadFailed => 'The speech models could not be downloaded.';

  @override
  String get voiceModelRetry => 'Try again';

  @override
  String voiceModelProgress(String received, String total) {
    return 'Downloading the speech models, $received of $total';
  }

  @override
  String get voiceModelQuestion => 'Download the speech models?';

  @override
  String voiceModelConsequence(String assistant, String size) {
    return '$assistant understands you through Whisper and speaks through Supertonic. Both run locally and no audio leaves this machine. They take $size of disk and about 1 GB of RAM while you talk.';
  }

  @override
  String get voiceModelDownload => 'Download';

  @override
  String get voiceModelRemoveQuestion => 'Delete the speech models?';

  @override
  String voiceModelRemoveConsequence(String size) {
    return 'This frees $size of disk. You can download them again later.';
  }

  @override
  String get menuFile => 'File';

  @override
  String get menuEdit => 'Edit';

  @override
  String get menuView => 'View';

  @override
  String get menuWindow => 'Window';

  @override
  String get menuUndo => 'Undo';

  @override
  String get menuRedo => 'Redo';

  @override
  String get menuCut => 'Cut';

  @override
  String get menuBack => 'Go Back';

  @override
  String get menuForward => 'Go Forward';

  @override
  String get menuCopy => 'Copy';

  @override
  String get menuPaste => 'Paste';

  @override
  String get menuSelectAll => 'Select All';

  @override
  String get menuLargerFont => 'Increase Font Size';

  @override
  String get menuSmallerFont => 'Decrease Font Size';

  @override
  String get menuResetFont => 'Reset Font Size';

  @override
  String get stageInvitation =>
      'Let us walk through this code together. Press the microphone and talk, type, or click a folder on the map.';

  @override
  String stageInvitationChanged(int count) {
    final intl.NumberFormat countNumberFormat = intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString files have changed and wait',
      one: '1 file has changed and waits',
    );
    return '$_temp0 for your approval. Press the microphone and let us look together.';
  }

  @override
  String get stageAsk => 'Ask, or write where you want to go';

  @override
  String stageTalk(String assistant) {
    return 'Talk with $assistant';
  }

  @override
  String get stageWrite => 'Ask in writing';

  @override
  String get stageSpaceKey => 'Space';

  @override
  String get stageTalkHere => 'Talk about this';

  @override
  String get stageCode => 'Code';

  @override
  String get stageMap => 'Map';

  @override
  String get stageNotes => 'Notes';

  @override
  String get stageConversation => 'Conversation';

  @override
  String stageNoCode(String assistant) {
    return 'No file is open. Pick one on the map, or ask $assistant where to start.';
  }

  @override
  String get stageNext => 'Next step';

  @override
  String get mapLegend => 'Every bar is a file, its height is the line count.';

  @override
  String mapCount(int count) {
    final intl.NumberFormat countNumberFormat = intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString files',
      one: '1 file',
    );
    return '$_temp0';
  }

  @override
  String get standingChanged => 'changed';

  @override
  String get standingReviewed => 'reviewed';

  @override
  String get standingUnreviewed => 'not reviewed';

  @override
  String standingGone(int count) {
    final intl.NumberFormat countNumberFormat = intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return '$countString deleted';
  }

  @override
  String get approve => 'Approve';

  @override
  String get approveExplained => 'I have reviewed this file';

  @override
  String get approvalWithdraw => 'Take the approval back';

  @override
  String get goBack => 'Back';

  @override
  String get goForward => 'Forward';

  @override
  String get nextChange => 'Next change';

  @override
  String get previousChange => 'Previous change';

  @override
  String get nextFile => 'Next file';

  @override
  String changeLines(int count) {
    final intl.NumberFormat countNumberFormat = intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString lines changed',
      one: '1 line changed',
    );
    return '$_temp0';
  }

  @override
  String get changeBefore => 'Before';

  @override
  String get changeAdded => 'New line';

  @override
  String get trialRunning => 'Test is running';

  @override
  String get trialPassed => 'Test passed';

  @override
  String get trialFailed => 'Test failed';

  @override
  String get mapFolders => 'Folders';

  @override
  String get mapFiles => 'Files';

  @override
  String get mapOthers => 'Other';

  @override
  String get mapOwnFiles => 'its own files';

  @override
  String get mapFileUnit => 'files';

  @override
  String get mapLineUnit => 'lines';

  @override
  String noteNone(String assistant) {
    return 'No notes yet. Say “note this” while you talk and $assistant writes it. Say “remember this” for a rule that should last.';
  }

  @override
  String get noteShow => 'Show in the code';

  @override
  String get remove => 'Delete';

  @override
  String get noteConfirmRemove => 'Delete this note?';

  @override
  String get removeIsFinal => 'This cannot be undone.';

  @override
  String get noteNotWritten => 'The new code was not written to the file';

  @override
  String memoryTitle(String assistant) {
    return '$assistant’s memory';
  }

  @override
  String memoryConfirmRemove(String assistant) {
    return 'Should $assistant forget this?';
  }

  @override
  String get noteCopyAll => 'Copy all as Markdown';

  @override
  String get talkNone => 'You have not talked yet.';

  @override
  String companionSpeaking(String assistant) {
    return '$assistant is speaking';
  }

  @override
  String get replyNotUnderstood => 'I don’t follow';

  @override
  String get replyExample => 'Give me an example';

  @override
  String get replyRepeat => 'Say it again';

  @override
  String companionThinking(String assistant) {
    return '$assistant is thinking';
  }

  @override
  String companionNotInstalled(String program, String homepage) {
    return '$program is not installed on this computer. Install it from $homepage, then try again.';
  }

  @override
  String companionNotSignedIn(String program) {
    return '$program is not signed in. Sign in under Settings > AI.';
  }

  @override
  String companionPaidLogin(String program) {
    return '$program is signed in with an API key, so this talk would be billed by use. Obelus did not start it. Sign in with your plan under Settings > AI.';
  }

  @override
  String companionLimitReached(String assistant, String time) {
    return 'The limit of your $assistant plan is reached. Obelus stopped so that nothing is charged on top. The limit renews at $time.';
  }

  @override
  String companionStopped(String assistant, String message) {
    return '$assistant could not be reached. You can ask again. $message';
  }

  @override
  String get settingVoice => 'Voice';

  @override
  String get voiceWoman => 'Female';

  @override
  String get voiceMan => 'Male';

  @override
  String voiceNumbered(String kind, int number) {
    return '$kind $number';
  }

  @override
  String get voiceComputer => 'System voice';

  @override
  String voiceSample(String assistant) {
    return 'Hello, I am $assistant. Let us walk through this code together.';
  }

  @override
  String get voiceModelLater => 'System voice for now';

  @override
  String get voiceProblemBlocked =>
      'No microphone permission. Allow Obelus under Privacy & Security > Microphone in the system settings.';

  @override
  String get voiceProblemNoMicrophone => 'No microphone was found. Connect one and try again.';

  @override
  String get voiceProblemInterrupted => 'Listening was interrupted. Press the microphone again.';

  @override
  String get voiceProblemModel =>
      'The speech models could not be loaded. Delete them in the settings and download them again.';

  @override
  String get settingTitle => 'Settings';

  @override
  String get settingOpen => 'Settings…';

  @override
  String get settingFontSize => 'Font size';

  @override
  String get settingDarkTheme => 'Dark theme';

  @override
  String get settingLightTheme => 'Light theme';

  @override
  String get settingFileIcons => 'File icons';

  @override
  String get settingNoFileIcons => 'None';

  @override
  String get settingFont => 'Font';

  @override
  String get settingLineHeight => 'Line height';

  @override
  String get settingLineHeightMore => 'Increase Line Height';

  @override
  String get settingLineHeightLess => 'Decrease Line Height';

  @override
  String get settingLigatures => 'Enable ligatures';

  @override
  String get settingModelSonnet => 'Default. Fast responses, best for talking.';

  @override
  String get settingModelOpus => 'Deepest analysis. The first response takes a little longer.';

  @override
  String get settingModelHaiku => 'The lightest model, for short questions.';

  @override
  String get settingAccount => 'Account';

  @override
  String get settingAccountPaid => 'API key';

  @override
  String get settingAccountNone => 'Not logged in';

  @override
  String get settingAccountNote =>
      'Talks count toward the limit of your plan. Obelus uses no API key and stops at the limit, so nothing is charged on top.';

  @override
  String get statusShow => 'Show Obelus';

  @override
  String statusTalk(String assistant) {
    return 'Talk with $assistant';
  }

  @override
  String get statusSilence => 'Turn the Microphone Off';

  @override
  String get statusQuit => 'Quit Obelus';

  @override
  String get settingAppearance => 'Appearance';

  @override
  String get settingEditor => 'Editor';

  @override
  String get settingModel => 'Model';

  @override
  String get settingListening => 'Speech-to-text';

  @override
  String get settingSpeaking => 'Text-to-speech';

  @override
  String get settingDisk => 'Disk';

  @override
  String get settingSpeechModels => 'Speech models';

  @override
  String get settingSpeechLocal => 'They run locally, no audio leaves this machine.';

  @override
  String get voicePlay => 'Play';

  @override
  String settingAssistantVoice(String assistant) {
    return '$assistant’s voice';
  }

  @override
  String get settingAssistantPage => 'AI';

  @override
  String get settingAssistant => 'Assistant';

  @override
  String settingAssistantNote(String assistant, String maker) {
    return '$assistant reads the files you talk about, so their text goes to $maker. Your approvals, notes and map stay when you switch.';
  }

  @override
  String get settingAccountChange => 'Change account';

  @override
  String get settingSignIn => 'Sign in';

  @override
  String get settingSignInWaiting =>
      'The sign-in page is open in your browser. Sign in there and Obelus goes on by itself.';

  @override
  String get settingSignInFailed => 'The sign-in was not completed.';

  @override
  String settingAccountChangeNote(String action, String program) {
    return '“$action” opens the sign-in page in your browser. Sign in there with the account you want to use. $program in the terminal switches to it too.';
  }

  @override
  String get settingLookAgain => 'Check again';

  @override
  String get reviewHistory => 'Review history';

  @override
  String get reviewNow => 'As it is now';

  @override
  String get reviewFirst => 'first review';

  @override
  String get reviewBackToNow => 'Back to now';

  @override
  String reviewAt(String time) {
    return 'Review of $time';
  }

  @override
  String get tellingBack => 'Hear the sentence before';

  @override
  String get tellingForward => 'Next sentence';

  @override
  String get tellingPause => 'Pause';

  @override
  String get tellingGoOn => 'Go on';

  @override
  String get tellingGeneral => 'In short';

  @override
  String get tellingQuestion => 'Question';

  @override
  String tellingStep(int step, int count) {
    return 'Step $step of $count';
  }

  @override
  String tellingLeft(String time) {
    return '$time left';
  }

  @override
  String tellingLeftAtLeast(String time) {
    return 'at least $time left';
  }

  @override
  String get talkListen => 'Listen again';

  @override
  String get mapView => 'View';

  @override
  String get mapViewAutomatic => 'Automatic';

  @override
  String get mapViewWave => 'Wave';

  @override
  String get mapViewSquares => 'Squares';

  @override
  String get mapViewNames => 'List';

  @override
  String get mapLegendSquares => 'Each square is a file.';
}

import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'copy_ar.dart';
import 'copy_bn.dart';
import 'copy_en.dart';
import 'copy_es.dart';
import 'copy_fr.dart';
import 'copy_hi.dart';
import 'copy_id.dart';
import 'copy_pt.dart';
import 'copy_ru.dart';
import 'copy_tr.dart';
import 'copy_zh.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of Copy
/// returned by `Copy.of(context)`.
///
/// Applications need to include `Copy.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/copy.dart';
///
/// return MaterialApp(
///   localizationsDelegates: Copy.localizationsDelegates,
///   supportedLocales: Copy.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the Copy.supportedLocales
/// property.
abstract class Copy {
  Copy(String locale) : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static Copy of(BuildContext context) {
    return Localizations.of<Copy>(context, Copy)!;
  }

  static const LocalizationsDelegate<Copy> delegate = _CopyDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ar'),
    Locale('bn'),
    Locale('en'),
    Locale('es'),
    Locale('fr'),
    Locale('hi'),
    Locale('id'),
    Locale('pt'),
    Locale('ru'),
    Locale('tr'),
    Locale('zh'),
  ];

  /// No description provided for @appName.
  ///
  /// In en, this message translates to:
  /// **'Obelus'**
  String get appName;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @close.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get close;

  /// No description provided for @placeWhole.
  ///
  /// In en, this message translates to:
  /// **'Whole file'**
  String get placeWhole;

  /// No description provided for @placeLine.
  ///
  /// In en, this message translates to:
  /// **'Line {line}'**
  String placeLine(int line);

  /// No description provided for @placeLines.
  ///
  /// In en, this message translates to:
  /// **'Lines {first}–{last}'**
  String placeLines(int first, int last);

  /// No description provided for @projectMenu.
  ///
  /// In en, this message translates to:
  /// **'Projects and settings'**
  String get projectMenu;

  /// No description provided for @projectOpen.
  ///
  /// In en, this message translates to:
  /// **'Open project…'**
  String get projectOpen;

  /// No description provided for @projectOpenRecent.
  ///
  /// In en, this message translates to:
  /// **'Open recent'**
  String get projectOpenRecent;

  /// No description provided for @projectRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove from the list'**
  String get projectRemove;

  /// No description provided for @projectConfirmRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove {name} from the list?'**
  String projectConfirmRemove(String name);

  /// No description provided for @projectConfirmRemoveText.
  ///
  /// In en, this message translates to:
  /// **'The project folder and its review data are kept. Open the folder again to pick up where you left off.'**
  String get projectConfirmRemoveText;

  /// No description provided for @projectGone.
  ///
  /// In en, this message translates to:
  /// **'Folder not found'**
  String get projectGone;

  /// No description provided for @projectNone.
  ///
  /// In en, this message translates to:
  /// **'Open a project folder'**
  String get projectNone;

  /// No description provided for @projectEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'Open a project folder'**
  String get projectEmptyTitle;

  /// No description provided for @projectEmptyText.
  ///
  /// In en, this message translates to:
  /// **'Pick a project folder on your computer, or drop it here.'**
  String get projectEmptyText;

  /// No description provided for @projectFailed.
  ///
  /// In en, this message translates to:
  /// **'The project could not be opened. Its folder may have been moved or deleted.'**
  String get projectFailed;

  /// No description provided for @projectGitMissing.
  ///
  /// In en, this message translates to:
  /// **'git not found'**
  String get projectGitMissing;

  /// No description provided for @projectGitMissingText.
  ///
  /// In en, this message translates to:
  /// **'Obelus lists files through git. Install it from git-scm.com and try again.'**
  String get projectGitMissingText;

  /// No description provided for @projectNotOpened.
  ///
  /// In en, this message translates to:
  /// **'The project could not be opened'**
  String get projectNotOpened;

  /// No description provided for @projectNotOpenedText.
  ///
  /// In en, this message translates to:
  /// **'Its folder may have been moved or deleted.'**
  String get projectNotOpenedText;

  /// No description provided for @projectOpening.
  ///
  /// In en, this message translates to:
  /// **'Opening the project'**
  String get projectOpening;

  /// No description provided for @projectDrop.
  ///
  /// In en, this message translates to:
  /// **'Drop the project folder to open it'**
  String get projectDrop;

  /// No description provided for @settingLanguage.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get settingLanguage;

  /// No description provided for @settingTheme.
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get settingTheme;

  /// No description provided for @settingThemeSystem.
  ///
  /// In en, this message translates to:
  /// **'Sync with OS'**
  String get settingThemeSystem;

  /// No description provided for @fileRootFolder.
  ///
  /// In en, this message translates to:
  /// **'Root'**
  String get fileRootFolder;

  /// No description provided for @fileLineCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{{count} line} other{{count} lines}}'**
  String fileLineCount(int count);

  /// No description provided for @noteCodeApply.
  ///
  /// In en, this message translates to:
  /// **'Apply'**
  String get noteCodeApply;

  /// No description provided for @noteCodeUndo.
  ///
  /// In en, this message translates to:
  /// **'Revert'**
  String get noteCodeUndo;

  /// No description provided for @noteCodeChanged.
  ///
  /// In en, this message translates to:
  /// **'These lines have changed, the new code no longer fits.'**
  String get noteCodeChanged;

  /// No description provided for @noteCopied.
  ///
  /// In en, this message translates to:
  /// **'Copied'**
  String get noteCopied;

  /// No description provided for @voiceTurnOff.
  ///
  /// In en, this message translates to:
  /// **'Turn the microphone off'**
  String get voiceTurnOff;

  /// No description provided for @voiceHush.
  ///
  /// In en, this message translates to:
  /// **'Stop'**
  String get voiceHush;

  /// No description provided for @voiceModelDownloadFailed.
  ///
  /// In en, this message translates to:
  /// **'The speech models could not be downloaded.'**
  String get voiceModelDownloadFailed;

  /// No description provided for @voiceModelRetry.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get voiceModelRetry;

  /// No description provided for @voiceModelProgress.
  ///
  /// In en, this message translates to:
  /// **'Downloading the speech models, {received} of {total}'**
  String voiceModelProgress(String received, String total);

  /// No description provided for @voiceModelQuestion.
  ///
  /// In en, this message translates to:
  /// **'Download the speech models?'**
  String get voiceModelQuestion;

  /// No description provided for @voiceModelConsequence.
  ///
  /// In en, this message translates to:
  /// **'{assistant} understands you through Whisper and speaks through Supertonic. Both run locally and no audio leaves this machine. They take {size} of disk and about 1 GB of RAM while you talk.'**
  String voiceModelConsequence(String assistant, String size);

  /// No description provided for @voiceModelDownload.
  ///
  /// In en, this message translates to:
  /// **'Download'**
  String get voiceModelDownload;

  /// No description provided for @voiceModelRemoveQuestion.
  ///
  /// In en, this message translates to:
  /// **'Delete the speech models?'**
  String get voiceModelRemoveQuestion;

  /// No description provided for @voiceModelRemoveConsequence.
  ///
  /// In en, this message translates to:
  /// **'This frees {size} of disk. You can download them again later.'**
  String voiceModelRemoveConsequence(String size);

  /// No description provided for @menuFile.
  ///
  /// In en, this message translates to:
  /// **'File'**
  String get menuFile;

  /// No description provided for @menuEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get menuEdit;

  /// No description provided for @menuView.
  ///
  /// In en, this message translates to:
  /// **'View'**
  String get menuView;

  /// No description provided for @menuWindow.
  ///
  /// In en, this message translates to:
  /// **'Window'**
  String get menuWindow;

  /// No description provided for @menuUndo.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get menuUndo;

  /// No description provided for @menuRedo.
  ///
  /// In en, this message translates to:
  /// **'Redo'**
  String get menuRedo;

  /// No description provided for @menuCut.
  ///
  /// In en, this message translates to:
  /// **'Cut'**
  String get menuCut;

  /// No description provided for @menuBack.
  ///
  /// In en, this message translates to:
  /// **'Go Back'**
  String get menuBack;

  /// No description provided for @menuForward.
  ///
  /// In en, this message translates to:
  /// **'Go Forward'**
  String get menuForward;

  /// No description provided for @menuCopy.
  ///
  /// In en, this message translates to:
  /// **'Copy'**
  String get menuCopy;

  /// No description provided for @menuPaste.
  ///
  /// In en, this message translates to:
  /// **'Paste'**
  String get menuPaste;

  /// No description provided for @menuSelectAll.
  ///
  /// In en, this message translates to:
  /// **'Select All'**
  String get menuSelectAll;

  /// No description provided for @menuLargerFont.
  ///
  /// In en, this message translates to:
  /// **'Increase Font Size'**
  String get menuLargerFont;

  /// No description provided for @menuSmallerFont.
  ///
  /// In en, this message translates to:
  /// **'Decrease Font Size'**
  String get menuSmallerFont;

  /// No description provided for @menuResetFont.
  ///
  /// In en, this message translates to:
  /// **'Reset Font Size'**
  String get menuResetFont;

  /// No description provided for @stageInvitation.
  ///
  /// In en, this message translates to:
  /// **'Let us walk through this code together. Press the microphone and talk, type, or click a folder on the map.'**
  String get stageInvitation;

  /// No description provided for @stageInvitationChanged.
  ///
  /// In en, this message translates to:
  /// **'{count,plural, =1{1 file has changed and waits} other{{count} files have changed and wait}} for your approval. Press the microphone and let us look together.'**
  String stageInvitationChanged(int count);

  /// No description provided for @stageAsk.
  ///
  /// In en, this message translates to:
  /// **'Ask, or write where you want to go'**
  String get stageAsk;

  /// No description provided for @stageTalk.
  ///
  /// In en, this message translates to:
  /// **'Talk with {assistant}'**
  String stageTalk(String assistant);

  /// No description provided for @stageWrite.
  ///
  /// In en, this message translates to:
  /// **'Ask in writing'**
  String get stageWrite;

  /// No description provided for @stageSpaceKey.
  ///
  /// In en, this message translates to:
  /// **'Space'**
  String get stageSpaceKey;

  /// No description provided for @stageTalkHere.
  ///
  /// In en, this message translates to:
  /// **'Talk about this'**
  String get stageTalkHere;

  /// No description provided for @stageCode.
  ///
  /// In en, this message translates to:
  /// **'Code'**
  String get stageCode;

  /// No description provided for @stageMap.
  ///
  /// In en, this message translates to:
  /// **'Map'**
  String get stageMap;

  /// No description provided for @stageNotes.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get stageNotes;

  /// No description provided for @stageConversation.
  ///
  /// In en, this message translates to:
  /// **'Conversation'**
  String get stageConversation;

  /// No description provided for @stageNoCode.
  ///
  /// In en, this message translates to:
  /// **'No file is open. Pick one on the map, or ask {assistant} where to start.'**
  String stageNoCode(String assistant);

  /// No description provided for @stageNext.
  ///
  /// In en, this message translates to:
  /// **'Next step'**
  String get stageNext;

  /// No description provided for @mapLegend.
  ///
  /// In en, this message translates to:
  /// **'Every bar is a file, its height is the line count.'**
  String get mapLegend;

  /// No description provided for @mapCount.
  ///
  /// In en, this message translates to:
  /// **'{count,plural, =1{1 file} other{{count} files}}'**
  String mapCount(int count);

  /// No description provided for @standingChanged.
  ///
  /// In en, this message translates to:
  /// **'changed'**
  String get standingChanged;

  /// No description provided for @standingReviewed.
  ///
  /// In en, this message translates to:
  /// **'reviewed'**
  String get standingReviewed;

  /// No description provided for @standingUnreviewed.
  ///
  /// In en, this message translates to:
  /// **'not reviewed'**
  String get standingUnreviewed;

  /// No description provided for @standingGone.
  ///
  /// In en, this message translates to:
  /// **'{count} deleted'**
  String standingGone(int count);

  /// No description provided for @approve.
  ///
  /// In en, this message translates to:
  /// **'Approve'**
  String get approve;

  /// No description provided for @approveExplained.
  ///
  /// In en, this message translates to:
  /// **'I have reviewed this file'**
  String get approveExplained;

  /// No description provided for @approvalWithdraw.
  ///
  /// In en, this message translates to:
  /// **'Take the approval back'**
  String get approvalWithdraw;

  /// No description provided for @goBack.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get goBack;

  /// No description provided for @goForward.
  ///
  /// In en, this message translates to:
  /// **'Forward'**
  String get goForward;

  /// No description provided for @nextChange.
  ///
  /// In en, this message translates to:
  /// **'Next change'**
  String get nextChange;

  /// No description provided for @previousChange.
  ///
  /// In en, this message translates to:
  /// **'Previous change'**
  String get previousChange;

  /// No description provided for @nextFile.
  ///
  /// In en, this message translates to:
  /// **'Next file'**
  String get nextFile;

  /// No description provided for @changeLines.
  ///
  /// In en, this message translates to:
  /// **'{count,plural, =1{1 line changed} other{{count} lines changed}}'**
  String changeLines(int count);

  /// No description provided for @changeBefore.
  ///
  /// In en, this message translates to:
  /// **'Before'**
  String get changeBefore;

  /// No description provided for @changeAdded.
  ///
  /// In en, this message translates to:
  /// **'New line'**
  String get changeAdded;

  /// No description provided for @trialRunning.
  ///
  /// In en, this message translates to:
  /// **'Test is running'**
  String get trialRunning;

  /// No description provided for @trialPassed.
  ///
  /// In en, this message translates to:
  /// **'Test passed'**
  String get trialPassed;

  /// No description provided for @trialFailed.
  ///
  /// In en, this message translates to:
  /// **'Test failed'**
  String get trialFailed;

  /// No description provided for @mapFolders.
  ///
  /// In en, this message translates to:
  /// **'Folders'**
  String get mapFolders;

  /// No description provided for @mapFiles.
  ///
  /// In en, this message translates to:
  /// **'Files'**
  String get mapFiles;

  /// No description provided for @mapOthers.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get mapOthers;

  /// No description provided for @mapOwnFiles.
  ///
  /// In en, this message translates to:
  /// **'its own files'**
  String get mapOwnFiles;

  /// No description provided for @mapFileUnit.
  ///
  /// In en, this message translates to:
  /// **'files'**
  String get mapFileUnit;

  /// No description provided for @mapLineUnit.
  ///
  /// In en, this message translates to:
  /// **'lines'**
  String get mapLineUnit;

  /// No description provided for @noteNone.
  ///
  /// In en, this message translates to:
  /// **'No notes yet. Say “note this” while you talk and {assistant} writes it. Say “remember this” for a rule that should last.'**
  String noteNone(String assistant);

  /// No description provided for @noteShow.
  ///
  /// In en, this message translates to:
  /// **'Show in the code'**
  String get noteShow;

  /// No description provided for @remove.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get remove;

  /// No description provided for @noteConfirmRemove.
  ///
  /// In en, this message translates to:
  /// **'Delete this note?'**
  String get noteConfirmRemove;

  /// No description provided for @removeIsFinal.
  ///
  /// In en, this message translates to:
  /// **'This cannot be undone.'**
  String get removeIsFinal;

  /// No description provided for @noteNotWritten.
  ///
  /// In en, this message translates to:
  /// **'The new code was not written to the file'**
  String get noteNotWritten;

  /// No description provided for @memoryTitle.
  ///
  /// In en, this message translates to:
  /// **'{assistant}’s memory'**
  String memoryTitle(String assistant);

  /// No description provided for @memoryConfirmRemove.
  ///
  /// In en, this message translates to:
  /// **'Should {assistant} forget this?'**
  String memoryConfirmRemove(String assistant);

  /// No description provided for @noteCopyAll.
  ///
  /// In en, this message translates to:
  /// **'Copy all as Markdown'**
  String get noteCopyAll;

  /// No description provided for @talkNone.
  ///
  /// In en, this message translates to:
  /// **'You have not talked yet.'**
  String get talkNone;

  /// No description provided for @companionSpeaking.
  ///
  /// In en, this message translates to:
  /// **'{assistant} is speaking'**
  String companionSpeaking(String assistant);

  /// No description provided for @replyNotUnderstood.
  ///
  /// In en, this message translates to:
  /// **'I don’t follow'**
  String get replyNotUnderstood;

  /// No description provided for @replyExample.
  ///
  /// In en, this message translates to:
  /// **'Give me an example'**
  String get replyExample;

  /// No description provided for @replyRepeat.
  ///
  /// In en, this message translates to:
  /// **'Say it again'**
  String get replyRepeat;

  /// No description provided for @companionThinking.
  ///
  /// In en, this message translates to:
  /// **'{assistant} is thinking'**
  String companionThinking(String assistant);

  /// No description provided for @companionNotInstalled.
  ///
  /// In en, this message translates to:
  /// **'{program} is not installed on this computer. Install it from {homepage}, then try again.'**
  String companionNotInstalled(String program, String homepage);

  /// No description provided for @companionNotSignedIn.
  ///
  /// In en, this message translates to:
  /// **'{program} is not signed in. Sign in under Settings > AI.'**
  String companionNotSignedIn(String program);

  /// No description provided for @companionPaidLogin.
  ///
  /// In en, this message translates to:
  /// **'{program} is signed in with an API key, so this talk would be billed by use. Obelus did not start it. Sign in with your plan under Settings > AI.'**
  String companionPaidLogin(String program);

  /// No description provided for @companionLimitReached.
  ///
  /// In en, this message translates to:
  /// **'The limit of your {assistant} plan is reached. Obelus stopped so that nothing is charged on top. The limit renews at {time}.'**
  String companionLimitReached(String assistant, String time);

  /// No description provided for @companionStopped.
  ///
  /// In en, this message translates to:
  /// **'{assistant} could not be reached. You can ask again. {message}'**
  String companionStopped(String assistant, String message);

  /// No description provided for @settingVoice.
  ///
  /// In en, this message translates to:
  /// **'Voice'**
  String get settingVoice;

  /// No description provided for @voiceWoman.
  ///
  /// In en, this message translates to:
  /// **'Female'**
  String get voiceWoman;

  /// No description provided for @voiceMan.
  ///
  /// In en, this message translates to:
  /// **'Male'**
  String get voiceMan;

  /// No description provided for @voiceNumbered.
  ///
  /// In en, this message translates to:
  /// **'{kind} {number}'**
  String voiceNumbered(String kind, int number);

  /// No description provided for @voiceComputer.
  ///
  /// In en, this message translates to:
  /// **'System voice'**
  String get voiceComputer;

  /// No description provided for @voiceSample.
  ///
  /// In en, this message translates to:
  /// **'Hello, I am {assistant}. Let us walk through this code together.'**
  String voiceSample(String assistant);

  /// No description provided for @voiceModelLater.
  ///
  /// In en, this message translates to:
  /// **'System voice for now'**
  String get voiceModelLater;

  /// No description provided for @voiceProblemBlocked.
  ///
  /// In en, this message translates to:
  /// **'No microphone permission. Allow Obelus under Privacy & Security > Microphone in the system settings.'**
  String get voiceProblemBlocked;

  /// No description provided for @voiceProblemNoMicrophone.
  ///
  /// In en, this message translates to:
  /// **'No microphone was found. Connect one and try again.'**
  String get voiceProblemNoMicrophone;

  /// No description provided for @voiceProblemInterrupted.
  ///
  /// In en, this message translates to:
  /// **'Listening was interrupted. Press the microphone again.'**
  String get voiceProblemInterrupted;

  /// No description provided for @voiceProblemModel.
  ///
  /// In en, this message translates to:
  /// **'The speech models could not be loaded. Delete them in the settings and download them again.'**
  String get voiceProblemModel;

  /// No description provided for @settingTitle.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingTitle;

  /// No description provided for @settingOpen.
  ///
  /// In en, this message translates to:
  /// **'Settings…'**
  String get settingOpen;

  /// No description provided for @settingFontSize.
  ///
  /// In en, this message translates to:
  /// **'Font size'**
  String get settingFontSize;

  /// No description provided for @settingDarkTheme.
  ///
  /// In en, this message translates to:
  /// **'Dark theme'**
  String get settingDarkTheme;

  /// No description provided for @settingLightTheme.
  ///
  /// In en, this message translates to:
  /// **'Light theme'**
  String get settingLightTheme;

  /// No description provided for @settingFileIcons.
  ///
  /// In en, this message translates to:
  /// **'File icons'**
  String get settingFileIcons;

  /// No description provided for @settingNoFileIcons.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get settingNoFileIcons;

  /// No description provided for @settingFont.
  ///
  /// In en, this message translates to:
  /// **'Font'**
  String get settingFont;

  /// No description provided for @settingLineHeight.
  ///
  /// In en, this message translates to:
  /// **'Line height'**
  String get settingLineHeight;

  /// No description provided for @settingLineHeightMore.
  ///
  /// In en, this message translates to:
  /// **'Increase Line Height'**
  String get settingLineHeightMore;

  /// No description provided for @settingLineHeightLess.
  ///
  /// In en, this message translates to:
  /// **'Decrease Line Height'**
  String get settingLineHeightLess;

  /// No description provided for @settingLigatures.
  ///
  /// In en, this message translates to:
  /// **'Enable ligatures'**
  String get settingLigatures;

  /// No description provided for @settingModelSonnet.
  ///
  /// In en, this message translates to:
  /// **'Default. Fast responses, best for talking.'**
  String get settingModelSonnet;

  /// No description provided for @settingModelOpus.
  ///
  /// In en, this message translates to:
  /// **'Deepest analysis. The first response takes a little longer.'**
  String get settingModelOpus;

  /// No description provided for @settingModelHaiku.
  ///
  /// In en, this message translates to:
  /// **'The lightest model, for short questions.'**
  String get settingModelHaiku;

  /// No description provided for @settingAccount.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get settingAccount;

  /// No description provided for @settingAccountPaid.
  ///
  /// In en, this message translates to:
  /// **'API key'**
  String get settingAccountPaid;

  /// No description provided for @settingAccountNone.
  ///
  /// In en, this message translates to:
  /// **'Not logged in'**
  String get settingAccountNone;

  /// No description provided for @settingAccountNote.
  ///
  /// In en, this message translates to:
  /// **'Talks count toward the limit of your plan. Obelus uses no API key and stops at the limit, so nothing is charged on top.'**
  String get settingAccountNote;

  /// No description provided for @statusShow.
  ///
  /// In en, this message translates to:
  /// **'Show Obelus'**
  String get statusShow;

  /// No description provided for @statusTalk.
  ///
  /// In en, this message translates to:
  /// **'Talk with {assistant}'**
  String statusTalk(String assistant);

  /// No description provided for @statusSilence.
  ///
  /// In en, this message translates to:
  /// **'Turn the Microphone Off'**
  String get statusSilence;

  /// No description provided for @statusQuit.
  ///
  /// In en, this message translates to:
  /// **'Quit Obelus'**
  String get statusQuit;

  /// No description provided for @settingAppearance.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get settingAppearance;

  /// No description provided for @settingEditor.
  ///
  /// In en, this message translates to:
  /// **'Editor'**
  String get settingEditor;

  /// No description provided for @settingModel.
  ///
  /// In en, this message translates to:
  /// **'Model'**
  String get settingModel;

  /// No description provided for @settingListening.
  ///
  /// In en, this message translates to:
  /// **'Speech-to-text'**
  String get settingListening;

  /// No description provided for @settingSpeaking.
  ///
  /// In en, this message translates to:
  /// **'Text-to-speech'**
  String get settingSpeaking;

  /// No description provided for @settingDisk.
  ///
  /// In en, this message translates to:
  /// **'Disk'**
  String get settingDisk;

  /// No description provided for @settingSpeechModels.
  ///
  /// In en, this message translates to:
  /// **'Speech models'**
  String get settingSpeechModels;

  /// No description provided for @settingSpeechLocal.
  ///
  /// In en, this message translates to:
  /// **'They run locally, no audio leaves this machine.'**
  String get settingSpeechLocal;

  /// No description provided for @voicePlay.
  ///
  /// In en, this message translates to:
  /// **'Play'**
  String get voicePlay;

  /// No description provided for @settingAssistantVoice.
  ///
  /// In en, this message translates to:
  /// **'{assistant}’s voice'**
  String settingAssistantVoice(String assistant);

  /// No description provided for @settingAssistantPage.
  ///
  /// In en, this message translates to:
  /// **'AI'**
  String get settingAssistantPage;

  /// No description provided for @settingAssistant.
  ///
  /// In en, this message translates to:
  /// **'Assistant'**
  String get settingAssistant;

  /// No description provided for @settingAssistantNote.
  ///
  /// In en, this message translates to:
  /// **'{assistant} reads the files you talk about, so their text goes to {maker}. Your approvals, notes and map stay when you switch.'**
  String settingAssistantNote(String assistant, String maker);

  /// No description provided for @settingAccountChange.
  ///
  /// In en, this message translates to:
  /// **'Change account'**
  String get settingAccountChange;

  /// No description provided for @settingSignIn.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get settingSignIn;

  /// No description provided for @settingSignInWaiting.
  ///
  /// In en, this message translates to:
  /// **'The sign-in page is open in your browser. Sign in there and Obelus goes on by itself.'**
  String get settingSignInWaiting;

  /// No description provided for @settingSignInFailed.
  ///
  /// In en, this message translates to:
  /// **'The sign-in was not completed.'**
  String get settingSignInFailed;

  /// No description provided for @settingAccountChangeNote.
  ///
  /// In en, this message translates to:
  /// **'“{action}” opens the sign-in page in your browser. Sign in there with the account you want to use. {program} in the terminal switches to it too.'**
  String settingAccountChangeNote(String action, String program);

  /// No description provided for @settingLookAgain.
  ///
  /// In en, this message translates to:
  /// **'Check again'**
  String get settingLookAgain;

  /// No description provided for @reviewHistory.
  ///
  /// In en, this message translates to:
  /// **'Review history'**
  String get reviewHistory;

  /// No description provided for @reviewNow.
  ///
  /// In en, this message translates to:
  /// **'As it is now'**
  String get reviewNow;

  /// No description provided for @reviewFirst.
  ///
  /// In en, this message translates to:
  /// **'first review'**
  String get reviewFirst;

  /// No description provided for @reviewBackToNow.
  ///
  /// In en, this message translates to:
  /// **'Back to now'**
  String get reviewBackToNow;

  /// No description provided for @reviewAt.
  ///
  /// In en, this message translates to:
  /// **'Review of {time}'**
  String reviewAt(String time);

  /// No description provided for @tellingBack.
  ///
  /// In en, this message translates to:
  /// **'Hear the sentence before'**
  String get tellingBack;

  /// No description provided for @tellingForward.
  ///
  /// In en, this message translates to:
  /// **'Next sentence'**
  String get tellingForward;

  /// No description provided for @tellingPause.
  ///
  /// In en, this message translates to:
  /// **'Pause'**
  String get tellingPause;

  /// No description provided for @tellingGoOn.
  ///
  /// In en, this message translates to:
  /// **'Go on'**
  String get tellingGoOn;

  /// No description provided for @tellingGeneral.
  ///
  /// In en, this message translates to:
  /// **'In short'**
  String get tellingGeneral;

  /// No description provided for @tellingQuestion.
  ///
  /// In en, this message translates to:
  /// **'Question'**
  String get tellingQuestion;

  /// No description provided for @tellingStep.
  ///
  /// In en, this message translates to:
  /// **'Step {step} of {count}'**
  String tellingStep(int step, int count);

  /// No description provided for @tellingLeft.
  ///
  /// In en, this message translates to:
  /// **'{time} left'**
  String tellingLeft(String time);

  /// No description provided for @tellingLeftAtLeast.
  ///
  /// In en, this message translates to:
  /// **'at least {time} left'**
  String tellingLeftAtLeast(String time);

  /// No description provided for @talkListen.
  ///
  /// In en, this message translates to:
  /// **'Listen again'**
  String get talkListen;

  /// No description provided for @mapView.
  ///
  /// In en, this message translates to:
  /// **'View'**
  String get mapView;

  /// No description provided for @mapViewAutomatic.
  ///
  /// In en, this message translates to:
  /// **'Automatic'**
  String get mapViewAutomatic;

  /// No description provided for @mapViewWave.
  ///
  /// In en, this message translates to:
  /// **'Wave'**
  String get mapViewWave;

  /// No description provided for @mapViewSquares.
  ///
  /// In en, this message translates to:
  /// **'Squares'**
  String get mapViewSquares;

  /// No description provided for @mapViewNames.
  ///
  /// In en, this message translates to:
  /// **'List'**
  String get mapViewNames;

  /// No description provided for @mapLegendSquares.
  ///
  /// In en, this message translates to:
  /// **'Each square is a file.'**
  String get mapLegendSquares;
}

class _CopyDelegate extends LocalizationsDelegate<Copy> {
  const _CopyDelegate();

  @override
  Future<Copy> load(Locale locale) {
    return SynchronousFuture<Copy>(lookupCopy(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>[
    'ar',
    'bn',
    'en',
    'es',
    'fr',
    'hi',
    'id',
    'pt',
    'ru',
    'tr',
    'zh',
  ].contains(locale.languageCode);

  @override
  bool shouldReload(_CopyDelegate old) => false;
}

Copy lookupCopy(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return CopyAr();
    case 'bn':
      return CopyBn();
    case 'en':
      return CopyEn();
    case 'es':
      return CopyEs();
    case 'fr':
      return CopyFr();
    case 'hi':
      return CopyHi();
    case 'id':
      return CopyId();
    case 'pt':
      return CopyPt();
    case 'ru':
      return CopyRu();
    case 'tr':
      return CopyTr();
    case 'zh':
      return CopyZh();
  }

  throw FlutterError(
    'Copy.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}

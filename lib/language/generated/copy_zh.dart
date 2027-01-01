// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'copy.dart';

// ignore_for_file: type=lint

/// The translations for Chinese (`zh`).
class CopyZh extends Copy {
  CopyZh([String locale = 'zh']) : super(locale);

  @override
  String get appName => 'Obelus';

  @override
  String get cancel => '取消';

  @override
  String get close => '关闭';

  @override
  String get placeWhole => '整个文件';

  @override
  String placeLine(int line) {
    return '第 $line 行';
  }

  @override
  String placeLines(int first, int last) {
    return '第 $first–$last 行';
  }

  @override
  String get projectMenu => '项目和设置';

  @override
  String get projectOpen => '打开项目…';

  @override
  String get projectOpenRecent => '打开最近的项目';

  @override
  String get projectRemove => '从列表中移除';

  @override
  String projectConfirmRemove(String name) {
    return '要从列表中移除 $name 吗？';
  }

  @override
  String get projectConfirmRemoveText => '项目文件夹和审查数据会保留。重新打开该文件夹即可从上次的地方继续。';

  @override
  String get projectGone => '找不到文件夹';

  @override
  String get projectNone => '打开项目文件夹';

  @override
  String get projectEmptyTitle => '打开项目文件夹';

  @override
  String get projectEmptyText => '选择电脑上的项目文件夹，或将其拖到这里。';

  @override
  String get projectFailed => '无法打开项目。其文件夹可能已被移动或删除。';

  @override
  String get projectGitMissing => '未找到 git';

  @override
  String get projectGitMissingText => 'Obelus 通过 git 列出文件。请从 git-scm.com 安装后重试。';

  @override
  String get projectNotOpened => '无法打开项目';

  @override
  String get projectNotOpenedText => '其文件夹可能已被移动或删除。';

  @override
  String get projectOpening => '正在打开项目';

  @override
  String get projectDrop => '拖放项目文件夹以打开';

  @override
  String get settingLanguage => '语言';

  @override
  String get settingTheme => '主题';

  @override
  String get settingThemeSystem => '跟随操作系统';

  @override
  String get fileRootFolder => '根目录';

  @override
  String fileLineCount(int count) {
    final intl.NumberFormat countNumberFormat = intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$countString 行');
    return '$_temp0';
  }

  @override
  String get noteCodeApply => '应用';

  @override
  String get noteCodeUndo => '还原';

  @override
  String get noteCodeChanged => '这些行已更改，新代码不再适用。';

  @override
  String get noteCopied => '已复制';

  @override
  String get voiceTurnOff => '关闭麦克风';

  @override
  String get voiceHush => '停止';

  @override
  String get voiceModelDownloadFailed => '无法下载语音模型。';

  @override
  String get voiceModelRetry => '重试';

  @override
  String voiceModelProgress(String received, String total) {
    return '正在下载语音模型，$received / $total';
  }

  @override
  String get voiceModelQuestion => '下载语音模型？';

  @override
  String voiceModelConsequence(String assistant, String size) {
    return '$assistant 通过 Whisper 听懂你的话，通过 Supertonic 说话。两者都在本地运行，音频不会离开本机。它们占用 $size 磁盘空间，对话时约占用 1 GB 内存。';
  }

  @override
  String get voiceModelDownload => '下载';

  @override
  String get voiceModelRemoveQuestion => '删除语音模型？';

  @override
  String voiceModelRemoveConsequence(String size) {
    return '这将释放 $size 磁盘空间。之后可以重新下载。';
  }

  @override
  String get menuFile => '文件';

  @override
  String get menuEdit => '编辑';

  @override
  String get menuView => '查看';

  @override
  String get menuWindow => '窗口';

  @override
  String get menuUndo => '撤销';

  @override
  String get menuRedo => '恢复';

  @override
  String get menuCut => '剪切';

  @override
  String get menuBack => '后退';

  @override
  String get menuForward => '前进';

  @override
  String get menuCopy => '复制';

  @override
  String get menuPaste => '粘贴';

  @override
  String get menuSelectAll => '全选';

  @override
  String get menuLargerFont => '增大字号';

  @override
  String get menuSmallerFont => '减小字号';

  @override
  String get menuResetFont => '重置字号';

  @override
  String get stageInvitation => '我们一起过一遍这些代码吧。按下麦克风说话、直接输入，或点击地图上的文件夹。';

  @override
  String stageInvitationChanged(int count) {
    final intl.NumberFormat countNumberFormat = intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString 个文件已更改，正在等待你批准。',
    );
    return '$_temp0按下麦克风，我们一起看看。';
  }

  @override
  String get stageAsk => '提问，或写下你想去哪里';

  @override
  String stageTalk(String assistant) {
    return '与 $assistant 对话';
  }

  @override
  String get stageWrite => '用文字提问';

  @override
  String get stageSpaceKey => '空格';

  @override
  String get stageTalkHere => '聊聊这里';

  @override
  String get stageCode => '代码';

  @override
  String get stageMap => '地图';

  @override
  String get stageNotes => '笔记';

  @override
  String get stageConversation => '对话';

  @override
  String stageNoCode(String assistant) {
    return '没有打开的文件。在地图上选一个，或问 $assistant 从哪里开始。';
  }

  @override
  String get stageNext => '下一步';

  @override
  String get mapLegend => '每个条形代表一个文件，高度表示行数。';

  @override
  String mapCount(int count) {
    final intl.NumberFormat countNumberFormat = intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$countString 个文件');
    return '$_temp0';
  }

  @override
  String get standingChanged => '已更改';

  @override
  String get standingReviewed => '已审查';

  @override
  String get standingUnreviewed => '未审查';

  @override
  String standingGone(int count) {
    final intl.NumberFormat countNumberFormat = intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return '$countString 个已删除';
  }

  @override
  String get approve => '批准';

  @override
  String get approveExplained => '我已审查此文件';

  @override
  String get approvalWithdraw => '撤回批准';

  @override
  String get goBack => '后退';

  @override
  String get goForward => '前进';

  @override
  String get nextChange => '下一个更改';

  @override
  String get previousChange => '上一个更改';

  @override
  String get nextFile => '下一个文件';

  @override
  String changeLines(int count) {
    final intl.NumberFormat countNumberFormat = intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$countString 行已更改');
    return '$_temp0';
  }

  @override
  String get changeBefore => '更改前';

  @override
  String get changeAdded => '新增行';

  @override
  String get trialRunning => '测试运行中';

  @override
  String get trialPassed => '测试通过';

  @override
  String get trialFailed => '测试失败';

  @override
  String get mapFolders => '文件夹';

  @override
  String get mapFiles => '文件';

  @override
  String get mapOthers => '其他';

  @override
  String get mapOwnFiles => '自身的文件';

  @override
  String get mapFileUnit => '文件数';

  @override
  String get mapLineUnit => '行数';

  @override
  String noteNone(String assistant) {
    return '还没有笔记。对话时说“记一下”，$assistant 就会写下来。需要长期生效的规则，请说“记住这个”。';
  }

  @override
  String get noteShow => '在代码中显示';

  @override
  String get remove => '删除';

  @override
  String get noteConfirmRemove => '删除此笔记？';

  @override
  String get removeIsFinal => '此操作无法撤销。';

  @override
  String get noteNotWritten => '新代码未写入文件';

  @override
  String memoryTitle(String assistant) {
    return '$assistant 的记忆';
  }

  @override
  String memoryConfirmRemove(String assistant) {
    return '要让 $assistant 忘记这条吗？';
  }

  @override
  String get noteCopyAll => '全部复制为 Markdown';

  @override
  String get talkNone => '你们还没有对话。';

  @override
  String companionSpeaking(String assistant) {
    return '$assistant 正在说话';
  }

  @override
  String get replyNotUnderstood => '没听懂';

  @override
  String get replyExample => '举个例子';

  @override
  String get replyRepeat => '再说一遍';

  @override
  String companionThinking(String assistant) {
    return '$assistant 正在思考';
  }

  @override
  String companionNotInstalled(String program, String homepage) {
    return '这台电脑上没有安装 $program。请从 $homepage 安装，然后重试。';
  }

  @override
  String companionNotSignedIn(String program) {
    return '$program 尚未登录。请在“设置 > AI”中登录。';
  }

  @override
  String companionPaidLogin(String program) {
    return '$program 使用 API 密钥登录，这次对话会按用量计费，因此 Obelus 没有启动它。请在“设置 > AI”中用你的套餐登录。';
  }

  @override
  String companionLimitReached(String assistant, String time) {
    return '你的 $assistant 订阅方案已达到用量上限。为避免产生额外费用，Obelus 已停止。用量将在 $time 重置。';
  }

  @override
  String companionStopped(String assistant, String message) {
    return '无法连接到 $assistant。你可以重新提问。$message';
  }

  @override
  String get settingVoice => '声音';

  @override
  String get voiceWoman => '女声';

  @override
  String get voiceMan => '男声';

  @override
  String voiceNumbered(String kind, int number) {
    return '$kind $number';
  }

  @override
  String get voiceComputer => '系统语音';

  @override
  String voiceSample(String assistant) {
    return '你好，我是 $assistant。我们一起过一遍这些代码吧。';
  }

  @override
  String get voiceModelLater => '暂时用系统语音';

  @override
  String get voiceProblemBlocked => '没有麦克风权限。请在系统设置的“隐私与安全性 > 麦克风”中允许 Obelus。';

  @override
  String get voiceProblemNoMicrophone => '未找到麦克风。请连接后重试。';

  @override
  String get voiceProblemInterrupted => '聆听被中断。请再次按下麦克风。';

  @override
  String get voiceProblemModel => '无法加载语音模型。请在设置中删除后重新下载。';

  @override
  String get settingTitle => '设置';

  @override
  String get settingOpen => '设置…';

  @override
  String get settingFontSize => '字号';

  @override
  String get settingDarkTheme => '深色主题';

  @override
  String get settingLightTheme => '浅色主题';

  @override
  String get settingFileIcons => '文件图标';

  @override
  String get settingNoFileIcons => '无';

  @override
  String get settingFont => '字体';

  @override
  String get settingLineHeight => '行高';

  @override
  String get settingLineHeightMore => '增大行高';

  @override
  String get settingLineHeightLess => '减小行高';

  @override
  String get settingLigatures => '启用连字';

  @override
  String get settingModelSonnet => '默认。响应快，最适合对话。';

  @override
  String get settingModelOpus => '分析最深入。首次响应稍慢。';

  @override
  String get settingModelHaiku => '最轻量的模型，适合简短问题。';

  @override
  String get settingAccount => '账户';

  @override
  String get settingAccountPaid => 'API 密钥';

  @override
  String get settingAccountNone => '未登录';

  @override
  String get settingAccountNote => '对话计入你订阅方案的用量上限。Obelus 不使用 API 密钥，达到上限即停止，不会产生额外费用。';

  @override
  String get statusShow => '显示 Obelus';

  @override
  String statusTalk(String assistant) {
    return '与 $assistant 对话';
  }

  @override
  String get statusSilence => '关闭麦克风';

  @override
  String get statusQuit => '退出 Obelus';

  @override
  String get settingAppearance => '外观';

  @override
  String get settingEditor => '编辑器';

  @override
  String get settingModel => '模型';

  @override
  String get settingListening => '语音转文字';

  @override
  String get settingSpeaking => '文字转语音';

  @override
  String get settingDisk => '磁盘';

  @override
  String get settingSpeechModels => '语音模型';

  @override
  String get settingSpeechLocal => '它们在本地运行，音频不会离开本机。';

  @override
  String get voicePlay => '播放';

  @override
  String settingAssistantVoice(String assistant) {
    return '$assistant 的声音';
  }

  @override
  String get settingAssistantPage => 'AI';

  @override
  String get settingAssistant => '助手';

  @override
  String settingAssistantNote(String assistant, String maker) {
    return '$assistant 会读取你谈到的文件，因此其内容会发送给 $maker。切换后，你的批准、笔记和地图都会保留。';
  }

  @override
  String get settingAccountChange => '切换账号';

  @override
  String get settingSignIn => '登录';

  @override
  String get settingSignInWaiting => '登录页面已在浏览器中打开。在那里登录后，Obelus 会自动继续。';

  @override
  String get settingSignInFailed => '登录未完成。';

  @override
  String settingAccountChangeNote(String action, String program) {
    return '“$action”会在浏览器中打开登录页面。请在那里用你想使用的账号登录。终端中的 $program 也会切换到该账号。';
  }

  @override
  String get settingLookAgain => '重新检查';

  @override
  String get reviewHistory => '审查历史';

  @override
  String get reviewNow => '当前内容';

  @override
  String get reviewFirst => '首次审查';

  @override
  String get reviewBackToNow => '返回当前内容';

  @override
  String reviewAt(String time) {
    return '$time 的审查';
  }

  @override
  String get tellingBack => '上一句';

  @override
  String get tellingForward => '下一句';

  @override
  String get tellingPause => '暂停';

  @override
  String get tellingGoOn => '继续';

  @override
  String get tellingGeneral => '概述';

  @override
  String get tellingQuestion => '提问';

  @override
  String tellingStep(int step, int count) {
    return '第 $step / $count 步';
  }

  @override
  String tellingLeft(String time) {
    return '还剩 $time';
  }

  @override
  String tellingLeftAtLeast(String time) {
    return '至少还剩 $time';
  }

  @override
  String get talkListen => '再听一遍';

  @override
  String get mapView => '视图';

  @override
  String get mapViewAutomatic => '自动';

  @override
  String get mapViewWave => '波形';

  @override
  String get mapViewSquares => '方格';

  @override
  String get mapViewNames => '列表';

  @override
  String get mapLegendSquares => '每个方格代表一个文件。';
}

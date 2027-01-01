// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'copy.dart';

// ignore_for_file: type=lint

/// The translations for Portuguese (`pt`).
class CopyPt extends Copy {
  CopyPt([String locale = 'pt']) : super(locale);

  @override
  String get appName => 'Obelus';

  @override
  String get cancel => 'Cancelar';

  @override
  String get close => 'Fechar';

  @override
  String get placeWhole => 'Arquivo inteiro';

  @override
  String placeLine(int line) {
    return 'Linha $line';
  }

  @override
  String placeLines(int first, int last) {
    return 'Linhas $first–$last';
  }

  @override
  String get projectMenu => 'Projetos e configurações';

  @override
  String get projectOpen => 'Abrir projeto…';

  @override
  String get projectOpenRecent => 'Abrir recente';

  @override
  String get projectRemove => 'Remover da lista';

  @override
  String projectConfirmRemove(String name) {
    return 'Remover $name da lista?';
  }

  @override
  String get projectConfirmRemoveText =>
      'A pasta do projeto e os dados de revisão são mantidos. Abra a pasta novamente para continuar de onde parou.';

  @override
  String get projectGone => 'Pasta não encontrada';

  @override
  String get projectNone => 'Abrir uma pasta de projeto';

  @override
  String get projectEmptyTitle => 'Abra uma pasta de projeto';

  @override
  String get projectEmptyText => 'Escolha uma pasta de projeto no seu computador ou solte-a aqui.';

  @override
  String get projectFailed =>
      'Não foi possível abrir o projeto. A pasta pode ter sido movida ou excluída.';

  @override
  String get projectGitMissing => 'git não encontrado';

  @override
  String get projectGitMissingText =>
      'O Obelus lista os arquivos com o git. Instale-o em git-scm.com e tente novamente.';

  @override
  String get projectNotOpened => 'Não foi possível abrir o projeto';

  @override
  String get projectNotOpenedText => 'A pasta pode ter sido movida ou excluída.';

  @override
  String get projectOpening => 'Abrindo o projeto';

  @override
  String get projectDrop => 'Solte a pasta do projeto para abri-la';

  @override
  String get settingLanguage => 'Idioma';

  @override
  String get settingTheme => 'Tema';

  @override
  String get settingThemeSystem => 'Sincronizar com o SO';

  @override
  String get fileRootFolder => 'Raiz';

  @override
  String fileLineCount(int count) {
    final intl.NumberFormat countNumberFormat = intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString linhas',
      one: '$countString linha',
    );
    return '$_temp0';
  }

  @override
  String get noteCodeApply => 'Aplicar';

  @override
  String get noteCodeUndo => 'Reverter';

  @override
  String get noteCodeChanged => 'Estas linhas mudaram e o novo código não se encaixa mais.';

  @override
  String get noteCopied => 'Copiado';

  @override
  String get voiceTurnOff => 'Desligar o microfone';

  @override
  String get voiceHush => 'Parar';

  @override
  String get voiceModelDownloadFailed => 'Não foi possível baixar os modelos de voz.';

  @override
  String get voiceModelRetry => 'Tentar novamente';

  @override
  String voiceModelProgress(String received, String total) {
    return 'Baixando os modelos de voz, $received de $total';
  }

  @override
  String get voiceModelQuestion => 'Baixar os modelos de voz?';

  @override
  String voiceModelConsequence(String assistant, String size) {
    return 'O $assistant entende você pelo Whisper e fala pelo Supertonic. Os dois rodam localmente e nenhum áudio sai desta máquina. Eles ocupam $size em disco e cerca de 1 GB de RAM enquanto você fala.';
  }

  @override
  String get voiceModelDownload => 'Baixar';

  @override
  String get voiceModelRemoveQuestion => 'Excluir os modelos de voz?';

  @override
  String voiceModelRemoveConsequence(String size) {
    return 'Isso libera $size em disco. Você pode baixá-los novamente depois.';
  }

  @override
  String get menuFile => 'Arquivo';

  @override
  String get menuEdit => 'Editar';

  @override
  String get menuView => 'Exibir';

  @override
  String get menuWindow => 'Janela';

  @override
  String get menuUndo => 'Desfazer';

  @override
  String get menuRedo => 'Refazer';

  @override
  String get menuCut => 'Recortar';

  @override
  String get menuBack => 'Voltar';

  @override
  String get menuForward => 'Avançar';

  @override
  String get menuCopy => 'Copiar';

  @override
  String get menuPaste => 'Colar';

  @override
  String get menuSelectAll => 'Selecionar Tudo';

  @override
  String get menuLargerFont => 'Aumentar Tamanho da Fonte';

  @override
  String get menuSmallerFont => 'Diminuir Tamanho da Fonte';

  @override
  String get menuResetFont => 'Redefinir Tamanho da Fonte';

  @override
  String get stageInvitation =>
      'Vamos percorrer este código juntos. Aperte o microfone e fale, digite ou clique em uma pasta no mapa.';

  @override
  String stageInvitationChanged(int count) {
    final intl.NumberFormat countNumberFormat = intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString arquivos mudaram e aguardam',
      one: '$countString arquivo mudou e aguarda',
    );
    return '$_temp0 sua aprovação. Aperte o microfone e vamos ver juntos.';
  }

  @override
  String get stageAsk => 'Pergunte ou escreva aonde quer ir';

  @override
  String stageTalk(String assistant) {
    return 'Falar com o $assistant';
  }

  @override
  String get stageWrite => 'Perguntar por escrito';

  @override
  String get stageSpaceKey => 'Espaço';

  @override
  String get stageTalkHere => 'Falar sobre isto';

  @override
  String get stageCode => 'Código';

  @override
  String get stageMap => 'Mapa';

  @override
  String get stageNotes => 'Notas';

  @override
  String get stageConversation => 'Conversa';

  @override
  String stageNoCode(String assistant) {
    return 'Nenhum arquivo aberto. Escolha um no mapa ou pergunte ao $assistant por onde começar.';
  }

  @override
  String get stageNext => 'Próximo passo';

  @override
  String get mapLegend => 'Cada barra é um arquivo, e a altura é o número de linhas.';

  @override
  String mapCount(int count) {
    final intl.NumberFormat countNumberFormat = intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString arquivos',
      one: '$countString arquivo',
    );
    return '$_temp0';
  }

  @override
  String get standingChanged => 'com mudanças';

  @override
  String get standingReviewed => 'revisão feita';

  @override
  String get standingUnreviewed => 'sem revisão';

  @override
  String standingGone(int count) {
    final intl.NumberFormat countNumberFormat = intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString excluídos',
      one: '$countString excluído',
    );
    return '$_temp0';
  }

  @override
  String get approve => 'Aprovar';

  @override
  String get approveExplained => 'Eu revisei este arquivo';

  @override
  String get approvalWithdraw => 'Retirar a aprovação';

  @override
  String get goBack => 'Voltar';

  @override
  String get goForward => 'Avançar';

  @override
  String get nextChange => 'Próxima alteração';

  @override
  String get previousChange => 'Alteração anterior';

  @override
  String get nextFile => 'Próximo arquivo';

  @override
  String changeLines(int count) {
    final intl.NumberFormat countNumberFormat = intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString linhas alteradas',
      one: '$countString linha alterada',
    );
    return '$_temp0';
  }

  @override
  String get changeBefore => 'Antes';

  @override
  String get changeAdded => 'Linha nova';

  @override
  String get trialRunning => 'Teste em execução';

  @override
  String get trialPassed => 'O teste passou';

  @override
  String get trialFailed => 'O teste falhou';

  @override
  String get mapFolders => 'Pastas';

  @override
  String get mapFiles => 'Arquivos';

  @override
  String get mapOthers => 'Outros';

  @override
  String get mapOwnFiles => 'arquivos próprios';

  @override
  String get mapFileUnit => 'arquivos';

  @override
  String get mapLineUnit => 'linhas';

  @override
  String noteNone(String assistant) {
    return 'Nenhuma nota ainda. Diga “anote isso” enquanto fala e o $assistant escreve. Diga “lembre disso” para uma regra permanente.';
  }

  @override
  String get noteShow => 'Mostrar no código';

  @override
  String get remove => 'Excluir';

  @override
  String get noteConfirmRemove => 'Excluir esta nota?';

  @override
  String get removeIsFinal => 'Não é possível desfazer.';

  @override
  String get noteNotWritten => 'O novo código não foi gravado no arquivo';

  @override
  String memoryTitle(String assistant) {
    return 'Memória do $assistant';
  }

  @override
  String memoryConfirmRemove(String assistant) {
    return 'O $assistant deve esquecer isto?';
  }

  @override
  String get noteCopyAll => 'Copiar tudo como Markdown';

  @override
  String get talkNone => 'Vocês ainda não conversaram.';

  @override
  String companionSpeaking(String assistant) {
    return '$assistant está falando';
  }

  @override
  String get replyNotUnderstood => 'Não entendi';

  @override
  String get replyExample => 'Dê um exemplo';

  @override
  String get replyRepeat => 'Repita';

  @override
  String companionThinking(String assistant) {
    return '$assistant está pensando';
  }

  @override
  String companionNotInstalled(String program, String homepage) {
    return '$program não está instalado neste computador. Instale a partir de $homepage e tente de novo.';
  }

  @override
  String companionNotSignedIn(String program) {
    return '$program não está conectado. Entre em Configurações > IA.';
  }

  @override
  String companionPaidLogin(String program) {
    return '$program está conectado com uma chave de API, então esta conversa seria cobrada por uso. O Obelus não a iniciou. Entre com o seu plano em Configurações > IA.';
  }

  @override
  String companionLimitReached(String assistant, String time) {
    return 'O limite do seu plano do $assistant foi atingido. O Obelus parou para que nada seja cobrado a mais. O limite é renovado às $time.';
  }

  @override
  String companionStopped(String assistant, String message) {
    return 'Não foi possível acessar o $assistant. Você pode perguntar novamente. $message';
  }

  @override
  String get settingVoice => 'Voz';

  @override
  String get voiceWoman => 'Feminina';

  @override
  String get voiceMan => 'Masculina';

  @override
  String voiceNumbered(String kind, int number) {
    return '$kind $number';
  }

  @override
  String get voiceComputer => 'Voz do sistema';

  @override
  String voiceSample(String assistant) {
    return 'Olá, eu sou o $assistant. Vamos percorrer este código juntos.';
  }

  @override
  String get voiceModelLater => 'Voz do sistema por enquanto';

  @override
  String get voiceProblemBlocked =>
      'Sem permissão para o microfone. Permita o Obelus em Privacidade e Segurança > Microfone, nos ajustes do sistema.';

  @override
  String get voiceProblemNoMicrophone =>
      'Nenhum microfone encontrado. Conecte um e tente novamente.';

  @override
  String get voiceProblemInterrupted => 'A escuta foi interrompida. Aperte o microfone novamente.';

  @override
  String get voiceProblemModel =>
      'Não foi possível carregar os modelos de voz. Exclua-os nas configurações e baixe-os novamente.';

  @override
  String get settingTitle => 'Configurações';

  @override
  String get settingOpen => 'Configurações…';

  @override
  String get settingFontSize => 'Tamanho da fonte';

  @override
  String get settingDarkTheme => 'Tema escuro';

  @override
  String get settingLightTheme => 'Tema claro';

  @override
  String get settingFileIcons => 'Ícones de arquivo';

  @override
  String get settingNoFileIcons => 'Nenhum';

  @override
  String get settingFont => 'Fonte';

  @override
  String get settingLineHeight => 'Altura da linha';

  @override
  String get settingLineHeightMore => 'Aumentar Altura da Linha';

  @override
  String get settingLineHeightLess => 'Diminuir Altura da Linha';

  @override
  String get settingLigatures => 'Habilitar ligaduras';

  @override
  String get settingModelSonnet => 'Padrão. Respostas rápidas, o melhor para conversar.';

  @override
  String get settingModelOpus =>
      'A análise mais profunda. A primeira resposta demora um pouco mais.';

  @override
  String get settingModelHaiku => 'O modelo mais leve, para perguntas curtas.';

  @override
  String get settingAccount => 'Conta';

  @override
  String get settingAccountPaid => 'Chave de API';

  @override
  String get settingAccountNone => 'Não conectado';

  @override
  String get settingAccountNote =>
      'As conversas contam no limite do seu plano. O Obelus não usa chave de API e para no limite, então nada é cobrado a mais.';

  @override
  String get statusShow => 'Mostrar o Obelus';

  @override
  String statusTalk(String assistant) {
    return 'Falar com o $assistant';
  }

  @override
  String get statusSilence => 'Desligar o Microfone';

  @override
  String get statusQuit => 'Sair do Obelus';

  @override
  String get settingAppearance => 'Aparência';

  @override
  String get settingEditor => 'Editor';

  @override
  String get settingModel => 'Modelo';

  @override
  String get settingListening => 'Fala para texto';

  @override
  String get settingSpeaking => 'Texto para fala';

  @override
  String get settingDisk => 'Disco';

  @override
  String get settingSpeechModels => 'Modelos de voz';

  @override
  String get settingSpeechLocal => 'Eles rodam localmente, nenhum áudio sai desta máquina.';

  @override
  String get voicePlay => 'Reproduzir';

  @override
  String settingAssistantVoice(String assistant) {
    return 'Voz do $assistant';
  }

  @override
  String get settingAssistantPage => 'IA';

  @override
  String get settingAssistant => 'Assistente';

  @override
  String settingAssistantNote(String assistant, String maker) {
    return '$assistant lê os arquivos sobre os quais você conversa, então o texto deles vai para $maker. Suas aprovações, notas e o mapa continuam ao trocar.';
  }

  @override
  String get settingAccountChange => 'Trocar de conta';

  @override
  String get settingSignIn => 'Entrar';

  @override
  String get settingSignInWaiting =>
      'A página de login está aberta no seu navegador. Entre por lá e o Obelus continua sozinho.';

  @override
  String get settingSignInFailed => 'O login não foi concluído.';

  @override
  String settingAccountChangeNote(String action, String program) {
    return '“$action” abre a página de login no seu navegador. Entre por lá com a conta que quer usar. $program no terminal também passa a usá-la.';
  }

  @override
  String get settingLookAgain => 'Verificar de novo';

  @override
  String get reviewHistory => 'Histórico de revisões';

  @override
  String get reviewNow => 'Como está agora';

  @override
  String get reviewFirst => 'primeira revisão';

  @override
  String get reviewBackToNow => 'Voltar ao atual';

  @override
  String reviewAt(String time) {
    return 'Revisão de $time';
  }

  @override
  String get tellingBack => 'Frase anterior';

  @override
  String get tellingForward => 'Próxima frase';

  @override
  String get tellingPause => 'Pausar';

  @override
  String get tellingGoOn => 'Continuar';

  @override
  String get tellingGeneral => 'Em geral';

  @override
  String get tellingQuestion => 'Pergunta';

  @override
  String tellingStep(int step, int count) {
    return 'Passo $step de $count';
  }

  @override
  String tellingLeft(String time) {
    return 'Faltam $time';
  }

  @override
  String tellingLeftAtLeast(String time) {
    return 'Pelo menos mais $time';
  }

  @override
  String get talkListen => 'Ouvir de novo';

  @override
  String get mapView => 'Visualização';

  @override
  String get mapViewAutomatic => 'Automática';

  @override
  String get mapViewWave => 'Onda';

  @override
  String get mapViewSquares => 'Quadrados';

  @override
  String get mapViewNames => 'Lista';

  @override
  String get mapLegendSquares => 'Cada quadrado é um arquivo.';
}

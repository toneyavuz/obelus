// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'copy.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class CopyFr extends Copy {
  CopyFr([String locale = 'fr']) : super(locale);

  @override
  String get appName => 'Obelus';

  @override
  String get cancel => 'Annuler';

  @override
  String get close => 'Fermer';

  @override
  String get placeWhole => 'Fichier entier';

  @override
  String placeLine(int line) {
    return 'Ligne $line';
  }

  @override
  String placeLines(int first, int last) {
    return 'Lignes $first–$last';
  }

  @override
  String get projectMenu => 'Projets et paramètres';

  @override
  String get projectOpen => 'Ouvrir un projet…';

  @override
  String get projectOpenRecent => 'Ouvrir un projet récent';

  @override
  String get projectRemove => 'Retirer de la liste';

  @override
  String projectConfirmRemove(String name) {
    return 'Retirer $name de la liste ?';
  }

  @override
  String get projectConfirmRemoveText =>
      'Le dossier du projet et ses données de revue sont conservés. Rouvrez le dossier pour reprendre où vous en étiez.';

  @override
  String get projectGone => 'Dossier introuvable';

  @override
  String get projectNone => 'Ouvrir un dossier de projet';

  @override
  String get projectEmptyTitle => 'Ouvrez un dossier de projet';

  @override
  String get projectEmptyText =>
      'Choisissez un dossier de projet sur votre ordinateur ou déposez-le ici.';

  @override
  String get projectFailed =>
      'Impossible d’ouvrir le projet. Son dossier a peut-être été déplacé ou supprimé.';

  @override
  String get projectGitMissing => 'git introuvable';

  @override
  String get projectGitMissingText =>
      'Obelus liste les fichiers avec git. Installez-le depuis git-scm.com et réessayez.';

  @override
  String get projectNotOpened => 'Impossible d’ouvrir le projet';

  @override
  String get projectNotOpenedText => 'Son dossier a peut-être été déplacé ou supprimé.';

  @override
  String get projectOpening => 'Ouverture du projet';

  @override
  String get projectDrop => 'Déposez le dossier du projet pour l’ouvrir';

  @override
  String get settingLanguage => 'Langue';

  @override
  String get settingTheme => 'Thème';

  @override
  String get settingThemeSystem => 'Synchroniser avec l’OS';

  @override
  String get fileRootFolder => 'Racine';

  @override
  String fileLineCount(int count) {
    final intl.NumberFormat countNumberFormat = intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString lignes',
      one: '$countString ligne',
    );
    return '$_temp0';
  }

  @override
  String get noteCodeApply => 'Appliquer';

  @override
  String get noteCodeUndo => 'Rétablir l’original';

  @override
  String get noteCodeChanged => 'Ces lignes ont changé, le nouveau code ne convient plus.';

  @override
  String get noteCopied => 'Copié';

  @override
  String get voiceTurnOff => 'Couper le microphone';

  @override
  String get voiceHush => 'Arrêter';

  @override
  String get voiceModelDownloadFailed => 'Impossible de télécharger les modèles vocaux.';

  @override
  String get voiceModelRetry => 'Réessayer';

  @override
  String voiceModelProgress(String received, String total) {
    return 'Téléchargement des modèles vocaux, $received sur $total';
  }

  @override
  String get voiceModelQuestion => 'Télécharger les modèles vocaux ?';

  @override
  String voiceModelConsequence(String assistant, String size) {
    return '$assistant vous comprend grâce à Whisper et parle avec Supertonic. Les deux s’exécutent en local et aucun son ne quitte cette machine. Ils occupent $size sur le disque et environ 1 Go de RAM pendant que vous parlez.';
  }

  @override
  String get voiceModelDownload => 'Télécharger';

  @override
  String get voiceModelRemoveQuestion => 'Supprimer les modèles vocaux ?';

  @override
  String voiceModelRemoveConsequence(String size) {
    return 'Cela libère $size d’espace disque. Vous pourrez les télécharger à nouveau plus tard.';
  }

  @override
  String get menuFile => 'Fichier';

  @override
  String get menuEdit => 'Edition';

  @override
  String get menuView => 'Affichage';

  @override
  String get menuWindow => 'Fenêtre';

  @override
  String get menuUndo => 'Annuler';

  @override
  String get menuRedo => 'Rétablir';

  @override
  String get menuCut => 'Couper';

  @override
  String get menuBack => 'Précédent';

  @override
  String get menuForward => 'Suivant';

  @override
  String get menuCopy => 'Copier';

  @override
  String get menuPaste => 'Coller';

  @override
  String get menuSelectAll => 'Tout sélectionner';

  @override
  String get menuLargerFont => 'Augmenter la taille de police';

  @override
  String get menuSmallerFont => 'Réduire la taille de police';

  @override
  String get menuResetFont => 'Réinitialiser la taille de police';

  @override
  String get stageInvitation =>
      'Parcourons ce code ensemble. Appuyez sur le microphone et parlez, écrivez ou cliquez sur un dossier de la carte.';

  @override
  String stageInvitationChanged(int count) {
    final intl.NumberFormat countNumberFormat = intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString fichiers ont changé et attendent',
      one: '$countString fichier a changé et attend',
    );
    return '$_temp0 votre approbation. Appuyez sur le microphone et regardons ensemble.';
  }

  @override
  String get stageAsk => 'Posez une question ou écrivez où aller';

  @override
  String stageTalk(String assistant) {
    return 'Parler avec $assistant';
  }

  @override
  String get stageWrite => 'Demander par écrit';

  @override
  String get stageSpaceKey => 'Espace';

  @override
  String get stageTalkHere => 'En parler';

  @override
  String get stageCode => 'Code';

  @override
  String get stageMap => 'Carte';

  @override
  String get stageNotes => 'Notes';

  @override
  String get stageConversation => 'Conversation';

  @override
  String stageNoCode(String assistant) {
    return 'Aucun fichier ouvert. Choisissez-en un sur la carte ou demandez à $assistant par où commencer.';
  }

  @override
  String get stageNext => 'Étape suivante';

  @override
  String get mapLegend => 'Chaque barre est un fichier, sa hauteur est le nombre de lignes.';

  @override
  String mapCount(int count) {
    final intl.NumberFormat countNumberFormat = intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString fichiers',
      one: '$countString fichier',
    );
    return '$_temp0';
  }

  @override
  String get standingChanged => 'modifiés';

  @override
  String get standingReviewed => 'revue faite';

  @override
  String get standingUnreviewed => 'sans revue';

  @override
  String standingGone(int count) {
    final intl.NumberFormat countNumberFormat = intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString supprimés',
      one: '$countString supprimé',
    );
    return '$_temp0';
  }

  @override
  String get approve => 'Approuver';

  @override
  String get approveExplained => 'J’ai relu ce fichier';

  @override
  String get approvalWithdraw => 'Retirer l’approbation';

  @override
  String get goBack => 'Précédent';

  @override
  String get goForward => 'Suivant';

  @override
  String get nextChange => 'Changement suivant';

  @override
  String get previousChange => 'Changement précédent';

  @override
  String get nextFile => 'Fichier suivant';

  @override
  String changeLines(int count) {
    final intl.NumberFormat countNumberFormat = intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString lignes modifiées',
      one: '$countString ligne modifiée',
    );
    return '$_temp0';
  }

  @override
  String get changeBefore => 'Avant';

  @override
  String get changeAdded => 'Nouvelle ligne';

  @override
  String get trialRunning => 'Test en cours';

  @override
  String get trialPassed => 'Test réussi';

  @override
  String get trialFailed => 'Échec du test';

  @override
  String get mapFolders => 'Dossiers';

  @override
  String get mapFiles => 'Fichiers';

  @override
  String get mapOthers => 'Autres';

  @override
  String get mapOwnFiles => 'ses propres fichiers';

  @override
  String get mapFileUnit => 'fichiers';

  @override
  String get mapLineUnit => 'lignes';

  @override
  String noteNone(String assistant) {
    return 'Aucune note pour l’instant. Dites « note ça » pendant que vous parlez et $assistant l’écrit. Dites « retiens ça » pour une règle durable.';
  }

  @override
  String get noteShow => 'Afficher dans le code';

  @override
  String get remove => 'Supprimer';

  @override
  String get noteConfirmRemove => 'Supprimer cette note ?';

  @override
  String get removeIsFinal => 'Cette action est irréversible.';

  @override
  String get noteNotWritten => 'Le nouveau code n’a pas été écrit dans le fichier';

  @override
  String memoryTitle(String assistant) {
    return 'Mémoire de $assistant';
  }

  @override
  String memoryConfirmRemove(String assistant) {
    return '$assistant doit-il oublier ceci ?';
  }

  @override
  String get noteCopyAll => 'Tout copier en Markdown';

  @override
  String get talkNone => 'Vous n’avez pas encore discuté.';

  @override
  String companionSpeaking(String assistant) {
    return '$assistant parle';
  }

  @override
  String get replyNotUnderstood => 'Je ne comprends pas';

  @override
  String get replyExample => 'Donnez un exemple';

  @override
  String get replyRepeat => 'Répétez';

  @override
  String companionThinking(String assistant) {
    return '$assistant réfléchit';
  }

  @override
  String companionNotInstalled(String program, String homepage) {
    return '$program n’est pas installé sur cet ordinateur. Installez-le depuis $homepage, puis réessayez.';
  }

  @override
  String companionNotSignedIn(String program) {
    return '$program n’est pas connecté. Connectez-vous dans Paramètres > IA.';
  }

  @override
  String companionPaidLogin(String program) {
    return '$program est connecté avec une clé API, cette conversation serait donc facturée à l’usage. Obelus ne l’a pas démarrée. Connectez-vous avec votre forfait dans Paramètres > IA.';
  }

  @override
  String companionLimitReached(String assistant, String time) {
    return 'La limite de votre forfait $assistant est atteinte. Obelus s’est arrêté pour éviter tout supplément. La limite se renouvelle à $time.';
  }

  @override
  String companionStopped(String assistant, String message) {
    return 'Impossible de joindre $assistant. Vous pouvez reposer votre question. $message';
  }

  @override
  String get settingVoice => 'Voix';

  @override
  String get voiceWoman => 'Féminine';

  @override
  String get voiceMan => 'Masculine';

  @override
  String voiceNumbered(String kind, int number) {
    return '$kind $number';
  }

  @override
  String get voiceComputer => 'Voix du système';

  @override
  String voiceSample(String assistant) {
    return 'Bonjour, je suis $assistant. Parcourons ce code ensemble.';
  }

  @override
  String get voiceModelLater => 'Voix du système pour l’instant';

  @override
  String get voiceProblemBlocked =>
      'Pas d’autorisation pour le microphone. Autorisez Obelus dans Confidentialité et sécurité > Microphone, dans les réglages système.';

  @override
  String get voiceProblemNoMicrophone => 'Aucun microphone trouvé. Branchez-en un et réessayez.';

  @override
  String get voiceProblemInterrupted =>
      'L’écoute a été interrompue. Appuyez de nouveau sur le microphone.';

  @override
  String get voiceProblemModel =>
      'Impossible de charger les modèles vocaux. Supprimez-les dans les paramètres et téléchargez-les à nouveau.';

  @override
  String get settingTitle => 'Paramètres';

  @override
  String get settingOpen => 'Paramètres…';

  @override
  String get settingFontSize => 'Taille de police';

  @override
  String get settingDarkTheme => 'Thème sombre';

  @override
  String get settingLightTheme => 'Thème clair';

  @override
  String get settingFileIcons => 'Icônes de fichiers';

  @override
  String get settingNoFileIcons => 'Aucune';

  @override
  String get settingFont => 'Police';

  @override
  String get settingLineHeight => 'Hauteur de ligne';

  @override
  String get settingLineHeightMore => 'Augmenter la hauteur de ligne';

  @override
  String get settingLineHeightLess => 'Réduire la hauteur de ligne';

  @override
  String get settingLigatures => 'Activer les ligatures';

  @override
  String get settingModelSonnet => 'Par défaut. Réponses rapides, idéal pour discuter.';

  @override
  String get settingModelOpus =>
      'Analyse la plus poussée. La première réponse prend un peu plus de temps.';

  @override
  String get settingModelHaiku => 'Le modèle le plus léger, pour les questions courtes.';

  @override
  String get settingAccount => 'Compte';

  @override
  String get settingAccountPaid => 'Clé API';

  @override
  String get settingAccountNone => 'Non connecté';

  @override
  String get settingAccountNote =>
      'Les conversations comptent dans la limite de votre forfait. Obelus n’utilise aucune clé API et s’arrête à la limite, rien n’est donc facturé en plus.';

  @override
  String get statusShow => 'Afficher Obelus';

  @override
  String statusTalk(String assistant) {
    return 'Parler avec $assistant';
  }

  @override
  String get statusSilence => 'Couper le microphone';

  @override
  String get statusQuit => 'Quitter Obelus';

  @override
  String get settingAppearance => 'Apparence';

  @override
  String get settingEditor => 'Éditeur';

  @override
  String get settingModel => 'Modèle';

  @override
  String get settingListening => 'Reconnaissance vocale';

  @override
  String get settingSpeaking => 'Synthèse vocale';

  @override
  String get settingDisk => 'Disque';

  @override
  String get settingSpeechModels => 'Modèles vocaux';

  @override
  String get settingSpeechLocal => 'Ils s’exécutent en local, aucun son ne quitte cette machine.';

  @override
  String get voicePlay => 'Écouter';

  @override
  String settingAssistantVoice(String assistant) {
    return 'Voix de $assistant';
  }

  @override
  String get settingAssistantPage => 'IA';

  @override
  String get settingAssistant => 'Assistant';

  @override
  String settingAssistantNote(String assistant, String maker) {
    return '$assistant lit les fichiers dont vous parlez, leur texte est donc envoyé à $maker. Vos approbations, vos notes et la carte restent en place quand vous changez.';
  }

  @override
  String get settingAccountChange => 'Changer de compte';

  @override
  String get settingSignIn => 'Se connecter';

  @override
  String get settingSignInWaiting =>
      'La page de connexion est ouverte dans votre navigateur. Connectez-vous et Obelus continuera tout seul.';

  @override
  String get settingSignInFailed => 'La connexion n’a pas abouti.';

  @override
  String settingAccountChangeNote(String action, String program) {
    return '« $action » ouvre la page de connexion dans votre navigateur. Connectez-vous avec le compte que vous voulez utiliser. $program dans le terminal passe aussi à ce compte.';
  }

  @override
  String get settingLookAgain => 'Vérifier à nouveau';

  @override
  String get reviewHistory => 'Historique des revues';

  @override
  String get reviewNow => 'État actuel';

  @override
  String get reviewFirst => 'première revue';

  @override
  String get reviewBackToNow => 'Revenir à l’état actuel';

  @override
  String reviewAt(String time) {
    return 'Revue du $time';
  }

  @override
  String get tellingBack => 'Phrase précédente';

  @override
  String get tellingForward => 'Phrase suivante';

  @override
  String get tellingPause => 'Pause';

  @override
  String get tellingGoOn => 'Reprendre';

  @override
  String get tellingGeneral => 'En général';

  @override
  String get tellingQuestion => 'Question';

  @override
  String tellingStep(int step, int count) {
    return 'Étape $step sur $count';
  }

  @override
  String tellingLeft(String time) {
    return 'Encore $time';
  }

  @override
  String tellingLeftAtLeast(String time) {
    return 'Encore $time au moins';
  }

  @override
  String get talkListen => 'Réécouter';

  @override
  String get mapView => 'Affichage';

  @override
  String get mapViewAutomatic => 'Automatique';

  @override
  String get mapViewWave => 'Onde';

  @override
  String get mapViewSquares => 'Carrés';

  @override
  String get mapViewNames => 'Liste';

  @override
  String get mapLegendSquares => 'Chaque carré est un fichier.';
}

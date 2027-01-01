// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'copy.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class CopyEs extends Copy {
  CopyEs([String locale = 'es']) : super(locale);

  @override
  String get appName => 'Obelus';

  @override
  String get cancel => 'Cancelar';

  @override
  String get close => 'Cerrar';

  @override
  String get placeWhole => 'Archivo completo';

  @override
  String placeLine(int line) {
    return 'Línea $line';
  }

  @override
  String placeLines(int first, int last) {
    return 'Líneas $first–$last';
  }

  @override
  String get projectMenu => 'Proyectos y configuración';

  @override
  String get projectOpen => 'Abrir proyecto…';

  @override
  String get projectOpenRecent => 'Abrir reciente';

  @override
  String get projectRemove => 'Quitar de la lista';

  @override
  String projectConfirmRemove(String name) {
    return '¿Quitar $name de la lista?';
  }

  @override
  String get projectConfirmRemoveText =>
      'La carpeta del proyecto y sus datos de revisión se conservan. Vuelva a abrir la carpeta para continuar donde lo dejó.';

  @override
  String get projectGone => 'Carpeta no encontrada';

  @override
  String get projectNone => 'Abrir una carpeta de proyecto';

  @override
  String get projectEmptyTitle => 'Abra una carpeta de proyecto';

  @override
  String get projectEmptyText => 'Elija una carpeta de proyecto de su equipo o suéltela aquí.';

  @override
  String get projectFailed =>
      'No se pudo abrir el proyecto. Puede que su carpeta se haya movido o eliminado.';

  @override
  String get projectGitMissing => 'No se encontró git';

  @override
  String get projectGitMissingText =>
      'Obelus obtiene la lista de archivos con git. Instálelo desde git-scm.com e inténtelo de nuevo.';

  @override
  String get projectNotOpened => 'No se pudo abrir el proyecto';

  @override
  String get projectNotOpenedText => 'Puede que su carpeta se haya movido o eliminado.';

  @override
  String get projectOpening => 'Abriendo el proyecto';

  @override
  String get projectDrop => 'Suelte la carpeta del proyecto para abrirla';

  @override
  String get settingLanguage => 'Idioma';

  @override
  String get settingTheme => 'Tema';

  @override
  String get settingThemeSystem => 'Sincronizar con el SO';

  @override
  String get fileRootFolder => 'Raíz';

  @override
  String fileLineCount(int count) {
    final intl.NumberFormat countNumberFormat = intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString líneas',
      one: '$countString línea',
    );
    return '$_temp0';
  }

  @override
  String get noteCodeApply => 'Aplicar';

  @override
  String get noteCodeUndo => 'Revertir';

  @override
  String get noteCodeChanged => 'Estas líneas han cambiado y el código nuevo ya no encaja.';

  @override
  String get noteCopied => 'Copiado';

  @override
  String get voiceTurnOff => 'Apagar el micrófono';

  @override
  String get voiceHush => 'Detener';

  @override
  String get voiceModelDownloadFailed => 'No se pudieron descargar los modelos de voz.';

  @override
  String get voiceModelRetry => 'Reintentar';

  @override
  String voiceModelProgress(String received, String total) {
    return 'Descargando los modelos de voz, $received de $total';
  }

  @override
  String get voiceModelQuestion => '¿Descargar los modelos de voz?';

  @override
  String voiceModelConsequence(String assistant, String size) {
    return '$assistant le entiende con Whisper y habla con Supertonic. Ambos se ejecutan localmente y ningún audio sale de este equipo. Ocupan $size de disco y cerca de 1 GB de RAM mientras habla.';
  }

  @override
  String get voiceModelDownload => 'Descargar';

  @override
  String get voiceModelRemoveQuestion => '¿Eliminar los modelos de voz?';

  @override
  String voiceModelRemoveConsequence(String size) {
    return 'Se liberarán $size de disco. Puede volver a descargarlos más tarde.';
  }

  @override
  String get menuFile => 'Archivo';

  @override
  String get menuEdit => 'Editar';

  @override
  String get menuView => 'Ver';

  @override
  String get menuWindow => 'Ventana';

  @override
  String get menuUndo => 'Deshacer';

  @override
  String get menuRedo => 'Rehacer';

  @override
  String get menuCut => 'Cortar';

  @override
  String get menuBack => 'Atrás';

  @override
  String get menuForward => 'Adelante';

  @override
  String get menuCopy => 'Copiar';

  @override
  String get menuPaste => 'Pegar';

  @override
  String get menuSelectAll => 'Seleccionar todo';

  @override
  String get menuLargerFont => 'Aumentar tamaño de fuente';

  @override
  String get menuSmallerFont => 'Reducir tamaño de fuente';

  @override
  String get menuResetFont => 'Restablecer tamaño de fuente';

  @override
  String get stageInvitation =>
      'Recorramos juntos este código. Pulse el micrófono y hable, escriba o haga clic en una carpeta del mapa.';

  @override
  String stageInvitationChanged(int count) {
    final intl.NumberFormat countNumberFormat = intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString archivos han cambiado y esperan',
      one: '$countString archivo ha cambiado y espera',
    );
    return '$_temp0 su aprobación. Pulse el micrófono y veámoslo juntos.';
  }

  @override
  String get stageAsk => 'Pregunte o escriba adónde quiere ir';

  @override
  String stageTalk(String assistant) {
    return 'Hablar con $assistant';
  }

  @override
  String get stageWrite => 'Preguntar por escrito';

  @override
  String get stageSpaceKey => 'Espacio';

  @override
  String get stageTalkHere => 'Hablar de esto';

  @override
  String get stageCode => 'Código';

  @override
  String get stageMap => 'Mapa';

  @override
  String get stageNotes => 'Notas';

  @override
  String get stageConversation => 'Conversación';

  @override
  String stageNoCode(String assistant) {
    return 'No hay ningún archivo abierto. Elija uno en el mapa o pregunte a $assistant por dónde empezar.';
  }

  @override
  String get stageNext => 'Siguiente paso';

  @override
  String get mapLegend => 'Cada barra es un archivo y su altura es el número de líneas.';

  @override
  String mapCount(int count) {
    final intl.NumberFormat countNumberFormat = intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString archivos',
      one: '$countString archivo',
    );
    return '$_temp0';
  }

  @override
  String get standingChanged => 'con cambios';

  @override
  String get standingReviewed => 'revisión hecha';

  @override
  String get standingUnreviewed => 'sin revisar';

  @override
  String standingGone(int count) {
    final intl.NumberFormat countNumberFormat = intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString eliminados',
      one: '$countString eliminado',
    );
    return '$_temp0';
  }

  @override
  String get approve => 'Aprobar';

  @override
  String get approveExplained => 'He revisado este archivo';

  @override
  String get approvalWithdraw => 'Retirar la aprobación';

  @override
  String get goBack => 'Atrás';

  @override
  String get goForward => 'Adelante';

  @override
  String get nextChange => 'Cambio siguiente';

  @override
  String get previousChange => 'Cambio anterior';

  @override
  String get nextFile => 'Siguiente archivo';

  @override
  String changeLines(int count) {
    final intl.NumberFormat countNumberFormat = intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString líneas cambiadas',
      one: '$countString línea cambiada',
    );
    return '$_temp0';
  }

  @override
  String get changeBefore => 'Antes';

  @override
  String get changeAdded => 'Línea nueva';

  @override
  String get trialRunning => 'Prueba en ejecución';

  @override
  String get trialPassed => 'Prueba superada';

  @override
  String get trialFailed => 'Prueba fallida';

  @override
  String get mapFolders => 'Carpetas';

  @override
  String get mapFiles => 'Archivos';

  @override
  String get mapOthers => 'Otros';

  @override
  String get mapOwnFiles => 'archivos propios';

  @override
  String get mapFileUnit => 'archivos';

  @override
  String get mapLineUnit => 'líneas';

  @override
  String noteNone(String assistant) {
    return 'Aún no hay notas. Diga «anota esto» mientras habla y $assistant lo escribirá. Diga «recuerda esto» para una regla permanente.';
  }

  @override
  String get noteShow => 'Mostrar en el código';

  @override
  String get remove => 'Eliminar';

  @override
  String get noteConfirmRemove => '¿Eliminar esta nota?';

  @override
  String get removeIsFinal => 'Esta acción no se puede deshacer.';

  @override
  String get noteNotWritten => 'El código nuevo no se escribió en el archivo';

  @override
  String memoryTitle(String assistant) {
    return 'Memoria de $assistant';
  }

  @override
  String memoryConfirmRemove(String assistant) {
    return '¿Quiere que $assistant olvide esto?';
  }

  @override
  String get noteCopyAll => 'Copiar todo como Markdown';

  @override
  String get talkNone => 'Todavía no han hablado.';

  @override
  String companionSpeaking(String assistant) {
    return '$assistant está hablando';
  }

  @override
  String get replyNotUnderstood => 'No lo entiendo';

  @override
  String get replyExample => 'Ponga un ejemplo';

  @override
  String get replyRepeat => 'Repítalo';

  @override
  String companionThinking(String assistant) {
    return '$assistant está pensando';
  }

  @override
  String companionNotInstalled(String program, String homepage) {
    return '$program no está instalado en este ordenador. Instálelo desde $homepage y vuelva a intentarlo.';
  }

  @override
  String companionNotSignedIn(String program) {
    return 'No ha iniciado sesión en $program. Inicie sesión en Configuración > IA.';
  }

  @override
  String companionPaidLogin(String program) {
    return '$program usa una clave de API, así que esta conversación se cobraría por uso. Obelus no la inició. Inicie sesión con su plan en Configuración > IA.';
  }

  @override
  String companionLimitReached(String assistant, String time) {
    return 'Ha alcanzado el límite de su plan de $assistant. Obelus se detuvo para que no se cobre nada adicional. El límite se renueva a las $time.';
  }

  @override
  String companionStopped(String assistant, String message) {
    return 'No se pudo contactar con $assistant. Puede volver a preguntar. $message';
  }

  @override
  String get settingVoice => 'Voz';

  @override
  String get voiceWoman => 'Femenina';

  @override
  String get voiceMan => 'Masculina';

  @override
  String voiceNumbered(String kind, int number) {
    return '$kind $number';
  }

  @override
  String get voiceComputer => 'Voz del sistema';

  @override
  String voiceSample(String assistant) {
    return 'Hola, soy $assistant. Recorramos juntos este código.';
  }

  @override
  String get voiceModelLater => 'Voz del sistema por ahora';

  @override
  String get voiceProblemBlocked =>
      'No hay permiso para el micrófono. Permita Obelus en Privacidad y seguridad > Micrófono, en la configuración del sistema.';

  @override
  String get voiceProblemNoMicrophone =>
      'No se encontró ningún micrófono. Conecte uno e inténtelo de nuevo.';

  @override
  String get voiceProblemInterrupted => 'La escucha se interrumpió. Vuelva a pulsar el micrófono.';

  @override
  String get voiceProblemModel =>
      'No se pudieron cargar los modelos de voz. Elimínelos en la configuración y descárguelos de nuevo.';

  @override
  String get settingTitle => 'Configuración';

  @override
  String get settingOpen => 'Configuración…';

  @override
  String get settingFontSize => 'Tamaño de fuente';

  @override
  String get settingDarkTheme => 'Tema oscuro';

  @override
  String get settingLightTheme => 'Tema claro';

  @override
  String get settingFileIcons => 'Iconos de archivo';

  @override
  String get settingNoFileIcons => 'Ninguno';

  @override
  String get settingFont => 'Fuente';

  @override
  String get settingLineHeight => 'Altura de línea';

  @override
  String get settingLineHeightMore => 'Aumentar altura de línea';

  @override
  String get settingLineHeightLess => 'Reducir altura de línea';

  @override
  String get settingLigatures => 'Habilitar ligaduras';

  @override
  String get settingModelSonnet => 'Predeterminado. Respuestas rápidas, ideal para conversar.';

  @override
  String get settingModelOpus =>
      'El análisis más profundo. La primera respuesta tarda un poco más.';

  @override
  String get settingModelHaiku => 'El modelo más ligero, para preguntas cortas.';

  @override
  String get settingAccount => 'Cuenta';

  @override
  String get settingAccountPaid => 'Clave de API';

  @override
  String get settingAccountNone => 'Sesión no iniciada';

  @override
  String get settingAccountNote =>
      'Las conversaciones cuentan para el límite de su plan. Obelus no usa ninguna clave de API y se detiene al llegar al límite, así que no se cobra nada adicional.';

  @override
  String get statusShow => 'Mostrar Obelus';

  @override
  String statusTalk(String assistant) {
    return 'Hablar con $assistant';
  }

  @override
  String get statusSilence => 'Apagar el micrófono';

  @override
  String get statusQuit => 'Salir de Obelus';

  @override
  String get settingAppearance => 'Apariencia';

  @override
  String get settingEditor => 'Editor';

  @override
  String get settingModel => 'Modelo';

  @override
  String get settingListening => 'Voz a texto';

  @override
  String get settingSpeaking => 'Texto a voz';

  @override
  String get settingDisk => 'Disco';

  @override
  String get settingSpeechModels => 'Modelos de voz';

  @override
  String get settingSpeechLocal => 'Se ejecutan localmente, ningún audio sale de este equipo.';

  @override
  String get voicePlay => 'Reproducir';

  @override
  String settingAssistantVoice(String assistant) {
    return 'Voz de $assistant';
  }

  @override
  String get settingAssistantPage => 'IA';

  @override
  String get settingAssistant => 'Asistente';

  @override
  String settingAssistantNote(String assistant, String maker) {
    return '$assistant lee los archivos de los que hablan, así que su texto se envía a $maker. Sus aprobaciones, notas y mapa se conservan al cambiar.';
  }

  @override
  String get settingAccountChange => 'Cambiar de cuenta';

  @override
  String get settingSignIn => 'Iniciar sesión';

  @override
  String get settingSignInWaiting =>
      'La página de inicio de sesión está abierta en su navegador. Inicie sesión allí y Obelus seguirá solo.';

  @override
  String get settingSignInFailed => 'No se completó el inicio de sesión.';

  @override
  String settingAccountChangeNote(String action, String program) {
    return '«$action» abre la página de inicio de sesión en su navegador. Inicie sesión allí con la cuenta que quiera usar. $program en la terminal también cambia a ella.';
  }

  @override
  String get settingLookAgain => 'Comprobar de nuevo';

  @override
  String get reviewHistory => 'Historial de revisiones';

  @override
  String get reviewNow => 'Como está ahora';

  @override
  String get reviewFirst => 'primera revisión';

  @override
  String get reviewBackToNow => 'Volver al estado actual';

  @override
  String reviewAt(String time) {
    return 'Revisión del $time';
  }

  @override
  String get tellingBack => 'Frase anterior';

  @override
  String get tellingForward => 'Frase siguiente';

  @override
  String get tellingPause => 'Pausar';

  @override
  String get tellingGoOn => 'Continuar';

  @override
  String get tellingGeneral => 'En general';

  @override
  String get tellingQuestion => 'Pregunta';

  @override
  String tellingStep(int step, int count) {
    return 'Paso $step de $count';
  }

  @override
  String tellingLeft(String time) {
    return 'Quedan $time';
  }

  @override
  String tellingLeftAtLeast(String time) {
    return 'Al menos $time más';
  }

  @override
  String get talkListen => 'Volver a escuchar';

  @override
  String get mapView => 'Vista';

  @override
  String get mapViewAutomatic => 'Automática';

  @override
  String get mapViewWave => 'Onda';

  @override
  String get mapViewSquares => 'Cuadros';

  @override
  String get mapViewNames => 'Lista';

  @override
  String get mapLegendSquares => 'Cada cuadro es un archivo.';
}

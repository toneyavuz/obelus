import '../language/language.dart';
import 'english-grammar.dart';
import 'grammar.dart';
import 'turkish-grammar.dart';

const grammars = {
  Language.english: englishGrammar,
  Language.turkish: turkishGrammar,
  Language.chinese: Grammar(
    locale: 'zh-CN',
    commands: {
      VoiceCommand.scrollDown: ['向下滚动', '往下翻', '下翻'],
      VoiceCommand.scrollUp: ['向上滚动', '往上翻', '上翻'],
      VoiceCommand.stopListening: ['停止聆听', '关掉麦克风', '别听了'],
      VoiceCommand.sayAgain: ['再说一遍', '重复一遍', '倒回去'],
      VoiceCommand.pause: ['等一下', '暂停', '等等'],
      VoiceCommand.resume: ['继续', '接着说'],
    },
  ),
  Language.hindi: Grammar(
    locale: 'hi-IN',
    commands: {
      VoiceCommand.scrollDown: ['नीचे स्क्रॉल करो', 'नीचे जाओ', 'और नीचे'],
      VoiceCommand.scrollUp: ['ऊपर स्क्रॉल करो', 'ऊपर जाओ', 'और ऊपर'],
      VoiceCommand.stopListening: ['सुनना बंद करो', 'माइक बंद करो', 'माइक्रोफ़ोन बंद करो'],
      VoiceCommand.sayAgain: ['फिर से बोलो', 'दोहराओ', 'पीछे जाओ'],
      VoiceCommand.pause: ['रुको', 'ठहरो', 'एक मिनट'],
      VoiceCommand.resume: ['जारी रखो', 'आगे बोलो'],
    },
  ),
  Language.spanish: Grammar(
    locale: 'es-ES',
    commands: {
      VoiceCommand.scrollDown: ['baja', 'desplaza hacia abajo', 'más abajo'],
      VoiceCommand.scrollUp: ['sube', 'desplaza hacia arriba', 'más arriba'],
      VoiceCommand.stopListening: ['deja de escuchar', 'apaga el micrófono', 'apaga el micro'],
      VoiceCommand.sayAgain: ['otra vez', 'repite', 'repítelo'],
      VoiceCommand.pause: ['espera', 'pausa', 'un segundo'],
      VoiceCommand.resume: ['continúa', 'sigue'],
    },
  ),
  Language.arabic: Grammar(
    locale: 'ar-001',
    commands: {
      VoiceCommand.scrollDown: ['مرر للأسفل', 'انزل', 'انزل لتحت'],
      VoiceCommand.scrollUp: ['مرر للأعلى', 'اصعد', 'اطلع لفوق'],
      VoiceCommand.stopListening: ['توقف عن الاستماع', 'أوقف الميكروفون', 'أغلق الميكروفون'],
      VoiceCommand.sayAgain: ['أعد', 'كرر', 'مرة أخرى'],
      VoiceCommand.pause: ['انتظر', 'توقف', 'لحظة'],
      VoiceCommand.resume: ['تابع', 'أكمل'],
    },
  ),
  Language.french: Grammar(
    locale: 'fr-FR',
    commands: {
      VoiceCommand.scrollDown: ['descends', 'fais défiler vers le bas', 'plus bas'],
      VoiceCommand.scrollUp: ['remonte', 'fais défiler vers le haut', 'plus haut'],
      VoiceCommand.stopListening: ['arrête d’écouter', 'coupe le micro', 'coupe le microphone'],
      VoiceCommand.sayAgain: ['répète', 'encore une fois', 'redis-le'],
      VoiceCommand.pause: ['attends', 'pause', 'une seconde'],
      VoiceCommand.resume: ['continue', 'reprends'],
    },
  ),
  Language.bengali: Grammar(
    locale: 'bn-IN',
    commands: {
      VoiceCommand.scrollDown: ['নিচে স্ক্রল করো', 'নিচে যাও', 'আরেকটু নিচে'],
      VoiceCommand.scrollUp: ['উপরে স্ক্রল করো', 'উপরে যাও', 'আরেকটু উপরে'],
      VoiceCommand.stopListening: ['শোনা বন্ধ করো', 'মাইক বন্ধ করো', 'মাইক্রোফোন বন্ধ করো'],
      VoiceCommand.sayAgain: ['আবার বলো', 'আরেকবার বলো', 'পিছনে যাও'],
      VoiceCommand.pause: ['থামো', 'দাঁড়াও', 'এক মিনিট'],
      VoiceCommand.resume: ['চালিয়ে যাও', 'বলতে থাকো'],
    },
  ),
  Language.portuguese: Grammar(
    locale: 'pt-BR',
    commands: {
      VoiceCommand.scrollDown: ['desce', 'rola para baixo', 'mais para baixo'],
      VoiceCommand.scrollUp: ['sobe', 'rola para cima', 'mais para cima'],
      VoiceCommand.stopListening: ['para de ouvir', 'desliga o microfone', 'desliga o mic'],
      VoiceCommand.sayAgain: ['de novo', 'repete', 'repita'],
      VoiceCommand.pause: ['espera', 'pausa', 'um segundo'],
      VoiceCommand.resume: ['continua', 'continue'],
    },
  ),
  Language.russian: Grammar(
    locale: 'ru-RU',
    commands: {
      VoiceCommand.scrollDown: ['прокрути вниз', 'листай вниз', 'ниже'],
      VoiceCommand.scrollUp: ['прокрути вверх', 'листай вверх', 'выше'],
      VoiceCommand.stopListening: ['перестань слушать', 'выключи микрофон', 'хватит слушать'],
      VoiceCommand.sayAgain: ['повтори', 'ещё раз', 'скажи ещё раз'],
      VoiceCommand.pause: ['подожди', 'пауза', 'секунду'],
      VoiceCommand.resume: ['продолжай', 'дальше'],
    },
  ),
  Language.indonesian: Grammar(
    locale: 'id-ID',
    commands: {
      VoiceCommand.scrollDown: ['gulir ke bawah', 'scroll ke bawah', 'turun'],
      VoiceCommand.scrollUp: ['gulir ke atas', 'scroll ke atas', 'naik'],
      VoiceCommand.stopListening: ['berhenti mendengarkan', 'matikan mikrofon', 'matikan mik'],
      VoiceCommand.sayAgain: ['ulangi', 'sekali lagi', 'ulang'],
      VoiceCommand.pause: ['tunggu', 'jeda', 'sebentar'],
      VoiceCommand.resume: ['lanjut', 'lanjutkan'],
    },
  ),
};

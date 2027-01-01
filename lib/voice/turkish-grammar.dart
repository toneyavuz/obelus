import 'grammar.dart';
import 'turkish-amount.dart';

const turkishGrammar = Grammar(
  locale: 'tr-TR',
  commands: {
    VoiceCommand.scrollDown: ['aşağı', 'aşağı in', 'aşağı kaydır'],
    VoiceCommand.scrollUp: ['yukarı', 'yukarı çık', 'yukarı kaydır'],
    VoiceCommand.stopListening: ['mikrofonu kapat', 'microfonu kapat', 'dinlemeyi bırak'],
    VoiceCommand.sayAgain: ['tekrar', 'tekrar et', 'tekrar söyle', 'bir daha söyle', 'geri al'],
    VoiceCommand.pause: ['dur', 'bekle', 'duraklat', 'bir saniye'],
    VoiceCommand.resume: ['devam', 'devam et'],
  },
  speakAmounts: speakTurkishAmounts,
);

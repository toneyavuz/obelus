import 'english-amount.dart';
import 'grammar.dart';

const englishGrammar = Grammar(
  locale: 'en-US',
  commands: {
    VoiceCommand.scrollDown: ['down', 'scroll down', 'go down'],
    VoiceCommand.scrollUp: ['up', 'scroll up', 'go up'],
    VoiceCommand.stopListening: ['stop listening', 'microphone off', 'turn off the microphone'],
    VoiceCommand.sayAgain: ['again', 'say again', 'say that again', 'repeat', 'go back'],
    VoiceCommand.pause: ['wait', 'pause', 'hold on', 'one second'],
    VoiceCommand.resume: ['go on', 'continue'],
  },
  speakAmounts: speakEnglishAmounts,
);

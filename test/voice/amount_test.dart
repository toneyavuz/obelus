import 'package:flutter_test/flutter_test.dart';
import 'package:obelus/voice/english-amount.dart';
import 'package:obelus/voice/turkish-amount.dart';

const turkish = {
  '42.000 liralık bilezik': 'kırk iki bin liralık bilezik',
  '1.500 işçilik, 500 iskonto': 'bin beş yüz işçilik, beş yüz iskonto',
  '61.500 TL nakit': 'altmış bir bin beş yüz lira nakit',
  "43.000 TL'yi ödüyor": 'kırk üç bin lirayı ödüyor',
  '90,30 TL': 'doksan lira otuz kuruş',
  '90,00 TL': 'doksan lira',
  'Toplam 0,05 eksik': 'Toplam sıfır virgül sıfır beş eksik',
  '45.1 dönüyor': 'kırk beş nokta bir dönüyor',
  '90.30000000000001 çıkıyor': 'doksan nokta otuz küsur çıkıyor',
  '%20 KDV': 'yüzde yirmi KDV',
  '2. kasa bekler': 'ikinci kasa bekler',
  '146. satır': 'yüz kırk altıncı satır',
  'Toplam 5. Sonra': 'Toplam beş. Sonra',
  "saat 18.45'te kapanıyor": 'saat on sekiz kırk beşte kapanıyor',
  'saat 09:05': 'saat dokuz sıfır beş',
  '25.12.2026 günü': 'yirmi beş aralık iki bin yirmi altı günü',
  '2026-12-25': 'yirmi beş aralık iki bin yirmi altı',
  '25 Aralık 2026': 'yirmi beş Aralık iki bin yirmi altı',
  'sürüm 1.2.3': 'sürüm bir nokta iki nokta üç',
  'SHA256 ve v2': 'SHA iki yüz elli altı ve v iki',
  '42000 + 1500 = 43500': 'kırk iki bin artı bin beş yüz eşittir kırk üç bin beş yüz',
  'sonuç -5': 'sonuç eksi beş',
  '3-5 dosya': 'üç-beş dosya',
  '1.000.000 kayıt': 'bir milyon kayıt',
  '0 satır': 'sıfır satır',
  'Ayşe geliyor.': 'Ayşe geliyor.',
};

const english = {
  'She pays 42,000 lira': 'She pays forty-two thousand lira',
  r'$43,500 in cash': 'forty-three thousand five hundred dollars in cash',
  r'$5.20 back': 'five dollars twenty back',
  r'$1 left': 'one dollar left',
  'comes out as 90.30': 'comes out as ninety point three zero',
  '90.30000000000001 instead': 'ninety point three zero something instead',
  'tax is 18%.': 'tax is eighteen percent.',
  'the 2nd stop and the 12th': 'the second stop and the twelfth',
  'the 21st line': 'the twenty-first line',
  'the 40th': 'the fortieth',
  'at 18:45': 'at eighteen forty-five',
  'at 9:00': "at nine o'clock",
  'on 2026-12-25': 'on December twenty-fifth, two thousand twenty-six',
  'line 146': 'line one hundred forty-six',
  'version 1.13.8': 'version one point thirteen point eight',
};

void main() {
  for (final MapEntry(key: written, value: spoken) in turkish.entries) {
    test('reads "$written" in Turkish', () => expect(speakTurkishAmounts(written), spoken));
  }

  for (final MapEntry(key: written, value: spoken) in english.entries) {
    test('reads "$written" in English', () => expect(speakEnglishAmounts(written), spoken));
  }
}

import 'package:flutter_test/flutter_test.dart';
import 'package:obelus/companion/sentence-reader.dart';
import 'package:obelus/companion/spoken-form.dart';

void main() {
  test('gives a sentence as soon as it is complete, however the text arrives', () {
    final reader = SentenceReader();
    expect(reader.add('Kapanış bur'), isEmpty);
    expect(reader.add('ada başlıyor. Tarih elle'), ['Kapanış burada başlıyor.']);
    expect(reader.add(' yazılmış, ne dersin? '), ['Tarih elle yazılmış, ne dersin?']);
    expect(reader.finish(), isNull);
  });

  test('does not stop at a line number or inside a file name', () {
    final reader = SentenceReader();
    expect(reader.add('sale.service.ts içinde 12. satıra bak. Sonra'), [
      'sale.service.ts içinde 12. satıra bak.',
    ]);
    expect(reader.finish(), 'Sonra');
  });

  test('knows how a sentence ends in other scripts', () {
    List<String> read(String text) => SentenceReader().add('$text ');
    expect(read('文件变了。三个测试通过！可以吗？'), ['文件变了。', '三个测试通过！', '可以吗？']);
    expect(read('फ़ाइल बदल गई है। क्या ठीक है?'), ['फ़ाइल बदल गई है।', 'क्या ठीक है?']);
    expect(read('تغير الملف. هل توافق؟ نعم.'), ['تغير الملف.', 'هل توافق؟', 'نعم.']);
  });

  test('ends a sentence at a number only when a new one begins', () {
    final reader = SentenceReader();
    expect(reader.add('Toplam 135,40. '), isEmpty);
    expect(reader.add('Program dosyayı açıyor. 2. '), [
      'Toplam 135,40.',
      'Program dosyayı açıyor.',
    ]);
    expect(reader.add('durakta bekliyor.'), isEmpty);
    expect(reader.finish(), '2. durakta bekliyor.');
  });

  test('makes two sentences where Claude wrote a semicolon', () {
    expect(withoutSemicolons('İstek geliyor; internet koparsa yeniden gelir.', 'tr-TR'), [
      'İstek geliyor.',
      'İnternet koparsa yeniden gelir.',
    ]);
    expect(withoutSemicolons('Sorun yok; sale.service bakıyor; commit() yazıyor.', 'tr-TR'), [
      'Sorun yok.',
      'sale.service bakıyor.',
      'commit() yazıyor.',
    ]);
    expect(withoutSemicolons("It is fine; it's only read.", 'en-US'), [
      'It is fine.',
      "It's only read.",
    ]);
    expect(withoutSemicolons('Tek cümle.', 'tr-TR'), ['Tek cümle.']);
  });

  test('says names of the code in words', () {
    expect(
      spokenForm('`markClosed()` ile sale_total ve apps/user'),
      'mark Closed ile sale total ve apps user',
    );
    expect(spokenForm("Şimdi `sale.service`'e geçelim."), "Şimdi sale.service'e geçelim.");
  });
}

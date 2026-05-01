import 'dart:io';
import 'dart:typed_data';

import 'package:ogg_caf_converter/ogg_caf_converter.dart';
import 'package:test/test.dart';

const List<int> _oggMagic = <int>[0x4F, 0x67, 0x67, 0x53];

void main() {
  group('cportal regression — CAF→OGG conversion', () {
    final OggCafConverter converter = OggCafConverter();

    test('voice_ios_short.caf converts to valid OGG', () async {
      final Uint8List ogg = await converter.convertCafToOggInMemory(
        input: 'test/fixtures/cportal/voice_ios_short.caf',
      );

      expect(ogg.length, greaterThan(4));
      expect(ogg.sublist(0, 4), equals(_oggMagic));
    });

    test('voice_ios_long.caf converts to valid OGG', () async {
      final Uint8List ogg = await converter.convertCafToOggInMemory(
        input: 'test/fixtures/cportal/voice_ios_long.caf',
      );

      expect(ogg.length, greaterThan(4));
      expect(ogg.sublist(0, 4), equals(_oggMagic));
    });

    test('truncated CAF (50% of bytes) throws', () async {
      final Uint8List fullBytes =
          await File('test/fixtures/cportal/voice_ios_short.caf').readAsBytes();
      final Uint8List truncated =
          Uint8List.fromList(fullBytes.sublist(0, fullBytes.length ~/ 2));

      final Directory tempDir =
          await Directory.systemTemp.createTemp('cportal-regression-');
      final String truncatedPath = '${tempDir.path}/truncated.caf';
      try {
        await File(truncatedPath).writeAsBytes(truncated);

        expect(
          () => converter.convertCafToOggInMemory(input: truncatedPath),
          throwsA(isA<Exception>()),
        );
      } finally {
        await tempDir.delete(recursive: true);
      }
    });
  });
}

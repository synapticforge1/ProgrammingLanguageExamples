// Rosetta Code: Morse code - https://rosettacode.org/wiki/Morse_code
// Transliterated from main_py.py (Rosetta Code has no Dart solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import 'dart:io';
import 'dart:typed_data';

const eMs = 50; // element time in ms
const freq = 1280; // tone frequency in Hz
const sampleRate = 44100;

const ascii = '!"\$\'()+,-./0123456789:;=?@ABCDEFGHIJKLMNOPQRSTUVWXYZ[]_';
const codes = [
  '---.', '.-..-.', '...-..-', '.----.', '-.--.', '-.--.-', '.-.-.', '--..--', '-....-', '.-.-.-', '-..-.',
  '-----', '.----', '..---', '...--', '....-', '.....', '-....', '--...', '---..', '----.',
  '---...', '-.-.-.', '-...-', '..--..', '.--.-.',
  '.-', '-...', '-.-.', '-..', '.', '..-.', '--.', '....', '..', '.---', '-.-', '.-..', '--',
  '-.', '---', '.--.', '--.-', '.-.', '...', '-', '..-', '...-', '.--', '-..-', '-.--', '--..',
  '-.--.', '-.--.-', '..--.-',
];

// Integer-only samples (a triangle wave) so every language writes the same bytes.
List<int> generateSegment(int frequency, int durationMs) {
  final count = sampleRate * durationMs ~/ 1000;
  final note = List<int>.filled(count, 0);
  if (frequency != 0) {
    for (var i = 0; i < count; i++) {
      final p = i * frequency % sampleRate;
      note[i] = 2 * (p < 11025 ? p : p < 33075 ? 22050 - p : p - sampleRate);
    }
  }
  return note;
}

void main() {
  const message = 'The red fox chased the black sheep.';
  final audio = <int>[];
  final shown = StringBuffer();
  print('Message: $message');
  for (final word in message.trim().toUpperCase().split(' ')) {
    for (final ch in word.split('')) {
      final x = ascii.indexOf(ch);
      final code = x < 0 ? '?' : codes[x];
      shown.write('$code ');
      for (final element in code.split('')) {
        audio.addAll(generateSegment(freq, element == '-' ? 3 * eMs : eMs));
        audio.addAll(generateSegment(0, eMs)); // gap inside a letter (1E)
      }
      audio.addAll(generateSegment(0, 2 * eMs)); // gap between letters (3E in all)
    }
    audio.addAll(generateSegment(0, 4 * eMs)); // gap between words (7E in all)
    shown.write('   ');
  }
  print(shown);

  // RIFF/WAVE, PCM, 16-bit mono
  final data = audio.length * 2;
  final wav = Uint8List(44 + data);
  final b = ByteData.sublistView(wav);
  wav.setAll(0, 'RIFF'.codeUnits);
  b.setUint32(4, 36 + data, Endian.little);
  wav.setAll(8, 'WAVEfmt '.codeUnits);
  b.setUint32(16, 16, Endian.little);
  b.setUint16(20, 1, Endian.little);
  b.setUint16(22, 1, Endian.little);
  b.setUint32(24, sampleRate, Endian.little);
  b.setUint32(28, sampleRate * 2, Endian.little);
  b.setUint16(32, 2, Endian.little);
  b.setUint16(34, 16, Endian.little);
  wav.setAll(36, 'data'.codeUnits);
  b.setUint32(40, data, Endian.little);
  for (var i = 0; i < audio.length; i++) {
    b.setInt16(44 + 2 * i, audio[i], Endian.little);
  }
  var sum = 0;
  for (final x in wav) {
    sum += x;
  }
  File('morse.wav').writeAsBytesSync(wav);
  print('Wrote morse.wav: ${wav.length} bytes, checksum $sum');
}

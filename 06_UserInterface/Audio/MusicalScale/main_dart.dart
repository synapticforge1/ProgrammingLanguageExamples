// Rosetta Code: Musical scale - https://rosettacode.org/wiki/Musical_scale
// Transliterated from main_py.py (Rosetta Code has no Dart solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

void main() {
  const fs = 44100;
  const noteSamples = 22050; // 500 ms
  const fadeLen = 2205; // 50 ms
  const names = ['C4', 'D4', 'E4', 'F4', 'G4', 'A4', 'B4', 'C5'];
  const semitones = [0, 2, 4, 5, 7, 9, 11, 12];

  final pcm = Int16List(names.length * noteSamples);
  for (var k = 0; k < names.length; k++) {
    final freq = 440.0 * pow(2.0, (semitones[k] - 9) / 12.0);
    print('${names[k]} ${freq.toStringAsFixed(2)}');
    for (var i = 0; i < noteSamples; i++) {
      var s = sin(freq * (i / fs) * 2 * pi);
      if (i >= noteSamples - fadeLen) s *= 1.0 - (i - (noteSamples - fadeLen)) / (fadeLen - 1);
      pcm[k * noteSamples + i] = (s * 32767).truncate();
    }
  }
  final dataLen = pcm.length * 2;

  final dir = Platform.environment['EXAMPLE_BUILD_DIR'];
  if (dir != null && dir.isNotEmpty) {
    final h = ByteData(44);
    void tag(int at, String t) { for (var i = 0; i < 4; i++) { h.setUint8(at + i, t.codeUnitAt(i)); } }
    tag(0, 'RIFF'); h.setUint32(4, 36 + dataLen, Endian.little);
    tag(8, 'WAVE'); tag(12, 'fmt '); h.setUint32(16, 16, Endian.little);
    h.setUint16(20, 1, Endian.little); h.setUint16(22, 1, Endian.little); // PCM, mono
    h.setUint32(24, fs, Endian.little); h.setUint32(28, fs * 2, Endian.little);
    h.setUint16(32, 2, Endian.little); h.setUint16(34, 16, Endian.little);
    tag(36, 'data'); h.setUint32(40, dataLen, Endian.little);
    final bytes = BytesBuilder();
    bytes.add(h.buffer.asUint8List());
    bytes.add(pcm.buffer.asUint8List()); // little-endian host
    File('$dir/scale.wav').writeAsBytesSync(bytes.takeBytes());
  }
  print('Samples: ${pcm.length}');
  print('WAV bytes: ${44 + dataLen}');
}

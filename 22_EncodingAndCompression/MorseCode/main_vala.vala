// Rosetta Code: Morse code - https://rosettacode.org/wiki/Morse_code
// Transliterated from main_py.py (Rosetta Code has no Vala solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
const int E_MS = 50;    // element time in ms
const int FREQ = 1280;  // tone frequency in Hz
const int RATE = 44100;

const string ASCII = "!\"$'()+,-./0123456789:;=?@ABCDEFGHIJKLMNOPQRSTUVWXYZ[]_";
const string[] CODES = {
  "---.", ".-..-.", "...-..-", ".----.", "-.--.", "-.--.-", ".-.-.", "--..--", "-....-", ".-.-.-", "-..-.",
  "-----", ".----", "..---", "...--", "....-", ".....", "-....", "--...", "---..", "----.",
  "---...", "-.-.-.", "-...-", "..--..", ".--.-.",
  ".-", "-...", "-.-.", "-..", ".", "..-.", "--.", "....", "..", ".---", "-.-", ".-..", "--",
  "-.", "---", ".--.", "--.-", ".-.", "...", "-", "..-", "...-", ".--", "-..-", "-.--", "--..",
  "-.--.", "-.--.-", "..--.-"
};

// Integer-only samples (a triangle wave) so every language writes the same bytes.
void generate_segment(Array<int16> audio, int frequency, int duration_ms) {
  int count = RATE * duration_ms / 1000;
  for (int i = 0; i < count; i++) {
    int s = 0;
    if (frequency != 0) {
      int p = i * frequency % RATE;
      s = 2 * (p < 11025 ? p : p < 33075 ? 22050 - p : p - RATE);
    }
    int16 v = (int16) s;
    audio.append_val(v);
  }
}

void put(ByteArray wav, uint32 v, int bytes) {
  for (int i = 0; i < bytes; i++) {
    uint8 b = (uint8) ((v >> (8 * i)) & 255);
    wav.append({b});
  }
}

void main() {
  string message = "The red fox chased the black sheep.";
  print("Message: %s\n", message);
  var audio = new Array<int16>();
  var shown = new StringBuilder();
  foreach (unowned string word in message.strip().up().split(" ")) {
    for (int k = 0; k < word.length; k++) {
      int x = ASCII.index_of_char(word[k]);
      string code = x < 0 ? "?" : CODES[x];
      shown.append(code).append(" ");
      for (int j = 0; j < code.length; j++) {
        generate_segment(audio, FREQ, code[j] == '-' ? 3 * E_MS : E_MS);
        generate_segment(audio, 0, E_MS);      // gap inside a letter (1E)
      }
      generate_segment(audio, 0, 2 * E_MS);    // gap between letters (3E in all)
    }
    generate_segment(audio, 0, 4 * E_MS);      // gap between words (7E in all)
    shown.append("   ");
  }
  print("%s\n", shown.str);

  // RIFF/WAVE, PCM, 16-bit mono
  uint32 data = audio.length * 2;
  var wav = new ByteArray();
  wav.append("RIFF".data);
  put(wav, 36 + data, 4);
  wav.append("WAVEfmt ".data);
  put(wav, 16, 4); put(wav, 1, 2); put(wav, 1, 2); put(wav, RATE, 4); put(wav, RATE * 2, 4); put(wav, 2, 2); put(wav, 16, 2);
  wav.append("data".data);
  put(wav, data, 4);
  for (int i = 0; i < audio.length; i++) put(wav, (uint32) (uint16) audio.index(i), 2);
  uint32 sum = 0;
  for (int i = 0; i < wav.len; i++) sum += wav.data[i];
  try {
    FileUtils.set_data("morse.wav", wav.data);
  } catch (FileError e) {
    stderr.printf("%s\n", e.message);
    Process.exit(1);
  }
  print("Wrote morse.wav: %u bytes, checksum %u\n", wav.len, sum);
}

// Rosetta Code: Morse code - https://rosettacode.org/wiki/Morse_code
// Transliterated from main_c.c (Rosetta Code has no C3 solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import std::io;

const int E_MS = 50;    // element time in ms
const int FREQ = 1280;  // tone frequency in Hz
const int RATE = 44100;

const String ASCII = "!\"$'()+,-./0123456789:;=?@ABCDEFGHIJKLMNOPQRSTUVWXYZ[]_";
const String[*] ITU = {
	"---.", ".-..-.", "...-..-", ".----.", "-.--.", "-.--.-", ".-.-.", "--..--", "-....-", ".-.-.-", "-..-.",
	"-----", ".----", "..---", "...--", "....-", ".....", "-....", "--...", "---..", "----.",
	"---...", "-.-.-.", "-...-", "..--..", ".--.-.",
	".-", "-...", "-.-.", "-..", ".", "..-.", "--.", "....", "..", ".---", "-.-", ".-..", "--",
	"-.", "---", ".--.", "--.-", ".-.", "...", "-", "..-", "...-", ".--", "-..-", "-.--", "--..",
	"-.--.", "-.--.-", "..--.-"
};

short[700000] audio;
usz n_audio = 0;
char[44 + 1400000] wav;
usz pos = 0;

// Integer-only samples (a triangle wave) so every language writes the same bytes.
fn void segment(int freq, int duration_ms)
{
	int count = RATE * duration_ms / 1000;
	for (int i = 0; i < count; i++)
	{
		int s = 0;
		if (freq != 0)
		{
			int p = i * freq % RATE;
			s = 2 * (p < 11025 ? p : p < 33075 ? 22050 - p : p - RATE);
		}
		audio[n_audio] = (short)s;
		n_audio++;
	}
}

fn void put(uint v, int bytes)
{
	for (int i = 0; i < bytes; i++)
	{
		wav[pos] = (char)((v >> (8 * i)) & 255);
		pos++;
	}
}

fn void put_str(String s)
{
	foreach (c : s)
	{
		wav[pos] = c;
		pos++;
	}
}

fn int main()
{
	String message = "The red fox chased the black sheep.";
	io::printfn("Message: %s", message);
	for (usz i = 0; i <= message.len; i++)
	{
		char c = i < message.len ? message[i] : ' ';
		if (c >= 'a' && c <= 'z') c -= 32;
		if (c == ' ')
		{
			segment(0, 4 * E_MS);          // gap between words (7E in all)
			io::print("   ");
			continue;
		}
		String code = "?";
		foreach (k, a : ASCII)
		{
			if (a == c) code = ITU[k];
		}
		io::printf("%s ", code);
		foreach (m : code)
		{
			segment(FREQ, m == '-' ? 3 * E_MS : E_MS);
			segment(0, E_MS);              // gap inside a letter (1E)
		}
		segment(0, 2 * E_MS);              // gap between letters (3E in all)
	}
	io::printn();

	// RIFF/WAVE, PCM, 16-bit mono
	uint data = (uint)(n_audio * 2);
	put_str("RIFF");
	put(36 + data, 4);
	put_str("WAVEfmt ");
	put(16, 4); put(1, 2); put(1, 2); put(RATE, 4); put(RATE * 2, 4); put(2, 2); put(16, 2);
	put_str("data");
	put(data, 4);
	for (usz i = 0; i < n_audio; i++) put((uint)(ushort)audio[i], 2);
	uint sum = 0;
	for (usz i = 0; i < pos; i++) sum += wav[i];
	File f = file::open("morse.wav", "wb")!!;
	defer (void)f.close();
	f.write(wav[:pos])!!;
	io::printfn("Wrote morse.wav: %d bytes, checksum %d", pos, sum);
	return 0;
}

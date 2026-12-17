// Rosetta Code: Musical scale - https://rosettacode.org/wiki/Musical_scale
// Transliterated from main_py.py (Rosetta Code has no C3 solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import std::io;
import std::math;
import std::os::env;
import std::io::file;

const int FS = 44100;
const int NOTE_SAMPLES = 22050; // 500 ms
const int FADE_LEN = 2205; // 50 ms
const int NOTES = 8;

fn void put16(char[] b, usz at, uint v)
{
	b[at] = (char)(v & 255);
	b[at + 1] = (char)((v >> 8) & 255);
}

fn void put32(char[] b, usz at, uint v)
{
	put16(b, at, v & 65535);
	put16(b, at + 2, (v >> 16) & 65535);
}

fn void put_tag(char[] b, usz at, String t)
{
	for (usz i = 0; i < 4; i++) b[at + i] = t[i];
}

fn void main()
{
	String[8] names = { "C4", "D4", "E4", "F4", "G4", "A4", "B4", "C5" };
	int[8] semitones = { 0, 2, 4, 5, 7, 9, 11, 12 };
	uint data_len = (uint)(NOTES * NOTE_SAMPLES * 2);
	char[] wav = mem::new_array(char, (usz)(44 + data_len));
	defer free(wav);

	put_tag(wav, 0, "RIFF"); put32(wav, 4, 36 + data_len);
	put_tag(wav, 8, "WAVE"); put_tag(wav, 12, "fmt "); put32(wav, 16, 16);
	put16(wav, 20, 1); put16(wav, 22, 1); // PCM, mono
	put32(wav, 24, FS); put32(wav, 28, FS * 2);
	put16(wav, 32, 2); put16(wav, 34, 16);
	put_tag(wav, 36, "data"); put32(wav, 40, data_len);

	for (int k = 0; k < NOTES; k++)
	{
		double freq = 440.0 * math::pow(2.0, (double)(semitones[k] - 9) / 12.0);
		io::printfn("%s %.2f", names[k], freq);
		for (int i = 0; i < NOTE_SAMPLES; i++)
		{
			double s = math::sin(freq * ((double)i / FS) * 2 * math::PI);
			if (i >= NOTE_SAMPLES - FADE_LEN) s *= 1.0 - (double)(i - (NOTE_SAMPLES - FADE_LEN)) / (FADE_LEN - 1);
			short v = (short)(s * 32767);
			put16(wav, 44 + (usz)(k * NOTE_SAMPLES + i) * 2, (uint)(ushort)v);
		}
	}

	if (try dir = env::tget_var("EXAMPLE_BUILD_DIR"))
	{
		if (dir.len > 0)
		{
			String path = dir.tconcat("/scale.wav");
			(void)file::save(path, wav);
		}
	}
	io::printfn("Samples: %d", NOTES * NOTE_SAMPLES);
	io::printfn("WAV bytes: %d", wav.len);
}

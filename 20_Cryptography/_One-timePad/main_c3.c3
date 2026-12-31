// Rosetta Code: One-time pad - https://rosettacode.org/wiki/One-time_pad
// Transliterated from main_c.c (Rosetta Code has no C3 solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import std::io;
import std::io::file;

const String PAD = "rsc/pad.1tp";          // the task's Wikipedia example pad (never changed)
const String COPY = "otp_demo.1tp";    // temporary working copy, deleted at the end
const String MESSAGE = "SEND MORE MONEY TO THE OLD MILL AT NOON";

// Keep only the letters A-Z (whitespace and the '-' used mark are ignored).
fn String letters(String s)
{
	DString sb;
	sb.tinit();
	foreach (c : s)
	{
		if (c >= 'a' && c <= 'z') c -= 32;
		if (c >= 'A' && c <= 'Z') sb.append_char(c);
	}
	return sb.str_view();
}

// Vigenere-style letter addition: sign +1 encrypts, -1 decrypts.
fn String shift(String text, String key, int sign)
{
	DString sb;
	sb.tinit();
	foreach (i, c : text)
	{
		int v = (((int)c - 65 + sign * ((int)key[i] - 65)) % 26 + 26) % 26;
		sb.append_char((char)(v + 65));
	}
	return sb.str_view();
}

fn String[] read_lines(String name)
{
	String text = (String)file::load_temp(name)!!;
	String[] parts = text.tsplit("\n");
	return parts[:parts.len - 1]; // drop the text after the final newline
}

fn void write_lines(String name, String[] lines)
{
	DString sb;
	sb.tinit();
	foreach (l : lines)
	{
		sb.append(l);
		sb.append_char('\n');
	}
	file::save(name, sb.str_view())!!;
}

fn void main()
{
	file::save(COPY, file::load_temp(PAD)!!)!!;
	String[] lines = read_lines(COPY);
	// work on writable copies of the lines so the used mark can be set
	String[] mine = mem::talloc_array(String, lines.len);
	int used = 0;
	foreach (i, l : lines)
	{
		mine[i] = l.tconcat("");
		if (l.len > 0 && l[0] == '-') used++;
	}
	io::printfn("Pad copy %s: %d lines, %d used", COPY, mine.len, used);

	String plain = letters(MESSAGE);
	io::printfn("Message    : %s", MESSAGE);
	io::printfn("Plaintext  : %s", plain);

	// Use the next unused pad line: find its index and mark it used with '-'.
	int idx = 0;
	foreach (i, l : mine)
	{
		if (l.len > 0 && l[0] == ' ')
		{
			idx = (int)i;
			break;
		}
	}
	String key = letters(mine[idx])[:plain.len];
	mine[idx] = "-".tconcat(mine[idx][1..]);
	io::printfn("Pad line   : %d", idx + 1);
	io::printfn("Key letters: %s", key);
	String cipher = shift(plain, key, 1);
	io::printfn("Ciphertext : %s", cipher);
	write_lines(COPY, mine);

	io::printn("Pad copy after encryption:");
	foreach (l : read_lines(COPY)) io::printn(l.trim_right(" "));

	// The receiver's side: the same pad line, now marked used, decrypts the message.
	String[] again = read_lines(COPY);
	key = letters(again[idx])[:cipher.len];
	io::printfn("Decrypted  : %s", shift(cipher, key, -1));

	file::delete(COPY)!!;
	io::printn("Pad copy deleted.");
}

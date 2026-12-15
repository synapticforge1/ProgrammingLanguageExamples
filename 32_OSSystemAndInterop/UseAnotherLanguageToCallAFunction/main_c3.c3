// Rosetta Code: Use another language to call a function - https://rosettacode.org/wiki/Use_another_language_to_call_a_function
// Transliterated from main_c.c (Rosetta Code has no C3 solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// D37: host.c (the task's C main) calls Query by starting this program: it reads the buffer capacity as a decimal line on stdin and prints the string and a newline if it fits, nothing if not.
import std::io;

fn bool query(char[] data, usz* length)
{
	String message = "Here am I";
	if (*length < message.len)
	{
		return false;
	}
	data[:message.len] = message[..];
	*length = message.len;
	return true;
}

fn void main()
{
	String? line = io::treadline();
	if (catch line) return;
	usz? size = line.trim().to_ulong();
	if (catch size) return;
	char[1024] buffer;
	if (size > buffer.len) size = buffer.len;
	if (query(&buffer, &size))
	{
		io::printn((String)buffer[:size]);
	}
}

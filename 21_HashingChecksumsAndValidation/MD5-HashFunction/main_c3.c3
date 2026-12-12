// Rosetta Code: MD5 - https://rosettacode.org/wiki/MD5
// Transliterated from main_c.c (Rosetta Code has no C3 solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// The hash comes from the standard library (std::hash::md5).
import std::io;
import std::hash::md5;

fn void main()
{
	String msg = "Hello, World!";
	char[16] d = md5::hash(msg);

	io::printfn("Original Text: %s", msg);
	io::printf("MD5 Hash:      ");
	foreach (b : d)
	{
		io::printf("%02x", b);
	}
	io::printn("");
}

// Rosetta Code: System time - https://rosettacode.org/wiki/System_time
// Transliterated from main_c.c (Rosetta Code has no C3 solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// D43: the time goes to stderr; stdout gets one check line computed from the year read (verify ignores stderr).
// Changed (D102): every language prints the time as YYYY-MM-DD HH:MM:SS UTC.
import std::io;
import std::time;

fn void main()
{
	DateTime now = datetime::now();
	io::eprintfn("%d-%02d-%02d %02d:%02d:%02d UTC", now.year, (int)now.month + 1, now.day, now.hour, now.min, now.sec);
	io::printfn("System time read: year >= 2025: %s", now.year >= 2025 ? "true" : "false");
}

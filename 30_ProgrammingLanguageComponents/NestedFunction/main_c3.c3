// Rosetta Code: Nested function - https://rosettacode.org/wiki/Nested_function
// Transliterated from main_c.c (Rosetta Code has no C3 solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// C3 has no nested functions or closures, so the inner function is a function that takes the outer function's
// counter by pointer.
import std::io;

fn String make_item(int* counter, String separator, String item)
{
	String result = string::tformat("%d%s%s\n", *counter, separator, item);
	*counter += 1;
	return result;
}

fn String make_list(String separator)
{
	int counter = 1;
	String a = make_item(&counter, separator, "first");
	String b = make_item(&counter, separator, "second");
	String c = make_item(&counter, separator, "third");
	return string::tformat("%s%s%s", a, b, c);
}

fn void main()
{
	io::print(make_list(". "));
}

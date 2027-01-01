// Rosetta Code: Reflection/List properties - https://rosettacode.org/wiki/Reflection/List_properties
// Transliterated from main_kt.kt (Rosetta Code has no C3 solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// C3 has structs, not classes or properties: Example holds a Base, and prop3 and prop4 are plain fields. The compile-time
// reflection macro $foreach over members lists the fields in declaration order.
// Changed (D102): the list is sorted by name, as in the other languages.
module main;
import std::io;
import std::sort;

struct Base
{
	String base_prop;
	String protected_prop;
}

struct Example
{
	Base base;
	String prop1;
	int prop2;
	String private_prop;
	String prop3;
	String prop4;
}

String[7] lines;
usz count;

fn int compare_lines(String a, String b) => a.compare_to(b);

macro list(x)
{
	$foreach $member : $Typeof(x)::members:
		$if $member.name != "base":
			lines[count++] = string::format(mem, "%-13s -> %s", $member.name, x.$member);
		$endif
	$endforeach
}

fn void main()
{
	Example example = {
		.base = { .base_prop = "inherited public value", .protected_prop = "inherited protected value" },
		.prop1 = "abc",
		.prop2 = 1,
		.private_prop = "private value",
		.prop3 = "property without backing field",
		.prop4 = "delegated value",
	};
	list(example.base);
	list(example);
	sort::quicksort(lines[..], &compare_lines);
	foreach (line : lines)
	{
		io::printn(line);
		line.free(mem);
	}
}

// Rosetta Code: Arrays - https://rosettacode.org/wiki/Arrays
// Transliterated from main_py.py (Rosetta Code has no C3 solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import std::io;
import std::collections::list;

fn void main()
{
	List{int} array;
	array.tinit();
	array.push(1);
	array.push(3);
	array.set(0, 2);
	io::printfn("%d", array[0]);
}

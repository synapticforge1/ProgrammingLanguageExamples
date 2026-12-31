// Rosetta Code: Vector products - https://rosettacode.org/wiki/Vector_products
// Transliterated from main_py.py (Rosetta Code has no C3 solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import std::io;

alias Vec = long[3];

fn Vec crossp(Vec a, Vec b)
{
	return { a[1] * b[2] - a[2] * b[1], a[2] * b[0] - a[0] * b[2], a[0] * b[1] - a[1] * b[0] };
}

fn long dotp(Vec a, Vec b)
{
	long sum = 0;
	for (int i = 0; i < 3; i++)
	{
		sum += a[i] * b[i];
	}
	return sum;
}

fn long scalartriplep(Vec a, Vec b, Vec c)
{
	return dotp(a, crossp(b, c));
}

fn Vec vectortriplep(Vec a, Vec b, Vec c)
{
	return crossp(a, crossp(b, c));
}

fn void show(Vec v)
{
	io::printf("(%d, %d, %d)", v[0], v[1], v[2]);
}

fn void main()
{
	Vec a = { 3, 4, 5 };
	Vec b = { 4, 3, 5 };
	Vec c = { -5, -12, -13 };

	io::print("a = ");
	show(a);
	io::print(";  b = ");
	show(b);
	io::print(";  c = ");
	show(c);
	io::printn("");
	io::printfn("a . b = %d", dotp(a, b));
	io::print("a x b = ");
	show(crossp(a, b));
	io::printn("");
	io::printfn("a . (b x c) = %d", scalartriplep(a, b, c));
	io::print("a x (b x c) = ");
	show(vectortriplep(a, b, c));
	io::printn("");
}

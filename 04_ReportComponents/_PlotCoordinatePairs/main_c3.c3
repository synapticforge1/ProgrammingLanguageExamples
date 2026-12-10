// Rosetta Code: Plot coordinate pairs - https://rosettacode.org/wiki/Plot_coordinate_pairs
// Transliterated from main_c.c (Rosetta Code has no C3 solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import std::io;

const int NP = 10;
int[NP] x = {0, 1, 2, 3, 4, 5, 6, 7, 8, 9};
// y in tenths: 2.7, 2.8, 31.4, 38.1, 58.0, 76.2, 100.5, 130.0, 149.3, 180.0
int[NP] y10 = {27, 28, 314, 381, 580, 762, 1005, 1300, 1493, 1800};

fn void? plot(String path)
{
	File f = file::open(path, "wb")!; // binary: keep LF line endings
	defer (void)f.close();
	io::fprint(&f, "<svg xmlns=\"http://www.w3.org/2000/svg\" width=\"400\" height=\"300\" viewBox=\"0 0 400 300\">\n")!;
	io::fprint(&f, "<rect width=\"400\" height=\"300\" fill=\"white\"/>\n")!;
	io::fprint(&f, "<line x1=\"40\" y1=\"260\" x2=\"380\" y2=\"260\" stroke=\"black\"/>\n")!;
	io::fprint(&f, "<line x1=\"40\" y1=\"260\" x2=\"40\" y2=\"20\" stroke=\"black\"/>\n")!;
	for (int i = 0; i < NP; i++)
	{
		io::fprintf(&f, "<text x=\"%d\" y=\"276\" font-size=\"11\" text-anchor=\"middle\">%d</text>\n", 40 + 36 * x[i], x[i])!;
	}
	for (int v = 0; v <= 200; v += 50)
	{
		io::fprintf(&f, "<text x=\"34\" y=\"%d\" font-size=\"11\" text-anchor=\"end\">%d</text>\n", 260 - v * 12 / 10 + 4, v)!;
	}
	io::fprint(&f, "<polyline fill=\"none\" stroke=\"blue\" points=\"")!;
	for (int i = 0; i < NP; i++)
	{
		io::fprintf(&f, "%s%d,%d", i > 0 ? " " : "", 40 + 36 * x[i], 260 - (y10[i] * 12 + 50) / 100)!;
	}
	io::fprint(&f, "\"/>\n")!;
	for (int i = 0; i < NP; i++)
	{
		io::fprintf(&f, "<circle cx=\"%d\" cy=\"%d\" r=\"3\" fill=\"red\"/>\n", 40 + 36 * x[i], 260 - (y10[i] * 12 + 50) / 100)!;
	}
	io::fprint(&f, "</svg>\n")!;
}

fn int main()
{
	if (catch plot("plot.svg")) return 1;
	io::printfn("Wrote plot.svg with %d points", NP);
	return 0;
}

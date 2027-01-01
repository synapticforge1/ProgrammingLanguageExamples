// Original example from this collection (not a Rosetta Code task): Beam moment
// Transliterated from main_py.py.
// The largest bending moment of a simply supported beam of length l under an even load w: w * l * l / 8.
module main;
import std::io;

fn double mom(double w, double l)
{
	return w * l * l / 8;
}

fn void main()
{
	double[2][4] beams = { { 100.0, 10.0 }, { 20.0, 6.0 }, { 12.5, 4.0 }, { 1.5, 0.5 } };
	foreach (beam : beams)
	{
		double w = beam[0];
		double l = beam[1];
		io::printfn("w = %.6f, l = %.6f: moment = %.6f", w, l, mom(w, l));
	}
}

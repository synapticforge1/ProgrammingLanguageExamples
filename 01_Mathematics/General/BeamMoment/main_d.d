// Original example from this collection (not a Rosetta Code task): Beam moment
// Transliterated from main_py.py.
// The largest bending moment of a simply supported beam of length l under an even load w: w * l * l / 8.
import std.stdio;

double mom(double w, double l) {
    return w * l * l / 8;
}

void main() {
    immutable double[2][] beams = [[100.0, 10.0], [20.0, 6.0], [12.5, 4.0], [1.5, 0.5]];
    foreach (beam; beams) {
        immutable w = beam[0], l = beam[1];
        writefln("w = %.6f, l = %.6f: moment = %.6f", w, l, mom(w, l));
    }
}

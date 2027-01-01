// Original example from this collection (not a Rosetta Code task): Beam moment
// Transliterated from main_py.py.
// The largest bending moment of a simply supported beam of length l under an even load w: w * l * l / 8.
double mom (double w, double l) {
    return w * l * l / 8;
}

void main () {
    double[,] beams = { { 100.0, 10.0 }, { 20.0, 6.0 }, { 12.5, 4.0 }, { 1.5, 0.5 } };
    for (int i = 0; i < beams.length[0]; i++) {
        double w = beams[i, 0];
        double l = beams[i, 1];
        print ("w = %.6f, l = %.6f: moment = %.6f\n", w, l, mom (w, l));
    }
}

// Original example from this collection (not a Rosetta Code task): Beam moment
// Transliterated from main_py.py.
// The largest bending moment of a simply supported beam of length l under an even load w: w * l * l / 8.
import Foundation

func mom(_ w: Double, _ l: Double) -> Double {
    return w * l * l / 8
}

for (w, l) in [(100.0, 10.0), (20.0, 6.0), (12.5, 4.0), (1.5, 0.5)] {
    print(String(format: "w = %.6f, l = %.6f: moment = %.6f", w, l, mom(w, l)))
}

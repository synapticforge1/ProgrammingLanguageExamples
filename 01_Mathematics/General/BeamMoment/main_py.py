# Original example from this collection (not a Rosetta Code task): Beam moment
# Existing Python version from this collection (written before the 18-language conversion).
# Changed (D93): prints four beams with 6 decimals; it printed the first one in the language's default format.
# The largest bending moment of a simply supported beam of length l under an even load w: w * l * l / 8.
def mom(w, l):
    return w * l * l / 8


if __name__ == "__main__":
    for w, l in [(100.0, 10.0), (20.0, 6.0), (12.5, 4.0), (1.5, 0.5)]:
        print(f"w = {w:.6f}, l = {l:.6f}: moment = {mom(w, l):.6f}")

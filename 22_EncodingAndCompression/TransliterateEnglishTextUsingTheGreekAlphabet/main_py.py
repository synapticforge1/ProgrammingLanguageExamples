# Rosetta Code: Transliterate English text using the Greek alphabet - https://rosettacode.org/wiki/Transliterate_English_text_using_the_Greek_alphabet
# Existing Python version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
import re
import sys
import io

# --- THE FIX ---
# This forces the output to UTF-8, preventing the 'charmap' error on Windows
sys.stdout = io.TextIOWrapper(sys.stdout.buffer, encoding='utf-8')
# ---------------

replacements = {
    "ch": "χ", "th": "θ", "ps": "ψ", "ph": "φ", "Ch": "Χ",
    "Th": "Θ", "Ps": "Ψ", "Ph": "Φ", "ee": "η", "ck": "κ", "rh": "ρ", "kh": "χ",
    "Kh": "Χ", "oo": "ω", "a": "α", "b": "β", "c": "κ", "d": "δ", "e": "ε",
    "f": "φ", "g": "γ", "h": "η", "i": "ι", "j": "ι", "k": "\u03BA", "l": "λ",
    "m": "μ", "n": "ν", "o": "ο", "p": "π", "q": "κ", "r": "ρ", "s": "σ",
    "t": "τ", "u": "υ", "v": "β", "w": "ω", "x": "ξ", "y": "υ", "z": "ζ",
    "D": "Δ", "F": "Φ", "G": "Γ", "J": "Ι", "L": "Λ", "P": "Π", "Q": "Κ",
    "R": "Ρ", "S": "Σ", "Y": "Υ", "W": "Ω", "X": "Ξ",
    "A": "Α", "B": "Β", "C": "Κ", "E": "Ε", "H": "Η", "I": "Ι", "K": "Κ",
    "M": "Μ", "N": "Ν", "O": "Ο", "T": "Τ", "U": "Υ", "V": "Β", "Z": "Ζ"
}

pattern = re.compile("|".join(re.escape(k) for k in replacements.keys()))

english = (
    "I was looking at some rhododendrons in my back garden,\n"
    "dressed in my khaki shorts, when the telephone rang.\n"
    "As I answered it, I cheerfully glimpsed that the July sun\n"
    "caused a fragment of black pine wax to ooze on the velvet quilt\n"
    "laying in my patio."
)

translated = pattern.sub(lambda m: replacements[m.group(0)], english)
translated = re.sub(r'σ(\b)', 'ς', translated)

print(translated)
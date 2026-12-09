import re
import sys
import io

# --- THE FIX ---
# This forces the output to UTF-8, preventing the 'charmap' error on Windows
sys.stdout = io.TextIOWrapper(sys.stdout.buffer, encoding='utf-8')
# ---------------

replacements = {
    "ch": "χ", "th": "θ", "ps": "ψ", "ph": "f", "Ch": "Χ",
    "Th": "Θ", "Ps": "Ψ", "Ph": "F", "ee": "h", "ck": "κ", "rh": "r", "kh": "χ",
    "Kh": "Χ", "oo": "w", "a": "α", "b": "β", "c": "κ", "d": "δ", "e": "ε",
    "f": "φ", "g": "γ", "h": "η", "i": "ι", "j": "ι", "k": "\u03BA", "l": "λ",
    "m": "μ", "n": "ν", "o": "ο", "p": "π", "q": "κ", "r": "ρ", "s": "σ",
    "t": "τ", "u": "υ", "v": "β", "w": "ω", "x": "ξ", "y": "υ", "z": "ζ",
    "D": "Δ", "F": "Φ", "G": "Γ", "J": "I", "L": "Λ", "P": "Π", "Q": "Κ",
    "R": "Ρ", "S": "Σ", "Y": "U", "W": "Ω", "X": "Ξ"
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
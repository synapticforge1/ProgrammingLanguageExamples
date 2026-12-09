#! deno run
const replacements: { [key: string]: string } = {
        "ch": "χ", "th": "θ", "ps": "ψ", "ph": "f", "Ch": "Χ",
        "Th": "Θ", "Ps": "Ψ", "Ph": "F", "ee": "h", "ck": "κ", "rh": "r", "kh": "χ",
        "Kh": "Χ", "oo": "w", "a": "α", "b": "β", "c": "κ", "d": "δ", "e": "ε",
        "f": "φ", "g": "γ", "h": "η", "i": "ι", "j": "ι", "k": "κ", "l": "λ",
        "m": "μ", "n": "ν", "o": "ο", "p": "π", "q": "κ", "r": "ρ", "s": "σ",
        "t": "τ", "u": "υ", "v": "β", "w": "ω", "x": "ξ", "y": "υ", "z": "ζ",
        "D": "Δ", "F": "Φ", "G": "Γ", "J": "I", "L": "Λ", "P": "Π", "Q": "Κ",
        "R": "Ρ", "S": "Σ", "Y": "U", "W": "Ω", "X": "Ξ"
};

const pattern = new RegExp(Object.keys(replacements).join('|'), 'g');

(function main() {
let english =
        "I was looking at some rhododendrons in my back garden,\n" +
        "dressed in my khaki shorts, when the telephone rang.\n" +
        "As I answered it, I cheerfully glimpsed that the July sun\n" +
        "caused a fragment of black pine wax to ooze on the velvet quilt\n" +
        "laying in my patio.";

console.log(english.replace(pattern, matched => replacements[matched]).replace(/σ(\b)/g, "ς"));
}).call(this)

    
    
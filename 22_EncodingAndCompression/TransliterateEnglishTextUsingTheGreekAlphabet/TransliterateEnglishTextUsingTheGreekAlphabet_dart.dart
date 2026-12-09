import 'dart:core';

void main() {
  var replacements = {
    "ch": "χ",
    "th": "θ",
    "ps": "ψ",
    "ph": "f",
    "Ch": "Χ",
    "Th": "Θ",
    "Ps": "Ψ",
    "Ph": "F",
    "ee": "h",
    "ck": "κ",
    "rh": "r",
    "kh": "χ",
    "Kh": "Χ",
    "oo": "w",
    "a": "α",
    "b": "β",
    "c": "κ",
    "d": "δ",
    "e": "ε",
    "f": "φ",
    "g": "γ",
    "h": "η",
    "i": "ι",
    "j": "ι",
    "k": "κ",
    "l": "λ",
    "m": "μ",
    "n": "ν",
    "o": "ο",
    "p": "π",
    "q": "κ",
    "r": "ρ",
    "s": "σ",
    "t": "τ",
    "u": "υ",
    "v": "β",
    "w": "ω",
    "x": "ξ",
    "y": "υ",
    "z": "ζ",
    "D": "Δ",
    "F": "Φ",
    "G": "Γ",
    "J": "I",
    "L": "Λ",
    "P": "Π",
    "Q": "Κ",
    "R": "Ρ",
    "S": "Σ",
    "Y": "U",
    "W": "Ω",
    "X": "Ξ"
  };
  var pattern = RegExp(replacements.keys.map(RegExp.escape).join('|'));
  var english =
      "I was looking at some rhododendrons in my back garden,\ndressed in my khaki shorts, when the telephone rang.\nAs I answered it, I cheerfully glimpsed that the July sun\ncaused a fragment of black pine wax to ooze on the velvet quilt\nlaying in my patio.";
  var translated = english.replaceAllMapped(pattern, (match) {
    return replacements[match[0]]!;
  }).replaceAllMapped(RegExp(r'σ(\b)'), (match) {
    return "ς${match[1]}";
  });
  print(translated);
}

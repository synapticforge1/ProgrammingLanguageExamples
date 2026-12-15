// Rosetta Code: Substring/Top and tail - https://rosettacode.org/wiki/Substring/Top_and_tail
// Based on the Rosetta Code Swift solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
for txt in ["knights", "socks", "brooms"] {
    print("['\(txt.dropFirst())', '\(txt.dropLast())', '\(txt.dropFirst().dropLast())']")
}

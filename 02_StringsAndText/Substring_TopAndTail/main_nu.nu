# Rosetta Code: Substring/Top and tail - https://rosettacode.org/wiki/Substring/Top_and_tail
# Based on the Rosetta Code Nu solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
for s in ['knights' 'socks' 'brooms'] {
    let parts = [
      1..
       ..-2
      1..-2
    ]
    | each {|range| $s | str substring $range }
    print $"['($parts.0)', '($parts.1)', '($parts.2)']"
}

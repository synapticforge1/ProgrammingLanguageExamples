# Rosetta Code: Letter frequency - https://rosettacode.org/wiki/Letter_frequency
# Based on the Rosetta Code Nu solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
open 'rsc/unixdict.txt'
| str downcase
| split chars
| where $it =~ '^[a-z]$'
| uniq -c
| sort-by value
| each {|r| print $"($r.value)=($r.count)" }
| ignore

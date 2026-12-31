// Rosetta Code: Pi - https://rosettacode.org/wiki/Pi
// Based on the Rosetta Code Swift solution (GFDL 1.3), adapted to the shared test data (the first 1000 digits, 40 per line, no decimal point). See ATTRIBUTION.md.
// The Rosetta Code Swift solution is a fixed-size array spigot (2800 terms, 800 digits), not the unbounded one: the array is sized
// for 1000 digits (3500 terms) and each 4-digit chunk is zero-padded and printed ten to a line.
import Foundation

var r = [Int]()
var i = 0
var k = 3500
var b = 0
var c = 0
var d = 0
var chunks = 0

for _ in 0...3500 {
    r.append(2000);
}
while k > 0 {
    d = 0;
    i = k;
    while (true) {
        d = d + r[i] * 10000
        b = 2 * i - 1
        r[i] = d % b
        d = d / b
        i = i - 1
        if i == 0 {
            break;
        }
        d = d * i;
    }
    let chunk = String(c + d / 10000)
    print(String(repeating: "0", count: 4 - chunk.count) + chunk, terminator: "")
    chunks += 1
    if chunks % 10 == 0 { print("") }
    c = d % 10000
    k = k - 14
}

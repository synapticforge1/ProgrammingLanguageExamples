// Rosetta Code: URL decoding - https://rosettacode.org/wiki/URL_decoding
// Adapted from the Rosetta Code Swift solution (GFDL 1.3), updated for current Foundation (removingPercentEncoding). See ATTRIBUTION.md.
import Foundation

for encoded in ["http%3A%2F%2Ffoo%20bar%2F", "google.com/search?q=%60Abdu%27l-Bah%C3%A1", "%25%32%35"] {
    if let normal = encoded.removingPercentEncoding {
        print(normal)
    }
}

# Rosetta Code: SHA-256 Merkle tree - https://rosettacode.org/wiki/SHA-256_Merkle_tree
# Transliterated from main_go.go (Rosetta Code has no Nu solution); uses Nu's built-in `hash sha256`. Task text: GFDL 1.3. See ATTRIBUTION.md.
let data = open --raw rsc/title.png
let size = $data | bytes length
let block = 1024

mut hashes = (0..<$size | each {|i| $i } | where {|i| $i mod $block == 0 } | each {|start|
    let stop = ([($start + $block) $size] | math min)
    $data | bytes at $start..<$stop | hash sha256 --binary
})

while ($hashes | length) > 1 {
    let n = $hashes | length
    mut next = []
    mut i = 0
    while $i < $n {
        if $i + 1 < $n {
            $next = ($next | append [(($hashes | get $i) ++ ($hashes | get ($i + 1)) | hash sha256 --binary)])
        } else {
            $next = ($next | append [($hashes | get $i)])
        }
        $i = $i + 2
    }
    $hashes = $next
}
print ($hashes | first | encode hex --lower)

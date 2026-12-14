# Rosetta Code: LZW compression - https://rosettacode.org/wiki/LZW_compression
# Transliterated from main_py.py (Rosetta Code has no Nu solution). Task text: GFDL 1.3. See ATTRIBUTION.md.

# Compress a string to a list of output symbols.
def compress [uncompressed: string]: nothing -> list<int> {
    # Build the dictionary.
    mut dict_size = 256
    mut dictionary = {}
    for i in 0..255 {
        $dictionary = ($dictionary | insert (char --integer $i) $i)
    }

    mut w = ""
    mut result = []
    for c in ($uncompressed | split chars) {
        let wc = $w + $c
        if (($dictionary | get --optional $wc) != null) {
            $w = $wc
        } else {
            $result = ($result | append ($dictionary | get $w))
            # Add wc to the dictionary.
            $dictionary = ($dictionary | insert $wc $dict_size)
            $dict_size += 1
            $w = $c
        }
    }

    # Output the code for w.
    if $w != "" {
        $result = ($result | append ($dictionary | get $w))
    }
    $result
}

# Decompress a list of output symbols to a string.
def decompress [compressed: list<int>]: nothing -> string {
    # Build the dictionary.
    mut dictionary = (0..255 | each {|i| char --integer $i })

    mut w = ($dictionary | get ($compressed | first))
    mut result = $w
    for k in ($compressed | skip 1) {
        let entry = if $k < ($dictionary | length) {
            $dictionary | get $k
        } else if $k == ($dictionary | length) {
            $w + ($w | str substring 0..0)
        } else {
            error make {msg: $"Bad compressed k: ($k)"}
        }
        $result = $result + $entry

        # Add w+entry[0] to the dictionary.
        $dictionary = ($dictionary | append ($w + ($entry | str substring 0..0)))

        $w = $entry
    }
    $result
}

let compressed = compress "TOBEORNOTTOBEORTOBEORNOT"
print $"[($compressed | str join ', ')]"
print (decompress $compressed)

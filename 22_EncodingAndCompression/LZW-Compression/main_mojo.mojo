# Rosetta Code: LZW compression - https://rosettacode.org/wiki/LZW_compression
# Transliterated from main_py.py (Rosetta Code has no Mojo solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# /// end-conda-script
def compress(uncompressed: String) raises -> List[Int]:
    """Compress a string to a list of output symbols."""

    # Build the dictionary.
    var dict_size = 256
    var dictionary = Dict[String, Int]()
    for i in range(dict_size):
        dictionary[chr(i)] = i

    var w = String("")
    var result = List[Int]()
    for c in uncompressed.codepoints():
        var wc = w + String(c)
        if wc in dictionary:
            w = wc
        else:
            result.append(dictionary[w])
            # Add wc to the dictionary.
            dictionary[wc] = dict_size
            dict_size += 1
            w = String(c)

    # Output the code for w.
    if w.byte_length() > 0:
        result.append(dictionary[w])
    return result^


def decompress(compressed: List[Int]) raises -> String:
    """Decompress a list of output ks to a string."""
    # Build the dictionary.
    var dict_size = 256
    var dictionary = Dict[Int, String]()
    for i in range(dict_size):
        dictionary[i] = chr(i)

    var w = chr(compressed[0])
    var result = w
    for idx in range(1, len(compressed)):
        var k = compressed[idx]
        var entry: String
        if k in dictionary:
            entry = dictionary[k]
        elif k == dict_size:
            entry = w + String(w[byte=0:1])
        else:
            raise Error("Bad compressed k: " + String(k))
        result += entry

        # Add w+entry[0] to the dictionary.
        dictionary[dict_size] = w + String(entry[byte=0:1])
        dict_size += 1

        w = entry
    return result^


def main() raises:
    var compressed = compress("TOBEORNOTTOBEORTOBEORNOT")
    print(compressed)
    var decompressed = decompress(compressed)
    print(decompressed)

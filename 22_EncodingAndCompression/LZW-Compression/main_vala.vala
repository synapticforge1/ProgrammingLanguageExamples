// Rosetta Code: LZW compression - https://rosettacode.org/wiki/LZW_compression
// Transliterated from main_cs.cs (Rosetta Code has no Vala solution). Task text: GFDL 1.3. See ATTRIBUTION.md.

// Compress a string to a list of output symbols.
int[] compress(string uncompressed) {
    // Build the dictionary. Code 0 (NUL) cannot be a Vala string, so it is left out.
    var dictionary = new HashTable<string, int>(str_hash, str_equal);
    for (int i = 1; i < 256; i++)
        dictionary.insert(((unichar) i).to_string(), i);
    int dict_size = 256;

    string w = "";
    int[] result = {};
    for (int i = 0; i < uncompressed.length; i++) {
        string c = uncompressed.substring(i, 1);
        string wc = w + c;
        if (dictionary.contains(wc)) {
            w = wc;
        } else {
            // write w to output
            result += dictionary.lookup(w);
            // wc is a new sequence; add it to the dictionary
            dictionary.insert(wc, dict_size);
            dict_size++;
            w = c;
        }
    }

    // write remaining output if necessary
    if (w != "")
        result += dictionary.lookup(w);
    return result;
}

// Decompress a list of output symbols to a string.
string decompress(int[] compressed) {
    // Build the dictionary.
    var dictionary = new GenericArray<string>();
    dictionary.add("");
    for (int i = 1; i < 256; i++)
        dictionary.add(((unichar) i).to_string());

    string w = dictionary[compressed[0]];
    var result = new StringBuilder(w);
    for (int j = 1; j < compressed.length; j++) {
        int k = compressed[j];
        string entry;
        if (k < dictionary.length)
            entry = dictionary[k];
        else if (k == dictionary.length)
            entry = w + w.substring(0, 1);
        else
            error("Bad compressed k: %d", k);

        result.append(entry);

        // new sequence; add it to the dictionary
        dictionary.add(w + entry.substring(0, 1));

        w = entry;
    }
    return result.str;
}

void main() {
    int[] compressed = compress("TOBEORNOTTOBEORTOBEORNOT");
    var sb = new StringBuilder("[");
    for (int i = 0; i < compressed.length; i++) {
        if (i > 0) sb.append(", ");
        sb.append(compressed[i].to_string());
    }
    sb.append("]");
    print("%s\n", sb.str);
    print("%s\n", decompress(compressed));
}

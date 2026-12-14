// Rosetta Code: LZW compression - https://rosettacode.org/wiki/LZW_compression
// Transliterated from main_c.c (Rosetta Code has no C3 solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
module lzw;
import std::io, std::collections::map, std::collections::list;

// A one-byte string.
fn String one(char b)
{
    char[] buf = mem::talloc_array(char, 1);
    buf[0] = b;
    return (String)buf;
}

// Compress a string to a list of output symbols.
fn List{int} compress(String uncompressed)
{
    // Build the dictionary.
    HashMap{String, int} dictionary;
    for (int i = 0; i < 256; i++) dictionary.set(one((char)i), i);
    int dict_size = 256;

    String w = "";
    List{int} result;
    foreach (ch : uncompressed)
    {
        String c = one(ch);
        String wc = w.tconcat(c);
        if (dictionary.has_key(wc))
        {
            w = wc;
        }
        else
        {
            result.push(dictionary.get(w)!!);
            // Add wc to the dictionary.
            dictionary.set(wc, dict_size);
            dict_size++;
            w = c;
        }
    }

    // Output the code for w.
    if (w.len > 0) result.push(dictionary.get(w)!!);
    return result;
}

// Decompress a list of output symbols to a string.
fn String decompress(List{int} compressed)
{
    // Build the dictionary.
    List{String} dictionary;
    for (int i = 0; i < 256; i++) dictionary.push(one((char)i));

    String w = dictionary[compressed[0]];
    String result = w;
    for (sz j = 1; j < compressed.len(); j++)
    {
        int k = compressed[j];
        String entry;
        if (k < (int)dictionary.len())
        {
            entry = dictionary[k];
        }
        else if (k == (int)dictionary.len())
        {
            entry = w.tconcat(w[:1]);
        }
        else
        {
            io::printn("Bad compressed k");
            return "";
        }
        result = result.tconcat(entry);

        // Add w+entry[0] to the dictionary.
        dictionary.push(w.tconcat(entry[:1]));

        w = entry;
    }
    return result;
}

fn int main()
{
    List{int} compressed = compress("TOBEORNOTTOBEORTOBEORNOT");
    io::print("[");
    foreach (i, code : compressed)
    {
        if (i > 0) io::print(", ");
        io::printf("%d", code);
    }
    io::printn("]");
    io::printn(decompress(compressed));
    return 0;
}

// Original benchmark from this collection (not a Rosetta Code task): Looping
// Transliterated from main_py.py.
// Note: `valac` builds without optimization unless told to; build a speed test with `-X -O2`.
string runner () {
    // A StringBuilder avoids repeated concatenation.
    var sb = new StringBuilder.sized (8000000);
    for (int i = 1; i <= 1000000; i++) {
        sb.append (i.to_string ());
        sb.append_c (' ');
    }
    return sb.str;
}

void main () {
    var timer = new Timer ();
    string output = runner ();
    timer.stop ();

    // The string itself is not printed (about 6.9 MB); a summary read back from it is.
    int len = output.length;  // string.length is a strlen: read it once
    int count = 0;
    for (int i = 0; i < len; i++) {
        if (output[i] == ' ') count++;
    }
    string body = output.substring (0, len - 1);  // without the trailing space
    int last = body.last_index_of_char (' ') + 1;
    print ("Built a string of %d numbers: %d characters\n", count, len);
    print ("Last number: %s\n", body.substring (last));

    stderr.printf ("%f milli-s\n", timer.elapsed () * 1000.0);
}

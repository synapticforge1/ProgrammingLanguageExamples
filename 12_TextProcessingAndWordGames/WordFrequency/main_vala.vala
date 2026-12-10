// Rosetta Code: Word frequency - https://rosettacode.org/wiki/Word_frequency
// Transliterated from main_py.py (Rosetta Code has no Vala solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// A word is a run of letters, digits and '_' (Unicode-aware, like Python's \w); ties keep first-seen order.
bool is_word (unichar c) {
    if (c == '_') return true;
    switch (c.type ()) {
    case UnicodeType.UPPERCASE_LETTER:
    case UnicodeType.LOWERCASE_LETTER:
    case UnicodeType.TITLECASE_LETTER:
    case UnicodeType.MODIFIER_LETTER:
    case UnicodeType.OTHER_LETTER:
    case UnicodeType.DECIMAL_NUMBER:
    case UnicodeType.LETTER_NUMBER:
    case UnicodeType.OTHER_NUMBER:
        return true;
    default:
        return false;
    }
}

class Entry {
    public string word;
    public int count = 1;
    public int first;
    public Entry (string word, int first) {
        this.word = word;
        this.first = first;
    }
}

void main () {
    string contents;
    try {
        FileUtils.get_contents ("rsc/les_mis_135-0.txt", out contents);
    } catch (FileError e) {
        stderr.printf ("%s\n", e.message);
        return;
    }
    var index = new HashTable<string, Entry> (str_hash, str_equal);
    var entries = new GenericArray<Entry> ();    // words in first-seen order
    var sb = new StringBuilder ();
    int pos = 0;
    unichar c;
    bool more = true;
    while (more) {
        more = contents.get_next_char (ref pos, out c);
        if (more && is_word (c)) {
            sb.append_unichar (c.tolower ());
        } else if (sb.len > 0) {
            string w = sb.str;
            var e = index.lookup (w);
            if (e != null) {
                e.count++;
            } else {
                e = new Entry (w, (int) entries.length);
                index.insert (w, e);
                entries.add (e);
            }
            sb.truncate (0);
        }
    }
    entries.sort ((a, b) => {
        if (a.count != b.count) return b.count - a.count;
        return a.first - b.first;   // ties keep first-seen order
    });
    print ("%10s %6s\n", "WORD", "COUNT");
    for (int k = 0; k < 10; k++) {
        print ("%10s %6d\n", entries[k].word, entries[k].count);
    }
}

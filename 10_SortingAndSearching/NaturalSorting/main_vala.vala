// Rosetta Code: Natural sorting - https://rosettacode.org/wiki/Natural_sorting
// Transliterated from main_py.py (Rosetta Code has no Vala solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
string[] acc_table() {
    return {"À", "A", "Á", "A", "Â", "A", "Ã", "A", "Ä", "A", "Å", "A", "Ç", "C", "È", "E", "É", "E", "Ê", "E", "Ë", "E", "Ì", "I", "Í", "I", "Î", "I", "Ï", "I", "Ñ", "N", "Ò", "O", "Ó", "O", "Ô", "O", "Õ", "O", "Ö", "O", "Ø", "O", "Ù", "U", "Ú", "U", "Û", "U", "Ü", "U", "Ý", "Y", "Ÿ", "Y", "à", "a", "á", "a", "â", "a", "ã", "a", "ä", "a", "å", "a", "ç", "c", "è", "e", "é", "e", "ê", "e", "ë", "e", "ì", "i", "í", "i", "î", "i", "ï", "i", "ñ", "n", "ò", "o", "ó", "o", "ô", "o", "õ", "o", "ö", "o", "ø", "o", "ù", "u", "ú", "u", "û", "u", "ü", "u", "ý", "y", "ÿ", "y"};
}
string[] lig_table() {
    return {"Æ", "AE", "Ĳ", "IJ", "Œ", "OE", "æ", "ae", "ĳ", "ij", "œ", "oe"};
}
string[] misc_table() {
    return {"ß", "ss", "ſ", "s", "ʒ", "s"};
}

string replace_pairs(string s, string[] p) {
    string r = s;
    for (int i = 0; i < p.length; i += 2) r = r.replace(p[i], p[i + 1]);
    return r;
}

string selector1(string s) {
    int i = 0;
    while (i < s.length && s[i] == ' ') i++;
    return s.substring(i);
}

string selector2(string s) {
    var sb = new StringBuilder();
    for (int i = 0; i < s.length; i++) {
        if (s[i] == ' ' && i + 1 < s.length && s[i + 1] == ' ') continue;
        sb.append_c(s[i]);
    }
    return sb.str;
}

string selector3(string s) {
    var sb = new StringBuilder();
    for (int i = 0; i < s.length; i++) {
        char c = s[i];
        sb.append_c((c == ' ' || (c >= 9 && c <= 13)) ? ' ' : c);
    }
    return sb.str;
}

string selector5(string s) {
    var sb = new StringBuilder();
    int i = 0;
    while (i < s.length) {
        if (s[i].isdigit()) {
            int j = i;
            while (j < s.length && s[j].isdigit()) j++;
            for (int k = j - i; k < 20; k++) sb.append_c('0');
            sb.append(s.substring(i, j - i));
            i = j;
        } else {
            sb.append_c(s[i]);
            i++;
        }
    }
    return sb.str;
}

string selector6(string s) {
    string l = s.down();
    if (l.has_prefix("the ")) return s.substring(4);
    if (l.has_prefix("an ")) return s.substring(3);
    if (l.has_prefix("a ")) return s.substring(2);
    return s;
}

string key(int n, string s) {
    switch (n) {
    case 1: return selector1(s);
    case 2: return selector2(s);
    case 3: return selector3(s);
    case 4: return s.down();
    case 5: return selector5(s);
    case 6: return selector6(s);
    case 7: return replace_pairs(s, acc_table()).down();
    case 8: return replace_pairs(s, lig_table());
    default: return replace_pairs(s, misc_table());
    }
}

string display(string s) {
    return s.replace("\t", "\\t").replace("\n", "\\n").replace("\x0b", "\\u000b").replace("\x0c", "\\u000c").replace("\r", "\\r");
}

string[] get_list(int i) {
    switch (i) {
    case 0: return {"ignore leading spaces: 2-2", " ignore leading spaces: 2-1", "  ignore leading spaces: 2+0", "   ignore leading spaces: 2+1"};
    case 1: return {"ignore m.a.s spaces: 2-2", "ignore m.a.s  spaces: 2-1", "ignore m.a.s   spaces: 2+0", "ignore m.a.s    spaces: 2+1"};
    case 2: return {"Equiv. spaces: 3-3", "Equiv.\rspaces: 3-2", "Equiv.\x0cspaces: 3-1", "Equiv.\x0bspaces: 3+0", "Equiv.\nspaces: 3+1", "Equiv.\tspaces: 3+2"};
    case 3: return {"cASE INDEPENENT: 3-2", "caSE INDEPENENT: 3-1", "casE INDEPENENT: 3+0", "case INDEPENENT: 3+1"};
    case 4: return {"foo100bar99baz0.txt", "foo100bar10baz0.txt", "foo1000bar99baz10.txt", "foo1000bar99baz9.txt"};
    case 5: return {"The Wind in the Willows", "The 40th step more", "The 39 steps", "Wanda"};
    case 6: return {"Equiv. ý accents: 2-2", "Equiv. Ý accents: 2-1", "Equiv. y accents: 2+0", "Equiv. Y accents: 2+1"};
    case 7: return {"Ĳ ligatured ij", "no ligature"};
    default: return {"Start with an ʒ: 2-2", "Start with an ſ: 2-1", "Start with an ß: 2+0", "Start with an s: 2+1"};
    }
}

void main() {
    print("The 9 string lists, sorted 'naturally':\n\n");
    for (int li = 0; li < 9; li++) {
        if (li > 0) print("\n");
        string[] items = get_list(li);
        // stable insertion sort on the selector keys
        for (int i = 1; i < items.length; i++) {
            string cur = items[i];
            string k = key(li + 1, cur);
            int j = i - 1;
            while (j >= 0 && strcmp(key(li + 1, items[j]), k) > 0) {
                items[j + 1] = items[j];
                j--;
            }
            items[j + 1] = cur;
        }
        foreach (string s in items) print("'%s'\n", li == 2 ? display(s) : s);
    }
}

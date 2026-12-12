// Rosetta Code: Wordiff - https://rosettacode.org/wiki/Wordiff
// Transliterated from main_go.go (Rosetta Code has no D solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import std.algorithm : canFind, sort;
import std.array : array, join, split;
import std.file : exists, readText;
import std.stdio : write, writeln, writefln;
import std.string : strip, toLower;
import std.uni : toUpper;

// Interactive game, run with a fixed script so the output is the same every time: the players'
// line and the moves come from scriptedInput instead of the keyboard, and the start word is fixed.
immutable string startWord = "boat";
immutable string[] scriptedInput = ["alice bob", "coat", "cat", "cart", "dart", "dirt", "dirty", "dusty"];
size_t scriptPos = 0;

// readLine stands in for reading a line: print the prompt and the next scripted line.
string readLine(string prompt) {
    string line = scriptedInput[scriptPos++];
    writeln(prompt, line);
    return line;
}

bool validWord(string w) {
    if (w.length < 3) return false;
    foreach (c; w)
        if (c < 'a' || c > 'z') return false;
    return true;
}

bool[string] loadDictionary(string fname) {
    bool[string] dic;
    if (!exists(fname)) {
        writeln("File not found: ", fname);
        return dic;
    }
    foreach (line; readText(fname).split('\n')) {
        string w = line.strip.toLower;
        if (validWord(w)) dic[w] = true;
    }
    return dic;
}

string capitalize(string s) {
    if (s.length == 0) return s;
    return s[0 .. 1].toUpper ~ s[1 .. $].toLower;
}

string[] getPlayers() {
    string names = readLine("Space separated list of contestants (leave empty for single player): ").strip;
    if (names.length == 0) return ["User"];
    string[] outp;
    foreach (n; names.split()) outp ~= capitalize(n);
    return outp;
}

bool isWordiff(const string[] wordiffs, string word, const bool[string] dic, bool comment) {
    if (word !in dic) {
        if (comment) writeln("That word is not in my dictionary");
        return false;
    }
    if (wordiffs.canFind(word)) {
        if (comment) writeln("That word was already used.");
        return false;
    }
    string prev = wordiffs[$ - 1];
    if (word.length < prev.length) return isWordiffRemoval(word, prev, comment);
    if (word.length > prev.length) return isWordiffInsertion(word, prev, comment);
    return isWordiffChange(word, prev, comment);
}

bool isWordiffRemoval(string word, string prev, bool comment) {
    bool ans = false;
    foreach (i; 0 .. prev.length) {
        if (prev[0 .. i] ~ prev[i + 1 .. $] == word) {
            ans = true;
            break;
        }
    }
    if (!ans && comment) writeln("Word is not derived by removal of one letter.");
    return ans;
}

bool isWordiffInsertion(string word, string prev, bool comment) {
    int[26] diff;
    foreach (c; word) diff[c - 'a']++;
    foreach (c; prev) diff[c - 'a']--;
    int extra = 0;
    foreach (d; diff)
        if (d > 0) extra += d;
    if (extra != 1) {
        if (comment) writeln("More than one character insertion difference.");
        return false;
    }
    bool ans = false;
    foreach (i; 0 .. word.length) {
        if (word[0 .. i] ~ word[i + 1 .. $] == prev) {
            ans = true;
            break;
        }
    }
    if (!ans && comment) writeln("Word is not derived by insertion of one letter.");
    return ans;
}

bool isWordiffChange(string word, string prev, bool comment) {
    int diffcount = 0;
    foreach (i; 0 .. word.length)
        if (word[i] != prev[i]) diffcount++;
    if (diffcount != 1) {
        if (comment) writeln("More or less than exactly one character changed.");
        return false;
    }
    return true;
}

// couldHaveGot returns valid alternative words in alphabetical order, at most limit of them.
string[] couldHaveGot(const string[] wordiffs, const bool[string] dic, size_t limit) {
    string[] found;
    foreach (w; dic.byKey)
        if (!wordiffs.canFind(w) && isWordiff(wordiffs, w, dic, false)) found ~= w;
    found.sort();
    if (found.length > limit) found = found[0 .. limit];
    return found;
}

void main() {
    writeln("--- WELCOME TO WORDIFF ---");
    writeln("HOW TO PLAY: Enter a word that changes, adds, or removes exactly ONE letter.");
    writeln("Example: CAT -> COAT -> BOAT -> BOT");
    writeln("--------------------------");

    writeln("Initializing dictionary...");
    bool[string] dic = loadDictionary("rsc/words.txt");
    if (dic.length == 0) {
        writeln("Dictionary could not be loaded. Please ensure 'rsc/words.txt' exists.");
        return;
    }

    // The start word must be three or four letters long
    if (startWord !in dic || (startWord.length != 3 && startWord.length != 4))
        throw new Exception("bad start word");
    string[] wordiffs = [startWord];

    string[] players = getPlayers();
    writefln("\nStarting word: %s", startWord);

    for (size_t turn = 0;; turn++) {
        string name = players[turn % players.length];
        string word = readLine(name ~ " (" ~ wordiffs[$ - 1] ~ "): ").strip.toLower;
        if (isWordiff(wordiffs, word, dic, true)) {
            wordiffs ~= word;
        } else {
            writefln("\nGAME OVER %s!", name);
            string[] suggestions = couldHaveGot(wordiffs, dic, 10);
            if (suggestions.length > 0) writeln("You could have used: ", suggestions.join(", "));
            break;
        }
    }
}

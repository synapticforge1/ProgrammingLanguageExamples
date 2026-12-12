// Rosetta Code: Word wheel - https://rosettacode.org/wiki/Word_wheel
// Transliterated from main_c.c (Rosetta Code has no C3 solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
module wordwheel;
import std::io, std::collections::list;

const int LETTERS = 26;

fn bool is_letter(char c) => c >= 'a' && c <= 'z';

// Collects the words of the dictionary that fit the wheel (3 to 9 letters, with the central letter).
fn int main()
{
    String letters = "ndeokgelw";
    char central = 'k';
    String text = (String)file::load_temp("rsc/unixdict.txt")!!;
    int[LETTERS] max_count;
    foreach (c : letters)
    {
        if (is_letter(c)) max_count[c - 'a']++;
    }
    List{String} found;
    foreach (line : text.tsplit("\n"))
    {
        String word = line.trim();
        if (word.len < 3 || word.len > 9) continue;
        int[LETTERS] count;
        bool ok = true;
        foreach (c : word)
        {
            if (!is_letter(c))
            {
                ok = false;
                break;
            }
            count[c - 'a']++;
            if (count[c - 'a'] > max_count[c - 'a'])
            {
                ok = false;
                break;
            }
        }
        if (ok && count[central - 'a'] > 0) found.push(word);
    }
    io::printfn("Found %d words:", (int)found.len());
    foreach (w : found) io::printn(w);
    return 0;
}

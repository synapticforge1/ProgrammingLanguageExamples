// Rosetta Code: Anagrams - https://rosettacode.org/wiki/Anagrams
// Transliterated from main_go.go (Rosetta Code has no C3 solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
module anagrams;
alias StrList = List{String};
import std::sort, std::io, std::collections::map, std::collections::list;

fn int main()
{
    String text = (String)file::load_temp("rsc/unixdict.txt")!!;
    HashMap{String, sz} index;
    List{String} keys;                 // keys in first-seen order, so the output is deterministic
    List{StrList} groups;
    sz ma = 0;
    foreach (word : text.tsplit("\n"))
    {
        String w = word.trim();
        if (w.len == 0) continue;
        char[] buf = mem::talloc_array(char, w.len);
        buf[..] = ((char[])w)[..];
        quicksort(buf);
        String k = (String)buf;
        sz g;
        if (try i = index.get(k))
        {
            g = i;
        }
        else
        {
            g = keys.len();
            index.set(k, g);
            keys.push(k);
            StrList fresh;
            groups.push(fresh);
        }
        groups[g].push(w);
        if (groups[g].len() > ma) ma = groups[g].len();
    }
    foreach (g : groups)
    {
        if (g.len() != ma) continue;
        io::print("[");
        foreach (i, w : g)
        {
            if (i > 0) io::print(", ");
            io::printf("'%s'", w);
        }
        io::printn("]");
    }
    return 0;
}

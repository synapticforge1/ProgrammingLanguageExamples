// Rosetta Code: Walk a directory/Non-recursively - https://rosettacode.org/wiki/Walk_a_directory/Non-recursively
// Transliterated from main_py.py (Rosetta Code has no C3 solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
module walk_directory;
import std::io;

fn int main()
{
    PathList? entries = path::ls(tmem, (Path)path::new(tmem, "rsc")!!);
    if (catch err = entries)
    {
        io::printfn("error: %s", err);
        return 1;
    }
    sz n = entries.len();
    // insertion sort on the raw bytes (ordinal order)
    for (sz i = 1; i < n; i++)
    {
        for (sz j = i; j > 0; j--)
        {
            String a = (String)entries[j - 1];
            String b = (String)entries[j];
            if (a.compare_to(b) <= 0) break;
            Path t = entries[j - 1];
            entries[j - 1] = entries[j];
            entries[j] = t;
        }
    }
    foreach (p : entries)
    {
        String s = (String)p;
        if (s.ends_with(".mp3")) io::printn(s);
    }
    return 0;
}

// Rosetta Code: Walk a directory/Recursively - https://rosettacode.org/wiki/Walk_a_directory/Recursively
// Transliterated from main_py.py (Rosetta Code has no C3 solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
module walk_recursively;
import std::io;

String[64] found;
int nfound = 0;

fn void walk(String dir, String rel)
{
    PathList? entries = path::ls(tmem, path::tnew(dir)!!);
    if (catch err = entries)
    {
        io::printfn("error: %s", err);
        return;
    }
    foreach (p : entries)
    {
        String name = (String)p;
        // the entry may carry its parent folder: keep the last component
        sz cut = 0;
        for (sz k = 0; k < name.len; k++)
        {
            if (name[k] == '/' || name[k] == '\\') cut = k + 1;
        }
        name = name[cut..];
        String sub = string::tformat("%s/%s", dir, name);
        String shown = rel.len == 0 ? name : string::tformat("%s/%s", rel, name);
        if (path::is_dir(path::tnew(sub)!!))
        {
            walk(sub, shown);
        }
        else if (name.ends_with(".mp3"))
        {
            found[nfound++] = shown.copy(mem);
        }
    }
}

fn int main()
{
    walk("rsc/music", "");
    // insertion sort on the raw bytes (ordinal order)
    for (int i = 1; i < nfound; i++)
    {
        for (int j = i; j > 0; j--)
        {
            if (found[j - 1].compare_to(found[j]) <= 0) break;
            String t = found[j - 1];
            found[j - 1] = found[j];
            found[j] = t;
        }
    }
    for (int i = 0; i < nfound; i++)
    {
        io::printn(found[i]);
    }
    return 0;
}

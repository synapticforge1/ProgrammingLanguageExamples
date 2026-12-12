// Rosetta Code: Isograms and heterograms - https://rosettacode.org/wiki/Isograms_and_heterograms
// Transliterated from main_c.c (Rosetta Code has no C3 solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
module isograms;
import std::io, std::collections::list;

fn int count_char(String s, char c)
{
    int res = 0;
    foreach (ch : s)
    {
        if (ch == c) res++;
    }
    return res;
}

// Returns n when every character of the word is used exactly n times, else 0
fn int isogram_level(String s)
{
    int first = count_char(s, s[0]);
    foreach (ch : s)
    {
        if (count_char(s, ch) != first) return 0;
    }
    return first;
}

fn int compare_str(String a, String b)
{
    sz n = a.len < b.len ? a.len : b.len;
    for (sz i = 0; i < n; i++)
    {
        if (a[i] != b[i]) return a[i] < b[i] ? -1 : 1;
    }
    if (a.len == b.len) return 0;
    return a.len < b.len ? -1 : 1;
}

// Order: level descending, then length descending, then alphabetical
fn bool before(String a, String b)
{
    int la = isogram_level(a);
    int lb = isogram_level(b);
    if (la != lb) return la > lb;
    if (a.len != b.len) return a.len > b.len;
    return compare_str(a, b) < 0;
}

fn void insertion_sort(List{String}* v)
{
    for (sz i = 1; i < v.len(); i++)
    {
        String x = (*v)[i];
        sz j = i;
        while (j > 0 && before(x, (*v)[j - 1]))
        {
            (*v)[j] = (*v)[j - 1];
            j--;
        }
        (*v)[j] = x;
    }
}

// Prints v[from..to) as a Python-style list: ['a', 'b']
fn void print_list(List{String}* v, sz from, sz to)
{
    io::print("[");
    for (sz i = from; i < to; i++)
    {
        if (i > from) io::print(", ");
        io::printf("'%s'", (*v)[i]);
    }
    io::printn("]");
}

fn int main()
{
    String text = (String)file::load_temp("rsc/unixdict.txt")!!;
    List{String} words;
    foreach (word : text.tsplit("\n"))
    {
        String w = word.trim();
        if (w.len == 0) continue;
        words.push(w);
    }

    List{String} isograms;
    foreach (w : words)
    {
        if (isogram_level(w) > 1) isograms.push(w);
    }
    insertion_sort(&isograms);

    // One line per n, from the largest n down
    sz i = 0;
    while (i < isograms.len())
    {
        int n = isogram_level(isograms[i]);
        sz j = i;
        while (j < isograms.len() && isogram_level(isograms[j]) == n) j++;
        io::printf("(%d) %d-isograms: ", (int)(j - i), n);
        print_list(&isograms, i, j);
        i = j;
    }

    List{String} hetero;
    foreach (w : words)
    {
        if (isogram_level(w) == 1 && w.len > 10) hetero.push(w);
    }
    insertion_sort(&hetero);

    io::printn("");
    io::printf("(%d) heterograms with more than 10 chars:\n", (int)hetero.len());
    print_list(&hetero, 0, hetero.len());
    return 0;
}

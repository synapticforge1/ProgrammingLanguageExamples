# Rosetta Code: One of n lines in a file - https://rosettacode.org/wiki/One_of_n_lines_in_a_file
# Transliterated from main_ts.ts (Rosetta Code has no Nu solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# Park-Miller "minstd" generator, the same in every language: state starts at 1.
# Nu closures and defs cannot change outer variables, so the generator is inlined in the loops.
mut state = 1
mut bins = [0 0 0 0 0 0 0 0 0 0]
for _ in 1..1000000 {
    mut choice = 0
    for i in 1..9 {
        $state = ($state * 48271) mod 2147483647
        if ($state mod ($i + 1)) == 0 {
            $choice = $i
        }
    }
    $bins = ($bins | update $choice {|v| $v + 1 })
}
print $"[($bins | each { into string } | str join ', ')]"

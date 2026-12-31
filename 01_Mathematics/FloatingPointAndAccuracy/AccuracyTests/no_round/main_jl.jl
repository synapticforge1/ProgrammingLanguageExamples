# Original example from this collection (not a Rosetta Code task): AccuracyTests/no_round
# Transliterated from main_py.py, with the language's own division and default printing. ../RESULTS.md compares the languages.
function show_all(first, last)
    for n in first:last
        println(n / 9.0)
    end
end

show_all(1, 18)
show_all(56998, 57006)

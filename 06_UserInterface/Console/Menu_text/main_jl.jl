# Rosetta Code: Menu - https://rosettacode.org/wiki/Menu
# Based on the Rosetta Code Julia solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
# Changed: the menu layout, the Exit item and the loop follow main_py.py (same output in every language).
using Printf

function _menu(items)
    print("\n   M E N U\n\n")
    for (ind, item) in enumerate(items)
        @printf "%i: %s\n" ind item
    end
end

_ok(::Any,::Any) = false
function _ok(reply::AbstractString, itemcount)
    n = tryparse(Int, reply)
    return !isnothing(n) && 1 ≤ n ≤ itemcount
end

"Prompt to select an item from the items"
function _selector(items)
    isempty(items) && return ""
    reply = ""
    itemcount = length(items)
    while !_ok(reply, itemcount)
        _menu(items)
        @printf "\nEnter your choice 1 - %d : " itemcount
        flush(stdout)
        eof(stdin) && return "Exit"
        reply = strip(readline())
    end
    return items[parse(Int, reply)]
end

items = ["fee fie", "huff and puff", "mirror mirror", "tick tock", "Exit"]
while true
    item = _selector(items)
    if item == "Exit"
        print("\nGoodbye!\n")
        break
    end
    print("\nYou chose : ", item, "\n")
end

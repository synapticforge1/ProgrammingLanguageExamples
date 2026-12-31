# Rosetta Code: Vogel's approximation method - https://rosettacode.org/wiki/Vogel's_approximation_method
# Transliterated from main_py.py. The Rosetta Code Julia solution breaks ties differently and prints another allocation (also costing 3100), so the algorithm shared by the other languages is used. Task text: GFDL 1.3. See ATTRIBUTION.md.
supply = [50, 60, 50, 50]
demand = [30, 20, 70, 30, 60]

costs = [
    16 16 13 22 17;
    14 14 13 19 15;
    19 19 20 23 50;
    50 12 50 15 11
]

n_rows = length(supply)
n_cols = length(demand)

row_done = fill(false, n_rows)
col_done = fill(false, n_cols)
results = zeros(Int, n_rows, n_cols)

# penalty, lowest cost and its position (1-based) for row or column j
function diff(j, len, is_row)
    min1 = typemax(Int)
    min2 = min1
    min_p = 0
    for i in 1:len
        done = is_row ? col_done[i] : row_done[i]
        done && continue
        c = is_row ? costs[j, i] : costs[i, j]
        if c < min1
            min2 = min1
            min1 = c
            min_p = i
        elseif c < min2
            min2 = c
        end
    end
    return (min2 - min1, min1, min_p)
end

function max_penalty(len1, len2, is_row)
    md = typemin(Int)
    pc = 0
    pm = 0
    mc = 0
    for i in 1:len1
        done = is_row ? row_done[i] : col_done[i]
        done && continue
        res = diff(i, len2, is_row)
        if res[1] > md
            md = res[1]  # max diff
            pm = i       # pos of max diff
            mc = res[2]  # min cost
            pc = res[3]  # pos of min cost
        end
    end
    return is_row ? (pm, pc, mc, md) : (pc, pm, mc, md)
end

function next_cell()
    res1 = max_penalty(n_rows, n_cols, true)
    res2 = max_penalty(n_cols, n_rows, false)
    if res1[4] == res2[4]
        return res1[3] < res2[3] ? res1 : res2
    end
    return res1[4] > res2[4] ? res2 : res1
end

function main()
    supply_left = sum(supply)
    total_cost = 0
    while supply_left > 0
        cell = next_cell()
        r, c = cell[1], cell[2]
        q = min(demand[c], supply[r])
        demand[c] -= q
        if demand[c] == 0
            col_done[c] = true
        end
        supply[r] -= q
        if supply[r] == 0
            row_done[r] = true
        end
        results[r, c] = q
        supply_left -= q
        total_cost += q * costs[r, c]
    end

    println("    A   B   C   D   E")
    for i in 1:n_rows
        print(Char('W' + i - 1))
        for j in 1:n_cols
            print("  ", lpad(results[i, j], 2))
        end
        println()
    end
    println("\nTotal Cost = ", total_cost)
end

main()

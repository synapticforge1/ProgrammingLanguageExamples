# Rosetta Code: Word search - https://rosettacode.org/wiki/Word_search
# Based on the Rosetta Code Julia solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
# The names and the LetterGrid type follow the RC version; the placement algorithm and the random numbers
# follow the other languages of this folder so that every program prints the same grid.
using Printf

const stepdirections = [[1, 0], [0, 1], [1, 1], [1, -1], [-1, 0], [0, -1], [-1, -1], [-1, 1]]
const nrows    = 10
const ncols    = nrows
const gridsize = nrows * ncols
const minwords = 25
const minwordsize = 3

# Shared generator (same in every language of this example): 32-bit LCG, fixed seed.
const lcgstate = Ref(UInt32(12345))

# Next pseudo-random integer in 0..n-1.
function rnd(n)
    lcgstate[] = lcgstate[] * UInt32(1664525) + UInt32(1013904223)
    return Int((lcgstate[] >> 8) % UInt32(n))
end

function shufflewords!(a)
    for i in length(a):-1:2
        j = rnd(i) + 1
        a[i], a[j] = a[j], a[i]
    end
end

mutable struct LetterGrid
    nattempts::Int
    nrows::Int
    ncols::Int
    cells::Matrix{Char}
    solutions::Vector{String}
    LetterGrid() = new(0, nrows, ncols, fill(' ', nrows, ncols), Vector{String}())
end

function wordmatrix(filename)
    words = String[]
    for line in readlines(filename)
        s = lowercase(strip(line))
        if occursin(r"^[a-z]+$", s) && length(s) >= minwordsize && length(s) <= ncols
            push!(words, s)
        end
    end
    local grid
    for i in 1:100
        shufflewords!(words)
        grid = LetterGrid()
        messagelen = placemessage(grid, "Rosetta Code")
        target = grid.nrows * grid.ncols - messagelen
        cellsfilled = 0
        for word in words
            cellsfilled += tryplaceword(grid, word)
            if cellsfilled == target
                if length(grid.solutions) >= minwords
                    grid.nattempts = i
                    return grid
                end
                break  # grid is full but we didn't pack enough words, start over
            end
        end
    end
    return grid
end

function placemessage(grid, msg)
    msg = uppercase(msg)
    msg = replace(msg, r"[^A-Z]" => "")
    messagelen = length(msg)
    if messagelen > 0 && messagelen < gridsize
        gapsize = gridsize ÷ messagelen
        for i in 0:messagelen-1
            pos = i * gapsize + rnd(gapsize + 1)
            grid.cells[pos ÷ ncols + 1, pos % ncols + 1] = msg[i + 1]
        end
        return messagelen
    end
    return 0
end

function tryplaceword(grid, word)
    randdir = rnd(length(stepdirections))
    randpos = rnd(gridsize)
    for d in 0:length(stepdirections)-1
        dir = stepdirections[(d + randdir) % length(stepdirections) + 1]
        for p in 0:gridsize-1
            pos = (p + randpos) % gridsize
            lettersplaced = trylocation(grid, word, dir, pos)
            if lettersplaced > 0
                return lettersplaced
            end
        end
    end
    return 0
end

function trylocation(grid, word, dir, pos)
    r = pos ÷ ncols
    c = pos % ncols
    len = length(word)
    dc, dr = dir[1], dir[2]

    # check bounds
    if (dc == 1 && len + c > ncols) || (dc == -1 && len - 1 > c) ||
       (dr == 1 && len + r > nrows) || (dr == -1 && len - 1 > r)
        return 0
    end

    # check cells
    rr, cc = r, c
    for i in 1:len
        letter = grid.cells[rr + 1, cc + 1]
        if letter != ' ' && letter != word[i]
            return 0
        end
        cc += dc
        rr += dr
    end

    # place
    rr, cc = r, c
    overlaps = 0
    for i in 1:len
        if grid.cells[rr + 1, cc + 1] == word[i]
            overlaps += 1
        else
            grid.cells[rr + 1, cc + 1] = word[i]
        end
        if i < len
            cc += dc
            rr += dr
        end
    end

    lettersplaced = len - overlaps
    if lettersplaced > 0
        push!(grid.solutions, @sprintf("%-10s (%d,%d)(%d,%d)", word, c, r, cc, rr))
    end
    return lettersplaced
end

function printresult(grid)
    if grid.nattempts == 0
        println("No grid to display")
        return
    end
    size = length(grid.solutions)
    println("Attempts: ", grid.nattempts)
    println("Number of words: ", size)
    println("\n     0  1  2  3  4  5  6  7  8  9\n")
    for r in 1:nrows
        print(r - 1, "   ")
        for c in 1:ncols
            print(" $(grid.cells[r, c]) ")
        end
        println()
    end
    println()
    for i in 1:2:size-1
        println("$(grid.solutions[i])   $(grid.solutions[i + 1])")
    end
    if size % 2 == 1
        println(grid.solutions[size])
    end
end

printresult(wordmatrix("rsc/unixdict.txt"))

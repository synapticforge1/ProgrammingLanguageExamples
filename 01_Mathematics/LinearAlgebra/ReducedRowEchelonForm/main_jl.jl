# Rosetta Code: Reduced row echelon form - https://rosettacode.org/wiki/Reduced_row_echelon_form
# Transliterated from main_py.py (Rosetta Code has no Julia solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
function to_reduced_row_echelon_form!(M)
    lead = 1
    rowCount, columnCount = size(M)
    for r in 1:rowCount
        if lead > columnCount
            return
        end
        i = r
        while M[i, lead] == 0
            i += 1
            if i > rowCount
                i = r
                lead += 1
                if lead > columnCount
                    return
                end
            end
        end
        M[i, :], M[r, :] = M[r, :], M[i, :]
        lv = M[r, lead]
        M[r, :] = [mrx / lv for mrx in M[r, :]]
        for i in 1:rowCount
            if i != r
                lv = M[i, lead]
                M[i, :] = [iv - lv * rv for (rv, iv) in zip(M[r, :], M[i, :])]
            end
        end
        lead += 1
    end
end

mtx = [1.0 2.0 -1.0 -4.0;
       2.0 3.0 -1.0 -11.0;
       -2.0 0.0 -3.0 22.0]
to_reduced_row_echelon_form!(mtx)
# Julia prints a Float64 like Python (1.0, -0.0, -8.0)
for r in 1:size(mtx, 1)
    println("[", join(string.(mtx[r, :]), ", "), "]")
end

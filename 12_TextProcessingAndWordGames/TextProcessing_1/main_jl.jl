# Rosetta Code: Text processing/1 - https://rosettacode.org/wiki/Text_processing/1
# Transliterated from main_py.py (Rosetta Code has no Julia solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
using Printf

# Exact rounding of the double's value to 3 decimals, ties to even (as C's printf does).
function f3(x::Float64)
    @sprintf("%.3f", x)
end

function main()
    grand_total = 0.0
    readings = 0
    date = ""
    run = 0
    max_run = -1
    finish_line = ""

    for line in eachline("rsc/readings.txt")
        fields = split(strip(line))
        isempty(fields) && continue
        date = String(fields[1])
        if length(fields) == 49
            accept = 0
            total = 0.0
            for i in 2:2:length(fields)
                if parse(Int, fields[i + 1]) >= 1
                    accept += 1
                    total += parse(Float64, fields[i])
                    if run > max_run
                        max_run = run
                        finish_line = date
                    end
                    run = 0
                else
                    run += 1
                end
            end
            grand_total += total
            readings += accept
            avg = accept > 0 ? total / accept : 0.0
            println("Line:  ", date, "  Reject: ", lpad(24 - accept, 2), "  Accept: ", lpad(accept, 2),
                    "  Line_tot: ", lpad(f3(total), 7), "  Line_avg: ", lpad(f3(avg), 7))
        else
            println("Line:  ", date, " does not have 49 fields and has been ignored")
        end
    end

    if run > max_run
        max_run = run
        finish_line = date
    end

    average = readings > 0 ? grand_total / readings : 0.0
    println("\nFile     = readings.txt")
    println("Total    = ", lpad(f3(grand_total), 7))
    println("Readings = ", readings)
    println("Average  = ", rpad(f3(average), 7))
    println("\nMaximum run of ", max_run, " consecutive false readings")
    println("ends at line starting with date: ", finish_line)
end

main()

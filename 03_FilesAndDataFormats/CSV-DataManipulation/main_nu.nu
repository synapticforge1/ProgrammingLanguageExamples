# Rosetta Code: CSV data manipulation - https://rosettacode.org/wiki/CSV_data_manipulation
# Based on the Rosetta Code Nu solution (GFDL 1.3), adapted to work in work_nu/ on a copy of rsc/data.csv, write the result as CSV and print it (D82); removal retries (Windows can briefly hold a deleted file). See ATTRIBUTION.md.
# Windows can briefly hold a deleted file, so removal retries.
def remove-work [] {
    for _ in 1..50 {
        try { rm -r -f work_nu }
        if not ("work_nu" | path exists) { return }
        sleep 20ms
    }
    rm -r -f work_nu
}

remove-work
mkdir work_nu
cp rsc/data.csv work_nu/test_in.csv

# Note (Nu 0.118 and later): from csv gives strings, so `into int` comes before `math sum`.
open 'work_nu/test_in.csv' | upsert SUM {|row| $row | values | into int | math sum } | save work_nu/test_out.csv

open --raw work_nu/test_out.csv | str trim | print
remove-work

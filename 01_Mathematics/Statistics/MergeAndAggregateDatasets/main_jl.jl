# Rosetta Code: Merge and aggregate datasets - https://rosettacode.org/wiki/Merge_and_aggregate_datasets
# Adapted from the Rosetta Code Julia solution (GFDL 1.3), updated for the standard library only (no CSV or DataFrames package). See ATTRIBUTION.md.
using Dates, Printf, Statistics

# create tables (vectors of named tuples) from text that is hard coded, so use IOBuffer(String) as input
str_patients = IOBuffer("""PATIENT_ID,LASTNAME
1001,Hopper
4004,Wirth
3003,Kemeny
2002,Gosling
5005,Kurtz
""")
str_visits = IOBuffer("""PATIENT_ID,VISIT_DATE,SCORE
2002,2020-09-10,6.8
1001,2020-09-17,5.5
4004,2020-09-24,8.4
2002,2020-10-08,
1001,,6.6
3003,2020-11-12,
4004,2020-11-05,7.0
1001,2020-11-19,5.3
""")

# an empty field is missing
field(T, s) = isempty(s) ? missing : T === String ? String(s) : parse(T, s)

function read_csv(io, types)
    names = Tuple(Symbol.(split(readline(io), ',')))
    [NamedTuple{names}(Tuple(field.(types, split(line, ',')))) for line in eachline(io)]
end

patients = read_csv(str_patients, [Int, String])
visits = read_csv(str_visits, [Int, Date, Float64])

# merge on PATIENT_ID, using a left join or we lose Kurtz, who has no data
function leftjoin(left, right)
    nodata = (VISIT_DATE = missing, SCORE = missing)
    merged = []
    for l in left
        matches = filter(r -> r.PATIENT_ID == l.PATIENT_ID, right)
        append!(merged, isempty(matches) ? [merge(l, nodata)] : [merge(l, r) for r in matches])
    end
    merged
end
merged = leftjoin(patients, visits)

fnonmissing(a, f, default) = isempty(skipmissing(a)) ? default : f(skipmissing(a))

# group by patient id / last name and then aggregate to get latest visit, sum and mean score
for (id, name) in unique((r.PATIENT_ID, r.LASTNAME) for r in merged)
    df = filter(r -> r.PATIENT_ID == id && r.LASTNAME == name, merged)
    latest_visit = fnonmissing([r.VISIT_DATE for r in df], maximum, "None")
    sum_score = fnonmissing([r.SCORE for r in df], sum, 0.0)
    mean_score = fnonmissing([r.SCORE for r in df], mean, NaN)
    mean_text = isnan(mean_score) ? "nan" : @sprintf("%.1f", mean_score)
    @printf("Patient ID: %d, Last Name: %s, Max Visit Date: %s, Sum Score: %.1f, Mean Score: %s\n",
            id, name, latest_visit, sum_score, mean_text)
end

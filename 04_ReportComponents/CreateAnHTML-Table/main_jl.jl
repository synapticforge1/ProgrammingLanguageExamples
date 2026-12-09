# Rosetta Code: Create an HTML table - https://rosettacode.org/wiki/Create_an_HTML_table
# Based on the Rosetta Code Julia solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
function tag(x::Pair, attr::Pair...)
    t, b = x
    attrstr = join(" $n=\"$p\"" for (n, p) in attr)
    return "<$t$attrstr>$b</$t>"
end

# The random numbers (rand(1000:9999)) are replaced by one fixed table.
data = [4821 7305 1962; 9140 2577 6038; 3316 8891 5724; 7059 1483 9276; 2648 6512 3897]

colnames = split(",X,Y,Z", ',')

header = join(tag(:tr => join(tag(:th => txt) for txt in colnames))) * "\n"
rows   = collect(tag(:tr => tag(:td => i, :style => "font-weight: bold;") * join(tag(:td => data[i, j]) for j in 1:3)) for i in 1:5)
table  = tag(:table => string('\n', header, join(rows, '\n'), '\n'))
println(table)

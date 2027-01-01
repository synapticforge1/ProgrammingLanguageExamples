# Rosetta Code: Runtime evaluation/In an environment - https://rosettacode.org/wiki/Runtime_evaluation/In_an_environment
# Based on the Rosetta Code Julia solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
function evalwithx(expr::Expr, a, b)
    # Warning (security): eval runs any code in its text. Never give it text from outside, such as typed input, a file or a web page.
    a = eval(quote let x = $a; return $expr end end)
    b = eval(quote let x = $b; return $expr end end)
    return b - a
end
evalwithx(expr::AbstractString, a, b) = evalwithx(Meta.parse(expr), a, b)

println(evalwithx("2 ^ x", 3, 5))

# Rosetta Code: Scope modifiers - https://rosettacode.org/wiki/Scope_modifiers
# Based on the Rosetta Code Julia solution (GFDL 1.3), with the Python task's four x lookups added. See ATTRIBUTION.md.
function foo(n)
    x = 0
    for i = 1:n
        local x # introduce a loop-local x
        x = i
    end
    x
end
@assert foo(10) == 0

x = "From global scope"

function outerfunc()
    x = "From scope at outerfunc"

    function scoped_local()
        local x = "scope local"
        return "scoped_local scope gives x = " * x
    end
    println(scoped_local())

    function scoped_nonlocal()
        return "scoped_nonlocal scope gives x = " * x   # the enclosing function's x
    end
    println(scoped_nonlocal())

    function scoped_global()
        global x
        return "scoped_global scope gives x = " * x
    end
    println(scoped_global())

    function scoped_notdefinedlocally()
        return "scoped_notdefinedlocally scope gives x = " * x
    end
    println(scoped_notdefinedlocally())
end

outerfunc()

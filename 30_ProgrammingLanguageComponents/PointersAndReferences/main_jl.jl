# Rosetta Code: Pointers and references - https://rosettacode.org/wiki/Pointers_and_references
# Based on the Rosetta Code Julia solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
mutable struct Cell
    value::Int
end

foo(s) = println(s)

d = Cell(10)
println(d.value)

b = [foo] # a function in an array
b[1]("foo")

var = Ref(3) # a Ref is a pointer-like reference to a value
ptr = var
println("var = $(var[]), *pointer = $(ptr[])")
ptr[] = 42
println("after *pointer = 42: var = $(var[])")
other = Ref(7)
ptr = other
println("pointer rebound to other: *pointer = $(ptr[])")

x = [1, 2, 3, 7]
parr = pointer(x)
xx = unsafe_load(parr, 4)
println("element 4 through an array pointer: $xx")

c = Cell(0)
alias = c
c.value = 5
println("alias of an object sees the change: $(alias.value)")

arr = [1, 2, 3]
same = arr
arr[1] = 99
copied = copy(arr)
arr[2] = 77
println("arr = $(join(arr, " ")), alias = $(join(same, " ")), copy = $(join(copied, " "))")

ptr = nothing
println("pointer is null: $(ptr === nothing)")

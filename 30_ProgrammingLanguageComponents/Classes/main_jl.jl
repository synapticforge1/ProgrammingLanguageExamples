# Rosetta Code: Classes - https://rosettacode.org/wiki/Classes
# Based on the Rosetta Code Julia solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
abstract type Mammal end
habitat(::Mammal) = "planet Earth"

struct Whale <: Mammal
    mass::Float64
    habitat::String
end
Base.show(io::IO, ::Whale) = print(io, "a whale")
habitat(w::Whale) = w.habitat

struct Wolf <: Mammal
    mass::Float64
end
Base.show(io::IO, ::Wolf) = print(io, "a wolf")

arr = [Whale(1000, "ocean"), Wolf(50)]
@assert typeof(arr) == Vector{Mammal}
@assert [habitat(a) for a in arr] == ["ocean", "planet Earth"]

# The shared second class: a population counter, a name, a gender and an age.
const count = Ref(0)  # Population of MyOtherClass objects

struct MyOtherClass
    name::String
    gender::String
    age::String
    function MyOtherClass(name; gender = "Male", age = "-")
        count[] += 1
        new(name, gender, age)
    end
end

person1 = MyOtherClass("John")
println("Name: $(person1.name)\tGender: $(person1.gender)\tAge: $(person1.age)")
println()

person2 = MyOtherClass("Jane"; gender = "Female", age = "23")
println("Name: $(person2.name)\tGender: $(person2.gender)\tAge: $(person2.age)")

# Rosetta Code: Polymorphic copy - https://rosettacode.org/wiki/Polymorphic_copy
# Based on the Rosetta Code Julia solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
# Adapted: the RC abstract type, mutable structs, method dispatch on the type and deepcopy are kept; T, S1 and S2 of
# the shared program replace Jewel, RoseQuartz and Sapphire. Julia has no inheritance from concrete types, so T is
# an abstract type with a concrete TObj, and S1 and S2 are concrete subtypes of it.
abstract type T end

mutable struct TObj <: T
    myValue::String
end

mutable struct S1 <: T
    myValue::String
end

mutable struct S2 <: T
    myValue::String
end

classname(x::T) = string(typeof(x) == TObj ? "T" : typeof(x))
speak(x::T) = println(classname(x), " Hello ", x.myValue)
speak(x::S1) = println(classname(x), " Meow ", x.myValue)
speak(x::S2) = println(classname(x), " Woof ", x.myValue)

function testpolymorphiccopy()
    println("creating initial objects of types S1, S2, and T")
    a = S1("I'm a T.")
    a.myValue = "Green"
    speak(a)

    b = S2("I'm a T.")
    b.myValue = "Blue"
    speak(b)

    u::T = TObj("I'm a T.")
    u.myValue = "Purple"
    speak(u)

    println("Making copy of a as u, colors and types should match")
    u = deepcopy(a)
    speak(u)
    speak(a)
    println("Assigning new color to u, A's color should be unchanged.")
    u.myValue = "Orange"
    speak(u)
    speak(a)

    println("Assigning u to reference same object as b, colors and types should match")
    u = b
    speak(u)
    speak(b)
    println("Assigning new color to u. Since u,b references same object b's color changes as well")
    u.myValue = "Yellow"
    speak(u)
    speak(b)
end

testpolymorphiccopy()

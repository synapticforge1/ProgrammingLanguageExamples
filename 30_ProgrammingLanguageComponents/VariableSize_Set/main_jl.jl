# Rosetta Code: Variable size/Set - https://rosettacode.org/wiki/Variable_size/Set
# Based on the Rosetta Code Julia solution (GFDL 1.3), adapted to the shared variable list. See ATTRIBUTION.md.
types = [Bool, Char, Int8, UInt8, Int16, UInt16, Int32, UInt32, Int64, UInt64]

for t in types
    println("For type ", lpad(t,6), " size is $(sizeof(t)) 8-bit bytes, or ",
        lpad(string(8*sizeof(t)), 2), " bits.")
end

primitive type MyInt24 24 end

println("\nFor the 24-bit user defined type MyInt24, size is ", sizeof(MyInt24), " bytes.")

i = 5
r = '5'
f = 5.0
c = 5im
println("i: ", sizeof(i), " bytes")
println("r: ", sizeof(r), " bytes")
println("f: ", sizeof(f), " bytes")
println("c: ", sizeof(c), " bytes")
iMin = Int8(5)
rMin = UInt8('5')
fMin = Float32(5.0)
cMin = ComplexF32(5im)
println("iMin: ", sizeof(iMin), " bytes")
println("rMin: ", sizeof(rMin), " bytes")
println("fMin: ", sizeof(fMin), " bytes")
println("cMin: ", sizeof(cMin), " bytes")

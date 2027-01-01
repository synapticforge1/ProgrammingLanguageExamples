# Rosetta Code: Object serialization - https://rosettacode.org/wiki/Object_serialization
# Based on the Rosetta Code Julia solution (GFDL 1.3), adapted to the shared test data (Entity and Person; no clock) and to work in work_jl/objects.dat (D82); removal retries (Windows can briefly hold a deleted file). See ATTRIBUTION.md.
using Serialization

abstract type Hello end

struct Entity <: Hello
    name::String
    Entity() = new("Entity")
end

struct Person <: Hello
    name::String
    Person() = new("Cletus")
end

sayhello(hlo) = println(hlo.name)

# Windows can briefly hold a deleted file, so removal retries.
function remove_work()
    for _ in 1:50
        try
            rm("work_jl"; force=true, recursive=true)
        catch
        end
        isdir("work_jl") || return
        sleep(0.02)
    end
end

h1 = Person()
h2 = Entity()

sayhello(h1)
sayhello(h2)

remove_work()
mkpath("work_jl")

fh = open("work_jl/objects.dat", "w")
serialize(fh, h1)
serialize(fh, h2)
close(fh)
println("Serialized...")

fh = open("work_jl/objects.dat", "r")
# Warning (security): loading serialized Julia objects can run code that is in the file. Only load files that this program wrote itself.
hh1 = deserialize(fh)
hh2 = deserialize(fh)
close(fh)
println("Unserialized...")

sayhello(hh1)
sayhello(hh2)
remove_work()

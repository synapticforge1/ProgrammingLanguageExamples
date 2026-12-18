# Rosetta Code: Table creation/Postal addresses - https://rosettacode.org/wiki/Table_creation/Postal_addresses
# Transliterated from main_py.py (the Rosetta Code Julia solution creates a SQLite table and is not used here). Task text: GFDL 1.3. See ATTRIBUTION.md.
# Works in work_jl/ (D82); removal retries (Windows can briefly hold a deleted file).
const RECORD_LENGTH = 127  # 8 bytes id, 2 bytes text length, 117 bytes text

struct Address
    id::UInt64
    name::String
    street::String
    city::String
    state::String
    zip_code::String
end

to_fixed_length(s, n) = rpad(s, n)[1:n]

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
    error("cannot remove work_jl")
end

function write_record(a::Address, file)
    text = to_fixed_length(a.name, 30) * to_fixed_length(a.street, 50) * to_fixed_length(a.city, 25) *
           a.state * to_fixed_length(a.zip_code, 10)
    open(file, "r+") do f
        seek(f, (a.id - 1) * RECORD_LENGTH)
        write(f, hton(a.id))
        write(f, hton(UInt16(length(text))))
        write(f, text)
    end
end

function read_record(file, id)
    open(file, "r") do f
        seek(f, (id - 1) * RECORD_LENGTH)
        id2 = ntoh(read(f, UInt64))
        if id != id2
            println("Database is corrupt")
            exit(1)
        end
        n = ntoh(read(f, UInt16))
        text = String(read(f, n))
        Address(id, rstrip(text[1:30]), rstrip(text[31:80]), rstrip(text[81:105]), text[106:107], rstrip(text[108:end]))
    end
end

function show(a::Address)
    println("Id       : ", a.id)
    println("Name     : ", a.name)
    println("Street   : ", a.street)
    println("City     : ", a.city)
    println("State    : ", a.state)
    println("Zip Code : ", a.zip_code)
    println()
end

remove_work()
mkpath("work_jl")
file = "work_jl/addresses.dat"
touch(file)
addresses = [
    Address(1, "FSF Inc.", "51 Franklin Street", "Boston", "MA", "02110-1301"),
    Address(2, "The White House", "The Oval Office, 1600 Pennsylvania Avenue NW", "Washington", "DC", "20500"),
]
# write the address records to the file
foreach(a -> write_record(a, file), addresses)

# now read them back in reverse order and print them out
for i in 2:-1:1
    show(read_record(file, i))
end
remove_work()

# Rosetta Code: Simple database - https://rosettacode.org/wiki/Simple_database
# Transliterated from main_py.py (Rosetta Code's Julia solution uses a different CSV layout, packages and commands, so it cannot print the shared output). Task text: GFDL 1.3. See ATTRIBUTION.md.
# Works on a copy of rsc/simdb.csv in work_jl/ (D82, removed at the end; removal retries because Windows can briefly hold a deleted file). -h help text and Python's repr quoting rules are not reproduced.
using Dates

const WORK = "work_jl"
const DB = "work_jl/simdb.csv"

mutable struct Args
    command::String
    desc::String
    tag::String
    date::String
    fields::Vector{Tuple{String,String}}
    interactive::Bool
end
Args() = Args("pa", "", "", "", Tuple{String,String}[], false)

# ---- CSV (quotes, doubled quotes, commas) ----
function parse_csv(s::String)
    rows = Vector{Vector{String}}()
    row = String[]
    f = IOBuffer()
    inq = false
    any = false
    cs = collect(s)
    i = 1
    while i <= length(cs)
        c = cs[i]
        if inq
            if c == '"'
                if i < length(cs) && cs[i + 1] == '"'
                    write(f, '"'); i += 1
                else
                    inq = false
                end
            else
                write(f, c)
            end
        elseif c == '"'
            inq = true; any = true
        elseif c == ','
            push!(row, String(take!(f))); any = true
        elseif c == '\n' || c == '\r'
            if c == '\r' && i < length(cs) && cs[i + 1] == '\n'
                i += 1
            end
            t = String(take!(f))
            if any || !isempty(t)
                push!(row, t); push!(rows, row)
            end
            row = String[]; any = false
        else
            write(f, c); any = true
        end
        i += 1
    end
    t = String(take!(f))
    if any || !isempty(t)
        push!(row, t); push!(rows, row)
    end
    return rows
end

function csv_line(row)
    q(f) = occursin(r"[,\"\r\n]", f) ? "\"" * replace(f, "\"" => "\"\"") * "\"" : f
    return join(map(q, row), ",") * "\n"
end

read_rows() = parse_csv(read(DB, String))
fld(r, i) = i <= length(r) ? r[i] : ""

function print_record(r)
    print("\nDate: ", fld(r, 4), "\nTag: ", fld(r, 2), "\nDesc: ", fld(r, 1), "\nFields: ", fld(r, 3), "\n")
end

# ---- commands ----
function do_add(a::Args)
    # a Python dict: a repeated key keeps its first place and takes the last value
    keys = String[]; vals = String[]
    for (k, v) in a.fields
        j = findfirst(==(k), keys)
        if j === nothing
            push!(keys, k); push!(vals, v)
        else
            vals[j] = v
        end
    end
    fields = "{" * join(["'$(keys[i])': '$(vals[i])'" for i in eachindex(keys)], ", ") * "}"
    open(DB, "a") do io
        write(io, csv_line([a.desc, a.tag, fields, a.date]))
    end
    println("Added record to simdb.csv")
end

function do_remove(a::Args)
    if isempty(a.desc)
        println("Error: -d (description) is required to identify the record to remove.")
        return
    end
    if !isfile(DB)
        println("Database not found.")
        return
    end
    write(DB, join([csv_line(r) for r in read_rows() if r[1] != a.desc]))
    println("Removed records matching \"", a.desc, "\"")
end

function do_pl()
    if !isfile(DB)
        println("Database empty or not found.")
        return
    end
    rows = read_rows()
    if isempty(rows)
        println("No records found.")
    else
        print_record(rows[end])
    end
end

function do_pt(a::Args)
    if isempty(a.tag)
        println("Error: -t (tag) is required for this command.")
        return
    end
    if !isfile(DB)
        println("Database not found.")
        return
    end
    for r in read_rows()
        if length(r) > 1 && r[2] == a.tag
            print_record(r)
        end
    end
end

function do_pa()
    if !isfile(DB)
        println("Database not found.")
        return
    end
    recs = [r for r in read_rows() if length(r) >= 4]
    if isempty(recs)
        println("No records to display.")
        return
    end
    for r in sort(recs; by = r -> r[4], alg = MergeSort) # MergeSort is stable
        print_record(r)
    end
end

# returns false when the session should end
function run_logic(a::Args)
    if a.command == "exit"
        println("Exiting...")
        return false
    elseif a.command == "add"
        if isempty(a.date)
            n = now(UTC)
            a.date = Dates.format(n, "yyyy-mm-ddTHH:MM:SS") * "." * lpad(Dates.millisecond(n) * 1000, 6, '0') * "+00:00"
        end
        do_add(a)
    elseif a.command == "remove"
        do_remove(a)
    elseif a.command == "pl"
        do_pl()
    elseif a.command == "pt"
        do_pt(a)
    elseif a.command == "pa"
        do_pa()
    end
    return true
end

function parse_args(t::Vector{String})
    a = Args()
    have = false
    i = 1
    while i <= length(t)
        s = t[i]
        if s == "-d" || s == "--description"
            i + 1 > length(t) && return nothing
            a.desc = t[i += 1]
        elseif s == "-t" || s == "--tag"
            i + 1 > length(t) && return nothing
            a.tag = t[i += 1]
        elseif s == "-D" || s == "--date"
            i + 1 > length(t) && return nothing
            a.date = t[i += 1]
        elseif s == "-f" || s == "--field"
            i + 2 > length(t) && return nothing
            push!(a.fields, (t[i + 1], t[i + 2]))
            i += 2
        elseif s == "-i" || s == "--interactive"
            a.interactive = true
        elseif s in ("add", "remove", "pl", "pt", "pa", "exit")
            have && return nothing
            a.command = s; have = true
        else
            return nothing
        end
        i += 1
    end
    return a
end

# shlex.split: whitespace, 'single' and "double" quotes
function shlex(s::AbstractString)
    res = String[]
    cur = IOBuffer()
    in_tok = false
    q = '\0'
    for c in s
        if q != '\0'
            c == q ? (q = '\0') : write(cur, c)
        elseif c == '\'' || c == '"'
            q = c; in_tok = true
        elseif c == ' ' || c == '\t'
            if in_tok
                push!(res, String(take!(cur))); in_tok = false
            end
        else
            write(cur, c); in_tok = true
        end
    end
    in_tok && push!(res, String(take!(cur)))
    return res
end

function start_interactive()
    println("--- SimDB Interactive Mode (Type 'exit' to quit) ---")
    while true
        print("\nsimdb> ")
        flush(stdout)
        eof(stdin) && break
        line = strip(readline(stdin))
        isempty(line) && continue
        a = parse_args(shlex(line))
        if a === nothing
            println(stderr, "simdb: invalid arguments")
            continue
        end
        run_logic(a) || break
    end
end

function remove_work()
    for _ in 1:50
        try
            rm(WORK; recursive = true, force = true)
        catch
        end
        there = try ispath(WORK) catch; true end
        there || return
        sleep(0.02)
    end
    rm(WORK; recursive = true, force = true)
end

function main()
    remove_work()
    mkpath(WORK)
    cp("rsc/simdb.csv", DB)
    a = parse_args(String.(ARGS))
    if a !== nothing
        a.interactive ? start_interactive() : run_logic(a)
    end
    remove_work()
end

main()

# This file was formerly a part of Julia. License is MIT: https://julialang.org/license
# Changed (D99): the part that sent results to a web server is removed.

import Printf
import Random
import Statistics
import Base.Sys

const mintrials = 5
const mintime = 2000.0
print_output = isempty(ARGS)

macro output_timings(t,name,desc,group)
    t = esc(t)
    name = esc(name)
    desc = esc(desc)
    group = esc(group)
    quote
        if print_output
            Printf.@printf "julia,%s,%f,%f,%f,%f\n" $name minimum($t) maximum($t) Statistics.mean($t) Statistics.std($t)
        end
        GC.gc()
    end
end

macro timeit(ex,name,desc,group...)
    quote
        let
            t = Float64[]
            tot = 0.0
            i = 0
            while i < mintrials || tot < mintime
                e = 1000*(@elapsed $(esc(ex)))
                tot += e
                if i > 0
                    # warm up on first iteration
                    push!(t, e)
                end
                i += 1
            end
            @output_timings t $(esc(name)) $(esc(desc)) $(esc(group))
        end
    end
end

macro timeit_init(ex,init,name,desc,group...)
    quote
        t = zeros(mintrials)
        for i=0:mintrials
            $(esc(init))
            e = 1000*(@elapsed $(esc(ex)))
            if i > 0
                # warm up on first iteration
                t[i] = e
            end
        end
        @output_timings t $(esc(name)) $(esc(desc)) $(esc(group))
    end
end

function maxrss(name)
    # FIXME: call uv_getrusage instead here
    @static if (Sys.islinux())
        rus = Vector{Int64}(uninitialized, div(144,8))
        fill!(rus, 0x0)
        res = ccall(:getrusage, Int32, (Int32, Ptr{Cvoid}), 0, rus)
        if res == 0
            mx = rus[5]/1024
            Printf.@printf "julia,%s.mem,%f,%f,%f,%f\n" name mx mx mx 0
        end
    end
end


# seed rng for more consistent timings
if VERSION >= v"0.7.0"
    Random.seed!(1776)
else
    srand(1776)
end

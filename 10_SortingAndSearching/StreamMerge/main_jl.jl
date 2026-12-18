# Rosetta Code: Stream merge - https://rosettacode.org/wiki/Stream_merge
# Adapted from the Rosetta Code Julia solution (GFDL 1.3), generalised from two character streams to three word streams for the shared test data; the buffered-item merge loop is kept. See ATTRIBUTION.md.
# Merge sorted word streams (one word per line), keeping one buffered item per stream.
function merge(streams...)
    bufs = Union{Nothing,String}[eof(s) ? nothing : readline(s) for s in streams]
    while any(!isnothing, bufs)
        best = 0
        for i in eachindex(bufs)
            isnothing(bufs[i]) && continue
            if best == 0 || bufs[i] <= bufs[best]
                best = i
            end
        end
        for i in eachindex(bufs)   # first stream holding the smallest item wins ties
            if !isnothing(bufs[i]) && bufs[i] == bufs[best]
                best = i
                break
            end
        end
        println(bufs[best])
        bufs[best] = eof(streams[best]) ? nothing : readline(streams[best])
    end
end

const buf1 = IOBuffer("ant\ncat\nemu\nhen\n")
const buf2 = IOBuffer("bee\ncat\ndog\nhen\nowl\n")
const buf3 = IOBuffer("ape\nbat\ndog\nfox\nyak\n")

merge(buf1, buf2, buf3)

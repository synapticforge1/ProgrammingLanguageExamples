# Rosetta Code: Variable-length quantity - https://rosettacode.org/wiki/Variable-length_quantity
# Based on the Rosetta Code Julia solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
using Printf

mutable struct VLQ
	quant::Vector{UInt8}
end

function VLQ(n::T) where T <: Integer
	quant = UInt8.(digits(n, base = 128))
	@inbounds for i in 2:lastindex(quant)
		quant[i] |= 0x80
	end
	VLQ(reverse(quant))
end

import Base.UInt64
function Base.UInt64(vlq::VLQ)
	quant = reverse(vlq.quant)
	n = popfirst!(quant)
	p = one(UInt64)
	for i in quant
		p *= 0x80
		n += p * (i & 0x7f)
	end
	return n
end

# Printing for the shared output: octets as groups of eight bits joined by '_'.
octetbits(b) = string(b & 0xff, base = 2, pad = 8)

function binstring(n)
	count = max(1, cld(ndigits(n, base = 2), 8))
	join((octetbits((n >> (8 * i)) & 0xff) for i in count-1:-1:0), "_")
end

# Most significant group first, continuation flag set on all but the first octet.
vlqstring(q) = join((octetbits((b & 0x7f) | (i > 1 ? 0x80 : 0x00)) for (i, b) in enumerate(q)), "_")

const test = [254, 255, 256, 257, 65534, 65535, 65536, 65537, 0x200000, 0x1fffff]

for i in test
	vlq = VLQ(i)
	j = UInt(vlq)
	@printf "int: %7d bin: %26s vlq: %35s vlq->int: %7d\n" i binstring(i) vlqstring(vlq.quant) j
end

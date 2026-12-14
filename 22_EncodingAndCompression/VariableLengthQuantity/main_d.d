// Rosetta Code: Variable-length quantity - https://rosettacode.org/wiki/Variable-length_quantity
// Based on the Rosetta Code D solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
import std.stdio, std.string, std.algorithm, std.array, std.range;

/// Variable length quantity (unsigned long, max 63-bit).
struct VLQ {
    ulong value;

    // This allows VLQ to work like an ulong.
    alias value this;

    uint extract(in ubyte[] v) pure
    in {
        assert(v.length > 0);
    } do {
        immutable limit = min(v.length - 1, 8);
        ulong t = 0;
        size_t idx = 0;
        while ((idx < limit) && ((v[idx] & 0x80) > 0))
            t = (t << 7) | (0x7f & v[idx++]);
        if (idx > limit)
            throw new Exception(
                "Too large for ulong or invalid format.");
        else
            value = (t << 7) | v[idx];
        return cast(uint) idx + 1;
   }

    VLQ from(in ubyte[] v) pure {
        extract(v);
        return this;
    }

    @property ubyte[] toVLQ() const pure {
        ubyte[] v = [cast(ubyte)(0x7f & value)];
        for (ulong k = value >>> 7; k > 0; k >>>= 7)
            v ~= cast(ubyte)((k & 0x7f) | 0x80);
        if (v.length > 9)
            throw new Exception("Too large value.");
        v.reverse();
        return v;
    }
}

// Printing for the shared output: octets as groups of eight bits joined by '_'.
string octetBits(uint b) {
    return format("%08b", b & 0xFF);
}

string binString(ulong x) {
    size_t n = 1;
    while (n < 8 && (x >> (8 * n)) != 0) n++;
    string[] parts;
    for (int i = cast(int)n - 1; i >= 0; i--)
        parts ~= octetBits(cast(uint)((x >> (8 * i)) & 255));
    return parts.join("_");
}

// Most significant group first, continuation flag set on all but the first octet.
string vlqString(in ubyte[] v) {
    string[] parts;
    foreach (i, b; v)
        parts ~= octetBits((b & 0x7F) | (i > 0 ? 0x80 : 0));
    return parts.join("_");
}

void main() {
    foreach (n; [254, 255, 256, 257, 65534, 65535, 65536, 65537, 0x200000, 0x1fffff]) {
        auto v = VLQ(n);
        auto seq = v.toVLQ;
        auto back = VLQ().from(seq);
        writefln("int: %7d bin: %26s vlq: %35s vlq->int: %7d", v.value, binString(v.value), vlqString(seq), back.value);
    }
}

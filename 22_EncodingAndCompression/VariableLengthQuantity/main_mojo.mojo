# Rosetta Code: Variable-length quantity - https://rosettacode.org/wiki/Variable-length_quantity
# Transliterated from main_py.py (Rosetta Code has no Mojo solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# /// end-conda-script
# Mojo has no str.rjust or format specs, so the %7i / %26s / %35s padding is done by hand (lpad).


def reverse(s: String) -> String:
    var b = s.as_bytes()
    var out = List[UInt8]()
    for i in range(len(b) - 1, -1, -1):
        out.append(b[i])
    return String(unsafe_from_utf8=out)


def binary(n: Int) -> String:
    var b = bin(n)  # "0b101"
    return String(b[byte=2:])


def lpad(s: String, width: Int) -> String:
    var r = s
    var k = s.byte_length()
    while k < width:
        r = " " + r
        k += 1
    return r


def tobits(n: Int, group: Int, sep: String, pad: Bool) -> String:
    var bits = reverse(binary(n))
    var chunks = List[String]()
    if pad:
        var width = ((group + bits.byte_length() - 1) // group) * group
        var padded = binary(n)
        while padded.byte_length() < width:
            padded = "0" + padded
        var rb = reverse(padded)
        var i = 0
        while i < width:
            chunks.append(String(rb[byte=i : i + group]))
            i += group
        var answer = reverse(sep.join(chunks))
        for _ in range(sep.byte_length() - 1):
            answer = "0" + answer
        return answer
    var i = 0
    var total = bits.byte_length()
    while i < total:
        var e = i + group
        if e > total:
            e = total
        chunks.append(String(bits[byte=i:e]))
        i += group
    return reverse(sep.join(chunks))


def tovlq(n: Int) -> String:
    return tobits(n, 7, "1_", True)


def toint(vlq: String) raises -> Int:
    var parts = vlq.split("_1")
    var joined = String()
    for p in parts:
        joined += String(p)
    return atol(joined, 2)


def main() raises:
    var nums: List[Int] = [
        254, 255, 256, 257, -2 + (1 << 16), -1 + (1 << 16), 1 << 16, 1 + (1 << 16), 0x200000, 0x1FFFFF
    ]
    for n in nums:
        print(
            "int: " + lpad(String(n), 7)
            + " bin: " + lpad(tobits(n, 8, "_", True), 26)
            + " vlq: " + lpad(tovlq(n), 35)
            + " vlq->int: " + lpad(String(toint(tovlq(n))), 7)
        )

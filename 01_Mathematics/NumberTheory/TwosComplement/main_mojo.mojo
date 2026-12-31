# Rosetta Code: Two's complement - https://rosettacode.org/wiki/Two's_complement
# Transliterated from main_py.py (Rosetta Code has no Mojo solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# /// end-conda-script
# Mojo's Int is 64 bits wide, so every value is masked to 32 bits.
comptime mask = 0xFFFFFFFF


def bits(x: Int) -> String:
    var s = String()
    for i in range(31, -1, -1):
        if ((x >> i) & 1) == 1:
            s += "1"
        else:
            s += "0"
    return s


def main():
    var values: List[Int] = [0, 1, -1, 42, -42, 2147483647, -2147483648]
    for n in values:
        var b = n & mask
        var flipped = b ^ mask
        var plus_one = (flipped + 1) & mask
        var result = plus_one
        if plus_one >= 0x80000000:
            result = plus_one - 0x100000000
        print("n=" + String(n) + " bits=" + bits(b) + " flipped=" + bits(flipped) + " plus_one=" + bits(plus_one) + " result=" + String(result))

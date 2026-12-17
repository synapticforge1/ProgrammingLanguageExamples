# Rosetta Code: RSA code - https://rosettacode.org/wiki/RSA_code
# Transliterated from main_py.py (Rosetta Code has no Mojo solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# /// end-conda-script
# Mojo has no big integer type. The key is 142 bits, so numbers are UInt256 (Scalar[DType.uint256]); a product of
# two would overflow, so mul_mod multiplies by shifting and adding, keeping every value below 2n.

comptime U256 = Scalar[DType.uint256]
comptime HEX = "0123456789abcdef"


def mul_mod(a: U256, b: U256, n: U256) -> U256:
    var result: U256 = 0
    var x = a % n
    var y = b
    while y > 0:
        if y & 1 == 1:
            result = (result + x) % n
        x = (x << 1) % n
        y >>= 1
    return result


def pow_mod(base: U256, exp: U256, n: U256) -> U256:
    var result: U256 = 1
    var b = base % n
    var e = exp
    while e > 0:
        if e & 1 == 1:
            result = mul_mod(result, b, n)
        b = mul_mod(b, b, n)
        e >>= 1
    return result


def show(label: String, value: String):
    print(label + " " * (24 - label.byte_length()), value)


def main() raises:
    var n: U256 = 9516311845790656153499716760847001433441357  # p*q = modulus
    var e: U256 = 65537
    var d: U256 = 5617843187844953170308463622230283376298685

    var message = "Rosetta Code!"
    show("message", message)

    var hex_data = String()
    var plain_text: U256 = 0
    for ch in message.as_bytes():
        hex_data += String(HEX[byte=Int(ch >> 4) : Int(ch >> 4) + 1])
        hex_data += String(HEX[byte=Int(ch & 15) : Int(ch & 15) + 1])
        plain_text = (plain_text << 8) | U256(ch)
    show("hex data", "b'" + hex_data + "'")
    show("plain text integer", String(plain_text))

    if plain_text > n:
        raise Error("plain text too large for key")

    var encrypted_text = pow_mod(plain_text, e, n)
    show("encrypted text integer", String(encrypted_text))

    var decrypted_text = pow_mod(encrypted_text, d, n)
    show("decrypted text integer", String(decrypted_text))

    var bytes = List[UInt8]()
    var cur = decrypted_text
    while cur > 0:
        bytes.append(UInt8(cur & 255))
        cur >>= 8
    bytes.reverse()
    show("message", String(unsafe_from_utf8=bytes))

# Rosetta Code: Chaocipher - https://rosettacode.org/wiki/Chaocipher
# Transliterated from main_py.py (Rosetta Code has no Mojo solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# /// end-conda-script


def correct_case(s: String) -> String:
    var out = String()
    for b in s.as_bytes():
        var c = Int(b)
        if c >= 97 and c <= 122:
            c -= 32
        if c >= 65 and c <= 90:
            out += chr(c)
    return out


def permu(alp: String, num: Int) -> String:
    return String(alp[byte=num:]) + String(alp[byte=0:num])


def rotate_wheels(lalph: String, ralph: String, key: String) -> List[String]:
    var newin = ralph.find(key)
    return [permu(lalph, newin), permu(ralph, newin)]


def scramble_wheels(lalph: String, ralph: String) -> List[String]:
    var l = (
        String(lalph[byte=0:1])
        + String(lalph[byte=2:14])
        + String(lalph[byte=1:2])
        + String(lalph[byte=14:])
    )
    var r = (
        String(ralph[byte=1:3])
        + String(ralph[byte=4:15])
        + String(ralph[byte=3:4])
        + String(ralph[byte=15:])
        + String(ralph[byte=0:1])
    )
    return [l, r]


def do_chao(
    msg_in: String, lalpha: String, ralpha: String, en: Int, show: Int
) -> String:
    var msg = correct_case(msg_in)
    var out = String()
    var lv = lalpha
    var rv = ralpha
    if show == 1:
        print("=" * 54)
        print("          left:" + " " * 21 + "right: ")
        print("=" * 54)
        print(lv, rv)
        print()
    for b in msg.as_bytes():
        var L = chr(Int(b))
        if en == 1:
            var w = rotate_wheels(lv, rv, L)
            lv = w[0].copy()
            rv = w[1].copy()
            out += String(lv[byte=0:1])
        else:
            var w = rotate_wheels(rv, lv, L)
            rv = w[0].copy()
            lv = w[1].copy()
            out += String(rv[byte=0:1])
        var s = scramble_wheels(lv, rv)
        lv = s[0].copy()
        rv = s[1].copy()
        if show == 1:
            print(lv, rv)
    return out


def main() raises:
    var lalpha = "HXUCZVAMDSLKPEFJRIGTWOBNYQ"
    var ralpha = "PTLNBQDEOYSFAVZKGJRIHWXUMC"
    var msg = "WELLDONEISBETTERTHANWELLSAID"
    print("L: " + lalpha)
    print("R: " + ralpha)
    print("I: " + msg)
    var cipher = do_chao(msg, lalpha, ralpha, 1, 0)
    print("O: " + cipher)
    print()
    _ = do_chao(msg, lalpha, ralpha, 1, 1)
    print()
    print("D: " + do_chao(cipher, lalpha, ralpha, 0, 0))

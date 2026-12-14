# Rosetta Code: Chaocipher - https://rosettacode.org/wiki/Chaocipher
# Existing Python version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
# Changed (D5): permu no longer reverses the prefix (RC rotates by moving the prefix to the end unchanged); added the decryption round trip (D line).

def do_chao(msg, lalpha, ralpha, en=1, show=0):
    msg = correct_case(msg)
    out = ""
    lalpha_var = lalpha
    ralpha_var = ralpha
    if show == 1:
        print("=" * 54)
        print("          left:" + " " * 21 + "right: ")
        print("=" * 54)
        print(f"{lalpha_var} {ralpha_var}\n")
    
    for L in msg:
        if en == 1:
            lalpha_var, ralpha_var = rotate_wheels(lalpha_var, ralpha_var, L)
            out += lalpha_var[0]
        else:
            ralpha_var, lalpha_var = rotate_wheels(ralpha_var, lalpha_var, L)
            out += ralpha_var[0]
        
        lalpha_var, ralpha_var = scramble_wheels(lalpha_var, ralpha_var)
        if show == 1:
            print(f"{lalpha_var} {ralpha_var}")
    
    return out

def correct_case(string):
    return ''.join(filter(str.isalpha, string.upper()))

def rotate_wheels(lalph, ralph, key):
    newin = ralph.index(key)
    return permu(lalph, newin), permu(ralph, newin)

def permu(alp, num):
    return alp[num:] + alp[:num]

def scramble_wheels(lalph, ralph):
    lalph_var = lalph[0] + lalph[2:14] + lalph[1] + lalph[14:]
    ralph_var = ralph[1:3] + ralph[4:15] + ralph[3] + ralph[15:] + ralph[0]
    return lalph_var, ralph_var

if __name__ == "__main__":
    lalpha = "HXUCZVAMDSLKPEFJRIGTWOBNYQ"
    ralpha = "PTLNBQDEOYSFAVZKGJRIHWXUMC"
    msg = "WELLDONEISBETTERTHANWELLSAID"
    print(f"L: {lalpha}")
    print(f"R: {ralpha}")
    print(f"I: {msg}")
    cipher = do_chao(msg, lalpha, ralpha, 1, 0)
    print(f"O: {cipher}\n")
    do_chao(msg, lalpha, ralpha, 1, 1)
    print()
    print(f"D: {do_chao(cipher, lalpha, ralpha, 0, 0)}")


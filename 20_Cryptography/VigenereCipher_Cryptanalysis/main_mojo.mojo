# Rosetta Code: Vigenère cipher/Cryptanalysis - https://rosettacode.org/wiki/Vigen%C3%A8re_cipher/Cryptanalysis
# Transliterated from main_py.py (Rosetta Code has no Mojo solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# /// end-conda-script

comptime NCHARS = 26


# (letter index, count) pairs for A-Z
def frequency(input: List[Int]) -> List[List[Int]]:
    var result: List[List[Int]] = []
    for i in range(NCHARS):
        result.append([i, 0])
    for c in input:
        result[c][1] += 1
    return result^


def by_count_asc(a: List[Int], b: List[Int]) -> Bool:
    return a[1] < b[1]


def by_count_desc(a: List[Int], b: List[Int]) -> Bool:
    return a[1] > b[1]


def vigenere_decrypt(target_freqs: List[Float64], text: String) -> Tuple[String, String]:
    var sorted_targets = target_freqs.copy()
    sort(sorted_targets)

    var cleaned: List[Int] = []
    for b in text.upper().as_bytes():
        if b >= 65 and b <= 90:
            cleaned.append(Int(b) - 65)

    var best_len = 0
    var best_corr = -100.0

    # Assume that if there are less than 20 characters
    # per column, the key's too long to guess
    for i in range(2, len(cleaned) // 20):
        var pieces: List[List[Int]] = []
        for _ in range(i):
            pieces.append([])
        for j in range(len(cleaned)):
            pieces[j % i].append(cleaned[j])

        # The correlation seems to increase for smaller
        # pieces/longer keys, so weigh against them a little
        var total = 0.0
        for p in pieces:
            var freq = frequency(p)
            sort[stable=True](freq, cmp_fn=by_count_asc)
            var corr = 0.0
            for k in range(len(freq)):
                corr += Float64(freq[k][1]) * sorted_targets[k]
            total += corr
        var corr = -0.5 * Float64(i) + total

        if corr > best_corr:
            best_len = i
            best_corr = corr

    if best_len == 0:
        return ("Text is too short to analyze", String(""))

    var pieces: List[List[Int]] = []
    for _ in range(best_len):
        pieces.append([])
    for i in range(len(cleaned)):
        pieces[i % best_len].append(cleaned[i])

    var key_codes: List[Int] = []
    for p in pieces:
        var fr = frequency(p)
        sort[stable=True](fr, cmp_fn=by_count_desc)

        var m = 0
        var max_corr = 0.0
        for j in range(NCHARS):
            var corr = 0.0
            for frc in fr:
                var d = (frc[0] - j + NCHARS) % NCHARS
                corr += Float64(frc[1]) * target_freqs[d]
            if corr > max_corr:
                m = j
                max_corr = corr
        key_codes.append(m)

    var key = String()
    for m in key_codes:
        key += chr(m + 65)
    var out = String()
    for i in range(len(cleaned)):
        out += chr((cleaned[i] - key_codes[i % best_len] + NCHARS) % NCHARS + 65)
    return (key, out)


def main() raises:
    var encoded = String("""
        MOMUD EKAPV TQEFM OEVHP AJMII CDCTI FGYAG JSPXY ALUYM NSMYH
        VUXJE LEPXJ FXGCM JHKDZ RYICU HYPUS PGIGM OIYHF WHTCQ KMLRD
        ITLXZ LJFVQ GHOLW CUHLO MDSOE KTALU VYLNZ RFGBX PHVGA LWQIS
        FGRPH JOOFW GUBYI LAPLA LCAFA AMKLG CETDW VOELJ IKGJB XPHVG
        ALWQC SNWBU BYHCU HKOCE XJEYK BQKVY KIIEH GRLGH XEOLW AWFOJ
        ILOVV RHPKD WIHKN ATUHN VRYAQ DIVHX FHRZV QWMWV LGSHN NLVZS
        JLAKI FHXUF XJLXM TBLQV RXXHR FZXGV LRAJI EXPRV OSMNP KEPDT
        LPRWM JAZPK LQUZA ALGZX GVLKL GJTUI ITDSU REZXJ ERXZS HMPST
        MTEOE PAPJH SMFNB YVQUZ AALGA YDNMP AQOWT UHDBV TSMUE UIMVH
        QGVRW AEFSP EMPVE PKXZY WLKJA GWALT VYYOB YIXOK IHPDS EVLEV
        RVSGB JOGYW FHKBL GLXYA MVKIS KIEHY IMAPX UOISK PVAGN MZHPW
        TTZPV XFCCD TUHJH WLAPF YULTB UXJLN SIJVV YOVDJ SOLXG TGRVO
        SFRII CTMKO JFCQF KTINQ BWVHG TENLH HOGCS PSFPV GJOKM SIFPR
        ZPAAS ATPTZ FTPPD PORRF TAXZP KALQA WMIUD BWNCT LEFKO ZQDLX
        BUXJL ASIMR PNMBF ZCYLV WAPVF QRHZV ZGZEF KBYIO OFXYE VOWGB
        BXVCB XBAWG LQKCM ICRRX MACUO IKHQU AJEGL OIJHH XPVZW JEWBA
        FWAML ZZRXJ EKAHV FASMU LVVUT TGK
""")

    var english_frequences: List[Float64] = [
        0.08167, 0.01492, 0.02782, 0.04253, 0.12702, 0.02228, 0.02015,
        0.06094, 0.06966, 0.00153, 0.00772, 0.04025, 0.02406, 0.06749,
        0.07507, 0.01929, 0.00095, 0.05987, 0.06327, 0.09056, 0.02758,
        0.00978, 0.02360, 0.00150, 0.01974, 0.00074]

    var res = vigenere_decrypt(english_frequences, encoded)
    print("Key:", res[0])
    print("\nText:", res[1])

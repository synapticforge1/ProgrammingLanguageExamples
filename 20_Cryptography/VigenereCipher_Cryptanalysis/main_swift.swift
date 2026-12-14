// Rosetta Code: Vigenère cipher/Cryptanalysis - https://rosettacode.org/wiki/Vigen%C3%A8re_cipher/Cryptanalysis
// Transliterated from main_go.go (Rosetta Code has no Swift solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
let encoded =
    "MOMUD EKAPV TQEFM OEVHP AJMII CDCTI FGYAG JSPXY ALUYM NSMYH" +
    "VUXJE LEPXJ FXGCM JHKDZ RYICU HYPUS PGIGM OIYHF WHTCQ KMLRD" +
    "ITLXZ LJFVQ GHOLW CUHLO MDSOE KTALU VYLNZ RFGBX PHVGA LWQIS" +
    "FGRPH JOOFW GUBYI LAPLA LCAFA AMKLG CETDW VOELJ IKGJB XPHVG" +
    "ALWQC SNWBU BYHCU HKOCE XJEYK BQKVY KIIEH GRLGH XEOLW AWFOJ" +
    "ILOVV RHPKD WIHKN ATUHN VRYAQ DIVHX FHRZV QWMWV LGSHN NLVZS" +
    "JLAKI FHXUF XJLXM TBLQV RXXHR FZXGV LRAJI EXPRV OSMNP KEPDT" +
    "LPRWM JAZPK LQUZA ALGZX GVLKL GJTUI ITDSU REZXJ ERXZS HMPST" +
    "MTEOE PAPJH SMFNB YVQUZ AALGA YDNMP AQOWT UHDBV TSMUE UIMVH" +
    "QGVRW AEFSP EMPVE PKXZY WLKJA GWALT VYYOB YIXOK IHPDS EVLEV" +
    "RVSGB JOGYW FHKBL GLXYA MVKIS KIEHY IMAPX UOISK PVAGN MZHPW" +
    "TTZPV XFCCD TUHJH WLAPF YULTB UXJLN SIJVV YOVDJ SOLXG TGRVO" +
    "SFRII CTMKO JFCQF KTINQ BWVHG TENLH HOGCS PSFPV GJOKM SIFPR" +
    "ZPAAS ATPTZ FTPPD PORRF TAXZP KALQA WMIUD BWNCT LEFKO ZQDLX" +
    "BUXJL ASIMR PNMBF ZCYLV WAPVF QRHZV ZGZEF KBYIO OFXYE VOWGB" +
    "BXVCB XBAWG LQKCM ICRRX MACUO IKHQU AJEGL OIJHH XPVZW JEWBA" +
    "FWAML ZZRXJ EKAHV FASMU LVVUT TGK"

let freq: [Double] = [
    0.08167, 0.01492, 0.02782, 0.04253, 0.12702, 0.02228, 0.02015,
    0.06094, 0.06966, 0.00153, 0.00772, 0.04025, 0.02406, 0.06749,
    0.07507, 0.01929, 0.00095, 0.05987, 0.06327, 0.09056, 0.02758,
    0.00978, 0.02360, 0.00150, 0.01974, 0.00074,
]

func sum(_ a: [Double]) -> Double {
    var s = 0.0
    for f in a {
        s += f
    }
    return s
}

func bestMatch(_ a: [Double]) -> Int {
    let s = sum(a)
    var bestFit = 1e100
    var bestRotate = 0
    for rotate in 0..<26 {
        var fit = 0.0
        for i in 0..<26 {
            let d = a[(i + rotate) % 26] / s - freq[i]
            fit += d * d / freq[i]
        }
        if fit < bestFit {
            bestFit = fit
            bestRotate = rotate
        }
    }
    return bestRotate
}

func freqEveryNth(_ msg: [Int], _ key: inout [UInt8]) -> Double {
    let l = msg.count
    let interval = key.count
    var out = [Double](repeating: 0.0, count: 26)
    var accu = [Double](repeating: 0.0, count: 26)
    for j in 0..<interval {
        for k in 0..<26 {
            out[k] = 0.0
        }
        var i = j
        while i < l {
            out[msg[i]] += 1
            i += interval
        }
        let rot = bestMatch(out)
        key[j] = UInt8(rot + 65)
        for i in 0..<26 {
            accu[i] += out[(i + rot) % 26]
        }
    }
    let s = sum(accu)
    var ret = 0.0
    for i in 0..<26 {
        let d = accu[i] / s - freq[i]
        ret += d * d / freq[i]
    }
    return ret
}

func decrypt(_ text: [UInt8], _ key: [UInt8]) -> String {
    var res = [UInt8]()
    var ki = 0
    for c in text {
        if c < 65 || c > 90 {
            continue
        }
        let ci = (Int(c) - Int(key[ki]) + 26) % 26
        res.append(UInt8(ci + 65))
        ki = (ki + 1) % key.count
    }
    return String(decoding: res, as: UTF8.self)
}

let enc = Array(encoded.utf8.filter { $0 != 32 })
let txt = enc.map { Int($0) - 65 }
var bestFit = 1e100
var bestKey = [UInt8]()
for j in 1...26 {
    var key = [UInt8](repeating: 0, count: j)
    let fit = freqEveryNth(txt, &key)
    if fit < bestFit {
        bestFit = fit
        bestKey = key
    }
}
print("Key: \(String(decoding: bestKey, as: UTF8.self))")
print("\nText: \(decrypt(enc, bestKey))")

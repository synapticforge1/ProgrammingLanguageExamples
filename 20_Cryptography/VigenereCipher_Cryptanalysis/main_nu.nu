# Rosetta Code: Vigenère cipher/Cryptanalysis - https://rosettacode.org/wiki/Vigen%C3%A8re_cipher/Cryptanalysis
# Transliterated from main_go.go (Rosetta Code has no Nu solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
let encoded = [
    "MOMUD EKAPV TQEFM OEVHP AJMII CDCTI FGYAG JSPXY ALUYM NSMYH "
    "VUXJE LEPXJ FXGCM JHKDZ RYICU HYPUS PGIGM OIYHF WHTCQ KMLRD "
    "ITLXZ LJFVQ GHOLW CUHLO MDSOE KTALU VYLNZ RFGBX PHVGA LWQIS "
    "FGRPH JOOFW GUBYI LAPLA LCAFA AMKLG CETDW VOELJ IKGJB XPHVG "
    "ALWQC SNWBU BYHCU HKOCE XJEYK BQKVY KIIEH GRLGH XEOLW AWFOJ "
    "ILOVV RHPKD WIHKN ATUHN VRYAQ DIVHX FHRZV QWMWV LGSHN NLVZS "
    "JLAKI FHXUF XJLXM TBLQV RXXHR FZXGV LRAJI EXPRV OSMNP KEPDT "
    "LPRWM JAZPK LQUZA ALGZX GVLKL GJTUI ITDSU REZXJ ERXZS HMPST "
    "MTEOE PAPJH SMFNB YVQUZ AALGA YDNMP AQOWT UHDBV TSMUE UIMVH "
    "QGVRW AEFSP EMPVE PKXZY WLKJA GWALT VYYOB YIXOK IHPDS EVLEV "
    "RVSGB JOGYW FHKBL GLXYA MVKIS KIEHY IMAPX UOISK PVAGN MZHPW "
    "TTZPV XFCCD TUHJH WLAPF YULTB UXJLN SIJVV YOVDJ SOLXG TGRVO "
    "SFRII CTMKO JFCQF KTINQ BWVHG TENLH HOGCS PSFPV GJOKM SIFPR "
    "ZPAAS ATPTZ FTPPD PORRF TAXZP KALQA WMIUD BWNCT LEFKO ZQDLX "
    "BUXJL ASIMR PNMBF ZCYLV WAPVF QRHZV ZGZEF KBYIO OFXYE VOWGB "
    "BXVCB XBAWG LQKCM ICRRX MACUO IKHQU AJEGL OIJHH XPVZW JEWBA "
    "FWAML ZZRXJ EKAHV FASMU LVVUT TGK"
] | str join

let freq = [
    0.08167 0.01492 0.02782 0.04253 0.12702 0.02228 0.02015
    0.06094 0.06966 0.00153 0.00772 0.04025 0.02406 0.06749
    0.07507 0.01929 0.00095 0.05987 0.06327 0.09056 0.02758
    0.00978 0.02360 0.00150 0.01974 0.00074
]

# rotation (0..25) whose shifted distribution best fits the English frequencies
def best-match [a: list<float>] {
    let s = ($a | math sum)
    mut best_fit = 1e100
    mut best_rotate = 0
    for rotate in 0..25 {
        mut fit = 0.0
        for i in 0..25 {
            let d = (($a | get (($i + $rotate) mod 26)) / $s) - ($freq | get $i)
            $fit = $fit + $d * $d / ($freq | get $i)
        }
        if $fit < $best_fit {
            $best_fit = $fit
            $best_rotate = $rotate
        }
    }
    $best_rotate
}

# returns {fit, key} for one key length
def freq-every-nth [msg: list<int>, interval: int] {
    let l = ($msg | length)
    mut accu = (0..25 | each { 0.0 })
    mut key = []
    for j in 0..<$interval {
        mut out = (0..25 | each { 0.0 })
        mut i = $j
        while $i < $l {
            let m = ($msg | get $i)
            $out = ($out | update $m (($out | get $m) + 1.0))
            $i = $i + $interval
        }
        let rot = (best-match $out)
        $key = ($key | append $rot)
        for k in 0..25 {
            $accu = ($accu | update $k (($accu | get $k) + ($out | get (($k + $rot) mod 26))))
        }
    }
    let s = ($accu | math sum)
    mut ret = 0.0
    for i in 0..25 {
        let d = (($accu | get $i) / $s) - ($freq | get $i)
        $ret = $ret + $d * $d / ($freq | get $i)
    }
    {fit: $ret, key: $key}
}

def decrypt [txt: list<int>, key: list<int>] {
    let n = ($key | length)
    $txt | enumerate | each {|e|
        let ci = (($e.item - ($key | get ($e.index mod $n)) + 26) mod 26)
        $ci + 65
    }
}

def to-text [codes: list<int>] {
    $codes | each {|c| char --integer $c } | str join
}

let txt = ($encoded | split chars | where {|c| $c != " " } | each {|c| "ABCDEFGHIJKLMNOPQRSTUVWXYZ" | str index-of $c })
mut best_fit = 1e100
mut best_key = []
for j in 1..26 {
    let r = (freq-every-nth $txt $j)
    if $r.fit < $best_fit {
        $best_fit = $r.fit
        $best_key = $r.key
    }
}
print $"Key: (to-text ($best_key | each {|r| $r + 65 }))"
print $"\nText: (to-text (decrypt $txt $best_key))"

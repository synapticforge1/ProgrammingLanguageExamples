// Rosetta Code: Vigenère cipher/Cryptanalysis - https://rosettacode.org/wiki/Vigen%C3%A8re_cipher/Cryptanalysis
// Transliterated from main_go.go (Rosetta Code has no F# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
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

let freq =
    [| 0.08167; 0.01492; 0.02782; 0.04253; 0.12702; 0.02228; 0.02015
       0.06094; 0.06966; 0.00153; 0.00772; 0.04025; 0.02406; 0.06749
       0.07507; 0.01929; 0.00095; 0.05987; 0.06327; 0.09056; 0.02758
       0.00978; 0.02360; 0.00150; 0.01974; 0.00074 |]

let bestMatch (a: float[]) : int =
    let s = Array.sum a
    let mutable bestFit = 1e100
    let mutable bestRotate = 0
    for rotate in 0 .. 25 do
        let mutable fit = 0.0
        for i in 0 .. 25 do
            let d = a.[(i + rotate) % 26] / s - freq.[i]
            fit <- fit + d * d / freq.[i]
        if fit < bestFit then
            bestFit <- fit
            bestRotate <- rotate
    bestRotate

let freqEveryNth (msg: int[]) (key: char[]) : float =
    let l = msg.Length
    let interval = key.Length
    let out = Array.zeroCreate<float> 26
    let accu = Array.zeroCreate<float> 26
    for j in 0 .. interval - 1 do
        for k in 0 .. 25 do
            out.[k] <- 0.0
        let mutable i = j
        while i < l do
            out.[msg.[i]] <- out.[msg.[i]] + 1.0
            i <- i + interval
        let rot = bestMatch out
        key.[j] <- char (rot + 65)
        for i in 0 .. 25 do
            accu.[i] <- accu.[i] + out.[(i + rot) % 26]
    let s = Array.sum accu
    let mutable ret = 0.0
    for i in 0 .. 25 do
        let d = accu.[i] / s - freq.[i]
        ret <- ret + d * d / freq.[i]
    ret

let decrypt (text: string) (key: string) : string =
    let sb = System.Text.StringBuilder()
    let mutable ki = 0
    for c in text do
        if c >= 'A' && c <= 'Z' then
            let ci = (int c - int key.[ki] + 26) % 26
            sb.Append(char (ci + 65)) |> ignore
            ki <- (ki + 1) % key.Length
    sb.ToString()

let enc = encoded.Replace(" ", "")
let txt = enc.ToCharArray() |> Array.map (fun c -> int c - int 'A')
let mutable bestFit = 1e100
let mutable bestKey = ""
for j in 1 .. 26 do
    let key = Array.zeroCreate<char> j
    let fit = freqEveryNth txt key
    let sKey = System.String(key)
    if fit < bestFit then
        bestFit <- fit
        bestKey <- sKey
printfn "Key: %s" bestKey
printfn "\nText: %s" (decrypt enc bestKey)

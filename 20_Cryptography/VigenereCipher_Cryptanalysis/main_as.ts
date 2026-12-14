// Rosetta Code: Vigenère cipher/Cryptanalysis - https://rosettacode.org/wiki/Vigen%C3%A8re_cipher/Cryptanalysis
// Transliterated from main_js.js (Rosetta Code has no AssemblyScript solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
const encoded: string =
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
  "FWAML ZZRXJ EKAHV FASMU LVVUT TGK";

const freq: StaticArray<f64> = [
  0.08167, 0.01492, 0.02782, 0.04253, 0.12702, 0.02228, 0.02015,
  0.06094, 0.06966, 0.00153, 0.00772, 0.04025, 0.02406, 0.06749,
  0.07507, 0.01929, 0.00095, 0.05987, 0.06327, 0.09056, 0.02758,
  0.00978, 0.02360, 0.00150, 0.01974, 0.00074,
];

function bestMatch(a: Float64Array): i32 {
  let s: f64 = 0.0;
  for (let i = 0; i < 26; i++) s += a[i];
  let bestFit: f64 = 1e100;
  let bestRotate: i32 = 0;
  for (let rotate = 0; rotate < 26; rotate++) {
    let fit: f64 = 0.0;
    for (let i = 0; i < 26; i++) {
      const d: f64 = a[(i + rotate) % 26] / s - freq[i];
      fit += d * d / freq[i];
    }
    if (fit < bestFit) {
      bestFit = fit;
      bestRotate = rotate;
    }
  }
  return bestRotate;
}

function freqEveryNth(msg: Array<i32>, key: Array<i32>): f64 {
  const len = msg.length;
  const interval = key.length;
  const out = new Float64Array(26);
  const accu = new Float64Array(26);
  for (let j = 0; j < interval; j++) {
    for (let k = 0; k < 26; k++) out[k] = 0.0;
    for (let i = j; i < len; i += interval) {
      out[msg[i]] += 1.0;
    }
    const rot = bestMatch(out);
    key[j] = rot + 65;
    for (let i = 0; i < 26; i++) {
      accu[i] += out[(i + rot) % 26];
    }
  }
  let s: f64 = 0.0;
  for (let i = 0; i < 26; i++) s += accu[i];
  let ret: f64 = 0.0;
  for (let i = 0; i < 26; i++) {
    const d: f64 = accu[i] / s - freq[i];
    ret += d * d / freq[i];
  }
  return ret;
}

function decrypt(txt: Array<i32>, key: Array<i32>): string {
  const res = new Array<i32>();
  for (let i = 0; i < txt.length; i++) {
    res.push((txt[i] - (key[i % key.length] - 65) + 26) % 26 + 65);
  }
  return String.fromCharCodes(res);
}

const txt = new Array<i32>();
for (let i = 0; i < encoded.length; i++) {
  const c = encoded.charCodeAt(i);
  if (c >= 65 && c <= 90) txt.push(c - 65);
}
let bestFit: f64 = 1e100;
let bestKey = new Array<i32>();
for (let j = 1; j <= 26; j++) {
  const key = new Array<i32>(j);
  const fit = freqEveryNth(txt, key);
  if (fit < bestFit) {
    bestFit = fit;
    bestKey = key;
  }
}
console.log("Key: " + String.fromCharCodes(bestKey));
console.log("\nText: " + decrypt(txt, bestKey));

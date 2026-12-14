// Rosetta Code: Vigenère cipher/Cryptanalysis - https://rosettacode.org/wiki/Vigen%C3%A8re_cipher/Cryptanalysis
// Existing TypeScript version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
// vigenere.ts
const nchars = 26;
const ordA = "A".charCodeAt(0);

function vigenereDecrypt(targetFreqs: number[], input: string): [string, string] {
  const sortedTargets = [...targetFreqs].sort((a, b) => a - b);

  const frequency = (data: number[]): [string, number][] => {
    const result: [string, number][] = Array.from({ length: nchars }, (_, i) => [
      String.fromCharCode(ordA + i),
      0.0,
    ]);
    for (const c of data) {
      result[c - ordA][1] += 1;
    }
    return result;
  };

  const correlation = (data: number[]): number => {
    let res = 0.0;
    const freq = frequency(data);
    freq.sort((a, b) => a[1] - b[1]);
    for (let i = 0; i < freq.length; i++) {
      res += freq[i][1] * sortedTargets[i];
    }
    return res;
  };

  const cleaned = input
    .toUpperCase()
    .split("")
    .filter((c) => c >= "A" && c <= "Z")
    .map((c) => c.charCodeAt(0));

  let bestLen = 0;
  let bestCorr = -100.0;

  for (let i = 2; i < Math.floor(cleaned.length / 20); i++) {
    const pieces: number[][] = Array.from({ length: i }, () => []);
    cleaned.forEach((c, index) => pieces[index % i].push(c));

    const totalCorr = pieces.reduce((acc, p) => acc + correlation(p), 0);
    const corr = -0.5 * i + totalCorr;

    if (corr > bestCorr) {
      bestLen = i;
      bestCorr = corr;
    }
  }

  if (bestLen === 0) return ["Text is too short to analyze", ""];

  const pieces: number[][] = Array.from({ length: bestLen }, () => []);
  cleaned.forEach((c, i) => pieces[i % bestLen].push(c));

  const freqs = pieces.map((p) => frequency(p));
  let key = "";

  for (const fr of freqs) {
    fr.sort((a, b) => b[1] - a[1]);
    let m = 0;
    let maxCorr = 0.0;

    for (let j = 0; j < nchars; j++) {
      let currentCorr = 0.0;
      const c = ordA + j;
      for (const frc of fr) {
        const d = (frc[0].charCodeAt(0) - c + nchars) % nchars;
        currentCorr += frc[1] * targetFreqs[d];
      }
      if (currentCorr > maxCorr) {
        m = j;
        maxCorr = currentCorr;
      }
    }
    key += String.fromCharCode(m + ordA);
  }

  const decoded = cleaned
    .map((c, i) => {
      const k = key[i % bestLen].charCodeAt(0);
      return String.fromCharCode(((c - k + nchars) % nchars) + ordA);
    })
    .join("");

  return [key, decoded];
}

function main() {
  const encoded = `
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
        FWAML ZZRXJ EKAHV FASMU LVVUT TGK`;

  const englishFrequencies = [
    0.08167, 0.01492, 0.02782, 0.04253, 0.12702, 0.02228, 0.02015,
    0.06094, 0.06966, 0.00153, 0.00772, 0.04025, 0.02406, 0.06749,
    0.07507, 0.01929, 0.00095, 0.05987, 0.06327, 0.09056, 0.02758,
    0.00978, 0.02360, 0.00150, 0.01974, 0.00074,
  ];

  const [key, decoded] = vigenereDecrypt(englishFrequencies, encoded);
  console.log("Key:", key);
  console.log("\nText:", decoded);
}

main();
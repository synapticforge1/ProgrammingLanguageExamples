// Rosetta Code: Vigenère cipher/Cryptanalysis - https://rosettacode.org/wiki/Vigen%C3%A8re_cipher/Cryptanalysis
// Transliterated from main_go.go (Rosetta Code has no Dart solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
const encoded =
    'MOMUD EKAPV TQEFM OEVHP AJMII CDCTI FGYAG JSPXY ALUYM NSMYH'
    'VUXJE LEPXJ FXGCM JHKDZ RYICU HYPUS PGIGM OIYHF WHTCQ KMLRD'
    'ITLXZ LJFVQ GHOLW CUHLO MDSOE KTALU VYLNZ RFGBX PHVGA LWQIS'
    'FGRPH JOOFW GUBYI LAPLA LCAFA AMKLG CETDW VOELJ IKGJB XPHVG'
    'ALWQC SNWBU BYHCU HKOCE XJEYK BQKVY KIIEH GRLGH XEOLW AWFOJ'
    'ILOVV RHPKD WIHKN ATUHN VRYAQ DIVHX FHRZV QWMWV LGSHN NLVZS'
    'JLAKI FHXUF XJLXM TBLQV RXXHR FZXGV LRAJI EXPRV OSMNP KEPDT'
    'LPRWM JAZPK LQUZA ALGZX GVLKL GJTUI ITDSU REZXJ ERXZS HMPST'
    'MTEOE PAPJH SMFNB YVQUZ AALGA YDNMP AQOWT UHDBV TSMUE UIMVH'
    'QGVRW AEFSP EMPVE PKXZY WLKJA GWALT VYYOB YIXOK IHPDS EVLEV'
    'RVSGB JOGYW FHKBL GLXYA MVKIS KIEHY IMAPX UOISK PVAGN MZHPW'
    'TTZPV XFCCD TUHJH WLAPF YULTB UXJLN SIJVV YOVDJ SOLXG TGRVO'
    'SFRII CTMKO JFCQF KTINQ BWVHG TENLH HOGCS PSFPV GJOKM SIFPR'
    'ZPAAS ATPTZ FTPPD PORRF TAXZP KALQA WMIUD BWNCT LEFKO ZQDLX'
    'BUXJL ASIMR PNMBF ZCYLV WAPVF QRHZV ZGZEF KBYIO OFXYE VOWGB'
    'BXVCB XBAWG LQKCM ICRRX MACUO IKHQU AJEGL OIJHH XPVZW JEWBA'
    'FWAML ZZRXJ EKAHV FASMU LVVUT TGK';

const freq = <double>[
    0.08167, 0.01492, 0.02782, 0.04253, 0.12702, 0.02228, 0.02015,
    0.06094, 0.06966, 0.00153, 0.00772, 0.04025, 0.02406, 0.06749,
    0.07507, 0.01929, 0.00095, 0.05987, 0.06327, 0.09056, 0.02758,
    0.00978, 0.02360, 0.00150, 0.01974, 0.00074,
];

double sum(List<double> a) {
  double s = 0;
  for (final f in a) {
    s += f;
  }
  return s;
}

int bestMatch(List<double> a) {
  final s = sum(a);
  double bestFit = 1e100;
  int bestRotate = 0;
  for (int rotate = 0; rotate < 26; rotate++) {
    double fit = 0.0;
    for (int i = 0; i < 26; i++) {
      final d = a[(i + rotate) % 26] / s - freq[i];
      fit += d * d / freq[i];
    }
    if (fit < bestFit) {
      bestFit = fit;
      bestRotate = rotate;
    }
  }
  return bestRotate;
}

double freqEveryNth(List<int> msg, List<int> key) {
  final l = msg.length;
  final interval = key.length;
  final out = List<double>.filled(26, 0.0);
  final accu = List<double>.filled(26, 0.0);
  for (int j = 0; j < interval; j++) {
    for (int k = 0; k < 26; k++) {
      out[k] = 0.0;
    }
    for (int i = j; i < l; i += interval) {
      out[msg[i]]++;
    }
    final rot = bestMatch(out);
    key[j] = rot + 65;
    for (int i = 0; i < 26; i++) {
      accu[i] += out[(i + rot) % 26];
    }
  }
  final s = sum(accu);
  double ret = 0.0;
  for (int i = 0; i < 26; i++) {
    final d = accu[i] / s - freq[i];
    ret += d * d / freq[i];
  }
  return ret;
}

String decrypt(String text, String key) {
  final sb = StringBuffer();
  int ki = 0;
  for (final c in text.codeUnits) {
    if (c < 65 || c > 90) continue;
    final ci = (c - key.codeUnitAt(ki) + 26) % 26;
    sb.writeCharCode(ci + 65);
    ki = (ki + 1) % key.length;
  }
  return sb.toString();
}

void main() {
  final enc = encoded.replaceAll(' ', '');
  final txt = List<int>.generate(enc.length, (i) => enc.codeUnitAt(i) - 65);
  double bestFit = 1e100;
  String bestKey = '';
  for (int j = 1; j <= 26; j++) {
    final key = List<int>.filled(j, 0);
    final fit = freqEveryNth(txt, key);
    final sKey = String.fromCharCodes(key);
    if (fit < bestFit) {
      bestFit = fit;
      bestKey = sKey;
    }
  }
  print('Key: $bestKey');
  print('\nText: ${decrypt(enc, bestKey)}');
}

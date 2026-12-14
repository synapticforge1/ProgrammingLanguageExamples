// Rosetta Code: Vigenère cipher/Cryptanalysis - https://rosettacode.org/wiki/Vigen%C3%A8re_cipher/Cryptanalysis
// Transliterated from main_go.go (Rosetta Code has no C# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
using System;
using System.Text;

string encoded =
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

double[] freq = {
    0.08167, 0.01492, 0.02782, 0.04253, 0.12702, 0.02228, 0.02015,
    0.06094, 0.06966, 0.00153, 0.00772, 0.04025, 0.02406, 0.06749,
    0.07507, 0.01929, 0.00095, 0.05987, 0.06327, 0.09056, 0.02758,
    0.00978, 0.02360, 0.00150, 0.01974, 0.00074,
};

static double Sum(double[] a)
{
    double s = 0.0;
    foreach (double f in a)
    {
        s += f;
    }
    return s;
}

int BestMatch(double[] a)
{
    double s = Sum(a);
    double bestFit = 1e100;
    int bestRotate = 0;
    for (int rotate = 0; rotate < 26; rotate++)
    {
        double fit = 0.0;
        for (int i = 0; i < 26; i++)
        {
            double d = a[(i + rotate) % 26] / s - freq[i];
            fit += d * d / freq[i];
        }
        if (fit < bestFit)
        {
            bestFit = fit;
            bestRotate = rotate;
        }
    }
    return bestRotate;
}

double FreqEveryNth(int[] msg, char[] key)
{
    int l = msg.Length;
    int interval = key.Length;
    double[] output = new double[26];
    double[] accu = new double[26];
    for (int j = 0; j < interval; j++)
    {
        for (int k = 0; k < 26; k++)
        {
            output[k] = 0.0;
        }
        for (int i = j; i < l; i += interval)
        {
            output[msg[i]]++;
        }
        int rot = BestMatch(output);
        key[j] = (char)(rot + 65);
        for (int i = 0; i < 26; i++)
        {
            accu[i] += output[(i + rot) % 26];
        }
    }
    double s = Sum(accu);
    double ret = 0.0;
    for (int i = 0; i < 26; i++)
    {
        double d = accu[i] / s - freq[i];
        ret += d * d / freq[i];
    }
    return ret;
}

string Decrypt(string text, string key)
{
    var sb = new StringBuilder();
    int ki = 0;
    foreach (char c in text)
    {
        if (c < 'A' || c > 'Z')
        {
            continue;
        }
        int ci = (c - key[ki] + 26) % 26;
        sb.Append((char)(ci + 65));
        ki = (ki + 1) % key.Length;
    }
    return sb.ToString();
}

string enc = encoded.Replace(" ", "");
int[] txt = new int[enc.Length];
for (int i = 0; i < txt.Length; i++)
{
    txt[i] = enc[i] - 'A';
}
double bestFit = 1e100;
string bestKey = "";
for (int j = 1; j <= 26; j++)
{
    char[] key = new char[j];
    double fit = FreqEveryNth(txt, key);
    string sKey = new string(key);
    if (fit < bestFit)
    {
        bestFit = fit;
        bestKey = sKey;
    }
}
Console.WriteLine("Key: " + bestKey);
Console.WriteLine("\nText: " + Decrypt(enc, bestKey));

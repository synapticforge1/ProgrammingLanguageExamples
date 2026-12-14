// Rosetta Code: Vigenère cipher/Cryptanalysis - https://rosettacode.org/wiki/Vigen%C3%A8re_cipher/Cryptanalysis
// Transliterated from main_go.go (Rosetta Code has no C3 solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import std::io;

const String ENCODED =
    "MOMUD EKAPV TQEFM OEVHP AJMII CDCTI FGYAG JSPXY ALUYM NSMYH"
    "VUXJE LEPXJ FXGCM JHKDZ RYICU HYPUS PGIGM OIYHF WHTCQ KMLRD"
    "ITLXZ LJFVQ GHOLW CUHLO MDSOE KTALU VYLNZ RFGBX PHVGA LWQIS"
    "FGRPH JOOFW GUBYI LAPLA LCAFA AMKLG CETDW VOELJ IKGJB XPHVG"
    "ALWQC SNWBU BYHCU HKOCE XJEYK BQKVY KIIEH GRLGH XEOLW AWFOJ"
    "ILOVV RHPKD WIHKN ATUHN VRYAQ DIVHX FHRZV QWMWV LGSHN NLVZS"
    "JLAKI FHXUF XJLXM TBLQV RXXHR FZXGV LRAJI EXPRV OSMNP KEPDT"
    "LPRWM JAZPK LQUZA ALGZX GVLKL GJTUI ITDSU REZXJ ERXZS HMPST"
    "MTEOE PAPJH SMFNB YVQUZ AALGA YDNMP AQOWT UHDBV TSMUE UIMVH"
    "QGVRW AEFSP EMPVE PKXZY WLKJA GWALT VYYOB YIXOK IHPDS EVLEV"
    "RVSGB JOGYW FHKBL GLXYA MVKIS KIEHY IMAPX UOISK PVAGN MZHPW"
    "TTZPV XFCCD TUHJH WLAPF YULTB UXJLN SIJVV YOVDJ SOLXG TGRVO"
    "SFRII CTMKO JFCQF KTINQ BWVHG TENLH HOGCS PSFPV GJOKM SIFPR"
    "ZPAAS ATPTZ FTPPD PORRF TAXZP KALQA WMIUD BWNCT LEFKO ZQDLX"
    "BUXJL ASIMR PNMBF ZCYLV WAPVF QRHZV ZGZEF KBYIO OFXYE VOWGB"
    "BXVCB XBAWG LQKCM ICRRX MACUO IKHQU AJEGL OIJHH XPVZW JEWBA"
    "FWAML ZZRXJ EKAHV FASMU LVVUT TGK";

const double[26] FREQ = {
    0.08167, 0.01492, 0.02782, 0.04253, 0.12702, 0.02228, 0.02015,
    0.06094, 0.06966, 0.00153, 0.00772, 0.04025, 0.02406, 0.06749,
    0.07507, 0.01929, 0.00095, 0.05987, 0.06327, 0.09056, 0.02758,
    0.00978, 0.02360, 0.00150, 0.01974, 0.00074
};

fn int best_match(double[26]* a)
{
    double s = 0.0;
    for (int i = 0; i < 26; i++)
    {
        s += (*a)[i];
    }
    double best_fit = 1e100;
    int best_rotate = 0;
    for (int rotate = 0; rotate < 26; rotate++)
    {
        double fit = 0.0;
        for (int i = 0; i < 26; i++)
        {
            double d = (*a)[(i + rotate) % 26] / s - FREQ[i];
            fit += d * d / FREQ[i];
        }
        if (fit < best_fit)
        {
            best_fit = fit;
            best_rotate = rotate;
        }
    }
    return best_rotate;
}

fn double freq_every_nth(int[] msg, char[] key)
{
    int len = (int)msg.len;
    int interval = (int)key.len;
    double[26] output;
    double[26] accu;
    for (int k = 0; k < 26; k++)
    {
        accu[k] = 0.0;
    }
    for (int j = 0; j < interval; j++)
    {
        for (int k = 0; k < 26; k++)
        {
            output[k] = 0.0;
        }
        for (int i = j; i < len; i += interval)
        {
            output[msg[i]] += 1.0;
        }
        int rot = best_match(&output);
        key[j] = (char)(rot + 65);
        for (int i = 0; i < 26; i++)
        {
            accu[i] += output[(i + rot) % 26];
        }
    }
    double s = 0.0;
    for (int i = 0; i < 26; i++)
    {
        s += accu[i];
    }
    double ret = 0.0;
    for (int i = 0; i < 26; i++)
    {
        double d = accu[i] / s - FREQ[i];
        ret += d * d / FREQ[i];
    }
    return ret;
}

fn void main()
{
    int[1024] txt;
    int len = 0;
    foreach (c : ENCODED)
    {
        if (c >= 'A' && c <= 'Z')
        {
            txt[len++] = c - 'A';
        }
    }
    double best_fit = 1e100;
    char[32] best_key;
    int best_len = 0;
    for (int j = 1; j <= 26; j++)
    {
        char[32] key;
        double fit = freq_every_nth(txt[:len], key[:j]);
        if (fit < best_fit)
        {
            best_fit = fit;
            best_key = key;
            best_len = j;
        }
    }
    char[1024] plain;
    for (int i = 0; i < len; i++)
    {
        plain[i] = (char)((txt[i] - (best_key[i % best_len] - 'A') + 26) % 26 + 'A');
    }
    io::printfn("Key: %s\n\nText: %s", (String)best_key[:best_len], (String)plain[:len]);
}

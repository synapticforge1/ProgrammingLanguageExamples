// Rosetta Code: Vigenère cipher - https://rosettacode.org/wiki/Vigen%C3%A8re_cipher
// Based on the Rosetta Code C# solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
using System;

VCipher v = new VCipher();

string s0 = "Beware the Jabberwock, my son! The jaws that bite, the claws that catch!",
       pw = "VIGENERECIPHER";

Console.WriteLine(s0);
string s1 = v.encrypt(s0, pw, 1);
Console.WriteLine("Encrypted: " + s1);
s1 = v.encrypt(s1, "VIGENERECIPHER", -1);
Console.WriteLine("Decrypted: " + s1);

class VCipher
{
    public string encrypt(string txt, string pw, int d)
    {
        int pwi = 0, tmp;
        string ns = "";
        txt = txt.ToUpper();
        pw = pw.ToUpper();
        foreach (char t in txt)
        {
            if (t < 65) continue;
            tmp = t - 65 + d * (pw[pwi] - 65);
            if (tmp < 0) tmp += 26;
            ns += Convert.ToChar(65 + ( tmp % 26) );
            if (++pwi == pw.Length) pwi = 0;
        }

        return ns;
    }
}

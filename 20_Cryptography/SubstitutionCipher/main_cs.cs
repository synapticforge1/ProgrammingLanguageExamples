// Rosetta Code: Substitution cipher - https://rosettacode.org/wiki/Substitution_cipher
// Based on the Rosetta Code C# solution (GFDL 1.3), adapted to the shared test data (strings instead of files, a shuffled key instead of the fixed a-z key). See ATTRIBUTION.md.
using System;
using System.Text;

const string printable = "0123456789abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ!\"#$%&'()*+,-./:;<=>?@[\\]^_`{|}~ \t\n\r\x0b\x0c";

// shuffle with the minstd generator (start 1, state = state * 48271 mod 2147483647)
static string MinstdShuffle(string s)
{
    char[] chars = s.ToCharArray();
    long state = 1;
    for (int i = chars.Length - 1; i > 0; i--)
    {
        state = state * 48271 % 2147483647;
        int j = (int)(state % (i + 1));
        (chars[i], chars[j]) = (chars[j], chars[i]);
    }
    return new string(chars);
}

string key = MinstdShuffle(printable);
string original = "A simple example.";
ITransform enc = new Encrypt(printable, key);
ITransform dec = new Decrypt(printable, key);
string encoded = Run(enc, original);
string decoded = Run(dec, encoded);
Console.Out.Write("The original is: " + original + "\n");
Console.Out.Write("Encoding it with the key: " + key + "\n");
Console.Out.Write("Gives: " + encoded + "\n");
Console.Out.Write("Decoding it by the same key gives: " + decoded + "\n");

static string Run(ITransform trans, string text)
{
    StringBuilder sb = new StringBuilder();
    foreach (char c in text)
        sb.Append(trans.transform(c));
    return sb.ToString();
}

public interface ITransform
{
    char transform(char ch);
}
public class Encrypt : ITransform
{
    string plain, key;
    public Encrypt(string plain, string key) { this.plain = plain; this.key = key; }
    char ITransform.transform(char ch)
    {
        return key[plain.IndexOf(ch)];
    }
}
class Decrypt : ITransform
{
    string plain, key;
    public Decrypt(string plain, string key) { this.plain = plain; this.key = key; }
    char ITransform.transform(char ch)
    {
        return plain[key.IndexOf(ch)];
    }
}

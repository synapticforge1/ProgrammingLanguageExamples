// Rosetta Code: RSA code - https://rosettacode.org/wiki/RSA_code
// Based on the Rosetta Code C sharp solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
using System;
using System.Numerics;
using System.Text;

static void Show(string label, object value) => Console.WriteLine(label.PadRight(24) + " " + value);

BigInteger n = BigInteger.Parse("9516311845790656153499716760847001433441357");
BigInteger e = 65537;
BigInteger d = BigInteger.Parse("5617843187844953170308463622230283376298685");

const string plaintextstring = "Rosetta Code!";
Show("message", plaintextstring);
byte[] plaintext = Encoding.ASCII.GetBytes(plaintextstring);
Show("hex data", "b'" + Convert.ToHexString(plaintext).ToLowerInvariant() + "'");
// big-endian bytes, with a leading zero byte so the number stays positive
BigInteger pt = new BigInteger(plaintext, isUnsigned: true, isBigEndian: true);
Show("plain text integer", pt);
if (pt > n)
    throw new Exception("plain text too large for key");

BigInteger ct = BigInteger.ModPow(pt, e, n);
Show("encrypted text integer", ct);

BigInteger dc = BigInteger.ModPow(ct, d, n);
Show("decrypted text integer", dc);

string decoded = Encoding.ASCII.GetString(dc.ToByteArray(isUnsigned: true, isBigEndian: true));
Show("message", decoded);

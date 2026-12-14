// Rosetta Code: Variable-length quantity - https://rosettacode.org/wiki/Variable-length_quantity
// Based on the Rosetta Code Java solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
public class Main
{
  public static byte[] encode(long n)
  {
    int numRelevantBits = 64 - Long.numberOfLeadingZeros(n);
    int numBytes = (numRelevantBits + 6) / 7;
    if (numBytes == 0)
      numBytes = 1;
    byte[] output = new byte[numBytes];
    for (int i = numBytes - 1; i >= 0; i--)
    {
      int curByte = (int)(n & 0x7F);
      if (i != (numBytes - 1))
        curByte |= 0x80;
      output[i] = (byte)curByte;
      n >>>= 7;
    }
    return output;
  }

  public static long decode(byte[] b)
  {
    long n = 0;
    for (int i = 0; i < b.length; i++)
    {
      int curByte = b[i] & 0xFF;
      n = (n << 7) | (curByte & 0x7F);
      if ((curByte & 0x80) == 0)
        break;
    }
    return n;
  }

  // Printing for the shared output: octets as groups of eight bits joined by '_'.
  static String octetBits(int b)
  {
    String s = Integer.toBinaryString(b & 0xFF);
    return "0".repeat(8 - s.length()) + s;
  }

  static String binString(long n)
  {
    int numBytes = Math.max(1, (64 - Long.numberOfLeadingZeros(n) + 7) / 8);
    StringBuilder sb = new StringBuilder();
    for (int i = numBytes - 1; i >= 0; i--)
    {
      if (i != numBytes - 1)
        sb.append('_');
      sb.append(octetBits((int)((n >>> (8 * i)) & 0xFF)));
    }
    return sb.toString();
  }

  // Most significant group first, continuation flag set on all but the first octet.
  static String vlqString(byte[] b)
  {
    StringBuilder sb = new StringBuilder();
    for (int i = 0; i < b.length; i++)
    {
      if (i > 0)
        sb.append('_');
      sb.append(octetBits((b[i] & 0x7F) | (i > 0 ? 0x80 : 0)));
    }
    return sb.toString();
  }

  public static void main(String[] args)
  {
    long[] testNumbers = { 254, 255, 256, 257, 65534, 65535, 65536, 65537, 0x200000, 0x1fffff };
    for (long n : testNumbers)
    {
      byte[] encoded = encode(n);
      long decoded = decode(encoded);
      System.out.println(String.format("int: %7d bin: %26s vlq: %35s vlq->int: %7d", n, binString(n), vlqString(encoded), decoded));
    }
  }
}

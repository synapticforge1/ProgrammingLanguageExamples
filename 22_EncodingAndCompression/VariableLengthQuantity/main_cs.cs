// Rosetta Code: Variable-length quantity - https://rosettacode.org/wiki/Variable-length_quantity
// Based on the Rosetta Code C# solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
namespace Vlq
{
  using System;
  using System.Collections.Generic;
  using System.Linq;

  public static class VarLenQuantity
  {
    public static ulong ToVlq(ulong integer)
    {
      var array = new byte[8];
      var buffer = ToVlqCollection(integer)
        .SkipWhile(b => b == 0)
        .Reverse()
        .ToArray();
      Array.Copy(buffer, array, buffer.Length);
      return BitConverter.ToUInt64(array, 0);
    }

    public static ulong FromVlq(ulong integer)
    {
      var collection = BitConverter.GetBytes(integer).Reverse();
      return FromVlqCollection(collection);
    }

    public static IEnumerable<byte> ToVlqCollection(ulong integer)
    {
      if (integer > Math.Pow(2, 56))
        throw new OverflowException("Integer exceeds max value.");

      var index = 7;
      var significantBitReached = false;
      var mask = 0x7fUL << (index * 7);
      while (index >= 0)
      {
        var buffer = (mask & integer);
        if (buffer > 0 || significantBitReached)
        {
          significantBitReached = true;
          buffer >>= index * 7;
          if (index > 0)
            buffer |= 0x80;
          yield return (byte)buffer;
        }
        mask >>= 7;
        index--;
      }
    }


    public static ulong FromVlqCollection(IEnumerable<byte> vlq)
    {
      ulong integer = 0;
      var significantBitReached = false;

      using (var enumerator = vlq.GetEnumerator())
      {
        int index = 0;
        while (enumerator.MoveNext())
        {
          var buffer = enumerator.Current;
          if (buffer > 0 || significantBitReached)
          {
            significantBitReached = true;
            integer <<= 7;
            integer |= (buffer & 0x7fUL);
          }

          if (++index == 8 || (significantBitReached && (buffer & 0x80) != 0x80))
            break;
        }
      }
      return integer;
    }

    // Printing for the shared output: octets as groups of eight bits joined by '_'.
    static string OctetBits(int b) => Convert.ToString(b & 0xFF, 2).PadLeft(8, '0');

    static string BinString(ulong n)
    {
      var count = 1;
      while (count < 8 && (n >> (8 * count)) != 0) count++;
      return string.Join("_", Enumerable.Range(0, count).Reverse().Select(i => OctetBits((int)((n >> (8 * i)) & 0xFF))));
    }

    // Most significant group first, continuation flag set on all but the first octet.
    static string VlqString(byte[] seq) =>
      string.Join("_", seq.Select((b, i) => OctetBits((b & 0x7F) | (i > 0 ? 0x80 : 0))));

    public static void Main()
    {
      var integers = new ulong[] { 254, 255, 256, 257, 65534, 65535, 65536, 65537, 0x200000, 0x1fffff };

      foreach (var original in integers)
      {
        var seq = ToVlqCollection(original).ToArray();
        var decoded = FromVlqCollection(seq);
        Console.WriteLine("int: {0,7} bin: {1,26} vlq: {2,35} vlq->int: {3,7}", original, BinString(original), VlqString(seq), decoded);
      }
    }
  }
}

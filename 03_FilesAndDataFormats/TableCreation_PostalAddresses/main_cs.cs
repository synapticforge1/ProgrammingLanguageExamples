// Rosetta Code: Table creation/Postal addresses - https://rosettacode.org/wiki/Table_creation/Postal_addresses
// Transliterated from main_py.py (Rosetta Code has no C# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Works in work_cs/ (D82); removal retries (Windows can briefly hold a deleted file).
using System;
using System.Buffers.Binary;
using System.IO;
using System.Text;
using System.Threading;

const int RecordLength = 127; // 8 bytes id, 2 bytes text length, 117 bytes text
const string FileName = "work_cs/addresses.dat";

Console.OutputEncoding = new UTF8Encoding(false);

// Windows can briefly hold a deleted file, so removal retries.
static void RemoveWork()
{
    for (int i = 0; i < 50 && Directory.Exists("work_cs"); i++)
    {
        try { Directory.Delete("work_cs", true); } catch (IOException) { } catch (UnauthorizedAccessException) { }
        if (Directory.Exists("work_cs")) Thread.Sleep(20);
    }
    if (Directory.Exists("work_cs")) throw new IOException("cannot remove work_cs");
}

static string ToFixedLength(string s, int n) => s.PadRight(n).Substring(0, n);

static void WriteRecord(Address a)
{
    string text = ToFixedLength(a.Name, 30) + ToFixedLength(a.Street, 50) + ToFixedLength(a.City, 25)
                  + a.State + ToFixedLength(a.ZipCode, 10);
    byte[] rec = new byte[10 + text.Length];
    BinaryPrimitives.WriteUInt64BigEndian(rec.AsSpan(0, 8), a.Id);
    BinaryPrimitives.WriteUInt16BigEndian(rec.AsSpan(8, 2), (ushort)text.Length);
    Encoding.UTF8.GetBytes(text).CopyTo(rec, 10);
    using var f = new FileStream(FileName, FileMode.Open, FileAccess.ReadWrite);
    f.Seek((long)(a.Id - 1) * RecordLength, SeekOrigin.Begin);
    f.Write(rec, 0, rec.Length);
}

static Address ReadRecord(ulong id)
{
    byte[] rec = new byte[RecordLength];
    using (var f = new FileStream(FileName, FileMode.Open, FileAccess.Read))
    {
        f.Seek((long)(id - 1) * RecordLength, SeekOrigin.Begin);
        f.ReadExactly(rec, 0, RecordLength);
    }
    if (BinaryPrimitives.ReadUInt64BigEndian(rec.AsSpan(0, 8)) != id)
    {
        Console.WriteLine("Database is corrupt");
        Environment.Exit(1);
    }
    int n = BinaryPrimitives.ReadUInt16BigEndian(rec.AsSpan(8, 2));
    string text = Encoding.UTF8.GetString(rec, 10, n);
    return new Address(id, text.Substring(0, 30).TrimEnd(), text.Substring(30, 50).TrimEnd(),
        text.Substring(80, 25).TrimEnd(), text.Substring(105, 2), text.Substring(107).TrimEnd());
}

RemoveWork();
Directory.CreateDirectory("work_cs");
File.Create(FileName).Dispose();
Address[] addresses = {
    new Address(1, "FSF Inc.", "51 Franklin Street", "Boston", "MA", "02110-1301"),
    new Address(2, "The White House", "The Oval Office, 1600 Pennsylvania Avenue NW", "Washington", "DC", "20500"),
};
// write the address records to the file
foreach (var a in addresses) WriteRecord(a);

// now read them back in reverse order and print them out
for (ulong i = 2; i >= 1; i--)
{
    var a = ReadRecord(i);
    Console.WriteLine($"Id       : {a.Id}");
    Console.WriteLine($"Name     : {a.Name}");
    Console.WriteLine($"Street   : {a.Street}");
    Console.WriteLine($"City     : {a.City}");
    Console.WriteLine($"State    : {a.State}");
    Console.WriteLine($"Zip Code : {a.ZipCode}");
    Console.WriteLine();
}
RemoveWork();

record Address(ulong Id, string Name, string Street, string City, string State, string ZipCode);

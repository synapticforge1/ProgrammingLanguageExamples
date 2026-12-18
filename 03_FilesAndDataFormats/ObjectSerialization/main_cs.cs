// Rosetta Code: Object serialization - https://rosettacode.org/wiki/Object_serialization
// Adapted from the Rosetta Code C# solution (GFDL 1.3), updated for toolchain reasons: BinaryFormatter is removed from .NET 10, so each class writes its fields with BinaryWriter (tag byte, then the name) and the shared test data (Entity and Person) is used. See ATTRIBUTION.md.
// Works in work_cs/objects.dat (D82); removal retries (Windows can briefly hold a deleted file).
using System;
using System.Collections.Generic;
using System.IO;
using System.Text;
using System.Threading;

Console.OutputEncoding = new UTF8Encoding(false);

// Windows can briefly hold a deleted file, so removal retries.
static void RemoveWork()
{
    for (int i = 0; i < 50 && Directory.Exists("work_cs"); i++)
    {
        try { Directory.Delete("work_cs", true); } catch (IOException) { } catch (UnauthorizedAccessException) { }
        if (Directory.Exists("work_cs")) Thread.Sleep(20);
    }
}

var n = new List<Entity>
        {
          new Person(),
          new Entity()
        };

foreach (Entity e in n)
  e.Print();

RemoveWork();
Directory.CreateDirectory("work_cs");
string path = "work_cs/objects.dat";

using (var stream = new FileStream(path, FileMode.Create, FileAccess.Write))
using (var w = new BinaryWriter(stream))
  foreach (Entity e in n)
  {
    w.Write(e.Tag);
    w.Write(e.Name);
  }
Console.WriteLine("Serialized...");

n.Clear();
var m = new List<Entity>();

using (var stream = new FileStream(path, FileMode.Open, FileAccess.Read))
using (var r = new BinaryReader(stream))
  while (stream.Position < stream.Length)
  {
    // the tag byte decides the class
    Entity e = r.ReadByte() == 1 ? new Person() : new Entity();
    e.Name = r.ReadString();
    m.Add(e);
  }
Console.WriteLine("Unserialized...");

foreach (Entity e in m)
  e.Print();
RemoveWork();

public class Entity
{
  public string Name { get; set; } = "Entity";
  public virtual byte Tag => 0;
  public void Print() { Console.WriteLine(Name); }
}

public class Person : Entity
{
  public Person() { Name = "Cletus"; }
  public override byte Tag => 1;
}

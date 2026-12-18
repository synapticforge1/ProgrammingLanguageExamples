// Rosetta Code: Object serialization - https://rosettacode.org/wiki/Object_serialization
// Adapted from the Rosetta Code D solution (GFDL 1.3), updated for toolchain reasons: its protobuf module (test1) is not available, so each class serializes itself by hand (tag byte, 32-bit length, name) into a ubyte[] that is written with std.file.write; shared test data (Entity and Person). See ATTRIBUTION.md.
// Works in work_d/objects.dat (D82); removal retries (Windows can briefly hold a deleted file).
import std.stdio;
import std.file;
import core.thread : Thread;
import core.time : msecs;

class Entity {
        string name = "Entity";
        ubyte tag() { return 0; }
        void print() {
                writefln("%s", name);
        }
        ubyte[] Serialize() {
                ubyte[] data = [tag()];
                uint n = cast(uint) name.length;
                data ~= [cast(ubyte) n, cast(ubyte)(n >> 8), cast(ubyte)(n >> 16), cast(ubyte)(n >> 24)];
                return data ~ cast(ubyte[]) name.dup;
        }
}

class Person : Entity {
        this() { name = "Cletus"; }
        override ubyte tag() { return 1; }
}

// the tag byte decides the class
Entity[] unserialize(const(ubyte)[] data) {
        Entity[] objects;
        size_t pos = 0;
        while (pos < data.length) {
                Entity e = data[pos] == 1 ? new Person() : new Entity();
                uint n = data[pos + 1] | (data[pos + 2] << 8) | (data[pos + 3] << 16) | (cast(uint) data[pos + 4] << 24);
                e.name = cast(string) data[pos + 5 .. pos + 5 + n].idup;
                pos += 5 + n;
                objects ~= e;
        }
        return objects;
}

// Windows can briefly hold a deleted file, so removal retries.
void removeWork() {
    foreach (i; 0 .. 50) {
        try { if (exists("work_d")) rmdirRecurse("work_d"); } catch (Exception e) {}
        if (!exists("work_d")) return;
        Thread.sleep(20.msecs);
    }
}

void main() {
        Entity[] objects = [new Person(), new Entity()];
        foreach (o; objects)
                o.print();

        removeWork();
        mkdirRecurse("work_d");

        ubyte[] data;
        foreach (o; objects)
                data ~= o.Serialize();
        std.file.write("work_d/objects.dat", data);
        writeln("Serialized...");

        ubyte[] filedata = cast(ubyte[]) read("work_d/objects.dat");
        Entity[] loaded = unserialize(filedata);
        writeln("Unserialized...");
        foreach (o; loaded)
                o.print();
        removeWork();
}

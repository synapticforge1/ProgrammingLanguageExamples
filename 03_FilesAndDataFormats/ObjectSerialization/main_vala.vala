// Rosetta Code: Object serialization - https://rosettacode.org/wiki/Object_serialization
// Transliterated from main_py.py (Rosetta Code has no Vala solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// GLib has no object serialization: the classes write their own bytes (tag byte, 32-bit length, name) to work_vala/objects.dat (D82); removal retries (Windows can briefly hold a deleted file).
class Entity : Object {
    public string name = "Entity";

    public virtual uint8 tag () {
        return 0;
    }

    public void print_name () {
        print ("%s\n", name);
    }

    public void write_to (ByteArray out) {
        uint32 n = name.length;
        uint8[] head = { tag (), (uint8) (n & 255), (uint8) ((n >> 8) & 255), (uint8) ((n >> 16) & 255), (uint8) ((n >> 24) & 255) };
        out.append (head);
        out.append (name.data);
    }
}

class Person : Entity {      // Person inherits from Entity
    public Person () {       // override constructor
        name = "Cletus";
    }

    public override uint8 tag () {
        return 1;
    }
}

// Windows can briefly hold a deleted file, so removal retries.
void remove_work () {
    for (int i = 0; i < 50; i++) {
        FileUtils.remove ("work_vala/objects.dat");
        DirUtils.remove ("work_vala");
        if (!FileUtils.test ("work_vala", FileTest.EXISTS)) return;
        Thread.usleep (20000);
    }
}

void main () {
    var instance1 = new Person ();
    instance1.print_name ();

    var instance2 = new Entity ();
    instance2.print_name ();

    remove_work ();
    if (DirUtils.create_with_parents ("work_vala", 0755) != 0) {
        stderr.printf ("Unable to create work_vala\n");
        return;
    }

    // Serialize
    var data = new ByteArray ();
    instance1.write_to (data);
    instance2.write_to (data);
    try {
        FileUtils.set_data ("work_vala/objects.dat", data.data);
    } catch (FileError e) {
        stderr.printf ("%s\n", e.message);
        return;
    }
    print ("Serialized...\n");

    // Unserialize: the tag byte decides the class
    uint8[] read;
    try {
        FileUtils.get_data ("work_vala/objects.dat", out read);
    } catch (FileError e) {
        stderr.printf ("%s\n", e.message);
        return;
    }
    Entity[] loaded = {};
    int pos = 0;
    while (pos < read.length) {
        Entity e = read[pos] == 1 ? new Person () : new Entity ();
        int n = read[pos + 1] | (read[pos + 2] << 8) | (read[pos + 3] << 16) | (read[pos + 4] << 24);
        var sb = new StringBuilder ();
        for (int i = 0; i < n; i++) {
            sb.append_c ((char) read[pos + 5 + i]);
        }
        e.name = sb.str;
        pos += 5 + n;
        loaded += e;
    }
    print ("Unserialized...\n");

    foreach (var e in loaded) {
        e.print_name ();
    }
    remove_work ();
}

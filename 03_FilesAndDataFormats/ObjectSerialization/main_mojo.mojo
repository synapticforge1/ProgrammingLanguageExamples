# Rosetta Code: Object serialization - https://rosettacode.org/wiki/Object_serialization
# Transliterated from main_py.py (Rosetta Code has no Mojo solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# /// end-conda-script
# Mojo has no inheritance (D73) and no serialization library: Entity and Person are two structs that share a trait, and each writes its own bytes (tag byte, 32-bit length, name) to work_mojo/objects.dat (D82); removal retries (Windows can briefly hold a deleted file).
from std.os import mkdir, rmdir, remove
from std.os.path import exists
from std.time import sleep


trait Serializable:
    def tag(self) -> UInt8:
        ...

    def print_name(self):
        ...

    def write_to(self, mut out: List[UInt8]):
        ...


def append_object(mut out: List[UInt8], tag: UInt8, name: String):
    var n = name.byte_length()
    out.append(tag)
    out.append(UInt8(n & 255))
    out.append(UInt8((n >> 8) & 255))
    out.append(UInt8((n >> 16) & 255))
    out.append(UInt8((n >> 24) & 255))
    for b in name.as_bytes():
        out.append(b)


struct Entity(Serializable):
    var name: String

    def __init__(out self):
        self.name = "Entity"

    def tag(self) -> UInt8:
        return 0

    def print_name(self):
        print(self.name)

    def write_to(self, mut out: List[UInt8]):
        append_object(out, self.tag(), self.name)


# Person plays the subclass: it overrides the constructor and the tag
struct Person(Serializable):
    var name: String

    def __init__(out self):
        self.name = "Cletus"

    def tag(self) -> UInt8:
        return 1

    def print_name(self):
        print(self.name)

    def write_to(self, mut out: List[UInt8]):
        append_object(out, self.tag(), self.name)


# Windows can briefly hold a deleted file, so removal retries.
def remove_work() raises:
    for _ in range(50):
        try:
            if exists("work_mojo/objects.dat"):
                remove("work_mojo/objects.dat")
            if exists("work_mojo"):
                rmdir("work_mojo")
        except:
            pass
        if not exists("work_mojo"):
            return
        sleep(0.02)
    raise Error("cannot remove work_mojo")


def main() raises:
    var instance1 = Person()
    instance1.print_name()

    var instance2 = Entity()
    instance2.print_name()

    remove_work()
    mkdir("work_mojo")

    # Serialize
    var data = List[UInt8]()
    instance1.write_to(data)
    instance2.write_to(data)
    with open("work_mojo/objects.dat", "w") as f:
        f.write_bytes(data)
    print("Serialized...")

    # Unserialize: the tag byte decides the class
    var read: List[UInt8]
    with open("work_mojo/objects.dat", "r") as f:
        read = f.read_bytes()
    var tags = List[UInt8]()
    var names = List[String]()
    var pos = 0
    while pos < len(read):
        var n = Int(read[pos + 1]) | (Int(read[pos + 2]) << 8) | (Int(read[pos + 3]) << 16) | (Int(read[pos + 4]) << 24)
        var bytes = List[UInt8]()
        for i in range(n):
            bytes.append(read[pos + 5 + i])
        tags.append(read[pos])
        names.append(String(unsafe_from_utf8=bytes))
        pos += 5 + n
    print("Unserialized...")

    for i in range(len(tags)):
        if tags[i] == 1:
            var p = Person()
            p.name = names[i]
            p.print_name()
        else:
            var e = Entity()
            e.name = names[i]
            e.print_name()
    remove_work()

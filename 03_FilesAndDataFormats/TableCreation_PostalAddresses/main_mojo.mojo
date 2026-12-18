# Rosetta Code: Table creation/Postal addresses - https://rosettacode.org/wiki/Table_creation/Postal_addresses
# Transliterated from main_py.py (Rosetta Code has no Mojo solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# /// end-conda-script
# Works in work_mojo/ (D82); removal retries (Windows can briefly hold a deleted file).
from std.os import mkdir, rmdir, remove
from std.os.path import exists
from std.time import sleep

comptime record_length = 127  # 8 bytes id, 2 bytes text length, 117 bytes text
comptime file_name = "work_mojo/addresses.dat"


struct Address(Copyable, Movable):
    var id: Int
    var name: String
    var street: String
    var city: String
    var state: String
    var zip_code: String

    def __init__(out self, id: Int, name: String, street: String, city: String, state: String, zip_code: String):
        self.id = id
        self.name = name
        self.street = street
        self.city = city
        self.state = state
        self.zip_code = zip_code


# Windows can briefly hold a deleted file, so removal retries.
def remove_work() raises:
    for _ in range(50):
        try:
            if exists(file_name):
                remove(file_name)
            if exists("work_mojo"):
                rmdir("work_mojo")
        except:
            pass
        if not exists("work_mojo"):
            return
        sleep(0.02)
    raise Error("cannot remove work_mojo")


# s padded with spaces (or cut) to n bytes
def to_fixed_length(s: String, n: Int) -> String:
    var out = String(s)
    var have = out.byte_length()
    if have > n:
        return String(out[byte=0:n])
    for _ in range(n - have):
        out += " "
    return out


def trim_end(s: String) -> String:
    var n = s.byte_length()
    var bytes = s.as_bytes()
    while n > 0 and bytes[n - 1] == 32:
        n -= 1
    return String(s[byte=0:n])


def write_record(a: Address) raises:
    var text = (
        to_fixed_length(a.name, 30)
        + to_fixed_length(a.street, 50)
        + to_fixed_length(a.city, 25)
        + a.state
        + to_fixed_length(a.zip_code, 10)
    )
    var rec = List[UInt8]()
    for i in range(8):
        rec.append(UInt8((a.id >> (56 - 8 * i)) & 0xFF))
    rec.append(UInt8(text.byte_length() >> 8))
    rec.append(UInt8(text.byte_length() & 0xFF))
    for b in text.as_bytes():
        rec.append(b)
    with open(file_name, "rw") as f:
        _ = f.seek((a.id - 1) * record_length)
        f.write_bytes(rec)


def read_record(id: Int) raises -> Address:
    var rec: List[UInt8]
    with open(file_name, "r") as f:
        _ = f.seek((id - 1) * record_length)
        rec = f.read_bytes(record_length)
    var id2 = 0
    for i in range(8):
        id2 = (id2 << 8) | Int(rec[i])
    if id != id2:
        print("Database is corrupt")
        raise Error("corrupt")
    var n = (Int(rec[8]) << 8) | Int(rec[9])
    var text_bytes = List[UInt8]()
    for i in range(n):
        text_bytes.append(rec[10 + i])
    var text = String(unsafe_from_utf8=text_bytes)
    return Address(
        id,
        trim_end(String(text[byte=0:30])),
        trim_end(String(text[byte=30:80])),
        trim_end(String(text[byte=80:105])),
        String(text[byte=105:107]),
        trim_end(String(text[byte=107:117])),
    )


def main() raises:
    remove_work()
    mkdir("work_mojo")
    with open(file_name, "w") as f:
        f.write("")
    var addresses = List[Address]()
    addresses.append(Address(1, "FSF Inc.", "51 Franklin Street", "Boston", "MA", "02110-1301"))
    addresses.append(
        Address(2, "The White House", "The Oval Office, 1600 Pennsylvania Avenue NW", "Washington", "DC", "20500")
    )
    # write the address records to the file
    for a in addresses:
        write_record(a)

    # now read them back in reverse order and print them out
    for i in range(2, 0, -1):
        var a = read_record(i)
        print("Id       :", a.id)
        print("Name     :", a.name)
        print("Street   :", a.street)
        print("City     :", a.city)
        print("State    :", a.state)
        print("Zip Code :", a.zip_code)
        print("")
    remove_work()

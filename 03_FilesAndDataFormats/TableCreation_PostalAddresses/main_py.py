# Rosetta Code: Table creation/Postal addresses - https://rosettacode.org/wiki/Table_creation/Postal_addresses
# Existing Python version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
# Changed (D82): works in a fresh work_py/ folder (removed at the end) instead of rsc/addresses.dat, and retries removal (Windows can briefly hold a deleted file).
import struct
import os
import shutil
import time

def to_fixed_length(string, length):
    return string.ljust(length)[:length]

# Windows can briefly hold a deleted file, so removal retries
def remove_work(work):
    for _ in range(50):
        shutil.rmtree(work, ignore_errors=True)
        if not os.path.exists(work):
            return
        time.sleep(0.02)
    raise OSError("cannot remove " + work)

class Address:
    RECORD_LENGTH = 127  # including 2 bytes for UTF string length
    next_id = 0

    def __init__(self, name, street="", city="", state="", zip_code="", auto_id=True):
        self.name = name
        self.street = street
        self.city = city
        self.state = state
        self.zip_code = zip_code
        self._id = 0
        if auto_id:
            Address.next_id += 1
            self._id = Address.next_id

    @property
    def id(self):
        return self._id

    @classmethod
    def read_record(cls, file, id):
        with open(file, "rb") as f:
            seek_point = (id - 1) * cls.RECORD_LENGTH
            f.seek(seek_point)
            id2 = struct.unpack('>Q', f.read(8))[0]
            if id != id2:
                print("Database is corrupt")
                exit(1)
            text_length = struct.unpack('>H', f.read(2))[0]
            text = f.read(text_length).decode('utf-8')
            name = text[:30].rstrip()
            street = text[30:80].rstrip()
            city = text[80:105].rstrip()
            state = text[105:107]
            zip_code = text[107:].rstrip()
            a = cls(name, street, city, state, zip_code, False)
            a._id = id
            return a

    def __str__(self):
        return (f"Id       : {self.id}\n"
                f"Name     : {self.name}\n"
                f"Street   : {self.street}\n"
                f"City     : {self.city}\n"
                f"State    : {self.state}\n"
                f"Zip Code : {self.zip_code}\n")

    def write_record(self, file):
        with open(file, "r+b") as f:
            text = (to_fixed_length(self.name, 30) +
                    to_fixed_length(self.street, 50) +
                    to_fixed_length(self.city, 25) +
                    self.state +
                    to_fixed_length(self.zip_code, 10))
            seek_point = (self.id - 1) * self.RECORD_LENGTH
            f.seek(seek_point)
            f.write(struct.pack('>Q', self.id))
            f.write(struct.pack('>H', len(text)))
            f.write(text.encode('utf-8'))

if __name__ == "__main__":
    cwd = os.path.dirname(os.path.abspath(__file__))
    work = cwd + "/work_py"
    remove_work(work)
    os.makedirs(work, exist_ok=True)
    file = work + "/addresses.dat"
    open(file, "wb").close()
    addresses = [
        Address("FSF Inc.", "51 Franklin Street", "Boston", "MA", "02110-1301"),
        Address("The White House", "The Oval Office, 1600 Pennsylvania Avenue NW", "Washington", "DC", "20500")
    ]
    # write the address records to the file
    for address in addresses:
        address.write_record(file)

    # now read them back in reverse order and print them out
    for i in range(2, 0, -1):
        print(Address.read_record(file, i))
    remove_work(work)

// Rosetta Code: Table creation/Postal addresses - https://rosettacode.org/wiki/Table_creation/Postal_addresses
// Transliterated from main_py.py (Rosetta Code has no Dart solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Works in work_dart/ (D82); removal retries (Windows can briefly hold a deleted file).
import 'dart:io';
import 'dart:typed_data';

const recordLength = 127; // 8 bytes id, 2 bytes text length, 117 bytes text

String toFixedLength(String s, int n) => s.padRight(n).substring(0, n);

// Windows can briefly hold a deleted file, so removal retries.
void removeWork(Directory work) {
  for (var i = 0; i < 50; i++) {
    try {
      if (work.existsSync()) work.deleteSync(recursive: true);
    } on FileSystemException {}
    if (gone(work)) return;
    sleep(const Duration(milliseconds: 20));
  }
  throw FileSystemException('cannot remove', work.path);
}

// While a delete is pending, Windows can refuse even the existence check: count that as "still there".
bool gone(Directory d) {
  try {
    return !d.existsSync();
  } on FileSystemException {
    return false;
  }
}

class Address {
  final int id;
  final String name, street, city, state, zipCode;
  Address(this.id, this.name, this.street, this.city, this.state, this.zipCode);

  void writeRecord(String file) {
    final text = toFixedLength(name, 30) +
        toFixedLength(street, 50) +
        toFixedLength(city, 25) +
        state +
        toFixedLength(zipCode, 10);
    final rec = ByteData(10)
      ..setUint64(0, id)
      ..setUint16(8, text.length);
    final f = File(file).openSync(mode: FileMode.append);
    f.setPositionSync((id - 1) * recordLength);
    f.writeFromSync(rec.buffer.asUint8List());
    f.writeFromSync(text.codeUnits);
    f.closeSync();
  }

  static Address readRecord(String file, int id) {
    final f = File(file).openSync();
    f.setPositionSync((id - 1) * recordLength);
    final rec = f.readSync(recordLength);
    f.closeSync();
    final head = ByteData.sublistView(rec);
    if (head.getUint64(0) != id) {
      print('Database is corrupt');
      exit(1);
    }
    final text = String.fromCharCodes(rec.sublist(10, 10 + head.getUint16(8)));
    return Address(
        id,
        text.substring(0, 30).trimRight(),
        text.substring(30, 80).trimRight(),
        text.substring(80, 105).trimRight(),
        text.substring(105, 107),
        text.substring(107).trimRight());
  }

  @override
  String toString() => 'Id       : $id\n'
      'Name     : $name\n'
      'Street   : $street\n'
      'City     : $city\n'
      'State    : $state\n'
      'Zip Code : $zipCode\n';
}

void main() {
  final work = Directory('work_dart');
  removeWork(work);
  work.createSync(recursive: true);
  const file = 'work_dart/addresses.dat';
  File(file).createSync();
  final addresses = [
    Address(1, 'FSF Inc.', '51 Franklin Street', 'Boston', 'MA', '02110-1301'),
    Address(2, 'The White House', 'The Oval Office, 1600 Pennsylvania Avenue NW', 'Washington', 'DC', '20500'),
  ];
  // write the address records to the file
  for (final a in addresses) {
    a.writeRecord(file);
  }
  // now read them back in reverse order and print them out
  for (var i = 2; i >= 1; i--) {
    print(Address.readRecord(file, i));
  }
  removeWork(work);
}

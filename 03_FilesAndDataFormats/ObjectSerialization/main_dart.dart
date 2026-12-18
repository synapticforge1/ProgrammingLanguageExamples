// Rosetta Code: Object serialization - https://rosettacode.org/wiki/Object_serialization
// Transliterated from main_py.py (Rosetta Code has no Dart solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Dart has no built-in object serialization: each class writes its own bytes (tag byte, 32-bit length, name) to work_dart/objects.dat (D82); removal retries (Windows can briefly hold a deleted file).
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

class Entity {
  String name = 'Entity';
  int get tag => 0;
  void printName() => print(name);

  void write(BytesBuilder out) {
    final bytes = utf8.encode(name);
    out.add([tag, bytes.length & 255, (bytes.length >> 8) & 255, (bytes.length >> 16) & 255, (bytes.length >> 24) & 255]);
    out.add(bytes);
  }
}

class Person extends Entity {
  Person() {
    name = 'Cletus';
  }
  @override
  int get tag => 1;
}

// the tag byte decides the class
List<Entity> readObjects(Uint8List data) {
  final objects = <Entity>[];
  var pos = 0;
  while (pos < data.length) {
    final e = data[pos] == 1 ? Person() : Entity();
    final n = data[pos + 1] | (data[pos + 2] << 8) | (data[pos + 3] << 16) | (data[pos + 4] << 24);
    e.name = utf8.decode(data.sublist(pos + 5, pos + 5 + n));
    pos += 5 + n;
    objects.add(e);
  }
  return objects;
}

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

void main() {
  final instance1 = Person();
  instance1.printName();

  final instance2 = Entity();
  instance2.printName();

  final work = Directory('work_dart');
  removeWork(work);
  work.createSync(recursive: true);

  // Serialize
  final out = BytesBuilder();
  instance1.write(out);
  instance2.write(out);
  File('work_dart/objects.dat').writeAsBytesSync(out.toBytes());
  print('Serialized...');

  // Unserialize
  final loaded = readObjects(File('work_dart/objects.dat').readAsBytesSync());
  print('Unserialized...');

  for (final e in loaded) {
    e.printName();
  }
  removeWork(work);
}

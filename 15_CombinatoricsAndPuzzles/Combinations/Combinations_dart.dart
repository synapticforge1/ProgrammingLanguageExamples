class Combo<T> {
  int dataLen;
  int chunkLen;
  int min;
  int mask;
  List<T> data;

  Combo(this.chunkLen, this.data)
      : dataLen = data.length,
        min = (1 << chunkLen) - 1,
        mask = (1 << data.length) - (1 << (data.length - chunkLen)) {
    if (chunkLen < 0 || chunkLen > data.length) {
      throw ArgumentError('chunkLen must be non-negative and <= data.length');
    }
  }

  List<T> getChunk() {
    var b = mask.toRadixString(2).padLeft(dataLen, '0');
    return [
      for (int i = 0; i < b.length; i++)
        if (b[i] == '1') data[i]
    ];
  }

  Iterable<List<T>> getChunks() sync* {
    while (mask >= min) {
      if (mask.toRadixString(2).split('1').length - 1 == chunkLen) {
        yield getChunk();
      }
      mask -= 1;
    }
  }
}

void main() {
  var v1 = [1, 2, 3, 4, 5];
  var combo1 = Combo(3, v1);
  for (var c in combo1.getChunks()) {
    print(c);
  }

  var v2 = ["A", "B", "C", "D", "E"];
  var combo2 = Combo(3, v2);
  for (var c in combo2.getChunks()) {
    print(c);
  }
}

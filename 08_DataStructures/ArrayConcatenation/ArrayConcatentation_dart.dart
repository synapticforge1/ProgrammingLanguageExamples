void main() {
  var aVec = [1, 2, 3, 4, 5];
  var bVec = List.filled(5, 6);
  var cVec = concatenateArrays(aVec, bVec);
  print('$aVec ~ $bVec => $cVec');
}

List<T> concatenateArrays<T>(List<T> x, List<T> y) {
  return List.from(x)..addAll(y);
}

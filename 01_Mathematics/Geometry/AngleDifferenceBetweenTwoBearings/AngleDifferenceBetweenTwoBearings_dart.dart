int deltaBearing(int b1, int b2) {
  return ((b2 - b1 + 540) % 360) - 180;
}

void main() {
  var dataSet = [
    [20, 45],
    [-45, 45],
    [-85, 90],
    [-95, 90],
    [-45, 125],
    [-45, 145],
    [29.4803, -88.6381],
    [-78.3251, -159.036],
    [-70099.74233810938, 29840.67437876723],
    [-165313.6666297357, 33693.9894517456],
    [1174.8380510598456, -154146.66490124757],
    [60175.77306795546, 42213.07192354373]
  ];

  print(".${' b1 '.padLeft(10, '-').padRight(20, '-')}.${' b2 '.padLeft(10, '-').padRight(20, '-')}.${' db '.padLeft(5, '-').padRight(10, '-')}.");
  for (var d in dataSet) {
    print("|${d[0].toString().padLeft(19)}|${d[1].toString().padLeft(19)}|${deltaBearing(d[0].toInt(), d[1].toInt()).toStringAsFixed(4).padLeft(9)}|");
  }
}



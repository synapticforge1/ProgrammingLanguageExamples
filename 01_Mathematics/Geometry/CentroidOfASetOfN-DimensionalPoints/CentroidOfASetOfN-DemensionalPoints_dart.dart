void centroid(List<List<double>> pts) {
  int n = pts.length;
  int d = pts[0].length;
  List<double> ctr = List.filled(d, 0.0);
  for (int j = 0; j < d; ++j) {
    for (int i = 0; i < n; ++i) {
      ctr[j] += pts[i][j];
    }
    ctr[j] /= n;
  }
  print(pts.toString() + ' => Centroid: ' + ctr.toString());
}

void main() {
  List<List<double>> pts1 = [
    [1],
    [2],
    [3]
  ];
  List<List<double>> pts2 = [
    [8, 2],
    [0, 0]
  ];
  List<List<double>> pts3 = [
    [5, 5, 0],
    [10, 10, 0]
  ];
  List<List<double>> pts4 = [
    [1, 3.1, 6.5],
    [-2, -5, 3.4],
    [-7, -4, 9],
    [2, 0, 3]
  ];
  List<List<double>> pts5 = [
    [0, 0, 0, 0, 1],
    [0, 0, 0, 1, 0],
    [0, 0, 1, 0, 0],
    [0, 1, 0, 0, 0]
  ];
  centroid(pts1);
  centroid(pts2);
  centroid(pts3);
  centroid(pts4);
  centroid(pts5);
}

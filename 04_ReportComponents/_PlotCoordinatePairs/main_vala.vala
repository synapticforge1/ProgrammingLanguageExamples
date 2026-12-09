// Rosetta Code: Plot coordinate pairs - https://rosettacode.org/wiki/Plot_coordinate_pairs
// Transliterated from main_c.c (Rosetta Code has no Vala solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
void plot(string path, int[] x, int[] y10) {
  var sb = new StringBuilder();
  sb.append("<svg xmlns=\"http://www.w3.org/2000/svg\" width=\"400\" height=\"300\" viewBox=\"0 0 400 300\">\n");
  sb.append("<rect width=\"400\" height=\"300\" fill=\"white\"/>\n");
  sb.append("<line x1=\"40\" y1=\"260\" x2=\"380\" y2=\"260\" stroke=\"black\"/>\n");
  sb.append("<line x1=\"40\" y1=\"260\" x2=\"40\" y2=\"20\" stroke=\"black\"/>\n");
  for (int i = 0; i < x.length; i++)
    sb.append_printf("<text x=\"%d\" y=\"276\" font-size=\"11\" text-anchor=\"middle\">%d</text>\n", 40 + 36 * x[i], x[i]);
  for (int v = 0; v <= 200; v += 50)
    sb.append_printf("<text x=\"34\" y=\"%d\" font-size=\"11\" text-anchor=\"end\">%d</text>\n", 260 - v * 12 / 10 + 4, v);
  sb.append("<polyline fill=\"none\" stroke=\"blue\" points=\"");
  for (int i = 0; i < x.length; i++)
    sb.append_printf("%s%d,%d", i > 0 ? " " : "", 40 + 36 * x[i], 260 - (y10[i] * 12 + 50) / 100);
  sb.append("\"/>\n");
  for (int i = 0; i < x.length; i++)
    sb.append_printf("<circle cx=\"%d\" cy=\"%d\" r=\"3\" fill=\"red\"/>\n", 40 + 36 * x[i], 260 - (y10[i] * 12 + 50) / 100);
  sb.append("</svg>\n");
  try {
    FileUtils.set_contents(path, sb.str);
  } catch (FileError e) {
    stderr.printf("%s\n", e.message);
  }
}

void main() {
  int[] x = {0, 1, 2, 3, 4, 5, 6, 7, 8, 9};
  // y in tenths: 2.7, 2.8, 31.4, 38.1, 58.0, 76.2, 100.5, 130.0, 149.3, 180.0
  int[] y10 = {27, 28, 314, 381, 580, 762, 1005, 1300, 1493, 1800};
  plot("plot.svg", x, y10);
  print("Wrote plot.svg with %d points\n", x.length);
}

// Rosetta Code: Plot coordinate pairs - https://rosettacode.org/wiki/Plot_coordinate_pairs
// Adapted from the Rosetta Code C solution (GFDL 1.3), updated to write an SVG file instead of using libplot (D16). See ATTRIBUTION.md.
#include <stdio.h>

#define NP 10
int x[NP] = {0, 1, 2, 3, 4, 5, 6, 7, 8, 9};
/* y in tenths: 2.7, 2.8, 31.4, 38.1, 58.0, 76.2, 100.5, 130.0, 149.3, 180.0 */
int y10[NP] = {27, 28, 314, 381, 580, 762, 1005, 1300, 1493, 1800};

int plot(const int *x, const int *y10, int n, const char *path)
{
  int i, v;
  FILE *f = fopen(path, "wb"); /* binary: keep LF line endings */
  if (!f) return 1;
  fprintf(f, "<svg xmlns=\"http://www.w3.org/2000/svg\" width=\"400\" height=\"300\" viewBox=\"0 0 400 300\">\n");
  fprintf(f, "<rect width=\"400\" height=\"300\" fill=\"white\"/>\n");
  fprintf(f, "<line x1=\"40\" y1=\"260\" x2=\"380\" y2=\"260\" stroke=\"black\"/>\n");
  fprintf(f, "<line x1=\"40\" y1=\"260\" x2=\"40\" y2=\"20\" stroke=\"black\"/>\n");
  for (i = 0; i < n; i++)
    fprintf(f, "<text x=\"%d\" y=\"276\" font-size=\"11\" text-anchor=\"middle\">%d</text>\n", 40 + 36 * x[i], x[i]);
  for (v = 0; v <= 200; v += 50)
    fprintf(f, "<text x=\"34\" y=\"%d\" font-size=\"11\" text-anchor=\"end\">%d</text>\n", 260 - v * 12 / 10 + 4, v);
  fprintf(f, "<polyline fill=\"none\" stroke=\"blue\" points=\"");
  for (i = 0; i < n; i++)
    fprintf(f, "%s%d,%d", i ? " " : "", 40 + 36 * x[i], 260 - (y10[i] * 12 + 50) / 100);
  fprintf(f, "\"/>\n");
  for (i = 0; i < n; i++)
    fprintf(f, "<circle cx=\"%d\" cy=\"%d\" r=\"3\" fill=\"red\"/>\n", 40 + 36 * x[i], 260 - (y10[i] * 12 + 50) / 100);
  fprintf(f, "</svg>\n");
  fclose(f);
  return 0;
}

int main()
{
  if (plot(x, y10, NP, "plot.svg")) return 1;
  printf("Wrote plot.svg with %d points\n", NP);
  return 0;
}

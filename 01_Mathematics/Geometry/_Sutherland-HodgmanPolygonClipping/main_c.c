// Rosetta Code: Sutherland-Hodgman polygon clipping - https://rosettacode.org/wiki/Sutherland-Hodgman_polygon_clipping
// Adapted from the Rosetta Code C solution (GFDL 1.3), updated to the shared test data and output: it prints the vertices (each value rounded to 14 significant digits with %.14g, D74) and writes plot.svg instead of test.eps (D16). See ATTRIBUTION.md.
// Changed from the solution: the clip loop keeps the strict inside test and the vertex order of main_py.py (the solution keeps points on the edge and lists 11 vertices), so line_sect has no 0..1 range check.
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <math.h>

typedef struct { double x, y; } vec_t, *vec;

double cross(vec a, vec b)
{
	return a->x * b->y - a->y * b->x;
}

vec vsub(vec a, vec b, vec res)
{
	res->x = a->x - b->x;
	res->y = a->y - b->y;
	return res;
}

/* tells if vec c lies on the left side of directed edge a->b
 * 1 if left, -1 if right, 0 if colinear
 */
int left_of(vec a, vec b, vec c)
{
	vec_t tmp1, tmp2;
	double x;
	vsub(b, a, &tmp1);
	vsub(c, b, &tmp2);
	x = cross(&tmp1, &tmp2);
	return x < 0 ? -1 : x > 0;
}

int line_sect(vec x0, vec x1, vec y0, vec y1, vec res)
{
	vec_t dx, dy, d;
	vsub(x1, x0, &dx);
	vsub(y1, y0, &dy);
	vsub(x0, y0, &d);
	/* x0 + a dx = y0 + b dy ->
	   x0 X dx = y0 X dx + b dy X dx ->
	   b = (x0 - y0) X dx / (dy X dx) */
	double dyx = cross(&dy, &dx);
	if (!dyx) return 0;
	dyx = cross(&d, &dx) / dyx;

	res->x = y0->x + dyx * dy.x;
	res->y = y0->y + dyx * dy.y;
	return 1;
}

/* === polygon stuff === */
typedef struct { int len, alloc; vec v; } poly_t, *poly;

poly poly_new()
{
	return (poly)calloc(1, sizeof(poly_t));
}

void poly_free(poly p)
{
	free(p->v);
	free(p);
}

void poly_append(poly p, vec v)
{
	if (p->len >= p->alloc) {
		p->alloc *= 2;
		if (!p->alloc) p->alloc = 4;
		p->v = (vec)realloc(p->v, sizeof(vec_t) * p->alloc);
	}
	p->v[p->len++] = *v;
}

/* this works only if all of the following are true:
 *   1. poly has no colinear edges;
 *   2. poly has no duplicate vertices;
 *   3. poly has at least three vertices;
 *   4. poly is convex (implying 3).
*/
int poly_winding(poly p)
{
	return left_of(p->v, p->v + 1, p->v + 2);
}

void poly_edge_clip(poly sub, vec x0, vec x1, int left, poly res)
{
	int i, n = sub->len;
	vec_t tmp;
	res->len = 0;

	for (i = 0; i < n; i++) {
		vec v0 = sub->v + (i + n - 1) % n, v1 = sub->v + i;
		int in0 = left_of(x0, x1, v0) == left, in1 = left_of(x0, x1, v1) == left;
		if (in1) {
			if (!in0 && line_sect(x0, x1, v0, v1, &tmp))
				poly_append(res, &tmp);
			poly_append(res, v1);
		} else if (in0 && line_sect(x0, x1, v0, v1, &tmp))
			poly_append(res, &tmp);
	}
}

poly poly_clip(poly sub, poly clip)
{
	int i;
	poly p1 = poly_new(), p2 = poly_new(), tmp;

	int dir = poly_winding(clip);
	poly_edge_clip(sub, clip->v + clip->len - 1, clip->v, dir, p2);
	for (i = 0; i < clip->len - 1; i++) {
		tmp = p2; p2 = p1; p1 = tmp;
		if(p1->len == 0) {
			p2->len = 0;
			break;
		}
		poly_edge_clip(p1, clip->v + i, clip->v + i + 1, dir, p2);
	}

	poly_free(p1);
	return p2;
}

/* 14 significant digits (D74): %.14g rounds an exact tie to the even digit; ".0" on a whole number (Python's repr) */
static void fmt(double x, char *buf)
{
	sprintf(buf, "%.14g", x);
	if (!strchr(buf, '.') && !strchr(buf, 'e'))
		strcat(buf, ".0");
}

/* hundredths as an integer, so every language writes the same text: 116.67 */
static void svg_path(FILE *f, vec v, int len)
{
	int i;
	for (i = 0; i < len; i++) {
		long x = (long)floor(v[i].x * 100 + 0.5), y = (long)floor(v[i].y * 100 + 0.5);
		fprintf(f, "%c %ld.%02ld %ld.%02ld ", i ? 'L' : 'M', x / 100, x % 100, y / 100, y % 100);
	}
	fprintf(f, "Z");
}

int main()
{
	int i;
	char b1[64], b2[64];
	vec_t c[] = {{100,100}, {300,100}, {300,300}, {100,300}};
	vec_t s[] = {	{50,150}, {200,50}, {350,150},
			{350,300},{250,300},{200,250},
			{150,350},{100,250},{100,200}};
#define clen (sizeof(c)/sizeof(vec_t))
#define slen (sizeof(s)/sizeof(vec_t))
	poly_t clipper = {clen, 0, c};
	poly_t subject = {slen, 0, s};

	poly res = poly_clip(&subject, &clipper);

	printf("Clipped polygon:\n");
	for (i = 0; i < res->len; i++) {
		fmt(res->v[i].x, b1);
		fmt(res->v[i].y, b2);
		printf("(%s, %s)\n", b1, b2);
	}

	FILE * svg = fopen("plot.svg", "wb");
	fprintf(svg, "<svg xmlns=\"http://www.w3.org/2000/svg\" width=\"400\" height=\"400\" viewBox=\"0 0 400 400\">\n"
		"<rect width=\"400\" height=\"400\" fill=\"white\"/>\n");
	fprintf(svg, "<path d=\"");
	svg_path(svg, s, slen);
	fprintf(svg, "\" fill=\"none\" stroke=\"blue\" stroke-width=\"2\"/>\n<path d=\"");
	svg_path(svg, c, clen);
	fprintf(svg, "\" fill=\"none\" stroke=\"red\" stroke-width=\"2\"/>\n<path d=\"");
	svg_path(svg, res->v, res->len);
	fprintf(svg, "\" fill=\"green\" fill-opacity=\"0.4\" stroke=\"green\" stroke-width=\"1\"/>\n</svg>\n");
	fclose(svg);
	printf("Wrote plot.svg\n");

	return 0;
}

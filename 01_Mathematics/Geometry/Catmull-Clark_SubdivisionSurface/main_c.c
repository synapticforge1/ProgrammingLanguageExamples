// Rosetta Code: Catmull–Clark subdivision surface - https://rosettacode.org/wiki/Catmull%E2%80%93Clark_subdivision_surface
// Transliterated from main_py.py (the Rosetta Code C solution is a fragment that needs a vertex/edge/face library it does not show, so it cannot run). Task text: GFDL 1.3. See ATTRIBUTION.md.
// The mesh is a list of points and a list of quad faces (indexes into the points), as in the Python and Go solutions.
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

#define MAXP 128
#define MAXF 128
#define MAXE 256

typedef struct {
	double p[MAXP][3];
	int f[MAXF][4];
	int np, nf;
} Mesh;

// %.14g (14 significant digits, ties to even, D74), plus ".0" on a whole number (Python's repr); zero prints as 0.0
static void fmt(double x, char *buf)
{
	if (x == 0) { strcpy(buf, "0.0"); return; }
	sprintf(buf, "%.14g", x);
	if (!strchr(buf, '.') && !strchr(buf, 'e'))
		strcat(buf, ".0");
}

static int cmp_int(const void *a, const void *b)
{
	int x = *(const int *)a, y = *(const int *)b;
	return (x > y) - (x < y);
}

// one Catmull-Clark step: face points, edge points, new vertex points, then four quads per quad
static void subdivide(const Mesh *m, Mesh *o)
{
	int np = m->np, nf = m->nf;
	int f, k, j, v, i, e;
	static double fp[MAXF][3];
	static int keys[4 * MAXF];
	static int elo[MAXE], ehi[MAXE], ef1[MAXE], ef2[MAXE];
	static double ec[MAXE][3], ep[MAXE][3];
	static double tf[MAXP][3], te[MAXP][3];
	static int cf[MAXP], ce[MAXP];
	int nk = 0, ne = 0;

	// face point: average of the face's points
	for (f = 0; f < nf; f++) {
		for (j = 0; j < 3; j++) {
			double s = 0.0;
			for (k = 0; k < 4; k++) s += m->p[m->f[f][k]][j];
			fp[f][j] = s / 4;
		}
	}

	// edges as sorted keys (low point, high point, face); an edge shared by two faces is merged
	for (f = 0; f < nf; f++) {
		for (k = 0; k < 4; k++) {
			int a = m->f[f][k], b = m->f[f][(k + 1) % 4];
			int lo = a < b ? a : b, hi = a < b ? b : a;
			keys[nk++] = (lo * 1000 + hi) * 1000 + f;
		}
	}
	qsort(keys, nk, sizeof(int), cmp_int);
	for (i = 0; i < nk;) {
		elo[ne] = keys[i] / 1000000;
		ehi[ne] = keys[i] / 1000 % 1000;
		ef1[ne] = keys[i] % 1000;
		if (i + 1 < nk && keys[i + 1] / 1000 == keys[i] / 1000) {
			ef2[ne] = keys[i + 1] % 1000;
			i += 2;
		} else {
			ef2[ne] = -1;
			i += 1;
		}
		ne++;
	}

	// edge center and edge point
	for (e = 0; e < ne; e++) {
		int f2 = ef2[e] < 0 ? ef1[e] : ef2[e];
		for (j = 0; j < 3; j++) {
			double s = m->p[elo[e]][j] + m->p[ehi[e]][j];
			ec[e][j] = s / 2;
			double t = fp[ef1[e]][j] + fp[f2][j];
			double cfp = t / 2;
			double u = ec[e][j] + cfp;
			ep[e][j] = u / 2;
		}
	}

	// sums of the face points and of the edge centers around each point
	memset(tf, 0, sizeof tf);
	memset(te, 0, sizeof te);
	memset(cf, 0, sizeof cf);
	memset(ce, 0, sizeof ce);
	for (f = 0; f < nf; f++)
		for (k = 0; k < 4; k++) {
			v = m->f[f][k];
			for (j = 0; j < 3; j++) tf[v][j] = tf[v][j] + fp[f][j];
			cf[v]++;
		}
	for (e = 0; e < ne; e++) {
		for (k = 0; k < 2; k++) {
			v = k == 0 ? elo[e] : ehi[e];
			for (j = 0; j < 3; j++) te[v][j] = te[v][j] + ec[e][j];
			ce[v]++;
		}
	}

	// new position of each old point: (n-3)/n * old + 1/n * avg face points + 2/n * avg mid edges
	for (v = 0; v < np; v++) {
		double n = cf[v];
		double m1 = (n - 3.0) / n, m2 = 1.0 / n, m3 = 2.0 / n;
		for (j = 0; j < 3; j++) {
			double afp = tf[v][j] / cf[v];
			double ame = te[v][j] / ce[v];
			double p1 = m->p[v][j] * m1;
			double p2 = afp * m2;
			double p3 = ame * m3;
			double p4 = p1 + p2;
			o->p[v][j] = p4 + p3;
		}
	}
	for (f = 0; f < nf; f++)
		for (j = 0; j < 3; j++) o->p[np + f][j] = fp[f][j];
	for (e = 0; e < ne; e++)
		for (j = 0; j < 3; j++) o->p[np + nf + e][j] = ep[e][j];
	o->np = np + nf + ne;

	// each quad (a,b,c,d) becomes (a,ab,face,da), (b,bc,face,ab), (c,cd,face,bc), (d,da,face,cd)
	for (f = 0; f < nf; f++) {
		int q[4], ed[4];
		for (k = 0; k < 4; k++) {
			int a = m->f[f][k], b = m->f[f][(k + 1) % 4];
			int lo = a < b ? a : b, hi = a < b ? b : a;
			q[k] = a;
			ed[k] = -1;
			for (e = 0; e < ne; e++)
				if (elo[e] == lo && ehi[e] == hi) { ed[k] = np + nf + e; break; }
		}
		for (k = 0; k < 4; k++) {
			o->f[4 * f + k][0] = q[k];
			o->f[4 * f + k][1] = ed[k];
			o->f[4 * f + k][2] = np + f;
			o->f[4 * f + k][3] = ed[(k + 3) % 4];
		}
	}
	o->nf = 4 * nf;
}

int main(void)
{
	static Mesh a, b;
	Mesh *cur = &a, *nxt = &b, *t;
	double cube[8][3] = {
		{-1.0, 1.0, 1.0}, {-1.0, -1.0, 1.0}, {1.0, -1.0, 1.0}, {1.0, 1.0, 1.0},
		{1.0, -1.0, -1.0}, {1.0, 1.0, -1.0}, {-1.0, -1.0, -1.0}, {-1.0, 1.0, -1.0}
	};
	int faces[6][4] = {
		{0, 1, 2, 3}, {3, 2, 4, 5}, {5, 4, 6, 7}, {7, 0, 3, 5}, {7, 6, 1, 0}, {6, 1, 2, 4}
	};
	int i, j;
	char b0[64], b1[64], b2[64];

	memcpy(a.p, cube, sizeof cube);
	memcpy(a.f, faces, sizeof faces);
	a.np = 8;
	a.nf = 6;

	printf("Catmull-Clark subdivision of a cube, 2 iterations\n");
	for (i = 0; i < 2; i++) {
		subdivide(cur, nxt);
		t = cur; cur = nxt; nxt = t;
		printf("iteration %d: %d points, %d faces\n", i + 1, cur->np, cur->nf);
	}
	printf("points\n");
	for (i = 0; i < cur->np; i++) {
		fmt(cur->p[i][0], b0);
		fmt(cur->p[i][1], b1);
		fmt(cur->p[i][2], b2);
		printf("%d %s %s %s\n", i, b0, b1, b2);
	}
	printf("faces\n");
	for (i = 0; i < cur->nf; i++) {
		printf("%d %d %d %d %d\n", i, cur->f[i][0], cur->f[i][1], cur->f[i][2], cur->f[i][3]);
	}
	return 0;
}

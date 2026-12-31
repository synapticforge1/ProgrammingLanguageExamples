// Rosetta Code: K-means++ clustering - https://rosettacode.org/wiki/K-means++_clustering
// Based on the Rosetta Code C solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// Shared data (D29): the minstd generator (state starts at 1); a normal value is the sum of 12 uniform values minus 6, and each coordinate is rounded to 1/16, so no result depends on the last bits of a double.
// Writes the plain-text PPM images origin.ppm and clusters.ppm (D84) and prints a checksum of each, instead of printing PostScript. Stops when no point changes its cluster.
#include <stdio.h>
#include <stdlib.h>
#include <math.h>

#define NUMBER_OF_POINTS	30000
#define NUMBER_OF_CLUSTERS	6
#define MAXIMUM_ITERATIONS	100
#define X_BOX	300
#define Y_BOX	200
#define STDV	30

typedef struct {
	double	x;
	double	y;
	int		group;
} POINT;

static long long state = 1;

static long long next_state(void)
{
	state = state * 48271 % 2147483647;
	return state;
}

static double rand_float(void)
{
	return next_state() / 2147483647.0;
}

static int rand_int(int n)
{
	return (int)(next_state() % n);
}

static double gauss(double mean, int stdv)
{
	long long total = 0;
	for (int i = 0; i < 12; i++)
		total += next_state();
	return mean + stdv * (total / 2147483647.0 - 6);
}

static double to_grid(double v)
{
	return floor(v * 16 + 0.5) / 16;
}

/*-------------------------------------------------------
	gen_xy

	This function allocates a block of memory for data points,
	gives the data points random values and returns a pointer to them.
	For each cluster an origin is picked in the box; its points are
	normally distributed around it.
-------------------------------------------------------*/
POINT * gen_xy(int num_pts, int num_clusters, POINT * origins)
{
	int		i, j, n = 0;
	POINT * pts;

	pts = (POINT*) malloc(sizeof(POINT) * num_pts);

	for (i = 0; i < num_clusters; i++) {
		origins[i].x = rand_float() * X_BOX;
		origins[i].y = rand_float() * Y_BOX;
		for (j = 0; j < num_pts / num_clusters; j++) {
			pts[n].x = to_grid(gauss(origins[i].x, STDV));
			pts[n].y = to_grid(gauss(origins[i].y, STDV));
			pts[n].group = i;
			n++;
		}
	}
	return pts;
}

/*-------------------------------------------------------
	dist2

	This function returns the squared euclidean distance
	between two data points.
-------------------------------------------------------*/
double dist2(POINT * a, POINT * b)
{
	double x = a->x - b->x;
	double y = a->y - b->y;
	return x*x + y*y;
}

/*------------------------------------------------------
	nearest

  This function returns the index of the cluster centroid
  nearest to the data point passed to this function.
------------------------------------------------------*/
int nearest(POINT * pt, POINT * cent, int n_cluster)
{
	int i, clusterIndex;
	double d, min_d;

	min_d = HUGE_VAL;
	clusterIndex = pt->group;
	for (i = 0; i < n_cluster; i++) {
		d = dist2(&cent[i], pt);
		if ( d < min_d ) {
			min_d = d;
			clusterIndex = i;
		}
	}
	return clusterIndex;
}

/*----------------------------------------------------------------------
  bisectionSearch

  This function makes a bisectional search of an array of values that are
  ordered in increasing order, and returns the index of the first element
  greater than the search value passed as a parameter.

  This code is adapted from code by Andy Allinger given to the public
  domain, which was in turn adapted from public domain code for spline
  evaluation by Rondall Jones (Sandia National Laboratories).

  Input:
		x	A pointer to an array of values in increasing order to be searched.
		n	The number of elements in the input array x.
		v	The search value.
  Output:
		Returns the index of the first element greater than the search value, v.
----------------------------------------------------------------------*/
int bisectionSearch(double *x, int n, double v)
{
	int il, ir, i;


	if (n < 1) {
		return 0;
	}
	/* If v is less than x(0) or greater than x(n-1)  */
	if (v < x[0]) {
		return 0;
	}
	else if (v > x[n-1]) {
		return n - 1;
	}

	/*bisection search */
	il = 0;
	ir = n - 1;

	i = (il + ir) / 2;
	while ( i != il ) {
		if (x[i] <= v) {
			il = i;
		} else {
			ir = i;
		}
		i = (il + ir) / 2;
	}

	if (x[i] <= v)
		i = ir;
	return i;
} /* end of bisectionSearch */

/*-------------------------------------------------------
	kppFaster

	This function uses the K-Means++ method to select
	the cluster centroids.

	This code is adapted from code by Andy Allinger given to the
	public domain.

	Input:
		pts		A pointer to an array of data points.
		num_pts		The number of points in the pts array.
		centroids	A pointer to an array to receive the centroids.
		num_clusters	The number of clusters to be found.

	Output:
		centroids	A pointer to the array of centroids found.
-------------------------------------------------------*/
void kppFaster(POINT * pts, int num_pts, POINT * centroids,
		 int num_clusters)
{
	int j;
	int selectedIndex;
	int cluster;
	double sum;
	double d;
	double random;
	double * cumulativeDistances;
	double * shortestDistance;


	cumulativeDistances = (double*) malloc(sizeof(double) * num_pts);
	shortestDistance = (double*) malloc(sizeof(double) * num_pts);


	/* Pick the first cluster centroids at random. */
	selectedIndex = rand_int(num_pts);
	centroids[0] = pts[ selectedIndex ];

	for (j = 0; j < num_pts; ++j)
		shortestDistance[j] = HUGE_VAL;

	/* Select the centroids for the remaining clusters. */
	for (cluster = 1; cluster < num_clusters; cluster++) {

		/* For each point find its closest distance to any of
		   the previous cluster centers */
		for ( j = 0; j < num_pts; j++ ) {
			d = dist2(&pts[j], &centroids[cluster-1] );

			if (d < shortestDistance[j])
				shortestDistance[j] = d;
		}

		/* Create an array of the cumulative distances. */
		sum = 0.0;
		for (j = 0; j < num_pts; j++) {
			sum += shortestDistance[j];
			cumulativeDistances[j] = sum;
		}

		/* Select a point at random. Those with greater distances
		   have a greater probability of being selected. */
		random = rand_float() * sum;
		selectedIndex = bisectionSearch(cumulativeDistances, num_pts, random);

		/* assign the selected point as the center */
		centroids[cluster] = pts[selectedIndex];
	}

	/* Assign each point the index of it's nearest cluster centroid. */
	for (j = 0; j < num_pts; j++)
		pts[j].group = nearest(&pts[j], centroids, num_clusters);

	free(shortestDistance);
	free(cumulativeDistances);

	return;
}	/* end, kppFaster */

/*-------------------------------------------------------
	lloyd

	This function clusters the data using Lloyd's K-Means algorithm
	after selecting the intial centroids using the K-Means++
	method.
	It returns a pointer to the memory it allocates containing
	the array of cluster centroids; each centroid's group is its
	number of points.
-------------------------------------------------------*/
POINT * lloyd(POINT * pts, int num_pts, int num_clusters, int maxTimes)
{
	int i, clusterIndex;
	int changes;


	if (num_clusters == 1 || num_pts <= 0 || num_clusters > num_pts )
		return 0;


	POINT * centroids = (POINT *)malloc(sizeof(POINT) * num_clusters);

	if ( maxTimes < 1 )
		maxTimes = 1;

	kppFaster(pts, num_pts, centroids, num_clusters);

	do {
		/* Calculate the centroid of each cluster.
		  ----------------------------------------*/

		/* Initialize the x, y and cluster totals. */
		for ( i = 0; i < num_clusters; i++ ) {
			centroids[i].group = 0;		/* used to count the cluster members. */
			centroids[i].x = 0;			/* used for x value totals. */
			centroids[i].y = 0;			/* used for y value totals. */
		}

		/* Add each observation's x and y to its cluster total. */
		for (i = 0; i < num_pts; i++) {
			clusterIndex = pts[i].group;
			centroids[clusterIndex].group++;
			centroids[clusterIndex].x += pts[i].x;
			centroids[clusterIndex].y += pts[i].y;
		}

		/* Divide each cluster's x and y totals by its number of data points. */
		for ( i = 0; i < num_clusters; i++ ) {
			if (centroids[i].group == 0)
				continue;				/* an empty cluster has no centroid. */
			centroids[i].x /= centroids[i].group;
			centroids[i].y /= centroids[i].group;
		}

		/* Find each data point's nearest centroid */
		changes = 0;
		for ( i = 0; i < num_pts; i++ ) {
			clusterIndex = nearest(&pts[i], centroids, num_clusters);
			if (clusterIndex != pts[i].group) {
				pts[i].group = clusterIndex;
				changes++;
			}
		}

		maxTimes--;
	} while ((changes > 0) && (maxTimes > 0));

	return centroids;
}	/* end, lloyd */

/*-------------------------------------------------------
	write_ppm

	this function draws the points, each in its cluster's colour,
	and writes the image.
-------------------------------------------------------*/
void write_ppm(POINT * pts, int num_pts, int num_clusters, const char * name)
{
	const int W = X_BOX + 2 * STDV, H = Y_BOX + 2 * STDV;
	int i, j, checksum = 0;
	int *colors = (int *) malloc(sizeof(int) * num_clusters * 3);
	int *image = (int *) malloc(sizeof(int) * W * H * 3);

	for (i = 0; i < num_clusters * 3; i++)
		colors[i] = rand_int(10);
	for (i = 0; i < W * H * 3; i++)
		image[i] = 9;

	for (j = 0; j < num_pts; j++) {
		int x = (int) floor(pts[j].x) + STDV;
		int y = (int) floor(Y_BOX - pts[j].y) + STDV;
		if (x >= 0 && x < W && y >= 0 && y < H)
			for (i = 0; i < 3; i++)
				image[(y * W + x) * 3 + i] = colors[pts[j].group * 3 + i];
	}

	FILE * f = fopen(name, "wb");
	if (!f) {
		perror(name);
		exit(1);
	}
	fprintf(f, "P3\n%d %d\n9\n", W, H);
	for (i = 0; i < W * H * 3; i++) {
		fprintf(f, "%d%c", image[i], (i + 1) % (W * 3) ? ' ' : '\n');
		checksum = (checksum * 31 + image[i]) % 1000003;
	}
	fclose(f);
	printf("Wrote %s: %dx%d, checksum %d\n", name, W, H, checksum);

	free(image);
	free(colors);
}	/* end write_ppm */

/*-------------------------------------------------------
	main
-------------------------------------------------------*/
int main(void)
{
	int		num_pts = NUMBER_OF_POINTS;
	int		num_clusters = NUMBER_OF_CLUSTERS;
	int		maxTimes = MAXIMUM_ITERATIONS;
	int		i;
	POINT	origins[NUMBER_OF_CLUSTERS];
	double	dist[NUMBER_OF_CLUSTERS] = {0};
	POINT * pts;
	POINT * centroids;

	/* Generate the observations */
	pts = gen_xy(num_pts, num_clusters, origins);
	write_ppm(pts, num_pts, num_clusters, "origin.ppm");
	printf("\nData set origins:\n    x      y\n");
	for (i = 0; i < num_clusters; i++)
		printf("%5.1f  %5.1f\n", origins[i].x, origins[i].y);

	/* Cluster using the Lloyd algorithm and K-Means++ initial centroids. */
	centroids = lloyd(pts, num_pts, num_clusters, maxTimes);

	/* Print the results */
	printf("\nCluster centroids, mean distance from centroid, number of points:\n");
	printf("    x      y  distance  points\n");
	for (i = 0; i < num_pts; i++)
		dist[pts[i].group] += sqrt(dist2(&pts[i], &centroids[pts[i].group]));
	for (i = 0; i < num_clusters; i++) {
		int len = centroids[i].group;
		printf("%5.1f  %5.1f  %8.1f  %6d\n", centroids[i].x, centroids[i].y,
			len ? dist[i] / len : 0.0, len);
	}
	printf("\n");
	write_ppm(pts, num_pts, num_clusters, "clusters.ppm");

	free(pts);
	free(centroids);

	return 0;
}

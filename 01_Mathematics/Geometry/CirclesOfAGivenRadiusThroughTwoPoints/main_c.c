// Rosetta Code: Circles of given radius through two points - https://rosettacode.org/wiki/Circles_of_given_radius_through_two_points
// Based on the Rosetta Code C solution (GFDL 1.3), adapted to the shared test data and output format (the lines of main_py.py; the checks run in main_py's order and the diameter case gives two equal circles; each value rounded to 14 significant digits with %.14g, D74). See ATTRIBUTION.md.
#include<stdio.h>
#include<string.h>
#include<math.h>

typedef struct{
	double x,y;
	}point;

// %.14g, plus ".0" on a whole number (Python's repr)
static void fmt(double x, char *buf)
{
	sprintf(buf, "%.14g", x);
	if (!strchr(buf, '.') && !strchr(buf, 'e'))
		strcat(buf, ".0");
}

double distance(point p1,point p2)
{
	return sqrt((p1.x-p2.x)*(p1.x-p2.x)+(p1.y-p2.y)*(p1.y-p2.y));
}

void findCircles(point p1,point p2,double radius)
{
	double separation = distance(p1,p2),mirrorDistance;
	char b[6][64];

	if(radius == 0.0)
	{
		printf("  ERROR: radius of zero\n\n");
	}

	else if(separation == 0.0)
	{
		printf("  ERROR: coincident points gives infinite number of Circles\n\n");
	}

	else if(separation > 2*radius)
	{
		printf("  ERROR: separation of points > diameter\n\n");
	}

	else
	{
		mirrorDistance =sqrt(pow(radius,2) - pow(separation/2,2));

		fmt((p1.x+p2.x)/2 + mirrorDistance*(p1.y-p2.y)/separation, b[0]);
		fmt((p1.y+p2.y)/2 + mirrorDistance*(p2.x-p1.x)/separation, b[1]);
		fmt(fabs(radius), b[2]);
		fmt((p1.x+p2.x)/2 - mirrorDistance*(p1.y-p2.y)/separation, b[3]);
		fmt((p1.y+p2.y)/2 - mirrorDistance*(p2.x-p1.x)/separation, b[4]);
		fmt(fabs(radius), b[5]);
		printf("  Circle(x=%s, y=%s, r=%s)\n", b[0], b[1], b[2]);
		printf("  Circle(x=%s, y=%s, r=%s)\n\n", b[3], b[4], b[5]);
	}
}

int main()
{
    int i;
    char b[4][64];

    point cases[] = 	
    {	{0.1234, 0.9876},    {0.8765, 0.2345},  
	{0.0000, 2.0000},    {0.0000, 0.0000},   
	{0.1234, 0.9876},    {0.1234, 0.9876},   
	{0.1234, 0.9876},    {0.8765, 0.2345},    
	{0.1234, 0.9876},    {0.1234, 0.9876}
    };

    double radii[] = {2.0,1.0,2.0,0.5,0.0};

    for(i=0;i<5;i++)
    {	
	fmt(cases[2*i].x, b[0]); fmt(cases[2*i].y, b[1]);
	fmt(cases[2*i+1].x, b[2]); fmt(cases[2*i+1].y, b[3]);
	printf("Through points:\n  Pt(x=%s, y=%s),\n  Pt(x=%s, y=%s)\n  and radius %f\nYou can construct the following circles:\n", b[0], b[1], b[2], b[3], radii[i]);
	findCircles(cases[2*i],cases[2*i+1],radii[i]);
    }

    return 0;
}

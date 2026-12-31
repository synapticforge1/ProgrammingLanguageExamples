// Rosetta Code: Find the intersection of a line with a plane - https://rosettacode.org/wiki/Find_the_intersection_of_a_line_with_a_plane
// Based on the Rosetta Code C solution (GFDL 1.3), adapted to the shared test data and output text. See ATTRIBUTION.md.
#include<stdio.h>
#include<string.h>

typedef struct{
	double x,y,z;
}vector;

vector addVectors(vector a,vector b){
	return (vector){a.x+b.x,a.y+b.y,a.z+b.z};
}

vector subVectors(vector a,vector b){
	return (vector){a.x-b.x,a.y-b.y,a.z-b.z};
}

double dotProduct(vector a,vector b){
	return a.x*b.x + a.y*b.y + a.z*b.z;
}

vector scaleVector(double l,vector a){
	return (vector){l*a.x,l*a.y,l*a.z};
}

vector intersectionPoint(vector lineVector, vector linePoint, vector planeNormal, vector planePoint){
	vector diff = subVectors(linePoint,planePoint);

	return addVectors(addVectors(diff,planePoint),scaleVector(-dotProduct(diff,planeNormal)/dotProduct(lineVector,planeNormal),lineVector));
}

// %.14g (D74), plus ".0" on a whole number, like Python's repr
void fmt(double x, char *buf, size_t n){
	if(x==0) x=0.0;
	snprintf(buf,n,"%.14g",x);
	if(!strchr(buf,'.') && !strchr(buf,'e')) strcat(buf,".0");
}

int main(void)
{
	// the task's data replaces the command-line tuples of the Rosetta Code program
	vector lV={0,-1,-1},lP={0,0,10},pN={0,0,1},pP={0,0,5},iP;
	char a[40],b[40],c[40];

	if(dotProduct(lV,pN)==0)
		printf("Line and Plane do not intersect, either parallel or line is on the plane\n");
	else{
		iP = intersectionPoint(lV,lP,pN,pP);
		fmt(iP.x,a,sizeof a); fmt(iP.y,b,sizeof b); fmt(iP.z,c,sizeof c);
		printf("intersection at [%s, %s, %s]\n",a,b,c);
	}

	return 0;
}

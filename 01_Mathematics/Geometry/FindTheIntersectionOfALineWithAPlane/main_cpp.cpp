// Rosetta Code: Find the intersection of a line with a plane - https://rosettacode.org/wiki/Find_the_intersection_of_a_line_with_a_plane
// Based on the Rosetta Code C++ solution (GFDL 1.3), adapted to the shared test data and output text. See ATTRIBUTION.md.
#include <cstdio>
#include <cstring>
#include <iostream>
#include <sstream>
#include <string>

// %.14g (D74), plus ".0" on a whole number, like Python's repr
static std::string fmt(double x) {
	if (x == 0) x = 0.0;
	char buf[40];
	std::snprintf(buf, sizeof buf, "%.14g", x);
	if (!std::strchr(buf, '.') && !std::strchr(buf, 'e')) std::strcat(buf, ".0");
	return buf;
}

class Vector3D {
public:
	Vector3D(double x, double y, double z) {
		this->x = x;
		this->y = y;
		this->z = z;
	}

	double dot(const Vector3D& rhs) const {
		return x * rhs.x + y * rhs.y + z * rhs.z;
	}

	Vector3D operator-(const Vector3D& rhs) const {
		return Vector3D(x - rhs.x, y - rhs.y, z - rhs.z);
	}

	Vector3D operator*(double rhs) const {
		return Vector3D(rhs*x, rhs*y, rhs*z);
	}

	friend std::ostream& operator<<(std::ostream&, const Vector3D&);

private:
	double x, y, z;
};

std::ostream & operator<<(std::ostream & os, const Vector3D &f) {
	std::stringstream ss;
	ss << "[" << fmt(f.x) << ", " << fmt(f.y) << ", " << fmt(f.z) << "]";
	return os << ss.str();
}

Vector3D intersectPoint(Vector3D rayVector, Vector3D rayPoint, Vector3D planeNormal, Vector3D planePoint) {
	Vector3D diff = rayPoint - planePoint;
	double prod1 = diff.dot(planeNormal);
	double prod2 = rayVector.dot(planeNormal);
	double prod3 = prod1 / prod2;
	return rayPoint - rayVector * prod3;
}

int main() {
	Vector3D rv = Vector3D(0.0, -1.0, -1.0);
	Vector3D rp = Vector3D(0.0, 0.0, 10.0);
	Vector3D pn = Vector3D(0.0, 0.0, 1.0);
	Vector3D pp = Vector3D(0.0, 0.0, 5.0);
	Vector3D ip = intersectPoint(rv, rp, pn, pp);

	std::cout << "intersection at " << ip << std::endl;

	return 0;
}

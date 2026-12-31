// Rosetta Code: Check if a polygon overlaps with a rectangle - https://rosettacode.org/wiki/Check_if_a_polygon_overlaps_with_a_rectangle
// Based on the Rosetta Code C++ solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// Output follows main_py.py (the standard, D5): the polygon text (whole numbers, braces) and the True/False words replace the Rosetta Code printing. The rectangle vertices run in main_py's order (x, y), (x, y+h), (x+w, y+h), (x+w, y), so the text matches.
#include <iostream>
#include <limits>
#include <string>
#include <vector>

class Point {
public:
	float x;
	float y;
};

class Projection {
public:
	float min;
	float max;

	const bool overlaps(const Projection& other) {
		return ! ( max < other.min || other.max < min );
	}
};

class Vector {
public:
	float x;
	float y;

	const float scalarProduct(const Vector& other) {
		return x * other.x + y * other.y;
	}

	const Vector edgeWith(const Vector& other) {
		return Vector(x - other.x, y - other.y);
	}

	const Vector perpendicular() {
		return Vector(-y, x);
	}

	const std::string to_string() {
		return "{" + std::to_string(static_cast<int>(x)) + ", " + std::to_string(static_cast<int>(y)) + "}";
	}
};

class Polygon {
public:
	Polygon(const std::vector<Point>& points) {
		computeVertices(points);
		computeAxes();
	}

	const bool overlaps(Polygon& other) {
		std::vector<Vector> allAxes = axes;
		allAxes.insert(allAxes.end(), other.axes.begin(), other.axes.end());

		for ( Vector& axis : allAxes ) {
			Projection projection1 = projectionOnAxis(axis);
			Projection projection2 = other.projectionOnAxis(axis);
			if ( ! projection1.overlaps(projection2) ) {
				return false;
			}
		}

		return true;
	}

	const Projection projectionOnAxis(Vector& axis) {
		float min = std::numeric_limits<float>::infinity();
		float max = -std::numeric_limits<float>::infinity();

		for ( const Vector& vertex : vertices ) {
			double p = axis.scalarProduct(vertex);
			if ( p < min ) {
				min = p;
			}
			if ( p > max ) {
			  max = p;
			}
		}

		return Projection(min, max);
	}

	const std::string to_string() {
		std::string result = "{ ";
		for ( size_t i = 0; i < vertices.size(); i++ ) {
			if ( i > 0 ) {
				result += ", ";
			}
			result += vertices[i].to_string();
		}

		result += " }";
		return result;
	}

private:
	void computeVertices(const std::vector<Point>& points) {
		for ( const Point& point : points ) {
			vertices.emplace_back(Vector(point.x, point.y));
		}
	}

	void computeAxes() {
		for ( size_t i = 0; i < vertices.size(); i++ ) {
			Vector vertex1 = vertices[i];
			Vector vertex2 = vertices[( i + 1 ) % vertices.size()];
			Vector edge = vertex1.edgeWith(vertex2);
			axes.emplace_back(edge.perpendicular());
		}
	}

	std::vector<Vector> vertices;
	std::vector<Vector> axes;
};

class Rectangle {
public:
	float x;
	float y;
	float width;
	float height;
};

Polygon rectangleToPolygon(const Rectangle& rectangle) {
	return Polygon(std::vector<Point> { Point(rectangle.x, rectangle.y),
										Point(rectangle.x, rectangle.y + rectangle.height),
										Point(rectangle.x + rectangle.width, rectangle.y + rectangle.height),
										Point(rectangle.x + rectangle.width, rectangle.y) });
}

int main() {
	Polygon polygon(std::vector<Point> { Point(0.0, 0.0), Point(0.0, 2.0), Point(1.0, 4.0),
										 Point(2.0, 2.0), Point(2.0, 0.0) } );

	Rectangle rectangle1(4.0, 0.0, 2.0, 2.0);

	Rectangle rectangle2(1.0, 0.0, 8.0, 2.0);

	Polygon polygon1 = rectangleToPolygon(rectangle1);
	Polygon polygon2 = rectangleToPolygon(rectangle2);

	const char* names[] = { "False", "True" };
	std::cout << "poly = " << polygon.to_string() << ",   rect1 = " << polygon1.to_string()
	          << "   =>   poly and rect1 overlap? " << names[polygon.overlaps(polygon1)] << std::endl;
	std::cout << "poly = " << polygon.to_string() << ",   rect2 = " << polygon2.to_string()
	          << "   =>   poly and rect2 overlap? " << names[polygon.overlaps(polygon2)] << std::endl;
}

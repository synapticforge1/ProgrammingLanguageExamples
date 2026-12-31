// Rosetta Code: Check if a polygon overlaps with a rectangle - https://rosettacode.org/wiki/Check_if_a_polygon_overlaps_with_a_rectangle
// Based on the Rosetta Code Java solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// Output follows main_py.py (the standard, D5): the printing differs from the Rosetta Code solution, the rectangle vertices run in main_py's order, and the class is renamed Main (the single-file launcher runs the first class).
import java.awt.geom.Rectangle2D;
import java.util.ArrayList;
import java.util.List;

public final class Main {

	public static void main(String[] args) {
		Polygon polygon = new Polygon(List.of( new Point(0.0, 0.0), new Point(0.0, 2.0), new Point(1.0, 4.0),
                                               new Point(2.0, 2.0), new Point(2.0, 0.0) ));
		
		Rectangle2D.Double rectangle1 = new Rectangle2D.Double(4.0, 0.0, 2.0, 2.0);
		
		Rectangle2D.Double rectangle2 = new Rectangle2D.Double(1.0, 0.0, 8.0, 2.0);
		
		Polygon polygon1 = rectangleToPolygon(rectangle1);
		Polygon polygon2 = rectangleToPolygon(rectangle2);
		
		System.out.println("poly = " + polygon + ",   rect1 = " + polygon1 + "   =>   poly and rect1 overlap? " + pyBool(polygon.overlaps(polygon1)));
		System.out.println("poly = " + polygon + ",   rect2 = " + polygon2 + "   =>   poly and rect2 overlap? " + pyBool(polygon.overlaps(polygon2)));
	}	
	
	private static String pyBool(boolean b) {
		return b ? "True" : "False";
	}

	private static Polygon rectangleToPolygon(Rectangle2D.Double rectangle) {
		return new Polygon(List.of( new Point(rectangle.x, rectangle.y),
									new Point(rectangle.x, rectangle.y + rectangle.height),
				                    new Point(rectangle.x + rectangle.width, rectangle.y + rectangle.height),
				                    new Point(rectangle.x + rectangle.width, rectangle.y) ));
	}
	
	private static class Polygon {
		
		public Polygon(List<Point> points) {
			vertices = points.stream().map( point -> new Vector(point.x, point.y) ).toList();
			computeAxes();
		}
		
		public boolean overlaps(Polygon other) {
			List<Vector> allAxes = new ArrayList<Vector>(axes);
			allAxes.addAll(other.axes);
	
			for ( Vector axis : allAxes ) {
		        Projection projection1 = projectionOnAxis(axis); 
		        Projection projection2 = other.projectionOnAxis(axis);
		        if ( ! projection1.overlaps(projection2) ) {
		        	return false;
		        }
			}
			
			return true;
	    }
		
		public Projection projectionOnAxis(Vector axis) {
			double min = Double.POSITIVE_INFINITY;
			double max = Double.NEGATIVE_INFINITY;
		
			for ( Vector vertex : vertices ) {
			    double p = axis.scalarProduct(vertex);
			    if ( p < min ) {
			        min = p;
			    }
			    if ( p > max ) {
			      max = p;
			    }
			}
			
			return new Projection(min, max);
	    }
		
		public String toString() {
			StringBuilder result = new StringBuilder("{ ");
			for ( int i = 0; i < vertices.size(); i++ ) {
				if ( i > 0 ) {
					result.append(", ");
				}
				result.append(vertices.get(i));
			}
			
			result.append(" }");
			return result.toString();			
		}
		
		private void computeAxes() {
	        axes = new ArrayList<Vector>();
            for ( int i = 0; i < vertices.size(); i++ ) {
                Vector vertex1 = vertices.get(i);
                Vector vertex2 = vertices.get(( i + 1 ) % vertices.size());
                Vector edge = vertex1.edgeWith(vertex2);
                axes.addLast(edge.perpendicular());
            }
        }
		
		private List<Vector> vertices;
	    private List<Vector> axes;
		
	}
	
	final record Vector(double x, double y) {			
		
	    public double scalarProduct(Vector other) {
	    	return x * other.x + y * other.y;
	    }
	    
	    public Vector edgeWith(Vector other) {
	    	return new Vector(x - other.x, y - other.y);
	    }
	    
	    public Vector perpendicular() {
	    	return new Vector(-y, x);
	    }
	    
	    public String toString() {
			return "{" + (long) x + ", " + (long) y + "}";
		}
	    		
	}

	final record Projection(double min, double max) {
		
		public boolean overlaps(Projection other) {
			return ! ( max < other.min || other.max < min );
		}

	}

	final record Point(double x, double y) { }

}

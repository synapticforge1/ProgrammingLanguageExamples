// Rosetta Code: Conjugate transpose - https://rosettacode.org/wiki/Conjugate_transpose
// Based on the Rosetta Code Java solution (GFDL 1.3), adapted to the shared test data and output of main_py.py. See ATTRIBUTION.md.
// Changed from the Rosetta Code code: the three matrices are main_py.py's; the printing is main_py.py's "%g%+gj" (Java's %g does not drop
// trailing zeros, so fmtG does it by hand) with the fields right-aligned and its wording ("Hermitian? True."); Main comes first for the single-file launcher.
import java.io.PrintStream;
import java.util.Arrays;
import java.util.List;

public final class Main {

	public static void main(String[] aArgs) throws Exception {
		System.setOut(new PrintStream(System.out, true, "UTF-8"));
		ComplexMatrix one = new ComplexMatrix( new Complex[][] { { new Complex(3, 0), new Complex(2, 1) },
											                     { new Complex(2, -1), new Complex(1, 0) } } );

		ComplexMatrix two = new ComplexMatrix(
			new Complex[][] { { new Complex(1, 0), new Complex(1, 0), new Complex(0, 0) },
			     			  { new Complex(0, 0), new Complex(1, 0), new Complex(1, 0) },
							  { new Complex(1, 0), new Complex(0, 0), new Complex(1, 0) } } );

		final double term = Math.sqrt(2.0) / 2.0;
		ComplexMatrix three = new ComplexMatrix( new Complex[][] { { new Complex(term, 0), new Complex(term, 0), new Complex(0, 0) },
																   { new Complex(0, -term), new Complex(0, term), new Complex(0, 0) },
																   { new Complex(0, 0), new Complex(0, 0), new Complex(0, 1) } } );

		List<ComplexMatrix> matricies = List.of( one, two, three );
		for ( ComplexMatrix matrix : matricies ) {
			System.out.println();
			System.out.println("Matrix:");
			matrix.display();
			System.out.println("Its conjugate transpose:");
			matrix.conjugateTranspose().display();
			System.out.println("Hermitian? " + yn(matrix.isHermitian()) + ".");
			System.out.println("Normal?    " + yn(matrix.isNormal()) + ".");
			System.out.println("Unitary?   " + yn(matrix.isUnitary()) + ".");
		}
	}

	static String yn(boolean b) {
		return b ? "True" : "False";
	}

	// C printf "%g" (6 significant digits) for the values here; plus = always show a sign
	static String fmtG(double x, boolean plus) {
		boolean neg = x < 0.0 || (x == 0.0 && 1.0 / x < 0.0);
		String sign = neg ? "-" : plus ? "+" : "";
		double a = Math.abs(x);
		if ( a == 0.0 ) return sign + "0";
		int exp = Integer.parseInt(String.format("%.5e", a).split("e")[1]);
		String body = String.format("%." + Math.max(0, 5 - exp) + "f", a);
		if ( body.contains(".") ) body = body.replaceAll("0+$", "").replaceAll("\\.$", "");
		return sign + body;
	}

}

final class ComplexMatrix {
	
	public ComplexMatrix(Complex[][] aData) {
		rowCount = aData.length;
        colCount = aData[0].length;
        data = Arrays.stream(aData).map( row -> Arrays.copyOf(row, row.length) ).toArray(Complex[][]::new);
	}  
	
	public ComplexMatrix multiply(ComplexMatrix aOther) {
        if ( colCount != aOther.rowCount ) { 
        	throw new RuntimeException("Incompatible matrix dimensions.");
        }        
        Complex[][] newData = new Complex[rowCount][aOther.colCount];
        Arrays.stream(newData).forEach( row -> Arrays.fill(row, new Complex(0, 0)) );
        for ( int row = 0; row < rowCount; row++ ) {
            for ( int col = 0; col < aOther.colCount; col++ ) {
                for ( int k = 0; k < colCount; k++ ) {
                    newData[row][col] = newData[row][col].add(data[row][k].multiply(aOther.data[k][col]));
                }
            }
        }
        return new ComplexMatrix(newData);
    }     

    public ComplexMatrix conjugateTranspose() {
    	if ( rowCount != colCount ) {
    		throw new IllegalArgumentException("Only applicable to a square matrix");
    	}    	
    	Complex[][] newData = new Complex[colCount][rowCount];
        for ( int row = 0; row < rowCount; row++ ) {
            for ( int col = 0; col < colCount; col++ ) {
                newData[col][row] = data[row][col].conjugate();
            }
        }
        return new ComplexMatrix(newData);
    }
    
    public static ComplexMatrix identity(int aSize) {
    	Complex[][] data = new Complex[aSize][aSize];
        for ( int row = 0; row < aSize; row++ ) {
        	for ( int col = 0; col < aSize; col++ ) {
        		data[row][col] = ( row == col ) ? new Complex(1, 0) : new Complex(0, 0);
        	}
        }
        return new ComplexMatrix(data);
    }
    
    public boolean equals(ComplexMatrix aOther) {    	
        if ( aOther.rowCount != rowCount || aOther.colCount != colCount ) {
        	return false;
        }        
        for ( int row = 0; row < rowCount; row++ ) {
            for ( int col = 0; col < colCount; col++ ) {
            	if ( data[row][col].subtract(aOther.data[row][col]).modulus() > EPSILON ) {
                	return false;
                }
            }
        }
        return true;
    }      
    
    public void display() {
        int width = 0;
        for ( Complex[] row : data ) {
        	for ( Complex c : row ) {
        		width = Math.max(width, c.toString().length());
        	}
        }
        for ( int row = 0; row < rowCount; row++ ) {
        	StringBuilder line = new StringBuilder();
            for ( int col = 0; col < colCount; col++ ) {
            	if ( col > 0 ) line.append(", ");
            	line.append(String.format("%" + width + "s", data[row][col].toString()));
            }
            System.out.println(line);
        }
    }
   
    public boolean isHermitian() {
    	return equals(conjugateTranspose());
    }
    
    public boolean isNormal() {
    	ComplexMatrix conjugateTranspose = conjugateTranspose();
    	return multiply(conjugateTranspose).equals(conjugateTranspose.multiply(this));
    }
    
    public boolean isUnitary() {
    	ComplexMatrix conjugateTranspose = conjugateTranspose();
    	return multiply(conjugateTranspose).equals(identity(rowCount)) &&
    		   conjugateTranspose.multiply(this).equals(identity(rowCount));
    }    
    
    private final int rowCount;
    private final int colCount;
    private final Complex[][] data;
    
    private static final double EPSILON = 0.000_000_000_001;
	
}

final class Complex {
	
	public Complex(double aReal, double aImag) {
		real = aReal;
		imag = aImag;
	}		
	
	public Complex add(Complex aOther) {
		return new Complex(real + aOther.real, imag + aOther.imag);
	}
	
	public Complex multiply(Complex aOther) {
		return new Complex(real * aOther.real - imag * aOther.imag, real * aOther.imag + imag * aOther.real);
	}
	
	public Complex negate() {
		return new Complex(-real, -imag);
	}
	
	public Complex subtract(Complex aOther) {
		return this.add(aOther.negate());
	}
	
	public Complex conjugate() {
		return new Complex(real, -imag);
	}
		
	public double modulus() {
		return Math.hypot(real, imag);
	}
	
	public boolean equals(Complex aOther) {
		return real == aOther.real && imag == aOther.imag;
	}
	
	@Override
	public String toString() {
		return Main.fmtG(real, false) + Main.fmtG(imag, true) + "j";
	}
	
	private final double real;
	private final double imag;
	
}

// Rosetta Code: Variable size/Set - https://rosettacode.org/wiki/Variable_size/Set
// Based on the Rosetta Code Java solution (GFDL 1.3), with the class renamed to Main and the shared variable list added. See ATTRIBUTION.md.
// Java has no sizeof and no complex type: the BYTES constants give the sizes, and a complex number is two of them.
public class Main {

	public static void main(String[] args) {
		System.out.println("The ranges of Java's primitive data types are:");
		System.out.println();
		System.out.println("A  Byte   variable has a range of " + Byte.MIN_VALUE + " to " + Byte.MAX_VALUE);
		System.out.println("A  Short  variable has a range of " + Short.MIN_VALUE + " to " + Short.MAX_VALUE);
		System.out.println("An Int    variable has a range of " + Integer.MIN_VALUE + " to " + Integer.MAX_VALUE);
		System.out.println("A  Long   variable has a range of " + Long.MIN_VALUE +" to " + Long.MAX_VALUE);
		System.out.println("A  Float  variable has a range of " + Float.MIN_VALUE + " to " + Float.MAX_VALUE);
		System.out.println("A  Double variable has a range of " + Double.MIN_VALUE + " to " + Double.MAX_VALUE);
		System.out.println();
		System.out.println("i: " + Integer.BYTES + " bytes");
		System.out.println("r: " + Character.BYTES + " bytes");
		System.out.println("f: " + Double.BYTES + " bytes");
		System.out.println("c: " + 2 * Double.BYTES + " bytes");
		System.out.println("iMin: " + Byte.BYTES + " bytes");
		System.out.println("rMin: " + Byte.BYTES + " bytes");
		System.out.println("fMin: " + Float.BYTES + " bytes");
		System.out.println("cMin: " + 2 * Float.BYTES + " bytes");
	}

}

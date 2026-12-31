// Rosetta Code: Dot product - https://rosettacode.org/wiki/Dot_product
// Based on the Rosetta Code Java solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md. The class is named Main for the single-file launcher, and the whole-number result prints without ".0" (as a long) to match the shared output.
public class Main {

	public static void main(String[] args) {
		double[] a = {1, 3, -5};
		double[] b = {4, -2, -1};

		System.out.println((long) dotProd(a,b));
	}

	public static double dotProd(double[] a, double[] b){
		if(a.length != b.length){
			throw new IllegalArgumentException("The dimensions have to be equal!");
		}
		double sum = 0;
		for(int i = 0; i < a.length; i++){
			sum += a[i] * b[i];
		}
		return sum;
	}
}

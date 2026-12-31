// Rosetta Code: Sum of a series - https://rosettacode.org/wiki/Sum_of_a_series
// Based on the Rosetta Code Vala solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
public static void main(){
	int i, start = 1, end = 1000;
	double sum = 0.0;
	
	for(i = start; i<= end; i++)
		sum += (1 / (double)(i * i));
	
	stdout.printf("%.14f\n", sum);
}

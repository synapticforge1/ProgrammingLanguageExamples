// Rosetta Code: Arrays - https://rosettacode.org/wiki/Arrays
// Based on the Rosetta Code Vala solution (GFDL 1.3), adapted to the shared test data (libgee is not available, so the fixed-length array is used). See ATTRIBUTION.md.
void main() {
    int[] array = new int[10];

    array[0] = 1;
    array[1] = 3;
    array[0] = 2;

    stdout.printf("%d\n", array[0]);
}

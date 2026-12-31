// Rosetta Code: Identity matrix - https://rosettacode.org/wiki/Identity_matrix
// Based on the Rosetta Code Vala solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
int main (string[] args) {
   int n = 5;
   int[,] array = new int[n, n];
   for (var i = 0; i < n; i ++) {
      for (var j = 0; j < n; j ++) {
         if (i == j) array[i,j] = 1;
         else array[i,j] = 0;
      }
   }
   print ("\nIdentity_Matrix_n5: \n\n");
   for (var i = 0; i < n; i ++) {
      print ("[");
      for (var j = 0; j < n; j ++) {
         print (j > 0 ? ", %d" : "%d", array[i,j]);
      }
      print ("]\n");
   }
   return 0;
}

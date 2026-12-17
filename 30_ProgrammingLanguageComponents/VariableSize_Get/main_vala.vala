// Rosetta Code: Variable size/Get - https://rosettacode.org/wiki/Variable_size/Get
// Based on the Rosetta Code Vala solution (GFDL 1.3), adapted to print more types. See ATTRIBUTION.md.
void main(){
  /* you can replace the int below with any of the vala supported datatypes
     see the vala documentation for valid datatypes.
  */
  print(@"$(sizeof(int))\n");
  print(@"$(sizeof(char))\n");
  print(@"$(sizeof(int64))\n");
  print(@"$(sizeof(double))\n");
  print(@"$(sizeof(size_t))\n");
}

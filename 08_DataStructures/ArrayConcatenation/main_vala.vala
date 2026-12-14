// Rosetta Code: Array concatenation - https://rosettacode.org/wiki/Array_concatenation
// Based on the Rosetta Code Vala solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
int[] array_concat(int[]a,int[]b){
	int[] c = new int[a.length + b.length];
	Memory.copy(c, a, a.length * sizeof(int));
	Memory.copy(&c[a.length], b, b.length * sizeof(int));
	return c;
}

string show(int[] v) {
	var sb = new StringBuilder("[");
	for (int i = 0; i < v.length; i++)
		sb.append_printf("%s%d", i == 0 ? "" : ", ", v[i]);
	sb.append("]");
	return sb.str;
}

void main(){
	int[] a = {1,2,3,4,5};
	int[] b = {6,6,6,6,6};
	int[] c = array_concat(a,b);
	print("%s ~ %s => %s\n", show(a), show(b), show(c));
}

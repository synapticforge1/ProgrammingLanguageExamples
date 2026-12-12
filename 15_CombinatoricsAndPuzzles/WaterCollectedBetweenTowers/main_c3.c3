// Rosetta Code: Water collected between towers - https://rosettacode.org/wiki/Water_collected_between_towers
// Transliterated from main_c.c (Rosetta Code has no C3 solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
module main;
import std::io;

fn void print_list(String label, int[] a)
{
	io::printf("%s[", label);
	foreach (i, v : a)
	{
		if (i > 0) io::printf(", ");
		io::printf("%d", v);
	}
	io::printn("]");
}

fn void show(int[] tower)
{
	int n = (int)tower.len;
	int[16] hl;
	int[16] hr;
	int[16] wl;
	int total = 0;
	for (int i = 0; i < n; i++)
	{
		hl[i] = 0;
		hr[i] = 0;
		for (int k = 0; k < i; k++) hl[i] = max(hl[i], tower[k]);
		for (int k = i + 1; k < n; k++) hr[i] = max(hr[i], tower[k]);
		wl[i] = max(min(hl[i], hr[i]) - tower[i], 0);
		total += wl[i];
	}
	print_list("highest_left:   ", hl[:n]);
	print_list("highest_right:  ", hr[:n]);
	print_list("water_level:    ", wl[:n]);
	print_list("tower_level:    ", tower);
	io::printfn("total_water:    %d\n", total);
}

fn void main()
{
	show((int[]){1, 5, 3, 7, 2});
	show((int[]){5, 3, 7, 2, 6, 4, 5, 9, 1, 2});
	show((int[]){2, 6, 3, 5, 2, 8, 1, 4, 2, 2, 5, 3, 5, 7, 4, 1});
	show((int[]){5, 5, 5, 5});
	show((int[]){5, 6, 7, 8});
	show((int[]){8, 7, 7, 6});
	show((int[]){6, 7, 10, 7, 6});
}

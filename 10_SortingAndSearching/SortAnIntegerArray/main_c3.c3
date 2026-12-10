// Rosetta Code: Sort an integer array - https://rosettacode.org/wiki/Sort_an_integer_array
// Transliterated from main_c.c (Rosetta Code has no C3 solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import std::io;
import std::sort;

fn void show(int[] nums)
{
	foreach (i, n : nums)
	{
		io::printf("%d%s", n, i == nums.len - 1 ? "\n" : " ");
	}
}

fn void main()
{
	int[5] nums = { 2, 4, 3, 1, 2 };
	show(&nums);
	sort::quicksort(nums[..]);
	show(&nums);
}

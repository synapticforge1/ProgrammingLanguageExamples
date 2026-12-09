// Rosetta Code: Sort an integer array - https://rosettacode.org/wiki/Sort_an_integer_array
// Transliterated from main_c.c (Rosetta Code has no Vala solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
void show(int[] a) {
    for (int i = 0; i < a.length; i++)
        print("%d%s", a[i], i == a.length - 1 ? "\n" : " ");
}

void main() {
    int[] nums = {2, 4, 3, 1, 2};
    show(nums);
    for (int i = 1; i < nums.length; i++) {  // insertion sort (no libgee available)
        int key = nums[i];
        int j = i - 1;
        while (j >= 0 && nums[j] > key) {
            nums[j + 1] = nums[j];
            j--;
        }
        nums[j + 1] = key;
    }
    show(nums);
}

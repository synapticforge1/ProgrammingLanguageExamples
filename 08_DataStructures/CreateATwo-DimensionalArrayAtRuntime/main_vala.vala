// Rosetta Code: Create a two-dimensional array at runtime - https://rosettacode.org/wiki/Create_a_two-dimensional_array_at_runtime
// Transliterated from main_c.c (Rosetta Code has no Vala solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
void main() {
    int rows = 4;
    int cols = 5;
    int[,] array = new int[rows, cols];

    for (int i = 0; i < rows; i++) {
        for (int j = 0; j < cols; j++) {
            array[i, j] = 1 + i + j;
        }
    }

    for (int i = 0; i < rows; i++) {
        var sb = new StringBuilder("[ ");
        for (int j = 0; j < cols; j++) {
            if (j > 0) sb.append(", ");
            sb.append(array[i, j].to_string());
        }
        sb.append(" ]");
        print("%s\n", sb.str);
    }
}

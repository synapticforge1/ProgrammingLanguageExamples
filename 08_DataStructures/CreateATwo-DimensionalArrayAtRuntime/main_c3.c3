// Rosetta Code: Create a two-dimensional array at runtime - https://rosettacode.org/wiki/Create_a_two-dimensional_array_at_runtime
// Transliterated from main_c.c (Rosetta Code has no C3 solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import std::io;

fn void main()
{
    int rows = 4;
    int cols = 5;

    // one block of rows * cols ints, indexed as array[row * cols + col]
    int[] data = mem::new_array(int, (sz)(rows * cols));
    defer free(data);

    for (int i = 0; i < rows; i++)
    {
        for (int j = 0; j < cols; j++)
        {
            data[i * cols + j] = 1 + i + j;
        }
    }

    for (int i = 0; i < rows; i++)
    {
        io::print("[ ");
        for (int j = 0; j < cols; j++)
        {
            if (j > 0) io::print(", ");
            io::printf("%d", data[i * cols + j]);
        }
        io::printn(" ]");
    }
}

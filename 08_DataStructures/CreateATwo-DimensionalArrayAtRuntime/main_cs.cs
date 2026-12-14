// Rosetta Code: Create a two-dimensional array at runtime - https://rosettacode.org/wiki/Create_a_two-dimensional_array_at_runtime
// Based on the Rosetta Code C# solution (GFDL 1.3), adapted to the shared test data (the RC code does not run as written). See ATTRIBUTION.md.
int rows = 4, cols = 5;  // read from the console on the RC page

int[,] myArray = new int[rows, cols];
for (int i = 0; i < rows; i++)
    for (int j = 0; j < cols; j++)
        myArray[i, j] = 1 + i + j;

for (int i = 0; i < rows; i++)
{
    var parts = new string[cols];
    for (int j = 0; j < cols; j++) parts[j] = myArray[i, j].ToString();
    Console.WriteLine("[ " + string.Join(", ", parts) + " ]");
}

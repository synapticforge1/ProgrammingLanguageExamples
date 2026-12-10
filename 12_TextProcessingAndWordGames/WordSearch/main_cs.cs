// Rosetta Code: Word search - https://rosettacode.org/wiki/Word_search
// Based on the Rosetta Code C# solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
using System;
using System.Collections.Generic;
using System.IO;
using System.Text.RegularExpressions;

int[][] dirs = { new[] { 1, 0 }, new[] { 0, 1 }, new[] { 1, 1 }, new[] { 1, -1 },
                 new[] { -1, 0 }, new[] { 0, -1 }, new[] { -1, -1 }, new[] { -1, 1 } };
const int nRows = 10;
const int nCols = 10;
const int gridSize = nRows * nCols;
const int minWords = 25;

// Shared generator (same in every language of this example): 32-bit LCG, fixed seed.
uint state = 12345;

// Next pseudo-random integer in 0..n-1.
int Rnd(int n)
{
    state = unchecked(state * 1664525u + 1013904223u);
    return (int)((state >> 8) % (uint)n);
}

void Shuffle(List<string> a)
{
    for (int i = a.Count - 1; i > 0; i--)
    {
        int j = Rnd(i + 1);
        (a[i], a[j]) = (a[j], a[i]);
    }
}

List<string> ReadWords(string fileName)
{
    var rx = new Regex("^[a-z]{3," + Math.Max(nRows, nCols) + "}$");
    var words = new List<string>();
    foreach (var line in File.ReadAllLines(fileName))
    {
        var s = line.Trim().ToLowerInvariant();
        if (rx.IsMatch(s)) words.Add(s);
    }
    return words;
}

int PlaceMessage(Grid grid, string msg)
{
    msg = Regex.Replace(msg.ToUpperInvariant(), "[^A-Z]", "");
    int messageLen = msg.Length;
    if (messageLen > 0 && messageLen < gridSize)
    {
        int gapSize = gridSize / messageLen;
        for (int i = 0; i < messageLen; i++)
        {
            int pos = i * gapSize + Rnd(gapSize + 1);
            grid.Cells[pos / nCols, pos % nCols] = msg[i];
        }
        return messageLen;
    }
    return 0;
}

int TryLocation(Grid grid, string word, int dir, int pos)
{
    int r = pos / nCols;
    int c = pos % nCols;
    int len = word.Length;

    // check bounds
    if ((dirs[dir][0] == 1 && (len + c) > nCols) || (dirs[dir][0] == -1 && (len - 1) > c) ||
        (dirs[dir][1] == 1 && (len + r) > nRows) || (dirs[dir][1] == -1 && (len - 1) > r))
        return 0;

    int rr = r, cc = c, i, overlaps = 0;

    // check cells
    for (i = 0; i < len; i++)
    {
        if (grid.Cells[rr, cc] != ' ' && grid.Cells[rr, cc] != word[i]) return 0;
        cc += dirs[dir][0];
        rr += dirs[dir][1];
    }

    // place
    rr = r; cc = c;
    for (i = 0; i < len; i++)
    {
        if (grid.Cells[rr, cc] == word[i]) overlaps++;
        else grid.Cells[rr, cc] = word[i];
        if (i < len - 1)
        {
            cc += dirs[dir][0];
            rr += dirs[dir][1];
        }
    }

    int lettersPlaced = len - overlaps;
    if (lettersPlaced > 0) grid.Solutions.Add($"{word,-10} ({c},{r})({cc},{rr})");
    return lettersPlaced;
}

int TryPlaceWord(Grid grid, string word)
{
    int randDir = Rnd(dirs.Length);
    int randPos = Rnd(gridSize);
    for (int d = 0; d < dirs.Length; d++)
    {
        int dir = (d + randDir) % dirs.Length;
        for (int p = 0; p < gridSize; p++)
        {
            int pos = (p + randPos) % gridSize;
            int lettersPlaced = TryLocation(grid, word, dir, pos);
            if (lettersPlaced > 0) return lettersPlaced;
        }
    }
    return 0;
}

Grid? CreateWordSearch(List<string> words)
{
    Grid? grid = null;
    int numAttempts = 0;
    while (++numAttempts <= 100)
    {
        Shuffle(words);
        grid = new Grid();
        int messageLen = PlaceMessage(grid, "Rosetta Code");
        int target = gridSize - messageLen;
        int cellsFilled = 0;
        foreach (var word in words)
        {
            cellsFilled += TryPlaceWord(grid, word);
            if (cellsFilled == target)
            {
                if (grid.Solutions.Count >= minWords)
                {
                    grid.NumAttempts = numAttempts;
                    return grid;
                }
                break; // grid is full but we didn't pack enough words, start over
            }
        }
    }
    return grid;
}

void PrintResult(Grid? grid)
{
    if (grid == null || grid.NumAttempts == 0)
    {
        Console.WriteLine("No grid to display");
        return;
    }
    int size = grid.Solutions.Count;
    Console.WriteLine("Attempts: " + grid.NumAttempts);
    Console.WriteLine("Number of words: " + size);
    Console.WriteLine("\n     0  1  2  3  4  5  6  7  8  9\n");
    for (int r = 0; r < nRows; r++)
    {
        Console.Write($"{r}   ");
        for (int c = 0; c < nCols; c++) Console.Write($" {grid.Cells[r, c]} ");
        Console.WriteLine();
    }
    Console.WriteLine();
    for (int i = 0; i < size - 1; i += 2)
        Console.WriteLine($"{grid.Solutions[i]}   {grid.Solutions[i + 1]}");
    if (size % 2 == 1) Console.WriteLine(grid.Solutions[size - 1]);
}

PrintResult(CreateWordSearch(ReadWords("rsc/unixdict.txt")));

class Grid
{
    public int NumAttempts;
    public char[,] Cells = new char[10, 10];
    public List<string> Solutions = new();

    public Grid()
    {
        for (int r = 0; r < 10; r++)
            for (int c = 0; c < 10; c++) Cells[r, c] = ' ';
    }
}

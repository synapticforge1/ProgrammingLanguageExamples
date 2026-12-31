// Rosetta Code: Gauss-Jordan matrix inversion - https://rosettacode.org/wiki/Gauss-Jordan_matrix_inversion
// Based on the Rosetta Code Java solution (GFDL 1.3), adapted to the shared test data and output format (main_py.py: the two matrices A and B, numpy-style brackets, one space between width-10 values; Main and Matrix share one file). See ATTRIBUTION.md.
import java.io.PrintStream;
import java.util.Locale;

public class Main {
    public static void main(String[] args) throws Exception {
        System.setOut(new PrintStream(System.out, true, "UTF-8"));
        Matrix a = new Matrix(3, 3);
        double[][] av = {{1, 2, 3}, {4, 1, 6}, {7, 8, 9}};
        for (int row = 0; row < 3; ++row)
            for (int column = 0; column < 3; ++column)
                a.set(row, column, av[row][column]);
        System.out.println("Inverse of A is :");
        System.out.println();
        a.inverse().print();

        Matrix b = new Matrix(3, 3);
        double[][] bv = {{2, -1, 0}, {-1, 2, -1}, {0, -1, 2}};
        for (int row = 0; row < 3; ++row)
            for (int column = 0; column < 3; ++column)
                b.set(row, column, bv[row][column]);
        System.out.println("Inverse of B is :");
        System.out.println();
        b.inverse().print();
    }
}

class Matrix {
    private int rows;
    private int columns;
    private double[][] elements;

    public Matrix(int rows, int columns) {
        this.rows = rows;
        this.columns = columns;
        elements = new double[rows][columns];
    }

    public void set(int row, int column, double value) {
        elements[row][column] = value;
    }

    public double get(int row, int column) {
        return elements[row][column];
    }

    public void print() {
        for (int row = 0; row < rows; ++row) {
            System.out.print(row == 0 ? "[[" : " [");
            for (int column = 0; column < columns; ++column) {
                if (column > 0)
                    System.out.print(' ');
                System.out.print(String.format(Locale.ROOT, "%10.6f", elements[row][column]));
            }
            System.out.println(row == rows - 1 ? "]]" : "]");
        }
        System.out.println();
    }

    // Returns the inverse of this matrix
    public Matrix inverse() {
        assert(rows == columns);
        // Augment by identity matrix
        Matrix tmp = new Matrix(rows, columns * 2);
        for (int row = 0; row < rows; ++row) {
            System.arraycopy(elements[row], 0, tmp.elements[row], 0, columns);
            tmp.elements[row][row + columns] = 1;
        }
        tmp.toReducedRowEchelonForm();
        Matrix inv = new Matrix(rows, columns);
        for (int row = 0; row < rows; ++row)
            System.arraycopy(tmp.elements[row], columns, inv.elements[row], 0, columns);
        return inv;
    }

    // Converts this matrix into reduced row echelon form
    public void toReducedRowEchelonForm() {
        for (int row = 0, lead = 0; row < rows && lead < columns; ++row, ++lead) {
            int i = row;
            while (elements[i][lead] == 0) {
                if (++i == rows) {
                    i = row;
                    if (++lead == columns)
                        return;
                }
            }
            swapRows(i, row);
            if (elements[row][lead] != 0) {
                double f = elements[row][lead];
                for (int column = 0; column < columns; ++column)
                    elements[row][column] /= f;
            }
            for (int j = 0; j < rows; ++j) {
                if (j == row)
                    continue;
                double f = elements[j][lead];
                for (int column = 0; column < columns; ++column)
                    elements[j][column] -= f * elements[row][column];
            }
        }
    }

    private void swapRows(int i, int j) {
        double[] tmp = elements[i];
        elements[i] = elements[j];
        elements[j] = tmp;
    }
}

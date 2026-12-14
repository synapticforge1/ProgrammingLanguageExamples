// Rosetta Code: Multi-dimensional array - https://rosettacode.org/wiki/Multi-dimensional_array
// Transliterated from main_py.py (the Rosetta Code Java solution shows the 4-D array task, which the shared output does not cover). Task text: GFDL 1.3. See ATTRIBUTION.md.
import java.util.ArrayList;
import java.util.List;

public class Main {
    // A 2-D array kept in one flat array; fortran selects column-major (order='F') storage.
    record Matrix(int[] data, int rows, int cols, boolean fortran) {
        int get(int i, int j) {
            return data[fortran ? j * rows + i : i * cols + j];
        }
    }

    static String formatVec(List<Integer> v) {
        StringBuilder sb = new StringBuilder("[");
        for (int k = 0; k < v.size(); k++) {
            if (k > 0) sb.append(' ');
            sb.append(v.get(k));
        }
        return sb.append(']').toString();
    }

    static void printMatrix(String name, Matrix m) {
        System.out.println(name + ":");
        for (int i = 0; i < m.rows(); i++) {
            List<Integer> row = new ArrayList<>();
            for (int j = 0; j < m.cols(); j++) row.add(m.get(i, j));
            System.out.println((i == 0 ? "[" : " ") + formatVec(row) + (i == m.rows() - 1 ? "]" : ""));
        }
        System.out.println();
    }

    // a.reshape(-1): row by row (C order)
    static List<Integer> reshape(Matrix m) {
        List<Integer> out = new ArrayList<>();
        for (int i = 0; i < m.rows(); i++)
            for (int j = 0; j < m.cols(); j++) out.add(m.get(i, j));
        return out;
    }

    // a.reshape(-1, order='F'): column by column
    static List<Integer> reshapeOrderF(Matrix m) {
        List<Integer> out = new ArrayList<>();
        for (int j = 0; j < m.cols(); j++)
            for (int i = 0; i < m.rows(); i++) out.add(m.get(i, j));
        return out;
    }

    public static void main(String[] args) {
        Matrix a = new Matrix(new int[] {1, 2, 3, 4}, 2, 2, false); // stored 1 2 3 4, row-major
        Matrix b = new Matrix(new int[] {1, 3, 2, 4}, 2, 2, true); // same values, stored column-major

        printMatrix("a", a);
        printMatrix("b", b);
        System.out.println("reshaped a:\n" + formatVec(reshape(a)) + "\n");
        System.out.println("reshaped b:\n" + formatVec(reshape(b)) + "\n");
        System.out.println("reshaped b order a:\n" + formatVec(reshapeOrderF(b)));
    }
}

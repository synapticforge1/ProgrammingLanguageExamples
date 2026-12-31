// Rosetta Code: Multiple regression - https://rosettacode.org/wiki/Multiple_regression
// Transliterated from main_rs.rs (Rosetta Code has no Vala solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// The coefficients print with 4 decimals (D74): the last digits of the full values differ by algorithm, CPU and library.
double[,] transpose (double[,] matrix) {
    int rows = matrix.length[0], cols = matrix.length[1];
    var result = new double[cols, rows];
    for (int i = 0; i < rows; i++) {
        for (int j = 0; j < cols; j++) result[j, i] = matrix[i, j];
    }
    return result;
}

double[,] matrix_multiply (double[,] a, double[,] b) {
    int a_rows = a.length[0], a_cols = a.length[1], b_cols = b.length[1];
    var result = new double[a_rows, b_cols];
    for (int i = 0; i < a_rows; i++) {
        for (int j = 0; j < b_cols; j++) {
            for (int k = 0; k < a_cols; k++) result[i, j] += a[i, k] * b[k, j];
        }
    }
    return result;
}

double[,] inverse (double[,] matrix) {
    int n = matrix.length[0];
    var augmented = new double[n, 2 * n];
    for (int i = 0; i < n; i++) {
        for (int j = 0; j < n; j++) augmented[i, j] = matrix[i, j];
        augmented[i, n + i] = 1.0;
    }

    // Gaussian elimination
    for (int i = 0; i < n; i++) {
        double max_el = Math.fabs (augmented[i, i]);
        int max_row = i;
        for (int k = i + 1; k < n; k++) {
            if (Math.fabs (augmented[k, i]) > max_el) {
                max_el = Math.fabs (augmented[k, i]);
                max_row = k;
            }
        }

        for (int j = 0; j < 2 * n; j++) {
            double t = augmented[i, j];
            augmented[i, j] = augmented[max_row, j];
            augmented[max_row, j] = t;
        }

        for (int k = i + 1; k < n; k++) {
            double factor = augmented[k, i] / augmented[i, i];
            for (int j = i; j < 2 * n; j++) augmented[k, j] -= factor * augmented[i, j];
        }
    }

    // Back substitution
    for (int i = n - 1; i >= 0; i--) {
        for (int j = i - 1; j >= 0; j--) {
            double factor = augmented[j, i] / augmented[i, i];
            for (int k = 2 * n - 1; k >= i; k--) augmented[j, k] -= factor * augmented[i, k];
        }
        double divisor = augmented[i, i];
        for (int j = 2 * n - 1; j >= i; j--) augmented[i, j] /= divisor;
    }

    var result = new double[n, n];
    for (int i = 0; i < n; i++) {
        for (int j = 0; j < n; j++) result[i, j] = augmented[i, n + j];
    }
    return result;
}

void main () {
    double[] height = {
        1.47, 1.50, 1.52, 1.55, 1.57, 1.60, 1.63, 1.65, 1.68, 1.70, 1.73, 1.75, 1.78, 1.80, 1.83
    };
    double[] weight = {
        52.21, 53.12, 54.48, 55.84, 57.20, 58.57, 59.93, 61.29, 63.11, 64.47, 66.28, 68.10, 69.92,
        72.19, 74.46
    };

    var x = new double[height.length, 3]; // X matrix: [1.0, h, h^2]
    var y = new double[weight.length, 1]; // y matrix: [w]
    for (int i = 0; i < height.length; i++) {
        x[i, 0] = 1.0;
        x[i, 1] = height[i];
        x[i, 2] = height[i] * height[i];
        y[i, 0] = weight[i];
    }

    var xt = transpose (x);
    var xtx = matrix_multiply (xt, x);
    var xtx_inv = inverse (xtx);
    var xtx_inv_xt = matrix_multiply (xtx_inv, xt);
    var result = matrix_multiply (xtx_inv_xt, y);

    print ("[%.4f %.4f %.4f]\n", result[0, 0], result[1, 0], result[2, 0]);
}

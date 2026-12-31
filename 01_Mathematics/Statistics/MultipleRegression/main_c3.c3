// Rosetta Code: Multiple regression - https://rosettacode.org/wiki/Multiple_regression
// Transliterated from main_rs.rs (Rosetta Code has no C3 solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// The coefficients print with 4 decimals (D74): the last digits of the full values differ by algorithm, CPU and library.
import std::io;
import std::math;

const int M = 15; // observations
const int N = 3;  // coefficients

fn double[M][N] transpose(double[N][M]* matrix)
{
    double[M][N] result;
    for (int i = 0; i < M; i++)
    {
        for (int j = 0; j < N; j++) result[j][i] = (*matrix)[i][j];
    }
    return result;
}

// product of an a_rows x a_cols and an a_cols x b_cols matrix, all in row-major order
fn void matrix_multiply(double* a, double* b, double* result, int a_rows, int a_cols, int b_cols)
{
    for (int i = 0; i < a_rows; i++)
    {
        for (int j = 0; j < b_cols; j++)
        {
            double sum = 0;
            for (int k = 0; k < a_cols; k++) sum += a[i * a_cols + k] * b[k * b_cols + j];
            result[i * b_cols + j] = sum;
        }
    }
}

fn double[N][N] inverse(double[N][N]* matrix)
{
    double[2 * N][N] augmented;
    for (int i = 0; i < N; i++)
    {
        for (int j = 0; j < N; j++)
        {
            augmented[i][j] = (*matrix)[i][j];
            augmented[i][j + N] = i == j ? 1.0 : 0.0;
        }
    }

    // Gaussian elimination
    for (int i = 0; i < N; i++)
    {
        double max_el = math::abs(augmented[i][i]);
        int max_row = i;
        for (int k = i + 1; k < N; k++)
        {
            if (math::abs(augmented[k][i]) > max_el)
            {
                max_el = math::abs(augmented[k][i]);
                max_row = k;
            }
        }

        double[2 * N] row = augmented[i];
        augmented[i] = augmented[max_row];
        augmented[max_row] = row;

        for (int k = i + 1; k < N; k++)
        {
            double factor = augmented[k][i] / augmented[i][i];
            for (int j = i; j < 2 * N; j++) augmented[k][j] -= factor * augmented[i][j];
        }
    }

    // Back substitution
    for (int i = N - 1; i >= 0; i--)
    {
        for (int j = i - 1; j >= 0; j--)
        {
            double factor = augmented[j][i] / augmented[i][i];
            for (int k = 2 * N - 1; k >= i; k--) augmented[j][k] -= factor * augmented[i][k];
        }
        double divisor = augmented[i][i];
        for (int j = 2 * N - 1; j >= i; j--) augmented[i][j] /= divisor;
    }

    double[N][N] result;
    for (int i = 0; i < N; i++)
    {
        for (int j = 0; j < N; j++) result[i][j] = augmented[i][j + N];
    }
    return result;
}

fn void main()
{
    double[M] height = {
        1.47, 1.50, 1.52, 1.55, 1.57, 1.60, 1.63, 1.65, 1.68, 1.70, 1.73, 1.75, 1.78, 1.80, 1.83
    };
    double[M] weight = {
        52.21, 53.12, 54.48, 55.84, 57.20, 58.57, 59.93, 61.29, 63.11, 64.47, 66.28, 68.10, 69.92,
        72.19, 74.46
    };

    // X matrix: [1.0, h, h^2]
    double[N][M] x;
    foreach (i, h : height) x[i] = { 1.0, h, h * h };

    double[M][N] xt = transpose(&x);
    double[N][N] xtx;
    matrix_multiply(&xt[0][0], &x[0][0], &xtx[0][0], N, M, N);
    double[N][N] xtx_inv = inverse(&xtx);
    double[M][N] xtx_inv_xt;
    matrix_multiply(&xtx_inv[0][0], &xt[0][0], &xtx_inv_xt[0][0], N, N, M);
    double[N] result;
    matrix_multiply(&xtx_inv_xt[0][0], &weight[0], &result[0], N, M, 1);

    io::printfn("[%.4f %.4f %.4f]", result[0], result[1], result[2]);
}

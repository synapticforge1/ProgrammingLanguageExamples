# Rosetta Code: Multiple regression - https://rosettacode.org/wiki/Multiple_regression
# Transliterated from main_rs.rs (Rosetta Code has no Mojo solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# /// end-conda-script
# The coefficients print with 4 decimals (D74): the last digits of the full values differ by algorithm, CPU and library.


def transpose(matrix: List[List[Float64]]) -> List[List[Float64]]:
    var result = List[List[Float64]]()
    for j in range(len(matrix[0])):
        var row = List[Float64]()
        for i in range(len(matrix)):
            row.append(matrix[i][j])
        result.append(row^)
    return result^


def matrix_multiply(a: List[List[Float64]], b: List[List[Float64]]) -> List[List[Float64]]:
    var result = List[List[Float64]]()
    for i in range(len(a)):
        var row = List[Float64](length=len(b[0]), fill=0.0)
        for j in range(len(b[0])):
            for k in range(len(b)):
                row[j] += a[i][k] * b[k][j]
        result.append(row^)
    return result^


def inverse(matrix: List[List[Float64]]) -> List[List[Float64]]:
    var n = len(matrix)
    var augmented = List[List[Float64]]()
    for i in range(n):
        var row = matrix[i].copy()
        for j in range(n):
            row.append(1.0 if i == j else 0.0)
        augmented.append(row^)

    # Gaussian elimination
    for i in range(n):
        var max_el = abs(augmented[i][i])
        var max_row = i
        for k in range(i + 1, n):
            if abs(augmented[k][i]) > max_el:
                max_el = abs(augmented[k][i])
                max_row = k

        if max_row != i:
            augmented.swap_elements(i, max_row)

        for k in range(i + 1, n):
            var factor = augmented[k][i] / augmented[i][i]
            for j in range(i, 2 * n):
                augmented[k][j] -= factor * augmented[i][j]

    # Back substitution
    for i in reversed(range(n)):
        for j in reversed(range(i)):
            var factor = augmented[j][i] / augmented[i][i]
            for k in reversed(range(i, 2 * n)):
                augmented[j][k] -= factor * augmented[i][k]
        var divisor = augmented[i][i]
        for j in range(i, 2 * n):
            augmented[i][j] /= divisor

    var result = List[List[Float64]]()
    for i in range(n):
        var row = List[Float64]()
        for j in range(n, 2 * n):
            row.append(augmented[i][j])
        result.append(row^)
    return result^


# Note (Mojo 1.2.0): format() takes no precision such as {:.4f}, so fixed4() writes the decimals by hand.
def fixed4(x: Float64) -> String:
    var v = Int(abs(x) * 10000.0 + 0.5)
    var decimals = String(v % 10000)
    while decimals.byte_length() < 4:
        decimals = "0" + decimals
    return String("-" if x < 0 else "") + String(v // 10000) + "." + decimals


def main():
    var height: List[Float64] = [1.47, 1.50, 1.52, 1.55, 1.57, 1.60, 1.63, 1.65, 1.68, 1.70, 1.73, 1.75, 1.78, 1.80, 1.83]
    var weight: List[Float64] = [52.21, 53.12, 54.48, 55.84, 57.20, 58.57, 59.93, 61.29, 63.11, 64.47, 66.28, 68.10, 69.92, 72.19, 74.46]

    var x = List[List[Float64]]()  # X matrix: [1.0, h, h^2]
    var y = List[List[Float64]]()  # y matrix: [w]
    for i in range(len(height)):
        x.append([1.0, height[i], height[i] * height[i]])
        y.append([weight[i]])

    var xt = transpose(x)
    var xtx = matrix_multiply(xt, x)
    var xtx_inv = inverse(xtx)
    var xtx_inv_xt = matrix_multiply(xtx_inv, xt)
    var result = matrix_multiply(xtx_inv_xt, y)

    var text = List[String]()
    for i in range(len(result)):
        text.append(fixed4(result[i][0]))
    print("[" + " ".join(text) + "]")

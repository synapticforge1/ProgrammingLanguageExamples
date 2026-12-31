# Rosetta Code: Thiele's interpolation formula - https://rosettacode.org/wiki/Thiele's_interpolation_formula
# Existing Python version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
# Changed (D74): prints 10 decimals instead of 15: reciprocal differences magnify rounding, so one last-bit difference between math libraries can change the later ones.
import math

def thiele_interpolator(x, y):
    ρ = [[yi] * (len(y) - i) for i, yi in enumerate(y)]
    for i in range(len(ρ) - 1):
        ρ[i][1] = (x[i] - x[i + 1]) / (ρ[i][0] - ρ[i + 1][0])
    for i in range(2, len(ρ)):
        for j in range(len(ρ) - i):
            ρ[j][i] = (x[j] - x[j + i]) / (ρ[j][i - 1] - ρ[j + 1][i - 1]) + ρ[j + 1][i - 2]
    ρ0 = ρ[0]
    
    def interpolate(xin):
        a = 0.0
        for i in range(len(ρ0) - 1, 1, -1):
            a = (xin - x[i - 1]) / (ρ0[i] - ρ0[i - 2] + a)
        return y[0] + (xin - x[0]) / (ρ0[1] + a)
    
    return interpolate

def main():
    # task 1: build 32 row trig table
    x_val = [i * 0.05 for i in range(32)]
    t_sin = [math.sin(x) for x in x_val]
    t_cos = [math.cos(x) for x in x_val]
    t_tan = [math.tan(x) for x in x_val]

    # task 2: define inverses
    i_sin = thiele_interpolator(t_sin, x_val)
    i_cos = thiele_interpolator(t_cos, x_val)
    i_tan = thiele_interpolator(t_tan, x_val)

    # task 3: demonstrate identities
    print(f"{6 * i_sin(0.5):.10f}")
    print(f"{3 * i_cos(0.5):.10f}")
    print(f"{4 * i_tan(1.0):.10f}")

if __name__ == "__main__":
    main()


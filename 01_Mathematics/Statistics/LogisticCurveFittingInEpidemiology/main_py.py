# /// script
# dependencies = [
#     "numpy>=2.4.0",
#     "scipy>=1.16.3",
# ]
# ///
# Rosetta Code: Logistic curve fitting in epidemiology - https://rosettacode.org/wiki/Logistic_curve_fitting_in_epidemiology
# Existing Python version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
# Changed (D74): the covariance is printed with 4 significant digits, because its later digits depend on the optimiser (scipy takes the slopes one step before its final r: 2.46164e-08; at the minimum it is 2.46161e-08).

import numpy as np # type: ignore
import scipy.optimize as opt # type: ignore

n0, K = 27, 7_800_000_000

def f(t, r):
    return (n0 * np.exp(r * t)) / (( 1 + n0 * (np.exp(r * t) - 1) / K))

if __name__=="__main__":
    y = [
    27,     27,     27,     44,     44,     59,     59,      59,
    59,     59,     59,     59,     59,     60,     60,      61,
    61,     66,     83,     219,    239,    392,    534,     631,
    897,    1350,   2023,   2820,   4587,   6067,   7823,    9826,
    11946,  14554,  17372,  20615,  24522,  28273,  31491,   34933,
    37552,  40540,  43105,  45177,  60328,  64543,  67103,   69265,
    71332,  73327,  75191,  75723,  76719,  77804,  78812,   79339,
    80132,  80995,  82101,  83365,  85203,  87024,  89068,   90664,
    93077,  95316,  98172,  102133, 105824, 109695, 114232,  118610,
    125497, 133852, 143227, 151367, 167418, 180096, 194836,  213150,
    242364, 271106, 305117, 338133, 377918, 416845, 468049,  527767,
    591704, 656866, 715353, 777796, 851308, 928436, 1000249, 1082054, 1174652,
    ]
    x = np.linspace(0.0, 96, 97)

    r, cov = opt.curve_fit(f, x, y, [0.5])

    # Our answer for r given the world data and simplistic model
    print("The r for the world Covid-19 data is:", r,
        ", with covariance of", np.array2string(cov, precision=3))   
    print("The calculated R0 is then", np.exp(12 * r))
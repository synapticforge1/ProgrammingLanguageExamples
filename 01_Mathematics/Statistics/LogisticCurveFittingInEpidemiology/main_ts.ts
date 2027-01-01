// Rosetta Code: Logistic curve fitting in epidemiology - https://rosettacode.org/wiki/Logistic_curve_fitting_in_epidemiology
// Existing TypeScript version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Changed (D74): the covariance is printed with 4 significant digits, because its later digits depend on the optimiser.
// @ts-ignore: Deno JSR import
import { levenbergMarquardt } from "npm:ml-levenberg-marquardt@5.1.0";

const n0 = 27;
const K = 7_800_000_000;

const y = [
    27, 27, 27, 44, 44, 59, 59, 59, 59, 59, 59, 59, 59, 60, 60, 61, 61, 66, 83, 219, 239, 392, 534, 631, 897, 1350, 2023, 2820, 4587, 6067, 7823, 9826, 11946, 14554, 17372, 20615, 24522, 28273, 31491, 34933, 37552, 40540, 43105, 45177, 60328, 64543, 67103, 69265, 71332, 73327, 75191, 75723, 76719, 77804, 78812, 79339, 80132, 80995, 82101, 83365, 85203, 87024, 89068, 90664, 93077, 95316, 98172, 102133, 105824, 109695, 114232, 118610, 125497, 133852, 143227, 151367, 167418, 180096, 194836, 213150, 242364, 271106, 305117, 338133, 377918, 416845, 468049, 527767, 591704, 656866, 715353, 777796, 851308, 928436, 1000249, 1082054, 1174652
];
const t = Array.from({ length: y.length }, (_, i) => i);

const logisticModel = ([r]: number[]) => (t: number) => 
    (n0 * Math.exp(r * t)) / (1 + n0 * (Math.exp(r * t) - 1) / K);

const result = levenbergMarquardt({ x: t, y }, logisticModel, {
    initialValues: [0.5],
    damping: 1.5,
    gradientDifference: 1e-7
});

const r = result.parameterValues[0];

// Manual calculation of Covariance to match Python's opt.curve_fit
let jt_j = 0;
for (let i = 0; i < t.length; i++) {
    const exp_rt = Math.exp(r * t[i]);
    const denom = 1 + (n0 / K) * (exp_rt - 1);
    const df_dr = (n0 * t[i] * exp_rt * (1 - n0 / K)) / (denom ** 2);
    jt_j += df_dr * df_dr;
}
const sse = result.parameterError;
const cov = (1 / jt_j) * (sse / (y.length - 1));

// Note (JavaScript): toExponential writes e-8 where C and Python write e-08, so the zero is added.
console.log(`The r for the world Covid-19 data is: [${r.toFixed(8)}] , with covariance of [[${cov.toExponential(3).replace("e-", "e-0")}]]`);
console.log(`The calculated R0 is then [${Math.exp(12 * r).toFixed(7)}]`);
# Rosetta Code: Logistic curve fitting in epidemiology - https://rosettacode.org/wiki/Logistic_curve_fitting_in_epidemiology
# Adapted from the Rosetta Code Julia solution (GFDL 1.3), updated for a run without packages (curve_fit of LsqFit is written out). See ATTRIBUTION.md.
# The covariance of r, as in main_py.py, replaces the confidence interval; it is printed with 4 significant digits, which every optimiser reaches.
using LinearAlgebra
using Printf

const K = 7_800_000_000  # approximate world population
const n0 = 27  # starting at day 0 with 27 Chinese cases

""" The model for logistic regression with a given r """
@. model(t, r) = (n0 * exp(r * t)) / (( 1 + n0 * (exp(r * t) - 1) / K))

# Daily world totals of covid cases, all countries
ydata = [
    27, 27, 27, 44, 44, 59, 59, 59, 59, 59, 59, 59, 59, 60, 60,
    61, 61, 66, 83, 219, 239, 392, 534, 631, 897, 1350, 2023, 2820,
    4587, 6067, 7823, 9826, 11946, 14554, 17372, 20615, 24522, 28273,
    31491, 34933, 37552, 40540, 43105, 45177, 60328, 64543, 67103,
    69265, 71332, 73327, 75191, 75723, 76719, 77804, 78812, 79339,
    80132, 80995, 82101, 83365, 85203, 87024, 89068, 90664, 93077,
    95316, 98172, 102133, 105824, 109695, 114232, 118610, 125497,
    133852, 143227, 151367, 167418, 180096, 194836, 213150, 242364,
    271106, 305117, 338133, 377918, 416845, 468049, 527767, 591704,
    656866, 715353, 777796, 851308, 928436, 1000249, 1082054, 1174652,
]
tdata = collect(LinRange(0.0, 96, 97))

# starting approximation for r of 1/2
rparam = [0.5]

""" The slopes of the model in each parameter, by central differences """
function jacobian(model, t, p)
    J = zeros(length(t), length(p))
    for j in eachindex(p)
        h = zeros(length(p))
        h[j] = 1e-6
        J[:, j] = (model(t, p + h) - model(t, p - h)) / 2e-6
    end
    return J
end

""" Levenberg-Marquardt: Gauss-Newton steps, damped by lambda; returns the parameters and their covariance """
function curve_fit(model, t, y, p; maxiter = 1000, xtol = 1e-12)
    lambda = 10.0
    residuals = model(t, p) - y
    J = jacobian(model, t, p)
    for _ in 1:maxiter
        JTJ = J' * J
        step = -(JTJ + lambda * Diagonal(JTJ)) \ (J' * residuals)
        trial = model(t, p + step) - y
        if sum(abs2, trial) < sum(abs2, residuals)
            p = p + step
            residuals = trial
            J = jacobian(model, t, p)
            lambda = max(lambda * 0.1, 1e-16)
        else
            lambda *= 10
        end
        norm(step) < xtol * (xtol + norm(p)) && break
    end
    covariance = inv(J' * J) * sum(abs2, residuals) / (length(t) - length(p))
    return p, covariance
end

# Our answer for r given the world data and simplistic model
r, cov = curve_fit(model, tdata, ydata, rparam)
@printf("The r for the world Covid-19 data is: [%.8f] , with covariance of [[%.3e]]\n", r[1], cov[1])
@printf("The calculated R0 is then [%.7f]\n", exp(12r[1]))

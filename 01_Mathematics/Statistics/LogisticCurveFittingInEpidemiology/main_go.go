// Rosetta Code: Logistic curve fitting in epidemiology - https://rosettacode.org/wiki/Logistic_curve_fitting_in_epidemiology
// Adapted from the Rosetta Code Go solution (GFDL 1.3), updated for a single file without modules (the Levenberg-Marquardt method of github.com/maorshutman/lm is written out). See ATTRIBUTION.md.
// The covariance of r, as in main_py.py, is added; it is printed with 4 significant digits, which every optimiser reaches.
package main

import (
	"errors"
	"fmt"
	"log"
	"math"
)

const (
	K  = 7_800_000_000 // approx world population
	n0 = 27            // number of cases at day 0
)

var y = []float64{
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
}

func f(dst []float64, p float64) {
	for i := 0; i < len(y); i++ {
		t := float64(i)
		dst[i] = (n0*math.Exp(p*t))/(1+n0*(math.Exp(p*t)-1)/K) - y[i]
	}
}

// numJac is the slope of every residual at p, by central differences
func numJac(f func(dst []float64, p float64), dst []float64, p float64) {
	const h = 1e-6
	low := make([]float64, len(dst))
	f(low, p-h)
	f(dst, p+h)
	for i := range dst {
		dst[i] = (dst[i] - low[i]) / (2 * h)
	}
}

type lmProblem struct {
	size            int
	f               func(dst []float64, p float64)
	initParam       float64
	tau, eps1, eps2 float64
	iterations      int
}

type lmResult struct {
	x          float64 // the parameter
	sumSquares float64 // of the residuals at x
	jtj        float64 // sum of the squared slopes at x
}

func dot(a, b []float64) float64 {
	sum := 0.0
	for i := range a {
		sum += a[i] * b[i]
	}
	return sum
}

// lm is the Levenberg-Marquardt method for one parameter: a Gauss-Newton step, damped by mu
func lm(prob lmProblem) (lmResult, error) {
	x := prob.initParam
	res, jac := make([]float64, prob.size), make([]float64, prob.size)
	prob.f(res, x)
	numJac(prob.f, jac, x)
	a, g, sq := dot(jac, jac), dot(jac, res), dot(res, res)
	mu, nu := prob.tau*a, 2.0
	for k := 0; k < prob.iterations; k++ {
		step := -g / (a + mu)
		if math.Abs(g) <= prob.eps1 || math.Abs(step) <= prob.eps2*(math.Abs(x)+prob.eps2) {
			return lmResult{x, sq, a}, nil
		}
		prob.f(res, x+step)
		newSq := dot(res, res)
		// the gain: how much the sum of squares fell, compared with what the linear model promised
		rho := (sq - newSq) / (step * (mu*step - g))
		if rho > 0 {
			x += step
			sq = newSq
			numJac(prob.f, jac, x)
			a, g = dot(jac, jac), dot(jac, res)
			mu *= math.Max(1.0/3, 1-math.Pow(2*rho-1, 3))
			nu = 2
		} else {
			mu *= nu
			nu *= 2
		}
	}
	return lmResult{}, errors.New("no convergence")
}

func main() {
	prob := lmProblem{
		size:       len(y),
		f:          f,
		initParam:  0.5,
		tau:        1e-6,
		eps1:       1e-8,
		eps2:       1e-12,
		iterations: 100,
	}
	res, err := lm(prob)
	if err != nil {
		log.Fatal(err)
	}
	r := res.x
	cov := res.sumSquares / float64(len(y)-1) / res.jtj
	fmt.Printf("The r for the world Covid-19 data is: [%.8f] , with covariance of [[%.3e]]\n", r, cov)
	fmt.Printf("The calculated R0 is then [%.7f]\n", math.Exp(12*r))
}

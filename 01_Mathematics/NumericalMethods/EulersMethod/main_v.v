// Rosetta Code: Euler method - https://rosettacode.org/wiki/Euler_method
// Based on the Rosetta Code V solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// Prints the one table that main_py.py prints (step 10, one line per step); the steps 2 and 5 and the analytic solution are left out.
// Fdy is a type for function f used in Euler's method.
type Fdy = fn (f64, f64) f64

// euler_step computes a single new value using Euler's method.
// Note that step size h is a parameter, so a variable step size
// could be used.
fn euler_step(f Fdy, x f64, y f64, h f64) f64 {
	return y + h * f(x, y)
}

// Definition of cooling rate.  Note that this has general utility and
// is not specific to use in Euler's method.

// new_cooling_rate returns a function that computes cooling rate
// for a given cooling rate constant k.
fn new_cooling_rate(k f64) fn (f64) f64 {
	return fn [k] (delta_temp f64) f64 {
		return -k * delta_temp
	}
}

// new_cooling_rate_dy returns a function of the kind needed for Euler's method.
// That is, a function representing dy(x, y(x)).
//
// Parameters to new_cooling_rate_dy are cooling constant k and ambient
// temperature.
fn new_cooling_rate_dy(k f64, ambient_temp f64) Fdy {
	// note that result is dependent only on the object temperature.
	// there are no additional dependencies on time, so the x parameter
	// provided by euler_step is unused.
	return fn [k, ambient_temp] (_ f64, object_temp f64) f64 {
		return new_cooling_rate(k)(object_temp - ambient_temp)
	}
}

fn main() {
	k := 0.07
	temp_room := 20.0
	temp_object := 100.0
	fcr := new_cooling_rate_dy(k, temp_room)
	delta_time := 10.0
	mut temp := temp_object
	for time := 0.0; time <= 100; time += delta_time {
		println('${time:6.3f} ${temp:6.3f}')
		temp = euler_step(fcr, time, temp, delta_time)
	}
}

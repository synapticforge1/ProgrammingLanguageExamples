// Rosetta Code: Angle difference between two bearings - https://rosettacode.org/wiki/Angle_difference_between_two_bearings
// Based on the Rosetta Code V solution (GFDL 1.3), adapted to the shared test data and output (the table of main_py.py). See ATTRIBUTION.md.
import math

type Bearing = f64

const test_cases = [
	[Bearing(20), 45],
	[Bearing(-45), 45],
	[Bearing(-85), 90],
	[Bearing(-95), 90],
	[Bearing(-45), 125],
	[Bearing(-45), 145],
	[Bearing(29.4803), -88.6381],
	[Bearing(-78.3251), -159.036],
	[Bearing(-70099.74233810938), 29840.67437876723],
	[Bearing(-165313.6666297357), 33693.9894517456],
	[Bearing(1174.8380510598456), -154146.66490124757],
	[Bearing(60175.77306795546), 42213.07192354373],
]

fn fmt(x f64) string {
	return '${x:19.11f}'
}

fn main() {
	println('.-------- b1 --------.-------- b2 --------.-------- db --------.')
	for tc in test_cases {
		println('| ${fmt(f64(tc[0]))}| ${fmt(f64(tc[1]))}| ${fmt(f64(tc[1].sub(tc[0])))}|')
	}
}

fn (b2 Bearing) sub(b1 Bearing) Bearing {
	d := math.fmod(b2 - b1, 360)
	match true {
		d < -180 {
			return d + 360
		}
		d >= 180 {
			return d - 360
		}
		else {
			return d
		}
	}
}

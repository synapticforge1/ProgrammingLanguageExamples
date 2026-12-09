package main

import (
	"fmt"
	"math"
)

func main() {
	Print(-2, -1, 0, 1, 2, 6.2831853, 16, 57.2957795, 359, 6399, 1_000_000)
}

func Print(angles ...float64) {
	names := []string{"Degrees", "Gradians", "Mils", "Radians"}
	rnd := func(a float64) float64 {
		return math.Round(a*10000) / 10000
	}
	normal := []func(float64) float64{NormalizeDeg, NormalizeGrad, NormalizeMil, NormalizeRad}
	convert := [][]func(float64) float64{
		{func(a float64) float64 { return a }, DegToGrad, DegToMil, DegToRad},
		{GradToDeg, func(a float64) float64 { return a }, GradToMil, GradToRad},
		{MilToDeg, MilToGrad, func(a float64) float64 { return a }, MilToRad},
		{RadToDeg, RadToGrad, RadToMil, func(a float64) float64 { return a }},
	}

	fmt.Printf("%-16s%-16s%-16s%-16s%-16s%-16s%-16s\n", "Angle", "Normalized", "Unit", "Degrees", "Gradians", "Mils", "Radians")
	for _, angle := range angles {
		for i := 0; i < 4; i++ {
			nAngle := normal[i](angle)
			fmt.Printf("%-16f%-16f%-16s%-16f%-16f%-16f%-16f\n",
				rnd(angle), rnd(nAngle), names[i],
				rnd(convert[i][0](nAngle)), rnd(convert[i][1](nAngle)),
				rnd(convert[i][2](nAngle)), rnd(convert[i][3](nAngle)))
		}
	}
}

func NormalizeDeg(angle float64) float64  { return Normalize(angle, 360) }
func NormalizeGrad(angle float64) float64 { return Normalize(angle, 400) }
func NormalizeMil(angle float64) float64  { return Normalize(angle, 6400) }
func NormalizeRad(angle float64) float64  { return Normalize(angle, 2*math.Pi) }

func Normalize(angle, N float64) float64 {
	for angle <= -N {
		angle += N
	}
	for angle >= N {
		angle -= N
	}
	return angle
}

func DegToGrad(angle float64) float64 { return angle * 10 / 9 }
func DegToMil(angle float64) float64  { return angle * 160 / 9 }
func DegToRad(angle float64) float64  { return angle * math.Pi / 180 }
func GradToDeg(angle float64) float64 { return angle * 9 / 10 }
func GradToMil(angle float64) float64 { return angle * 16 }
func GradToRad(angle float64) float64 { return angle * math.Pi / 200 }
func MilToDeg(angle float64) float64  { return angle * 9 / 160 }
func MilToGrad(angle float64) float64 { return angle / 16 }
func MilToRad(angle float64) float64  { return angle * math.Pi / 3200 }
func RadToDeg(angle float64) float64  { return angle * 180 / math.Pi }
func RadToGrad(angle float64) float64 { return angle * 200 / math.Pi }
func RadToMil(angle float64) float64  { return angle * 3200 / math.Pi }

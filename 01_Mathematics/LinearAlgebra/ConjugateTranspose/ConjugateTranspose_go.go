package main

import (
	"fmt"
	"math"
	"math/cmplx"
)

func conjugateTranspose(m [][]complex128) [][]complex128 {
	rows := len(m)
	cols := len(m[0])
	ct := make([][]complex128, cols)
	for i := range ct {
		ct[i] = make([]complex128, rows)
		for j := range ct[i] {
			ct[i][j] = cmplx.Conj(m[j][i])
		}
	}
	return ct
}

func mmul(ma, mb [][]complex128) [][]complex128 {
	result := make([][]complex128, len(ma))
	for i := range result {
		result[i] = make([]complex128, len(mb[0]))
		for j := range result[i] {
			for k := range ma[0] {
				result[i][j] += ma[i][k] * mb[k][j]
			}
		}
	}
	return result
}

func mi(size int) [][]complex128 {
	identity := make([][]complex128, size)
	for i := range identity {
		identity[i] = make([]complex128, size)
		identity[i][i] = complex(1, 0)
	}
	return identity
}

func allSame(vector []complex128) bool {
	first := vector[0]
	for _, v := range vector[1:] {
		if v != first {
			return false
		}
	}
	return true
}

func allNearSame(vector []complex128, eps float64) bool {
	first := vector[0]
	for _, v := range vector[1:] {
		if cmplx.Abs(first-v) >= eps {
			return false
		}
	}
	return true
}

func isequal(matrices [][][]complex128, eps float64) bool {
	x := len(matrices[0])
	for _, m := range matrices {
		if len(m) != x {
			return false
		}
	}
	y := len(matrices[0][0])
	for _, m := range matrices {
		if len(m[0]) != y {
			return false
		}
	}
	for s := 0; s < x; s++ {
		for t := 0; t < y; t++ {
			var values []complex128
			for _, m := range matrices {
				values = append(values, m[s][t])
			}
			if !allNearSame(values, eps) {
				return false
			}
		}
	}
	return true
}

func isHermitian(m, ct [][]complex128) bool {
	return isequal([][][]complex128{m, ct}, 1e-14)
}

func isNormal(m, ct [][]complex128) bool {
	return isequal([][][]complex128{mmul(m, ct), mmul(ct, m)}, 1e-14)
}

func isUnitary(m, ct [][]complex128) bool {
	mct := mmul(m, ct)
	ctm := mmul(ct, m)
	ident := mi(len(mct))
	return isequal([][][]complex128{mct, ctm, ident}, 1e-14)
}

func printm(comment string, m [][]complex128) {
	fmt.Println(comment)
	for _, row := range m {
		for _, f := range row {
			fmt.Printf("%g%+gj ", real(f), imag(f))
		}
		fmt.Println()
	}
}

func main() {
	matrices := [][][]complex128{
		{
			{complex(3, 0), complex(2, 1)},
			{complex(2, -1), complex(1, 0)},
		},
		{
			{complex(1, 0), complex(1, 0), complex(0, 0)},
			{complex(0, 0), complex(1, 0), complex(1, 0)},
			{complex(1, 0), complex(0, 0), complex(1, 0)},
		},
		{
			{complex(math.Sqrt(2)/2, 0), complex(math.Sqrt(2)/2, 0), complex(0, 0)},
			{complex(0, math.Sqrt(2)/2), complex(0, -math.Sqrt(2)/2), complex(0, 0)},
			{complex(0, 0), complex(0, 0), complex(0, 1)},
		},
	}

	for _, matrix := range matrices {
		printm("\nMatrix:", matrix)
		ct := conjugateTranspose(matrix)
		printm("Its conjugate transpose:", ct)
		fmt.Printf("Hermitian? %v.\n", isHermitian(matrix, ct))
		fmt.Printf("Normal?    %v.\n", isNormal(matrix, ct))
		fmt.Printf("Unitary?   %v.\n", isUnitary(matrix, ct))
	}
}

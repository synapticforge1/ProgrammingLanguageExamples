// Rosetta Code: Binary search - https://rosettacode.org/wiki/Binary_search
// Based on the Rosetta Code Go solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
package main

import "fmt"

// recursive version (RC code block 1)
func binarySearchRec(a []float64, value float64, low int, high int) int {
	if high < low {
		return -1
	}
	mid := (low + high) / 2
	if a[mid] > value {
		return binarySearchRec(a, value, low, mid-1)
	} else if a[mid] < value {
		return binarySearchRec(a, value, mid+1, high)
	}
	return mid
}

// iterative version (RC code block 2)
func binarySearch(a []float64, value float64) int {
	low := 0
	high := len(a) - 1
	for low <= high {
		mid := (low + high) / 2
		if a[mid] > value {
			high = mid - 1
		} else if a[mid] < value {
			low = mid + 1
		} else {
			return mid
		}
	}
	return -1
}

func report(x float64, i int) {
	if i >= 0 {
		fmt.Printf("%g is at index %d.\n", x, i)
	} else {
		fmt.Printf("%g is not found.\n", x)
	}
}

func main() {
	a := []float64{-31, 0, 1, 2, 2, 4, 65, 83, 99, 782}
	report(2, binarySearch(a, 2))
	report(782, binarySearch(a, 782))
	report(5, binarySearchRec(a, 5, 0, len(a)-1))
	report(-31, binarySearchRec(a, -31, 0, len(a)-1))
}

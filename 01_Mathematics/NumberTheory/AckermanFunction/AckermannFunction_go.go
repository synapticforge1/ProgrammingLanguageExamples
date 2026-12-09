package main
import "fmt"
func ack(m, n int) int {
	if m == 0 {
		return n + 1
	}
	if n == 0 {
		return ack(m-1, 1)
	}
	return ack(m-1, ack(m, n-1))
}
func main() {
	for m := 0; m <= 4; m++ {
		for n := 0; n < 5-m; n++ {
			fmt.Printf("A(%d, %d) = %d\n", m, n, ack(m, n))
		}
	}
}
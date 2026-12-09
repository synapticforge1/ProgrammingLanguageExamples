import math
fn narc(n i64) {
	mut result := []i64{cap:1000}
	mut r1 := i64(0)
	for x in 0..n{
		if x == 0 {
			r1 = 0
		} else {
			r1 = math.powi(10,x)
		}
		mut r2 := math.powi(10,x+1)
		mut r := r2-r1
		mut incr := r1
		for i in 0..r {
			mut nn := incr+i
			mut sum := i64(0)
			mut nt := i64(nn.str().split('').len)
			for j in 0..nt {
				sum += i64(math.powi((nn.str().split(''))[j].i64(),nt))
			}
			if sum == i64(nn) {
				result.insert(0,nn)
				continue
			}
		}
		mut l := x+1
		println('length $l : $result.reverse()')
		result.clear()
	}
}

fn main() {
	narc(7)
}
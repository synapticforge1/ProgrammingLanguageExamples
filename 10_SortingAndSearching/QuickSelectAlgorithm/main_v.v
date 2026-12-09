// Rosetta Code: Quickselect algorithm - https://rosettacode.org/wiki/Quickselect_algorithm
// Transliterated from main_py.py (Rosetta Code has no V solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
fn partition(mut v []int, left int, right int, pivot_index int) int {
	pivot_value := v[pivot_index]
	v[pivot_index], v[right] = v[right], v[pivot_index]
	mut store := left
	for i in left .. right {
		if v[i] < pivot_value {
			v[store], v[i] = v[i], v[store]
			store++
		}
	}
	v[right], v[store] = v[store], v[right]
	return store
}

// k-th smallest (0-based); the middle pivot keeps the run deterministic
fn select_kth(mut v []int, kk int) int {
	mut k := kk
	mut left := 0
	mut right := v.len - 1
	for {
		if left == right {
			return v[left]
		}
		pn := partition(mut v, left, right, (left + right) / 2)
		dist := pn - left
		if dist == k {
			return v[pn]
		} else if k < dist {
			right = pn - 1
		} else {
			k -= dist + 1
			left = pn + 1
		}
	}
	return 0
}

fn main() {
	v := [9, 8, 7, 6, 5, 0, 1, 2, 3, 4]
	mut res := []string{}
	for i in 0 .. 10 {
		mut c := v.clone()
		res << select_kth(mut c, i).str()
	}
	println('[' + res.join(', ') + ']')
}

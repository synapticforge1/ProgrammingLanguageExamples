package main

import "fmt"

func cartesianProduct(lists [][]uint32) [][]uint32 {
	res := [][]uint32{}
	if len(lists) == 0 {
		return res
	}
	res = append(res, []uint32{})
	for _, l := range lists {
		var tmp [][]uint32
		for _, r := range res {
			for _, el := range l {
				tmpEl := make([]uint32, len(r))
				copy(tmpEl, r)
				tmpEl = append(tmpEl, el)
				tmp = append(tmp, tmpEl)
			}
		}
		res = tmp
	}
	return res
}

func main() {
	cases := [][][]uint32{
		{{1, 2}, {3, 4}},
		{{3, 4}, {1, 2}},
		{{1, 2}, {}},
		{{}, {1, 2}},
		{{1776, 1789}, {7, 12}, {4, 14, 23}, {0, 1}},
		{{1, 2, 3}, {30}, {500, 100}},
		{{1, 2, 3}, {}, {500, 100}},
	}
	for _, caseItem := range cases {
		fmt.Printf("%v\n%v\n\n", caseItem, cartesianProduct(caseItem))
	}
}

package main

import (
	"fmt"
	"math"
)

type Combo[T any] struct {
	dataLen  int
	chunkLen int
	min      uint
	mask     uint
	data     []T
}

func NewCombo[T any](chunkLen int, data []T) *Combo[T] {
	dLen := len(data)
	min := uint(math.Pow(2, float64(chunkLen))) - 1
	max := uint(math.Pow(2, float64(dLen))) - uint(math.Pow(2, float64(dLen-chunkLen)))
	return &Combo[T]{
		dataLen:  dLen,
		chunkLen: chunkLen,
		min:      min,
		mask:     max,
		data:     data,
	}
}

func (c *Combo[T]) GetChunk() []T {
	var chunk []T
	for i := 0; i < c.dataLen; i++ {
		if (c.mask>>i)&1 == 1 {
			chunk = append(chunk, c.data[i])
		}
	}
	return chunk
}

func (c *Combo[T]) Next() ([]T, bool) {
	for c.mask >= c.min {
		if bitsOn(c.mask) == c.chunkLen {
			res := c.GetChunk()
			c.mask--
			return res, true
		}
		c.mask--
	}
	return nil, false
}

func bitsOn(x uint) int {
	count := 0
	for x > 0 {
		count += int(x & 1)
		x >>= 1
	}
	return count
}

func main() {
	v1 := []int{1, 2, 3, 4, 5}
	combo := NewCombo(3, v1)
	for chunk, ok := combo.Next(); ok; chunk, ok = combo.Next() {
		fmt.Println(chunk)
	}

	v2 := []string{"A", "B", "C", "D", "E"}
	combo2 := NewCombo(3, v2)
	for chunk, ok := combo2.Next(); ok; chunk, ok = combo2.Next() {
		fmt.Println(chunk)
	}
}

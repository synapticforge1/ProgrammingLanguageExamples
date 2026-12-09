package main

import (
	"fmt"
)

func main() {
	olympicMedals := make(map[string][3]int)
	olympicMedals["United States"] = [3]int{1072, 859, 749}
	olympicMedals["Soviet Union"] = [3]int{473, 376, 355}
	olympicMedals["Great Britain"] = [3]int{246, 276, 284}
	olympicMedals["Germany"] = [3]int{252, 260, 270}
	fmt.Println(olympicMedals)
}

// Rosetta Code: Water collected between towers - https://rosettacode.org/wiki/Water_collected_between_towers
// Based on the Rosetta Code Swift solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// Based on this answer from Stack Overflow:
// https://stackoverflow.com/a/42821623
func waterCollected(_ heights: [Int]) -> Int {
    guard heights.count > 0 else {
        return 0
    }

    var water = 0
    var left = 0, right = heights.count - 1
    var maxLeft = heights[left], maxRight = heights[right]

    while left < right {
        if heights[left] <= heights[right] {
            maxLeft = max(heights[left], maxLeft)
            water += maxLeft - heights[left]
            left += 1
        } else {
            maxRight = max(heights[right], maxRight)
            water += maxRight - heights[right]
            right -= 1
        }
    }

    return water
}

func show(_ tower: [Int]) {
    let n = tower.count
    var highestLeft = [Int](repeating: 0, count: n)
    var highestRight = [Int](repeating: 0, count: n)
    var waterLevel = [Int](repeating: 0, count: n)
    for i in 0..<n {
        for k in 0..<i { highestLeft[i] = max(highestLeft[i], tower[k]) }
        for k in (i + 1)..<n { highestRight[i] = max(highestRight[i], tower[k]) }
        waterLevel[i] = max(min(highestLeft[i], highestRight[i]) - tower[i], 0)
    }
    print("highest_left:   \(highestLeft)")
    print("highest_right:  \(highestRight)")
    print("water_level:    \(waterLevel)")
    print("tower_level:    \(tower)")
    print("total_water:    \(waterCollected(tower))")
    print("")
}

for heights in [[1, 5, 3, 7, 2],
                [5, 3, 7, 2, 6, 4, 5, 9, 1, 2],
                [2, 6, 3, 5, 2, 8, 1, 4, 2, 2, 5, 3, 5, 7, 4, 1],
                [5, 5, 5, 5],
                [5, 6, 7, 8],
                [8, 7, 7, 6],
                [6, 7, 10, 7, 6]] {
    show(heights)
}

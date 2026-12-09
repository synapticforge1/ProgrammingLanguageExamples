// Rosetta Code: Sorting algorithms/Selection sort - https://rosettacode.org/wiki/Sorting_algorithms/Selection_sort
// Adapted from the Rosetta Code Swift solution (GFDL 1.3), updated for current Swift (inout parameter syntax). See ATTRIBUTION.md.
func selectionSort(_ arr: inout [Int]) {
    var min:Int
    
    for n in 0..<arr.count {
        min = n
        
        for x in n+1..<arr.count {
            if (arr[x] < arr[min]) {
                min = x
            }
        }
        
        if min != n {
            let temp = arr[min]
            arr[min] = arr[n]
            arr[n] = temp
        }
    }
}

var a = [4, 65, 2, -31, 0, 99, 2, 83, 782, 1]
print(a.map(String.init).joined(separator: " "))
selectionSort(&a)
print(a.map(String.init).joined(separator: " "))

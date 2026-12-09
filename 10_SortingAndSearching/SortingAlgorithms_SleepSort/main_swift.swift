// Rosetta Code: Sorting algorithms/Sleep sort - https://rosettacode.org/wiki/Sorting_algorithms/Sleep_sort
// Adapted from the Rosetta Code Swift solution (GFDL 1.3), updated for current Swift on Linux (the old dispatch_time/CFRunLoopRun API is gone; uses DispatchQueue.main.asyncAfter and dispatchMain). See ATTRIBUTION.md.
import Foundation

let values = [3, 1, 4, 1, 5, 9, 2, 6]
print(values.map(String.init).joined(separator: " "))

for i in values {
    DispatchQueue.main.asyncAfter(deadline: .now() + .milliseconds(i * 50)) {
        print("\(i) ", terminator: "")
    }
}

// finish: newline after the last value, then leave the dispatch loop
DispatchQueue.main.asyncAfter(deadline: .now() + .milliseconds((values.max()! + 1) * 50)) {
    print()
    exit(0)
}

dispatchMain()

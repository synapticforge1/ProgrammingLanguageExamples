// Rosetta Code: Sorting algorithms/Comb sort - https://rosettacode.org/wiki/Sorting_algorithms/Comb_sort
// Based on the Rosetta Code JavaScript solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// Node 5.4.1 tested implementation (ES6)
function is_array_sorted(arr) {
    var sorted = true;
    for (var i = 0; i < arr.length - 1; i++) {
        if (arr[i] > arr[i + 1]) {
            sorted = false;
            break;
        }
    }
    return sorted;
}

function sortArray(arr) {
    var iteration_count = 0;
    var gap = arr.length - 2;
    var decrease_factor = 1.25;

    // Until array is not sorted, repeat iterations
    while (!is_array_sorted(arr)) {
        // If not first gap
        if (iteration_count > 0)
        // Calculate gap
            gap = (gap == 1) ? gap : Math.floor(gap / decrease_factor);

        // Set front and back elements and increment to a gap
        var front = 0;
        var back = gap;
        while (back <= arr.length - 1) {
            // If elements are not ordered swap them
            if (arr[front] > arr[back]) {
                var temp = arr[front];
                arr[front] = arr[back];
                arr[back] = temp;
            }

            // Increment and re-run swapping
            front += 1;
            back += 1;
        }
        iteration_count += 1;
    }
}

const a = [4, 65, 2, -31, 0, 99, 2, 83, 782, 1];
console.log(a.join(" "));
sortArray(a);
console.log(a.join(" "));

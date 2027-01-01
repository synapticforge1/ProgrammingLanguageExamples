# Original example from this collection (not a Rosetta Code task): Bucket sort
# Transliterated from main_py.py.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# /// end-conda-script
# Mojo has no "%.2f" formatter: fixed2 rounds the value to whole hundredths and places the point.


def insertion_sort(mut bucket: List[Float64]):
    for i in range(1, len(bucket)):
        var value = bucket[i]
        var j = i - 1
        while j >= 0 and value < bucket[j]:
            bucket[j + 1] = bucket[j]
            j = j - 1
        bucket[j + 1] = value


def bucket_sort(input_list: List[Float64]) -> List[Float64]:
    # Find the maximum value; it and the length of the list decide which value goes into which bucket
    var n = len(input_list)
    var max_value = input_list[0]
    for x in input_list:
        max_value = max(max_value, x)
    var size = max_value / Float64(n)

    # Create n empty buckets
    var buckets = List[List[Float64]]()
    for _ in range(n):
        buckets.append(List[Float64]())

    # Put the values into the buckets based on the size
    for x in input_list:
        var j = Int(x / size)
        if j != n:
            buckets[j].append(x)
        else:
            buckets[n - 1].append(x)

    # Sort the values within each bucket
    for z in range(n):
        insertion_sort(buckets[z])

    # Join the sorted buckets into a single list
    var final_output = List[Float64]()
    for bucket in buckets:
        final_output.extend(bucket.copy())
    return final_output^


def fixed2(x: Float64) -> String:
    var n = Int(round(x * 100.0))
    var frac = String(n % 100)
    if frac.byte_length() < 2:
        frac = "0" + frac
    return String(n // 100) + "." + frac


def text(numbers: List[Float64]) -> String:
    var parts = List[String]()
    for x in numbers:
        parts.append(fixed2(x))
    return "[" + ", ".join(parts) + "]"


def main():
    # The numbers must be 0 or more, with at least one above 0
    var lists: List[List[Float64]] = [
        [1.20, 0.22, 0.43, 0.36, 0.39, 0.27],
        [29, 3, 11.5, 7, 3, 50, 18.25, 25, 0, 7],
    ]
    for input_list in lists:
        print("ORIGINAL LIST:")
        print(text(input_list))
        print("SORTED LIST:")
        print(text(bucket_sort(input_list)))

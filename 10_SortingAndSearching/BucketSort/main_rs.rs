// Original example from this collection (not a Rosetta Code task): Bucket sort
// Transliterated from main_py.py.
fn insertion_sort(bucket: &mut [f64]) {
    for i in 1..bucket.len() {
        let value = bucket[i];
        let mut j = i;
        while j > 0 && value < bucket[j - 1] {
            bucket[j] = bucket[j - 1];
            j -= 1;
        }
        bucket[j] = value;
    }
}

fn bucket_sort(input: &[f64]) -> Vec<f64> {
    // Find the maximum value; it and the length of the list decide which value goes into which bucket
    let n = input.len();
    let max_value = input.iter().copied().fold(0.0, f64::max);
    let size = max_value / n as f64;

    // Create n empty buckets
    let mut buckets: Vec<Vec<f64>> = vec![Vec::new(); n];

    // Put the values into the buckets based on the size
    for &x in input {
        let j = (x / size) as usize;
        buckets[if j != n { j } else { n - 1 }].push(x);
    }

    // Sort the values within each bucket
    for bucket in &mut buckets {
        insertion_sort(bucket);
    }

    // Join the sorted buckets into a single list
    buckets.concat()
}

fn text(numbers: &[f64]) -> String {
    let parts: Vec<String> = numbers.iter().map(|x| format!("{x:.2}")).collect();
    format!("[{}]", parts.join(", "))
}

fn main() {
    // The numbers must be 0 or more, with at least one above 0
    let lists = [
        vec![1.20, 0.22, 0.43, 0.36, 0.39, 0.27],
        vec![29.0, 3.0, 11.5, 7.0, 3.0, 50.0, 18.25, 25.0, 0.0, 7.0],
    ];
    for input in &lists {
        println!("ORIGINAL LIST:");
        println!("{}", text(input));
        println!("SORTED LIST:");
        println!("{}", text(&bucket_sort(input)));
    }
}

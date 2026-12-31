# Rosetta Code: Synchronous concurrency - https://rosettacode.org/wiki/Synchronous_concurrency
# Written for this collection from the task description (Rosetta Code has no Nu solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# The printer is a Nu background job (a thread); the reader sends it lines with job send and gets the count back with job recv.
let reader = job id
let printer = job spawn {
    mut count = 0
    loop {
        let line = job recv
        if $line == null { break }
        print $line
        $count += 1
    }
    $count | job send $reader
}

for line in (open rsc/input.txt | lines) {
    $line | job send $printer
}
null | job send $printer
let count = job recv
print $"Printed ($count) lines."

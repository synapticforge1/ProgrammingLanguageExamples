// Rosetta Code: Parallel calculations - https://rosettacode.org/wiki/Parallel_calculations
// Written for this collection from the task description (Rosetta Code has no Vala solution; the Python version's algorithm, one GLib.Thread per number). Task text: GFDL 1.3. See ATTRIBUTION.md.

uint64 lowest_factor (uint64 n, uint64 start) {
    if (n % 2 == 0) return 2;
    for (uint64 i = start; i * i <= n; i += 2) {  // i * i <= n is the same bound as i <= floor(sqrt(n)), without libm
        if (n % i == 0) return i;
    }
    return n;
}

void main () {
    uint64[] numbers = {
        112272537195293, 112582718962171, 112272537095293,
        115280098190773, 115797840077099, 1099726829285419
    };

    // One thread per number; join them in input order.
    Thread<uint64?>[] threads = new Thread<uint64?>[numbers.length];
    for (int i = 0; i < numbers.length; i++) {
        uint64 n = numbers[i];
        threads[i] = new Thread<uint64?> ("lowest-factor", () => {
            return lowest_factor (n, 3);
        });
    }
    uint64[] lowest = new uint64[numbers.length];
    for (int i = 0; i < numbers.length; i++) {
        lowest[i] = (!) threads[i].join ();
    }

    print ("For these numbers:\n");
    foreach (uint64 n in numbers) print ("%s\n", n.to_string ());

    int best = 0;
    for (int i = 1; i < numbers.length; i++) {
        if (lowest[i] > lowest[best] || (lowest[i] == lowest[best] && numbers[i] > numbers[best])) best = i;
    }

    uint64 n = numbers[best];
    uint64 low = lowest[best];
    var sb = new StringBuilder ();
    bool first = true;
    while (n > 1) {
        if (!first) sb.append (", ");
        first = false;
        sb.append (low.to_string ());
        n /= low;
        low = lowest_factor (n, low > 3 ? low : 3);
    }
    print ("The one with the largest minimum prime factor is %s:\n", numbers[best].to_string ());
    print ("All its prime factors in order are: [%s]\n", sb.str);
}

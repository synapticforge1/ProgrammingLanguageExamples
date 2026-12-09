# Original benchmark from this collection (not a Rosetta Code task): Calc_N
# Transliterated from main_rs.rs.
# Threads.@spawn uses every thread Julia was started with (julia -t auto, or JULIA_NUM_THREADS);
# verify starts it without -t, so there it runs on one thread.
import Printf

function partial(n::Int, a1::Int)
    acc = 0
    r1 = n - a1
    for a2 in a1:(r1 ÷ 7)
        r2 = r1 - a2
        x2 = a1 ⊻ a2
        for a3 in a2:(r2 ÷ 6)
            r3 = r2 - a3
            x3 = x2 ⊻ a3
            for a4 in a3:(r3 ÷ 5)
                r4 = r3 - a4
                x4 = x3 ⊻ a4
                for a5 in a4:(r4 ÷ 4)
                    r5 = r4 - a5
                    x5 = x4 ⊻ a5
                    for a6 in a5:(r5 ÷ 3)
                        r6 = r5 - a6
                        x6 = x5 ⊻ a6
                        for a7 in a6:(r6 ÷ 2)
                            acc += x6 ⊻ a7 ⊻ (r6 - a7)
                        end
                    end
                end
            end
        end
    end
    return acc
end

function calc_n(n::Int)
    t1 = time_ns()
    max_a1 = n ÷ 8
    tasks = [Threads.@spawn partial(n, a1) for a1 in 1:max_a1]
    total = sum(fetch.(tasks))
    println("n = $n, ans = $total")
    Printf.@printf(stderr, "n = %d, cost = %.6fs\n", n, (time_ns() - t1) / 1e9)
end

for n in (100, 160, 300, 400, 500, 600)
    calc_n(n)
end

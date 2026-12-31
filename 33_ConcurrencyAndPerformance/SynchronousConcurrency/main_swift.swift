// Rosetta Code: Synchronous concurrency - https://rosettacode.org/wiki/Synchronous_concurrency
// Written for this collection from the task description (the Rosetta Code Swift solution uses Cocoa notifications, which Linux Foundation lacks). Task text: GFDL 1.3. See ATTRIBUTION.md.
import Foundation

// A blocking channel: receive() waits until a value has been sent.
final class Channel<T>: @unchecked Sendable {
    private let cond = NSCondition()
    private var items: [T] = []
    func send(_ x: T) {
        cond.lock(); items.append(x); cond.signal(); cond.unlock()
    }
    func receive() -> T {
        cond.lock()
        while items.isEmpty { cond.wait() }
        let x = items.removeFirst()
        cond.unlock()
        return x
    }
}

let lines = Channel<String?>()
let counts = Channel<Int>()

// The printer thread prints each line and sends back the count when it gets nil.
let printer = Thread {
    var count = 0
    while let line = lines.receive() {
        print(line)
        count += 1
    }
    counts.send(count)
}
printer.start()

let contents = try String(contentsOfFile: "rsc/input.txt", encoding: .utf8)
contents.enumerateLines { line, _ in lines.send(line) }
lines.send(nil)

print("Printed \(counts.receive()) lines.")

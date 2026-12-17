// Rosetta Code: Stack traces - https://rosettacode.org/wiki/Stack_traces
// Transliterated from main_cs.cs (Rosetta Code has no Swift solution). Swift has no API for the call stack of a running program: Thread.callStackSymbols lists only addresses here, since a compiled executable's own functions are not exported symbols. So by D73 each function pushes its own #function name and #line on a stack that inner prints. See ATTRIBUTION.md.
import Foundation

var stack: [String] = []

func push(_ function: String, _ file: String, _ line: Int) {
    stack.append("at \(function) in \((file as NSString).lastPathComponent):line \(line)")
}

func inner() {
    push(#function, #file, #line)
    for frame in stack.reversed() { print(frame) }
    stack.removeLast()
}
func middle() {
    push(#function, #file, #line)
    inner()
    stack.removeLast()
}
func outer() {
    push(#function, #file, #line)
    middle()
    stack.removeLast()
}
outer()

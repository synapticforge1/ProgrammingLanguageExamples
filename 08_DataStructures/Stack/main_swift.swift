// Rosetta Code: Stack - https://rosettacode.org/wiki/Stack
// Based on the Rosetta Code Swift solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
struct Stack<T> {
    var items = [T]()
    var empty: Bool {
        return items.count == 0
    }

    func peek() -> T {
        return items[items.count - 1]
    }

    mutating func pop() -> T {
        return items.removeLast()
    }

    mutating func push(_ obj: T) {
        items.append(obj)
    }
}

var stack = Stack<Int>()
print("empty: \(stack.empty)")
for i in 1...3 {
    stack.push(i)
    print("push \(i)")
}
print("empty: \(stack.empty)")
while !stack.empty {
    print("pop \(stack.pop())")
}
print("empty: \(stack.empty)")

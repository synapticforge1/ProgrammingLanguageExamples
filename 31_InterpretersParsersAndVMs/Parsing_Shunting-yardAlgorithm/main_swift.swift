// Rosetta Code: Parsing/Shunting-yard algorithm - https://rosettacode.org/wiki/Parsing/Shunting-yard_algorithm
// Based on the Rosetta Code Swift solution (GFDL 1.3), adapted to the shared test data and output. See ATTRIBUTION.md.
// Updated to Swift 5.7
import Foundation

// Using arrays for both stack and queue
struct Stack<T> {
    private(set) var elements = [T]()
    
    var isEmpty: Bool {
        elements.isEmpty
    }
    
    var top: T? {
        elements.last
    }
    
    mutating func push(_ newElement: T) {
        elements.append(newElement)
    }
    
    mutating func pop() -> T? {
        self.isEmpty ? nil : elements.removeLast()
    }
}

struct Queue<T> {
    private(set) var elements = [T]()
    
    var isEmpty: Bool {
        elements.isEmpty
    }
    
    mutating func enqueue(_ newElement: T) {
        elements.append(newElement)
    }
    
    mutating func dequeue() -> T {
        return elements.removeFirst()
    }
}

enum Associativity {
    case Left, Right
}

// Protocol can be used to restrict Set extension
protocol OperatorType: Comparable, Hashable {
    var name: String { get }
    var precedence: Int { get }
    var associativity: Associativity { get }
}

struct Operator: OperatorType {
    let name: String
    let precedence: Int
    let associativity: Associativity
    
    // Duplicate operator names are not allowed
    func hash(into hasher: inout Hasher) {
        hasher.combine(self.name)
    }
    
    init(_ name: String, _ precedence: Int, _ associativity: Associativity) {
        self.name = name; self.precedence = precedence; self.associativity = associativity
    }
}

func ==(x: Operator, y: Operator) -> Bool {
    // Identified by name
    x.name == y.name
}

func <(x: Operator, y: Operator) -> Bool {
    // Take precedence and associavity into account
    (x.associativity == .Left && x.precedence == y.precedence) || x.precedence < y.precedence
}

extension Set where Element: OperatorType {
    func contains(_ operatorName: String) -> Bool {
        contains { $0.name == operatorName }
    }
    
    subscript (operatorName: String) -> Element? {
        get {
            filter { $0.name == operatorName }.first
        }
    }
}

// Convenience
extension String {
    var isNumber: Bool { return Double(self) != nil }
}

struct ShuntingYard {
    enum ParseError: Error {
        case MismatchedParenthesis(parenthesis: String, expression: String)
        case UnrecognizedToken(token: String, expression: String)
        case ExtraneousToken(token: String, expression: String)
    }
    
    // table rows: token, action, RPN output, operator stack, notes
    static func parse(_ input: String, operators: Set<Operator>, table: inout [[String]]) throws -> String {
        var stack = Stack<String>()
        var output = Queue<String>()
        let tokens = input.components(separatedBy: " ")
        
        func row(_ v: String, _ action: String, _ note: String, _ stack: Stack<String>, _ output: Queue<String>, _ table: inout [[String]]) {
            table.append([v, action, output.elements.joined(separator: " "), stack.elements.joined(separator: " "), note])
        }
        
        for token in tokens {
            // Number?
            if token.isNumber {
                // Add it to the output queue
                output.enqueue(token)
                row(token, "Add number to output", "", stack, output, &table)
                continue
            }
            
            // Operator?
            if operators.contains(token) {
                var v = token
                var note = "Pop ops from stack to output"
                // While there is a operator on top of the stack and has lower precedence than current operator (token)
                while let top = stack.top,
                      operators.contains(top) && Self.hasLowerPrecedence(token, top, operators) {
                    // Pop it off to the output queue
                    output.enqueue(stack.pop()!)
                    row(v, "(Pop op)", note, stack, output, &table)
                    v = ""
                    note = ""
                }
                // Push current operator (token) onto the operator stack
                stack.push(token)
                row(v, "Push op token to stack", "", stack, output, &table)
                continue
            }
            
            // Left parenthesis?
            if token == "(" {
                //  Push it onto the stack
                stack.push(token)
                row(token, "Push op token to stack", "", stack, output, &table)
                continue
            }
            
            // Right parenthesis?
            if token == ")" {
                var v = token
                var note = "Pop ops from stack to output"
                // Until the token at the top of the stack is a left parenthesis
                while let top = stack.top, top != "(" {
                    // Pop operators off the stack onto the output queue.
                    output.enqueue(stack.pop()!)
                    row(v, "(Pop op)", note, stack, output, &table)
                    v = ""
                    note = ""
                }
                
                // Pop the left parenthesis from the stack without putting it onto the output queue
                guard let _ = stack.pop() else {
                    // If the stack runs out, than there is no matching left parenthesis
                    throw ParseError.MismatchedParenthesis(parenthesis: ")", expression: input)
                }
                row(v, "(Pop & discard \"(\")", note, stack, output, &table)
                row(v, "Discard \")\"", "", stack, output, &table)
                
                continue
            }
            
            // Token not recognized!
            throw ParseError.UnrecognizedToken(token: token, expression: token)
        }
        
        // No more tokens
        
        // Still operators on the stack?
        var drain = "Drain stack to output"
        while let top = stack.top,
              operators.contains(top) {
            // Put them onto the output queue
            output.enqueue(stack.pop()!)
            row("", "(Pop op)", drain, stack, output, &table)
            drain = ""
        }
        
        // If the top of the stack is a (left) parenthesis, then there is no matching right parenthesis
        // Note: Assume that all operators has been popped and put onto the output queue
        if let top = stack.pop() {
            throw (
                top == "("
                ? ParseError.MismatchedParenthesis(parenthesis: "(", expression: input)
                : ParseError.ExtraneousToken(token: top, expression: input)
            )
        }
        
        return output.elements.joined(separator: " ")
    }
    
    static private func hasLowerPrecedence(_ firstToken: String, _ secondToken: String, _ operators: Set<Operator>) -> Bool {
        guard let firstOperator = operators[firstToken],
              let secondOperator = operators[secondToken] else {
            return false
        }
        
        return firstOperator < secondOperator
    }
}

func pad(_ s: String, _ n: Int) -> String {
    s + String(repeating: " ", count: n - s.count)
}

let input = "3 + 4 * 2 / ( 1 - 5 ) ^ 2 ^ 3"
let operators: Set<Operator> = [
    Operator("^", 4, .Right),
    Operator("*", 3, .Left),
    Operator("/", 3, .Left),
    Operator("+", 2, .Left),
    Operator("-", 2, .Left)
]
var table = [["TOKEN", "ACTION", "RPN OUTPUT", "OP STACK", "NOTES"]]
print("For infix expression: '\(input)'\n")
let output = try! ShuntingYard.parse(input, operators: operators, table: &table)
let widths = (0..<5).map { i in table.map { $0[i].count }.max()! }
print(table[0].enumerated().map { (i, c) in
    let p = widths[i] - c.count
    return String(repeating: " ", count: p / 2) + c + String(repeating: " ", count: p - p / 2)
}.joined(separator: " "))
for r in table.dropFirst() {
    print(r.enumerated().map { (i, c) in pad(c, widths[i]) }.joined(separator: " "))
}
print("\n The final output RPN is: '\(output)'")

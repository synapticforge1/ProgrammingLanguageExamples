// Rosetta Code: Sort an outline at every level - https://rosettacode.org/wiki/Sort_an_outline_at_every_level
// Transliterated from main_py.py (Rosetta Code has no Swift solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
struct Node {
    let text: String
    let level: Int
    let parent: Int
}

struct OutlineError: Error { let message: String }

struct Outline {
    var nodes: [Node] = []
    var indent = "    "

    // like the Python split_line: all-blank lines give (line, " ")
    static func splitLine(_ line: String) -> (String, String) {
        let chars = Array(line)
        for (i, c) in chars.enumerated() where c != " " && c != "\t" {
            return (String(chars[0..<i]), String(chars[i...]))
        }
        return (line, " ")
    }

    init(_ text: String) throws {
        let lines = text.split(separator: "\n", omittingEmptySubsequences: false).map(String.init)
        for l in lines {
            let blank = Outline.splitLine(l).0
            if !blank.isEmpty { indent = blank; break }
        }
        if indent.contains(" ") && indent.contains("\t") {
            throw OutlineError(message: "Mixed tabs and spaces are not allowed")
        }
        nodes.append(Node(text: "", level: 0, parent: -1))
        var parent = 0, prev = 0
        for (i, l) in lines.enumerated() {
            let (blank, content) = Outline.splitLine(l)
            let cur = blank.count / indent.count
            if cur * indent.count != blank.count { throw OutlineError(message: "Invalid indentation on line \(i)") }
            if cur > prev {
                parent = i
            } else if cur < prev {
                parent = nodes.lastIndex(where: { $0.level == cur }) ?? -1
            }
            prev = cur
            nodes.append(Node(text: content, level: cur + 1, parent: parent))
        }
    }

    // mode: 0 as given, 1 ascending, 2 descending
    func render(_ n: Int, _ mode: Int, _ out: inout String) {
        out += String(repeating: indent, count: nodes[n].level) + nodes[n].text + "\n"
        var kids = nodes.indices.filter { nodes[$0].parent == n }
        if mode == 1 { kids.sort { nodes[$0].text < nodes[$1].text } }
        if mode == 2 { kids.sort { nodes[$0].text > nodes[$1].text } }
        for k in kids { render(k, mode, &out) }
    }

    func str(_ mode: Int) -> String {
        var s = ""
        render(0, mode, &s)
        return s
    }
}

let spaces = try Outline("\nzeta\n    beta\n    gamma\n        lambda\n        kappa\n        mu\n    delta\nalpha\n    theta\n    iota\n    epsilon")
let tabs = try Outline("\nzeta\n\tgamma\n\t\tmu\n\t\tlambda\n\t\tkappa\n\tdelta\n\tbeta\nalpha\n\ttheta\n\tiota\n\tepsilon")
print("Given the text containing spaces: \(spaces.str(0))")
print("The ascending sorted text is: \(spaces.str(1))")
print("The descending sorted text is: \(spaces.str(2))")
print("Given the text containing tabs: \(tabs.str(0))")
print("The ascending sorted text is: \(tabs.str(1))")
print("The descending sorted text is: \(tabs.str(2))")

print("Trying to parse the first bad outline:")
do {
    _ = try Outline("\nalpha\n    epsilon\n\tiota\n    theta\nzeta\n    beta\n    delta\n    gamma\n    \tkappa\n        lambda\n        mu")
} catch let e as OutlineError { print("Error: \(e.message)") }
print("Trying to parse the second bad outline:")
do {
    _ = try Outline("\nzeta\n    beta\n   gamma\n        lambda\n         kappa\n        mu\n    delta\nalpha\n    theta\n    iota\n    epsilon")
} catch let e as OutlineError { print("Error: \(e.message)") }

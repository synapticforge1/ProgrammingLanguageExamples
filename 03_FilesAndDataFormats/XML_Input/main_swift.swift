// Rosetta Code: XML/Input - https://rosettacode.org/wiki/XML/Input
// Adapted from the Rosetta Code Swift solution (GFDL 1.3), updated for this toolchain: its FoundationXML XMLDocument cannot link here (the WSL Swift has no libxml2 to link against), so a small hand-written scanner prints the Name of every Student element of the shared test data. See ATTRIBUTION.md.
import Foundation

let xmlString = """
<Students>
    <Student Name="April" Gender="F" DateOfBirth="1989-01-02" />
    <Student Name="Bob" Gender="M"  DateOfBirth="1990-03-04" />
    <Student Name="Chad" Gender="M"  DateOfBirth="1991-05-06" />
    <Student Name="Dave" Gender="M"  DateOfBirth="1992-07-08">
        <Pet Type="dog" Name="Rover" />
    </Student>
    <Student DateOfBirth="1993-09-10" Gender="F" Name="&#x00C9;mily" />
</Students>
"""

// Decode the XML entities and character references of an attribute value.
func decode(_ s: String) -> String {
    var out = ""
    var rest = Substring(s)
    while let amp = rest.firstIndex(of: "&") {
        out += rest[rest.startIndex..<amp]
        guard let semi = rest[amp...].firstIndex(of: ";") else { break }
        let ref = String(rest[rest.index(after: amp)..<semi])
        if ref.hasPrefix("#x"), let cp = UInt32(ref.dropFirst(2), radix: 16), let u = Unicode.Scalar(cp) {
            out.unicodeScalars.append(u)
        } else if ref.hasPrefix("#"), let cp = UInt32(ref.dropFirst(1)), let u = Unicode.Scalar(cp) {
            out.unicodeScalars.append(u)
        } else {
            switch ref {
            case "amp": out += "&"
            case "lt": out += "<"
            case "gt": out += ">"
            case "quot": out += "\""
            case "apos": out += "'"
            default: break
            }
        }
        rest = rest[rest.index(after: semi)...]
    }
    out += rest
    return out
}

func isSpace(_ c: UInt8) -> Bool { return c == 32 || c == 9 || c == 10 || c == 13 }

func printNames(_ xml: String) {
    let b = Array(xml.utf8)
    var p = 0
    while p < b.count {
        if b[p] != UInt8(ascii: "<") { p += 1; continue }
        p += 1
        if p >= b.count || b[p] == UInt8(ascii: "/") || b[p] == UInt8(ascii: "!") || b[p] == UInt8(ascii: "?") { continue }
        let ns = p
        while p < b.count && !isSpace(b[p]) && b[p] != UInt8(ascii: "/") && b[p] != UInt8(ascii: ">") { p += 1 }
        let isStudent = String(decoding: b[ns..<p], as: UTF8.self) == "Student"
        while p < b.count && b[p] != UInt8(ascii: ">") {
            while p < b.count && (isSpace(b[p]) || b[p] == UInt8(ascii: "/")) { p += 1 }
            if p >= b.count || b[p] == UInt8(ascii: ">") { break }
            let an = p
            while p < b.count && b[p] != UInt8(ascii: "=") && !isSpace(b[p]) && b[p] != UInt8(ascii: ">") { p += 1 }
            let attr = String(decoding: b[an..<p], as: UTF8.self)
            while p < b.count && isSpace(b[p]) { p += 1 }
            if p >= b.count || b[p] != UInt8(ascii: "=") { continue }
            p += 1
            while p < b.count && isSpace(b[p]) { p += 1 }
            let quote = b[p]
            p += 1
            let vs = p
            while p < b.count && b[p] != quote { p += 1 }
            let value = String(decoding: b[vs..<p], as: UTF8.self)
            if p < b.count { p += 1 }
            if isStudent && attr == "Name" { print(decode(value)) }
        }
    }
}

printNames(xmlString)

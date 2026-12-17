// Rosetta Code: Partial function application - https://rosettacode.org/wiki/Partial_function_application
// Transliterated from main_py.py (Rosetta Code has no Swift solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
func partial(_ f: @escaping ((Int) -> Int, [Int]) -> [Int], _ g: @escaping (Int) -> Int) -> ([Int]) -> [Int] {
    return { x in f(g, x) }
}

func fs(_ f: (Int) -> Int, _ x: [Int]) -> [Int] { return x.map { f($0) } }
func f1(_ a: Int) -> Int { return a * 2 }
func f2(_ a: Int) -> Int { return a * a }

func show(_ a: [Int]) -> String { return "[" + a.map { String($0) }.joined(separator: ", ") + "]" }

let fsf1 = partial(fs, f1)
let fsf2 = partial(fs, f2)

print(show(fsf1([1, 2, 3, 4])))
print(show(fsf2([1, 2, 3, 4])))

// Rosetta Code: Pragmatic directives - https://rosettacode.org/wiki/Pragmatic_directives
// Transliterated from main_rs.rs (Rosetta Code has no Swift solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
@inline(never)
func add(_ a: Int, _ b: Int) -> Int { a + b }

@inline(__always)
func sub(_ a: Int, _ b: Int) -> Int { a - b }

@available(*, deprecated, message: "use add")
func oldAdd(_ a: Int, _ b: Int) -> Int { a + b }

@discardableResult
func counter() -> Int { 42 }

#if swift(>=5.0)
let language = "Swift 5.0 or later (#if swift(>=5.0))"
#else
let language = "older Swift"
#endif

#if compiler(>=6.0)
let compiler = "compiler 6.0 or later (#if compiler(>=6.0))"
#else
let compiler = "older compiler"
#endif

#if DEBUG
let configuration = "DEBUG is defined"
#else
let configuration = "DEBUG is not defined (#if DEBUG)"
#endif

print(language)
print(compiler)
print(configuration)
print("@inline(never) add(2, 3) = \(add(2, 3))")
print("@inline(__always) sub(5, 3) = \(sub(5, 3))")
print("@available(*, deprecated) oldAdd(2, 3) = \(oldAdd(2, 3))")
counter() // @discardableResult: no unused-result warning
print("@discardableResult counter() called and ignored")

// Rosetta Code: Caesar cipher - https://rosettacode.org/wiki/Caesar_cipher
// Adapted from the Rosetta Code Swift solution (GFDL 1.3), updated for upper and lower case letters and the shared test data. See ATTRIBUTION.md.
func charRotate(_ c:Character, _ by:Int) -> Character {
  guard let cv = c.asciiValue else { return c }
  var base:UInt8 = 0
  if cv >= 97 && cv <= 122 { base = 97 }       // 'a'..'z'
  else if cv >= 65 && cv <= 90 { base = 65 }   // 'A'..'Z'
  else { return c }
  return Character(UnicodeScalar((cv - base + UInt8(by)) % 26 + base))
}

func caesar(_ enc:Bool, _ key:Int, _ word:String) -> String {
  let r = enc ? key : 26 - key
  func charRotateWithKey(_ c:Character) -> Character {
    return charRotate(c,r)
  }
  return String(word.map(charRotateWithKey))
}

// The task's own example: key 2 encrypts "HI" to "JK", key 20 encrypts it to "BC".
print(caesar(true, 2, "HI"))
print(caesar(true, 20, "HI"))

let msg = "The quick brown fox jumped over the lazy dogs"
let enc = caesar(true, 11, msg)
print(msg)
print(enc)
print(caesar(false, 11, enc))

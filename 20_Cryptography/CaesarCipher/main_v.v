// Rosetta Code: Caesar cipher - https://rosettacode.org/wiki/Caesar_cipher
// Based on the Rosetta Code V solution (GFDL 1.3), adapted to the shared test data (fixed key; alphabet typo fixed). See ATTRIBUTION.md.
const lo_abc = 'abcdefghijklmnopqrstuvwxyz'
const up_abc = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ'

fn main() {
   println(caesar_encrypt('HI', 2))
   println(caesar_encrypt('HI', 20))
   key := 11
   msg := 'The quick brown fox jumped over the lazy dogs'
   encrypted := caesar_encrypt(msg, key)
   println(msg)
   println(encrypted)
   println(caesar_decrypt(encrypted, key))
}

fn caesar_encrypt(str string, key int) string {
   offset := key % 26
   if offset == 0 {return str}
   mut nchr := u8(0)
   mut chr_arr := []u8{} 
   for chr in str {
      if chr.ascii_str() in up_abc.split('') {
         nchr = chr + u8(offset)
         if nchr > u8(90) {nchr -= 26}
      }
      else if chr.ascii_str() in lo_abc.split('') {
         nchr = chr + u8(offset)
         if nchr > u8(122) {nchr -= 26}
      }
      else {nchr = chr}
      chr_arr << nchr
   }
   return chr_arr.bytestr()
}
    
fn caesar_decrypt(str string, key int) string {
   return caesar_encrypt(str, 26 - key)
}

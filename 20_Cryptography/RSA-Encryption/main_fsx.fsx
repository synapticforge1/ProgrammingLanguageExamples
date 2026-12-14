// Rosetta Code: RSA code - https://rosettacode.org/wiki/RSA_code
// Based on the Rosetta Code F# solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
let RSA n g l = bigint.ModPow(l,n,g)
let show (label: string) (value: obj) = printfn "%s %O" (label.PadRight 24) value
let n = 9516311845790656153499716760847001433441357I
let message = "Rosetta Code!"
show "message" message
let bytes = System.Text.Encoding.ASCII.GetBytes message
show "hex data" ("b'" + (bytes |> Array.map (fun b -> b.ToString("x2")) |> String.concat "") + "'")
// fold the bytes into one number, big-endian (as the Rosetta Code solution does per 16-byte chunk)
let m_in = bytes |> Array.fold (fun n g -> (n*256I) + bigint(int g)) 0I
show "plain text integer" m_in
if m_in > n then failwith "plain text too large for key"
let encrypt = RSA 65537I n
let enc = encrypt m_in
show "encrypted text integer" enc
let decrypt = RSA 5617843187844953170308463622230283376298685I n
let dec = decrypt enc
show "decrypted text integer" dec
let m_out = Array.unfold (fun n -> if n > 0I then Some(byte (int (n % 256I)), n / 256I) else None) dec |> Array.rev |> System.Text.Encoding.ASCII.GetString
show "message" m_out

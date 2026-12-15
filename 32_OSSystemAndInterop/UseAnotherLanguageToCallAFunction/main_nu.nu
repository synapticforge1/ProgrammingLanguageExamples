# Rosetta Code: Use another language to call a function - https://rosettacode.org/wiki/Use_another_language_to_call_a_function
# Transliterated from main_c.c (Rosetta Code has no Nu solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# D37: host.c (the task's C main) calls Query by starting this program: it reads the buffer capacity as a decimal line on stdin and prints the string and a newline if it fits, nothing if not.
# query returns the message bytes, or null when the capacity is too small.
def query [capacity: int] {
  let message = ("Here am I" | into binary)
  if $capacity < ($message | bytes length) { null } else { $message }
}

# Nu's own `input` waits for a console when stdin is a pipe, so the capacity line is read by the external findstr,
# which inherits this process's stdin and echoes its lines.
let line = (^findstr "^" | str trim)
if $line != '' {
  let reply = (query ($line | into int))
  if $reply != null { print ($reply | decode utf-8) }
}

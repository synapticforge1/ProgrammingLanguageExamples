# Rosetta Code: User input/Text - https://rosettacode.org/wiki/User_input/Text
# Based on the Rosetta Code Nu solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
# Note (Nu): its own `input` waits for a console when stdin is a pipe, so the lines are read by the external findstr (Windows) or cat,
# which inherits this process's stdin and echoes its lines.
let answers = ((if $nu.os-info.name == "windows" { ^findstr "^" } else { ^cat }) | lines | each {|l| $l | str trim --right })
print -n "Enter a Number: "
let number = (try { $answers | get 0 | str trim | into int } catch { null })
if $number == null {
  print -n "Error: Please enter a valid integer for the number.\n"
} else {
  print -n "Enter a String: "
  let string = ($answers | get -o 1 | default "")
  print -n $"\n--- Results ---\nYour input:\n ($number) ($string)\n"
}

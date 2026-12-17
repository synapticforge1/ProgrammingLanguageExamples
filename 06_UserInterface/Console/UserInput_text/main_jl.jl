# Rosetta Code: User input/Text - https://rosettacode.org/wiki/User_input/Text
# Based on the Rosetta Code Julia solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
print("Enter a Number: ")
y = readline()
n = tryparse(Int, strip(y))
if n === nothing
    println("Error: Please enter a valid integer for the number.")
else
    print("Enter a String: ")
    s = readline()
    print("\n--- Results ---\nYour input:\n ", n, " ", s, "\n")
end

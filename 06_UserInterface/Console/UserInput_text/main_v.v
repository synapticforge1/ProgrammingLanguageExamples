// Rosetta Code: User input/Text - https://rosettacode.org/wiki/User_input/Text
// Based on the Rosetta Code V solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
import os
import strconv

fn main() {
    s := strconv.atoi(os.input('Enter a Number: ').trim_space()) or {
        println('Error: Please enter a valid integer for the number.')
        return
    }
    t := os.input('Enter a String: ')
    print('\n--- Results ---\nYour input:\n ${s} ${t}\n')
}

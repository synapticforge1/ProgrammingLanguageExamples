// Rosetta Code: Menu - https://rosettacode.org/wiki/Menu
// Based on the Rosetta Code Swift solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// Changed: the menu layout, the Exit item and the loop follow main_py.py (same output in every language).
func getMenuInput(selections: [String]) -> String {
  guard !selections.isEmpty else {
    return ""
  }

  func printMenu() {
    print("\n   M E N U\n")
    for (i, str) in selections.enumerated() {
      print("\(i + 1): \(str)")
    }

    print("\nEnter your choice 1 - \(selections.count) : ", terminator: "")
  }

  while true {
    printMenu()

    guard let input = readLine(strippingNewline: true) else {
      return "Exit"
    }

    guard let n = Int(input), n > 0, n <= selections.count else {
      continue
    }

    return selections[n - 1]
  }
}

let items = [
  "fee fie",
  "huff and puff",
  "mirror mirror",
  "tick tock",
  "Exit"
]
while true {
  let selected = getMenuInput(selections: items)
  if selected == "Exit" {
    print("\nGoodbye!")
    break
  }
  print("\nYou chose : \(selected)")
}

// Rosetta Code: XML/XPath - https://rosettacode.org/wiki/XML/XPath
// Transliterated from main_cs.cs (Rosetta Code has no F# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
open System
open System.Text
open System.Xml
open System.Xml.XPath

Console.OutputEncoding <- UTF8Encoding(false)

let doc = XPathDocument("rsc/test3.xml")
let nav = doc.CreateNavigator()

let first = nav.SelectSingleNode("//item")
printfn "For the first item :  upc = %s and stock = %s" (first.GetAttribute("upc", "")) (first.GetAttribute("stock", ""))

printf "\nThe prices of each item are : "
let prices = nav.Select("//price")
while prices.MoveNext() do
    printf "%s  " prices.Current.Value
printfn ""

printfn "\nThe names of each item are as follows :"
let names = nav.Select("//name")
while names.MoveNext() do
    printfn "  %s" names.Current.Value

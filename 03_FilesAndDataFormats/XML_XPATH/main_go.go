// Rosetta Code: XML/XPath - https://rosettacode.org/wiki/XML/XPath
// Based on the Rosetta Code Go solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// Changed: reads rsc/test3.xml instead of standard input, keeps price as text (14.50, not 14.5), and prints the three results in the shared format.
package main

import (
	"encoding/xml"
	"fmt"
	"log"
	"os"
)

type Inventory struct {
	XMLName  xml.Name `xml:"inventory"`
	Title    string   `xml:"title,attr"`
	Sections []struct {
		XMLName xml.Name `xml:"section"`
		Name    string   `xml:"name,attr"`
		Items   []struct {
			XMLName     xml.Name `xml:"item"`
			Name        string   `xml:"name"`
			UPC         string   `xml:"upc,attr"`
			Stock       int      `xml:"stock,attr"`
			Price       string   `xml:"price"`
			Description string   `xml:"description"`
		} `xml:"item"`
	} `xml:"section"`
}

func main() {
	f, err := os.Open("rsc/test3.xml")
	if err != nil {
		log.Fatal(err)
	}
	defer f.Close()

	var inv Inventory
	dec := xml.NewDecoder(f)
	if err := dec.Decode(&inv); err != nil {
		log.Fatal(err)
	}

	// 1. Retrieve first item:
	item := inv.Sections[0].Items[0]
	fmt.Printf("For the first item :  upc = %s and stock = %d\n", item.UPC, item.Stock)

	// 2. Action on each price:
	fmt.Print("\nThe prices of each item are : ")
	for _, s := range inv.Sections {
		for _, i := range s.Items {
			fmt.Print(i.Price, "  ")
		}
	}
	fmt.Println()

	// 3. Slice of all the names:
	var names []string
	for _, s := range inv.Sections {
		for _, i := range s.Items {
			names = append(names, i.Name)
		}
	}
	fmt.Println("\nThe names of each item are as follows :")
	for _, n := range names {
		fmt.Println("  " + n)
	}
}

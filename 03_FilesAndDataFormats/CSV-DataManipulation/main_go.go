// Rosetta Code: CSV data manipulation - https://rosettacode.org/wiki/CSV_data_manipulation
// Based on the Rosetta Code Go solution (GFDL 1.3), adapted to work in work_go/ on a copy of rsc/data.csv and print the result (D82); removal retries (Windows can briefly hold a deleted file). See ATTRIBUTION.md.
package main

import (
   "encoding/csv"
   "fmt"
   "log"
   "os"
   "strconv"
   "time"
)

// Windows can briefly hold a deleted file, so removal retries.
func removeWork() {
   for i := 0; i < 50; i++ {
      os.RemoveAll("work_go")
      if _, err := os.Stat("work_go"); err != nil {
         return
      }
      time.Sleep(20 * time.Millisecond)
   }
   log.Fatal("cannot remove work_go")
}

func main() {
   removeWork()
   if err := os.Mkdir("work_go", 0777); err != nil {
      log.Fatal(err)
   }
   data, err := os.ReadFile("rsc/data.csv")
   if err != nil {
      log.Fatal(err)
   }
   if err := os.WriteFile("work_go/sample.csv", data, 0666); err != nil {
      log.Fatal(err)
   }
   rows := readSample()
   appendSum(rows)
   writeChanges(rows)
   out, err := os.ReadFile("work_go/output.csv")
   if err != nil {
      log.Fatal(err)
   }
   fmt.Print(string(out))
   removeWork()
}

func readSample() [][]string {
   f, err := os.Open("work_go/sample.csv")
   if err != nil {
      log.Fatal(err)
   }
   rows, err := csv.NewReader(f).ReadAll()
   f.Close()
   if err != nil {
      log.Fatal(err)
   }
   return rows
}

func appendSum(rows [][]string) {
   rows[0] = append(rows[0], "SUM")
   for i := 1; i < len(rows); i++ {
      rows[i] = append(rows[i], sum(rows[i]))
   }
}

func sum(row []string) string {
   sum := 0
   for _, s := range row {
      x, err := strconv.Atoi(s)
      if err != nil {
         return "NA"
      }
      sum += x
   }
   return strconv.Itoa(sum)
}

func writeChanges(rows [][]string) {
   f, err := os.Create("work_go/output.csv")
   if err != nil {
      log.Fatal(err)
   }
   err = csv.NewWriter(f).WriteAll(rows)
   f.Close()
   if err != nil {
      log.Fatal(err)
   }
}

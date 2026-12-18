// Rosetta Code: Write float arrays to a text file - https://rosettacode.org/wiki/Write_float_arrays_to_a_text_file
// Based on the Rosetta Code Go solution (GFDL 1.3), adapted to work in work_go/ (D82), written with %g as the task shows (the RC code printed %e) and read back; removal retries (Windows can briefly hold a deleted file). See ATTRIBUTION.md.
package main

import (
    "fmt"
    "os"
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
}

var (
    x = []float64{1, 2, 3, 1e11}
    y = []float64{1, 1.4142135623730951, 1.7320508075688772, 316227.76601683791}

    xprecision = 3
    yprecision = 5
)

func main() {
    if len(x) != len(y) {
        fmt.Println("x, y different length")
        return
    }
    removeWork()
    if err := os.Mkdir("work_go", 0777); err != nil && !os.IsExist(err) {
        fmt.Println(err)
        return
    }
    f, err := os.Create("work_go/sqrt.dat")
    if err != nil {
        fmt.Println(err)
        return
    }
    for i := range x {
        fmt.Fprintf(f, "%.*g\t%.*g\n", xprecision, x[i], yprecision, y[i])
    }
    f.Close()

    // check: read the file back and print it
    data, err := os.ReadFile("work_go/sqrt.dat")
    if err != nil {
        fmt.Println(err)
        return
    }
    fmt.Print(string(data))
    removeWork()
}

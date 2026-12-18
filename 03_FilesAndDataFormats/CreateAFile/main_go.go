// Rosetta Code: Create a file - https://rosettacode.org/wiki/Create_a_file
// Based on the Rosetta Code Go solution (GFDL 1.3), adapted to work in work_go/ and skip the root (D82); removal retries (Windows can briefly hold a deleted file). See ATTRIBUTION.md.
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

func createFile(fn string, shown string) {
    f, err := os.Create(fn)
    if err != nil {
        fmt.Println(err)
        return
    }
    fmt.Println(shown, "successfully created")
    f.Close()
}

func createDir(dn string, shown string) {
    err := os.Mkdir(dn, 0777)
    if err != nil {
        fmt.Println(err)
        return
    }
    fmt.Println(shown, "successfully created")
}

func main() {
    removeWork()
    if err := os.Mkdir("work_go", 0777); err != nil && !os.IsExist(err) {
        fmt.Println(err)
        return
    }
    createDir("work_go/docs", "docs")
    createFile("work_go/output.txt", "output.txt")
    fmt.Println("Filesystem root skipped (D82): creating files there needs administrator rights")
    removeWork()
}

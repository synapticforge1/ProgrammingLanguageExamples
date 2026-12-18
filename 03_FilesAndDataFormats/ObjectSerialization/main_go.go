// Rosetta Code: Object serialization - https://rosettacode.org/wiki/Object_serialization
// Based on the Rosetta Code Go solution (GFDL 1.3), adapted to the shared test data (Entity and Person) and to work in work_go/objects.dat (D82); removal retries (Windows can briefly hold a deleted file). See ATTRIBUTION.md.
package main

import (
    "encoding/gob"
    "fmt"
    "os"
    "time"
)

type printable interface {
    print()
}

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

type Entity struct {
    Name string
}

func (e *Entity) print() {
    fmt.Println(e.Name)
}

// Person inherits from Entity by embedding it
type Person struct {
    Entity
}

func main() {
    // create instances
    instances := []printable{
        &Person{Entity{"Cletus"}},
        &Entity{"Entity"},
    }

    // display
    for _, a := range instances {
        a.print()
    }

    removeWork()
    if err := os.Mkdir("work_go", 0777); err != nil && !os.IsExist(err) {
        fmt.Println(err)
        return
    }

    // serialize
    f, err := os.Create("work_go/objects.dat")
    if err != nil {
        fmt.Println(err)
        return
    }
    for _, a := range instances {
        gob.Register(a)
    }
    err = gob.NewEncoder(f).Encode(instances)
    if err != nil {
        fmt.Println(err)
        return
    }
    f.Close()
    fmt.Println("Serialized...")

    // read
    f, err = os.Open("work_go/objects.dat")
    if err != nil {
        fmt.Println(err)
        return
    }
    var clones []printable
    err = gob.NewDecoder(f).Decode(&clones)
    if err != nil {
        fmt.Println(err)
        return
    }
    f.Close()
    fmt.Println("Unserialized...")

    // display
    for _, c := range clones {
        c.print()
    }
    removeWork()
}

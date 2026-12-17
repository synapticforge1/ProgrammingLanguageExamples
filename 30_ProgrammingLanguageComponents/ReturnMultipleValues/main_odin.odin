// Rosetta Code: Return multiple values - https://rosettacode.org/wiki/Return_multiple_values
// Based on the Rosetta Code Odin solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md. Uses its named multiple return values.
package main

import "core:fmt"

addsub :: proc( x, y : int ) -> ( sum, difference : int ) {
    sum        = x + y
    difference = x - y
    return
}

main :: proc( ) {
    sum, difference := addsub( 33, 12 )
    fmt.printfln( "33 + 12 = %d", sum )
    fmt.printfln( "33 - 12 = %d", difference )
}

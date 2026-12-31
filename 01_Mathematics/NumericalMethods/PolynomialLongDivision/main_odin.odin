// Rosetta Code: Polynomial long division - https://rosettacode.org/wiki/Polynomial_long_division
// Based on the Rosetta Code Odin solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
package main

import "core:fmt"
import "core:os"
import "core:slice"
import "core:strings"

// This code follows the Rosetta pseudocode as closely as we reasonably can.

// For the zero polynomial, we use -1 instead of -∞ as its degree.

// Per the pseudocode, we take polynomials to be vectors, least
// significant coefficient first, and allowing trailing zeros.

degree :: proc( P : []f64 ) -> int {
    plen     := len( P )
    if plen  == 0 do return -1 // i.e., all elements are 0
    idx      := plen - 1
    for idx   > -1 {
	    if P[idx] != 0 do return idx
        idx  -= 1
    }
    return -1
}

polynomial_long_division :: proc( N, D : []f64 ) -> ( q, r : []f64 ) {
    if degree( D ) < 0 {
        fmt.eprintfln( "Attempted division by zero" )
	    os.exit( 1 )
    }
    N        := slice.clone( N ) // will be modified below, so get new copy
    defer delete( N )
    if degree( N ) < degree( D ) {
        q = zero_polynomial( )
        r = slice.clone( N )
        return
    }
    q_len    := 1 + degree( N ) - degree( D )
    q         = make( []f64, q_len )
    for degree( N ) >= degree( D ) {
        d := right_shift( D, degree( N ) - degree( D ) )
        q[degree( N ) - degree( D )] = N[degree( N )] / f64(d[degree( d )])
        // d *= ξ is reserved for d of fixed size, so must use a function call
        scale( d , q[degree( N ) - degree( D )] )
        // N -= d is reserved for N and d of fixed and equal size, so
        // must use a function call
        decrement( N, d )
        delete( d )
    }
    r = copy_and_trim( N ) // remove trailing zeros for aesthetics
    return
}

zero_polynomial :: proc( ) -> []f64 {
    return  make( []f64, 1 )
}

copy_and_trim :: proc( src : []f64 ) -> []f64 {
    deg    := degree( src )
    length := deg + 1
    tgt    := make( []f64, length )
    for i := 0 ; i < length ; i += 1 do tgt[i] = src[i]
    return tgt
}

scale :: proc( vector : []f64, scalar : f64 ) {
    l     := len( vector )
    for i := 0 ; i < l ; i += 1 do vector[i] *= scalar
}

decrement :: proc( v1 : []f64, v2 : []f64 ) { // v1 -= v2
    l1 := len( v1 )
    l2 := len( v2 )
    l  := min( l1, l2 )
    for i := 0 ; i < l ; i+= 1 do v1[i] -= v2[i]
}

right_shift :: proc( p : []f64, shift : int ) -> []f64 {
    if shift < 0 {
        fmt.eprintfln( "Request to right shift by negative amount %d", shift )
        os.exit( 1 )
    }
    count   := shift + len( p )
    shifted := make( []f64, count )
    copy( shifted[shift:], p[:] )
    return shifted
}

main :: proc( ) {
    test_case_1( )
}

test_case_1 :: proc( ) {
    N := []f64{ -42, 0, -12, 1 }
    D := []f64{  -3, 1,   0, 0 }
    run_test_case( N, D )
}

run_test_case :: proc( N, D : []f64 ) {
    fmt.println( "POLYNOMIAL LONG DIVISION" )
    fmt.printfln( "  %s / %s =", show( N, "" ), show( D, "" ) )
    q, r := polynomial_long_division( N, D )
    fmt.printfln( " %s remainder %s", show( q, ".0" ), show( r, ".0" ) )
    delete( q )
    delete( r )
}

// the coefficients as a list; suffix follows a whole number ("" for the input, ".0" for the results)
show :: proc( p : []f64, suffix : string ) -> string {
    sb := strings.builder_make( context.temp_allocator )
    strings.write_string( &sb, "[" )
    for x, i in p {
        if i > 0 do strings.write_string( &sb, ", " )
        if x == f64(i64(x)) do fmt.sbprintf( &sb, "%d%s", i64(x), suffix )
        else do fmt.sbprintf( &sb, "%v", x )
    }
    strings.write_string( &sb, "]" )
    return strings.to_string( sb )
}

// Rosetta Code: Strip block comments - https://rosettacode.org/wiki/Strip_block_comments
// Transliterated from main_py.py (Rosetta Code has no Odin solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
package main

import "core:fmt"
import "core:strings"

sample1 :: `  /**
   * Some comments
   * longer comments here that we can parse.
   *
   * Rahoo 
   */
   function subroutine() {
    a = /* inline comment */ b + c ;
   }
   /*/ <-- tricky comments */

   /**
    * Another comment.
    */
    function something() {
    }`

sample2 :: `  /**
   * Some comments
   * longer comments here that we can parse.
   *
   * Rahoo 
   *//*
   function subroutine() {
    a = /* inline comment */ b + c ;
   }
   /*/ <-- tricky comments */
   */
   /**
    * Another comment.
    */
    function something() {
    }`

// Strips first nest of block comments
commentstripper1 :: proc(txt: string, deliml, delimr: string) -> string {
	indx := strings.index(txt, deliml)
	if indx < 0 {
		return txt
	}
	rest := commentstripper1(txt[indx + len(deliml):], deliml, delimr)
	indx2 := strings.index(rest, delimr)
	assert(indx2 >= 0, "Cannot find closing comment delimiter")
	return strings.concatenate({txt[:indx], rest[indx2 + len(delimr):]}, context.temp_allocator)
}

// Strips nests of block comments
commentstripper :: proc(txt0: string, deliml: string = "/*", delimr: string = "*/") -> string {
	txt := txt0
	for strings.contains(txt, deliml) {
		txt = commentstripper1(txt, deliml, delimr)
	}
	return txt
}

main :: proc() {
	fmt.println("\nNON-NESTED BLOCK COMMENT EXAMPLE:")
	fmt.println(commentstripper(sample1))

	fmt.println("\nNESTED BLOCK COMMENT EXAMPLE:")
	fmt.println(commentstripper(sample2))
}

---
[dependencies]
textwrap = "0.16"
---
// Rosetta Code: Word wrap - https://rosettacode.org/wiki/Word_wrap
// Existing Rust version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Changed (D5): wraps with the first-fit algorithm (WrapAlgorithm::FirstFit), as Python's textwrap does; the crate's default optimal-fit broke line 4 of the 45-column wrap differently.
use textwrap::{fill, Options, WrapAlgorithm};

fn main() {
    let txt = "Reformat the single paragraph in 'text' to fit in lines of no more \
               than 'width' columns, and return a new string containing the entire \
               wrapped paragraph.  As with wrap(), tabs are expanded and other \
               whitespace characters converted to space.  See TextWrapper class for \
               available keyword args to customize wrapping behaviour.";

    println!("{}", fill(txt, Options::new(75).wrap_algorithm(WrapAlgorithm::FirstFit)));
    println!();
    println!("{}", fill(txt, Options::new(45).wrap_algorithm(WrapAlgorithm::FirstFit)));
    println!();
    println!("{}", fill(txt, Options::new(85).wrap_algorithm(WrapAlgorithm::FirstFit)));
}

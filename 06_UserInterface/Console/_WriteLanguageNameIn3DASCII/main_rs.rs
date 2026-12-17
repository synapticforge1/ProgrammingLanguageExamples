#! rsxtk csrun
---
[dependencies]
---
// Rosetta Code: Write language name in 3D ASCII - https://rosettacode.org/wiki/Write_language_name_in_3D_ASCII
// Existing Rust version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Changed (D66): the art was downloaded from network-science.de (ureq, html-escape); it is now the same hard-coded larry3d art
// of "Rosetta" that every language prints, with no network.
fn main() {
    let art = [
        " ____                                      __         __",
        "/\\  _`\\                                   /\\ \\__     /\\ \\__",
        "\\ \\ \\L\\ \\      ___      ____     __       \\ \\ ,_\\    \\ \\ ,_\\      __",
        " \\ \\ ,  /     / __`\\   /',__\\   /'__`\\     \\ \\ \\/     \\ \\ \\/    /'__`\\",
        "  \\ \\ \\\\ \\   /\\ \\L\\ \\ /\\__, `\\ /\\  __/      \\ \\ \\_     \\ \\ \\_  /\\ \\L\\.\\_",
        "   \\ \\_\\ \\_\\ \\ \\____/ \\/\\____/ \\ \\____\\      \\ \\__\\     \\ \\__\\ \\ \\__/.\\_\\",
        "    \\/_/\\/ /  \\/___/   \\/___/   \\/____/       \\/__/      \\/__/  \\/__/\\/_/",
    ];
    println!("{}", art.join("\n"));
}

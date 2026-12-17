// Rosetta Code: Take notes on the command line - https://rosettacode.org/wiki/Take_notes_on_the_command_line
// Adapted from the Rosetta Code JavaScript solution (GFDL 1.3), updated for Bun (WScript.Arguments and ActiveXObject are Windows Script Host only; node:fs replaces them). See ATTRIBUTION.md.
var notes = 'notes.txt';

var fs = require('node:fs');
var args = process.argv.slice(2);

if (args.length == 0) {
    if (fs.existsSync(notes)) {
        console.log(fs.readFileSync(notes, 'utf8'));
    }
}
else {
    var f = fs.openSync(notes, 'a');
    var d = new Date();
    fs.writeSync(f, d.toLocaleString() + "\n");
    fs.writeSync(f, "\t");
    for (var i = 0; i < args.length; i++) {
        fs.writeSync(f, args[i] + " ");
    }
    fs.writeSync(f, "\n");
    fs.closeSync(f);
}

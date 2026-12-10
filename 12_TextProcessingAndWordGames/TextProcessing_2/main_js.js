// Rosetta Code: Text processing/2 - https://rosettacode.org/wiki/Text_processing/2
// Based on the Rosetta Code JavaScript solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// wrap up the counter variables in a closure.
const fs = require("fs");

function analyze_func(filename) {
    var dates_seen = new Map();
    var format_bad = 0;
    var records_all = 0;
    var records_good = 0;
    return function() {
        var lines = fs.readFileSync(filename, "utf8").split(/\r?\n/);
        if (lines[lines.length - 1] === "") lines.pop();
        for (var line of lines) {
            records_all++;
            var fields = line.trim().split(/\s+/);
            if (fields.length != 49) {
                format_bad++;
                continue;
            }

            var date = fields.shift();
            dates_seen.set(date, (dates_seen.get(date) || 0) + 1);

            var good = 0;
            while (fields.length > 0) {
                fields.shift(); // the value
                var flag = parseInt(fields.shift(), 10);
                if (flag >= 1) good++;
            }
            if (good == 24)
                records_good++;
        }
        console.log("File = " + filename);
        console.log("\nDuplicated dates:");
        for (var [d, n] of dates_seen) {
            if (n > 1) console.log("  " + d + " (" + n + " times)");
        }
        console.log("\nTotal number of records   : " + records_all);
        console.log("Number of invalid records : " + format_bad + " (" + (format_bad / records_all * 100).toFixed(2) + "%)");
        console.log("Number which are all good : " + records_good + " (" + (records_good / records_all * 100).toFixed(2) + "%)");
    }
}

var analyze = analyze_func("rsc/readings.txt");
analyze();

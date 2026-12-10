// Rosetta Code: Text processing/1 - https://rosettacode.org/wiki/Text_processing/1
// Based on the Rosetta Code JavaScript solution (GFDL 1.3), adapted to the shared test data (Bun instead of Windows Script Host). See ATTRIBUTION.md.
var fs = require('fs');
var filename = 'rsc/readings.txt';
var file_stats = {
    'num_readings': 0,
    'total': 0,
    'reject_run': 0,
    'reject_run_max': -1,
    'reject_run_date': ''
};
var last_date = '';

var out = [];
var lines = fs.readFileSync(filename, 'utf8').split('\n');
for (var n = 0; n < lines.length; n++) {
    if (lines[n].trim() === '') continue;
    line_stats(lines[n]);
}
if (file_stats.reject_run > file_stats.reject_run_max) {
    file_stats.reject_run_max = file_stats.reject_run;
    file_stats.reject_run_date = last_date;
}

out.push(
    "\nFile     = readings.txt\n" +
    "Total    = " + dec3(file_stats.total).padStart(7) + "\n" +
    "Readings = " + file_stats.num_readings + "\n" +
    "Average  = " + dec3(file_stats.total / file_stats.num_readings).padEnd(7) + "\n\n" +
    "Maximum run of " + file_stats.reject_run_max +
    " consecutive false readings\nends at line starting with date: " + file_stats.reject_run_date
);
console.log(out.join('\n'));

function line_stats(line) {
    var readings = 0;
    var rejects = 0;
    var total = 0;
    var fields = line.trim().split(/\s+/);
    var date = fields.shift();
    last_date = date;

    if (fields.length != 48) {
        out.push("Line:  " + date + " does not have 49 fields and has been ignored");
        return;
    }
    while (fields.length > 0) {
        var value = parseFloat(fields.shift());
        var flag = parseInt(fields.shift(), 10);
        readings++;
        if (flag <= 0) {
            rejects++;
            file_stats.reject_run++;
        }
        else {
            total += value;
            if (file_stats.reject_run > file_stats.reject_run_max) {
                file_stats.reject_run_max = file_stats.reject_run;
                file_stats.reject_run_date = date;
            }
            file_stats.reject_run = 0;
        }
    }

    file_stats.num_readings += readings - rejects;
    file_stats.total += total;

    out.push(
        "Line:  " + date + "  " +
        "Reject: " + String(rejects).padStart(2) + "  " +
        "Accept: " + String(readings - rejects).padStart(2) + "  " +
        "Line_tot: " + dec3(total).padStart(7) + "  " +
        "Line_avg: " + ((readings == rejects) ? "0.000" : dec3(total / (readings - rejects))).padStart(7)
    );
}

// format a number with 3 decimal places
function dec3(value) {
    // toFixed rounds an exact tie (such as 1.0625) up; Python, C and the expected output round it to even.
    var n = value * 2000;
    if (Number.isInteger(n) && n % 2 == 1 && n % 125 == 0 && n / 2000 === value) {
        var m = (n - 1) / 2;
        if (m % 2 == 1) m++;
        return (m / 1000).toFixed(3);
    }
    return value.toFixed(3);
}

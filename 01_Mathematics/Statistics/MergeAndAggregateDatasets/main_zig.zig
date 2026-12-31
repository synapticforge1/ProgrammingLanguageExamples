// Rosetta Code: Merge and aggregate datasets - https://rosettacode.org/wiki/Merge_and_aggregate_datasets
// Transliterated from main_py.py (Rosetta Code has no Zig solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
const std = @import("std");

const Patient = struct {
    patient_id: u32,
    last_name: []const u8,
};

const Visit = struct {
    patient_id: u32,
    visit_date: ?[]const u8, // ISO dates sort correctly as text
    score: ?f64,
};

const Result = struct {
    patient_id: u32,
    last_name: []const u8,
    max_visit_date: ?[]const u8,
    sum_score: f64,
    mean_score: f64, // nan prints as "nan"
};

const str_patients =
    \\PATIENT_ID,LASTNAME
    \\1001,Hopper
    \\4004,Wirth
    \\3003,Kemeny
    \\2002,Gosling
    \\5005,Kurtz
;

const str_visits =
    \\PATIENT_ID,VISIT_DATE,SCORE
    \\2002,2020-09-10,6.8
    \\1001,2020-09-17,5.5
    \\4004,2020-09-24,8.4
    \\2002,2020-10-08,
    \\1001,,6.6
    \\3003,2020-11-12,
    \\4004,2020-11-05,7.0
    \\1001,2020-11-19,5.3
;

pub fn main(init: std.process.Init) !void {
    const allocator = init.arena.allocator();

    var patients: std.ArrayList(Patient) = .empty;
    var patient_lines = std.mem.splitScalar(u8, str_patients, '\n');
    _ = patient_lines.next();
    while (patient_lines.next()) |line| {
        var parts = std.mem.splitScalar(u8, line, ',');
        try patients.append(allocator, .{
            .patient_id = try std.fmt.parseInt(u32, parts.next().?, 10),
            .last_name = parts.next().?,
        });
    }

    var visits_by_patient: std.AutoHashMap(u32, std.ArrayList(Visit)) = .init(allocator);
    var visit_lines = std.mem.splitScalar(u8, str_visits, '\n');
    _ = visit_lines.next();
    while (visit_lines.next()) |line| {
        var parts = std.mem.splitScalar(u8, line, ',');
        const patient_id = try std.fmt.parseInt(u32, parts.next().?, 10);
        const date = parts.next().?;
        const score = parts.next().?;
        const entry = try visits_by_patient.getOrPut(patient_id);
        if (!entry.found_existing) entry.value_ptr.* = .empty;
        try entry.value_ptr.append(allocator, .{
            .patient_id = patient_id,
            .visit_date = if (date.len > 0) date else null,
            .score = if (score.len > 0) try std.fmt.parseFloat(f64, score) else null,
        });
    }

    var results: std.ArrayList(Result) = .empty;
    for (patients.items) |patient| {
        const patient_visits: []const Visit = if (visits_by_patient.get(patient.patient_id)) |list| list.items else &.{};
        var max_visit_date: ?[]const u8 = null;
        var sum_score: f64 = 0;
        var scores: usize = 0;
        for (patient_visits) |visit| {
            if (visit.visit_date) |date| {
                if (max_visit_date == null or std.mem.order(u8, date, max_visit_date.?) == .gt) max_visit_date = date;
            }
            if (visit.score) |score| {
                sum_score += score;
                scores += 1;
            }
        }
        const mean_score = if (scores > 0) sum_score / @as(f64, @floatFromInt(scores)) else std.math.nan(f64);
        try results.append(allocator, .{
            .patient_id = patient.patient_id,
            .last_name = patient.last_name,
            .max_visit_date = max_visit_date,
            .sum_score = sum_score,
            .mean_score = mean_score,
        });
    }

    var buf: [1024]u8 = undefined;
    var fw: std.Io.File.Writer = .init(.stdout(), init.io, &buf);
    const w = &fw.interface;
    for (results.items) |r| {
        try w.print("Patient ID: {d}, Last Name: {s}, Max Visit Date: {s}, Sum Score: {d:.1}, Mean Score: {d:.1}\n", .{
            r.patient_id, r.last_name, r.max_visit_date orelse "None", r.sum_score, r.mean_score,
        });
    }
    try w.flush();
}

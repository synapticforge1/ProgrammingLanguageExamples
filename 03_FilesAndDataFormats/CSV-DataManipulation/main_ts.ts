// @ts-ignore
import * as fs from 'node:fs';
// @ts-ignore
import * as path from 'node:path';
// @ts-ignore
import { fileURLToPath } from 'node:url';
// @ts-ignore
import process from 'node:process';

// Resolving directory for ESM environments
const filename: string = fileURLToPath(import.meta.url);
const dirname: string = path.dirname(filename);

/**
 * Reads the sample CSV file and returns a 2D array of strings.
 */
function readSample(): string[][] {
    try {
        const filePath: string = path.join(dirname, '/rsc/data.csv');
        const data: string = fs.readFileSync(filePath, 'utf8');
        return data
            .trim()
            .split(/\r?\n/)
            .map((line: string): string[] => line.split(',').map((cell: string) => cell.trim()));
    } catch (err: unknown) {
        const errorMessage = err instanceof Error ? err.message : String(err);
        process.stderr.write(`Error reading file: ${errorMessage}\n`);
        process.exit(1); // The compiler needs to know this never returns
        throw err; // Adding a throw ensures the function technically "ends" correctly for the linter
    }
}

/**
 * Calculates the sum of a row, returning "NA" if parsing fails.
 */
function sumRow(row: string[]): string {
    let total = 0;
    let hasValidNumber = false;

    for (const val of row) {
        const num: number = parseInt(val, 10);
        if (!isNaN(num)) {
            total += num;
            hasValidNumber = true;
        }
    }

    return hasValidNumber ? total.toString() : "NA";
}

/**
 * Appends the SUM column to the header and data rows.
 */
function appendSum(rows: string[][]): void {
    if (rows.length === 0) return;

    // Header
    const header = rows[0];
    if (header) header.push("SUM");

    // Data rows
    for (let i = 1; i < rows.length; i++) {
        const row = rows[i];
        if (row) {
            row.push(sumRow(row));
        }
    }
}

/**
 * Writes the revised data to a new CSV file.
 */
function writeChanges(rows: string[][]): void {
    try {
        const filePath: string = path.join(dirname, '/rsc/data_revised_ts.csv');
        const content: string = rows.map((row: string[]): string => row.join(',')).join('\n');
        fs.writeFileSync(filePath, content);
    } catch (err: unknown) {
        const errorMessage = err instanceof Error ? err.message : String(err);
        process.stderr.write(`Error writing file: ${errorMessage}\n`);
        process.exit(1);
    }
}

// Execution logic
const rows: string[][] = readSample();
appendSum(rows);
writeChanges(rows);
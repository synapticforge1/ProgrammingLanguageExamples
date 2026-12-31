// Rosetta Code: Compiler/Preprocessor - https://rosettacode.org/wiki/Compiler/Preprocessor
// Existing TypeScript version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Changed (D59): reads rsc/input.txt when no file is given; an include name may hold "/" (rsc/Header.h, 2026-12-31).
// Changed: tokenize took the matched text of the first defined group as the token kind, so no token was recognized; it now takes that group's name.
import * as fs from 'fs';
import * as readline from 'readline';

const MAX_INCLUDE_DEPTH = 5;

const TOKEN_INCLUDE = "INCLUDE";
const TOKEN_CONSTANT = "CONSTANT";
const TOKEN_MACRO = "MACRO";
const TOKEN_CALL = "CALL";
const TOKEN_STRING = "STRING";
const TOKEN_COMMENT = "COMMENT";
const TOKEN_LITERAL = "LITERAL";
const TOKEN_ILLEGAL = "ILLEGAL";

interface Token {
    kind: string;
    name: string;
    params: string;
    expr: string;
    start: number;
    end: number;
}

const FILENAME_PATTERN = /[_a-zA-Z][_a-zA-Z0-9\.\/]*/;
const IDENT_PATTERN = /[_a-zA-Z][_a-zA-Z0-9]*/;
const PARAMS_PATTERN = /[_a-zA-Z0-9\., \t]*?/;

const TOKEN_RULES: [string, RegExp][] = [
    [TOKEN_STRING, /"[^"\n]*?"/],
    [TOKEN_COMMENT, /\/\*.*?\*\//],
    [TOKEN_LITERAL, /[^#]+/],
    [TOKEN_INCLUDE, new RegExp(`^#include[ \\t]+"(?<filename>${FILENAME_PATTERN.source})"\\s*?$`)],
    [TOKEN_CONSTANT, new RegExp(`^#define[ \\t]+(?<constant>${IDENT_PATTERN.source}) +(?<constant_expr>.*?)$`)],
    [TOKEN_MACRO, new RegExp(`^#define[ \\t](?<macro>${IDENT_PATTERN.source})\\((?<macro_params>${PARAMS_PATTERN.source})\\) +(?<macro_expr>.*?)$`)],
    [TOKEN_CALL, new RegExp(`#(?<call>${IDENT_PATTERN.source})\\((?<call_params>${PARAMS_PATTERN.source})\\)#`)],
    [TOKEN_ILLEGAL, /./],
];

const RE_TOKENS = new RegExp(
    TOKEN_RULES.map(([name, pattern]) => `(?<${name}>${pattern.source})`).join('|'),
    'gm'
);

class PreprocessorError extends Error {
    source: string;
    token: Token;
    filename: string;

    constructor(message: string, source: string, filename: string, token: Token) {
        super(message);
        this.source = source;
        this.token = token;
        this.filename = filename;
    }

    toString(): string {
        const lineNum = this.source.slice(0, this.token.start).split("\n").length;
        return `${super.toString()} (${this.filename}:${lineNum})`;
    }
}

function* tokenize(source: string, filename: string): Generator<Token> {
    const matches = source.matchAll(RE_TOKENS);
    for (const match of matches) {
        const kind = Object.keys(match.groups!).find(key => match.groups![key] !== undefined);

        if (kind === TOKEN_LITERAL || kind === TOKEN_COMMENT || kind === TOKEN_STRING) {
            yield {
                kind: TOKEN_LITERAL,
                name: "",
                params: "",
                expr: match[0],
                start: match.index!,
                end: match.index! + match[0].length,
            };
        } else if (kind === TOKEN_INCLUDE) {
            yield {
                kind: TOKEN_INCLUDE,
                name: "",
                params: "",
                expr: match.groups!.filename,
                start: match.index!,
                end: match.index! + match[0].length,
            };
        } else if (kind === TOKEN_CONSTANT) {
            yield {
                kind,
                name: match.groups!.constant,
                params: "",
                expr: match.groups!.constant_expr,
                start: match.index!,
                end: match.index! + match[0].length,
            };
        } else if (kind === TOKEN_MACRO) {
            yield {
                kind,
                name: match.groups!.macro,
                params: match.groups!.macro_params,
                expr: match.groups!.macro_expr,
                start: match.index!,
                end: match.index! + match[0].length,
            };
        } else if (kind === TOKEN_CALL) {
            yield {
                kind,
                name: match.groups!.call,
                params: match.groups!.call_params,
                expr: "",
                start: match.index!,
                end: match.index! + match[0].length,
            };
        } else if (kind === TOKEN_ILLEGAL) {
            yield {
                kind: TOKEN_LITERAL,
                name: "",
                params: "",
                expr: match[0],
                start: match.index!,
                end: match.index! + match[0].length,
            };
        } else {
            throw new PreprocessorError(
                `unexpected token kind ${kind} (${match[0]})`,
                source,
                filename,
                {
                    kind: TOKEN_ILLEGAL,
                    name: "",
                    params: "",
                    expr: match[0],
                    start: match.index!,
                    end: match.index! + match[0].length,
                }
            );
        }
    }
}

function preprocess(
    source: string,
    filename: string,
    stream: NodeJS.WritableStream,
    debug: boolean = false,
    constants: Record<string, string> = {},
    includeDepth: number = 0,
    macros: Record<string, [string, number]> = {}
): void {
    let leftStrip = false;

    for (const token of tokenize(source, filename)) {
        if (token.kind === TOKEN_LITERAL) {
            if (leftStrip) {
                stream.write(_lstrip_one(token.expr));
                leftStrip = false;
            } else {
                stream.write(token.expr);
            }
        } else if (token.kind === TOKEN_CONSTANT) {
            if (debug) {
                stream.write(`/* Define ${token.name} as ${token.expr} */\n`);
            }

            if (token.name in constants) {
                throw new PreprocessorError(
                    `illegal constant redefinition '${token.name}'`,
                    source,
                    filename,
                    token
                );
            }

            constants[token.name] = token.expr;
            leftStrip = true;
        } else if (token.kind === TOKEN_INCLUDE) {
            if (includeDepth + 1 > MAX_INCLUDE_DEPTH) {
                throw new PreprocessorError(
                    "maximum include depth reached",
                    source,
                    filename,
                    token
                );
            }

            if (debug) {
                stream.write(`/* Include ${token.expr} */\n`);
            }

            const fd = fs.readFileSync(token.expr, 'utf-8');
            preprocess(
                fd,
                filename,
                stream,
                debug,
                constants,
                includeDepth + 1,
                macros
            );

            if (debug) {
                stream.write(`/* End ${token.expr} */\n`);
            }

            leftStrip = true;
        } else if (token.kind === TOKEN_MACRO) {
            if (debug) {
                stream.write(`/* Define ${token.name}(${token.params}) as ${token.expr} */\n`);
            }

            if (token.name in macros) {
                throw new PreprocessorError(
                    `illegal macro redefinition '${token.name}'`,
                    source,
                    filename,
                    token
                );
            }

            const params = parse_parameters(token.params);
            const expr = parse_expression(params, token.expr);
            macros[token.name] = [expr, params.length];
            leftStrip = true;
        } else if (token.kind === TOKEN_CALL) {
            const params = parse_parameters(token.params);
            const [expr, nArgs] = macros[token.name] || ["", 0];

            if (debug) {
                if (params.length > 0) {
                    const used = [token.name, ...params];
                    stream.write(`/* Use ${used.slice(0, -1).join(', ')} and ${used[used.length - 1]} */ `);
                } else {
                    stream.write(`/* Use ${token.name} */ `);
                }
            }

            if (params.length !== nArgs) {
                console.log(token.name, params.length, nArgs, macros);
                stream.write(source.slice(token.start, token.end));
            } else {
                stream.write(
                    substitute_constants(constants, expr.replace(/{(\d+)}/g, (_, index) => params[+index]))
                );
            }

            leftStrip = false;
        } else {
            throw new PreprocessorError(
                `unknown token kind ${token}`,
                source,
                filename,
                token
            );
        }
    }
}

function parse_parameters(params: string): string[] {
    return params.split(",").map(param => param.trim());
}

function parse_expression(params: string[], expr: string): string {
    const _params: Record<string, string> = {};
    params.forEach((p, i) => _params[p] = String(i));
    const pattern = params.map(param => `\\b${param}\\b`).join('|');
    return expr.replace(new RegExp(`(${pattern})`, 'g'), (m) => `{${_params[m]}}`);
}

function substitute_constants(constants: Record<string, string>, expr: string): string {
    const pattern = Object.keys(constants).map(constant => `\\b${constant}\\b`).join('|');
    return expr.replace(new RegExp(`(${pattern})`, 'g'), (m) => constants[m]);
}

function _lstrip_one(s: string): string {
    return s && s[0] === "\n" ? s.slice(1) : s;
}

async function main() {
    const args = process.argv.slice(2);
    const infile = args[0] || 'rsc/input.txt';
    const outfile = args[1] || '-';
    const debug = args.includes('--debug') || args.includes('-d');

    const inputStream = infile === '-' ? process.stdin : fs.createReadStream(infile);
    const outputStream = outfile === '-' ? process.stdout : fs.createWriteStream(outfile);

    const rl = readline.createInterface({
        input: inputStream,
        output: outputStream,
        terminal: false
    });

    let source = '';
    for await (const line of rl) {
        source += line + '\n';
    }

    preprocess(source, infile, outputStream, debug);
}

main().catch(err => {
    console.error(err);
    process.exit(1);
});


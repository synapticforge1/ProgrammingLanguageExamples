// Rosetta Code: Compiler/Lexical analyzer - https://rosettacode.org/wiki/Compiler/lexical_analyzer
// Based on the Rosetta Code D solution (GFDL 1.3), adapted to read rsc/input.txt when no file is given and to print the task's output columns. See ATTRIBUTION.md.
import std.stdio;
import std.file : readText;
import std.format : format;
import std.ascii : isWhite, isDigit, isLower, isUpper;

struct Scanner
{
    const(char)[] slice;
    size_t pos;
    int line = 1;
    int col = 1;

    this(in char[] arr, size_t p)
    {
        slice = arr;
        pos = p;
    }

@safe pure @nogc:

    char peek() const => pos < slice.length ? slice[pos] : '\0';

    void advance()
    {
        if (slice[pos] == '\n')
        {
            line++;
            col = 1;
        }
        else
        {
            col++;
        }
        pos++;
    }

    char next()
    {
        advance();
        return peek();
    }

    void skipWhiteSpace()
    {
        foreach (i; pos .. slice.length)
        {
            if (peek().isWhite())
                advance();
        }
    }
}

import std.conv : to;

string makeSingleCharTokens(string[] args)() {
    string result;
    foreach(v; args) {
        result ~= "case '" ~ v[0] ~ "': \n" ~
            "\treturn simply(\"" ~ v[2..$] ~ "\"); \n"; 
    }
    return result;
}
struct Lexer
{
    const char[] source;
    Scanner s;
    Scanner pre_state;

    this(in char[] input)
    {
        this.source = input;
        s = Scanner(source, 0);
        pre_state = s;
    }

    
@safe pure:

    bool hasMore() const => s.pos < s.slice.length;
     
    
    string nextToken()
    {
        s.skipWhiteSpace();
        pre_state = s;

        switch (s.peek())
        {
        mixin(makeSingleCharTokens!(["* Op_multiply", "% Op_mod", "+ Op_add",
            "- Op_subtract", "( LeftParen", ") RightParen", "{ LeftBrace",
            "} RightBrace", "; Semicolon", ", Comma"]));
            
        case '&':
            return expect('&', "Op_and");
        case '|':
            return expect('|', "Op_or");
        case '<':
            return follow('=', "Op_lessequal", "Op_less");
        case '>':
            return follow('=', "Op_greaterequal", "Op_greater");
        case '=':
            return follow('=', "Op_equal", "Op_assign");
        case '!':
            return follow('=', "Op_notequal", "Op_not");
        case '/':
            return divideOrComment();
        case '\'':
            return charLit();
        case '"':
            return stringLit();
        case '\0':
            return makeToken("End_of_input");
        default:
            if (s.peek().isIdStart())
                return identifier();
            if (s.peek().isDigit())
                return integerLit();

            return error("Unrecognized character '" ~ s.peek() ~ "'");
        }
    }

    string error(string input) 
    {
        char initial = pre_state.slice[pre_state.pos];
        string code = format("%s %s", initial, s.col - pre_state.col);

        string msg = input;
        string spaces = [' '];
        msg ~= format("\n %s(%s, %s): %s", spaces, s.line, s.col, code);

        if (hasMore())
            s.advance();
        return makeToken("Error", msg);
    }

    string makeToken(string name, string value = "") const
    {
        return format("%5d  %5d %-14s%s\n", pre_state.line, pre_state.col, name, value.length ? " " ~ value : "");
    }

    string simply(string name)
    {
        s.advance();
        return makeToken(name);
    }

    string expect(char expected, string name)
    {
        if (s.next() == expected)
            return simply(name);

        return error("Unrecognized character '" ~ s.peek() ~ "'");

    }

    string follow(char expected, string ifyes, string ifno)
    {
        if (s.next() == expected)
            return simply(ifyes);
        return makeToken(ifno);
    }

    string divideOrComment()
    {
        if (s.next != '*')
            return simply("Op_divide");
        while (hasMore())
        {
            s.advance();
            if (s.peek() == '*' && s.next() == '/')
            {
                s.advance();
                return nextToken();
            }
        }
        return error("End-of-file in comment." ~
                " Closing comment characters not found.");
    }

    string charLit()
    {
        char n = s.next();
        if (n == '\'')
            return error("Empty character constant");

        if (n == '\\')
        {
            switch (s.next())
            {
            case 'n':
                n = '\n';
                break;
            case '\\':
                n = '\\';
                break;
            default:
                return error("Unknown escape sequence \\" ~ s.peek());
            }
        }

        if (s.next() != '\'')
            return error("Multi-character constant");

        s.advance();
        // convert char to its ascii number.
        string value = to!string(cast(ubyte) n);

        return makeToken("Integer", value);
    }

    string stringLit()
    {
        string text = `"`;

        while (s.next() != '"') switch (s.peek())
        {
        case '\\':
            switch (s.next())
            {
            case 'n':
                text ~= r"\n";
                continue;
            case '\\':
                text ~= r"\\";
                continue;
            default:
                return error("Unknown escape sequence \\" ~ s.peek());
            }

        case '\n':
            return error(
                "End-of-line while scanning string literal." ~
                    " Closing string character not found before end-of-line.");

        case '\0':
            return error(
                "End-of-file while scanning string literal." ~
                    " Closing string character not found.");

        default:
            text ~= s.peek();
        }
        text ~= '"';
        s.advance();
        return makeToken("String", text);
    }

    string identifier()
    {
        string text = [s.peek()];

        while (s.next().isIdEnd())
        {
            text ~= s.peek();
        }
        string i = keywords.get(text, null);
        if (i != null)
            return makeToken(i);

        return makeToken("Identifier", text);
    }

    import std.exception : ifThrown;

    string integerLit()
    {
        string text = [s.peek()];
        while (s.next().isDigit())
        {
            text ~= s.peek();
        }

        if (s.peek().isIdStart())
            return error(
                "Invalid number. Starts like a number," ~
                    " but ends in non-numeric characters.");
        // any minus signs are lexed as a subtraction
        // so all integer literals are positive here.
        int n = to!int(text).ifThrown(-1);
        if (n == -1)
            return error("Number exceeds maximum value");

        return makeToken("Integer", text);
    }
}

immutable string[string] keywords = [
    "if": "Keyword_if",
    "else": "Keyword_else",
    "while": "Keyword_while",
    "print": "Keyword_print",
    "putc": "Keyword_putc",
];

@safe pure @nogc
{
    bool isIdStart(char c) => isLetter(c) || c == '_';
    bool isIdEnd(char c) => isIdStart(c) || isDigit(c);

    bool isAlpha(char c) => isLetter(c) || isDigit(c);
    bool isLetter(char c) => isUpper(c) || isLower(c);
}
int main(string[] args)
{
    if (args.length > 3)
    {
        stderr.writeln("too many arguments");
        return 1;
    }

    string source;

    // a file named on the command line, otherwise rsc/input.txt
    source = readText(args.length == 1 ? "rsc/input.txt" : args[1]);

    string output;
    auto lex = Lexer(source);
    while (lex.hasMore())
    {
        output ~= lex.nextToken();
    }

    if (args.length < 3)
    {
        write(output);
    }
    else
    {
        toFile(output, args[2]);
    }

    return 0;
}

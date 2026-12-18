# Rosetta Code: Parsing/Shunting-yard algorithm - https://rosettacode.org/wiki/Parsing/Shunting-yard_algorithm
# Transliterated from main_py.py (Rosetta Code has no Mojo solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# /// end-conda-script
# Note: Mojo has no str.format width specs, so the centred/left-aligned table cells are padded by hand.


# (precedence, right associative), as the Python ops dict of OpInfo(prec, assoc)
def ops() -> Dict[String, Tuple[Int, Bool]]:
    return {
        "^": (4, True),
        "*": (3, False),
        "/": (3, False),
        "+": (2, False),
        "-": (2, False),
        "(": (9, False),
        ")": (0, False),
    }


def add_row(
    mut table: List[List[String]],
    v: String,
    action: String,
    outq: List[String],
    stack: List[String],
    note: String,
):
    var row: List[String] = [v, action, " ".join(outq), " ".join(stack), note]
    table.append(row^)


def shunting(tokens: List[String]) raises -> List[List[String]]:
    var outq: List[String] = []
    var stack: List[String] = []
    var table: List[List[String]] = []
    var op_info = ops()
    var header: List[String] = ["TOKEN", "ACTION", "RPN OUTPUT", "OP STACK", "NOTES"]
    table.append(header^)
    for ti in range(len(tokens)):
        var token = tokens[ti]
        var note = String("")
        var action = String("")
        if token not in op_info:
            action = "Add number to output"
            outq.append(token)
            add_row(table, token, action, outq, stack, note)
        else:
            var p1 = op_info[token][0]
            var r1 = op_info[token][1]
            var v = token
            note = "Pop ops from stack to output"
            while len(stack) > 0:
                var t2 = stack[len(stack) - 1]
                var p2 = op_info[t2][0]
                var cond: Bool
                if r1:
                    cond = p1 < p2
                else:
                    cond = p1 <= p2
                if cond:
                    if token != ")":
                        if t2 != "(":
                            _ = stack.pop()
                            action = "(Pop op)"
                            outq.append(t2)
                        else:
                            break
                    else:
                        if t2 != "(":
                            _ = stack.pop()
                            action = "(Pop op)"
                            outq.append(t2)
                        else:
                            _ = stack.pop()
                            action = '(Pop & discard "(")'
                            add_row(table, v, action, outq, stack, note)
                            break
                    add_row(table, v, action, outq, stack, note)
                    v = ""
                    note = ""
                else:
                    note = ""
                    break
                note = ""
            note = ""
            if token != ")":
                stack.append(token)
                action = "Push op token to stack"
            else:
                action = 'Discard ")"'
            add_row(table, v, action, outq, stack, note)
    var note = String("Drain stack to output")
    while len(stack) > 0:
        var t2 = stack.pop()
        outq.append(t2)
        add_row(table, "", "(Pop op)", outq, stack, note)
        note = ""
    return table^


def spaces(n: Int) -> String:
    var s = String("")
    for _ in range(n):
        s += " "
    return s


def main() raises:
    var infix = String("3 + 4 * 2 / ( 1 - 5 ) ^ 2 ^ 3")
    print("For infix expression: " + repr(infix) + "\n")
    var tokens: List[String] = []
    for piece in infix.strip().split():
        tokens.append(String(piece))
    var rp = shunting(tokens)
    var widths: List[Int] = [0, 0, 0, 0, 0]
    for r in range(len(rp)):
        for c in range(5):
            var w = rp[r][c].byte_length()
            if w > widths[c]:
                widths[c] = w
    var line = String("")
    for c in range(5):
        var cell = rp[0][c]
        var pad = widths[c] - cell.byte_length()
        var left = pad // 2
        if c > 0:
            line += " "
        line += spaces(left) + cell + spaces(pad - left)
    print(line)
    for r in range(1, len(rp)):
        line = ""
        for c in range(5):
            var cell = rp[r][c]
            if c > 0:
                line += " "
            line += cell + spaces(widths[c] - cell.byte_length())
        print(line)
    print("\n The final output RPN is: " + repr(rp[len(rp) - 1][2]))

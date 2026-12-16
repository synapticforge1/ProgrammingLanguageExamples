// Rosetta Code: Arithmetic evaluation - https://rosettacode.org/wiki/Arithmetic_evaluation
// Existing TypeScript version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
class AstNode {
    opr: (a: number, b: number) => number;
    l: AstNode | LeafNode;
    r: AstNode | LeafNode;

    constructor(opr: (a: number, b: number) => number, left: AstNode | LeafNode, right: AstNode | LeafNode) {
        this.opr = opr;
        this.l = left;
        this.r = right;
    }

    eval(): number {
        return this.opr(this.l.eval(), this.r.eval());
    }
}

class LeafNode {
    v: number;

    constructor(valStrg: string) {
        this.v = parseInt(valStrg);
    }

    eval(): number {
        return this.v;
    }
}

class Yaccer {
    operstak: Array<[(a: number, b: number) => number, number, number]>;
    nodestak: Array<AstNode | LeafNode>;
    v: (valStrg: string) => void;
    o: (operchar: string) => void;
    po: (operchar: string) => void;
    pc: (operchar: string) => void;

    constructor() {
        this.operstak = [];
        this.nodestak = [];
        Object.assign(this, this.state1);
    }

    v1(valStrg: string): void {
        this.nodestak.push(new LeafNode(valStrg));
        Object.assign(this, this.state2);
    }

    o2(operchar: string): void {
        const openParen = (a: number, b: number): number => 0;

        const opDict: { [key: string]: [(a: number, b: number) => number, number, number] } = {
            '+': [(a, b) => a + b, 2, 2],
            '-': [(a, b) => a - b, 2, 2],
            '*': [(a, b) => a * b, 3, 3],
            '/': [(a, b) => a / b, 3, 3],
            '^': [Math.pow, 4, 5],
            '(': [openParen, 0, 8]
        };

        const operPrecidence = opDict[operchar][2];
        this.redeuce(operPrecidence);

        this.operstak.push(opDict[operchar]);
        Object.assign(this, this.state1);
    }

    syntaxErr(char: string): void {
        console.log(`parse error - near operator "${char}"`);
    }

    pc2(operchar: string): void {
        this.redeuce(1);
        if (this.operstak.length > 0) {
            this.operstak.pop();
        } else {
            console.log('Error - no open parenthesis matches close parens.');
        }
        Object.assign(this, this.state2);
    }

    end(): AstNode | LeafNode {
        this.redeuce(0);
        return this.nodestak.pop()!;
    }

    redeuce(precidence: number): void {
        while (this.operstak.length > 0) {
            const tailOper = this.operstak[this.operstak.length - 1];
            if (tailOper[1] < precidence) break;

            const oper = this.operstak.pop()![0];
            const vrgt = this.nodestak.pop()!;
            const vlft = this.nodestak.pop()!;
            this.nodestak.push(new AstNode(oper, vlft, vrgt));
        }
    }

    state1 = { v: this.v1, o: this.syntaxErr, po: this.o2, pc: this.syntaxErr };
    state2 = { v: this.syntaxErr, o: this.o2, po: this.syntaxErr, pc: this.pc2 };
}

function Lex(exprssn: string, p: Yaccer): AstNode | LeafNode {
    let bgn: number | null = null;
    let cp = -1;
    for (const c of exprssn) {
        cp += 1;
        if ('+-/*^()'.includes(c)) {
            if (bgn !== null) {
                p.v(exprssn.slice(bgn, cp));
                bgn = null;
            }
            if (c === '(') p.po(c);
            else if (c === ')') p.pc(c);
            else p.o(c);
        } else if (' \t'.includes(c)) {
            if (bgn !== null) {
                p.v(exprssn.slice(bgn, cp));
                bgn = null;
            }
        } else if ('0123456789'.includes(c)) {
            if (bgn === null) {
                bgn = cp;
            }
        } else {
            console.log('Invalid character in expression');
            if (bgn !== null) {
                p.v(exprssn.slice(bgn, cp));
                bgn = null;
            }
        }
    }

    if (bgn !== null) {
        p.v(exprssn.slice(bgn, cp + 1));
        bgn = null;
    }
    return p.end();
}

(function main(){
    const expr = "(1+3)*7";
    const astTree = Lex(expr, new Yaccer());
    console.log(`${expr} = ${astTree.eval()}`);
}).call(this)

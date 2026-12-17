// Rosetta Code: Ternary logic - https://rosettacode.org/wiki/Ternary_logic
// Based on the Rosetta Code C++ solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
#include <iostream>
#include <stdlib.h>

class trit {
public:
    static const trit False, Maybe, True;

    trit operator !() const {
        return static_cast<Value>(-value);
    }

    trit operator &&(const trit &b) const {
        return (value < b.value) ? value : b.value;
    }

    trit operator ||(const trit &b) const {
        return (value > b.value) ? value : b.value;
    }

    trit operator >>(const trit &b) const {
        return -value > b.value ? static_cast<Value>(-value) : b.value;
    }

    trit operator ==(const trit &b) const {
        return static_cast<Value>(value * b.value);
    }

    // exclusive-or: the negation of equivalence
    trit operator ^(const trit &b) const {
        return !(*this == b);
    }

    char chr() const {
        return "F?T"[value + 1];
    }

    // names as the other languages print them: operands padded to five columns
    const char *pad() const {
        return value == FALSE ? "FALSE" : value == TRUE ? "TRUE " : "MAYBE";
    }

    const char *res() const {
        return value == FALSE ? "FALSE" : value == TRUE ? "TRUE" : "MAYBE";
    }

protected:
    typedef enum { FALSE=-1, MAYBE, TRUE } Value;

    Value value;

    trit(const Value value) : value(value) { }
};

std::ostream& operator<<(std::ostream &os, const trit &t)
{
    os << t.chr();
    return os;
}

const trit trit::False = trit(trit::FALSE);
const trit trit::Maybe = trit(trit::MAYBE);
const trit trit::True = trit(trit::TRUE);

int main(int, char**) {
    const trit trits[3] = { trit::False, trit::True, trit::Maybe };

#define for_each(name) \
    for (size_t name=0; name<3; ++name)

#define show_op(op, help) \
    std::cout << "\nTrit logical " help ", '" #op "'\n"; \
    for_each(a) for_each(b) \
        std::cout << "  " << trits[a].pad() << " " #op " " << trits[b].pad() \
                  << " = " << (trits[a] op trits[b]).res() << "\n";

    std::cout << "\nTrit logical inverse, '~'\n";
    for_each(a) std::cout << "  ~" << trits[a].pad() << " = " << (!trits[a]).res() << "\n";

    // && and || on trit are the overloaded operators; they print as & and | here
#define show_op2(op, sym, help) \
    std::cout << "\nTrit logical " help ", '" sym "'\n"; \
    for_each(a) for_each(b) \
        std::cout << "  " << trits[a].pad() << " " sym " " << trits[b].pad() \
                  << " = " << (trits[a] op trits[b]).res() << "\n";

    show_op2(&&, "&", "and");
    show_op2(||, "|", "or");
    show_op(^, "exclusive-or");
    return EXIT_SUCCESS;
}

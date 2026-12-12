// Rosetta Code: Stream merge - https://rosettacode.org/wiki/Stream_merge
// Adapted from the Rosetta Code D solution (GFDL 1.3), updated for the shared word-stream test data and one-word-per-line output. See ATTRIBUTION.md.
import std.range.primitives;
import std.stdio;
import std.array : split;

// An output range that writes each element on its own line
struct OutputWriter {
    void put(E)(E e) {
        stdout.writeln(e);
    }
}

void main() {
    mergeN(OutputWriter(),
        "ant cat emu hen".split,
        "bee cat dog hen owl".split,
        "ape bat dog fox yak".split);
}

/+ Write the smallest element from r1 and r2 until both ranges are empty +/
void merge2(IN,OUT)(OUT sink, IN r1, IN r2)
if (isInputRange!IN && isOutputRange!(OUT, ElementType!IN)) {
    import std.algorithm : copy;

    while (!r1.empty && !r2.empty) {
        auto a = r1.front;
        auto b = r2.front;
        if (a<b) {
            sink.put(a);
            r1.popFront;
        } else {
            sink.put(b);
            r2.popFront;
        }
    }
    copy(r1, sink);
    copy(r2, sink);
}

/+ Write the smallest element from the sources until all ranges are empty +/
void mergeN(OUT,IN)(OUT sink, IN[] source ...)
if (isInputRange!IN && isOutputRange!(OUT, ElementType!IN)) {
    ElementType!IN value;
    bool done, hasValue;
    int idx;

    do {
        hasValue = false;
        done = true;
        idx = -1;

        foreach(i,r; source) {
            if (!r.empty) {
                if (hasValue) {
                    if (r.front < value) {
                        value = r.front;
                        idx = cast(int) i;
                    }
                } else {
                    hasValue = true;
                    value = r.front;
                    idx = cast(int) i;
                }
            }
        }

        if (idx > -1) {
            sink.put(source[idx].front);
            source[idx].popFront;
            done = false;
        }
    } while (!done);
}

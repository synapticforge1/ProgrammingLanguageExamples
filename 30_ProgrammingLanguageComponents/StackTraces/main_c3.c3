// Rosetta Code: Stack traces - https://rosettacode.org/wiki/Stack_traces
// Transliterated from main_cs.cs (Rosetta Code has no C3 solution). Captures the stack with std::os::backtrace::capture_current and looks the addresses up with symbolize_backtrace; prints the function name and base file name:line only, no address or offset. The capture call itself and the frames above main (C runtime start-up) are left out because they vary. See ATTRIBUTION.md.
import std::io, std::os::backtrace;

fn void inner() @noinline
{
	void*[32] buf;
	void*[] frames = backtrace::capture_current(&buf);
	BacktraceList list = backtrace::symbolize_backtrace(mem, frames)!!;
	foreach (bt : list)
	{
		if (bt.function == "capture_current") continue;
		String file = bt.file;
		foreach_r (i, c : bt.file) if (c == '/' || c == '\\') { file = bt.file[i + 1..]; break; }
		io::printfn("%s\n    at %s:%d", bt.function, file, bt.line);
		if (bt.function == "_$main") break; // the user main; the frames above it are the C runtime
	}
}

fn void middle() @noinline { inner(); io::print(""); } // the print after the call keeps it from becoming a tail call, so the frame stays

fn void outer() @noinline { middle(); io::print(""); }

fn void main()
{
	outer();
	io::print("");
}

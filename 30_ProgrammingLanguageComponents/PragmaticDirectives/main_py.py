# Rosetta Code: Pragmatic directives - https://rosettacode.org/wiki/Pragmatic_directives
# Existing Python version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
# Changed: `problem` was never defined (NameError), so it is set to False; the rest of the file is kept, and the program now
# also prints the __future__ module's directive names (as the Rosetta Code Python entry does) and the effect of one of them.
from __future__ import annotations
import __future__
import sys

problem = False
if problem:
    sys.exit(1)

print("__future__ directives:", " ".join(__future__.all_feature_names))


def f(x: NotDefinedAnywhere) -> None:
    pass


# With "from __future__ import annotations" (active for this whole file) annotations stay unevaluated strings.
print("annotation of x:", f.__annotations__["x"])
print("compiler flag:", __future__.annotations.compiler_flag)

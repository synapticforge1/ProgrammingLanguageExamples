# Rosetta Code: Runtime evaluation/In an environment - https://rosettacode.org/wiki/Runtime_evaluation/In_an_environment
# Existing Python version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
def eval_with_x(code, a, b):
	return eval(code, {'x':b}) - eval(code, {'x':a})

print(eval_with_x('2 ** x', 3, 5))

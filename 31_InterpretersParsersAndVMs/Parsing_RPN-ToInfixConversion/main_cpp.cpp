// Rosetta Code: Parsing/RPN to infix conversion - https://rosettacode.org/wiki/Parsing/RPN_to_infix_conversion
// Based on the Rosetta Code C++ solution (GFDL 1.3), adapted to the shared test data and output format (per-token trace in main_py's format, D56; minimal parentheses: the left operand is parenthesized only when it binds looser). See ATTRIBUTION.md.
#include <iostream>
#include <stack>
#include <string>
#include <map>
#include <vector>
 
using namespace std;
 
struct Entry_
{
	string expr_;
	string op_;
	string rep_;
};
 
bool PrecedenceLess(const string& lhs, const string& rhs, bool assoc)
{
	static const map<string, int> KNOWN({ { "+", 1 }, { "-", 1 }, { "*", 2 }, { "/", 2 }, { "^", 3 } });
	int l = KNOWN.count(lhs) ? KNOWN.find(lhs)->second : 0;
	int r = KNOWN.count(rhs) ? KNOWN.find(rhs)->second : 0;
	// equal precedence: a left operand needs parentheses only under ^ (right associative), a right operand under all others
	return l < r || (l == r && (assoc ? rhs == "^" : rhs != "^"));
}
void Parenthesize(Entry_* old, const string& token, bool assoc)
{
	if (!old->op_.empty() && PrecedenceLess(old->op_, token, assoc))
		old->expr_ = '(' + old->expr_ + ')';
}
 
void AddToken(stack<Entry_>* stack, const string& token)
{
	if (token.find_first_of("0123456789") != string::npos)
		stack->push(Entry_({ token, string(), "'" + token + "'" }));	// it's a number, no operator
	else
	{	// it's an operator
		if (stack->size() < 2)
			cout<<"Stack underflow";
		auto rhs = stack->top();
		Parenthesize(&rhs, token, false);
		stack->pop();
		auto lhs = stack->top();
		Parenthesize(&lhs, token, true);
		stack->top().expr_ = lhs.expr_ + ' ' + token + ' ' + rhs.expr_;
		stack->top().op_ = token;
		stack->top().rep_ = "Node(" + rhs.rep_ + ",'" + token + "'," + lhs.rep_ + ")";
	}
	// print the stack after each token, bottom first
	std::stack<Entry_> copy = *stack;
	vector<string> reps;
	while (!copy.empty()) { reps.insert(reps.begin(), copy.top().rep_); copy.pop(); }
	string line = token + string(token.size() < 7 ? 7 - token.size() : 0, ' ') + "[";
	for (size_t i = 0; i < reps.size(); i++) line += (i ? ", " : "") + reps[i];
	cout << line << "]\n";
}
 
 
string ToInfix(const string& src)
{
	stack<Entry_> stack;
	cout << "TOKEN  STACK\n";
	for (auto start = src.begin(), p = src.begin(); ; ++p)
	{
		if (p == src.end() || *p == ' ')
		{
			if (p > start)
				AddToken(&stack, string(start, p));
			if (p == src.end())
				break;
			start = p + 1;
		}
	}
	if (stack.size() != 1)
		cout<<"Incomplete expression";
	return stack.top().expr_;
}
 
int main(void)
{
	try
	{
		string r1 = ToInfix("3 4 2 * 1 5 - 2 3 ^ ^ / +");
		cout << "Input:  3 4 2 * 1 5 - 2 3 ^ ^ / +\n";
		cout << "Output: " << r1 << "\n\n";
		string r2 = ToInfix("1 2 + 3 4 + ^ 5 6 + ^");
		cout << "Input:  1 2 + 3 4 + ^ 5 6 + ^\n";
		cout << "Output: " << r2 << "\n";
		return 0;
	}
	catch (...)
	{
		cout << "Failed\n";
		return -1;
	}
}

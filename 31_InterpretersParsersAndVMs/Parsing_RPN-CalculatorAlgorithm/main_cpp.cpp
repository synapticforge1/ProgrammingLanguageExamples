// Rosetta Code: Parsing/RPN calculator algorithm - https://rosettacode.org/wiki/Parsing/RPN_calculator_algorithm
// Based on the Rosetta Code C++ solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// The stack is printed as main_py does: a list of floats in Python's repr (std::to_chars gives the shortest text,
// ".0" is added to whole numbers).
#include <vector>
#include <string>
#include <sstream>
#include <iostream>
#include <cmath>
#include <algorithm>
#include <iterator>
#include <cstdlib>
#include <charconv>

std::string fmt(double v) {
  char buf[64];
  auto r = std::to_chars(buf, buf + 64, v);
  std::string s(buf, r.ptr);
  if (s.find_first_of(".en") == std::string::npos) s += ".0";
  return s;
}

double rpn(const std::string &expr){
  std::istringstream iss(expr);
  std::vector<double> stack;
  std::string token;
  while (iss >> token) {
    std::cout << token << " [";
    double tokenNum;
    if (std::istringstream(token) >> tokenNum) {
      stack.push_back(tokenNum);
    } else {
      double secondOperand = stack.back();
      stack.pop_back();
      double firstOperand = stack.back();
      stack.pop_back();
      if (token == "*")
	stack.push_back(firstOperand * secondOperand);
      else if (token == "/")
	stack.push_back(firstOperand / secondOperand);
      else if (token == "-")
	stack.push_back(firstOperand - secondOperand);
      else if (token == "+")
	stack.push_back(firstOperand + secondOperand);
      else if (token == "^")
	stack.push_back(std::pow(firstOperand, secondOperand));
      else { //just in case
	std::cerr << "Error" << std::endl;
	std::exit(1);
      }
    }
    for (size_t i = 0; i < stack.size(); i++)
      std::cout << (i ? ", " : "") << fmt(stack[i]);
    std::cout << "]" << std::endl;
  }
  return stack.back();
}

int main() {
  std::string s = "3 4 2 * 1 5 - 2 3 ^ ^ / +";
  rpn(s);

  return 0;
}

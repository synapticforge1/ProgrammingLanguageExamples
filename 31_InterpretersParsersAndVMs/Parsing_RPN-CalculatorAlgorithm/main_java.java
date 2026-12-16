// Rosetta Code: Parsing/RPN calculator algorithm - https://rosettacode.org/wiki/Parsing/RPN_calculator_algorithm
// Based on the Rosetta Code Java solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// The stack is printed as main_py does: a list of floats in Python's repr (BigDecimal.toPlainString avoids
// Double.toString's exponent form for 0.0001220703125).
import java.math.BigDecimal;
import java.util.Iterator;
import java.util.LinkedList;

public class Main {
	public static void main(String[] args) {
		evalRPN("3 4 2 * 1 5 - 2 3 ^ ^ / +");
	}

	private static String repr(double d) {
		return new BigDecimal(Double.toString(d)).toPlainString();
	}

	private static String show(LinkedList<Double> stack) {
		StringBuilder sb = new StringBuilder("[");
		Iterator<Double> it = stack.descendingIterator();
		while (it.hasNext()) {
			sb.append(repr(it.next()));
			if (it.hasNext()) sb.append(", ");
		}
		return sb.append("]").toString();
	}

	private static void evalRPN(String expr){
		LinkedList<Double> stack = new LinkedList<Double>();
		for (String token : expr.split("\\s")){
			System.out.print(token + " ");
			if (token.equals("*")) {
				double secondOperand = stack.pop();
				double firstOperand = stack.pop();
				stack.push(firstOperand * secondOperand);
			} else if (token.equals("/")) {
				double secondOperand = stack.pop();
				double firstOperand = stack.pop();
				stack.push(firstOperand / secondOperand);
			} else if (token.equals("-")) {
				double secondOperand = stack.pop();
				double firstOperand = stack.pop();
				stack.push(firstOperand - secondOperand);
			} else if (token.equals("+")) {
				double secondOperand = stack.pop();
				double firstOperand = stack.pop();
				stack.push(firstOperand + secondOperand);
			} else if (token.equals("^")) {
				double secondOperand = stack.pop();
				double firstOperand = stack.pop();
				stack.push(Math.pow(firstOperand, secondOperand));
			} else {
				try {
					stack.push(Double.parseDouble(token+""));
				} catch (NumberFormatException e) {
    					System.out.println("\nError: invalid token " + token);
    					return;
				}
			}
			System.out.println(show(stack));
		}
		if (stack.size() > 1) {
			System.out.println("Error, too many operands: " + stack);
			return;
		}
	}
}

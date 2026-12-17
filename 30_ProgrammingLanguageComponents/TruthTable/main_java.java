// Rosetta Code: Truth table - https://rosettacode.org/wiki/Truth_table
// Based on the Rosetta Code Java solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// Changed from the RC code: the infix expressions are read from stdin with the shared prompt (an empty line or end of input ends the loop) and converted to the RC code's postfix symbols by toPostfix(), which is new; the table prints in the shared format (0 and 1, " : "); the class is Main for the single-file launcher.
import java.util.ArrayList;
import java.util.HashMap;
import java.util.Iterator;
import java.util.LinkedHashSet;
import java.util.List;
import java.util.Map;
import java.util.Set;
import java.util.Stack;

public class Main {
    public static void main( final String... args ) throws java.io.IOException {
        final java.io.BufferedReader in = new java.io.BufferedReader( new java.io.InputStreamReader( System.in ) );
        while ( true ) {
            System.out.print( "\nBoolean expression: " );
            System.out.flush();
            final String line = in.readLine();
            final String text = line == null ? "" : line.trim();
            if ( text.isEmpty() ) break;
            System.out.println();
            System.out.print( new Main( text, toPostfix( text ) ) );
        }
        System.out.println( "\nThank you" );
    }

    private interface Operator {
        boolean evaluate( Stack<Boolean> s );
    }

    /**
     * Supported operators and what they do. For more ops, add entries here.
     */
    private static final Map<String,Operator> operators = new HashMap<String,Operator>() {{
        // Can't use && or || because shortcut evaluation may mean the stack is not popped enough
        put( "&", stack -> Boolean.logicalAnd( stack.pop(), stack.pop() ) );
        put( "|", stack -> Boolean.logicalOr( stack.pop(), stack.pop() ) );
        put( "!", stack -> ! stack.pop() );
        put( "^", stack -> ! stack.pop().equals ( stack.pop() ) );
    }};

    private final List<String> variables;
    private final String[]     symbols;
    private final String       text;

    /**
     * Constructs a truth table for the symbols in an expression.
     */
    public Main( final String text, final String... symbols ) {
        final Set<String> variables = new LinkedHashSet<>();

        for ( final String symbol : symbols ) {
            if ( ! operators.containsKey( symbol ) ) {
                variables.add( symbol );
            }
        }
        this.variables = new ArrayList<>( variables );
        this.symbols = symbols;
        this.text = text;
    }

    private static int prec( final String op ) {
        return op.equals( "&" ) ? 3 : op.equals( "^" ) ? 2 : 1;
    }

    /** New: converts infix (& binds tighter than ^, ^ tighter than |) to the postfix symbols the RC code evaluates. */
    private static String[] toPostfix( final String src ) {
        final List<String> out = new ArrayList<>();
        final Stack<String> ops = new Stack<>();
        for ( final char ch : src.toCharArray() ) {
            final String c = String.valueOf( ch );
            if ( ch == ' ' ) continue;
            if ( ch == '(' ) ops.push( c );
            else if ( ch == ')' ) {
                while ( ! ops.peek().equals( "(" ) ) out.add( ops.pop() );
                ops.pop();
            } else if ( operators.containsKey( c ) ) {
                while ( ! ops.isEmpty() && ! ops.peek().equals( "(" ) && prec( ops.peek() ) >= prec( c ) ) out.add( ops.pop() );
                ops.push( c );
            } else out.add( c );
        }
        while ( ! ops.isEmpty() ) out.add( ops.pop() );
        return out.toArray( new String[0] );
    }

    @Override
    public String toString () {
        final StringBuilder result = new StringBuilder();

        result.append( String.join( " ", variables ) ).append( " : " ).append( text ).append( '\n' );
        for ( final List<Boolean> values : enumerate( variables.size () ) ) {
            final StringBuilder row = new StringBuilder();
            for ( final Boolean value : values ) {
                row.append( row.length() > 0 ? " " : "" ).append( value ? '1' : '0' );
            }
            result.append( row ).append( " : " )
                .append( evaluate( values ) ? '1' : '0' )
                .append( '\n' );
        }

        return result.toString ();
    }

    /**
     * Recursively generates T/F values
     */
    private static List<List<Boolean>> enumerate( final int size ) {
        if ( 1 == size )
            return new ArrayList<List<Boolean>>() {{
                add( new ArrayList<Boolean>() {{ add(false); }} );
                add( new ArrayList<Boolean>() {{ add(true);  }} );
            }};

        return new ArrayList<List<Boolean>>() {{
            for ( final List<Boolean> head : enumerate( size - 1 ) ) {
                add( new ArrayList<Boolean>( head ) {{ add(false); }} );
                add( new ArrayList<Boolean>( head ) {{ add(true);  }} );
            }
        }};
    }

    /**
     * Evaluates the expression for a set of values.
     */
    private boolean evaluate( final List<Boolean> enumeration ) {
        final Iterator<Boolean>   i      = enumeration.iterator();
        final Map<String,Boolean> values = new HashMap<>();
        final Stack<Boolean>      stack  = new Stack<>();

        variables.forEach ( v -> values.put( v, i.next() ) );
        for ( final String symbol : symbols ) {
            final Operator op = operators.get ( symbol );

            // Reverse Polish notation makes this bit easy
            stack.push(
                null == op
                    ? values.get ( symbol )
                    : op.evaluate ( stack )
            );
        }
        return stack.pop();
    }
}

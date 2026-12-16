// Rosetta Code: S-expressions - https://rosettacode.org/wiki/S-expressions
// Based on the Rosetta Code Java solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// The solution's seven files (package jfkbits) are joined into one source file; its pretty-printing toString is unchanged.
import java.io.BufferedReader;
import java.io.IOException;
import java.io.Reader;
import java.io.StreamTokenizer;
import java.io.StringReader;
import java.util.AbstractCollection;
import java.util.Arrays;
import java.util.Iterator;
import java.util.ArrayList;

public class Main
{
    // LispParserDemo
    public static void main(String args[])
    {
        String input = " ( ( data \"quoted data\" 123 4.5)\n         (data (123 (4.5) \"(more\" \"data)\")))";
        System.out.println("Input S-expression: '" + input.replace("\n", "\\n") + "'");

        LispTokenizer tzr = new LispTokenizer(input);
        LispParser parser = new LispParser(tzr);

        try
        {
            LispParser.Expr result = parser.parseExpr();
            System.out.println("\nParsed to Python: " + repr(result));
            System.out.println("\nThen back to: '" + write(result) + "'");
        }
        catch (LispParser.ParseException e1)
        {
            e1.printStackTrace();
        }
    }

    // The parsed list as Python prints it: strings and symbols in single quotes, numbers bare.
    static String repr(LispParser.Expr e)
    {
        if (e instanceof ExprList)
        {
            StringBuilder sb = new StringBuilder("[");
            boolean first = true;
            for (LispParser.Expr x : (ExprList) e)
            {
                if (!first) sb.append(", ");
                first = false;
                sb.append(repr(x));
            }
            return sb.append("]").toString();
        }
        Atom a = (Atom) e;
        if (!(a instanceof StringAtom) && isNumber(a.name))
            return number(a.name);
        return "'" + a.name + "'";
    }

    // The list written back as one line; strings are always quoted, symbols and numbers are not.
    static String write(LispParser.Expr e)
    {
        if (e instanceof ExprList)
        {
            StringBuilder sb = new StringBuilder("(");
            boolean first = true;
            for (LispParser.Expr x : (ExprList) e)
            {
                if (!first) sb.append(" ");
                first = false;
                sb.append(write(x));
            }
            return sb.append(")").toString();
        }
        Atom a = (Atom) e;
        if (a instanceof StringAtom) return "\"" + a.name + "\"";
        return isNumber(a.name) ? number(a.name) : a.name;
    }

    static boolean isNumber(String s)
    {
        try { Double.parseDouble(s); return !s.matches(".*[a-zA-Z].*"); }
        catch (NumberFormatException ex) { return false; }
    }

    // An integral value prints as an int, the others as the shortest double text.
    static String number(String s)
    {
        double d = Double.parseDouble(s);
        return d == Math.rint(d) ? Long.toString((long) d) : Double.toString(d);
    }
}

// LispTokenizer
class LispTokenizer implements Iterator<Token>
{
    // Instance variables have default access to allow unit tests access.
    StreamTokenizer m_tokenizer;
    IOException m_ioexn;

    /** Constructs a tokenizer that scans input from the given string.
     * @param src A string containing S-expressions.
     */
    public LispTokenizer(String src)
    {
        this(new StringReader(src));
    }

    /** Constructs a tokenizer that scans input from the given Reader.
     * @param r Reader for the character input source
     */
    public LispTokenizer(Reader r)
    {
        if(r == null)
            r = new StringReader("");
        BufferedReader buffrdr = new BufferedReader(r);
        m_tokenizer = new StreamTokenizer(buffrdr);
        m_tokenizer.resetSyntax(); // We don't like the default settings

        m_tokenizer.whitespaceChars(0, ' ');
        m_tokenizer.wordChars(' '+1,255);
        m_tokenizer.ordinaryChar('(');
        m_tokenizer.ordinaryChar(')');
        m_tokenizer.ordinaryChar('\'');
        m_tokenizer.commentChar(';');
        m_tokenizer.quoteChar('"');
    }

    public Token peekToken()
    {
        if(m_ioexn != null)
            return null;
        try
        {
            m_tokenizer.nextToken();
        }
        catch(IOException e)
        {
            m_ioexn = e;
            return null;
        }
        if(m_tokenizer.ttype == StreamTokenizer.TT_EOF)
            return null;
        Token token = new Token(m_tokenizer);
        m_tokenizer.pushBack();
        return token;
    }

    public boolean hasNext()
    {
        if(m_ioexn != null)
            return false;
        try
        {
            m_tokenizer.nextToken();
        }
        catch(IOException e)
        {
            m_ioexn = e;
            return false;
        }
        if(m_tokenizer.ttype == StreamTokenizer.TT_EOF)
            return false;
        m_tokenizer.pushBack();
        return true;
    }

    /** Return the most recently caught IOException, if any,
     *
     * @return
     */
    public IOException getIOException()
    {
        return m_ioexn;
    }

    public Token next()
    {
        try
        {
            m_tokenizer.nextToken();
        }
        catch(IOException e)
        {
            m_ioexn = e;
            return null;
        }

        Token token = new Token(m_tokenizer);
        return token;
    }

    public void remove()
    {
    }
}

// Token
class Token
{
    public static final int SYMBOL = StreamTokenizer.TT_WORD;
    public int type;
    public String text;
    public int line;

    public Token(StreamTokenizer tzr)
    {
        this.type = tzr.ttype;
        this.text = tzr.sval;
        this.line = tzr.lineno();
    }

    public String toString()
    {
        switch(this.type)
        {
            case SYMBOL:
            case '"':
                return this.text;
            default:
                return String.valueOf((char)this.type);
        }
    }
}

// Atom
class Atom implements LispParser.Expr
{
    String name;
    public String toString()
    {
        return name;
    }
    public Atom(String text)
    {
        name = text;
    }

}

// StringAtom
class StringAtom extends Atom
{
    public String toString()
    {
        // StreamTokenizer hardcodes escaping with \, and doesn't allow \n inside words
        String escaped = name.replace("\\", "\\\\").replace("\n", "\\n").replace("\r", "\\r").replace("\"", "\\\"");
        return "\""+escaped+"\"";
    }

    public StringAtom(String text)
    {
        super(text);
    }
    public String getValue()
    {
        return name;
    }
}

// ExprList
class ExprList extends ArrayList<LispParser.Expr> implements LispParser.Expr
{
    ExprList parent = null;
    int indent =1;

    public int getIndent()
    {
        if (parent != null)
        {
            return parent.getIndent()+indent;
        }
        else return 0;
    }

    public void setIndent(int indent)
    {
        this.indent = indent;
    }

    public void setParent(ExprList parent)
    {
        this.parent = parent;
    }

    public String toString()
    {
        String indent = "";
        if (parent != null && parent.get(0) != this)
        {
            indent = "\n";
            char[] chars = new char[getIndent()];
            Arrays.fill(chars, ' ');
            indent += new String(chars);
        }

        String output = indent+"(";
        for(Iterator<LispParser.Expr> it=this.iterator(); it.hasNext(); )
        {
            LispParser.Expr expr = it.next();
            output += expr.toString();
            if (it.hasNext())
                output += " ";
        }
        output += ")";
        return output;
    }

    @Override
    public synchronized boolean add(LispParser.Expr e)
    {
        if (e instanceof ExprList)
        {
            ((ExprList) e).setParent(this);
            if (size() != 0 && get(0) instanceof Atom)
                ((ExprList) e).setIndent(2);
        }
        return super.add(e);
    }

}

// LispParser
class LispParser
{
    LispTokenizer tokenizer;

    public LispParser(LispTokenizer input)
    {
        tokenizer=input;
    }

    public class ParseException extends Exception
    {

    }

    public interface Expr
    {
        // abstract parent for Atom and ExprList
    }

    public Expr parseExpr() throws ParseException
    {
        Token token = tokenizer.next();
        switch(token.type)
        {
            case '(': return parseExprList(token);
            case '"': return new StringAtom(token.text);
            default: return new Atom(token.text);
        }
    }


    protected ExprList parseExprList(Token openParen) throws ParseException
    {
        ExprList acc = new ExprList();
        while(tokenizer.peekToken().type != ')')
        {
            Expr element = parseExpr();
            acc.add(element);
        }
        Token closeParen = tokenizer.next();
        return acc;
    }

}

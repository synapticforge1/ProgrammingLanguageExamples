// Rosetta Code: Read a configuration file - https://rosettacode.org/wiki/Read_a_configuration_file
// Based on the Rosetta Code Java solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// Changed from the RC code: class Main, the file is rsc/rosetta.conf, and main prints the five values like main_py.py (the RC code printed the whole HashMap, whose order is not fixed).
import java.io.BufferedReader;
import java.io.FileReader;
import java.io.IOException;
import java.io.PrintStream;
import java.util.Arrays;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import java.util.regex.Matcher;
import java.util.regex.Pattern;

public class Main {
    private static final Pattern             LINE_PATTERN = Pattern.compile( "([^ =]+)[ =]?(.*)" );
    private static final Map<String, Object> DEFAULTS     = new HashMap<String, Object>() {{
        put( "needspeeling", false );
        put( "seedsremoved", false );
    }};

    public static void main( final String[] args ) throws Exception {
        final PrintStream out = new PrintStream( System.out, true, "UTF-8" );
        final Map<String, Object> map = parseFile( "rsc/rosetta.conf" );
        final String[][] shown = { { "Needs Peeling", "needspeeling" }, { "Full Name", "fullname" },
            { "Favorite Fruit", "favouritefruit" }, { "Seeds Removed", "seedsremoved" }, { "Other Family", "otherfamily" } };
        for ( final String[] s : shown ) {
            final Object value = map.get( s[ 1 ] );
            out.println( s[ 0 ] + ":" );
            if ( value instanceof List ) {
                final StringBuilder sb = new StringBuilder( "[" );
                for ( final Object item : (List<?>) value ) {
                    if ( sb.length() > 1 ) sb.append( ", " );
                    sb.append( "'" ).append( item ).append( "'" );
                }
                out.println( sb.append( "]" ) );
            } else {
                out.println( value );
            }
            out.println();
        }
    }

    public static Map<String, Object> parseFile( final String fileName ) {
        final Map<String, Object> result = new HashMap<String, Object>( DEFAULTS );
        /*v*/ BufferedReader      reader = null;

        try {
            reader = new BufferedReader( new FileReader( fileName ) );
            for ( String line; null != ( line = reader.readLine() );  ) {
                parseLine( line, result );
            }
        } catch ( final IOException x ) {
            throw new RuntimeException( "Oops: " + x, x );
        } finally {
            if ( null != reader ) try {
                reader.close();
            } catch ( final IOException x2 ) {
                System.err.println( "Could not close " + fileName + " - " + x2 );
            }
        }

        return result;
    }

    private static void parseLine( final String line, final Map<String, Object> map ) {
        if ( "".equals( line.trim() ) || line.startsWith( "#" ) || line.startsWith( ";" ) )
            return;

        final Matcher matcher = LINE_PATTERN.matcher( line );

        if ( ! matcher.matches() ) {
            System.err.println( "Bad config line: " + line );
            return;
        }

        final String key   = matcher.group( 1 ).trim().toLowerCase();
        final String value = matcher.group( 2 ).trim();

        if ( "".equals( value ) ) {
            map.put( key, true );
        } else if ( -1 == value.indexOf( ',' ) ) {
            map.put( key, value );
        } else {
            final String[] values = value.split( "," );

            for ( int i = 0; i < values.length; i++ ) {
                values[ i ] = values[ i ].trim();
            }
            map.put( key, Arrays.asList( values ) );
        }
    }
}

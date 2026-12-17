// Rosetta Code: Window management - https://rosettacode.org/wiki/Window_management
// Based on the Rosetta Code Java solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// Changed (D67): the buttons and dialogs became direct calls, each followed by a check line, and the window closes itself after a second.
import java.awt.EventQueue;
import java.awt.Frame;
import java.lang.reflect.InvocationTargetException;
import javax.swing.JFrame;
import javax.swing.JLabel;
import javax.swing.border.EmptyBorder;

public class Main {
   // These are the windows we're controlling, but any JFrame would do
   private static class ControlledWindow extends JFrame {
      public ControlledWindow( final String title ) {
         super( title );
         getRootPane().setBorder( new EmptyBorder( 3, 3, 3, 3 ) );
         setDefaultCloseOperation( JFrame.DISPOSE_ON_CLOSE );
         add( new JLabel( "I am the window under control." ) );
         setBounds( 0, 0, 400, 300 );
         setVisible( true );
      }
   }

   private static ControlledWindow window;

   private static String tf( final boolean b ) {
      return b ? "true" : "false";
   }

   // Run a step on the UI thread and give the window system a moment to settle
   private static void ui( final Runnable step ) throws InterruptedException, InvocationTargetException {
      EventQueue.invokeAndWait( step );
      Thread.sleep( 200 );
   }

   // Here comes the useful bit - window control code
   public static void main( final String[] args ) throws Exception {
      ui( () -> window = new ControlledWindow( "Universal Window Manager" ) );
      System.out.println( "Window created: " + window.getTitle() );

      ui( () -> window.setVisible( false ) );
      System.out.println( "Window hidden: visible=" + tf( window.isVisible() ) );

      ui( () -> window.setVisible( true ) );
      System.out.println( "Window shown: visible=" + tf( window.isVisible() ) );

      ui( () -> window.setState( Frame.ICONIFIED ) );
      System.out.println( "Window minimized: minimized=" + tf( ( window.getExtendedState() & Frame.ICONIFIED ) != 0 ) );

      ui( () -> window.setExtendedState( Frame.NORMAL ) );
      System.out.println( "Window restored: minimized=" + tf( ( window.getExtendedState() & Frame.ICONIFIED ) != 0 )
         + " maximized=" + tf( ( window.getExtendedState() & Frame.MAXIMIZED_BOTH ) == Frame.MAXIMIZED_BOTH ) );

      ui( () -> window.setExtendedState( Frame.MAXIMIZED_BOTH ) );
      System.out.println( "Window maximized: maximized=" + tf( ( window.getExtendedState() & Frame.MAXIMIZED_BOTH ) == Frame.MAXIMIZED_BOTH ) );

      ui( () -> window.setExtendedState( Frame.NORMAL ) );
      System.out.println( "Window restored: minimized=" + tf( ( window.getExtendedState() & Frame.ICONIFIED ) != 0 )
         + " maximized=" + tf( ( window.getExtendedState() & Frame.MAXIMIZED_BOTH ) == Frame.MAXIMIZED_BOTH ) );

      ui( () -> window.setLocation( 100, 80 ) );
      System.out.println( "Window moved: x=" + window.getX() + " y=" + window.getY() );

      ui( () -> window.setBounds( window.getX(), window.getY(), 640, 480 ) );
      System.out.println( "Window resized: width=" + window.getWidth() + " height=" + window.getHeight() );

      Thread.sleep( 1000 );

      ui( () -> window.dispose() );
      System.out.println( "Window closed: exists=" + tf( window.isDisplayable() ) );
      System.exit( 0 );
   }
}

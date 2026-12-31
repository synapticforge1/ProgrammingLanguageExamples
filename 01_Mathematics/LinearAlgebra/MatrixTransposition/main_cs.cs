// Rosetta Code: Matrix transposition - https://rosettacode.org/wiki/Matrix_transposition
// Based on the Rosetta Code C# solution (GFDL 1.3), adapted to the shared test data (the 3x3 matrix and the output format of main_py.py). See ATTRIBUTION.md.
using System;
using System.Text;
namespace prog
{
	class MainClass
	{
		public static void Main (string[] args)
		{
			double[,] m = { {1,2,3},{4,5,6},{7,8,9} };

			Print( "Original", m );

			double[,] t = Transpose( m );

			Print( "Transposed", t );
		}

		public static void Print( string label, double[,] t )
		{
			Console.WriteLine( label + ":" );
			for( int i=0; i<t.GetLength(0); i++ )
			{
				Console.Write( "  [" );
				for( int j=0; j<t.GetLength(1); j++ )
					Console.Write( t[i,j] + ( j == t.GetLength(1) - 1 ? "]" : ", " ) );
				Console.WriteLine("");
			}
			Console.WriteLine("");
		}

		public static double[,] Transpose( double[,] m )
		{
			double[,] t = new double[m.GetLength(1),m.GetLength(0)];
			for( int i=0; i<m.GetLength(0); i++ )
				for( int j=0; j<m.GetLength(1); j++ )
					t[j,i] = m[i,j];

			return t;
		}
	}
}

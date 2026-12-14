// Rosetta Code: Playfair cipher - https://rosettacode.org/wiki/Playfair_cipher
// Based on the Rosetta Code C++ solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
#include <iostream>
#include <string>

using namespace std;

class playfair
{
public:
    // Returns the en/decrypted text in digrams separated by spaces.
    string doIt( string k, string t, bool ij, bool e )
    {
	_txt = "";
	createGrid( k, ij ); getTextReady( t, ij, e );
	if( e ) doIt( 1 ); else doIt( -1 );
	return digrams();
    }

    void showGrid()
    {
	cout << "The table to be used is :\n" << endl;
	for( int y = 0; y < 5; y++ )
	{
	    for( int x = 0; x < 5; x++ )
	    {
		if( x ) cout << " ";
		cout << _m[y][x];
	    }
	    cout << endl;
	}
    }

private:
    void doIt( int dir )
    {
	int a, b, c, d; string ntxt;
	for( string::const_iterator ti = _txt.begin(); ti != _txt.end(); ti++ )
	{
	    if( getCharPos( *ti++, a, b ) )
		if( getCharPos( *ti, c, d ) )
		{
		    if( a == c )     { ntxt += getChar( a, b + dir ); ntxt += getChar( c, d + dir ); }
		    else if( b == d ){ ntxt += getChar( a + dir, b ); ntxt += getChar( c + dir, d ); }
		    else             { ntxt += getChar( c, b ); ntxt += getChar( a, d ); }
		}
	}
	_txt = ntxt;
    }

    string digrams()
    {
	string out;
	for( size_t i = 0; i + 1 < _txt.length(); i += 2 )
	{
	    if( i ) out += ' ';
	    out += _txt[i]; out += _txt[i + 1];
	}
	return out;
    }

    char getChar( int a, int b )
    {
	return _m[ (b + 5) % 5 ][ (a + 5) % 5 ];
    }

    bool getCharPos( char l, int &a, int &b )
    {
	for( int y = 0; y < 5; y++ )
	    for( int x = 0; x < 5; x++ )
		if( _m[y][x] == l )
		{ a = x; b = y; return true; }

	return false;
    }

    void getTextReady( string t, bool ij, bool e )
    {
	for( string::iterator si = t.begin(); si != t.end(); si++ )
	{
	    *si = toupper( *si ); if( *si < 65 || *si > 90 ) continue;
	    if( *si == 'J' && ij ) *si = 'I';
	    else if( *si == 'Q' && !ij ) continue;
	    _txt += *si;
	}
	if( e )
	{
	    string ntxt = ""; size_t len = _txt.length();
	    for( size_t x = 0; x < len; x += 2 )
	    {
		ntxt += _txt[x];
		if( x + 1 < len )
		{
		    if( _txt[x] == _txt[x + 1] ) ntxt += 'X';
		    ntxt += _txt[x + 1];
		}
	    }
	    _txt = ntxt;
	}
	if( _txt.length() & 1 ) _txt += 'X';
    }

    void createGrid( string k, bool ij )
    {
	if( k.length() < 1 ) k = "KEYWORD"; 
	k += "ABCDEFGHIJKLMNOPQRSTUVWXYZ"; string nk = "";
	for( string::iterator si = k.begin(); si != k.end(); si++ )
	{
	    *si = toupper( *si ); if( *si < 65 || *si > 90 ) continue;
	    if( ( *si == 'J' && ij ) || ( *si == 'Q' && !ij ) )continue;
	    if( nk.find( *si ) == string::npos ) nk += *si;
	}
	copy( nk.begin(), nk.end(), &_m[0][0] );
    }

    string _txt; char _m[5][5];
};

int main( int argc, char* argv[] )
{
    // Fixed input (the task's example) instead of reading it from the terminal; J = I.
    string key = "Playfair example", txt = "Hide the gold in...the TREESTUMP!!!";
    playfair pf;
    string enc = pf.doIt( key, txt, true, true );
    pf.showGrid();
    cout << "\nEncoded text is : " << enc << endl;
    cout << "Decoded text is : " << pf.doIt( key, enc, true, false ) << endl;
    return 0;
}

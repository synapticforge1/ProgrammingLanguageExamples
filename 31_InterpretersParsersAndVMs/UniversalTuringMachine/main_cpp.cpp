// Rosetta Code: Universal Turing machine - https://rosettacode.org/wiki/Universal_Turing_machine
// Based on the Rosetta Code C++ solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// The machine files of the original (and its menu) are replaced by the same lines held in memory, and the tape window is printed in the shared format.
#include <vector>
#include <string>
#include <iostream>
#include <algorithm>
#include <fstream>
#include <iomanip>
//--------------------------------------------------------------------------------------------------
typedef unsigned int uint;
using namespace std;
const uint TAPE_MAX_LEN = 49152;
//--------------------------------------------------------------------------------------------------
struct action { char write, direction; };
//--------------------------------------------------------------------------------------------------
class tape
{
public:
    tape( uint startPos = TAPE_MAX_LEN >> 1 ) : MAX_LEN( TAPE_MAX_LEN ) { _sp = startPos; reset(); }
    void reset() { clear( '0' ); headPos = _sp; lo = hi = _sp; }
    char read(){ return _t[headPos]; }
    void input( string a ){ if( a == "" ) return; for( uint s = 0; s < a.length(); s++ ) _t[headPos + s] = a[s]; hi = headPos + a.length() - 1; }
    void clear( char c ) {  _t.clear(); blk = c; _t.resize( MAX_LEN, blk ); }
    void action( const action* a ) { write( a->write ); move( a->direction ); }
    void print( const string& st )
    {
	cout << st << " \t ";
	for( uint x = lo; x <= hi; x++ )
	{
	    if( x == headPos ) cout << "[" << _t[x] << "] "; else cout << _t[x] << " ";
	}
	cout << endl;
    }
private:
    void move( char d ) { if( d == 'N' ) return; headPos += d == 'R' ? 1 : -1; if( headPos >= MAX_LEN ) headPos = d == 'R' ? 0 : MAX_LEN - 1; if( headPos < lo ) lo = headPos; if( headPos > hi ) hi = headPos; }
    void write( char a ) { if( a != 'N' ) { if( a == 'B' ) _t[headPos] = blk; else _t[headPos] = a; } }
    string _t; uint headPos, _sp, lo, hi; char blk; const uint MAX_LEN;
};
//--------------------------------------------------------------------------------------------------
class state
{
public:
    bool operator ==( const string o ) { return o == name; }
    string name, next; char symbol, write, direction;
};
//--------------------------------------------------------------------------------------------------
class actionTable
{
public:
    bool loadTable( const vector<string>& lines )
    {
	reset();
	size_t i = 0; string str; state stt;
	while( i < lines.size() )
	{
	    str = lines[i++]; if( str[0] == '\'' ) break;
	    parseState( str, stt ); states.push_back( stt );
	}
	while( i < lines.size() )
	{
	    str = lines[i++]; if( str == "" ) continue;
	    if( str[0] == '!' ) blank = str.erase( 0, 1 )[0];
	    if( str[0] == '^' ) curState = str.erase( 0, 1 );
	    if( str[0] == '>' ) input = str.erase( 0, 1 );
	}
	return true;
    }

    bool action( char symbol, action& a )
    {
	vector<state>::iterator f = states.begin();
	while( true )
	{
	    f = find( f, states.end(), curState );
	    if( f == states.end() ) return false;
	    if( ( *f ).symbol == '*' || ( *f ).symbol == symbol || ( ( *f ).symbol == 'B' && blank == symbol ) )
	    { a.direction = ( *f ).direction; a.write = ( *f ).write; curState = ( *f ).next; break; }
	    f++;
	}
	return true;
    }
    void reset() { states.clear(); blank = '0'; curState = input = ""; }
    string getInput() { return input; }
    char getBlank() { return blank; }
    string getState() { return curState; }
private:
    void parseState( string str, state& stt )
    {
	string a[5]; int idx = 0;
	for( string::iterator si = str.begin(); si != str.end(); si++ )
	{ if( ( *si ) == ';' ) idx++; else a[idx].append( &( *si ), 1 ); }
	stt.name = a[0]; stt.symbol = a[1][0]; stt.write = a[2][0]; stt.direction = a[3][0]; stt.next = a[4];
    }
    vector<state> states; char blank; string curState, input;
};
//--------------------------------------------------------------------------------------------------
class utm
{
public:
    void start( const vector<string>& machine )
    {
	reset(); at.loadTable( machine ); startMachine();
    }
private:
    void simulate()
    {
	char r; action a;
	while( true ) { tp.print( at.getState() ); r = tp.read(); if( !( at.action( r, a ) ) ) break; tp.action( &a ); }
    }

    void reset() { tp.reset(); at.reset(); }
    void startMachine() { tp.clear( at.getBlank() ); tp.input( at.getInput() ); simulate(); }

    tape tp; actionTable at;
};
//--------------------------------------------------------------------------------------------------
int main( int a, char* args[] )
{
    utm mm;
    cout << "incr machine\n" << endl;
    mm.start( { "q0;1;1;R;q0", "q0;B;1;N;qf", "'", "!B", "^q0", ">111" } );
    cout << "\nbusy beaver\n" << endl;
    mm.start( { "a;0;1;R;b", "a;1;1;L;c", "b;0;1;L;a", "b;1;1;R;b", "c;0;1;L;b", "c;1;1;N;halt", "'", "!0", "^a" } );
    cout << "\nsorting test\n" << endl;
    mm.start( { "A;1;1;R;A", "A;2;3;R;B", "A;0;0;L;E", "B;1;1;R;B", "B;2;2;R;B", "B;0;0;L;C",
		"C;1;2;L;D", "C;2;2;L;C", "C;3;2;L;E", "D;1;1;L;D", "D;2;2;L;D", "D;3;1;R;A",
		"E;1;1;L;E", "E;0;0;R;STOP", "'", "!0", "^A", ">22212212121212" } );
    return 0;
}

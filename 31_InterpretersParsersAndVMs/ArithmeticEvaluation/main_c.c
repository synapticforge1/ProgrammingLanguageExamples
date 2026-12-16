// Rosetta Code: Arithmetic evaluation - https://rosettacode.org/wiki/Arithmetic_evaluation
// Based on the Rosetta Code C solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.

#include <stdlib.h>
#include <stdio.h>
#include <string.h>
#include <setjmp.h>

#define TREESIZE 1000
#define ERROR(s) {pointer(); puts(s); longjmp(jmpbuf, 1);}

static char *tests[] = {"(1+3)*7"};

typedef struct { char op; int left, right; } Tree;
static Tree *ast;
static int top; // index of next available
static int topmax = TREESIZE;
static char *start;
static char *pos;
static jmp_buf jmpbuf;

static void
pointer(void) { printf( "%*c ", 9 + (int)(pos - start), '^' ); }

static void
extend(void)
  {
  ast = (Tree *)realloc( ast, (topmax *= 10) * sizeof(Tree) );
  if( ast == NULL ) ERROR( "ERROR: out of memory" );
  }

static int             // returns index of head node
expr( int precedence ) // eBNF+: expr(p) = operand { operator expr(newp) }
  {
  int tree;            // will return this
  int rightside;       // tree that follows an operator
  char op;
  if( top >= topmax - 3 ) extend();
  pos += strspn( pos, " " ); // skip whitespace
  switch( *pos )
    {
  case '0': case '1': case '2': case '3': case '4': // it is a number
  case '5': case '6': case '7': case '8': case '9':
    ast[top] = (Tree){'N', strtol( pos, &pos, 10 ), 0};
    tree = top++;
    break;
  case '(': // or an open paren
    pos++;
    tree = expr(0); // parens contain a single expression, followed by
    if( *pos != ')' ) ERROR("ERROR: close paren missing")
    pos++;
    break;
  default: ERROR("ERROR: operand expected");
    }
  while(*pos) // the {} part of eBNF 'expr = operand { operator expr }'
    {
    if( top >= topmax - 3 ) extend();
    pos += strspn( pos, " " );
    switch( op = *pos )
      {
#define BUILDNODE(Pin,Pout)                   \
      if( precedence > Pin ) return tree;     \
      pos++;                                  \
      rightside = expr(Pout);                 \
      ast[top] = (Tree){op, tree, rightside}; \
      tree = top++;                           \
      break;
    case '+': case '-': BUILDNODE(1,2)
    case '*': case '/': BUILDNODE(2,3)
    default: return( tree );
      }
    }
  return( tree );
  }

static void
printtree( int tree, int indent ) // pretty self-explanatory
  {
  if( ast[tree].op == 'N' ) // it is a number
    printf( "%5d:%*c'%d'\n", tree, indent, ' ', ast[tree].left );
  else // NOTE: node index precedes the :
    {
    printf( "%5d: %*c %d %d\n", tree, indent, // print node
      ast[tree].op, ast[tree].left, ast[tree].right );
    printtree(ast[tree].left, indent + 4); // then the children
    printtree(ast[tree].right, indent + 4);
    }
  }

static int
value( int tree ) // evaluate a tree
  {
  switch( ast[tree].op )
    {
  case 'N': return ast[tree].left;
  case '+': return value(ast[tree].left) + value(ast[tree].right); // with
  case '-': return value(ast[tree].left) - value(ast[tree].right); // the
  case '*': return value(ast[tree].left) * value(ast[tree].right); // children
  case '/': {
    int numerator = value(ast[tree].left);
    int denominator = value(ast[tree].right);
    if( denominator ) return numerator / denominator;
    printf("ERROR: %d/0 divide-by-zero attempted\n", numerator);
    longjmp(jmpbuf, 1);
    }
  default:
    printf( "ERROR: bad op %d\n", ast[tree].op ); // should not but ...
    longjmp(jmpbuf, 1);
    }
  }

int
main( int argc, char *argv[] )
  {
  ast = (Tree *)malloc(topmax * sizeof(Tree)); // space for tree nodes
  if( ast == NULL ) ERROR( "ERROR: node space allocation failed" );
  for ( int i = 0; i < sizeof(tests) / sizeof(char *); i++ )
    {
    if( setjmp(jmpbuf) ) continue;
    start = pos = tests[i]; // set to start of test string
    // (the page printed "Input:" lines and the tree; the shared output is one line)
    top = 0; // set to first available treenode
    int tree = expr(0); // build tree by parsing string
    if( *pos ) ERROR( "ERROR: incomplete parse"); // not at end
    printf( "%s = %d\n", start, value(tree));
    }
  exit(0);
  }

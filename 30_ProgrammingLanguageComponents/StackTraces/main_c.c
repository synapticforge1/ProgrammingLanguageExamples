// Rosetta Code: Stack traces - https://rosettacode.org/wiki/Stack_traces
// Adapted from the Rosetta Code C solution (GFDL 1.3), updated for this toolchain: execinfo.h (backtrace, backtrace_symbols_fd) does not exist in the Windows C library that zig uses, and it prints addresses. So by D73 each function pushes its own __func__ and line on a stack that print_stack_trace prints. See ATTRIBUTION.md.
#include <stdio.h>
#include <stdlib.h>

#define MAX_BT 200

static const char *frame_func[MAX_BT];
static int frame_line[MAX_BT];
static int depth = 0;

#define ENTER() (frame_func[depth] = __func__, frame_line[depth] = __LINE__, depth++)
#define LEAVE() (depth--)

void print_stack_trace()
{
  printf("--- (depth %d) ---\n", depth);
  for (int i = depth - 1; i >= 0; i--)
    printf("%s at main_c.c:%d\n", frame_func[i], frame_line[i]);
}


void inner(int k)
{
  ENTER();
  print_stack_trace();
  LEAVE();
}

void middle(int x, int y)
{
  ENTER();
  inner(x*y);
  LEAVE();
}

void outer(int a, int b, int c)
{
  ENTER();
  middle(a+b, b+c);
  LEAVE();
}

int main()
{
  ENTER();
  outer(2,3,5);
  LEAVE();
  return EXIT_SUCCESS;
}

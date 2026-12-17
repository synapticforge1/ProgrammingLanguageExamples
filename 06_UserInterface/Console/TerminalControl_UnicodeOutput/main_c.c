// Rosetta Code: Terminal control/Unicode output - https://rosettacode.org/wiki/Terminal_control/Unicode_output
// Adapted from the Rosetta Code C solution (GFDL 1.3), updated for a NULL-safe environment lookup and the shared output. See ATTRIBUTION.md.
// Checks LC_ALL, LC_CTYPE, then LANG (first one set) for "UTF"; a miss only prints a note on stderr (D65: output is deterministic under verify). Always writes the UTF-8 bytes of U+25B3.
#include <stdlib.h>
#include <stdio.h>
#include <string.h>

int
main ()
{
  int i;
  const char *names[] = { "LC_ALL", "LC_CTYPE", "LANG" };
  char *str = NULL;
  for (i = 0; i < 3 && (str == NULL || str[0] == 0); i++)
    str = getenv (names[i]);
  if (str == NULL)
    str = "";

  for (i = 0; strlen (str) >= 3 && str[i + 2] != 00; i++)
    {
      if ((str[i] == 'u' && str[i + 1] == 't' && str[i + 2] == 'f')
          || (str[i] == 'U' && str[i + 1] == 'T' && str[i + 2] == 'F'))
        {
          i = -1;
          break;
        }
    }

  if (i != -1)
    fprintf (stderr, "Unicode support is not announced by the locale.\n");
  printf ("\u25b3\n");

  return 0;
}

# Rosetta Code: Text processing/1 - https://rosettacode.org/wiki/Text_processing/1
# Existing Python version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
import re
from pathlib import Path
import os

if __name__ == "__main__":
  rx = re.compile(r'\s+')
  cwd = os.path.dirname(os.path.abspath(__file__))
  file = Path(cwd + "/rsc/readings.txt")
  fmt = "Line:  {}  Reject: {:2d}  Accept: {:2d}  Line_tot: {:7.3f}  Line_avg: {:7.3f}"
  grand_total = 0.0
  readings = 0
  date = ""
  run = 0
  max_run = -1
  finish_line = ""

  with file.open() as f:
      for line in f:
          fields = rx.split(line.strip())
          date = fields[0]
          if len(fields) == 49:
              accept = 0
              total = 0.0
              for i in range(1, len(fields), 2):
                  if int(fields[i + 1]) >= 1:
                      accept += 1
                      total += float(fields[i])
                      if run > max_run:
                          max_run = run
                          finish_line = date
                      run = 0
                  else:
                      run += 1
              grand_total += total
              readings += accept
              if accept > 0:
                  print(fmt.format(date, 24 - accept, accept, total, total / accept))
              else:
                  print(f"Line:  {date}  Reject: 24  Accept:  0  Line_tot:   0.000  Line_avg:   0.000")
          else:
              print(f"Line:  {date} does not have 49 fields and has been ignored")

  if run > max_run:
      max_run = run
      finish_line = date

  average = grand_total / readings if readings > 0 else 0
  print(f"\nFile     = {file.name}")
  print(f"Total    = {grand_total:7.3f}")
  print(f"Readings = {readings}")
  print(f"Average  = {average:<7.3f}")
  print(f"\nMaximum run of {max_run} consecutive false readings")
  print(f"ends at line starting with date: {finish_line}")
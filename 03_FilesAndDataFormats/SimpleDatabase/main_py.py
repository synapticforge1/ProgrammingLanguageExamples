# Rosetta Code: Simple database - https://rosettacode.org/wiki/Simple_database
# Existing Python version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
# Changed (D82): works on a copy of rsc/simdb.csv in a fresh work_py/ folder (removed at the end, removal retries because Windows can briefly hold a deleted file) and prints the database name without its path; the old path join with a leading slash found no file.
# Changed: new option -D/--date DATE enters the date by hand (the task allows it), so output is repeatable; end of input ends the interactive loop; stdout is UTF-8. verify runs it with -i and stdin.txt.
import argparse
from datetime import datetime, timezone
import shlex
import csv
import os
import sys
import shutil
import time

def print_record(record):
    """Helper to format record output"""
    print(f"\nDate: {record[3]}\nTag: {record[1]}\nDesc: {record[0]}\nFields: {record[2]}")

def do_add(args, dbname):
    description = args.description or ''
    tag = args.tag or ''
    fields = dict(args.field or [])
    date = args._date
    
    with open(dbname, 'a', newline='', encoding='utf-8') as db:
        writer = csv.writer(db)
        writer.writerow([description, tag, str(fields), date])
    print(f'Added record to {os.path.basename(dbname)}')

def do_remove(args, dbname):
    if not args.description:
        print("Error: -d (description) is required to identify the record to remove.")
        return
    
    if not os.path.exists(dbname):
        print("Database not found.")
        return

    records = []
    with open(dbname, 'r', newline='', encoding='utf-8') as db:
        reader = csv.reader(db)
        records = [row for row in reader if row and row[0] != args.description]
    
    with open(dbname, 'w', newline='', encoding='utf-8') as db:
        writer = csv.writer(db)
        writer.writerows(records)
    print(f'Removed records matching "{args.description}"')

def do_pl(args, dbname):
    if not os.path.exists(dbname):
        print("Database empty or not found.")
        return
    with open(dbname, 'r', newline='', encoding='utf-8') as db:
        records = [r for r in csv.reader(db) if r]
    if records:
        print_record(records[-1])
    else:
        print("No records found.")

def do_pt(args, dbname):
    if not args.tag:
        print("Error: -t (tag) is required for this command.")
        return
    if not os.path.exists(dbname):
        print("Database not found.")
        return
    with open(dbname, 'r', newline='', encoding='utf-8') as db:
        for record in csv.reader(db):
            if record and record[1] == args.tag:
                print_record(record)

def do_pa(args, dbname):
    if not os.path.exists(dbname):
        print("Database not found.")
        return
    with open(dbname, 'r', newline='', encoding='utf-8') as db:
        records = [r for r in csv.reader(db) if len(r) >= 4]
    
    if not records:
        print("No records to display.")
        return

    records.sort(key=lambda x: x[3])
    for record in records:
        print_record(record)

# Mapping commands to functions
do_command = {
    'add': do_add, 
    'remove': do_remove, 
    'pl': do_pl, 
    'pt': do_pt, 
    'pa': do_pa
}

def parse_args(input_list=None):
    """Set up, parse, and return arguments"""
    
    # Check if we are in interactive mode (input_list will be present)
    is_interactive = input_list is not None
    
    # Custom usage strings
    cli_usage = "simdb [-h] [-d DESCRIPTION] [-t TAG] [-f FIELD FIELD] [-i] [{add,remove,pl,pt,pa,exit}]"
    int_usage = "simdb> [{add,remove,pl,pt,pa,exit}] [-d DESCRIPTION] [-t TAG] [-f FIELD FIELD]"
    
    parser = argparse.ArgumentParser(
        prog="simdb", 
        usage=int_usage if is_interactive else cli_usage, # Toggle based on mode
        description="Simple Database Utility",
        formatter_class=argparse.RawTextHelpFormatter
    )
    
    parser.add_argument('command', 
                        choices='add remove pl pt pa exit'.split(), 
                        nargs='?', 
                        default='pa',
                        help='add: Add entry\nremove: Remove entry\npl: Print latest\npt: Print by tag\npa: Print all (default)\nexit: Close session')
    
    parser.add_argument('-d', '--description', help='A description of the item.')
    parser.add_argument('-t', '--tag', help='A category or tag')
    parser.add_argument('-f', '--field', nargs=2, action='append', help='Other optional fields (key value)')
    parser.add_argument('-D', '--date', help='Enter the date by hand (default: now, UTC)')
    
    # Hide -i flag in interactive help
    if is_interactive:
        parser.add_argument('-i', '--interactive', action='store_true', help=argparse.SUPPRESS)
    else:
        parser.add_argument('-i', '--interactive', action='store_true', help='Keep the session open')

    if input_list is not None:
        return parser.parse_args(input_list)
    return parser.parse_args()

def run_logic(args, dbname):
    """Executes the specific command logic"""
    if args.command == 'exit':
        print("Exiting...")
        sys.exit(0)
        
    if args.command in do_command:
        args._date = args.date or datetime.now(timezone.utc).isoformat()
        do_command[args.command](args, dbname)

def start_interactive(dbname):
    """Loop for interactive mode"""
    print("--- SimDB Interactive Mode (Type 'exit' to quit) ---")
    while True:
        try:
            cmd_input = input("\nsimdb> ").strip()
            if not cmd_input:
                continue
            
            split_input = shlex.split(cmd_input)
            parsed = parse_args(split_input)
            run_logic(parsed, dbname)
            
        except EOFError:
            break
        except SystemExit:
            # Catch argparse's exit (like -h) to keep the loop alive
            # unless the command was explicitly 'exit'
            if 'split_input' in locals() and 'exit' in split_input:
                break
            continue 
        except Exception as e:
            print(f"Error: {e}")

def remove_work(work):
    # Windows can briefly hold a deleted file, so removal retries
    for _ in range(50):
        shutil.rmtree(work, ignore_errors=True)
        if not os.path.exists(work):
            return
        time.sleep(0.02)
    raise OSError("cannot remove " + work)

if __name__ == '__main__':
    sys.stdout.reconfigure(encoding='utf-8', newline='\n')
    script_dir = os.path.dirname(os.path.abspath(__file__))
    work = os.path.join(script_dir, 'work_py')
    remove_work(work)
    os.makedirs(work, exist_ok=True)
    shutil.copyfile(os.path.join(script_dir, 'rsc', 'simdb.csv'), os.path.join(work, 'simdb.csv'))
    dbname = os.path.join(work, 'simdb.csv')
    try:
        args = parse_args()
        if args.interactive:
            start_interactive(dbname)
        else:
            run_logic(args, dbname)
    except SystemExit:
        pass
    finally:
        remove_work(work)

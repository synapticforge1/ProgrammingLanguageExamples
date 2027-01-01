---
[dependencies]
clap = { version = "4.0", features = ["derive"] }
csv = "1.1"
jiff = "0.2"
shlex = "1.3"
---
// Rosetta Code: Simple database - https://rosettacode.org/wiki/Simple_database
// Existing Rust version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Changed (D82): works on a copy of rsc/simdb.csv in a fresh work_rs/ folder (removed at the end, removal retries because Windows can briefly hold a deleted file) and prints the database name without its path; the old path join with a leading slash found no file.
// Changed: new -D/--date option on add (the date may be entered by hand); fields print and keep order like Python's dict instead of a HashMap's Debug text; remove without -d, pt without -t, exit and the empty-database messages are Python's; pa and pt skip short rows; end of input ends the interactive loop; the two comment lines that preceded the frontmatter (a cargo -Z script, run from a terminal) moved below it so verify finds the frontmatter.
// this is a cargo -Z script main_rs.rs [args] only script file
// Changed (D99): jiff replaces chrono, which is no longer maintained.
// run only from terminal
use jiff::Timestamp;
use clap::{Parser, Subcommand};
use std::error::Error;
use std::fs::{self, File, OpenOptions};
use std::io::{self, Write};
use std::path::PathBuf;

#[derive(Parser)]
#[command(
    name = "simdb",
    about = "Simple Database Utility",
    disable_help_subcommand = true,
    override_usage = "simdb> [COMMAND] [OPTIONS]"
)]
struct Cli {
    #[command(subcommand)]
    command: Option<Commands>,

    #[arg(short, long, help = "Keep the session open")]
    interactive: bool,
}

#[derive(Subcommand, Debug)]
enum Commands {
    /// Add entry
    Add {
        #[arg(short, long)]
        description: Option<String>,
        #[arg(short, long)]
        tag: Option<String>,
        #[arg(short, long, value_names = &["KEY", "VALUE"], number_of_values = 2, action = clap::ArgAction::Append)]
        field: Vec<String>,
        #[arg(short = 'D', long, help = "Enter the date by hand (default: now, UTC)")]
        date: Option<String>,
    },
    /// Remove entry
    Remove {
        #[arg(short, long)]
        description: Option<String>,
    },
    /// Print latest
    Pl,
    /// Print by tag
    Pt {
        #[arg(short, long)]
        tag: Option<String>,
    },
    /// Print all (default)
    Pa,
    /// Close session
    Exit,
}

const WORK: &str = "work_rs";

fn main() -> Result<(), Box<dyn Error>> {
    remove_work();
    fs::create_dir_all(WORK)?;
    let db_path = PathBuf::from(WORK).join("simdb.csv");
    fs::copy("rsc/simdb.csv", &db_path)?;

    let cli = Cli::parse();

    let result = if cli.interactive {
        start_interactive(&db_path)
    } else {
        let cmd = cli.command.unwrap_or(Commands::Pa);
        run_logic(cmd, &db_path).map(|_| ())
    };
    remove_work();
    result
}

// Windows can briefly hold a deleted file, so removal retries.
fn remove_work() {
    let work = std::path::Path::new(WORK);
    for _ in 0..50 {
        let _ = fs::remove_dir_all(work);
        // an error in the check counts as "still there"
        if !work.try_exists().unwrap_or(true) {
            return;
        }
        std::thread::sleep(std::time::Duration::from_millis(20));
    }
    fs::remove_dir_all(work).expect("cannot remove work_rs");
}

// returns false when the session should end
fn run_logic(cmd: Commands, dbname: &PathBuf) -> Result<bool, Box<dyn Error>> {
    match cmd {
        Commands::Add { description, tag, field, date } => {
            // a Python dict: a repeated key keeps its first place and takes the last value
            let mut fields_map: Vec<(String, String)> = Vec::new();
            for chunk in field.chunks(2) {
                match fields_map.iter_mut().find(|(k, _)| *k == chunk[0]) {
                    Some(e) => e.1 = chunk[1].clone(),
                    None => fields_map.push((chunk[0].clone(), chunk[1].clone())),
                }
            }
            let fields_text = format!(
                "{{{}}}",
                fields_map.iter().map(|(k, v)| format!("'{}': '{}'", k, v)).collect::<Vec<_>>().join(", ")
            );
            let date = date.unwrap_or_else(|| Timestamp::now().strftime("%Y-%m-%dT%H:%M:%S%.6f+00:00").to_string());

            let file = OpenOptions::new().append(true).create(true).open(dbname)?;
            let mut wtr = csv::WriterBuilder::new().has_headers(false).from_writer(file);
            wtr.write_record(&[description.unwrap_or_default(), tag.unwrap_or_default(), fields_text, date])?;
            wtr.flush()?;
            println!("Added record to simdb.csv");
        }
        Commands::Pa => {
            print_records(dbname)?;
        }
        Commands::Pl => {
            if !dbname.exists() {
                println!("Database empty or not found.");
            } else if let Some(last) = read_all(dbname)?.last() {
                print_record(last);
            } else {
                println!("No records found.");
            }
        }
        Commands::Pt { tag } => {
            match tag.filter(|t| !t.is_empty()) {
                None => println!("Error: -t (tag) is required for this command."),
                Some(_) if !dbname.exists() => println!("Database not found."),
                Some(t) => {
                    for r in read_all(dbname)? {
                        if r.get(1) == Some(&t) {
                            print_record(&r);
                        }
                    }
                }
            }
        }
        Commands::Remove { description } => {
            match description.filter(|d| !d.is_empty()) {
                None => println!("Error: -d (description) is required to identify the record to remove."),
                Some(_) if !dbname.exists() => println!("Database not found."),
                Some(description) => {
                    let records = read_all(dbname)?;
                    let filtered: Vec<Vec<String>> = records.into_iter()
                        .filter(|r| r.get(0).map_or(true, |d| d != &description))
                        .collect();

                    let file = File::create(dbname)?;
                    let mut wtr = csv::WriterBuilder::new().has_headers(false).from_writer(file);
                    for row in filtered {
                        wtr.write_record(&row)?;
                    }
                    wtr.flush()?;
                    println!("Removed records matching \"{}\"", description);
                }
            }
        }
        Commands::Exit => {
            println!("Exiting...");
            return Ok(false);
        }
    }
    Ok(true)
}

fn start_interactive(dbname: &PathBuf) -> Result<(), Box<dyn Error>> {
    println!("--- SimDB Interactive Mode (Type 'exit' to quit) ---");
    let stdin = io::stdin();

    loop {
        print!("\nsimdb> ");
        io::stdout().flush()?;

        let mut input = String::new();
        if stdin.read_line(&mut input)? == 0 {
            break; // end of input
        }
        let input = input.trim();
        if input.is_empty() { continue; }

        let mut args = shlex::split(input).unwrap_or_default();
        args.insert(0, "simdb".to_string());

        match Cli::try_parse_from(args) {
            Ok(cli) => {
                let cmd = cli.command.unwrap_or(Commands::Pa);
                match run_logic(cmd, dbname) {
                    Ok(true) => {}
                    Ok(false) => break,
                    Err(e) => println!("Error: {}", e),
                }
            }
            Err(e) => {
                // Catch -h or errors without exiting the loop
                println!("{}", e);
            }
        }
    }
    Ok(())
}

fn read_all(dbname: &PathBuf) -> Result<Vec<Vec<String>>, Box<dyn Error>> {
    if !dbname.exists() { return Ok(vec![]); }
    let mut rdr = csv::ReaderBuilder::new().has_headers(false).from_path(dbname)?;
    let mut records = Vec::new();
    for result in rdr.records() {
        let record = result?;
        records.push(record.iter().map(|s| s.to_string()).collect());
    }
    Ok(records)
}

fn print_record(record: &[String]) {
    if record.len() >= 4 {
        println!("\nDate: {}\nTag: {}\nDesc: {}\nFields: {}", record[3], record[1], record[0], record[2]);
    }
}

fn print_records(dbname: &PathBuf) -> Result<(), Box<dyn Error>> {
    if !dbname.exists() {
        println!("Database not found.");
        return Ok(());
    }
    let mut records: Vec<Vec<String>> = read_all(dbname)?.into_iter().filter(|r| r.len() >= 4).collect();
    if records.is_empty() {
        println!("No records to display.");
        return Ok(());
    }
    records.sort_by(|a, b| a[3].cmp(&b[3]));
    for r in records {
        print_record(&r);
    }
    Ok(())
}

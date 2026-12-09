// this is a cargo -Z script main_rs.rs [args] only script file
// run only from terminal
---
[dependencies]
clap = { version = "4.0", features = ["derive"] }
csv = "1.1"
chrono = "0.4"
shlex = "1.3"
---
use clap::{Parser, Subcommand};
use chrono::Utc;
use std::collections::HashMap;
use std::error::Error;
use std::fs::{OpenOptions, File};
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
    },
    /// Remove entry
    Remove {
        #[arg(short, long)]
        description: String,
    },
    /// Print latest
    Pl,
    /// Print by tag
    Pt {
        #[arg(short, long)]
        tag: String,
    },
    /// Print all (default)
    Pa,
    /// Close session
    Exit,
}

fn main() -> Result<(), Box<dyn Error>> {
    // This looks for the directory containing your .rs file at compile/run time
    let script_dir = env!("CARGO_MANIFEST_DIR");
    let db_path = PathBuf::from(script_dir).join("/rsc/simdb.csv");

    let cli = Cli::parse();

    if cli.interactive {
        start_interactive(&db_path)?;
    } else {
        let cmd = cli.command.unwrap_or(Commands::Pa);
        run_logic(cmd, &db_path)?;
    }

    Ok(())
}

fn run_logic(cmd: Commands, dbname: &PathBuf) -> Result<(), Box<dyn Error>> {
    match cmd {
        Commands::Add { description, tag, field } => {
            let mut fields_map = HashMap::new();
            for chunk in field.chunks(2) {
                fields_map.insert(chunk[0].clone(), chunk[1].clone());
            }
            let date = Utc::now().to_rfc3339();
            
            let file = OpenOptions::new().append(true).create(true).open(dbname)?;
            let mut wtr = csv::WriterBuilder::new().has_headers(false).from_writer(file);
            wtr.write_record(&[
                description.unwrap_or_default(),
                tag.unwrap_or_default(),
                format!("{:?}", fields_map),
                date,
            ])?;
            wtr.flush()?;
            println!("Added record to {:?}", dbname);
        }
        Commands::Pa => {
            print_records(dbname, None)?;
        }
        Commands::Pl => {
            let records = read_all(dbname)?;
            if let Some(last) = records.last() {
                print_record(last);
            } else {
                println!("No records found.");
            }
        }
        Commands::Pt { tag } => {
            print_records(dbname, Some(tag))?;
        }
        Commands::Remove { description } => {
            let records = read_all(dbname)?;
            let filtered: Vec<Vec<String>> = records.into_iter()
                .filter(|r| r.get(0).map_or(true, |d| d != &description))
                .collect();
            
            let file = File::create(dbname)?;
            let mut wtr = csv::WriterBuilder::new().has_headers(false).from_writer(file);
            for row in filtered {
                wtr.write_record(&row)?;
            }
            println!("Removed records matching \"{}\"", description);
        }
        Commands::Exit => {
            println!("Exiting...");
            std::process::exit(0);
        }
    }
    Ok(())
}

fn start_interactive(dbname: &PathBuf) -> Result<(), Box<dyn Error>> {
    println!("--- SimDB Interactive Mode (Type 'exit' to quit) ---");
    let stdin = io::stdin();

    loop {
        print!("\nsimdb> ");
        io::stdout().flush()?;

        let mut input = String::new();
        stdin.read_line(&mut input)?;
        let input = input.trim();
        if input.is_empty() { continue; }

        let mut args = shlex::split(input).unwrap_or_default();
        args.insert(0, "simdb".to_string());

        match Cli::try_parse_from(args) {
            Ok(cli) => {
                if let Some(cmd) = cli.command {
                    if let Err(e) = run_logic(cmd, dbname) {
                        println!("Error: {}", e);
                    }
                } else {
                    // Fallback to 'pa' if just enter/flags are pressed
                    run_logic(Commands::Pa, dbname)?;
                }
            }
            Err(e) => {
                // Catch -h or errors without exiting the loop
                println!("{}", e);
            }
        }
    }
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

fn print_records(dbname: &PathBuf, tag_filter: Option<String>) -> Result<(), Box<dyn Error>> {
    let mut records = read_all(dbname)?;
    if records.is_empty() {
        println!("No records found.");
        return Ok(());
    }
    records.sort_by(|a, b| a[3].cmp(&b[3]));
    for r in records {
        if let Some(ref t) = tag_filter {
            if r.get(1) == Some(t) { print_record(&r); }
        } else {
            print_record(&r);
        }
    }
    Ok(())
}
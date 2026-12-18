---
[dependencies]
---
// Rosetta Code: Table creation/Postal addresses - https://rosettacode.org/wiki/Table_creation/Postal_addresses
// Existing Rust version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Changed (D82): works in a fresh work_rs/ folder (removed at the end) instead of the broken /rsc/addresses.dat path, and retries removal (Windows can briefly hold a deleted file).
// Changed: the White House street is "The Oval Office, 1600 Pennsylvania Avenue NW", as on the Rosetta Code page and in main_py.
use std::fs::{self, File, OpenOptions};
use std::io::{Read, Seek, SeekFrom, Write};

const RECORD_LENGTH: u64 = 127;

// Windows can briefly hold a deleted file, so removal retries.
fn remove_work(work: &std::path::Path) {
    for _ in 0..50 {
        let _ = fs::remove_dir_all(work);
        if !work.exists() {
            return;
        }
        std::thread::sleep(std::time::Duration::from_millis(20));
    }
    panic!("cannot remove work_rs");
}

struct Address {
    id: u64,
    name: String,
    street: String,
    city: String,
    state: String,
    zip_code: String,
}

impl Address {
    fn new(id: u64, name: &str, street: &str, city: &str, state: &str, zip: &str) -> Self {
        Self {
            id,
            name: name.to_string(),
            street: street.to_string(),
            city: city.to_string(),
            state: state.to_string(),
            zip_code: zip.to_string(),
        }
    }

    fn to_fixed_length(s: &str, len: usize) -> String {
        format!("{:width$}", s, width = len)[..len].to_string()
    }

    fn write_record(&self, path: &str) -> std::io::Result<()> {
        let mut file = OpenOptions::new()
            .read(true)
            .write(true)
            .create(true)
            .open(path)?;

        let text = format!(
            "{}{}{}{}{}",
            Self::to_fixed_length(&self.name, 30),
            Self::to_fixed_length(&self.street, 50),
            Self::to_fixed_length(&self.city, 25),
            Self::to_fixed_length(&self.state, 2),
            Self::to_fixed_length(&self.zip_code, 10)
        );

        let seek_point = (self.id - 1) * RECORD_LENGTH;
        file.seek(SeekFrom::Start(seek_point))?;

        file.write_all(&self.id.to_be_bytes())?;
        file.write_all(&(text.len() as u16).to_be_bytes())?;
        file.write_all(text.as_bytes())?;
        Ok(())
    }

    fn read_record(path: &str, id: u64) -> std::io::Result<Self> {
        let mut file = File::open(path)?;
        let seek_point = (id - 1) * RECORD_LENGTH;
        file.seek(SeekFrom::Start(seek_point))?;

        let mut id_buf = [0u8; 8];
        file.read_exact(&mut id_buf)?;
        let id_read = u64::from_be_bytes(id_buf);

        if id != id_read {
            panic!("Database is corrupt");
        }

        let mut len_buf = [0u8; 2];
        file.read_exact(&mut len_buf)?;
        let text_len = u16::from_be_bytes(len_buf) as usize;

        let mut text_buf = vec![0u8; text_len];
        file.read_exact(&mut text_buf)?;
        let text = String::from_utf8_lossy(&text_buf);

        Ok(Address {
            id,
            name: text[0..30].trim().to_string(),
            street: text[30..80].trim().to_string(),
            city: text[80..105].trim().to_string(),
            state: text[105..107].to_string(),
            zip_code: text[107..].trim().to_string(),
        })
    }
}

fn main() -> std::io::Result<()> {
    let work = std::env::current_dir().expect("Failed to get CWD").join("work_rs");
    remove_work(&work);
    fs::create_dir_all(&work).expect("Failed to create work_rs");
    let path_buf = work.join("addresses.dat");
    let path = path_buf.to_str().expect("path");

    let addr1 = Address::new(
        1,
        "FSF Inc.",
        "51 Franklin Street",
        "Boston",
        "MA",
        "02110-1301",
    );
    let addr2 = Address::new(
        2,
        "The White House",
        "The Oval Office, 1600 Pennsylvania Avenue NW",
        "Washington",
        "DC",
        "20500",
    );

    addr1.write_record(path)?;
    addr2.write_record(path)?;

    for i in (1..=2).rev() {
        let a = Address::read_record(path, i)?;
        println!("Id       : {}\nName     : {}\nStreet   : {}\nCity     : {}\nState    : {}\nZip Code : {}\n", 
                 a.id, a.name, a.street, a.city, a.state, a.zip_code);
    }

    remove_work(&work);
    Ok(())
}

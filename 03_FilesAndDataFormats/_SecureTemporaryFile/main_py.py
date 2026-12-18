# Rosetta Code: Secure temporary file - https://rosettacode.org/wiki/Secure_temporary_file
# Existing Python version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
# Changed: prints no temporary path (it differs between machines), so the output is three fixed lines (booleans in lower case); the named file is also written and read back.
import tempfile
import os

# 1. Invisible File (unnamed: created, opened and never listed by name)
invisible = tempfile.TemporaryFile()

# 2. Named File
visible = tempfile.NamedTemporaryFile(delete=False)
vis_path = visible.name
print(f"Temporary file created exclusively - Exists: {str(os.path.exists(vis_path)).lower()}")

visible.write(b"Hello, temporary file")
visible.flush()
visible.seek(0)
print(f"Wrote and read back: {visible.read().decode()}")

visible.close()
invisible.close()
os.remove(vis_path)

print(f"Cleanup Check - Exists: {str(os.path.exists(vis_path)).lower()}")

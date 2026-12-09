import tempfile
import os

# 1. Invisible File
invisible = tempfile.TemporaryFile()
# In Python on Windows, .name actually contains the path
inv_path = invisible.name
print(f"<fdopen> - Exists: {os.path.exists(inv_path)}")

# 2. Named File
visible = tempfile.NamedTemporaryFile(delete=False)
vis_path = visible.name
print(f"{vis_path} - Exists: {os.path.exists(vis_path)}")

visible.close()
invisible.close()

print(f"Cleanup Check - Visible exists: {os.path.exists(vis_path)}")
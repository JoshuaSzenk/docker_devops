import os
import platform
from datetime import datetime
app_name = os.getenv("APP_NAME", "container-info")
print(f"=== {app_name} ===")
print(f"Timestamp : {datetime.utcnow().isoformat()}Z")
print(f"System    : {platform.system()} ({platform.release()})")
print(f"Python    : {platform.python_version()}")
print("Status    : Running cleanly inside Docker!")

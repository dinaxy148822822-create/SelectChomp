from pathlib import Path
import sys
p=Path(sys.argv[1]);lines=p.read_text(errors='replace').splitlines() if p.exists() else ['Build log unavailable']
for line in lines[-120:]:
 if any(s in line.lower() for s in ['error:','fatal','no such file','assertionerror']):
  line=line.replace('%','%25').replace('\r','%0D').replace('\n','%0A');print('::error::'+line[:1600])

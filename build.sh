#!/bin/bash
# Pose APP_VERSION, recalcule le hash CSP du script inline, vérifie la syntaxe.
set -e
cd /home/claude/qg
python3 - <<'PY'
import re,hashlib,base64,time
p='index.html'; s=open(p).read()
s=re.sub(r'const APP_VERSION = "\d+";','const APP_VERSION = "%s";'%time.strftime('%Y%m%d%H%M%S'),s,count=1)
m=re.search(r'<script>(.*?)</script>',s,re.S); body=m.group(1)
h=base64.b64encode(hashlib.sha256(body.encode()).digest()).decode()
s=re.sub(r"'sha256-[A-Za-z0-9+/=]+'","'sha256-%s'"%h,s,count=1)
open(p,'w').write(s); open('/tmp/qg_inline.js','w').write(body)
print(re.search(r'APP_VERSION = "(\d+)"',s).group(1), h)
PY
node --check /tmp/qg_inline.js && echo syntax-ok

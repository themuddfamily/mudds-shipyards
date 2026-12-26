"""Run from the root of the archive/records checkout with Python 3 and zstd."""
import argparse, hashlib, json, os, shutil, subprocess, tarfile
from pathlib import Path
os.umask(0o077)
parser=argparse.ArgumentParser(description=__doc__)
parser.add_argument('destination',type=Path,help='new output directory')
parser.add_argument('--prefix',default='',help='restore a specific work directory')
args=parser.parse_args()
out=args.destination.resolve()
out.mkdir(parents=True,exist_ok=False)
subprocess.run(['sha256sum','-c','CHECKSUMS'],check=True)
for record in Path('migration/SHA256SUMS').read_text().splitlines():
    expected,name=record.split()
    dest=out/name
    with dest.open('xb') as f:
        for part in sorted(Path('migration').glob(name+'.part-*')):
            with part.open('rb') as piece:shutil.copyfileobj(piece,f)
    with dest.open('rb') as f:
        if hashlib.file_digest(f,'sha256').hexdigest()!=expected:raise ValueError(name)
subprocess.run(['git','clone','--mirror',str(out/'shipyards-history.bundle'),str(out/'history.git')],check=True)
heads={r.split()[0]:r.split()[1:] for r in Path('bundle-heads.tsv').read_text().splitlines()}
ids=set(v for vs in heads.values() for v in vs)
check=subprocess.run(['git','-C',str(out/'history.git'),'cat-file','--batch-check'],input=''.join(v+'\n' for v in ids),text=True,capture_output=True,check=True)
if ' missing' in check.stdout:raise ValueError('incomplete history')
records=subprocess.check_output(['zstd','-dc','index.jsonl.zst']).splitlines()
byhash={}
for row in records:
    a,i,n,size,h,mode=json.loads(row)
    if not (a or n).startswith(args.prefix):continue
    dest=out/('inside' if a else 'loose')
    if a:dest=dest/a/str(i)
    dest=dest/n
    if not dest.resolve().is_relative_to(out/('inside' if a else 'loose')):raise ValueError(n)
    if h in heads:
        dest=dest.with_name(dest.name+'.refs.txt')
        dest.parent.mkdir(parents=True,exist_ok=True)
        dest.write_text('\n'.join(heads[h])+'\n')
    else:byhash.setdefault(h,[]).append((dest,size,mode))
with subprocess.Popen(['cat',*sorted(Path('.').glob('evidence.tar.zst.part-*'))],stdout=subprocess.PIPE) as pieces, subprocess.Popen(['zstd','-dc'],stdin=pieces.stdout,stdout=subprocess.PIPE) as pipe:
    with tarfile.open(fileobj=pipe.stdout,mode='r|') as t:
        for m in t:
            h=Path(m.name).name
            data=t.extractfile(m).read()
            if hashlib.sha256(data).hexdigest()!=h:raise ValueError(h)
            for dest,size,mode in byhash.pop(h,[]):
                if size!=len(data):raise ValueError(str(dest))
                dest.parent.mkdir(parents=True,exist_ok=True)
                dest.write_bytes(data)
                dest.chmod(0o700 if mode&0o111 else 0o600)
    while pipe.stdout.read(1048576):pass
    if pipe.wait() or byhash:raise ValueError('incomplete evidence')
print('Recovery verified in',out)

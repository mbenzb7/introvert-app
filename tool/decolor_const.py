import re,sys,glob
def match(s,i):
    o=s[i]; c={'(' :')','[':']','{':'}'}[o]; d=0; j=i; q=None
    while j<len(s):
        ch=s[j]
        if q:
            if ch=='\\': j+=1
            elif ch==q: q=None
        elif ch in '\'"': q=ch
        elif ch==o: d+=1
        elif ch==c:
            d-=1
            if d==0: return j
        j+=1
    return -1
tot=0
for f in glob.glob('lib/**/*.dart',recursive=True):
    if '/theme/' in f or 'firebase_options' in f: continue
    s=open(f,encoding='utf-8').read(); out=s; changed=0
    while True:
        found=False
        for m in re.finditer(r'\bconst\s+',out):
            k=m.end()
            # skip declarations handled separately
            rest=out[k:]
            mm=re.match(r'[A-Za-z_][\w.]*(<[^()\[\]{};]*>)?\s*([(\[{])',rest)
            if mm:
                open_i=k+mm.end()-1
            elif rest[0] in '[{':
                open_i=k
            elif rest[0]=='<':
                gt=rest.find('>'); 
                if gt<0 or rest[gt+1] not in '[{': continue
                open_i=k+gt+1
            else:
                # declaration: const [Type] name = expr;
                end=out.find(';',k)
                seg=out[k:end]
                if 'AppColors.' in seg or 'AppTextStyles.' in seg:
                    pre=out[:m.start()]
                    out=pre+('final ' if not pre.rstrip().endswith('static') else 'final ')+out[k:]
                    changed+=1; found=True; break
                continue
            e=match(out,open_i)
            if e<0: continue
            seg=out[k:e+1]
            if 'AppColors.' in seg or 'AppTextStyles.' in seg:
                out=out[:m.start()]+out[k:]; changed+=1; found=True; break
        if not found: break
    if changed:
        open(f,'w',encoding='utf-8').write(out); print(f,changed); tot+=changed
print('total',tot)

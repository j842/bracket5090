#!/usr/bin/env python3
"""Validate exported STLs: parse ASCII STL, report bounding box + facet count,
and assert each part fits the Bambu Lab A1 Mini 180x180x180 mm build volume."""
import glob, os, struct, sys

BED = 180.0  # A1 Mini build volume per axis (mm)

def read_ascii(path):
    xs=ys=zs=None
    mnx=mny=mnz=float("inf"); mxx=mxy=mxz=float("-inf"); facets=0
    with open(path,"r",errors="ignore") as f:
        for line in f:
            line=line.strip()
            if line.startswith("facet normal"): facets+=1
            elif line.startswith("vertex"):
                _,x,y,z=line.split()
                x,y,z=float(x),float(y),float(z)
                mnx=min(mnx,x); mny=min(mny,y); mnz=min(mnz,z)
                mxx=max(mxx,x); mxy=max(mxy,y); mxz=max(mxz,z)
    return facets,(mxx-mnx,mxy-mny,mxz-mnz)

def read_binary(path):
    with open(path,"rb") as f:
        f.read(80); (n,)=struct.unpack("<I",f.read(4))
        mn=[float("inf")]*3; mx=[float("-inf")]*3
        for _ in range(n):
            f.read(12)
            for _v in range(3):
                x,y,z=struct.unpack("<3f",f.read(12))
                for i,c in enumerate((x,y,z)):
                    mn[i]=min(mn[i],c); mx[i]=max(mx[i],c)
            f.read(2)
    return n,(mx[0]-mn[0],mx[1]-mn[1],mx[2]-mn[2])

def dims(path):
    with open(path,"rb") as f: head=f.read(6)
    if head[:5]==b"solid":
        # could still be binary with 'solid' header; try ascii, fallback binary
        try:
            fac,d=read_ascii(path)
            if fac>0: return fac,d
        except Exception: pass
    return read_binary(path)

ok=True
for p in sorted(glob.glob(os.path.join(os.path.dirname(__file__),"..","stl","*.stl"))):
    fac,(dx,dy,dz)=dims(p)
    fits = dx<=BED and dy<=BED and dz<=BED
    ok = ok and fits and fac>0
    print(f"{os.path.basename(p):16s} facets={fac:5d}  bbox={dx:6.1f} x {dy:6.1f} x {dz:6.1f} mm  {'FIT' if fits else 'TOO BIG'}")

print("\nRESULT:", "PASS - all parts printable on A1 Mini" if ok else "FAIL")
sys.exit(0 if ok else 1)

#!/usr/bin/env python3
"""Trace an X in a gate-level simulation back to its sources.

    xtrace.py NETLIST.v DUMP.vcd NET TIME_NS [NET@TIME_NS ...]

From (NET, TIME) walk back through the gate inputs that are X at that time; at a
flip-flop whose Q is X, continue from its D input one clock period (10 ns) earlier.
Prints every (time, net, value, driving cell) on the X path and the root sources
(flops that have been X since the start of the simulation, or undriven nets).
Extra NET@TIME arguments print the driving cell and its input values.
"""
import re,sys,bisect
net_v, vcd, start, T0 = sys.argv[1], sys.argv[2], sys.argv[3], int(float(sys.argv[4])*1000)
txt=open(net_v).read(); drv={}
OUTP=("Z","ZN","Q","QN","S","CO")
for st in txt.split(";\n"):
    m=re.match(r"\s*([A-Z]\w*_X\d+)\s+(\\\S+|\w+)\s*\((.*)\)\s*$", st, re.S)
    if not m: continue
    cell,inst,body=m.groups()
    conns=[(p,n.strip()) for p,n in re.findall(r"\.(\w+)\(\s*(\\\S+|[\w\[\]]+)\s*\)", body)]
    outp=OUTP if cell.startswith(("FA_","HA_")) else ("Z","ZN","Q","QN")
    for p,n in conns:
        if p in outp: drv[n]=(cell,inst,p,[c for c in conns if c[0] not in outp])
f=open(vcd); ids={}; depth=0
for l in f:
    if l.startswith("$scope"): depth+=1
    elif l.startswith("$upscope"): depth-=1
    elif l.startswith("$var") and depth==1:
        p=l.split(); ids.setdefault(p[3],[]).append(" ".join(p[4:-1]))
    elif l.startswith("$enddefinitions"): break
hist={}; t=0
for l in f:
    if l[0]=="#": t=int(l[1:]); continue
    if l[0] in "bB": v,i=l[1:].split()
    else: v,i=l[0],l[1:].strip()
    for n in ids.get(i,[]): hist.setdefault(n,([],[])); hist[n][0].append(t); hist[n][1].append(v)
def V(n,t):
    h=hist.get(n)
    if not h: return "?"
    k=bisect.bisect_right(h[0],t)-1
    return h[1][k] if k>=0 else "x"
isx=lambda v: "x" in v.lower() or v=="?"
seen=set(); stack=[(start,T0)]; roots={}
while stack:
    n,t=stack.pop()
    if (n,t) in seen: continue
    seen.add((n,t))
    if n not in drv: roots[("PORT",n)]=t; continue
    cell,inst,op,ins=drv[n]
    if cell.startswith(("DFF","SDFF")):
        d=[x for p,x in ins if p=="D"][0]
        if t<=15000: roots[(cell,inst)]=t; continue
        stack.append((d,t-10000)); continue
    for p,i in ins:
        if isx(V(i,t)): stack.append((i,t))
print("visited",len(seen))
for n,t in sorted(seen,key=lambda x:-x[1]): print("  ",t/1000,n,V(n,t),drv.get(n,("-",))[0])
for k,t in sorted(roots.items(), key=lambda x:x[1])[:40]: print(t/1000,k)
for q in sys.argv[5:]:
    n,t=q.split("@"); t=int(float(t)*1000)
    cell,inst,op,ins=drv[n]
    print(q, cell, inst, V(n,t), [(p,i,V(i,t),hist.get(i,([],[]))[0][-3:]) for p,i in ins])

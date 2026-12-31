# python build.py : applies every patch to the four nights' own scripts and writes build/<night>/ (nothing is written if one doesn't fit)
import os,sys,shutil
sys.stdout.reconfigure(encoding="utf8")
os.chdir(os.path.dirname(os.path.abspath(__file__)))
import patches_server, patches_client, patches_lobby
N={"N1":"N1_v514","N2":"N2_v416","N3":"N3_v286","N4":"N4_v295","Lobby":"Lobby_v696"}
NIGHT=patches_server.P+[p for p in patches_lobby.L if p[0].endswith(("MonetizationService","PrankJumpscare"))]
NEW={"ReplicatedStorage.GlamrockReviveConfig":"ModuleScript","ServerStorage.KnockoutKit":"ModuleScript","ServerScriptService.ReviveBank":"ModuleScript",
 "StarterPlayer.StarterPlayerScripts.GlamrockPlayerClient":"LocalScript"}
bad=0
for n,d in N.items():
    out={}
    for name,pairs,opt in (patches_lobby.L if n=="Lobby" else NIGHT):
        f=f"../places/dump/{d}/{name}.luau"
        s=open(f,encoding="utf8",newline="").read() if os.path.exists(f) else None
        if s is None and opt: continue
        if s is None: bad+=1; print(n,name,"missing"); continue
        crlf="\r\n" in s; s=s.replace("\r\n","\n")
        fits=True
        for a,b in pairs:
            a=a.replace("\r\n","\n")
            c=s.count(a)
            if c!=1:
                fits=False
                if not opt: bad+=1; print(n,name,"fits",c,"times:",a[:90].replace("\n","\\n"))
                break
            s=s.replace(a,b)
        if opt and not fits: continue
        out[name]=s
    os.makedirs("../build/"+n,exist_ok=True)
    for k,v in out.items(): open(f"../build/{n}/{k}.luau","w",encoding="utf8",newline="\n").write(v)
    for k in ({} if n=="Lobby" else NEW): shutil.copy(k.split(".")[-1]+".luau",f"../build/{n}/{k}.luau")
    print(n,len(out),"patched")
print("FAILED" if bad else "ALL FIT")

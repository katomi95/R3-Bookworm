#!/usr/bin/env python3
import subprocess, pathlib, sys, os, shutil
P=pathlib.Path
iso=P(sys.argv[1]).resolve()
mode=sys.argv[2]
assert mode in ('live','ssd','usb')
mem=int(sys.argv[3]) if len(sys.argv)>3 else 1280
assert iso.is_file()
disk=P("test.raw")
if not disk.exists():
    with disk.open("xb") as f: f.truncate(8*1024**3)
assert disk.is_file() and not disk.is_symlink() and disk.stat().st_size==8*1024**3
peer=P("peer.py").resolve()
shutil.copyfile(P(__file__).with_name("peer.py"),peer)
cpu="pentium3,family=6,model=13,stepping=8,+sse2,+clflush,-pae,-pse36,-pni,-ssse3,-sse4.1,-sse4.2,-avx,-nx,-lm"
cmd=["qemu-system-i386","-machine","pc,accel=tcg","-cpu",cpu,"-smp","1","-m",str(mem),"-vga","std","-display","none","-serial","file:"+mode+".serial","-qmp","unix:ctrl,server=on,wait=off","-monitor","none","-no-reboot","-rtc","base=utc","-drive","file=test.raw,index=0,if=ide,format=raw","-netdev","user,id=local,restrict=on,guestfwd=tcp:10.0.2.100:22-cmd:python3 "+str(peer),"-device","e1000,romfile=,netdev=local"]
if os.getenv("BIOSDIR"):cmd+=["-L",os.environ["BIOSDIR"]]
if mode=="live":cmd+=["-drive",f"file={iso},index=2,if=ide,media=cdrom,readonly=on,format=raw","-boot","d"]
if mode=="ssd":
    cmd+=["-boot","c"]
    if os.getenv('R3_RADIO_TEST')=="1":
        assert P("radio.iso").is_file() and not P("radio.iso").is_symlink()
        cmd+=["-drive","file=radio.iso,index=2,if=ide,media=cdrom,readonly=on,format=raw"]
if mode=="usb" and os.getenv("R3_USB_COPY")=="1":
    usb=P("live-copy.raw")
    with iso.open("rb") as inp, usb.open("xb") as out:
        shutil.copyfileobj(inp,out)
        out.truncate(4*1024**3)
    cmd+=["-device","usb-ehci,id=ehci","-drive","file=live-copy.raw,if=none,id=stick,format=raw","-device","usb-storage,bus=ehci.0,drive=stick,bootindex=1"]
elif mode=="usb":cmd+=["-device","usb-ehci,id=ehci","-drive",f"file={iso},if=none,id=stick,readonly=on,format=raw","-device","usb-storage,bus=ehci.0,drive=stick,bootindex=1"]
print(" ".join(cmd),flush=True)
sys.exit(subprocess.call(cmd))

#!/usr/bin/env python3
# In-memory SSH test echo, connected only to QEMU guestfwd stdin/stdout.
import paramiko, socket, threading, time, os
from pathlib import Path
class Peer(paramiko.ServerInterface):
    def __init__(self): self.ready=threading.Event()
    def check_auth_none(self,user):
        return paramiko.AUTH_SUCCESSFUL if user=="test" else paramiko.AUTH_FAILED
    def check_channel_request(self,kind,chanid):
        return paramiko.OPEN_SUCCEEDED if kind=="session" else paramiko.OPEN_FAILED_ADMINISTRATIVELY_PROHIBITED
    def check_channel_pty_request(self,*args): return True
    def check_channel_shell_request(self,channel):
        self.ready.set()
        return True
class Wire:
    _closed=False
    def send(self,data): return os.write(1,data)
    def recv(self,n): return os.read(0,n)
    def close(self): self._closed=True
    def settimeout(self,t): pass
    def getpeername(self): return ("10.0.2.15",0)
with open("ssh-peer.log","a",encoding="utf-8") as f:
    try:
        peer=Peer()
        t=paramiko.Transport(Wire())
        t.add_server_key(paramiko.RSAKey.generate(2048))
        t.start_server(server=peer)
        c=t.accept(20)
        if not c or not peer.ready.wait(15): raise RuntimeError("SSH timed out")
        c.sendall(b"SSH connected. Type Japanese and press Enter > ")
        text=b""
        while len(text)<512:
            data=c.recv(1)
            if data in (b"",b"\r",b"\n"):break
            text+=data
        print("Received UTF-8",text.hex(),text.decode("utf-8","replace"),file=f,flush=True)
        c.sendall(b"\r\nRemote received ["+text+b"]\r\n")
        c.send_exit_status(0)
        time.sleep(.3)
        c.close()
        t.close()
    except Exception as e:
        print(repr(e),file=f)
        raise

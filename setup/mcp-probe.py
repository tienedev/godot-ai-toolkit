"""Start the godot MCP server the way Claude Code would (from .mcp.json) and
check that it answers tools/list with run_project. Exit 0 ok, 1 failure.
Usage (game repo root): python toolkit/setup/mcp-probe.py"""
import json, os, queue, subprocess, sys, threading

cfg = json.load(open(".mcp.json"))["mcpServers"]["godot"]
env = dict(os.environ, **cfg.get("env", {}))
proc = subprocess.Popen([cfg["command"], *cfg["args"]], stdin=subprocess.PIPE,
                        stdout=subprocess.PIPE, stderr=subprocess.DEVNULL, env=env, text=True)
lines = queue.Queue()
threading.Thread(target=lambda: [lines.put(l) for l in proc.stdout], daemon=True).start()

def send(msg):
    proc.stdin.write(json.dumps(msg) + "\n"); proc.stdin.flush()

def wait_for(msg_id, timeout=180):
    while True:
        try: line = lines.get(timeout=timeout)
        except queue.Empty: return None
        try: m = json.loads(line)
        except ValueError: continue
        if m.get("id") == msg_id: return m

send({"jsonrpc": "2.0", "id": 1, "method": "initialize", "params": {
    "protocolVersion": "2025-06-18", "capabilities": {}, "clientInfo": {"name": "probe", "version": "1"}}})
ok = wait_for(1) is not None
if ok:
    send({"jsonrpc": "2.0", "method": "notifications/initialized"})
    send({"jsonrpc": "2.0", "id": 2, "method": "tools/list"})
    r = wait_for(2, 60)
    names = [t["name"] for t in (r or {}).get("result", {}).get("tools", [])]
    print("tools:", ", ".join(names) or "none")
    ok = "run_project" in names
proc.kill()
print("mcp: ok" if ok else "mcp: FAILED")
sys.exit(0 if ok else 1)

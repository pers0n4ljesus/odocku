#!/usr/bin/env python3
"""Tiny CLI for the OpenPencil MCP server (the running OpenPencil app).

Reads the port + token from OpenPencil's own runtime file, so no secret lives in
this repo. OpenPencil must be running with the design open.

  tools/openpencil.py list                          # tool names
  tools/openpencil.py <tool> '<json args>' [out.png] # call a tool; images saved to out.png
  tools/openpencil.py headers                       # print auth header JSON (used by .mcp.json)
"""
import base64, json, os, sys, urllib.request, urllib.error

CFG = os.path.expanduser("~/Library/Application Support/OpenPencil/mcp.json")


def cfg():
    try:
        return json.load(open(CFG))
    except FileNotFoundError:
        sys.exit("OpenPencil is not running (no mcp.json). Open 'odocku UI.fig' in OpenPencil first.")


def post(c, body, sid=None):
    h = {"Content-Type": "application/json", "Accept": "application/json, text/event-stream",
         "Authorization": "Bearer " + c["authToken"]}
    if sid:
        h["Mcp-Session-Id"] = sid
    req = urllib.request.Request(f"http://127.0.0.1:{c['httpPort']}/mcp", json.dumps(body).encode(), h)
    r = urllib.request.urlopen(req, timeout=120)
    raw, s = r.read().decode(), r.headers.get("Mcp-Session-Id")
    if "data:" in raw[:40]:
        raw = "\n".join(l[5:].strip() for l in raw.splitlines() if l.startswith("data:"))
    return (json.loads(raw) if raw.strip() else None), s


def session(c):
    _, s = post(c, {"jsonrpc": "2.0", "id": 0, "method": "initialize", "params": {
        "protocolVersion": "2025-03-26", "capabilities": {}, "clientInfo": {"name": "odocku-cli", "version": "1"}}})
    post(c, {"jsonrpc": "2.0", "method": "notifications/initialized"}, s)
    return s


def close(c, sid):
    """Release the server-side session; OpenPencil caps concurrent sessions."""
    if not sid:
        return
    req = urllib.request.Request(f"http://127.0.0.1:{c['httpPort']}/mcp", method="DELETE", headers={
        "Authorization": "Bearer " + c["authToken"], "Mcp-Session-Id": sid})
    try:
        urllib.request.urlopen(req, timeout=10)
    except Exception:
        pass


def main():
    if len(sys.argv) < 2:
        sys.exit(__doc__)
    c = cfg()
    if sys.argv[1] == "headers":
        print(json.dumps({"Authorization": "Bearer " + c["authToken"]}))
        return
    try:
        s = session(c)
    except urllib.error.HTTPError as e:
        sys.exit(f"OpenPencil MCP refused: {e.code} {e.read()[:200]!r}")
    try:
        run(c, s)
    finally:
        close(c, s)


def run(c, s):
    if sys.argv[1] == "list":
        r, _ = post(c, {"jsonrpc": "2.0", "id": 1, "method": "tools/list"}, s)
        for t in r["result"]["tools"]:
            print(t["name"])
        return
    args = json.loads(sys.argv[2]) if len(sys.argv) > 2 else {}
    r, _ = post(c, {"jsonrpc": "2.0", "id": 2, "method": "tools/call",
                    "params": {"name": sys.argv[1], "arguments": args}}, s)
    if "error" in r:
        sys.exit(str(r["error"]))
    for item in r["result"]["content"]:
        if item["type"] == "text":
            print(item["text"])
        elif item["type"] == "image":
            out = sys.argv[3] if len(sys.argv) > 3 else "openpencil-export.png"
            open(out, "wb").write(base64.b64decode(item["data"]))
            print("image ->", out)


if __name__ == "__main__":
    main()

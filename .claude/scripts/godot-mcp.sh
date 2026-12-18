#!/bin/bash
# godot-mcp.sh — starts the Godot MCP server (Coding-Solo/godot-mcp) with the
# Godot binary godot-bin.sh finds. Referenced by .mcp.json. The version is
# pinned: bump it here after reading the server's changelog.
GODOT_MCP_VERSION="0.1.1"
here=$(cd "$(dirname "$0")" && pwd)
bin=$(bash "$here/godot-bin.sh") || { echo "godot-mcp: Godot not found, set GODOT=/path/to/godot" >&2; exit 1; }
export GODOT_PATH="$bin"
exec npx -y "@coding-solo/godot-mcp@$GODOT_MCP_VERSION"

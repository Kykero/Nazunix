dir=$1
file="$dir/mcp.json"
umask 077
mkdir -p -- "$dir"
tmp=$(mktemp "$dir/.runpod-mcp.XXXXXXXX")
trap 'rm -f -- "$tmp"' EXIT

# Fail without replacing an unreadable or malformed existing config.
input=/dev/null
if [[ -e "$file" ]]; then input=$file; fi
jq -se '
  (if length == 0 then {} elif length == 1 then .[0] else error("expected one MCP config") end)
  | if type != "object" then error("expected an MCP config object") else . end
  | .mcpServers.runpod = {type: "http", url: "https://mcp.runpod.io/"}
' "$input" > "$tmp"

if [[ ! -f "$file" ]] || ! cmp -s -- "$file" "$tmp"; then
  mv -fT -- "$tmp" "$file"
fi

#!/bin/bash
# pack.sh out.rbxmx file1 file2 ... : every .lua becomes a ModuleScript in one Model
out=$1; shift; r=0
{ echo '<roblox version="4"><Item class="Model" referent="M"><Properties><string name="Name">pkg</string></Properties>'
for f in "$@"; do r=$((r+1)); n=$(basename "$f" .lua)
echo "<Item class=\"ModuleScript\" referent=\"R$r\"><Properties><string name=\"Name\">$n</string><ProtectedString name=\"Source\"><![CDATA[$(sed 's/]]>/]] >/g' "$f")
]]></ProtectedString></Properties></Item>"; done
echo '</Item></roblox>'; } > "$out"

#!/bin/bash
# pack.sh out.rbxmx : a Model holding Model "u250_kit" (every .lua here as a ModuleScript) and Folder "meshes" (art/knockout_items/out)
here=$(cd "$(dirname "$0")" && pwd); out=$1; r=0
item() { r=$((r+1)); echo "<Item class=\"ModuleScript\" referent=\"R$r\"><Properties><string name=\"Name\">$(basename "$1" .lua)</string><ProtectedString name=\"Source\"><![CDATA[$(sed 's/]]>/]] >/g' "$1")
]]></ProtectedString></Properties></Item>"; }
{ echo "<roblox version=\"4\"><Item class=\"Model\" referent=\"P\"><Properties><string name=\"Name\">u250</string></Properties>"
echo '<Item class="Model" referent="K"><Properties><string name="Name">u250_kit</string></Properties>'
for f in "$here"/*.lua; do item "$f"; done
echo '</Item><Item class="Folder" referent="M"><Properties><string name="Name">meshes</string></Properties>'
for f in "$here"/../../../art/knockout_items/out/*.lua; do item "$f"; done
echo '</Item></Item></roblox>'; } > "$out"

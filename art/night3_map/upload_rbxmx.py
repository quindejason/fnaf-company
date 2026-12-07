"""Upload an .rbxmx as a group-owned Model (Open Cloud, content type model/x-rbxm). Usage: python upload_rbxmx.py file name"""
import os, sys, importlib.util, inspect
from pathlib import Path
p = os.path.expanduser("~/.claude/skills/roblox-3d-model/scripts/upload_asset.py")
spec = importlib.util.spec_from_file_location("ua", p); ua = importlib.util.module_from_spec(spec); spec.loader.exec_module(ua)
ua.CONTENT_TYPES[".rbxmx"] = "model/x-rbxm"
exec(inspect.getsource(ua.upload).replace('if asset_type == "Model" and suffix not in (".glb", ".gltf", ".fbx"):', 'if False:'), ua.__dict__)
op = ua.upload(Path(sys.argv[1]), sys.argv[2], "Model", "FNAF Company Night 3 prop placements", os.environ["ROBLOX_API_KEY"], {"groupId": "607989950"}, None)
r = ua.poll(op, os.environ["ROBLOX_API_KEY"])
print("ASSET", r.get("assetId"), r.get("moderationResult"))

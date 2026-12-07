# Night 3 BASE props (the ones the first import kept, own work, not structure), instanced like export_inst.py.
# Run headless: blender -b map_props_tmp.blend --python export_base.py
import os
W_ = os.path.dirname(__import__("bpy").data.filepath)
_src = open(os.path.join(W_, "export_inst.py")).read()
_src = _src.replace("'OUT = os.path.join(W, \"out_inst2\")'", "'OUT = os.path.join(W, \"out_base\")'")
_hook = "exec(head)                                   # keep[], mat_info, to_rbx, S, FLOOR_Z, OUT ..."
assert _hook in _src
_src = _src.replace(_hook, _hook + '''
keep = [o for o in objs if flagged(o) is None and o.users_collection[0].name != 'Chain Link Fence Panel'
        and not (o.users_collection[0].name in STRUCT_COLS or o.users_collection[0].name.startswith("Struct"))]
print("BASE keep", len(keep))''')
_src = _src.replace('nm = f"U{len(templates)}"', 'nm = f"B{len(templates)}"')
_src = _src.replace('fn = f"N3U_{bi // BATCH:02d}.glb"', 'fn = f"N3B_{bi // BATCH:02d}.glb"')
_src = _src.replace('"N3_IBUDGET", "800000"', '"N3_IBUDGET", "500000"')
_src = _src.replace("export_image_format='JPEG'", "export_image_format='AUTO'")
assert "out_base" in _src and "N3B_" in _src
exec(compile(_src, "export_inst_base", "exec"))

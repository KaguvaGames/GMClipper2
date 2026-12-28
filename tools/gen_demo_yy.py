"""Writes the demo's .yy files and GMClipper2.yyp by hand (never gm-cli resourcetool): python tools/gen_demo_yy.py"""
import os, sys

ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..')
G = os.path.join(ROOT, 'source', 'GMClipper2_gml')
sys.path.insert(0, os.path.join(ROOT, 'tools'))
from demo_templates import *

# event file -> (number, type)
EV = {"Create_0": (0, 0), "Step_0": (0, 3), "Draw_0": (0, 8), "Draw_64": (64, 8), "Draw_75": (75, 8), "CleanUp_0": (0, 12)}
d = os.path.join(G, 'objects', 'obj_cl_app')
write(os.path.join(d, 'obj_cl_app.yy'), object_yy('obj_cl_app', [EV[f[:-4]] for f in sorted(os.listdir(d)) if f.endswith('.gml')], None))
SCRIPTS = ["scr_cl_demo", "scr_cl_pages", "scr_cl_night", "scr_cl_tests"]
for s in SCRIPTS:
    write(os.path.join(G, 'scripts', s, s + '.yy'), script_yy(s))
write(os.path.join(G, 'rooms', 'rm_cl_demo', 'rm_cl_demo.yy'), room_yy('rm_cl_demo', ['obj_cl_app']))

res = [("ExtensionCore", "extensions/ExtensionCore/ExtensionCore.yy"), ("GMClipper2", "extensions/GMClipper2/GMClipper2.yy")]
res += [(s, f"scripts/{s}/{s}.yy") for s in ["ExtensionCore_api", "ExtensionCore_exports", "GMClipper2_API", "GMClipper2_Tools"] + SCRIPTS]
res += [("obj_cl_app", "objects/obj_cl_app/obj_cl_app.yy"), ("rm_cl_demo", "rooms/rm_cl_demo/rm_cl_demo.yy")]
res += [(f, f"fonts/{f}/{f}.yy") for f in ["fnt_cl", "fnt_cl_mono"]]  # tools/make_fonts.py
res += [(s, f"shaders/{s}/{s}.yy") for s in ("shd_cl_night", "shd_cl_glow")] # their files are written by hand
write(os.path.join(G, 'GMClipper2.yyp'), project_yy('GMClipper2', res, ['rm_cl_demo']))
print('ok', len(res), 'resources')

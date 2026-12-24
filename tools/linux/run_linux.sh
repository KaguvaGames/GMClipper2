#!/bin/bash
# Compiles the demo for Linux on the Windows PC (no Linux GameMaker needed) and runs its autotest in the Ubuntu machine's
# desktop with its `lxrun` helper. Build libGMClipper2.so first (cl_build.sh) and copy it into extensions/GMClipper2.
#     bash tools/linux/run_linux.sh [output folder]
cd "$(dirname "$0")/../.." || exit 1
OUT="${1:-_work/linux}"; rm -rf "$OUT"; mkdir -p "$OUT"; W='C:\gmx\gmclipper2\lin'
ssh windowspc "(if exist $W rmdir /s /q $W) & mkdir $W\\src $W\\tools" >/dev/null 2>&1
tar cf - -C source --exclude=out --exclude=third_party --exclude=src --exclude=code_gen --exclude='*.zip' --exclude='*.dll' --exclude='*.dylib' GMClipper2_gml \
  | ssh windowspc "cd /d $W\\src && tar xmf -" 2>/dev/null
# the runtime's Linux runner, from this machine's runtime when the PC's has no Linux module
LR=$(ls /c/ProgramData/GameMakerStudio2/Cache/runtimes/runtime-2024.14.4.268/linux/runner.zip 2>/dev/null)
[ -n "$LR" ] && scp -q "$LR" "windowspc:C:/gmx/gmclipper2/linux_runner.zip" 2>/dev/null
scp -q tools/linux/compile_on_pc.sh "windowspc:C:/gmx/gmclipper2/lin/tools/" 2>/dev/null
ssh windowspc '"C:\Program Files\Git\bin\bash.exe" /c/gmx/gmclipper2/lin/tools/compile_on_pc.sh' 2>/dev/null
ssh windowspc "type $W\\lx.tar" 2>/dev/null | ssh ubuntuvm 'rm -rf ~/run/gmclipper2; mkdir -p ~/run/gmclipper2 && tar xf - -C ~/run/gmclipper2 && chmod +x ~/run/gmclipper2/GMClipper2 && echo GMClipper2 > ~/run/gmclipper2/.program' 2>/dev/null
ssh ubuntuvm 'LXRUN_TIMEOUT=600 lxrun gmclipper2 GMCLIPPER2_AUTOTEST=1 </dev/null' > "$OUT/linux.txt" 2>/dev/null
grep -v "  sum " "$OUT/linux.txt" | tail -30 | cut -c1-300
ssh ubuntuvm 'cd ~/.config/GMClipper2 && tar cf - gmclipper2_autotest_*' 2>/dev/null | tar xf - -C "$OUT"
ssh ubuntuvm 'rm -rf ~/run/gmclipper2 ~/.config/GMClipper2' 2>/dev/null; ssh windowspc "rmdir /s /q $W" >/dev/null 2>&1

#!/bin/sh
# Builds out/BasicMenu.prx (plain) and out/BasicMenu.sprx (fake-signed, the one you load).
# Needs: the Prospero (PS5) SDK, Git Bash (this shell), and a fake-sign tool at tools/make_fself.exe.
set -e
cd "$(dirname "$0")"
SDK="${PROSPERO_SDK:-C:/Program Files (x86)/SCE/Prospero SDKs/4.000}"
CC="$SDK/host_tools/bin/prospero-clang.exe"
[ -f "$CC" ] || { echo "Prospero SDK not found at: $SDK  (set PROSPERO_SDK to your SDK folder)"; exit 1; }
mkdir -p out/obj
FLAGS="-fPIC -O2 -std=c++17 -Wall -Wno-unused-variable -Wno-unused-function -fno-exceptions -Isrc $EXTRA_FLAGS"
OBJS=""
for f in src/*.cpp; do
  o="out/obj/$(basename "${f%.cpp}").o"
  echo "  CC $f"
  "$CC" $FLAGS -c "$f" -o "$o"
  OBJS="$OBJS $o"
done
"$CC" -shared -fPIC $OBJS -o out/BasicMenu.prx -L"$SDK/target/lib" \
  -lkernel_stub_weak -lc_stub_weak -lScePad_stub_weak -lSceSysmodule_stub_weak -lSceVideoOut_stub_weak \
  -lSceNpManager_stub_weak -lSceUserService_stub_weak
if [ -f tools/make_fself.exe ]; then
  ./tools/make_fself.exe out/BasicMenu.prx out/BasicMenu.sprx
  ls -la out/BasicMenu.prx out/BasicMenu.sprx
else
  ls -la out/BasicMenu.prx
  echo "tools/make_fself.exe not found: out/BasicMenu.prx is built but NOT signed (see README, step 3)."
fi

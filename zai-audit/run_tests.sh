#!/bin/bash
# ZAI-001 — Suite de testes funcionais (ferramentas reais: xorriso 1.5.6,
# mtools 4.0.48, dosfstools 4.2, sfdisk 2.41.5, GRUB 2.12).
# Stubs declarados: lb (live-build), sudo, shim grub-mkstandalone (-d p/ prefixo).
#
# Uso: AUDIT_DIR=<dir> bash run_tests.sh   (default: dir do proprio script)
# Pre-requisitos: fetch-tools.py e fetch-audit-files.sh ja executados em $AUDIT_DIR
set -u

AUDIT_BASE="${AUDIT_DIR:-$(CDPATH= cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)}"
export PATH="$AUDIT_BASE/prefix/usr/bin:$AUDIT_BASE/prefix/usr/sbin:$PATH"
export LD_LIBRARY_PATH="$AUDIT_BASE/prefix/usr/lib/x86_64-linux-gnu:${LD_LIBRARY_PATH:-}"
export SHELLCHECK="$AUDIT_BASE/shellcheck-v0.10.0/shellcheck"

AUDIT="$AUDIT_BASE"
FILES=$AUDIT/audit-files
WORK=$AUDIT/work
EVID=$AUDIT/evidence
rm -rf "$WORK"
mkdir -p "$WORK" "$EVID"
cd "$WORK"

section() { echo; echo "=================================================================="; echo "== $1"; echo "=================================================================="; }

section "T1. Versões das ferramentas reais"
xorriso -version 2>&1 | head -n 1
mkfs.vfat 2>&1 | grep -m1 "mkfs.fat" || true
sfdisk --version
grub-mkstandalone --version
mcopy -version 2>&1 | grep -m1 -i mtools || true
"$SHELLCHECK" --version | sed -n '1,3p'

# ---------------------------------------------------------------
section "T2. BOOTIA32.EFI / BOOTX64.EFI reais via grub-mkstandalone (GRUB 2.12)"
EARLY_CFG=$(mktemp)
cat > "$EARLY_CFG" <<'__EARLY_GRUB_CFG__'
search --file --set=root /.disk/info
if [ "$root" = "" ]; then
    search --file --set=root /boot/grub/grub.cfg
fi
set prefix=($root)/boot/grub
configfile $prefix/grub.cfg
__EARLY_GRUB_CFG__
mkdir -p loaders
grub-mkstandalone -O i386-efi -d "$AUDIT/prefix/usr/lib/grub/i386-efi" \
    -o loaders/BOOTIA32.EFI \
    --modules="iso9660 part_gpt part_msdos fat linux normal configfile boot search search_fs_file search_label cat echo ls test gzio xzio all_video font gfxterm terminal" \
    "boot/grub/grub.cfg=$EARLY_CFG" && echo "BOOTIA32.EFI compilado OK"
grub-mkstandalone -O x86_64-efi -d "$AUDIT/prefix/usr/lib/grub/x86_64-efi" \
    -o loaders/BOOTX64.EFI \
    --modules="iso9660 part_gpt part_msdos fat linux normal configfile boot search search_fs_file search_label cat echo ls test gzio xzio all_video font gfxterm terminal" \
    "boot/grub/grub.cfg=$EARLY_CFG" && echo "BOOTX64.EFI compilado OK"
rm -f "$EARLY_CFG"
sha256sum loaders/BOOTIA32.EFI loaders/BOOTX64.EFI
python3 - <<'PY'
import struct
def pe_machine(path):
    with open(path,'rb') as f:
        d = f.read()
    e_lfanew = struct.unpack_from('<I', d, 0x3c)[0]
    assert d[e_lfanew:e_lfanew+4] == b'PE\x00\x00', 'assinatura PE ausente'
    machine = struct.unpack_from('<H', d, e_lfanew+4)[0]
    return machine
for p, esperado in (('loaders/BOOTIA32.EFI', 0x014c), ('loaders/BOOTX64.EFI', 0x8664)):
    m = pe_machine(p)
    nome = {0x014c:'i386 (IA32)', 0x8664:'x86-64 (x64)'}[m]
    print(f'{p}: machine=0x{m:04x} -> {nome} (esperado 0x{esperado:04x}) {"OK" if m==esperado else "DIVERGE!"}')
PY

# ---------------------------------------------------------------
section "T3. ia32-inject.sh com mtools REAIS: is_fat / has_bootia32 / formato mdir"
cp "$FILES/ia32-inject.sh" .
. ./ia32-inject.sh
dd if=/dev/zero of=t3.img bs=1048576 count=16 status=none
mkfs.vfat -F 16 -n MOTIONOS t3.img >/dev/null
mmd -i t3.img ::efi ::efi/boot
mcopy -i t3.img -n loaders/BOOTX64.EFI ::efi/boot/bootx64.efi
echo "-- is_fat em FAT real (esperado 0):"; motionos_ia32_is_fat t3.img; echo "ret=$?"
printf 'nao-e-fat' > nofat.bin
echo "-- is_fat em arquivo comum (esperado !=0):"; motionos_ia32_is_fat nofat.bin; echo "ret=$?"
echo "-- mdir ::efi/boot (formato 8.3 real):"; mdir -i t3.img ::efi/boot
echo "-- has_bootia32 ANTES da injecao (esperado falso):"; motionos_ia32_has_bootia32 t3.img && echo "TRUE" || echo "FALSE"
echo "-- mdir em arquivo inexistente (exit code):"; mdir -i t3.img ::efi/boot/NOPE.EFI >/dev/null 2>&1; echo "ret=$?"
echo "-- mdir por caminho PRESENTE (case-insens.):"; mdir -i t3.img ::/EFI/BOOT/BOOTX64.EFI >/dev/null 2>&1; echo "ret=$?"

section "T4. Injeção simples + recriação de FAT (recreate_bigger) com mtools reais"
echo "-- injeção simples em T3 (ha espaco):"
motionos_ia32_inject_into t3.img loaders/BOOTIA32.EFI; echo "ret=$?"
echo "-- mdir apos injecao:"; mdir -i t3.img ::efi/boot
echo "-- has_bootia32 APOS injecao (com mtools REAL):"
if motionos_ia32_has_bootia32 t3.img; then echo "TRUE (grep casou)"; else echo "FALSE (grep NAO casou - BUG confirmado)"; fi
echo "-- comparacao: mdir por caminho exato (metodo do verify-iso.sh):"
mdir -i t3.img ::/EFI/BOOT/BOOTIA32.EFI >/dev/null 2>&1 && echo "ret=0 (presente, caminho exato)" || echo "ret!=0"
echo "-- recreate_bigger: ESP 4MB cheia -> 16MB:"
dd if=/dev/zero of=t4.img bs=1048576 count=4 status=none
mkfs.vfat -n MOTIONOS t4.img >/dev/null 2>&1
mmd -i t4.img ::efi ::efi/boot
dd if=/dev/urandom of=big.bin bs=1048576 count=3 status=none
mcopy -i t4.img -n big.bin ::efi/boot/bootx64.efi
echo "espaco livre apos preenchimento:"; mdir -i t4.img ::efi/boot | tail -n 1
motionos_ia32_inject_into t4.img loaders/BOOTIA32.EFI; echo "ret=$?"
echo "tamanho final: $(stat -c %s t4.img) bytes (esperado 16777216)"
echo "label preservado:"; mdir -i t4.img :: | head -n 1
echo "conteudo ::efi/boot:"; mdir -i t4.img ::efi/boot

# ---------------------------------------------------------------
section "T5. ISO réplica live-build: verify-iso.sh positivo e negativo"
mkdir -p binary/isolinux binary/live binary/boot/grub binary/.disk
printf '1.0 MotionOS' > binary/.disk/info
printf 'placeholder kernel' > binary/live/vmlinuz
printf 'menuentry "Live" { linux /live/vmlinuz boot=live components }' > binary/boot/grub/grub.cfg
cp "$AUDIT/prefix/usr/lib/ISOLINUX/isolinux.bin" binary/isolinux/
LB_XORRISO_ARGS="-R -r -J -joliet-long -l -cache-inodes -iso-level 3 \
 -isohybrid-mbr $AUDIT/prefix/usr/lib/ISOLINUX/isohdpfx.bin -partition_offset 16 \
 -A 'Motion OS Live' -p 'Motion OS Project' -V MotionOS \
 --modification-date=2026120612000000 \
 -b isolinux/isolinux.bin -c isolinux/boot.cat \
 -no-emul-boot -boot-load-size 4 -boot-info-table \
 -eltorito-alt-boot -e boot/grub/efi.img -no-emul-boot \
 -isohybrid-gpt-basdat -isohybrid-apm-hfsplus"
build_lb_iso() {  # $1 = nome da iso, $2 = incluir bootia32 (yes/no)
    rm -rf binary/boot/grub/efi.img
    dd if=/dev/zero of=binary/boot/grub/efi.img bs=1048576 count=16 status=none
    mkfs.vfat -F 16 -n MOTIONOS binary/boot/grub/efi.img >/dev/null
    mmd -i binary/boot/grub/efi.img ::efi ::efi/boot
    mcopy -i binary/boot/grub/efi.img -n loaders/BOOTX64.EFI ::efi/boot/bootx64.efi
    [ "$2" = "yes" ] && mcopy -i binary/boot/grub/efi.img -n loaders/BOOTIA32.EFI ::efi/boot/bootia32.efi
    eval "xorriso -as mkisofs $LB_XORRISO_ARGS -o $1 binary" >/dev/null 2>&1
}
build_lb_iso iso-com-ia32.iso yes
echo "-- sfdisk -d (estrutura de particoes):"; sfdisk -d iso-com-ia32.iso | tail -n 3
echo "-- verify-iso.sh POSITIVO (esperado: TODAS PASSARAM):"
sh "$FILES/verify-iso.sh" iso-com-ia32.iso; echo "EXIT=$?"
build_lb_iso iso-sem-ia32.iso no
echo "-- verify-iso.sh NEGATIVO (esperado: FALHOU + diagnostico, EXIT!=0):"
sh "$FILES/verify-iso.sh" iso-sem-ia32.iso; echo "EXIT=$?"

section "T6. Fallback do verify-iso.sh (/efi.img na raiz) SEM sfdisk"
PATH_NO_SFDISK=$(echo "$PATH" | tr ':' '\n' | grep -v "prefix/usr/sbin" | paste -sd:)
echo "-- com sfdisk ausente, ISO live-build (esperado FALHOU - nao ha /efi.img na raiz):"
env PATH="$PATH_NO_SFDISK" sh "$FILES/verify-iso.sh" iso-com-ia32.iso; echo "EXIT=$?"
mkdir -p binroot/isolinux binroot/live binroot/boot/grub binroot/.disk
cp binary/.disk/info binroot/.disk/ && cp binary/live/vmlinuz binroot/live/ && cp binary/boot/grub/grub.cfg binroot/boot/grub/
cp "$AUDIT/prefix/usr/lib/ISOLINUX/isolinux.bin" binroot/isolinux/
rm -rf binroot/efi.img && cp t3.img binroot/efi.img
xorriso -as mkisofs -R -J -isohybrid-mbr "$AUDIT/prefix/usr/lib/ISOLINUX/isohdpfx.bin" \
  -b isolinux/isolinux.bin -c isolinux/boot.cat -no-emul-boot -boot-load-size 4 -boot-info-table \
  -eltorito-alt-boot -e efi.img -no-emul-boot -isohybrid-gpt-basdat \
  -o iso-raiz-efi.img.iso binroot >/dev/null 2>&1
echo "-- com sfdisk ausente, ISO com /efi.img na raiz (esperado PASSA via fallback):"
env PATH="$PATH_NO_SFDISK" sh "$FILES/verify-iso.sh" iso-raiz-efi.img.iso 2>&1 | tail -n 6; echo "EXIT=$?"

# ---------------------------------------------------------------
section "T7. Wrapper xorriso: passthrough e injecao durante geracao da ISO"
mkdir -p helperbin
cp "$FILES/helper-xorriso" helperbin/xorriso
cp "$FILES/ia32-inject.sh" helperbin/
chmod +x helperbin/xorriso
export MOTIONOS_REAL_XORRISO="$(command -v xorriso)"
export MOTIONOS_IA32_EFI="$WORK/loaders/BOOTIA32.EFI"
echo "-- passthrough puro (sem .img):"
PATH="$WORK/helperbin:$PATH" xorriso -version 2>&1 | head -n 1
echo "-- geracao de ISO com wrapper no PATH e argv REAL do live-build:"
rm -rf binary/boot/grub/efi.img
dd if=/dev/zero of=binary/boot/grub/efi.img bs=1048576 count=16 status=none
mkfs.vfat -F 16 -n MOTIONOS binary/boot/grub/efi.img >/dev/null
mmd -i binary/boot/grub/efi.img ::efi ::efi/boot
mcopy -i binary/boot/grub/efi.img -n loaders/BOOTX64.EFI ::efi/boot/bootx64.efi
eval "PATH=$WORK/helperbin:$PATH xorriso -as mkisofs $LB_XORRISO_ARGS -o iso-wrapper.iso binary" 2>&1 | grep -E "motionos-ia32|Written" | head -n 4
echo "-- ESP do iso-wrapper.iso apos wrapper (esperado: SEM BOOTIA32):"
sfdisk -d iso-wrapper.iso | grep "type=ef" && mdir -i binary/boot/grub/efi.img ::efi/boot | grep -iE "BOOT"
echo "-- verify-iso.sh na ISO do wrapper (esperado FALHOU):"
sh "$FILES/verify-iso.sh" iso-wrapper.iso | tail -n 3

section "T7b. Wrapper com caminho .img REAL (a logica injeta quando o arg existe)"
cp binary/boot/grub/efi.img wrapper-target.img
printf 'antes: '; mdir -i wrapper-target.img ::efi/boot 2>/dev/null | grep -ci "BOOTIA32" || true
MOTIONOS_REAL_XORRISO="$(command -v xorriso)" \
MOTIONOS_IA32_EFI="$WORK/loaders/BOOTIA32.EFI" \
PATH="$WORK/helperbin:$PATH" \
xorriso -as mkisofs -R -J -o iso-wrapper2.iso binary/boot/grub/efi.img 2>&1 | grep -E "motionos-ia32|Written" | head -n 3
printf 'depois: '; mdir -i binary/boot/grub/efi.img ::efi/boot | grep -i "BOOTIA32"

# ---------------------------------------------------------------
section "T8. build-live.sh ponta-a-ponta (lb e sudo como STUBS declarados; resto REAL)"
mkdir -p stub
cat > stub/sudo <<'EOF'
#!/bin/sh
# STUB: sandbox sem root; preserva ambiente e executa direto
exec "$@"
EOF
cat > stub/grub-mkstandalone <<EOF
#!/bin/sh
# SHIM sandbox: repassa -d para os modulos no prefixo local
exec $AUDIT/prefix/usr/bin/grub-mkstandalone -d "$AUDIT/prefix/usr/lib/grub/i386-efi" "\$@"
EOF
cat > stub/lb <<EOF
#!/bin/sh
# STUB de live-build 1:20250505 (comportamento observado em binary_iso real):
# xorriso roda FORA do alcance do wrapper (equivalente ao chroot), usando
# as flags REAIS do binary_iso; ESP criada cheia (4MB) p/ forcar recreate.
set -eu
AUDIT="$AUDIT"
cmd=\${1:-}; shift || true
ROOT=\$(pwd)
X=\$AUDIT/prefix/usr/bin/xorriso
case "\$cmd" in
  config) : ;;
  build)
    rm -rf binary; mkdir -p binary/isolinux binary/live binary/boot/grub binary/.disk binary/EFI/BOOT
    printf '1.0 MotionOS' > binary/.disk/info
    printf 'placeholder kernel' > binary/live/vmlinuz
    printf 'menuentry "Live" { linux /live/vmlinuz boot=live components }' > binary/boot/grub/grub.cfg
    cp \$AUDIT/prefix/usr/lib/ISOLINUX/isolinux.bin binary/isolinux/
    dd if=/dev/zero of=binary/boot/grub/efi.img bs=1048576 count=4 status=none
    mkfs.vfat -n MOTIONOS binary/boot/grub/efi.img >/dev/null 2>&1
    mmd -i binary/boot/grub/efi.img ::efi ::efi/boot
    mcopy -i binary/boot/grub/efi.img -n "\$AUDIT/work/loaders/BOOTX64.EFI" ::efi/boot/bootx64.efi
    rm -f \$ROOT/*.iso
    eval "xorriso -as mkisofs -R -r -J -joliet-long -l -cache-inodes -iso-level 3 \
      -isohybrid-mbr \$AUDIT/prefix/usr/lib/ISOLINUX/isohdpfx.bin -partition_offset 16 \
      -b isolinux/isolinux.bin -c isolinux/boot.cat -no-emul-boot -boot-load-size 4 -boot-info-table \
      -eltorito-alt-boot -e boot/grub/efi.img -no-emul-boot \
      -isohybrid-gpt-basdat -isohybrid-apm-hfsplus \
      -o \$ROOT/motionos-live-amd64.iso binary" >/dev/null 2>&1
    ;;
  binary_iso)
    rm -f \$ROOT/*.iso
    eval "xorriso -as mkisofs -R -r -J -joliet-long -l -cache-inodes -iso-level 3 \
      -isohybrid-mbr \$AUDIT/prefix/usr/lib/ISOLINUX/isohdpfx.bin -partition_offset 16 \
      -b isolinux/isolinux.bin -c isolinux/boot.cat -no-emul-boot -boot-load-size 4 -boot-info-table \
      -eltorito-alt-boot -e boot/grub/efi.img -no-emul-boot \
      -isohybrid-gpt-basdat -isohybrid-apm-hfsplus \
      -o \$ROOT/motionos-live-amd64.iso binary" >/dev/null 2>&1
    ;;
  *) echo "stub lb: comando nao suportado: \$cmd" >&2; exit 2 ;;
esac
EOF
chmod +x stub/sudo stub/lb stub/grub-mkstandalone
mkdir -p "$AUDIT/scripts/build-helpers"
cp "$FILES/ia32-inject.sh" "$AUDIT/scripts/build-helpers/"
cp "$FILES/helper-xorriso" "$AUDIT/scripts/build-helpers/xorriso"
chmod +x "$AUDIT/scripts/build-helpers/xorriso"
cp "$FILES/verify-iso.sh" "$AUDIT/scripts/"
rm -rf "$AUDIT/binary" "$AUDIT/cache" "$AUDIT"/*.iso "$AUDIT"/SHA256SUMS "$AUDIT"/build.log
cp "$FILES/build-live.sh" .
echo "== executando build-live.sh (PATH: stub primeiro) =="
PATH="$WORK/stub:$PATH" sh build-live.sh
echo "EXIT_BUILD_LIVE=$?"
echo "-- SHA256SUMS gerado (em REPO_ROOT):"; cat "$AUDIT/SHA256SUMS" 2>/dev/null || echo "(ausente)"

# ---------------------------------------------------------------
section "T9. Nota sobre os stubs do PR"
echo "(informativo: o PR declara testes com stubs; aqui comprovamos divergencia stub x real no formato mdir 8.3)"

echo; echo "SUITE CONCLUIDA"

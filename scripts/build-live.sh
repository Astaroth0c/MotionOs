#!/bin/sh
# Motion OS - build da ISO Live amd64 com boot UEFI x64 e IA32
# Uso: ./scripts/build-live.sh
#
# Requisitos (Debian 13 Trixie):
#   live-build xorriso mtools dosfstools util-linux grub-common
#   grub-efi-ia32-bin  (compilacao do BOOTIA32.EFI)
#   grub-pc-bin grub-efi-amd64-bin grub-efi-amd64-signed shim-signed
#   (bootloaders padrao do live-build)
# "lb build" exige root; o script usa sudo quando nao roda como root.
#
# Etapas:
#   1. Compila BOOTIA32.EFI com grub-mkstandalone (grub-efi-ia32-bin),
#      apontando para o grub.cfg da propria ISO.
#   2. Roda lb config + lb build com scripts/build-helpers/xorriso no PATH,
#      que injeta BOOTIA32.EFI na imagem EFI FAT quando o xorriso roda no
#      host (live-build antigo).
#   3. Fallback obrigatorio para live-build >= 20250505 (xorriso roda dentro
#      do chroot, fora do alcance do wrapper): injeta BOOTIA32.EFI na imagem
#      EFI FAT da arvore binary/ e recria a ISO com lb binary_iso.
#   4. Executa scripts/verify-iso.sh contra a ISO final.
#   5. Gera SHA256SUMS.

set -eu

REPO_ROOT=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
cd "$REPO_ROOT"

IA32_DIR="$REPO_ROOT/cache/ia32"
IA32_EFI="$IA32_DIR/BOOTIA32.EFI"

fail() {
    echo "Erro: $*" >&2
    exit 1
}

need() {
    command -v "$1" >/dev/null 2>&1 ||
        fail "comando nao encontrado: $1 (verifique os pacotes em docs/BUILD.md)"
}

for cmd in lb xorriso mdir mmd mcopy mkfs.vfat grub-mkstandalone dd stat tee find grep sed; do
    need "$cmd"
done

if [ "$(id -u)" -eq 0 ]; then
    LB="lb"
else
    LB="sudo lb"
fi

. "$REPO_ROOT/scripts/build-helpers/ia32-inject.sh"

echo "[1/5] Compilando carregador GRUB UEFI IA32 (grub-mkstandalone, plataforma i386-efi)..."
mkdir -p "$IA32_DIR"
EARLY_CFG=$(mktemp)
cat > "$EARLY_CFG" <<'__EARLY_GRUB_CFG__'
search --file --set=root /.disk/info
if [ "$root" = "" ]; then
    search --file --set=root /boot/grub/grub.cfg
fi
set prefix=($root)/boot/grub
configfile $prefix/grub.cfg
__EARLY_GRUB_CFG__
grub-mkstandalone \
    -O i386-efi \
    -o "$IA32_EFI" \
    --modules="iso9660 part_gpt part_msdos fat linux normal configfile boot search search_fs_file search_label cat echo ls test gzio xzio all_video font gfxterm terminal" \
    "boot/grub/grub.cfg=$EARLY_CFG"
rm -f "$EARLY_CFG"
echo "carregador IA32:"
sha256sum "$IA32_EFI"

echo "[2/5] Gerando configuracao do live-build (auto/config)..."
PATH="$REPO_ROOT/scripts/build-helpers:$PATH"
export PATH
MOTIONOS_IA32_EFI="$IA32_EFI"
export MOTIONOS_IA32_EFI

if ! lb config > build.log 2>&1; then
    tail -n 50 build.log >&2
    fail "lb config falhou; consulte build.log"
fi

echo "[3/5] Construindo ISO (lb build)..."
if ! $LB build >> build.log 2>&1; then
    tail -n 50 build.log >&2
    fail "lb build falhou; consulte build.log"
fi
tail -n 20 build.log

echo "[4/5] Garantindo BOOTIA32.EFI na particao EFI da ISO..."
scan=$(find binary -type f -name '*.img' 2>/dev/null | while IFS= read -r img; do
    motionos_ia32_is_fat "$img" || continue
    echo fat
    motionos_ia32_has_bootia32 "$img" || echo patch
done)
NEED_PATCH=0
FOUND_FAT=0
case "$scan" in
    *patch*) NEED_PATCH=1 ;;
esac
case "$scan" in
    *fat*) FOUND_FAT=1 ;;
esac

if [ "$NEED_PATCH" -eq 1 ]; then
    echo "live-build nao injetou o carregador IA32 via wrapper (comportamento do"
    echo "live-build >= 20250505, que roda o xorriso dentro do chroot)."
    echo "Aplicando correcao pos-build e recriando a ISO..."
    find binary -type f -name '*.img' 2>/dev/null | while IFS= read -r img; do
        motionos_ia32_is_fat "$img" || continue
        motionos_ia32_has_bootia32 "$img" && continue
        motionos_ia32_inject_into "$img" "$IA32_EFI" || {
            echo "Erro: injecao falhou em $img" >&2
            exit 1
        }
    done || fail "falha ao injetar BOOTIA32.EFI; consulte o log acima"
    mkdir -p binary/EFI/BOOT
    cp "$IA32_EFI" binary/EFI/BOOT/BOOTIA32.EFI
    rm -f .build/binary_iso live-image-*.iso
    echo "Recriando ISO com a imagem EFI corrigida (lb binary_iso)..."
    if ! $LB binary_iso >> build.log 2>&1; then
        tail -n 50 build.log >&2
        fail "lb binary_iso falhou; consulte build.log"
    fi
else
    if [ "$FOUND_FAT" -eq 0 ]; then
        echo "aviso: nenhuma imagem EFI FAT encontrada em binary/;"
        echo "a verificacao final [5/5] validara a ISO."
    else
        echo "Carregador IA32 ja presente na imagem EFI (injetado durante o build)."
    fi
fi

ISO="$REPO_ROOT/live-image-amd64.hybrid.iso"
[ -f "$ISO" ] ||
    fail "nenhuma ISO gerada (esperado live-image-amd64.hybrid.iso); consulte build.log"

echo "[5/5] Verificando a ISO final..."
sh "$REPO_ROOT/scripts/verify-iso.sh" "$ISO"

sha256sum "$ISO" | tee SHA256SUMS
echo "Imagem gerada: $ISO"
echo "Procedimento de teste fisico: docs/TEST_POSITIVO_X5_Z8350.md"

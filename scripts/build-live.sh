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
#      que injeta BOOTIA32.EFI na imagem EFI FAT antes de a ISO ser gerada.
#   3. Executa scripts/verify-iso.sh contra a ISO final.
#   4. Gera SHA256SUMS.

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

for cmd in lb xorriso mdir mmd mcopy mformat mkfs.vfat grub-mkstandalone dd stat tee; do
    need "$cmd"
done

echo "[1/4] Compilando carregador GRUB UEFI IA32 (grub-mkstandalone, plataforma i386-efi)..."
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

echo "[2/4] Gerando configuracao do live-build (auto/config)..."
PATH="$REPO_ROOT/scripts/build-helpers:$PATH"
export PATH
MOTIONOS_IA32_EFI="$IA32_EFI"
export MOTIONOS_IA32_EFI

lb config

echo "[3/4] Construindo ISO (lb build)..."
if [ "$(id -u)" -eq 0 ]; then
    lb build 2>&1 | tee build.log
else
    sudo lb build 2>&1 | tee build.log
fi

ISO=$(ls -t "$REPO_ROOT"/*.iso 2>/dev/null | head -n 1 || true)
[ -n "$ISO" ] || fail "nenhuma ISO gerada; consulte build.log"

echo "[4/4] Verificando a ISO final..."
sh "$REPO_ROOT/scripts/verify-iso.sh" "$ISO"

sha256sum "$ISO" | tee SHA256SUMS
echo "Imagem gerada: $ISO"
echo "Procedimento de teste fisico: docs/TEST_POSITIVO_X5_Z8350.md"

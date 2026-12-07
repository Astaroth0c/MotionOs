#!/bin/sh
# Verifica a ISO final do Motion OS contra os criterios da issue do
# coordenador: particao EFI com BOOTX64.EFI (x64 preservado) e BOOTIA32.EFI
# (fallback Cherry Trail), kernel Live e grub.cfg no ISO9660.
#
# Uso: ./scripts/verify-iso.sh caminho/para/imagem.iso

set -eu

[ $# -ge 1 ] || {
    echo "uso: $0 caminho/para/imagem.iso" >&2
    exit 1
}
ISO=$1

fail() {
    echo "FALHOU: $*" >&2
    exit 1
}
ok() {
    echo "ok: $*"
}

[ -f "$ISO" ] || fail "ISO nao encontrada: $ISO"
command -v xorriso >/dev/null 2>&1 || fail "xorriso nao disponivel"
command -v mdir >/dev/null 2>&1 || fail "mtools (mdir) nao disponivel"

work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT INT TERM
efi="$work/efi.img"

extract_efi_partition() {
    if command -v sfdisk >/dev/null 2>&1; then
        line=$(sfdisk -d "$ISO" 2>/dev/null |
            grep -Ei 'type=(ef|c12a7328)' | head -n 1 || true)
        if [ -n "$line" ]; then
            start=$(printf '%s\n' "$line" | sed -n 's/.*start= *\([0-9][0-9]*\).*/\1/p')
            size=$(printf '%s\n' "$line" | sed -n 's/.*size= *\([0-9][0-9]*\).*/\1/p')
            if [ -n "$start" ] && [ -n "$size" ]; then
                dd if="$ISO" of="$efi" bs=512 skip="$start" count="$size" status=none
                return 0
            fi
        fi
    fi
    # O live-build embute a ESP como /boot/grub/efi.img (binary_grub-efi);
    # versoes/variantes podem expor /efi.img na raiz (achado M1, issue #6).
    xorriso -osirrox on -indev "$ISO" -extract /boot/grub/efi.img "$efi" >/dev/null 2>&1 ||
        xorriso -osirrox on -indev "$ISO" -extract /efi.img "$efi" >/dev/null 2>&1
}

ls_iso() {
    xorriso -indev "$ISO" -find "$1" 2>/dev/null || true
}

dump_efi_diagnostics() {
    echo "--- diagnostico da particao EFI (tabela de particoes) ---" >&2
    sfdisk -d "$ISO" 2>&1 || true
    echo "--- diagnostico do conteudo FAT ---" >&2
    mdir -i "$efi" :: 2>&1 || true
    mdir -i "$efi" ::/EFI 2>&1 || true
    mdir -i "$efi" ::/EFI/BOOT 2>&1 || true
    mdir -/ -i "$efi" :: 2>&1 || true
    echo "--- primeiros bytes da imagem EFI ---" >&2
    dd if="$efi" bs=16 count=2 status=none | od -c 2>/dev/null || true
    echo "--- fim do diagnostico ---" >&2
}

echo "== Verificacao da ISO: $ISO =="
echo "tamanho: $(du -h "$ISO" | cut -f1)"

extract_efi_partition ||
    fail "particao EFI nao localizada (nem via tabela de particoes, nem via /efi.img no ISO9660)"
ok "particao EFI extraida ($(du -h "$efi" | cut -f1))"

if ! [ -s "$efi" ]; then
    dump_efi_diagnostics
    fail "particao EFI extraida esta vazia"
fi

efi_has() {
    # FAT e case-insensitive: testar pelo caminho exato cobre qualquer
    # variacao de caixa, e o formato de listagem do mdir (nomes 8.3 em duas
    # colunas, sem ponto) nao pode ser usado com grep.
    mdir -i "$efi" "::$1" >/dev/null 2>&1
}

efi_has /EFI/BOOT/BOOTX64.EFI &&
    ok "BOOTX64.EFI presente na particao EFI (caminho UEFI x64 preservado)" || {
    dump_efi_diagnostics
    fail "BOOTX64.EFI ausente na particao EFI"
}

efi_has /EFI/BOOT/BOOTIA32.EFI &&
    ok "BOOTIA32.EFI presente na particao EFI (fallback UEFI IA32)" || {
    dump_efi_diagnostics
    fail "BOOTIA32.EFI ausente na particao EFI"
}

ls_iso /live/vmlinuz | grep -qi 'vmlinuz' &&
    ok "kernel Live presente (/live/vmlinuz)" ||
    fail "/live/vmlinuz ausente no ISO9660"

ls_iso /boot/grub/grub.cfg | grep -qi 'grub.cfg' &&
    ok "grub.cfg presente (/boot/grub/grub.cfg)" ||
    fail "/boot/grub/grub.cfg ausente no ISO9660"

if ls_iso /EFI/BOOT/BOOTIA32.EFI | grep -qi 'BOOTIA32'; then
    ok "BOOTIA32.EFI tambem visivel no ISO9660"
else
    echo "aviso: BOOTIA32.EFI ausente do diretorio ISO9660 (a verificacao obrigatoria e a particao EFI)"
fi

if [ -f "$(dirname -- "$ISO")/SHA256SUMS" ] || [ -f "$PWD/SHA256SUMS" ]; then
    ok "SHA256SUMS presente"
fi

echo "TODAS AS VERIFICACOES OBRIGATORIAS PASSARAM: $ISO"

# Funções compartilhadas para injetar o carregador UEFI IA32 (BOOTIA32.EFI)
# em imagens EFI FAT (a partição EFI que o firmware lê em mídia raw/DD).
#
# Uso: . "$(dirname "$0")/ia32-inject.sh"
# Variáveis: MOTIONOS_IA32_LOADER (caminho do BOOTIA32.EFI) para o log.

motionos_ia32_log() {
    printf '[motionos-ia32] %s\n' "$*"
}

motionos_ia32_is_fat() {
    mdir -i "$1" :: >/dev/null 2>&1
}

motionos_ia32_has_bootia32() {
    # Verificacao por caminho: o FAT e case-insensitive e o mdir lista nomes
    # 8.3 em duas colunas sem ponto ('BOOTX64 EFI'), entao grep por nome nunca
    # casa (achado A1 da auditoria ChatZ, issue #6).
    mdir -i "$1" ::/EFI/BOOT/BOOTIA32.EFI >/dev/null 2>&1
}

motionos_ia32_volume_label() {
    # mtools real imprime ' Volume in drive : is LABEL' (drive de um caractere;
    # achado M2 da auditoria ChatZ, issue #6 - o regex antigo esperava '::').
    mdir -i "$1" :: 2>/dev/null |
        sed -n 's/^ Volume in drive [^ ]* is *\(.*[^ ]\).*/\1/p' | head -n 1
}

motionos_ia32_recreate_bigger() {
    img="$1"
    work=$(mktemp -d)
    oldtree="$work/tree"
    newimg="$work/efi.img"
    mkdir -p "$oldtree"
    mcopy -i "$img" -s -n :: "$oldtree" || { rm -rf "$work"; return 1; }
    oldsize=$(stat -c %s "$img")
    newsize=$(( (oldsize / 1048576 + 12) * 1048576 ))
    dd if=/dev/zero of="$newimg" bs=1048576 count=$(( newsize / 1048576 )) status=none
    label=$(motionos_ia32_volume_label "$img")
    if [ -n "$label" ] && [ "$label" != "NO NAME" ]; then
        mkfs.vfat -F 16 -n "$label" "$newimg" >/dev/null 2>&1 ||
            mkfs.vfat -F 32 -n "$label" "$newimg" >/dev/null 2>&1 ||
            { rm -rf "$work"; return 1; }
    else
        mkfs.vfat -F 16 "$newimg" >/dev/null 2>&1 ||
            mkfs.vfat -F 32 "$newimg" >/dev/null 2>&1 ||
            { rm -rf "$work"; return 1; }
    fi
    (cd "$oldtree" && mcopy -i "$newimg" -s -n ./* ::) || { rm -rf "$work"; return 1; }
    mmd -i "$newimg" ::/EFI 2>/dev/null || true
    mmd -i "$newimg" ::/EFI/BOOT 2>/dev/null || true
    mcopy -i "$newimg" -n "$MOTIONOS_IA32_LOADER" ::/EFI/BOOT/BOOTIA32.EFI ||
        { rm -rf "$work"; return 1; }
    mv "$newimg" "$img"
    rm -rf "$work"
    return 0
}

motionos_ia32_inject_into() {
    img="$1"
    loader="$2"
    motionos_ia32_log "imagem EFI detectada: $img"
    mmd -i "$img" ::/EFI 2>/dev/null || true
    mmd -i "$img" ::/EFI/BOOT 2>/dev/null || true
    if mcopy -i "$img" -n "$loader" ::/EFI/BOOT/BOOTIA32.EFI 2>/dev/null; then
        motionos_ia32_log "BOOTIA32.EFI injetado em $img"
        return 0
    fi
    motionos_ia32_log "sem espaco na imagem EFI; recriando com folga adicional"
    MOTIONOS_IA32_LOADER="$loader" motionos_ia32_recreate_bigger "$img" || {
        motionos_ia32_log "ERRO: nao foi possivel injetar BOOTIA32.EFI em $img"
        return 1
    }
    motionos_ia32_log "BOOTIA32.EFI injetado em $img (imagem recriada com tamanho maior)"
}

#!/bin/sh
# Motion OS - automatizacao do build da imagem Live
# Uso: ./scripts/build-live.sh
#
# Requisitos:
#   - Debian 13 (Trixie) ou chroot/container equivalente
#   - live-build instalado (sudo apt install live-build)
#   - executado na raiz do repositorio
#   - "lb build" exige root; o script chama sudo

set -eu

if ! command -v lb >/dev/null 2>&1; then
    echo "Erro: live-build nao encontrado. Instale com: sudo apt install live-build" >&2
    exit 1
fi

if [ ! -f auto/config ] || [ ! -f config/package-lists/motionos.list.chroot ]; then
    echo "Erro: execute este script na raiz do repositorio do Motion OS." >&2
    exit 1
fi

echo "[1/2] Gerando configuracao (lb config)..."
lb config

echo "[2/2] Construindo imagem (lb build, requer sudo)..."
sudo lb build 2>&1 | tee build.log

ISO=$(ls -t *.iso 2>/dev/null | head -n 1 || true)
if [ -n "$ISO" ]; then
    echo "Imagem gerada: $ISO"
    echo "Checksums (sha256sum '$ISO'):"
    sha256sum "$ISO"
else
    echo "Aviso: nenhuma ISO encontrada apos o build. Consulte build.log." >&2
    exit 1
fi

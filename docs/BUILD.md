# Build da imagem Live — Motion OS

Procedimento para gerar a primeira ISO experimental (Fase 1 do roteiro). A imagem ainda não contém personalizações visuais complexas nem instalador.

## Pré-requisitos

- Host Debian 13 (Trixie) amd64, ou container/chroot equivalente.
- `live-build` instalado: `sudo apt install live-build`.
- Espaço em disco: reserve alguns GB (chroot + cache de pacotes + ISO).

## Comandos

A partir da raiz do repositório:

```sh
sudo apt install live-build
./scripts/build-live.sh
```

O script executa `lb config` (aplicando `auto/config`) e `sudo lb build`, registrando a saída em `build.log` (ignorado pelo Git). Ao final, imprime o nome da ISO e o `sha256sum`.

Comandos manuais equivalentes:

```sh
lb config
sudo lb build
```

Limpeza entre builds:

```sh
sudo lb clean
```

## O que está configurado

| Opção | Valor | Motivo |
|---|---|---|
| `--distribution` | `trixie` | Base definida em `docs/ARCHITECTURE.md` |
| `--architectures` | `amd64` | Arquitetura-alvo definida |
| `--archive-areas` | `main contrib` | `contrib` pode ser necessário para firmware/navegador; `non-free` não habilitado por padrão |
| `--binary-images` | `iso-hybrid` | ISO testável em VM e gravável em USB |
| `--bootappend-live` | `boot=live components` | Parâmetros mínimos do sistema Live |
| `--packages-lists` | `motionos` | Lista em `config/package-lists/motionos.list.chroot` |

## Itens ainda não decididos (não configurados)

- **Instalador** (Debian Installer vs. Calamares): decisão pendente conforme `docs/ARCHITECTURE.md`. Não habilitar `--debian-installer` antes da decisão.
- **Boot em firmware legado (BIOS/CSM)**: a ISO híbrida deve suportar UEFI e, quando viável, legado; validação pendente.
- **Firmware não livre** (ex.: `firmware-linux`): avaliar após o primeiro teste de boot em hardware real.

## Status de validação

- [ ] `lb config` executado em host Debian 13 limpo — **pendente** (não executado no ambiente de desenvolvimento desta branch).
- [ ] `lb build` concluído com ISO gerada — **pendente**.
- [ ] Boot UEFI em VM (requisitos: `qemu-system-x86_64` ou VirtualBox) — **pendente**.
- [ ] Teste de sessão XFCE, rede, áudio e desligamento — **pendente**.

Conforme a regra de qualidade de `docs/ROADMAP.md`, os itens acima só podem ser marcados como concluídos com evidência de teste registrada.

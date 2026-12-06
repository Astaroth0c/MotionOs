# Build da imagem Live — Motion OS

Procedimento para gerar a primeira ISO experimental (Fase 1), voltada ao
primeiro hardware-alvo: notebook Positivo com Intel Atom x5-Z8350, com
firmware possivelmente UEFI IA32 (ver `docs/HARDWARE_TARGET_POSITIVO_X5_Z8350.md`
e `docs/ISO_BUILD_PLAN.md`).

Sem instalador neste ciclo: a imagem é Live apenas.

## Pré-requisitos (host Debian 13 Trixie, amd64)

```sh
sudo apt install --no-install-recommends \
  live-build xorriso mtools dosfstools util-linux \
  grub-common grub-pc-bin grub-efi-amd64-bin grub-efi-ia32-bin \
  grub-efi-amd64-signed shim-signed syslinux-common isolinux
```

- `grub-efi-ia32-bin`: fornece a plataforma `i386-efi` usada para compilar o `BOOTIA32.EFI`.
- Espaço em disco: reserve alguns GB (chroot + cache de pacotes + ISO).

## Comandos

A partir da raiz do repositório:

```sh
./scripts/build-live.sh
```

O script executa, em ordem:

1. **Compilação do carregador IA32** — `grub-mkstandalone -O i386-efi` gera
   `cache/ia32/BOOTIA32.EFI` com uma configuração embutida que localiza a
   própria ISO (via `/.disk/info` ou `/boot/grub/grub.cfg`) e carrega o
   `grub.cfg` normal dela. O SHA256 do carregador é impresso para auditoria.
2. **`lb config`** — aplica `auto/config` (Trixie, amd64, `iso-hybrid`,
   archive areas `main contrib non-free non-free-firmware`, lista `motionos`).
3. **`lb build`** (como root/sudo) — com `scripts/build-helpers/xorriso`
   antecedendo o `xorriso` real no `PATH` (mecanismo 1). O wrapper injeta
   `BOOTIA32.EFI` na imagem EFI FAT que o live-build embute como partição EFI —
   e não apenas no diretório ISO9660 —, pois em USB gravada em modo raw/DD o
   firmware UEFI IA32 lê a partição EFI. Toda ação é registrada com o prefixo
   `[motionos-ia32]`.
4. **Fallback pós-build de injeção IA32 (mecanismo 2, obrigatório no live-build
   1:20250505)** — versões recentes do live-build executam o `xorriso` dentro
   do chroot, fora do alcance do wrapper do host. O script então varre a
   árvore `binary/` em busca de imagens FAT (`*.img`) sem `BOOTIA32.EFI`;
   se encontrar, injeta o carregador (funções de
   `scripts/build-helpers/ia32-inject.sh`, recriando a FAT com folga extra se
   não houver espaço), copia o carregador também para `binary/EFI/BOOT/`,
   invalida o estágio `binary_iso` e reexecuta `lb binary_iso` para regenerar
   a ISO com a partição EFI corrigida.
5. **Verificação** — `scripts/verify-iso.sh` extrai a partição EFI da ISO
   final e exige `BOOTX64.EFI` e `BOOTIA32.EFI` dentro dela, além de
   `/live/vmlinuz` e `/boot/grub/grub.cfg` no ISO9660. Checagens são
   case-insensitive (o conteúdo FAT pode ter nomes em minúsculas) e, em caso
   de falha, o script imprime diagnóstico completo (tabela de partições e
   árvore da FAT) para depuração no CI.
6. **SHA256SUMS** — gerado para a ISO final.

Comandos manuais equivalentes:

```sh
lb config
sudo lb build
./scripts/verify-iso.sh <arquivo.iso>
sha256sum <arquivo.iso> > SHA256SUMS
```

## CI

`.github/workflows/build-live-iso.yml` (disparo manual `workflow_dispatch`,
push em `main` e `pull_request` com arquivos de build alterados): roda o
build em container `debian:trixie` privilegiado no GitHub Actions, verifica
a ISO e publica artefato de teste (`motionos-live-test`) com ISO,
`SHA256SUMS` e `build.log`, retenção de 14 dias. Artefato de teste — não é
release estável.

## Firmware incluído no pacote inicial

Seleção mínima para o hardware-alvo, a ajustar após inventário real
(veja o documento do hardware-alvo):

- `intel-microcode`, `firmware-linux-nonfree`, `firmware-misc-nonfree` (GPU/gráficos),
- `firmware-realtek` (Wi-Fi/BT comuns em Positivo, ex.: RTL8723BS),
- `firmware-intel-sound`, `firmware-sof-signed` (áudio Cherry Trail).

Os pacotes exigem as archive areas `non-free`/`non-free-firmware`, já
habilitadas em `auto/config`.

## Itens ainda não decididos (não configurados)

- **Instalador** (Debian Installer vs. Calamares): fora do escopo do primeiro ciclo.
- **Secure Boot**: fora do escopo; não alterar chaves do firmware.
- **Boot BIOS/Legacy**: o firmware-alvo não expõe CSM; o caminho x64 UEFI é
  o padrão preservado e o IA32 é o fallback auditável.

## Status de validação

- [x] Scripts com sintaxe validada (`sh -n`) e caminhos de erro testados.
- [x] Lógica do wrapper de injeção IA32, do fallback pós-build (`ia32-inject.sh`:
      injeção simples, recriação de FAT com folga, preservação de label) e do
      `verify-iso.sh` (checagens case-insensitive, diagnósticos de falha)
      exercitada com ferramentas simuladas (mtools/xorriso/sfdisk/lb stubs) no
      ambiente de desenvolvimento, incluindo pipeline completo simulado.
- [x] `lb build` completo em CI (Debian 13, container privilegiado) — ISO
      híbrida gerada (run 47649957487); verificação da partição EFI falhou e
      motiva o mecanismo 2 acima.
- [x] CI com injeção IA32 verificada dentro da partição EFI — run
      [47655249932](https://github.com/Astaroth0c/MotionOs/actions/runs/47655249932):
      `BOOTX64.EFI` e `BOOTIA32.EFI` confirmados na partição EFI por duas
      verificações independentes (container de build + container novo),
      artefato `motionos-live-test` publicado (SHA256 da ISO:
      `a39856c89184fd7cf4c3b5606dde450ea097d334f404e86cd5a0c74565b5f88f`).
- [ ] Boot UEFI x64 em VM — **pendente**.
- [ ] Boot UEFI IA32 no hardware-alvo — **pendente** (protocolo em `docs/TEST_POSITIVO_X5_Z8350.md`).

Conforme a regra de qualidade de `docs/ROADMAP.md`, os itens pendentes só
podem ser marcados como concluídos com evidência de teste registrada.

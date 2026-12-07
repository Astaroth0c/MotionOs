# ZAI-001 — Evidências e scripts da auditoria independente do PR #2

Branch auxiliar da auditoria técnica (Issue #6), executada pelo agente Z.ai/ChatZ.
Somente leitura em relação ao PR #2 e `main`: nada aqui altera os arquivos auditados.

**SHA auditado:** `ef2fd8f541cc8aa11072531df57bd104be38bc8e` (branch `vibe/livebuild-config-ee535e`) — o mesmo SHA com CI verde (run 47656751833).

## Conteúdo

- `fetch-tools.py` — baixa e extrai (sem root, via `dpkg-deb -x`) as ferramentas reais do Debian Trixie num prefixo local: xorriso 1.5.6, mtools 4.0.48, dosfstools 4.2, sfdisk (util-linux 2.41.5), GRUB 2.12 com módulos i386-efi/x86_64-efi, isohdpfx/isolinux, shellcheck 0.10.0.
- `fetch-audit-files.sh` — baixa os arquivos do escopo no SHA auditado para `audit-files/`.
- `run_tests.sh` — suíte T1–T8 usada na auditoria (carga real de ESP, recriação de FAT, réplica exata da invocação do `binary_iso` do live-build, wrapper, verify-iso.sh positivo/negativo, pipeline ponta-a-ponta).

## Como reproduzir

```sh
# 1. Ferramentas reais (sem root) — extrai em prefix/
python3 zai-audit/fetch-tools.py mtools dosfstools xorriso libisoburn1t64 libburn4t64 \
    libisofs6t64 libjte2 libreadline8t64 libtinfo6 zlib1g libbsd0 fdisk libfdisk1 \
    libsmartcols1 libmount1 libblkid1 libuuid1 grub-common grub-efi-ia32-bin \
    grub-efi-amd64-bin libfreetype6 libpng16-16t64 libbrotli1 libfuse2t64 liblzo2-2 \
    libdevmapper1.02.1 libefivar1t64 libefiboot1t64 syslinux-common isolinux live-build

# 2. Arquivos auditados no SHA congelado
bash zai-audit/fetch-audit-files.sh

# 3. Suíte de testes (gera work/ e evidence/suite-log.txt)
bash zai-audit/run_tests.sh
```

## Stubs declarados (transparência)

- `lb` (live-build): STUB que replica o comportamento observado no `binary_iso` real do live-build 1:20250505 (xorriso fora do alcance do wrapper, flags idênticas às do código-fonte real).
- `sudo`: STUB (sandbox sem root; preserva ambiente).
- `grub-mkstandalone`: SHIM que repassa `-d` para os módulos no prefixo local (no CI o caminho padrão `/usr/lib/grub/i386-efi` existe).

**Tudo o mais é REAL**: xorriso, mtools, dosfstools, sfdisk, GRUB, isohdpfx/isolinux.

## Níveis de teste (critérios 7/8 da Issue #6)

1. Estático: `bash -n`/`sh -n` (7/7 OK), shellcheck 0.10.0 (0 erros), parse YAML (OK).
2. Funcional local com ferramentas reais + stubs declarados: T1–T8.
3. Build completo `lb build`: **NÃO executado** pela auditoria (sandbox sem root) — bloqueio declarado. Evidência externa: CI run 47656751833 (SUCCESS, mesmo SHA).
4. Boot real (VM x64 / hardware IA32): **NÃO executado** — pertence ao Agent4 (Issue #5).

Resultado completo: comentário na Issue #6.

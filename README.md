# Motion OS

Uma distribuição Linux experimental baseada em Debian, com identidade visual própria, interface personalizada e ferramentas integradas.

## Objetivo

Transformar uma instalação Debian em um sistema operacional coeso e instalável, em vez de manter apenas uma camada visual aplicada manualmente depois da instalação.

## Princípios do projeto

- **Base estável:** Debian 13 (Trixie), arquitetura x86_64.
- **Leveza:** XFCE como ambiente gráfico inicial, com serviços e aplicações escolhidos para máquinas modestas.
- **Identidade própria:** tema visual, tela de inicialização, ícones, wallpapers, terminal e experiência de primeiro uso próprios.
- **Reprodutibilidade:** configurações e pacotes versionados no Git.
- **Instalação:** gerar uma ISO personalizada e testável, preservando o instalador e os mecanismos de recuperação do Debian sempre que possível.
- **Transparência:** documentar componentes, licenças, alterações e comandos de build.

## Direção técnica inicial

1. Validar a instalação Debian 13 XFCE em uma máquina de teste.
2. Criar a identidade visual e a estrutura de configuração do Motion OS.
3. Automatizar a aplicação das personalizações por scripts idempotentes.
4. Montar a imagem com ferramentas Debian apropriadas (avaliar `live-build` e o fluxo de instalação escolhido).
5. Testar a ISO em máquina virtual e em hardware real antes de qualquer uso como sistema principal.

## Estrutura atual

- `docs/ARCHITECTURE.md` — decisões técnicas e arquitetura inicial.
- `docs/ROADMAP.md` — etapas e critérios de conclusão.
- `docs/BUILD.md` — procedimento de build da imagem Live (amd64 + UEFI IA32).
- `docs/TEST_POSITIVO_X5_Z8350.md` — protocolo de teste físico do hardware-alvo.
- `docs/HARDWARE_TARGET_POSITIVO_X5_Z8350.md` — perfil do primeiro hardware-alvo.
- `docs/ISO_BUILD_PLAN.md` — plano de construção da ISO.
- `auto/` — configuração do live-build (`config`, `build`, `clean`).
- `scripts/build-live.sh` — automação do build com injeção IA32.
- `scripts/verify-iso.sh` — verificação da ISO final (partição EFI, x64 + IA32).
- `.github/workflows/build-live-iso.yml` — CI que gera artefato de teste com SHA256SUMS.
- `config/package-lists/motionos.list.chroot` — seleção inicial de pacotes.
- `.gitignore` — exclusão de ISOs, artefatos de build e arquivos locais.

A estrutura será ampliada conforme cada etapa for implementada. Não incluir credenciais, tokens ou dados pessoais no repositório.

## Status

**Fase 0 — Fundação em andamento.** Base, arquitetura inicial, roteiro e seleção inicial de pacotes estão versionados. A configuração executável do live-build, a ISO e o instalador ainda não foram construídos nem testados.

## Aviso

O Motion OS está em desenvolvimento experimental. Faça testes em disco/VM sem dados importantes e mantenha backup antes de instalar em hardware real.

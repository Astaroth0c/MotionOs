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

## Estrutura planejada

A estrutura será definida incrementalmente, separando configurações do sistema, identidade visual, scripts, pacotes e documentação. Não incluir credenciais, tokens ou dados pessoais no repositório.

## Status

**Fase 0 — Fundação do projeto.** A arquitetura e o processo de geração da ISO ainda serão validados antes de congelar decisões técnicas.

## Aviso

O Motion OS está em desenvolvimento experimental. Faça testes em disco/VM sem dados importantes e mantenha backup antes de instalar em hardware real.

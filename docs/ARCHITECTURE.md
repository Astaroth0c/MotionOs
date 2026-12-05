# Arquitetura inicial do Motion OS

## Objetivo

Construir uma distribuição instalável, reproduzível e identificável, baseada em Debian — não apenas um conjunto de ajustes manuais aplicados depois da instalação.

## Plataforma inicial

| Área | Decisão inicial | Estado |
|---|---|---|
| Distribuição base | Debian 13 Trixie | Definido |
| Arquitetura | amd64 (x86_64) | Definido |
| Desktop | XFCE | Definido para o primeiro protótipo |
| Sistema de build | Debian Live / live-build | Caminho escolhido para prototipagem |
| Instalador no disco | Debian Installer ou Calamares | Em avaliação |
| Gerenciador de sessão | LightDM | Proposta inicial |
| Sistema de pacotes | APT / repositórios Debian | Definido |

As decisões marcadas como iniciais podem mudar após testes em máquinas virtuais e hardware real.

## Estratégia de construção

1. Criar uma imagem Live inicial com o mínimo de personalizações.
2. Confirmar que a imagem inicia em UEFI e que o ambiente XFCE funciona.
3. Validar rede, áudio, vídeo, armazenamento, suspensão e sessão de usuário.
4. Definir e integrar o instalador para o disco.
5. Aplicar identidade visual, configurações padrão e ferramentas próprias.
6. Automatizar testes e registrar cada versão produzida.

## Separação de responsabilidades

- `config/package-lists/`: seleção de pacotes da imagem.
- `config/includes.chroot/`: arquivos que serão incorporados ao sistema Live.
- `config/hooks/`: ajustes executados durante a construção da imagem.
- `scripts/`: automações de desenvolvimento, validação e build.
- `docs/`: decisões, procedimentos e resultados de testes.
- `branding/`: identidade visual e recursos gráficos.

## Princípios técnicos

- Preferir pacotes dos repositórios Debian.
- Evitar scripts que alterem o sistema sem validação.
- Manter scripts idempotentes sempre que possível.
- Não executar comandos destrutivos automaticamente.
- Não embutir tokens, senhas, chaves privadas ou dados pessoais.
- Registrar origem, licença e finalidade de componentes de terceiros.
- Testar primeiro em máquina virtual; depois em hardware sem dados importantes.

## Compatibilidade de hardware

O primeiro alvo é amd64. Equipamentos antigos podem ter firmware UEFI limitado, ausência de CSM/Legacy ou incompatibilidades com determinados carregadores de boot. A ISO deverá ser testada em UEFI e, quando tecnicamente viável, em firmware legado.

Uma máquina não deve ser considerada compatível apenas porque o processador é 64-bit: firmware, memória, vídeo e armazenamento também precisam ser avaliados.

## Instalador

A escolha entre Debian Installer e Calamares permanece aberta. A decisão será tomada após gerar e testar uma imagem Live básica. Não anunciar suporte de instalação até que o fluxo completo — particionamento, instalação, boot do sistema instalado e recuperação — tenha sido validado.

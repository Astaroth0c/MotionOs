# Roteiro do Motion OS

O projeto avança por etapas verificáveis. Uma etapa só é considerada concluída quando há evidência de teste e os procedimentos estão documentados.

## Fase 0 — Fundação

- [x] Criar repositório e documentação inicial.
- [x] Definir Debian 13 Trixie como base inicial.
- [x] Definir amd64 e XFCE para o primeiro protótipo.
- [ ] Confirmar estratégia de build em uma máquina Debian 13 limpa.
- [ ] Registrar decisões sobre o instalador.

## Fase 1 — Primeira imagem Live

- [ ] Preparar ambiente de build reproduzível.
- [ ] Criar configuração mínima do live-build.
- [ ] Gerar ISO sem personalizações visuais complexas.
- [ ] Testar inicialização em UEFI numa VM.
- [ ] Testar sessão XFCE, rede, áudio e desligamento.
- [ ] Registrar tamanho da ISO e requisitos mínimos observados.

## Fase 2 — Instalação

- [ ] Comparar Debian Installer e Calamares.
- [ ] Implementar o instalador escolhido.
- [ ] Testar instalação em disco virtual vazio.
- [ ] Confirmar primeiro boot após instalação.
- [ ] Documentar particionamento e recuperação.

## Fase 3 — Identidade Motion

- [ ] Definir paleta, tipografia e linguagem visual.
- [ ] Criar wallpapers, ícones e tema.
- [ ] Personalizar boot, login e tela de boas-vindas.
- [ ] Criar configurações XFCE consistentes.
- [ ] Revisar acessibilidade e legibilidade.

## Fase 4 — Ferramentas e experiência

- [ ] Selecionar aplicativos padrão com foco em leveza.
- [ ] Criar utilitários próprios somente quando houver necessidade clara.
- [ ] Implementar configuração inicial do usuário.
- [ ] Documentar atualizações, suporte e solução de problemas.

## Fase 5 — Qualidade e publicação

- [ ] Automatizar verificações da ISO.
- [ ] Testar em diferentes máquinas virtuais.
- [ ] Testar em hardware físico representativo.
- [ ] Publicar checksums e notas de versão.
- [ ] Publicar a primeira versão experimental somente após validar instalação e recuperação.

## Regra de qualidade

Não marcar uma tarefa como concluída só porque o arquivo ou script foi criado. É necessário executar o procedimento e registrar o resultado.

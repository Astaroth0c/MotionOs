# Coordenação central do Motion OS

## Autoridade técnica

GPT-6 atua como coordenador técnico: mantém a arquitetura coerente, define contratos entre componentes, revisa alterações, prioriza correções e decide quando uma entrega está pronta para integração. O responsável humano pelo produto mantém as decisões finais de escopo e experiência.

Nenhum agente deve alterar diretamente `main`, fazer merge por conta própria, mudar a arquitetura ou iniciar trabalho que conflite com uma tarefa em andamento.

## Estado observado em 2026-12-06

- Branch `vibe/prototype-ee535e`: protótipo visual criado pelo Mistral; ainda precisa de revisão formal e PR.
- Branch `vibe/livebuild-config-ee535e`: configuração live-build, boot IA32, scripts de verificação e workflow CI propostos pelo Mistral.
- PR #2 aberto: https://github.com/Astaroth0c/MotionOs/pull/2
- Issue #3: primeira ISO Live para Positivo Atom x5-Z8350.
- Nenhuma ISO foi ainda comprovadamente construída por build completo nem iniciada em hardware físico.
- O instalador no disco continua fora do primeiro ciclo.

## Matriz de responsabilidades

| Papel | Responsabilidade | Não deve fazer |
|---|---|---|
| GPT-6 — coordenação/arquitetura | Revisar PRs, validar contratos, priorizar correções, manter documentação e decidir integração | Alegar testes que não executou ou aprovar por descrição apenas |
| Mistral — implementação principal | Prototipar interface e implementar tarefas técnicas delimitadas em branches próprias | Fazer merge, reescrever decisões arquiteturais sem discussão ou editar tarefa de outro agente |
| Chatz / Z.ai — revisão independente/QA | Executar auditorias delimitadas, testes reproduzíveis e relatórios com evidências em tarefas próprias; seguir o contrato da seção 10 de `AGENTS.md` | Modificar arquivos auditados sem autorização, editar branch de outro agente, fazer merge ou alegar testes não executados |
| Agent4 — teste físico | Baixar artefato aprovado pela CI, conferir SHA256, gravar USB e testar boot Live no Positivo | Instalar no disco, particionar, mexer em chaves Secure Boot ou testar ISO sem hash/CI aprovado |
| Responsável humano | Decisões de produto, disponibilizar equipamento e executar/autorizar operações físicas | Compartilhar tokens ou senhas nos issues/commits |

## Trilhas de trabalho e dependências

### Trilha A — ISO Live (prioridade P0)
1. Revisar PR #2 (live-build, pacote/firmware, GRUB IA32, imagem EFI híbrida, verificador e CI).
2. Corrigir qualquer falha encontrada antes de merge.
3. Executar build completo no GitHub Actions e guardar ISO, SHA256SUMS e logs.
4. Validar conteúdo e boot UEFI x64 em VM quando viável.
5. Entregar artefato ao Agent4 para teste físico Live no Positivo.
6. Corrigir com base no relatório e reconstruir.

**Critério de saída:** CI completa com sucesso, carregadores IA32 e x64 confirmados dentro da partição EFI real da ISO, checksum publicado, boot físico comprovado e relatório anexado. Não chamar de compatível antes do passo físico.

### Trilha B — Interface visual (P1, paralela)
1. Revisar branch `vibe/prototype-ee535e`.
2. Mistral abre PR próprio para o protótipo, sem misturar com PR de build.
3. Chatz faz revisão visual/funcional independente.
4. GPT-6 aprova o contrato de integração: tema GTK/xfce, painel, ícones, wallpapers, configurações e utilitários.
5. Implementação real no XFCE ocorre depois da prova de boot, sem confundir protótipo web com desktop integrado.

### Trilha C — QA e consistência (transversal)
- Manter matriz de testes, evidências e limitações.
- Verificar licenças, origem de firmware, pacotes e dependências.
- Verificar acessibilidade, desempenho e segurança.
- Toda entrega deve declarar o que foi realmente executado e o que permanece pendente.

## Regras de integração

- Uma tarefa = uma branch = um PR.
- Evitar que dois agentes editem o mesmo conjunto de arquivos ao mesmo tempo.
- PR deve trazer resumo, arquivos, decisões, comandos executados, resultados, limitações e próximos passos.
- Mudanças de boot, particionamento, initramfs, display manager e pacotes base exigem revisão técnica.
- Build CI bem-sucedido não prova boot em hardware.
- Boot Live não prova instalação em disco.
- O primeiro ciclo é Live-only. Nenhum agente deve implementar ou executar instalador neste ciclo.
- Não armazenar credenciais, tokens, senhas ou dados pessoais no repositório.

## Definição de pronto da primeira entrega

1. ISO Debian 13 Trixie amd64 Live.
2. GRUB UEFI IA32 e UEFI x64 presentes na partição EFI efetivamente usada pela mídia híbrida.
3. Kernel amd64 e XFCE Live.
4. CI produz ISO, SHA256SUMS e log.
5. Teste físico documentado no Positivo.
6. Limitações e compatibilidade observadas registradas sem generalizações.


## Delegação operacional ao Z.ai / ChatZ

A especificação reutilizável de tarefas para o agente Z.ai/ChatZ está em `AGENTS.md`, seção 10. A primeira tarefa concreta é a [Issue #6 — auditoria técnica independente do PR #2](https://github.com/Astaroth0c/MotionOs/issues/6). Ela é somente leitura: o agente não deve alterar o PR #2, `main`, arquitetura ou lista de pacotes. O relatório deve trazer evidências reais e seguir a seção 9 de `AGENTS.md`.

A criação da issue formaliza a tarefa no repositório; não significa que o agente externo já a recebeu, iniciou ou concluiu. O responsável deve abrir a issue no ambiente Z.ai/ChatZ e encaminhá-la ao agente.

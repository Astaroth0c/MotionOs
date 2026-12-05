# Fluxo de colaboração entre IAs

## Papéis

- **GPT-6 — coordenador técnico:** define prioridades, mantém a arquitetura, divide tarefas, revisa contribuições, resolve conflitos e integra o trabalho.
- **Mistral — agente de implementação:** executa tarefas específicas atribuídas, cria protótipos ou componentes isolados e entrega relatório verificável.
- **Outros agentes — especialistas sob demanda:** pesquisa técnica, revisão de segurança, análise de compatibilidade, testes e produção de recursos gráficos.

Os papéis são responsabilidades de trabalho, não uma integração automática entre serviços. Cada agente só tem acesso ao repositório e às ferramentas que o usuário conectar explicitamente.

## Ciclo de trabalho

1. O coordenador registra a tarefa e seus critérios de aceite.
2. O agente lê `AGENTS.md` e a documentação vigente.
3. O agente trabalha em branch própria ou em uma cópia isolada.
4. O agente entrega mudanças pequenas, relatório e evidências de teste.
5. O coordenador revisa arquitetura, qualidade, segurança e compatibilidade.
6. Ajustes são solicitados quando necessário.
7. Só então a contribuição é integrada à linha principal.

## Regras de integração

- Uma tarefa por branch/PR.
- Não editar simultaneamente o mesmo arquivo sem combinar previamente.
- Não fazer merge automático sem revisão.
- Não considerar código gerado por IA correto apenas porque compila.
- Não adicionar dependências sem justificativa.
- Segredos nunca entram no Git, nem em exemplos com valores reais.
- Mudanças de arquitetura precisam de aprovação explícita do coordenador.

## Primeira atribuição sugerida ao Mistral

Criar a primeira versão do protótipo visual executável descrito na seção 7 de `AGENTS.md`, dentro de `prototype/`. Não modificar arquivos de configuração do Debian nem a lista de pacotes nesta tarefa.

O protótipo é uma demonstração visual local, não o desktop Linux final. Entregar os arquivos, instruções para abrir, testes realizados e limitações. Aguardar revisão do GPT-6 antes de assumir outra tarefa.

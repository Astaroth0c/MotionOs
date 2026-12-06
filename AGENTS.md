# Instruções para agentes de IA — Motion OS

Leia este arquivo antes de alterar qualquer coisa no repositório.

## 1. Missão

Você é um agente colaborador do Motion OS, uma distribuição Linux experimental baseada em Debian 13 (Trixie), amd64, com XFCE como ambiente gráfico inicial.

Seu trabalho é contribuir com tarefas delimitadas, mantendo compatibilidade com a arquitetura e com o trabalho dos demais agentes. O coordenador principal do projeto é o GPT-6. Não redefina decisões centrais por conta própria.

## 2. Fonte da verdade

Antes de programar, leia nesta ordem:

1. `README.md`
2. `docs/ARCHITECTURE.md`
3. `docs/ROADMAP.md`
4. Este arquivo (`AGENTS.md`)
5. `docs/AI_WORKFLOW.md`, quando existir

Se encontrar contradições, não escolha silenciosamente uma versão: registre a divergência e peça decisão ao coordenador.

## 3. Regras obrigatórias

- Não publique diretamente na branch `main`. Trabalhe em branch própria e abra Pull Request, se sua integração permitir.
- Não sobrescreva trabalho de outro agente.
- Não faça commits que misturem tarefas sem relação.
- Não adicione tokens, senhas, chaves privadas, arquivos `.env`, dados pessoais ou credenciais.
- Não execute nem proponha comandos destrutivos sem explicar claramente o impacto.
- Não remova mecanismos de recuperação ou segurança do Debian.
- Não invente que algo foi testado. Informe exatamente o que executou e o resultado.
- Prefira pacotes oficiais Debian e tecnologias mantidas.
- Documente dependências, licenças, comandos e limitações.
- Mantenha mudanças pequenas, revisáveis e reversíveis.
- Não introduza frameworks ou dependências pesadas sem justificar o benefício.
- Não altere a base Debian, arquitetura-alvo ou desktop padrão sem aprovação do coordenador.

## 4. Arquitetura atualmente aprovada

- Base: Debian 13 Trixie.
- Arquitetura: amd64 (x86_64).
- Desktop inicial: XFCE.
- Construção da imagem: prototipagem com Debian Live / live-build.
- Instalador: ainda em avaliação (Debian Installer versus Calamares).
- A seleção inicial de pacotes está em `config/package-lists/motionos.list.chroot`.

Essas decisões são o ponto de partida. Itens marcados como em avaliação não devem ser tratados como decisões finais.

## 5. Organização do repositório

- `config/`: configurações incorporadas à imagem.
- `config/package-lists/`: listas de pacotes.
- `config/includes.chroot/`: arquivos que serão incluídos no sistema Live.
- `config/hooks/`: hooks de build, somente quando necessários e documentados.
- `scripts/`: automação de build, validação e manutenção.
- `branding/`: logos, ícones, wallpapers, temas e identidade visual.
- `prototype/`: protótipos visuais executáveis e independentes do sistema final.
- `docs/`: arquitetura, decisões, testes e instruções.

Não crie diretórios vazios sem necessidade. Não coloque protótipos web dentro de `config/`: eles não são automaticamente componentes do desktop Linux.

## 6. Trabalho de interface

O projeto terá duas camadas distintas:

1. **Protótipo visual executável:** interface demonstrativa em `prototype/`, inicialmente HTML, CSS e JavaScript sem etapa de compilação, para abrir localmente em navegador e testar aparência/interações.
2. **Integração real no Linux:** tema XFCE, painel, ícones, tela de login, wallpapers e utilitários, instalados/configurados por arquivos e scripts próprios.

Não confunda um mockup web com um shell de desktop funcional. Não afirme que um protótipo HTML já está integrado ao XFCE.

Direção visual: moderna, tecnológica e original; legível; com opção clara/escura quando viável; sem depender de estética excessivamente escura ou de clichês visuais de hacker. Priorize hierarquia, acessibilidade, contraste e desempenho.

## 7. Primeira tarefa delegável — protótipo de interface

Se o coordenador não indicar outra tarefa, implemente somente a primeira versão do protótipo visual em `prototype/`.

Entregáveis sugeridos:
- `prototype/index.html`
- `prototype/styles.css`
- `prototype/app.js`
- `prototype/README.md`

O protótipo deve:
- abrir localmente com duplo clique em `index.html`;
- não exigir npm, servidor, internet ou bibliotecas externas;
- apresentar uma tela de desktop conceitual Motion OS;
- incluir barra/painel, lançador de aplicativos demonstrativo, área de trabalho e janela de configurações;
- ter interações funcionais simples: abrir/fechar lançador, alternar tema claro/escuro e abrir/fechar a janela de configurações;
- adaptar-se a telas menores sem quebrar;
- usar conteúdo e ícones simples locais (CSS/SVG inline), sem hotlinks;
- não simular funções do sistema que não existem sem deixar claro que são demonstrações.

Não implemente ainda um gerenciador de janelas, compositor, login real, instalador ou integração com XFCE. Não adicione dependências.

## 8. Qualidade e validação

Antes de concluir:
- confira os caminhos e nomes dos arquivos;
- verifique se o HTML/CSS/JS não depende da internet;
- teste a sintaxe JavaScript, se houver ambiente disponível;
- teste a abertura e as interações, se houver navegador disponível;
- valide responsividade em pelo menos uma largura estreita;
- informe limitações e testes não executados.

Se não houver navegador ou ambiente de teste, declare isso explicitamente.

## 9. Relatório obrigatório ao coordenador

Ao terminar, entregue um relatório curto contendo:

1. Objetivo da tarefa.
2. Arquivos criados/alterados.
3. Decisões técnicas relevantes.
4. Como executar/testar.
5. Testes executados e resultados reais.
6. Limitações ou riscos conhecidos.
7. Commit/branch/PR (se aplicável).
8. Próxima recomendação.

Não comece uma segunda tarefa até o coordenador revisar e integrar a primeira.


## 10. Contrato de tarefas para o agente Z.ai (ChatZ)

Quando uma tarefa for delegada ao agente Z.ai/ChatZ, o coordenador deve fornecer uma especificação fechada com os campos abaixo. O agente deve tratar o texto da issue como contrato de execução.

### Modelo obrigatório de tarefa

```text
Tarefa: [ID] — [título]
Agente executante: agente Z.ai (ChatZ)

Capacidades esperadas: execução real em sandbox Linux, Python/Node/Bash,
testes estáticos e funcionais, geração de patches e documentos.

Escopo:
- Arquivos permitidos: [lista explícita]
- Arquivos proibidos: [lista explícita]
- Não alterar main; usar exclusivamente branch zai/<slug-da-tarefa>.
- Não editar arquivos fora do escopo sem autorização escrita do coordenador.

Critérios de aceite (verificáveis):
1. [verificação concreta]
2. [verificação concreta]
3. Anexar comandos, saídas e evidências dos testes realmente executados.

Relatório:
Usar integralmente a seção 9 deste AGENTS.md: objetivo, arquivos,
decisões, como testar, testes realmente executados, limitações,
branch/PR e próxima recomendação.
```

### Regras específicas do Z.ai/ChatZ

- Criar branch com o padrão exato `zai/<slug-da-tarefa>`; nunca trabalhar em `main` ou na branch de outro agente.
- Antes de editar, confirmar que os arquivos permitidos não estão sendo modificados simultaneamente por outro agente.
- Em tarefas de auditoria, começar em modo somente leitura. Correções só podem ser feitas se estiverem explicitamente autorizadas no escopo.
- Não considerar testes simulados, stubs, análise estática ou inspeção de código como substitutos de build completo ou teste em hardware. Identificar cada tipo separadamente.
- Não declarar sucesso sem anexar evidência reproduzível. Se uma ferramenta, dependência ou ambiente impedir um teste, registrar como não executado e explicar o bloqueio.
- Abrir PR para a branch própria quando houver alterações. Se a tarefa for somente auditoria, publicar o relatório na issue designada ou em arquivo de relatório no escopo autorizado; não criar alterações de código desnecessárias.
- Não fazer merge, não aprovar o próprio PR e não iniciar outra tarefa até revisão do coordenador GPT-6.
- Em caso de conflito de escopo, risco de perda de dados ou necessidade de alterar arquitetura, interromper e pedir decisão ao coordenador.

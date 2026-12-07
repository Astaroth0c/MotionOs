# Protótipo visual — Motion OS

Protótipo executável da interface conceitual do Motion OS. É uma **demonstração visual local**, não o desktop Linux final e não está integrado ao XFCE.

## Como abrir

Abra `index.html` com duplo clique em qualquer navegador moderno. Não requer npm, servidor, internet nem bibliotecas externas.

## O que está implementado

- Tela de desktop conceitual com painel inferior, ícones de área de trabalho e papel de parede em gradiente.
- Lançador de aplicativos (botão **Motion** no painel): abre/fecha por clique, tecla `Esc` ou clique fora.
- Janela de **Configurações**: abre pelo lançador ou pelo ícone da área de trabalho; fecha por botão ou `Esc`.
- Alternância de tema claro/escuro, pelo painel ou dentro de Configurações; a escolha persiste em `localStorage` quando disponível.
- Relógio no painel, atualizado pelo navegador.
- Itens de lançador não implementados (Arquivos, Terminal, Navegador, Editor, Multimídia) exibem um aviso claro de que são demonstrações.

## Estrutura

- `index.html` — marcação da interface, ícones em SVG inline.
- `styles.css` — temas via variáveis CSS, layout responsivo.
- `app.js` — interações (lançador, janela, tema, relógio, avisos), sem dependências.

## Limitações conhecidas

- Nenhuma função de sistema operacional real é simulada: os itens não implementados apenas informam que são demonstração.
- Sem gerenciador de janelas: a janela de Configurações não pode ser movida ou redimensionada.
- `localStorage` pode estar indisponível em alguns contextos (ex.: `file://` com restrições); nesse caso o tema não persiste, mas funciona na sessão.

## Testes executados

Validação de sintaxe JavaScript executada com `node --check`; simulação de DOM e das interações executada com `jsdom` (ambiente de teste local, fora do repositório). Teste visual em navegador real não foi executado neste ambiente — declarado conforme exigido por `AGENTS.md` seção 8.

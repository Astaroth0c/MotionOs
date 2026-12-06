# Plano de construção da ISO Motion OS

## Estratégia

Construir uma imagem Live Debian 13 Trixie amd64, reproduzível por scripts e CI. O primeiro objetivo não é um instalador final: é uma ISO Live que inicie no Positivo Atom x5-Z8350 e permita validar o hardware. O instalador só entra depois de o boot Live e os dispositivos básicos estarem comprovados.

## Pipeline planejado

1. Configurar o projeto com `live-build` para Debian Trixie e arquitetura amd64.
2. Incluir XFCE, LightDM, NetworkManager, firmware não livre necessário ao hardware suportado e ferramentas de diagnóstico.
3. Adicionar personalização Motion OS por arquivos versionados em `config/includes.chroot/` e hooks idempotentes.
4. Construir primeiro a ISO amd64 padrão e validar sua estrutura.
5. Gerar/adicionar GRUB EFI IA32 a partir dos pacotes Debian Trixie (`grub-efi-ia32-bin`) ou método equivalente auditável.
6. Injetar `EFI/BOOT/BOOTIA32.EFI` na partição/imagem EFI do ISO híbrido, preservando o boot UEFI x64 e a inicialização BIOS/Legacy se suportada.
7. Validar a imagem com ferramentas como `xorriso`, inspeção da ESP e hashes SHA256.
8. Publicar artefato de teste em GitHub Actions; não chamar de release estável.
9. O testador baixa o artefato, grava em USB e executa o protocolo de validação no hardware físico.
10. Corrigir, reconstruir e registrar resultados por versão.

## Observações técnicas importantes

- A arquitetura do processador (amd64) não determina a arquitetura do firmware UEFI.
- UEFI IA32 exige um executável EFI de 32 bits, normalmente `BOOTIA32.EFI`; o kernel Linux continua amd64.
- Em ISO híbrido gravado em modo raw/DD, o firmware lê a partição EFI do ISO. Portanto, adicionar o arquivo somente ao diretório `EFI/BOOT` do sistema de arquivos ISO pode não ser suficiente: a imagem EFI FAT também precisa conter o carregador.
- O pacote Debian `grub-efi-ia32-bin` existe na suíte Trixie, mas a integração exata com o fluxo live-build precisa ser implementada e validada.
- Não assumir que um script externo de patch é seguro ou compatível sem revisar código, licença, dependências e resultado.
- Secure Boot fica fora do escopo da primeira prova de conceito, mantendo a configuração do firmware inalterada.

## Automação e artefatos

A CI deverá:
- rodar em ambiente Debian compatível;
- instalar dependências de build;
- executar o live-build de forma limpa;
- aplicar o patch IA32 de forma reproduzível;
- verificar presença de boot IA32 e x64 na mídia final;
- gerar SHA256SUMS;
- armazenar ISO e logs como artefatos de teste.

A CI não deve publicar automaticamente uma ISO como estável nem executar ações destrutivas em hardware.

## Critérios para chamar de primeira ISO de teste

- build concluído sem erro;
- ISO e SHA256 gerados;
- boot IA32 e x64 verificados na imagem EFI;
- boot x64 preservado;
- teste em VM realizado quando viável;
- protocolo de teste físico documentado.

O sucesso no notebook Positivo só será declarado após o testador confirmar boot e sessão Live reais.

## Fora do primeiro ciclo

- instalador para disco;
- atualização OTA;
- Secure Boot;
- suporte universal a todos os dispositivos Atom;
- promessa de compatibilidade com todo hardware.

Esses itens dependem dos resultados da primeira ISO.

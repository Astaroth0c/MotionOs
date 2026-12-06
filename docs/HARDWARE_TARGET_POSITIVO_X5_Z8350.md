# Primeiro hardware-alvo: Positivo com Intel Atom x5-Z8350

## Objetivo

O primeiro equipamento físico de validação do Motion OS será o notebook Positivo equipado com Intel Atom x5-Z8350 (Cherry Trail). A imagem inicial será construída para executar nesse equipamento, sem abandonar a arquitetura amd64.

## Perfil conhecido

- CPU: Intel Atom x5-Z8350, x86_64.
- Firmware: AMI Aptio, interface UEFI.
- Sintoma observado: o firmware reconhece o pendrive SanDisk; ao selecionar a entrada UEFI, a tela permanece preta antes de iniciar o sistema.
- Secure Boot: desativado nas configurações observadas.
- Fast Boot: desativado nas configurações observadas.
- Modo Legacy/CSM: não foi localizado nas telas observadas.
- RAM, modelo exato do equipamento, controlador eMMC, GPU/firmware e arquitetura UEFI: ainda precisam ser confirmados por inventário, não presumidos.

## Hipótese prioritária

O equipamento pode usar firmware UEFI IA32 (32 bits) apesar de possuir CPU x86_64. Isso é comum em alguns dispositivos Cherry Trail, mas ainda não foi comprovado neste Positivo.

Se confirmado, o firmware precisa iniciar um executável EFI IA32, normalmente `EFI/BOOT/BOOTIA32.EFI`. Esse GRUB IA32 pode então carregar o kernel Linux amd64. Não se deve confundir a arquitetura do firmware com a arquitetura do sistema operacional.

## Requisitos do primeiro ISO

1. Sistema e kernel Debian amd64.
2. Ambiente Live XFCE enxuto.
3. Caminho de boot UEFI x64 preservado.
4. Caminho de boot UEFI IA32 adicionado e testado.
5. O arquivo IA32 precisa estar presente na estrutura de boot que o firmware realmente lê, inclusive na imagem EFI FAT usada pelo ISO híbrido; copiar apenas para uma pasta visível dentro do ISO pode não bastar quando a mídia é gravada em modo raw/DD.
6. Secure Boot não é requisito para a primeira prova de conceito; não alterar chaves do firmware.
7. Não formatar nem instalar no armazenamento interno durante o teste inicial.

## Critérios de sucesso no Positivo

- O firmware inicia o GRUB IA32 a partir do USB.
- O menu Live aparece.
- O kernel amd64 inicia.
- O desktop XFCE abre em resolução utilizável.
- Teclado, touchpad, vídeo, rede Wi-Fi, áudio e armazenamento são inventariados e testados.
- A sessão Live permanece estável por pelo menos 20 minutos.
- Só depois desses testes avaliar instalador e instalação no armazenamento interno.

## Diagnóstico obrigatório se falhar

Registrar exatamente a última etapa visível e, quando possível, fotos/vídeo, modelo de BIOS, RAM e saídas de inventário. Distinguir falha de firmware/GRUB, kernel, vídeo, initramfs, rede e armazenamento. Não concluir que a CPU é incompatível só porque o bootloader não iniciou.

## Segurança

- O primeiro teste deve ser Live, sem particionar ou instalar no disco interno.
- Fazer backup dos dados antes de qualquer instalação futura.
- Nunca pedir nem armazenar tokens, senhas ou dados pessoais no repositório.

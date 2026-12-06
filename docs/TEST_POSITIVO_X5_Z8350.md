# Protocolo de teste físico — Positivo Atom x5-Z8350

Procedimento para o testador validar a ISO Live no hardware-alvo. Baseado em
`docs/HARDWARE_TARGET_POSITIVO_X5_Z8350.md`. **Nenhum passo formata, particiona
ou instala no armazenamento interno.** A primeira prova é 100% Live, em RAM.

## 0. Obter a ISO

1. Baixe o artefato `motionos-live-test` da execução bem-sucedida do workflow
   `build-live-iso` (aba Actions do repositório). Use apenas builds com todas
   as verificações passando.
2. Confira o SHA256 contra o `SHA256SUMS` incluído no artefato:
   - Linux: `sha256sum -c SHA256SUMS`
   - Windows (PowerShell): `Get-FileHash <arquivo>.iso -Algorithm SHA256`
3. Se o hash não bater, **não use** a mídia — refaça o download.

## 1. Gravar o USB (modo raw/DD obrigatório)

- **Linux:** `sudo dd if=<arquivo>.iso of=/dev/sdX bs=4M status=progress conv=fsync`
  (substitua `/dev/sdX` pelo pendrive inteiro, não por uma partição).
- **Windows:** Rufus em modo *DD image* (não usar modo ISO9660), ou balenaEtcher.
- USB de 4 GB ou mais; os dados do pendrive serão apagados.

## 2. Preparar o notebook

1. Backup de dados do equipamento, por precaução.
2. Confirmar no setup do firmware: Secure Boot **desativado**, Fast Boot **desativado**
   (conforme observado no hardware-alvo).
3. Pendrive gravado conectado; ligar com a tecla de menu de boot (varre F7/F9/F11/F12/Esc
   conforme o modelo — registrar qual funcionou).

## 3. Boot e sessão Live

1. Selecionar a entrada **UEFI** do pendrive no menu de boot.
2. Critério: o menu GRUB deve aparecer. Se a tela ficar preta sem GRUB, registrar
   exatamente isso (é o sintoma original do hardware-alvo — ver diagnóstico).
3. Entrar na opção Live padrão.
4. Critérios de sucesso (registrar cada um com foto):
   - kernel amd64 inicia;
   - desktop XFCE abre em resolução utilizável;
   - sessão estável por **pelo menos 20 minutos**.

## 4. Inventário obrigatório (coletar e anexar ao relatório)

Abrir terminal e executar, salvando a saída completa:

```sh
uname -a
lscpu
lspci -nn
lsusb
free -h
lsblk
dmesg > dmesg.txt
ip a
rfkill list
aplay -l
```

Itens a validar manualmente: teclado, touchpad, vídeo (resolução), Wi-Fi
(conectar a uma rede), áudio (tocar um som), armazenamento interno visível
(sem montar/modificar).

## 5. Diagnóstico obrigatório se falhar

Registrar a última etapa visível (fotos/vídeo) e distinguir a camada da falha:

- menu GRUB não aparece → firmware/bootloader (anotar modelo da BIOS via setup);
- GRUB aparece, kernel não inicia → kernel/initramfs (tirar foto da mensagem);
- kernel inicia, sem vídeo → driver/firmware de vídeo;
- sem Wi-Fi → firmware (anexar saída de `dmesg | grep -i firmware`);
- travamento → tempo até travar e última ação.

**Não concluir que a CPU é incompatível só porque o bootloader não iniciou.**
A hipótese atual é firmware UEFI IA32; a ISO de teste já carrega `BOOTIA32.EFI`
na partição EFI (verificado pelo CI).

## 6. Relatório

Registrar: resultado por critério do item 3, saídas do inventário (item 4),
modelo exato do equipamento/BIOS/RAM observados, e hash da ISO usada. Anexar
ao issue correspondente. Sucesso no hardware só é declarado com essa evidência.

## Fora do escopo deste teste

Instalar no disco, particionar, Secure Boot, atualização OTA, e qualquer
promessa de compatibilidade com outros dispositivos.

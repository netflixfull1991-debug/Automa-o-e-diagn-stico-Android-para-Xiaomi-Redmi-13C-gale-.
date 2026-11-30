# Redmi 13C (gale) — diagnóstico ADB/Fastboot

Repositório de diagnóstico **não destrutivo** para Windows e Linux. O objetivo é verificar ferramentas, conexão USB e informações que o aparelho disponibiliza em modo ADB/Fastboot.

> Estado relatado no início: Xiaomi Redmi 13C, codinome esperado `gale`, variante global `MIXM`, plataforma MediaTek MT6768, `fastboot getvar unlocked` retornando `unlocked: no`. O aparelho reinicia durante a configuração inicial. Confirme modelo, variante e build no próprio dispositivo ou documentação do fabricante antes de qualquer recuperação.

## Escopo

- Verificar presença e versão de ADB/Fastboot.
- Listar dispositivos detectados em ADB e Fastboot.
- Consultar `product` e `unlocked` em Fastboot (somente leitura).
- Gerar relatório local opcional.

Este projeto **não** desbloqueia bootloader, não contorna autenticação Xiaomi/MediaTek e não executa flash, erase, format, lock, unlock ou gravação de partições.

## Estrutura

```text
.
├── README.md
├── .gitignore
├── windows/diagnose.ps1
└── linux/diagnose.sh
```

## Pré-requisitos

Instale Android SDK Platform-Tools de fonte oficial: https://developer.android.com/tools/releases/platform-tools

- Windows: adicione a pasta `platform-tools` ao PATH ou execute o script no PowerShell com as ferramentas no PATH.
- Linux: instale Platform-Tools e configure as permissões USB/udev da distribuição.
- ADB exige depuração USB ativa e autorização RSA no aparelho. Durante a configuração inicial, isso pode não ser possível.

## Execução

### Windows (PowerShell)

```powershell
Set-ExecutionPolicy -Scope Process Bypass
.\windows\diagnose.ps1
```

Salvar relatório:

```powershell
.\windows\diagnose.ps1 -ReportPath .\diagnostico-local.txt
```

### Linux

```bash
chmod +x linux/diagnose.sh
./linux/diagnose.sh
```

Salvar relatório:

```bash
./linux/diagnose.sh diagnostico-local.txt
```

Revise relatórios antes de compartilhar: eles podem conter o serial do dispositivo.

## Interpretação

- ADB mostra `device`: interface ADB autorizada.
- ADB mostra `unauthorized`: é necessária confirmação RSA na tela, se o sistema permitir.
- Fastboot lista um serial: o computador reconheceu a interface Fastboot.
- `unlocked: no`: bootloader bloqueado.
- Se `product` não corresponder ao codinome/modelo esperado, interrompa e investigue. Não escolha firmware apenas pelo nome do arquivo.

## Limites técnicos

### Bootloader bloqueado

Com `unlocked: no`, o bootloader normalmente rejeita gravações não autorizadas. Scripts de diagnóstico não podem alterar esse estado. O desbloqueio depende do fluxo oficial da Xiaomi aplicável ao modelo, conta, região e política vigente; pode exigir associação de conta, rede, autorização e confirmação manual, e pode apagar os dados.

Não use comandos aleatórios de desbloqueio nem arquivos de autenticação/Download Agent de procedência incerta.

### Reinicialização durante a configuração inicial

Pode decorrer de software, atualização incompleta, incompatibilidade de firmware, falha de armazenamento, alimentação/bateria, botão preso ou outro defeito. O reinício, isoladamente, não comprova corrupção da ROM.

Automatizável: detecção ADB/Fastboot quando as interfaces estão disponíveis, coleta de propriedades permitidas, registro de desconexões e logs ADB quando o Android inicializa e autoriza ADB.

Exige intervenção manual ou ferramenta apropriada: aceitar autorização RSA, entrar em Recovery/Fastboot, validar pacote e variante, autorizar eventual desbloqueio e executar procedimentos oficiais de recuperação. Diagnóstico de bateria, botão, placa e armazenamento pode exigir assistência técnica.

### MediaTek / BROM

O chipset MediaTek não implica que qualquer ferramenta BROM possa gravar o aparelho. Operações de baixo nível podem exigir autenticação e arquivos específicos do fabricante. Este projeto não automatiza nem orienta a contornar essas proteções.

## Segurança do repositório

- Nunca publique `adbkey`, tokens, cookies, senhas, backups, dumps, logs com dados pessoais, IMEI ou números de série.
- Não versione ROMs, firmware, arquivos DA/auth, scatter ou imagens de partição.
- Não publique relatórios sem revisar e remover identificadores.
- Baixe ferramentas e firmware apenas de fontes confiáveis e valide modelo, região e hash quando disponível.

## Referências oficiais

- Platform-Tools: https://developer.android.com/tools/releases/platform-tools
- ADB: https://developer.android.com/tools/adb
- Android flashing: https://source.android.com/docs/setup/build/flash

# Instalar o NotepadNext (fork de Nicholas) num Mac

Requisitos: Mac com Apple Silicon (M1 ou mais novo), macOS 13+ (o Meeting Assistant pede macOS 15+).

## Jeito mais rápido (Terminal)

```bash
curl -fsSL https://raw.githubusercontent.com/nickaraujo-sudo/NotepadNext/notepadnext-v0.3/scripts/instalar-mac.sh | bash
```

Baixa a última versão, instala o app em `/Applications` e o `voicelab` (gravação e transcrição do
Meeting Assistant). Pode pedir a senha do Mac para o `voicelab`.

## Pelo zip

1. Baixe `NotepadNext-mac.zip` em <https://github.com/nickaraujo-sudo/NotepadNext/releases/tag/mac-latest>.
2. Descompacte e, no Terminal, rode `./instalar.sh` de dentro da pasta.

## De onde vem o zip

O branch `notepadnext-v0.3` é a fonte única do app. Para gerar e publicar uma nova versão,
no Mac de desenvolvimento:

```bash
cd ~/NotepadNext && git pull
./scripts/empacotar-mac.sh --publicar
```

O script compila o app e o `voicelab`, monta o zip e substitui o da release `mac-latest`.
O arquivo `VERSAO.txt` dentro do zip diz de qual commit ele veio. (Também existe o workflow
manual `.github/workflows/mac-release.yml`, que faz o mesmo nos Macs do GitHub quando há fila.)

## Primeira gravação

Na primeira reunião gravada, o macOS pede acesso ao **Microfone** e à **Gravação de Tela e Áudio do
Sistema**. Os modelos de transcrição (~3 GB) são baixados automaticamente na primeira vez.

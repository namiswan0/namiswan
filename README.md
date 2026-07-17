# namiswan — Vault Obsidian + Claude + VSCode

Repository configurato come **vault Obsidian**, editabile in **VSCode** e con **Claude** (Claude Code).

## Avvio rapido
1. Clona il repo e apri la cartella:
   - in **Obsidian**: *Open folder as vault* → seleziona questa cartella;
   - in **VSCode**: *Open Folder* → seleziona questa cartella (`code .`).
2. In VSCode installa l'estensione **Claude Code** (già suggerita in `.vscode/extensions.json`).
3. Leggi la guida completa: **[GUIDA-Obsidian-Claude-VSCode.md](GUIDA-Obsidian-Claude-VSCode.md)**.

## Struttura
| Cartella | Uso |
|---|---|
| `00-Inbox/` | appunti veloci da sistemare |
| `10-Note/` | note permanenti |
| `20-Progetti/` | progetti |
| `90-Template/` | modelli riutilizzabili |
| `99-Archivio/` | materiale vecchio |
| `esempi-config/` | esempio config MCP per Obsidian (Modo B) |

## Collegare Claude (3 modi, dettagli nella guida)
- **A** — Claude Code in VSCode (consigliato, già pronto).
- **B** — MCP + plugin *Local REST API* (vedi `esempi-config/`).
- **C** — plugin AI dentro Obsidian con API key Anthropic.

## Git
`git pull` → lavora → `git add -A && git commit -m "..."` → `git push`.
I file di cache di Obsidian e i segreti sono esclusi via `.gitignore`.

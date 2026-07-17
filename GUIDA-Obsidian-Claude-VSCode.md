# 📚 Guida completa: Obsidian + Claude + VSCode

> Guida passo-passo per installare Obsidian, configurarlo, capire cosa puoi farci
> e collegarlo a **Claude** e a **VSCode**. Scritta in italiano, pensata per chi parte da zero.

Questo file è anche una **nota Obsidian**: se apri questa cartella come vault, potrai leggerlo
direttamente dentro Obsidian.

---

## 0. In due parole: come funziona tutto insieme

- **Obsidian** = un'app che trasforma una cartella di file `.md` (Markdown) in un secondo cervello:
  note collegate tra loro, con grafo, tag, ricerca, ecc. **I tuoi dati restano file sul tuo PC.**
- **VSCode** = l'editor dove Claude Code lavora sui file. Siccome un vault Obsidian è solo una
  cartella di file di testo, VSCode e Obsidian possono lavorare **sulla stessa cartella**.
- **Claude** = può leggere/scrivere le tue note in 3 modi diversi (vedi §6). Il modo principale,
  già configurato in questo repository, è **Claude Code dentro VSCode**.

```
        ┌────────────┐        stessa cartella        ┌────────────┐
        │  Obsidian  │  ◄───────( vault )───────►     │   VSCode   │
        │ (leggi/    │      file .md sul disco        │ + Claude   │
        │  scrivi)   │                                │   Code     │
        └────────────┘                                └─────┬──────┘
                                                            │
                                                     Claude modifica le note
```

> 💡 **Concetto chiave:** un vault Obsidian NON è un database magico. È **una normale cartella**.
> Questo repository (`namiswan`) è già strutturato per essere quel vault.

---

## 1. Installare Obsidian

Obsidian è **gratuito** per uso personale. Scaricalo dal sito ufficiale: <https://obsidian.md>

### Windows
1. Vai su <https://obsidian.md> → **Download** → scarica l'`.exe`.
2. Esegui l'installer e segui le istruzioni (installa per l'utente corrente).
3. Alternativa da terminale: `winget install Obsidian.Obsidian`

### macOS
1. Scarica il `.dmg` da <https://obsidian.md>, trascina Obsidian in **Applicazioni**.
2. Alternativa con Homebrew: `brew install --cask obsidian`

### Linux
- **AppImage**: scarica il file `.AppImage`, rendilo eseguibile (`chmod +x Obsidian-*.AppImage`) e avvialo.
- **Flatpak**: `flatpak install flathub md.obsidian.Obsidian`
- **Snap**: `snap install obsidian --classic`

### Mobile (iOS / Android)
- Cerca **"Obsidian"** su App Store / Google Play. Utile per consultare le note in mobilità
  (la sincronizzazione la vediamo al §8).

---

## 2. Creare o aprire il vault

Un **vault** è semplicemente la cartella che contiene le tue note.

### Opzione consigliata: usa QUESTO repository come vault
1. Assicurati di avere il repository clonato sul tuo PC (vedi §7 per Git/VSCode).
2. Apri Obsidian → **Open folder as vault** → seleziona la cartella `namiswan`.
3. Obsidian creerà una sottocartella nascosta `.obsidian/` con le sue impostazioni. È normale.

### Struttura di cartelle già pronta in questo vault
```
namiswan/
├── 00-Inbox/       → note veloci "buttate dentro", da sistemare dopo
├── 10-Note/        → note permanenti / conoscenza
├── 20-Progetti/    → una cartella o nota per progetto
├── 90-Template/    → modelli riutilizzabili (vedi §4)
├── 99-Archivio/    → roba vecchia che non vuoi cancellare
├── GUIDA-Obsidian-Claude-VSCode.md  → questo file
└── .obsidian/      → impostazioni di Obsidian (gestite dall'app)
```

> Non sei obbligato a seguire questa struttura: è solo un punto di partenza ordinato.

---

## 3. Configurazione base consigliata

Apri Obsidian → **Settings** (icona ingranaggio in basso a sinistra).

### Aspetto ed editor
- **Appearance** → scegli tema chiaro/scuro; puoi installare temi della community.
- **Editor** → attiva **"Show line numbers"** se vuoi; **"Readable line length"** per righe non troppo larghe.
- **Editor → Default editing mode**: "Live Preview" (vedi il Markdown formattato mentre scrivi).

### Plugin CORE (già dentro Obsidian, basta attivarli)
Settings → **Core plugins**. Consigliati da attivare:
- **Backlinks** e **Outgoing links** → vedi cosa punta a una nota e cosa la nota cita.
- **Graph view** → il grafo delle connessioni tra note.
- **Templates** → inserire modelli (vedi §4).
- **Daily notes** → una nota al giorno (diario / log).
- **Command palette** → `Ctrl/Cmd + P`, il comando più utile di tutti.
- **Quick switcher** → `Ctrl/Cmd + O`, salta a qualsiasi nota digitandone il nome.
- **Canvas** → lavagna visuale infinita.
- **Bookmarks** → salva note/ricerche preferite.

---

## 4. Cosa puoi fare con Obsidian (le funzioni principali)

### 4.1 Collegamenti tra note `[[...]]`
Il cuore di Obsidian. In una nota scrivi:
```
Vedi anche [[Nome di un'altra nota]]
```
Digitando `[[` Obsidian ti suggerisce le note esistenti. Se la nota non esiste, cliccando il link
la crea. Così costruisci una rete di conoscenza collegata.

### 4.2 Graph view (il grafo)
Mostra visivamente tutte le note come pallini collegati dai link. Utile per vedere "cluster" di
argomenti e note isolate da collegare.

### 4.3 Tag `#argomento`
Scrivi `#idea`, `#todo`, `#lavoro` ovunque nel testo per categorizzare. Poi filtri per tag dalla ricerca.

### 4.4 Ricerca potente
`Ctrl/Cmd + Shift + F` cerca in tutto il vault. Supporta operatori: `tag:#todo`, `path:20-Progetti`,
`file:`, `line:`, virgolette per frasi esatte.

### 4.5 Template (modelli)
Nella cartella `90-Template/` metti file modello (es. "Nota progetto", "Riunione"). Con il core plugin
**Templates** li inserisci con un comando. Puoi usare variabili come `{{date}}` e `{{title}}`.
👉 In `90-Template/` trovi già un esempio: `Template - Nota.md`.

### 4.6 Canvas
Lavagna infinita dove trascini note, immagini, riquadri e li colleghi con frecce. Ottimo per brainstorming
e mappe mentali. File → New canvas.

### 4.7 Callout, checklist, tabelle (Markdown)
- Checklist: `- [ ] da fare` / `- [x] fatto`
- Callout:
  ```
  > [!note] Titolo
  > Testo del riquadro
  ```
- Tabelle, immagini `![[immagine.png]]`, embed di altre note `![[Nota]]`.

### 4.8 Plugin della community (opzionali, molto potenti)
Settings → **Community plugins** → "Turn on" → **Browse**. Consigliati:
- **Dataview** → interroga le note come un database (liste automatiche, tabelle da metadati).
- **Templater** → template avanzati con logica/script.
- **Calendar** → vista calendario delle daily notes.
- **Excalidraw** → disegni e schemi a mano libera.
- **Style Settings** → personalizzi temi in dettaglio.

> ⚠️ I plugin community sono di terze parti: installa solo quelli che ti servono e con molte installazioni.

---

## 5. Collegare Obsidian a VSCode

Poiché il vault è una cartella di file, VSCode e Obsidian coesistono senza conflitti.

1. **Apri la cartella in VSCode**: `File → Open Folder` → seleziona `namiswan`.
   Da terminale, dentro la cartella: `code .`
2. **Estensioni consigliate** (in questo repo sono già suggerite in `.vscode/extensions.json`):
   - **Claude Code** (`anthropic.claude-code`) → per far lavorare Claude sulle note.
   - Utili extra per Markdown: *Markdown All in One*, *markdownlint*, *Foam* (link `[[wiki]]` in VSCode).
3. **Impostazioni già configurate** in `.vscode/settings.json`: format on save, `git.autofetch`,
   apertura automatica del diff di Claude, ecc.
4. **Attenzione ai salvataggi doppi**: se modifichi la stessa nota contemporaneamente in Obsidian e in
   VSCode, l'ultimo che salva vince. Regola pratica: **una nota alla volta in un solo programma**.
   Obsidian ricarica automaticamente i file cambiati "da fuori".

---

## 6. Collegare Obsidian a Claude (3 modi)

Ci sono tre strade, dalla più semplice alla più integrata. Puoi anche usarne più di una.

### ✅ Modo A — Claude Code dentro VSCode (consigliato, già configurato)
Claude modifica le note come farebbe con qualsiasi file di codice.

1. Installa l'estensione **Claude Code** in VSCode (vedi §5).
2. Apri la cartella `namiswan` in VSCode.
3. Apri Claude Code e chiedi in linguaggio naturale, per esempio:
   - *"Crea in `10-Note/` una nota che riassume l'argomento X con link alle note correlate."*
   - *"Leggi tutte le note in `20-Progetti/` e fammi un indice."*
   - *"Trasforma gli appunti in `00-Inbox/` in note ordinate e aggiungi i tag giusti."*
4. Claude scrive/aggiorna i file `.md`; tu li vedi comparire aggiornati in Obsidian in tempo reale.

**Pro:** zero configurazione extra, funziona offline sul filesystem, versioni con Git.
**Contro:** Claude lavora sui file, non "dentro" l'app Obsidian (niente accesso a funzioni live dell'app).

### 🔌 Modo B — MCP + Local REST API (Claude lavora sul vault "vivo")
Fa parlare Claude con l'app Obsidian mentre è aperta, tramite un **server MCP**.

1. In Obsidian: Settings → **Community plugins** → installa e attiva **"Local REST API"**.
2. Nelle impostazioni del plugin, copia la **API Key** e annota la porta (di default `27124` in HTTPS).
3. Configura un server MCP per Obsidian nel tuo client Claude. Esempio di blocco da aggiungere a
   un file di configurazione MCP (vedi `esempi-config/mcp-obsidian.example.json` in questo repo):
   ```json
   {
     "mcpServers": {
       "obsidian": {
         "command": "npx",
         "args": ["-y", "mcp-obsidian"],
         "env": {
           "OBSIDIAN_API_KEY": "LA_TUA_API_KEY",
           "OBSIDIAN_HOST": "127.0.0.1",
           "OBSIDIAN_PORT": "27124"
         }
       }
     }
   }
   ```
4. Con Obsidian aperto, Claude potrà cercare/leggere/scrivere note tramite l'API dell'app.

**Pro:** integrazione "live" con l'app.
**Contro:** più da configurare; richiede Obsidian aperto e il plugin attivo.
> 🔐 La API Key dà accesso al vault: **non committarla mai** su Git (vedi `.gitignore`).

### 🤖 Modo C — Un plugin AI dentro Obsidian (chat/scrittura nell'app)
Se vuoi l'assistente AI **direttamente nell'editor di Obsidian**:

1. Ottieni una **API key Anthropic** da <https://console.anthropic.com> (richiede account e credito).
2. In Obsidian → Community plugins → installa un plugin AI, ad esempio **Copilot** o **Smart Composer**.
3. Nelle impostazioni del plugin scegli provider **Anthropic** e incolla la tua API key; seleziona un
   modello Claude aggiornato (es. Claude Opus 4.8 o Sonnet 5).
4. Ora hai chat e generazione testo dentro Obsidian, con contesto dalle tue note.

**Pro:** tutto dentro Obsidian, comodo per scrivere.
**Contro:** consumo a consumo (API a pagamento); è un plugin di terze parti.

| | Dove lavora | Config | Costo | Quando usarlo |
|---|---|---|---|---|
| **A. Claude Code + VSCode** | sui file | minima (già fatta) | incluso nel piano Claude Code | uso quotidiano, riordino, generazione note |
| **B. MCP + Local REST API** | nell'app viva | media | come A | quando vuoi che Claude usi l'app aperta |
| **C. Plugin AI in Obsidian** | dentro Obsidian | media | API Anthropic a consumo | scrivere/chattare senza uscire da Obsidian |

---

## 7. Git, backup e VSCode (procedura corretta)

Questo vault è un repository Git: hai **cronologia e backup gratis**.

Routine consigliata (da VSCode o terminale, dentro la cartella):
```bash
git pull                 # prendi le ultime modifiche prima di iniziare
# ...lavori sulle note (in Obsidian, VSCode o con Claude)...
git add -A
git commit -m "Aggiorno note del giorno"
git push
```
- In VSCode puoi fare tutto dal pannello **Source Control** (icona rami a sinistra).
- `.gitignore` esclude i file di cache di Obsidian (`.obsidian/workspace*`) per evitare rumore.
- **Backup extra:** puoi anche usare **Obsidian Sync** (servizio a pagamento ufficiale) o mettere il
  vault in una cartella cloud (Drive/Dropbox) — ma **non mescolare** Obsidian Sync e cloud sync sulla
  stessa cartella, per evitare conflitti.

---

## 8. Sincronizzare col mobile (opzionale)

Tre strade principali:
1. **Git** (con app tipo *Obsidian Git* su desktop + un client Git su mobile) — gratis ma più tecnico.
2. **Obsidian Sync** — servizio ufficiale a pagamento, semplice e cifrato, multi-dispositivo.
3. **Cartella cloud** (iCloud/Drive/Dropbox) — semplice ma può creare conflitti se modifichi da più
   dispositivi contemporaneamente.

---

## 9. Procedura completa consigliata (riepilogo pratico)

1. **Installa** Obsidian (§1) e **VSCode** con l'estensione Claude Code (§5).
2. **Clona** il repository sul PC e **aprilo come vault** in Obsidian (§2) e come cartella in VSCode.
3. **Attiva i core plugin** utili (§3) e, se vuoi, qualche community plugin (§4.8).
4. **Scegli come collegare Claude** (§6): parti dal **Modo A** (già pronto).
5. **Lavora**: scrivi note in Obsidian, chiedi a Claude in VSCode di riordinarle/generarle,
   collega le note con `[[...]]` e tag `#`.
6. **Salva su Git** ogni sessione (§7): `pull → lavora → commit → push`.

---

## 10. Problemi comuni

- **Obsidian non vede le modifiche fatte da Claude/VSCode** → dovrebbe ricaricare da solo; se no,
  clicca su un'altra nota e torna indietro, o riavvia Obsidian.
- **Conflitti di modifica** → non editare la stessa nota in due app insieme; per Git, risolvi i
  conflitti dal pannello Source Control di VSCode.
- **Plugin Local REST API non risponde** → verifica che Obsidian sia aperto, il plugin attivo, la
  porta e la API key corrette; su HTTPS potresti dover accettare il certificato locale.
- **API key Anthropic non funziona (Modo C)** → controlla di avere credito sul tuo account
  <https://console.anthropic.com> e di aver scelto un modello valido.

---

### Link utili
- Sito Obsidian: <https://obsidian.md>
- Documentazione Obsidian: <https://help.obsidian.md>
- Claude Code: <https://claude.com/claude-code>
- Console Anthropic (API key): <https://console.anthropic.com>

Buon lavoro! Questo vault è pronto: apri Obsidian, apri VSCode, e inizia a scrivere. 🚀

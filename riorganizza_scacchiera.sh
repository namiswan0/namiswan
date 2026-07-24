#!/bin/bash
#
# riorganizza_scacchiera.sh
# ------------------------------------------------------------------------------
# Riorganizza la cartella "SCACCHIERA GLOBALE" sincronizzata da Google Drive per
# Desktop, lavorando SUL FILESYSTEM LOCALE. Drive per Desktop propaga tutto al
# cloud.
#
# USO:
#   1) SIMULAZIONE (default, non tocca nulla, stampa e salva il piano):
#        ./riorganizza_scacchiera.sh "/percorso/della/SCACCHIERA GLOBALE"
#   2) APPLICA DAVVERO (dopo aver controllato la simulazione):
#        ./riorganizza_scacchiera.sh "/percorso/della/SCACCHIERA GLOBALE" --apply
#
#   Opzioni:
#     --apply            esegue davvero le operazioni (default = dry-run)
#     --backup-dir DIR   cartella di backup (default: ~/Backup_SCACCHIERA_<ts>)
#     --no-backup        SALTA il backup (sconsigliato; solo se hai gia' un tuo backup)
#
# REGOLE DI SICUREZZA RISPETTATE:
#   1. Backup completo FUORI dal Drive prima di qualsiasi modifica; se lo spazio
#      non basta, lo script si ferma.
#   2. Non elimina mai nulla: tutto cio' che va eliminato finisce in _DA_ELIMINARE.
#   3. Non sceglie mai tra due file simili: entrambi finiscono in _DA_VERIFICARE.
#   4. Procede una fase alla volta e registra ogni azione (log + report).
#   5. File Google nativi (.gdoc/.gsheet): spostati senza aprirli.
#   6. Nomi con "/": in locale il carattere e' sostituito; gestiti via wildcard.
#
# COMPATIBILITA': pensato per bash 3.2 (default su macOS) e Linux.
# ------------------------------------------------------------------------------

set -u

# ------------------------------- parametri ------------------------------------
BASE=""
APPLY=0
DO_BACKUP=1
BACKUP_DIR=""
TS="$(date +%Y%m%d_%H%M%S)"

while [ $# -gt 0 ]; do
  case "$1" in
    --apply)       APPLY=1; shift ;;
    --no-backup)   DO_BACKUP=0; shift ;;
    --backup-dir)  BACKUP_DIR="$2"; shift 2 ;;
    -h|--help)     grep '^#' "$0" | sed 's/^# \{0,1\}//'; exit 0 ;;
    -*)            echo "Opzione sconosciuta: $1" >&2; exit 2 ;;
    *)             if [ -z "$BASE" ]; then BASE="$1"; else echo "Argomento extra: $1" >&2; exit 2; fi; shift ;;
  esac
done

if [ -z "$BASE" ]; then
  echo "ERRORE: manca il percorso base." >&2
  echo "Uso: $0 \"/percorso/della/SCACCHIERA GLOBALE\" [--apply]" >&2
  exit 2
fi

# normalizza (rimuove eventuale slash finale)
BASE="${BASE%/}"

if [ ! -d "$BASE" ]; then
  echo "ERRORE: la cartella base non esiste: $BASE" >&2
  exit 2
fi

if [ -z "$BACKUP_DIR" ]; then
  BACKUP_DIR="$HOME/Backup_SCACCHIERA_GLOBALE_$TS"
fi

# --------------------------- file di lavoro -----------------------------------
INV_PRE="$BASE/_inventario_pre.txt"
INV_POST="$BASE/_inventario_post.txt"
REPORT="$BASE/_report_riorganizzazione.md"
LOG="$BASE/_log_riorganizzazione_$TS.txt"

DA_ELIMINARE="$BASE/_DA_ELIMINARE"
DA_VERIFICARE="$BASE/_DA_VERIFICARE"

# contatori/append per il report (bash 3.2: niente array associativi -> file temporanei)
TMP="$(mktemp -d "${TMPDIR:-/tmp}/scacchiera.XXXXXX")"
RENAMES="$TMP/renames.txt"       ; : > "$RENAMES"
MOVED="$TMP/moved.txt"           ; : > "$MOVED"        # riga: DEST<TAB>tipo<TAB>nome
VERIFY="$TMP/verify.txt"         ; : > "$VERIFY"       # riga: nome<TAB>motivo
DELETE="$TMP/delete.txt"         ; : > "$DELETE"
UNPLACED="$TMP/unplaced.txt"     ; : > "$UNPLACED"
NOTFOUND="$TMP/notfound.txt"     ; : > "$NOTFOUND"

trap 'rm -rf "$TMP"' EXIT

# ------------------------------- helpers --------------------------------------

log() { # messaggio a schermo + su file di log
  printf '%s\n' "$*"
  if [ "$APPLY" -eq 1 ]; then printf '%s\n' "$*" >> "$LOG" 2>/dev/null || true; fi
}

phase() {
  echo ""
  echo "==================================================================="
  echo "  $*"
  echo "==================================================================="
}

# esegue un comando solo in --apply; altrimenti lo stampa soltanto
run() {
  if [ "$APPLY" -eq 1 ]; then
    "$@"
  else
    printf '   [DRY] '; printf '%q ' "$@"; printf '\n'
  fi
}

# converte la prima occorrenza "GG<sep>MM" del nome in "2026-MM-GG"; stampa nulla se assente
extract_date() {
  # accetta separatori - / . ; NB nel filesystem la "/" del nome Drive e' gia' sostituita,
  # ma includiamo comunque "/" per robustezza
  printf '%s' "$1" | sed -nE 's#.*(^|[^0-9])([0-3]?[0-9])[-/.]([0-1]?[0-9])([^0-9]|$).*#\2 \3#p' | head -n1
}

# ricava la parte "2026-MM-GG" da un nome; vuoto se non trovata o mese non valido
date_iso() {
  local dm gg mm
  dm="$(extract_date "$1")"
  [ -z "$dm" ] && return 0
  gg="$(printf '%s' "$dm" | awk '{print $1}')"
  mm="$(printf '%s' "$dm" | awk '{print $2}')"
  # zero-pad
  gg="$(printf '%02d' "$((10#$gg))" 2>/dev/null)" || return 0
  mm="$(printf '%02d' "$((10#$mm))" 2>/dev/null)" || return 0
  # valida
  [ "$mm" -ge 1 ] && [ "$mm" -le 12 ] || return 0
  [ "$gg" -ge 1 ] && [ "$gg" -le 31 ] || return 0
  printf '2026-%s-%s' "$mm" "$gg"
}

# ricava il FORMATO {BOMBA,EDU,PSI} dal nome; vuoto se assente o ambiguo
detect_format() {
  local n up hits fmt
  up="$(printf '%s' "$1" | tr '[:lower:]' '[:upper:]')"
  hits=""
  case "$up" in *BOMBA*) hits="$hits BOMBA";; esac
  case "$up" in *EDU*)   hits="$hits EDU";;   esac
  case "$up" in *PSI*)   hits="$hits PSI";;   esac
  # conta quanti formati distinti
  fmt="$(printf '%s' "$hits" | tr ' ' '\n' | sed '/^$/d')"
  n="$(printf '%s\n' "$fmt" | sed '/^$/d' | wc -l | tr -d ' ')"
  if [ "$n" -eq 1 ]; then printf '%s' "$fmt"; fi
  # 0 o >1 -> vuoto (ambiguo)
}

# slug dell'argomento: minuscolo, accenti convertiti (a->a, e->e...), parole
# separate da trattino. Usa Perl+Unicode::Normalize: portabile su macOS e Linux
# e indipendente dal locale (a differenza di iconv //TRANSLIT e delle classi sed
# che sui caratteri UTF-8 multibyte sbagliano). Fallback a sed se Perl manca.
slugify() {
  if command -v perl >/dev/null 2>&1; then
    printf '%s' "$1" | perl -CSD -MUnicode::Normalize -ne \
      'chomp; $_=NFKD($_); s/\p{M}//g; $_=lc; s/[^a-z0-9]+/-/g; s/-+/-/g; s/^-+//; s/-+$//; print'
  else
    # fallback minimale (senza conversione accenti): meglio che niente
    printf '%s' "$1" | tr "[:upper:]" "[:lower:]" \
      | sed -E "s/[^a-z0-9]+/-/g; s/-+/-/g; s/^-+//; s/-+\$//"
  fi
}

# calcola l'argomento rimuovendo data e formato dal nome, poi slug
topic_slug() {
  local name dm
  name="$1"
  # togli la data (qualsiasi GG<sep>MM)
  name="$(printf '%s' "$name" | sed -E 's#(^|[^0-9])([0-3]?[0-9])[-/.]([0-1]?[0-9])([^0-9]|$)#\1 \4#g')"
  # togli le parole formato (case-insensitive)
  name="$(printf '%s' "$name" | sed -E 's/[Bb][Oo][Mm][Bb][Aa]//g; s/[Ee][Dd][Uu]//g; s/[Pp][Ss][Ii]//g')"
  slugify "$name"
}

# nome archivio finale: "2026-MM-GG_FORMATO[_argomento]" oppure vuoto se manca data/formato
archive_name() {
  local iso fmt slug
  iso="$(date_iso "$1")"
  fmt="$(detect_format "$1")"
  [ -z "$iso" ] && return 0
  [ -z "$fmt" ] && return 0
  slug="$(topic_slug "$1")"
  if [ -n "$slug" ]; then printf '%s_%s_%s' "$iso" "$fmt" "$slug"; else printf '%s_%s' "$iso" "$fmt"; fi
}

# sposta $1 (file o cartella) DENTRO la cartella $2, senza sovrascrivere.
# In caso di collisione instrada in _DA_VERIFICARE e lo segnala.
# $3 = etichetta destinazione per il report ; $4 = "file"|"dir"
move_into() {
  local src="$1" destdir="$2" label="$3" kind="$4" base target
  if [ ! -e "$src" ]; then
    printf '%s\n' "$src" >> "$NOTFOUND"
    log "   [MANCANTE] non trovato: $src"
    return 0
  fi
  base="$(basename "$src")"
  run mkdir -p "$destdir"
  target="$destdir/$base"
  if [ -e "$target" ]; then
    # collisione: non decidere -> _DA_VERIFICARE
    run mkdir -p "$DA_VERIFICARE"
    log "   [COLLISIONE] '$base' esiste gia' in $label -> _DA_VERIFICARE"
    run mv -n "$src" "$DA_VERIFICARE/${base}__COLLISIONE_$TS"
    printf '%s\t%s\n' "$base" "collisione di nome in $label" >> "$VERIFY"
    return 0
  fi
  run mv -n "$src" "$destdir/"
  log "   [SPOSTATO] $base -> $label"
  printf '%s\t%s\t%s\n' "$label" "$kind" "$base" >> "$MOVED"
}

# sposta un elemento in _DA_ELIMINARE
to_delete() {
  local src="$1"
  if [ ! -e "$src" ]; then printf '%s\n' "$src" >> "$NOTFOUND"; log "   [MANCANTE] $src"; return 0; fi
  run mkdir -p "$DA_ELIMINARE"
  log "   [DA ELIMINARE] $(basename "$src")"
  run mv -n "$src" "$DA_ELIMINARE/"
  printf '%s\n' "$(basename "$src")" >> "$DELETE"
}

# sposta un elemento in _DA_VERIFICARE con motivo
to_verify() {
  local src="$1" reason="$2"
  if [ ! -e "$src" ]; then printf '%s\n' "$src" >> "$NOTFOUND"; log "   [MANCANTE] $src"; return 0; fi
  run mkdir -p "$DA_VERIFICARE"
  log "   [DA VERIFICARE] $(basename "$src")  ($reason)"
  run mv -n "$src" "$DA_VERIFICARE/"
  printf '%s\t%s\n' "$(basename "$src")" "$reason" >> "$VERIFY"
}

# espande un glob e restituisce SOLO il primo match esistente (per nomi con "/").
# IFS azzerato: evita il word-splitting sugli spazi del path (es. "CONTENUTI
# TERMINATI DA POSTARE") MA lascia attiva l'espansione dei glob (* ? [).
first_match() {
  local p oldIFS="$IFS"
  IFS=''
  for p in $1; do
    IFS="$oldIFS"
    if [ -e "$p" ]; then printf '%s' "$p"; return 0; fi
    IFS=''
  done
  IFS="$oldIFS"
  return 1
}

# ============================== INTESTAZIONE ==================================
echo "###################################################################"
echo "#  RIORGANIZZAZIONE 'SCACCHIERA GLOBALE'"
echo "#  Base    : $BASE"
if [ "$APPLY" -eq 1 ]; then
  echo "#  Modalita': APPLICA (le modifiche verranno eseguite)"
else
  echo "#  Modalita': SIMULAZIONE (dry-run) - nessuna modifica verra' eseguita"
  echo "#            Rilancia con --apply dopo aver controllato il piano."
fi
echo "###################################################################"

# ============================== FASE 0: BACKUP ================================
phase "FASE 0 - BACKUP (regola di sicurezza 1)"
if [ "$DO_BACKUP" -eq 0 ]; then
  log "Backup SALTATO su tua richiesta (--no-backup)."
else
  # dimensione sorgente in KB
  SRC_KB="$(du -sk "$BASE" 2>/dev/null | awk '{print $1}')"
  BK_PARENT="$(dirname "$BACKUP_DIR")"
  run mkdir -p "$BK_PARENT"
  # spazio disponibile sul filesystem di destinazione (KB)
  AVAIL_KB="$(df -k "$BK_PARENT" 2>/dev/null | awk 'NR==2{print $4}')"
  log "Dimensione cartella : ${SRC_KB} KB"
  log "Spazio disponibile  : ${AVAIL_KB} KB in $BK_PARENT"
  # richiede il 120% per margine
  NEED_KB=$(( SRC_KB + SRC_KB/5 ))
  if [ -n "$AVAIL_KB" ] && [ "$AVAIL_KB" -lt "$NEED_KB" ]; then
    echo ""
    echo "STOP: spazio insufficiente per il backup."
    echo "  Servono ~${NEED_KB} KB, disponibili ${AVAIL_KB} KB in $BK_PARENT."
    echo "  Libera spazio o usa --backup-dir su un altro disco, poi rilancia."
    exit 1
  fi
  # verifica che il backup sia FUORI dal Drive
  case "$BACKUP_DIR"/ in
    "$BASE"/*) echo "STOP: la cartella di backup e' DENTRO la cartella base. Scegline un'altra."; exit 1 ;;
  esac
  log "Backup -> $BACKUP_DIR"
  # esclude i file generati da questo script, cosi' il backup resta una copia
  # pulita del solo contenuto originale
  if command -v rsync >/dev/null 2>&1; then
    run rsync -a \
      --exclude '_log_riorganizzazione_*.txt' \
      --exclude '_inventario_pre.txt' \
      --exclude '_inventario_post.txt' \
      --exclude '_report_riorganizzazione.md' \
      "$BASE"/ "$BACKUP_DIR"/
  else
    run mkdir -p "$BACKUP_DIR"
    run cp -a "$BASE"/. "$BACKUP_DIR"/
    # rimuove dal backup gli artefatti generati (fallback senza rsync)
    if [ "$APPLY" -eq 1 ]; then
      rm -f "$BACKUP_DIR"/_log_riorganizzazione_*.txt \
            "$BACKUP_DIR"/_inventario_pre.txt \
            "$BACKUP_DIR"/_inventario_post.txt \
            "$BACKUP_DIR"/_report_riorganizzazione.md 2>/dev/null || true
    fi
  fi
  log "Backup completato."
fi

# ============================== FASE 1: INVENTARIO ============================
phase "FASE 1 - INVENTARIO"
if [ "$APPLY" -eq 1 ]; then
  {
    echo "# Inventario PRE riorganizzazione - $TS"
    echo "# Base: $BASE"
    echo ""
    ( cd "$BASE" && find . -mindepth 1 \( -name '_inventario_pre.txt' -o -name '_log_riorganizzazione_*.txt' \) -prune -o -print0 \
      | xargs -0 -I{} sh -c 'sz=$(du -h "{}" 2>/dev/null | cut -f1); printf "%s\t%s\n" "$sz" "{}"' ) 2>/dev/null | sort -k2
  } > "$INV_PRE"
  log "Inventario salvato in: $INV_PRE"
else
  log "[DRY] Verra' creato l'inventario in: $INV_PRE"
  echo "   Anteprima (primi 40 elementi):"
  ( cd "$BASE" && find . -mindepth 1 -print 2>/dev/null | sort | head -n 40 | sed 's/^/     /' )
fi

# ============================== FASE 2: STRUTTURA ============================
phase "FASE 2 - STRUTTURA DI DESTINAZIONE (crea solo le mancanti)"
for d in \
  "00_SISTEMA" \
  "01_BRAND" \
  "02_IN_PRODUZIONE" \
  "03_PRONTI" \
  "04_ARCHIVIO/2026-06" \
  "04_ARCHIVIO/2026-07" \
  "05_SERIE/01_Chi controlla davvero i tuoi soldi" \
  "05_SERIE/02_Settimana 1 - Quanto guadagna davvero" \
  "05_SERIE/03_Serie Abilitazione" \
  "06_IDEE" \
  "_DA_ELIMINARE" \
  "_DA_VERIFICARE" \
; do
  if [ -d "$BASE/$d" ]; then
    log "   [OK gia' presente] $d"
  else
    log "   [CREO] $d"
    run mkdir -p "$BASE/$d"
  fi
done

# ============================== FASE 3: SPOSTAMENTI ==========================
phase "FASE 3 - SPOSTAMENTI"

# --- 00_SISTEMA ---
move_into "$BASE/Reel/Guida_Operativa_v5.docx" "$BASE/00_SISTEMA" "00_SISTEMA" "file"

# --- 01_BRAND ---
move_into "$BASE/logo scacchiera.png" "$BASE/01_BRAND" "01_BRAND" "file"
if [ -d "$BASE/Reel/FILE CREAZIONE REEL" ]; then
  # tutto il CONTENUTO della cartella
  find "$BASE/Reel/FILE CREAZIONE REEL" -mindepth 1 -maxdepth 1 -print | while IFS= read -r item; do
    move_into "$item" "$BASE/01_BRAND" "01_BRAND" "item"
  done
else
  printf '%s\n' "$BASE/Reel/FILE CREAZIONE REEL" >> "$NOTFOUND"
  log "   [MANCANTE] Reel/FILE CREAZIONE REEL"
fi

# --- 02_IN_PRODUZIONE (con rinomina esplicita) ---
srcprod="$(first_match "$BASE/CONTENUTI DA FINIRE ELABORARE/23-07 BOMBA")"
if [ -n "${srcprod:-}" ]; then
  newname="2026-07-23_BOMBA_nucleare-arabia-saudita"
  run mkdir -p "$BASE/02_IN_PRODUZIONE"
  if [ -e "$BASE/02_IN_PRODUZIONE/$newname" ]; then
    to_verify "$srcprod" "destinazione 02_IN_PRODUZIONE/$newname gia' esistente"
  else
    log "   [SPOSTA+RINOMINA] $(basename "$srcprod") -> 02_IN_PRODUZIONE/$newname"
    run mv -n "$srcprod" "$BASE/02_IN_PRODUZIONE/$newname"
    printf '%s -> %s\n' "$(basename "$srcprod")" "02_IN_PRODUZIONE/$newname" >> "$RENAMES"
    printf '%s\t%s\t%s\n' "02_IN_PRODUZIONE" "dir" "$newname" >> "$MOVED"
  fi
else
  printf '%s\n' "CONTENUTI DA FINIRE ELABORARE/23-07 BOMBA" >> "$NOTFOUND"
  log "   [MANCANTE] CONTENUTI DA FINIRE ELABORARE/23-07 BOMBA"
fi

# --- 05_SERIE / Settimana 1 (file Google: sposta il collegamento senza aprirlo) ---
s1="$(first_match "$BASE/Reel/Settimana1_QuantoGuadagnaDavvero*")"
if [ -n "${s1:-}" ]; then
  move_into "$s1" "$BASE/05_SERIE/02_Settimana 1 - Quanto guadagna davvero" "05_SERIE/02_Settimana 1" "gdoc"
else
  printf '%s\n' "Reel/Settimana1_QuantoGuadagnaDavvero" >> "$NOTFOUND"
  log "   [MANCANTE] Reel/Settimana1_QuantoGuadagnaDavvero (file Google)"
fi

# --- 05_SERIE (sottocartella ambigua -> radice di 05_SERIE + segnalazione) ---
for rr in "REEL EDUCAZIONE" "REEL PSICOLOGIA" "REEL NEW"; do
  if [ -d "$BASE/Reel/$rr" ]; then
    log "   [SPOSTO in 05_SERIE + SEGNALO] Reel/$rr (sottocartella non determinabile automaticamente)"
    move_into "$BASE/Reel/$rr" "$BASE/05_SERIE" "05_SERIE (radice)" "dir"
    printf '%s\t%s\n' "$rr" "spostata nella radice di 05_SERIE: sottocartella corretta da decidere manualmente" >> "$VERIFY"
  else
    printf '%s\n' "Reel/$rr" >> "$NOTFOUND"; log "   [MANCANTE] Reel/$rr"
  fi
done
move_into "$BASE/Reel/didascalia reel 1.pdf" "$BASE/05_SERIE" "05_SERIE (radice)" "file"
[ -e "$BASE/05_SERIE/didascalia reel 1.pdf" ] && printf '%s\t%s\n' "didascalia reel 1.pdf" "spostata nella radice di 05_SERIE: serie di appartenenza da confermare" >> "$VERIFY"

# --- 06_IDEE ---
move_into "$BASE/SCRIPT/NOTIZIE GENERALI/argomenti scacchiera globale.pdf" "$BASE/06_IDEE" "06_IDEE" "file"
move_into "$BASE/SCRIPT/DA FARE/PROMPT IMMAGINI — 20 CAROSELLI EVERGREEN.pdf" "$BASE/06_IDEE" "06_IDEE" "file"
move_into "$BASE/SCRIPT/DA FARE/20 SCRIPT SNELLITI + DIDASCALIE INSTAGRAM.pdf" "$BASE/06_IDEE" "06_IDEE" "file"
move_into "$BASE/SCRIPT/DA FARE/20 Script Evergreen.pdf" "$BASE/06_IDEE" "06_IDEE" "file"

# --- _DA_ELIMINARE ---
to_delete "$BASE/chat cloude.pdf"
to_delete "$BASE/edited-photo.png"
to_delete "$BASE/edited-photo (1).png"
to_delete "$BASE/SCRIPT/DA FARE/Trump vs Fed · Carosello Bomba.pdf"
to_delete "$BASE/SCRIPT/DA FARE/Svendita globale obbligazioni · Carosello Bomba · Mercoledì.pdf"
to_delete "$BASE/SCRIPT/DA FARE/Petrolio scorte ai minimi · Carosello Bomba · Lunedì.pdf"
# "Notizia 4/07" (file Google): la "/" e' sostituita in locale -> wildcard
nz="$(first_match "$BASE/SCRIPT/DA FARE/Notizia 4*07*")"
if [ -n "${nz:-}" ]; then to_delete "$nz"; else
  printf '%s\n' "SCRIPT/DA FARE/Notizia 4/07" >> "$NOTFOUND"; log "   [MANCANTE] SCRIPT/DA FARE/Notizia 4/07"; fi

# --- _DA_VERIFICARE (doppioni: NON decidere) ---
# Le coppie sono in CONTENUTI TERMINATI DA POSTARE. Uso wildcard per robustezza.
CT="$BASE/CONTENUTI TERMINATI DA POSTARE"
verify_glob() { # $1 = glob, $2 = motivo
  local m; m="$(first_match "$1")"
  if [ -n "${m:-}" ]; then to_verify "$m" "$2"; else
    printf '%s\n' "$1" >> "$NOTFOUND"; log "   [MANCANTE] $1"; fi
}
verify_glob "$CT/23-06"                 "doppione: coppia '23-06' / 'bomba 23-06'"
verify_glob "$CT/bomba 23-06"           "doppione: coppia '23-06' / 'bomba 23-06'"
verify_glob "$CT/21-06"                 "doppione: coppia '21-06' / 'bomba 21-06'"
verify_glob "$CT/bomba 21-06"           "doppione: coppia '21-06' / 'bomba 21-06'"
verify_glob "$CT/19-06"                 "doppione: coppia '19-06' / 'bomba 19-06'"
verify_glob "$CT/bomba 19-06"           "doppione: coppia '19-06' / 'bomba 19-06'"
verify_glob "$CT/24-06 BOMBA VECCHIO"   "marcato 'VECCHIO': versione da confrontare"
verify_glob "$CT/NUOVO 26-06 BOMBA"     "doppione: coppia 'NUOVO 26-06 BOMBA' / '26-06 BOMBA'"
verify_glob "$CT/26-06 BOMBA"           "doppione: coppia 'NUOVO 26-06 BOMBA' / '26-06 BOMBA'"
verify_glob "$CT/NUOVO 26-06 - edu"     "doppione: coppia 'NUOVO 26-06 - edu' / '26-06 - edu'"
verify_glob "$CT/26-06 - edu"           "doppione: coppia 'NUOVO 26-06 - edu' / '26-06 - edu'"

# altri _DA_VERIFICARE
verify_glob "$BASE/Reel/reel modificato prova" "cartella 'prova': contenuto da verificare"
# "18/ bomba" (file Google) -> "/" sostituita
rb="$(first_match "$BASE/SCRIPT/DA FARE/18* bomba*")"
if [ -n "${rb:-}" ]; then to_verify "$rb" "nome con data ambigua '18/ bomba' (giorno senza mese)"; else
  printf '%s\n' "SCRIPT/DA FARE/18/ bomba" >> "$NOTFOUND"; log "   [MANCANTE] SCRIPT/DA FARE/18/ bomba"; fi

# "reel 23/07" (video mp4, 73 MB): NON spostare, solo localizzare
rv="$(first_match "$BASE/Reel/reel 23*07*")"
if [ -n "${rv:-}" ]; then
  log "   [NON SPOSTO - solo posizione] video trovato in: $rv"
  printf 'VIDEO NON SPOSTATO (73MB): %s\n' "$rv" >> "$UNPLACED"
else
  log "   [NON TROVATO] Reel/reel 23/07 (video mp4)"
  printf '%s\n' "Reel/reel 23/07 (video mp4) - NON TROVATO" >> "$UNPLACED"
fi

# ===================== FASE 4: ARCHIVIO (rinomina + smista) ==================
phase "FASE 4 - RINOMINA E SMISTAMENTO ARCHIVIO"
# tutte le cartelle rimaste dentro CONTENUTI TERMINATI DA POSTARE (i doppioni sono gia' usciti)
if [ -d "$CT" ]; then
  find "$CT" -mindepth 1 -maxdepth 1 -type d -print | while IFS= read -r folder; do
    orig="$(basename "$folder")"
    newname="$(archive_name "$orig")"
    if [ -z "$newname" ]; then
      # data o formato mancante/ambiguo -> non inventare
      reason="archivio non convertibile"
      [ -z "$(date_iso "$orig")" ] && reason="data assente/ambigua"
      [ -n "$(date_iso "$orig")" ] && [ -z "$(detect_format "$orig")" ] && reason="formato (BOMBA/EDU/PSI) assente o ambiguo"
      to_verify "$folder" "$reason"
      continue
    fi
    # mese -> sottocartella
    mm="$(printf '%s' "$newname" | cut -c6-7)"
    destsub="$BASE/04_ARCHIVIO/2026-$mm"
    run mkdir -p "$destsub"
    if [ -e "$destsub/$newname" ]; then
      to_verify "$folder" "destinazione archivio $newname gia' esistente"
      continue
    fi
    log "   [ARCHIVIO] '$orig' -> 04_ARCHIVIO/2026-$mm/$newname"
    run mv -n "$folder" "$destsub/$newname"
    printf '%s -> %s\n' "$orig" "04_ARCHIVIO/2026-$mm/$newname" >> "$RENAMES"
    printf '%s\t%s\t%s\n' "04_ARCHIVIO/2026-$mm" "dir" "$newname" >> "$MOVED"
  done
else
  log "   [INFO] CONTENUTI TERMINATI DA POSTARE non presente."
fi

# ===================== FASE 5: RICONGIUNGIMENTO SCRIPT PDF ===================
phase "FASE 5 - PDF SCRIPT -> cartella archivio della stessa data/formato"
GF="$BASE/SCRIPT/GIA FATTO"
if [ -d "$GF" ]; then
  find "$GF" -mindepth 1 -maxdepth 1 -type f -iname '*.pdf' -print | while IFS= read -r pdf; do
    pname="$(basename "$pdf")"
    iso="$(date_iso "$pname")"
    fmt="$(detect_format "$pname")"
    if [ -z "$iso" ] || [ -z "$fmt" ]; then
      r="data assente"; [ -n "$iso" ] && r="formato assente/ambiguo"
      to_verify "$pdf" "PDF script: $r"
      continue
    fi
    mm="$(printf '%s' "$iso" | cut -c6-7)"
    archdir="$BASE/04_ARCHIVIO/2026-$mm"
    run mkdir -p "$archdir"
    # cerca cartelle candidate: stessa data e stesso formato
    prefix="${iso}_${fmt}"
    # conta i match reali (solo in apply le cartelle esistono; in dry-run stimiamo)
    matches=""
    if [ -d "$archdir" ]; then
      for cand in "$archdir/$prefix" "$archdir/$prefix"_*; do
        [ -d "$cand" ] && matches="$matches
$cand"
      done
    fi
    matches="$(printf '%s' "$matches" | sed '/^$/d')"
    ncand="$(printf '%s\n' "$matches" | sed '/^$/d' | wc -l | tr -d ' ')"
    if [ "$ncand" -gt 1 ]; then
      to_verify "$pdf" "PDF script: piu' cartelle candidate per ${prefix}"
    elif [ "$ncand" -eq 1 ]; then
      target="$(printf '%s' "$matches" | head -n1)"
      move_into "$pdf" "$target" "04_ARCHIVIO/2026-$mm/$(basename "$target")" "file"
    else
      # nessuna cartella: creala col nome corretto e metti solo il PDF
      target="$archdir/$prefix"
      log "   [CREO cartella per PDF] 04_ARCHIVIO/2026-$mm/$prefix"
      run mkdir -p "$target"
      move_into "$pdf" "$target" "04_ARCHIVIO/2026-$mm/$prefix (nuova)" "file"
    fi
  done
else
  log "   [INFO] SCRIPT/GIA FATTO non presente."
fi

# ===================== FASE 6: PULIZIA + REPORT =============================
phase "FASE 6 - PULIZIA E REPORT"
for leftover in "SCRIPT" "Reel" "CONTENUTI TERMINATI DA POSTARE" "CONTENUTI DA FINIRE ELABORARE"; do
  d="$BASE/$leftover"
  if [ ! -d "$d" ]; then continue; fi
  # e' vuota (ignorando .DS_Store)?
  cnt="$(find "$d" -mindepth 1 ! -name '.DS_Store' -print 2>/dev/null | head -n1)"
  if [ -z "$cnt" ]; then
    log "   [VUOTA -> _DA_ELIMINARE] $leftover"
    run mkdir -p "$DA_ELIMINARE"
    run mv -n "$d" "$DA_ELIMINARE/"
    printf '%s (cartella vuota)\n' "$leftover" >> "$DELETE"
  else
    log "   [NON VUOTA - lasciata dov'e'] $leftover, contiene:"
    find "$d" -mindepth 1 -print 2>/dev/null | sed 's#^#      #'
    printf 'CARTELLA NON VUOTA rimasta: %s\n' "$leftover" >> "$UNPLACED"
    find "$d" -mindepth 1 -print 2>/dev/null | sed "s#^#   - #" >> "$UNPLACED"
  fi
done

# --- inventario post ---
if [ "$APPLY" -eq 1 ]; then
  {
    echo "# Inventario POST riorganizzazione - $TS"
    echo "# Base: $BASE"
    echo ""
    ( cd "$BASE" && find . -mindepth 1 -print0 2>/dev/null \
      | xargs -0 -I{} sh -c 'sz=$(du -h "{}" 2>/dev/null | cut -f1); printf "%s\t%s\n" "$sz" "{}"' ) 2>/dev/null | sort -k2
  } > "$INV_POST"
  log "Inventario finale in: $INV_POST"
else
  log "[DRY] Verra' creato l'inventario finale in: $INV_POST"
fi

# --- report markdown ---
count_dest() { awk -F'\t' -v d="$1" '$1==d{n++} END{print n+0}' "$MOVED"; }
write_report() {
  echo "# Report riorganizzazione — SCACCHIERA GLOBALE"
  echo ""
  echo "- Data: $TS"
  echo "- Modalita': $( [ "$APPLY" -eq 1 ] && echo APPLICATO || echo 'SIMULAZIONE (dry-run)')"
  echo "- Base: \`$BASE\`"
  [ "$DO_BACKUP" -eq 1 ] && echo "- Backup: \`$BACKUP_DIR\`"
  echo ""
  echo "## 1. File/cartelle spostati per destinazione"
  echo ""
  echo "| Destinazione | N. elementi |"
  echo "|---|---|"
  cut -f1 "$MOVED" | sort | uniq -c | sort -rn | awk '{n=$1; $1=""; sub(/^ /,""); printf "| %s | %d |\n", $0, n}'
  echo ""
  echo "Totale elementi spostati: $(wc -l < "$MOVED" | tr -d ' ')"
  echo ""
  echo "## 2. Rinomine (nome vecchio -> nome nuovo)"
  echo ""
  if [ -s "$RENAMES" ]; then sed 's/^/- /' "$RENAMES"; else echo "_(nessuna)_"; fi
  echo ""
  echo "## 3. In _DA_VERIFICARE (con motivo)"
  echo ""
  if [ -s "$VERIFY" ]; then awk -F'\t' '{printf "- **%s** — %s\n", $1, $2}' "$VERIFY"; else echo "_(nessuno)_"; fi
  echo ""
  echo "## 4. In _DA_ELIMINARE"
  echo ""
  if [ -s "$DELETE" ]; then sed 's/^/- /' "$DELETE"; else echo "_(nessuno)_"; fi
  echo ""
  echo "## 5. Non collocati / da guardare a mano"
  echo ""
  if [ -s "$UNPLACED" ]; then sed 's/^/- /' "$UNPLACED"; else echo "_(nessuno)_"; fi
  echo ""
  if [ -s "$NOTFOUND" ]; then
    echo "## 6. Attesi ma non trovati sul filesystem"
    echo ""
    echo "> Se un nome differisce da quello previsto (es. accenti o \"/\" sostituiti"
    echo "> diversamente), comparira' qui: controlla e rilancia."
    echo ""
    sed 's/^/- /' "$NOTFOUND"
    echo ""
  fi
  echo "---"
  echo "_Alla fine NON e' stato eliminato nulla. Svuota tu \`_DA_ELIMINARE\` dopo il controllo._"
}

if [ "$APPLY" -eq 1 ]; then
  write_report > "$REPORT"
  log ""
  log "Report scritto in: $REPORT"
else
  echo ""
  echo "----------------------- ANTEPRIMA REPORT (dry-run) -----------------------"
  write_report
  echo ""
  echo "NB: in simulazione i conteggi possono essere parziali perche' i file non"
  echo "sono stati spostati davvero. Rilancia con --apply per l'esecuzione reale."
fi

phase "FINE"
if [ "$APPLY" -eq 1 ]; then
  echo "Fatto. Controlla _report_riorganizzazione.md, _DA_VERIFICARE e _DA_ELIMINARE."
  echo "NON e' stato eliminato nulla."
else
  echo "Simulazione completata. Nessuna modifica eseguita."
  echo "Per eseguire davvero:  $0 \"$BASE\" --apply"
fi

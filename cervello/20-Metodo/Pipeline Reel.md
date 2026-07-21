---
tag: [metodo, pipeline]
---

# Pipeline di produzione reel

Fonte: [[Guida Operativa v5]] §4

1. **Script** — concetto, 7-8 scene da 3-4s, testo a schermo + testo voce pulito. *Strumento: Claude*
2. **Prompt immagine** — uno per scena, Stile A v3, stato tonale dichiarato (SCURO/CHIARO alternati) e accento unico. *Strumento: Claude* → [[Template Prompt]]
3. **Generazione immagini** — Flux.2 Pro o Seedream su **Higgsfield**, 9:16
4. **Prompt video** — movimento di camera + micro-movimento + durata. *Strumento: Claude*
5. **Animazione** — Kling o Seedance su Higgsfield (image-to-video). Il push-in si può fare anche a mano in CapCut
6. **Voce** — ElevenLabs, [[Voce - Nicola Lorusso]], tutto il testo in un colpo solo (mp3 continuo)
7. **Montaggio CapCut** — clip in fila → voce → sottotitoli automatici (correggere numeri e nomi) → testo a schermo grande → musica → cover di chiusura fissa → [[Checklist Audio CapCut]]
8. **Export** 1080p 9:16 + didascalia

## Regole critiche
- Ordine in CapCut: **prima la voce, POI i sottotitoli automatici**
- Transizioni: **SEMPRE taglio netto** (l'inversione tonale è già lo stacco). Mai dissolvenze, zoom, glitch

## Metodo di test
> Un cambio alla volta, un solo numero da guardare: la **RITENZIONE A 3 SECONDI**.

Se si cambiano tre variabili insieme e il reel va meglio, non si sa quale abbia funzionato. Stessa voce, stessa musica, stesso orario di pubblicazione: si isola la variabile.

## Consiglio operativo: produzione in batch
Genera prima TUTTE le immagini dei reel in una sessione su Higgsfield (stesso stile, in serie), poi tutte le animazioni, poi tutte le voci, poi monti. Molto più veloce che un reel intero alla volta — è così che si costruisce lo scarto di una settimana.

Collegamenti: [[Guida Operativa v5]] · [[Serie - Chi controlla davvero i tuoi soldi]] · [[Reel evergreen in coda]]

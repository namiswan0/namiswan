# Porta segreta 2x2 nella scala: circuito strato per strato (Minecraft Bedrock)

> **Attenzione: questo NON è il circuito del video.** Il video
> ("Hidden 2x2 Piston Door in a staircase!") non si è potuto scaricare: YouTube ha bloccato
> il server cloud chiedendo di dimostrare di non essere un bot. Su tua richiesta ho quindi
> **progettato da zero** una porta con le stesse caratteristiche: 2x2, in fondo a una scala che porta a un
> tunnel, circuito di 6 × 3 × 4, redstone Bedrock (niente quasi-connettività). Per questo non c'è la
> cartella `prove/` con i fotogrammi: non ci sono blocchi "INCERTI" perché ricostruiti male, ma ci sono
> blocchi **⚠ da verificare in gioco**, perché il progetto non è stato provato dentro Minecraft (vedi `NOTE-da-verificare.md`).

## Com'è fatta

- Si scende una scala larga 2 blocchi. In fondo c'è un muro: 4 dei suoi blocchi sono la porta.
- Quattro **pistoni appiccicosi** murati ai lati (2 a sinistra, 2 a destra) tengono i blocchi della porta.
  Con i pistoni **estesi** la porta è chiusa; quando si **ritraggono** tirano i blocchi dentro i muri laterali e si apre un passaggio 2 × 2.
- Le teste dei pistoni restano nascoste dietro le pareti della scala: la scala deve essere larga esattamente 2 blocchi.
- Un'unica **torcia di redstone** fa da invertitore. Quando il **blocco d'ingresso** è spento, la torcia è accesa, i pistoni sono estesi e la porta è **chiusa**.
  Quando il blocco d'ingresso riceve un **segnale fisso** (una leva), la torcia si spegne e la porta resta **aperta** finché il segnale c'è.
- Tutto il circuito sta **sopra e ai lati del tunnel**, nello spazio 6 × 3 × 4. Il tunnel ci passa in mezzo (x = 2–3, z = 1–2, strati 1–2).

## Coordinate usate (griglia locale, non quelle di Minecraft)

- **x = 0…5**: da sinistra a destra, **guardando la porta dalla scala**.
- **y = 1…4**: strato. 1 è il più basso, appoggiato al pavimento del tunnel; y = 0 è il pavimento stesso.
- **z = 0…2**: profondità. z = 0 è il piano della porta, z = 2 il più lontano. La scala è a z < 0, il tunnel continua a z > 2.
- Direzioni: → +x (destra), ← −x (sinistra), ↑ +z (verso il fondo, dentro il tunnel), ↓ −z (verso la scala).
  Per pistoni, ripetitori e comparatori la freccia indica **dove spingono o dove esce il segnale**. Per la torcia indica dove sporge.
- Si può costruire anche **a specchio** (sinistra ↔ destra), purché si specchi tutto.

## Legenda delle tabelle

Nelle tabelle la riga in alto è il fondo (z più grande) e quella in basso è il lato della scala: è come guardare la pianta dall'alto.

| Simbolo | Blocco | Simbolo | Blocco |
|---|---|---|---|
| P | pistone appiccicoso | D | blocco della porta (uguale al muro) |
| r | polvere di redstone | R | ripetitore |
| C | comparatore | T | torcia di redstone a muro |
| L | lampada di rame cerata | S | blocco solido che fa parte del circuito |
| # | parete / soffitto del tunnel | f | riempimento (qualsiasi blocco o terra, **senza redstone**) |
| b | tasto di pietra | _ | pedana a pressione di pietra |
| = | pavimento | · | aria del tunnel |
| ✕ | **cella da lasciare vuota** | ⚠ | da verificare in gioco |
| (vuoto) | indifferente: aria o terra, ma senza redstone | **grassetto** | componente aggiunto |

Le celle ✕ a x = 1 e x = 4 dello strato 1–2 sono gli spazi delle teste dei pistoni e dei blocchi della porta quando è aperta.

## Strato per strato

### Circuito originale (6 × 3 × 4)

#### Strato 1

| z \ x | 0 | 1 | 2 | 3 | 4 | 5 |
|---|---|---|---|---|---|---|
| 2 | f | # | · | · | # | f |
| 1 | S | # | · | · | # | S |
| 0 | P→ | ✕ | D | D | ✕ | P← |

- (0, 1, 0) **pistone appiccicoso**, verso destra (+x): pistone in basso a sinistra; tiene il blocco porta in basso a sinistra
- (2, 1, 0) **blocco porta**: blocco porta; stesso blocco della parete (es. mattoni di pietra)
- (3, 1, 0) **blocco porta**: blocco porta; stesso blocco della parete
- (5, 1, 0) **pistone appiccicoso**, verso sinistra (−x): pistone in basso a destra; tiene il blocco porta in basso a destra
- (0, 1, 1) **blocco solido**: blocco alimentato; la polvere sopra lo alimenta: accende il pistone in basso a sinistra
- (5, 1, 1) **blocco solido**: blocco alimentato; la polvere sopra lo alimenta: accende il pistone in basso a destra

#### Strato 2

| z \ x | 0 | 1 | 2 | 3 | 4 | 5 |
|---|---|---|---|---|---|---|
| 2 | S | # | · | · | # | S |
| 1 | r⚠ | # | · | · | # | r⚠ |
| 0 | P→ | ✕ | D | D | ✕ | P← |

- (0, 2, 0) **pistone appiccicoso**, verso destra (+x): pistone in alto a sinistra
- (2, 2, 0) **blocco porta**: blocco porta
- (3, 2, 0) **blocco porta**: blocco porta
- (5, 2, 0) **pistone appiccicoso**, verso sinistra (−x): pistone in alto a destra
- (0, 2, 1) **polvere di redstone**: polvere finale sinistra; punta dritta nel fianco del pistone in alto e alimenta il blocco sotto (pistone in basso) ⚠ *da verificare*
- (5, 2, 1) **polvere di redstone**: polvere finale destra; come a sinistra ⚠ *da verificare*
- (0, 2, 2) **blocco solido**: supporto polvere; regge la polvere dello strato 3
- (5, 2, 2) **blocco solido**: supporto polvere; regge la polvere dello strato 3

#### Strato 3

| z \ x | 0 | 1 | 2 | 3 | 4 | 5 |
|---|---|---|---|---|---|---|
| 2 | r | S | S | S | S | r |
| 1 | ✕ | f | # | # | f | ✕ |
| 0 | f | S | # | # | f | f |

- (1, 3, 0) **blocco solido**: supporto ripetitore; regge il ripetitore d'ingresso
- (0, 3, 2) **polvere di redstone**: polvere a gradino sinistra; scende dal bus (strato 4) verso la polvere finale
- (1, 3, 2) **blocco solido**: supporto bus
- (2, 3, 2) **blocco solido**: soffitto tunnel + supporto bus
- (3, 3, 2) **blocco solido**: soffitto tunnel + supporto bus
- (4, 3, 2) **blocco solido**: supporto bus
- (5, 3, 2) **polvere di redstone**: polvere a gradino destra
- (0, 3, 1) ✕ **lasciare VUOTA**: lascia scendere la polvere dal gradino (0,3,2) a (0,2,1)
- (5, 3, 1) ✕ **lasciare VUOTA**: lascia scendere la polvere dal gradino (5,3,2) a (5,2,1)

#### Strato 4

| z \ x | 0 | 1 | 2 | 3 | 4 | 5 |
|---|---|---|---|---|---|---|
| 2 | ✕ | r | r | r | r | ✕ |
| 1 |   |   | T↑⚠ |   |   |   |
| 0 | S | R→ | S |   |   |   |

- (0, 4, 0) **blocco solido**: blocco d'ingresso; qui arriva il comando: alimentato = porta APERTA. Non deve toccare polvere.
- (1, 4, 0) **ripetitore**, verso destra (+x), ritardo 1: ripetitore d'ingresso; legge il blocco d'ingresso e alimenta il blocco della torcia
- (2, 4, 0) **blocco solido**: blocco della torcia; quando e' alimentato spegne la torcia (invertitore)
- (2, 4, 1) **torcia di redstone (a muro)**, verso il fondo/tunnel (+z): torcia invertitore; torcia a muro attaccata al blocco a z=0; accesa = porta CHIUSA (alimenta il bus) ⚠ *da verificare*
- (1, 4, 2) **polvere di redstone**: bus; porta il segnale della torcia ai due lati
- (2, 4, 2) **polvere di redstone**: bus; porta il segnale della torcia ai due lati
- (3, 4, 2) **polvere di redstone**: bus; porta il segnale della torcia ai due lati
- (4, 4, 2) **polvere di redstone**: bus; porta il segnale della torcia ai due lati
- (0, 4, 2) ✕ **lasciare VUOTA**: lascia scendere la polvere dal bus (1,4,2) a (0,3,2)
- (5, 4, 2) ✕ **lasciare VUOTA**: lascia scendere la polvere dal bus (4,4,2) a (5,3,2)

### Con le modifiche (8 × 6 × 4, le aggiunte sono in **grassetto**)

#### Pavimento (y = 0)

| z \ x | -2 | -1 | 0 | 1 | 2 | 3 | 4 | 5 |
|---|---|---|---|---|---|---|---|---|
| 3 |   |   | **=** | **=** | **=** |   |   |   |
| 2 |   |   |   |   |   |   |   |   |
| 1 |   |   |   |   |   |   |   |   |
| 0 |   |   |   |   |   |   |   |   |
| -1 |   |   |   |   |   |   |   |   |
| -2 |   |   |   |   |   |   |   |   |



#### Strato 1

| z \ x | -2 | -1 | 0 | 1 | 2 | 3 | 4 | 5 |
|---|---|---|---|---|---|---|---|---|
| 3 |   | **S** | **r** | **R←**⚠ | **_** | **#** |   |   |
| 2 |   |   | f | # | · | · | # | f |
| 1 |   |   | S | # | · | · | # | S |
| 0 |   |   | P→ | ✕ | D | D | ✕ | P← |
| -1 |   |   |   |   |   |   |   |   |
| -2 |   |   | **S** |   |   |   |   |   |

- (0, 1, -2) **blocco solido**: supporto polvere
- (-1, 1, 3) **blocco solido**: supporto polvere
- (0, 1, 3) **polvere di redstone**: linea pedana
- (1, 1, 3) **ripetitore**, verso sinistra (−x), ritardo 1: ripetitore della pedana; nella parete sinistra del tunnel, dietro la pedana ⚠ *da verificare*
- (2, 1, 3) **pedana a pressione di pietra**: pedana a pressione di pietra; 3 blocchi dopo la porta, nel tunnel

#### Strato 2

| z \ x | -2 | -1 | 0 | 1 | 2 | 3 | 4 | 5 |
|---|---|---|---|---|---|---|---|---|
| 3 | **S** | **r** | ✕ | **#** |   | **#** |   |   |
| 2 |   |   | S | # | · | · | # | S |
| 1 |   |   | r⚠ | # | · | · | # | r⚠ |
| 0 |   |   | P→ | ✕ | D | D | ✕ | P← |
| -1 |   |   |   |   |   |   |   |   |
| -2 |   | **S** | **r** | **#** | **b→** |   |   |   |

- (-1, 2, -2) **blocco solido**: supporto polvere
- (0, 2, -2) **polvere di redstone**: linea tasto; presa dal blocco del tasto
- (2, 2, -2) **tasto di pietra**, verso destra (+x): tasto esterno; tasto di pietra sulla parete sinistra del pianerottolo, 2 blocchi prima della porta
- (-2, 2, 3) **blocco solido**: supporto polvere
- (-1, 2, 3) **polvere di redstone**: linea pedana (gradino)
- (0, 2, 3) ✕ **lasciare VUOTA**: lascia salire la polvere da (0,1,3) a (-1,2,3)

#### Strato 3

| z \ x | -2 | -1 | 0 | 1 | 2 | 3 | 4 | 5 |
|---|---|---|---|---|---|---|---|---|
| 3 | **r** | ✕ |   |   |   |   |   |   |
| 2 | **S** |   | r | S | S | S | S | r |
| 1 | **S** |   | ✕ | f | # | # | f | ✕ |
| 0 |   | **S** | f | S | # | # | f | f |
| -1 | **S** |   |   |   |   |   |   |   |
| -2 | **S** | **r** | ✕ |   |   |   |   |   |

- (-2, 3, -2) **blocco solido**: supporto polvere
- (-1, 3, -2) **polvere di redstone**: linea tasto (gradino)
- (-2, 3, -1) **blocco solido**: supporto ripetitore
- (-1, 3, 0) **blocco solido**: supporto comparatore
- (-2, 3, 1) **blocco solido**: supporto ripetitore
- (-2, 3, 2) **blocco solido**: supporto polvere
- (-2, 3, 3) **polvere di redstone**: linea pedana (gradino)
- (0, 3, -2) ✕ **lasciare VUOTA**: lascia salire la polvere da (0,2,-2) a (-1,3,-2)
- (-1, 3, 3) ✕ **lasciare VUOTA**: lascia salire la polvere da (-1,2,3) a (-2,3,3)

#### Strato 4

| z \ x | -2 | -1 | 0 | 1 | 2 | 3 | 4 | 5 |
|---|---|---|---|---|---|---|---|---|
| 3 | ✕ |   |   |   |   |   |   |   |
| 2 | **r** |   | ✕ | r | r | r | r | ✕ |
| 1 | **R↓** | ✕ |   |   | T↑⚠ |   |   |   |
| 0 | **L**⚠ | **C→** | S | R→ | S |   |   |   |
| -1 | **R↑** | ✕ |   |   |   |   |   |   |
| -2 | **r** | ✕ |   |   |   |   |   |   |

- (-2, 4, -2) **polvere di redstone**: linea tasto (in cima)
- (-2, 4, -1) **ripetitore**, verso il fondo/tunnel (+z), ritardo 1: ripetitore dal tasto; spinge l'impulso del tasto nella lampada
- (-2, 4, 0) **lampada di rame cerata**: lampada di rame cerata; cambia stato a ogni impulso (tasto o pedana) ⚠ *da verificare*
- (-1, 4, 0) **comparatore**, verso destra (+x): comparatore; legge la lampada: accesa = 15 = porta aperta. Prende il posto della leva
- (-2, 4, 1) **ripetitore**, verso la scala (−z), ritardo 1: ripetitore dalla pedana; spinge l'impulso della pedana nella lampada
- (-2, 4, 2) **polvere di redstone**: linea pedana (in cima)
- (-1, 4, -2) ✕ **lasciare VUOTA**: lascia salire la polvere da (-1,3,-2) a (-2,4,-2)
- (-1, 4, -1) ✕ **lasciare VUOTA**: fianco del comparatore: niente redstone
- (-1, 4, 1) ✕ **lasciare VUOTA**: fianco del comparatore: niente redstone
- (-2, 4, 3) ✕ **lasciare VUOTA**: lascia salire la polvere da (-2,3,3) a (-2,4,2)

## Fase 3: perché la lampada di rame e come funziona

**Come si attiva la porta base.** Resta aperta finché il blocco d'ingresso riceve un **segnale fisso** (come una leva), e si chiude quando il segnale sparisce.
È il primo dei due casi che avevi descritto. Quindi ho seguito il tuo piano: una **lampada di rame** cambia stato a ogni impulso, e un **comparatore** la legge e la collega al posto della leva.

- **Comparatore** (−1, 4, 0) rivolto → verso il blocco d'ingresso. Ha alle spalle la **lampada di rame cerata** (−2, 4, 0).
  Lampada accesa = il comparatore manda 15 = porta aperta. Lampada spenta = porta chiusa.
- **Tasto esterno**: tasto di pietra sulla parete sinistra del pianerottolo (2, 2, −2), 2 blocchi prima della porta, a mezza altezza.
  Il blocco della parete (1, 2, −2) si alimenta e il segnale passa dalla polvere (0, 2, −2), sale a gradini fino a (−2, 4, −2) ed entra nella lampada con il ripetitore (−2, 4, −1).
- **Pedana a pressione**: pedana di pietra nel tunnel in (2, 1, 3), **3 blocchi dopo la porta**. Il tunnel lì si restringe a 1 blocco, con due blocchi in (3, 1, 3) e (3, 2, 3), così non si può passarle accanto.
  Alle sue spalle c'è il ripetitore (1, 1, 3), incassato nella parete sinistra del tunnel. Il segnale prosegue con la polvere (0, 1, 3), sale a gradini fino a (−2, 4, 2) ed entra nella lampada con il ripetitore (−2, 4, 1).
- Ogni impulso, dal tasto o dalla pedana, **inverte** la lampada. La sequenza diventa:
  1. fuori, premi il tasto → **si apre**;
  2. entri e calpesti la pedana → **si chiude dietro di te**;
  3. per uscire ricalpesti la pedana → **si apre**;
  4. esci e premi il tasto fuori → **si chiude**.
- Il circuito base non cambia: l'unica differenza è che al posto della leva c'è il comparatore.
- **Tasto dentro** (facoltativo, non disegnato e non simulato): tasto in (2, 2, 4) sulla parete sinistra del tunnel (1, 2, 4), con la polvere dietro in (0, 2, 4) appoggiata su un blocco in (0, 1, 4). Quella polvere scende da sola su (0, 1, 3) e si unisce alla linea della pedana. Non serve: la pedana fa già da comando interno.

**Spazio occupato in più.** Il blocco va da 6 × 3 × 4 a **8 × 6 × 4** (lunghezza × profondità × altezza):
- **+2 blocchi a sinistra** (x = −1 e −2): lampada, comparatore e salite della polvere;
- **+2 blocchi verso la scala** (z = −1 e −2): linea del tasto, dietro la parete sinistra del pianerottolo;
- **+1 blocco dentro il tunnel** (z = 3): pedana, ripetitore, polvere e restringimento.

L'altezza resta 4. Tre blocchi d'appoggio stanno nel pavimento (y = 0), che c'è già.

## Materiali

| Materiale | Originale | Aggiunte | Totale |
|---|---:|---:|---:|
| Pistoni appiccicosi | 4 | 0 | 4 |
| Blocchi della porta (stesso blocco del muro, spingibile) | 4 | 0 | 4 |
| Polvere di redstone (unità) | 8 | 7 | 15 |
| Ripetitori | 1 | 3 | 4 |
| Torce di redstone | 1 | 0 | 1 |
| Comparatori | 0 | 1 | 1 |
| Lampade di rame cerate (o lampada + 1 favo) | 0 | 1 | 1 |
| Tasti di pietra | 0 | 1 | 1 |
| Pedane a pressione di pietra | 0 | 1 | 1 |
| Blocchi solidi del circuito (supporti, blocco d'ingresso, blocco della torcia) | 11 | 9 | 20 |
| Pareti/soffitto del tunnel e muro sopra la porta | 12 | 2 nuovi (restringimento) | 14 |
| Riempimento (qualsiasi, anche terra) | 7 | 0 | 7 |
| Leva per provare l'originale (poi si toglie) | 1 | – | – |

Nella colonna "Aggiunte" le pareti esistenti (il blocco che regge il tasto e la parete del tunnel sopra il ripetitore) e il pavimento non sono contati come nuovi.

## Costruzione in gioco, nell'ordine giusto

0. **Scegli il blocco del muro**, ad esempio mattoni di pietra. Deve essere **spingibile** (niente ossidiana, bauli o altri blocchi che i pistoni non muovono) e uguale per muro e porta.
1. **Scava**: la scala larga 2 che scende, un pianerottolo di 2 blocchi davanti alla porta (z = −1, −2) e tutto il volume del circuito.
   Per l'originale è 6 × 3 × 4; con le modifiche 8 × 6 × 4. Conviene scavare tutto e poi riempire: è sottoterra, e i blocchi "indifferenti" possono restare terra.
2. **Strato 1**: i blocchi porta in (2, 1, 0) e (3, 1, 0), le pareti del tunnel (#), i blocchi S in (0, 1, 1) e (5, 1, 1), i riempimenti.
   Poi i **pistoni appiccicosi** in (0, 1, 0) e (5, 1, 0), con la faccia verde verso la porta. Un pistone si piazza con la faccia rivolta **verso di te**: per quello di sinistra mettiti a destra, nello spazio (1, 1, 0), e guarda verso sinistra. Lascia vuote (1, 1, 0) e (4, 1, 0).
3. **Strato 2**: uguale per pistoni e porta. Poi S in (0, 2, 2) e (5, 2, 2) e la **polvere** in (0, 2, 1) e (5, 2, 1).
4. **Strato 3**: blocco S (1, 3, 0) che regge il ripetitore, muro sopra la porta, soffitto del tunnel, i supporti del bus (1…4, 3, 2), la polvere a gradino in (0, 3, 2) e (5, 3, 2).
   **Lascia vuote (0, 3, 1) e (5, 3, 1)**, altrimenti la polvere non scende.
5. **Strato 4**: il blocco d'ingresso (0, 4, 0), il **ripetitore** (1, 4, 0) con la freccia → (il ripetitore punta lontano da te: mettiti a sinistra e guarda verso destra), il blocco della torcia (2, 4, 0), il **bus** di polvere (1…4, 4, 2).
   **Lascia vuote (0, 4, 2) e (5, 4, 2).** Per ultima la **torcia a muro** in (2, 4, 1): mirando la faccia posteriore del blocco (2, 4, 0), quella rivolta verso il tunnel.
   La torcia si accende e i 4 pistoni si estendono: la porta è chiusa e i blocchi sono "agganciati".
6. **Prova**: metti una **leva** sul lato sinistro del blocco d'ingresso, in (−1, 4, 0). Leva ON = la porta si apre, leva OFF = si chiude.
   Controlla che si muovano tutti e 4 i blocchi. Poi **togli la leva**.
7. **Aggiunte**, con la porta chiusa:
   1. Supporto (−1, 3, 0) e **comparatore** (−1, 4, 0) con la freccia →, in modalità **confronto** (lucina davanti spenta). Lascia vuote (−1, 4, −1) e (−1, 4, 1), ai fianchi del comparatore.
   2. **Lampada di rame cerata** spenta in (−2, 4, 0), dietro il comparatore.
   3. Supporti (−2, 3, −1) e (−2, 3, 1) e i due **ripetitori** che entrano nella lampada: (−2, 4, −1) con la freccia ↑ e (−2, 4, 1) con la freccia ↓.
   4. **Linea del tasto**: supporti (0, 1, −2), (−1, 2, −2), (−2, 3, −2) e polvere su ciascuno, lasciando vuote (0, 3, −2) e (−1, 4, −2). Poi il **tasto** sulla parete del pianerottolo (2, 2, −2), attaccato al blocco (1, 2, −2).
   5. **Linea della pedana**: blocchi del restringimento (3, 1, 3) e (3, 2, 3), **ripetitore** (1, 1, 3) nella parete del tunnel con la freccia ←, polvere (0, 1, 3), (−1, 2, 3), (−2, 3, 3), (−2, 4, 2) sui loro supporti.
      Lascia vuote (0, 2, 3), (−1, 3, 3) e (−2, 4, 3). Per ultima la **pedana** in (2, 1, 3).
   6. Prova la sequenza tasto → pedana → pedana → tasto. Se a un certo punto la porta è "al contrario" (aperta quando dovrebbe essere chiusa), basta un impulso del tasto per rimetterla in fase.

## Come ho controllato il progetto

- `strumenti/progetto.py` contiene tutti i blocchi e controlla:
  - che nessun blocco ne copra un altro;
  - che ogni polvere, ripetitore e comparatore abbia un blocco sotto;
  - che le celle "vuote" lo siano davvero;
  - che i gradini di polvere non siano tagliati da un blocco;
  - le misure: **72 celle su 72, 6 × 3 × 4**; con le modifiche **8 × 6 × 4**.
- `strumenti/simula.py` è un piccolo simulatore delle regole di redstone usate. Prova la leva (chiusa → aperta → chiusa) e poi tasto → pedana → pedana → tasto: tutti i controlli passano.
  Ho anche messo apposta tre errori (un blocco in una cella da lasciare vuota, polvere accanto al blocco d'ingresso, polvere accanto al comparatore). Il simulatore ha bocciato i primi due.
  Il terzo non cambia nulla, perché in modalità confronto quel segnale non conta. **Non sostituisce una prova in gioco**: segue le regole come le ho scritte io.
- `strumenti/costruisci.sh` rigenera `circuito.json`, ripete i controlli e ricrea la pagina 3D.

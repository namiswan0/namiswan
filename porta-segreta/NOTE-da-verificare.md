# Nota: punti incerti e cosa controllare in gioco

## 1. Il punto più importante: non è il circuito del video

Il video non si è potuto scaricare. Prima la rete dell'ambiente cloud bloccava YouTube. Dopo averla aperta, YouTube ha chiesto di dimostrare di non essere un bot e il download è stato rifiutato.
Il circuito è quindi un **progetto mio** con le stesse misure (6 × 3 × 4) e lo stesso tipo di porta, **non la ricostruzione di quello dell'autore**.
- Non esiste la cartella `prove/`, perché non ci sono fotogrammi.
- Non ho potuto confrontare il circuito con l'elenco materiali del video.
- Se in futuro riesci a mandarmi il video o degli screenshot, rifaccio la Fase 1 sul circuito vero e ci adatto le stesse modifiche.

## 2. Non è stato provato dentro Minecraft

Ho controllato la geometria e la logica con due script (`strumenti/progetto.py`, `strumenti/simula.py`), ma il simulatore usa **le regole come le conosco io**, non il motore di Bedrock, e ignora i tempi.
Prima di costruirlo nel mondo vero, provalo in un **mondo creativo di prova**.
I blocchi con il contorno giallo nel modello 3D (⚠ nelle tabelle) sono quelli in cui il risultato dipende da un comportamento di Bedrock da confermare:

| Dove | Cosa controllare | Se non va |
|---|---|---|
| Polvere (0, 2, 1) e (5, 2, 1) | Deve accendere il **pistone in alto** finendo dritta contro il suo fianco, e il **pistone in basso** tramite il blocco sotto. | Prova con la leva prima di continuare. Se un pistone non si estende, dimmi quale: serve cambiare il percorso della polvere su quel lato, e voglio rifarlo passando dal simulatore invece di improvvisarlo qui. |
| Torcia (2, 4, 1) | Dev'essere una torcia **a muro** attaccata al blocco (2, 4, 0). Appoggiata sul soffitto del tunnel (2, 3, 1) non si spegnerebbe mai. | Rompila e rimettila mirando la faccia giusta del blocco. |
| Ripetitore (1, 1, 3) | Deve prendere il segnale dalla **pedana che ha alle spalle**. | Sostituiscilo con una polvere: la pedana alimenta sicuramente la polvere accanto. |
| Lampada di rame (−2, 4, 0) | Serve **Bedrock 1.21 o successivo**. Usala **cerata** (con il favo), altrimenti si ossida e cambia luce. Il comparatore dà comunque 15 quando è accesa. | Se la tua versione non ha la lampada, serve un altro tipo di memoria (T flip-flop): dimmelo e lo progetto. |

## 3. Cose da controllare mentre costruisci

- **Le celle da lasciare vuote (✕).** Sono il motivo più probabile di errore, perché sottoterra viene naturale riempirle:
  - circuito base: (0, 3, 1), (5, 3, 1), (0, 4, 2), (5, 4, 2);
  - aggiunte: (0, 3, −2), (−1, 4, −2), (0, 2, 3), (−1, 3, 3), (−2, 4, 3), più i fianchi del comparatore (−1, 4, −1) e (−1, 4, 1).

  Nel modello 3D si vedono con il pulsante "Celle da lasciare vuote".
- **Niente redstone accanto al blocco d'ingresso (0, 4, 0)** e **niente redstone sopra i pistoni in alto** (0, 3, 0) e (5, 3, 0). Accenderebbero la porta nel momento sbagliato.
  Il simulatore lo conferma: con una polvere in (0, 4, 1) il circuito non si stabilizza più e continua ad accendersi e spegnersi.
- **Direzioni.** Pistoni con la faccia verde verso la porta. Ripetitori e comparatore con la freccia come nelle tabelle. Comparatore in modalità **confronto**, con la lucina anteriore spenta.
- **La scala deve essere larga esattamente 2**, con pareti piene in x = 1 e x = 4. Sono loro a nascondere le teste dei pistoni e i blocchi della porta quando è aperta.
- **Il blocco della porta deve essere spingibile** e identico al muro.
- **Il tasto si vede**: è sulla parete del pianerottolo. Se vuoi mimetizzarlo, usa un tasto dello stesso materiale del muro, per esempio un tasto di pietra su mattoni di pietra.

## 4. Comportamenti da sapere (non sono errori)

- La **pedana di pietra** si attiva anche con i **mob**, non con gli oggetti. Un mob che passa nel tunnel inverte la porta.
  Tieni il tunnel illuminato. Altrimenti si può mettere la pedana più avanti o usare un'altra soluzione: dimmelo.
- La porta "conta" gli impulsi. Se la si attiva un numero dispari di volte di troppo, per esempio ricalpestando la pedana tornando indietro, resta nello stato opposto a quello che ti aspetti.
  Basta un impulso in più (tasto o pedana) per rimetterla a posto.
- Se premi il tasto **mentre sei ancora sulla pedana**, la lampada non vede un nuovo impulso dalla pedana. È un caso raro, ma prima di premere il tasto scendi dalla pedana.
- Il tunnel si **restringe a 1 blocco** dove c'è la pedana (z = 3), perché non si possa passarle accanto. Se preferisci tenerlo largo 2, serve una seconda pedana collegata alla stessa linea: posso aggiungerla.
- Le coordinate del progetto sono **locali** (x = destra guardando la porta), non quelle di Minecraft. Puoi costruire anche a specchio, purché specchi tutto.

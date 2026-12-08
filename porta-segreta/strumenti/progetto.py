"""Progetto della porta segreta 2x2 (Minecraft Bedrock) come dati + controlli geometrici.

NON e' la ricostruzione del video: il video non era scaricabile da questo ambiente,
quindi questo e' un progetto originale con le stesse misure (6x3x4).

Griglia locale (non sono le coordinate di Minecraft):
  x = 0..5  da sinistra a destra, guardando la porta dal corridoio (dalla scala)
  y = 1..4  strato (1 = il piu' basso, appoggiato al pavimento del tunnel; y=0 e' il terreno)
  z = 0..2  profondita': z=0 piano della porta, z=2 il piu' lontano; il corridoio/scala e' a z<0
Direzioni: "+x" verso destra, "-x" verso sinistra, "+z" verso il fondo (dentro il tunnel),
           "-z" verso il corridoio/scala, "+y" verso l'alto.
Per pistoni, ripetitori e comparatori "direzione" = dove spingono / dove esce il segnale.
Per torce e tasti "direzione" = verso dove sporgono (il blocco di attacco sta dalla parte opposta).

Uso:  python3 progetto.py  -> scrive ../circuito.json e stampa i controlli
"""
import json, os, sys
from collections import Counter

B = []  # blocchi


def add(x, y, z, tipo, ruolo, nota="", dir=None, ritardo=None, verifica=None, gruppo="originale"):
    B.append(dict(x=x, y=y, z=z, tipo=tipo, ruolo=ruolo, nota=nota, direzione=dir,
                  ritardo=ritardo, verifica=verifica, gruppo=gruppo))


# ------------------------------------------------------------------ ORIGINALE (6x3x4)
# Strato 1
add(0, 1, 0, "pistone_appiccicoso", "Pistone in basso a sinistra", "tiene il blocco porta in basso a sinistra", "+x")
add(5, 1, 0, "pistone_appiccicoso", "Pistone in basso a destra", "tiene il blocco porta in basso a destra", "-x")
add(2, 1, 0, "porta", "Blocco porta", "stesso blocco della parete (es. mattoni di pietra)")
add(3, 1, 0, "porta", "Blocco porta", "stesso blocco della parete")
add(0, 1, 1, "blocco_solido", "Blocco alimentato", "la polvere sopra lo alimenta: accende il pistone in basso a sinistra")
add(5, 1, 1, "blocco_solido", "Blocco alimentato", "la polvere sopra lo alimenta: accende il pistone in basso a destra")
for x in (1, 4):
    for z in (1, 2):
        add(x, 1, z, "parete", "Parete del tunnel")
add(0, 1, 2, "riempimento", "Riempimento", "qualsiasi blocco o terra")
add(5, 1, 2, "riempimento", "Riempimento", "qualsiasi blocco o terra")

# Strato 2
add(0, 2, 0, "pistone_appiccicoso", "Pistone in alto a sinistra", "", "+x")
add(5, 2, 0, "pistone_appiccicoso", "Pistone in alto a destra", "", "-x")
add(2, 2, 0, "porta", "Blocco porta", "")
add(3, 2, 0, "porta", "Blocco porta", "")
add(0, 2, 1, "polvere", "Polvere finale sinistra",
    "punta dritta nel fianco del pistone in alto e alimenta il blocco sotto (pistone in basso)",
    verifica="Su Bedrock la polvere che finisce dritta contro il fianco di un pistone lo attiva: controllare che il pistone in alto a sinistra si estenda.")
add(5, 2, 1, "polvere", "Polvere finale destra", "come a sinistra",
    verifica="Come a sinistra: controllare che il pistone in alto a destra si estenda.")
for x in (1, 4):
    for z in (1, 2):
        add(x, 2, z, "parete", "Parete del tunnel")
add(0, 2, 2, "blocco_solido", "Supporto polvere", "regge la polvere dello strato 3")
add(5, 2, 2, "blocco_solido", "Supporto polvere", "regge la polvere dello strato 3")

# Strato 3
add(0, 3, 0, "riempimento", "Riempimento", "NON metterci redstone: tocca il pistone in alto")
add(1, 3, 0, "blocco_solido", "Supporto ripetitore", "regge il ripetitore d'ingresso")
add(2, 3, 0, "parete", "Muro sopra la porta", "visibile dal corridoio")
add(3, 3, 0, "parete", "Muro sopra la porta", "visibile dal corridoio")
add(4, 3, 0, "riempimento", "Riempimento")
add(5, 3, 0, "riempimento", "Riempimento", "NON metterci redstone: tocca il pistone in alto")
add(1, 3, 1, "riempimento", "Riempimento")
add(2, 3, 1, "parete", "Soffitto del tunnel", "sotto la torcia: non le fa da supporto")
add(3, 3, 1, "parete", "Soffitto del tunnel")
add(4, 3, 1, "riempimento", "Riempimento")
add(0, 3, 2, "polvere", "Polvere a gradino sinistra", "scende dal bus (strato 4) verso la polvere finale")
add(1, 3, 2, "blocco_solido", "Supporto bus")
add(2, 3, 2, "blocco_solido", "Soffitto tunnel + supporto bus")
add(3, 3, 2, "blocco_solido", "Soffitto tunnel + supporto bus")
add(4, 3, 2, "blocco_solido", "Supporto bus")
add(5, 3, 2, "polvere", "Polvere a gradino destra", "")

# Strato 4
add(0, 4, 0, "blocco_solido", "Blocco d'ingresso",
    "qui arriva il comando: alimentato = porta APERTA. Non deve toccare polvere.")
add(1, 4, 0, "ripetitore", "Ripetitore d'ingresso", "legge il blocco d'ingresso e alimenta il blocco della torcia", "+x", ritardo=1)
add(2, 4, 0, "blocco_solido", "Blocco della torcia", "quando e' alimentato spegne la torcia (invertitore)")
add(2, 4, 1, "torcia", "Torcia invertitore",
    "torcia a muro attaccata al blocco a z=0; accesa = porta CHIUSA (alimenta il bus)", "+z",
    verifica="Deve essere una torcia a MURO sul lato del blocco della torcia, non appoggiata sul soffitto del tunnel.")
for x in (1, 2, 3, 4):
    add(x, 4, 2, "polvere", "Bus", "porta il segnale della torcia ai due lati")

ARIA_ORIGINALE = [  # celle che DEVONO restare vuote
    (0, 3, 1, "lascia scendere la polvere dal gradino (0,3,2) a (0,2,1)"),
    (5, 3, 1, "lascia scendere la polvere dal gradino (5,3,2) a (5,2,1)"),
    (0, 4, 2, "lascia scendere la polvere dal bus (1,4,2) a (0,3,2)"),
    (5, 4, 2, "lascia scendere la polvere dal bus (4,4,2) a (5,3,2)"),
    (1, 1, 0, "testa del pistone / blocco porta quando e' aperta"),
    (1, 2, 0, "testa del pistone / blocco porta quando e' aperta"),
    (4, 1, 0, "testa del pistone / blocco porta quando e' aperta"),
    (4, 2, 0, "testa del pistone / blocco porta quando e' aperta"),
]
TUNNEL = [(x, y, z) for x in (2, 3) for y in (1, 2) for z in (1, 2)]
# celle libere ma "indifferenti" (aria o terra, purche' senza redstone)
INDIFF = [(3, 4, 0), (4, 4, 0), (5, 4, 0), (0, 4, 1), (1, 4, 1), (3, 4, 1), (4, 4, 1), (5, 4, 1)]

# Comando del circuito originale (fuori dal 6x3x4): una leva sul lato sinistro del blocco d'ingresso
COMANDO_ORIGINALE = dict(x=-1, y=4, z=0, tipo="leva", ruolo="Comando (leva)", direzione="-x",
                         nota="leva attaccata al lato sinistro del blocco d'ingresso: ON = aperta. Sostituita dal comparatore nelle modifiche.",
                         gruppo="comando")

# ------------------------------------------------------------------ AGGIUNTE (tasto + chiusura automatica)
A = "aggiunta"
add(-1, 3, 0, "blocco_solido", "Supporto comparatore", gruppo=A)
add(-1, 4, 0, "comparatore", "Comparatore", "legge la lampada: accesa = 15 = porta aperta. Prende il posto della leva", "+x", gruppo=A)
add(-2, 4, 0, "lampada_rame", "Lampada di rame cerata",
    "cambia stato a ogni impulso (tasto o pedana)", gruppo=A,
    verifica="Serve Bedrock 1.21+. Usare una lampada CERATA (honeycomb) cosi' non si ossida.")
add(-2, 3, -1, "blocco_solido", "Supporto ripetitore", gruppo=A)
add(-2, 4, -1, "ripetitore", "Ripetitore dal tasto", "spinge l'impulso del tasto nella lampada", "+z", ritardo=1, gruppo=A)
add(-2, 3, 1, "blocco_solido", "Supporto ripetitore", gruppo=A)
add(-2, 4, 1, "ripetitore", "Ripetitore dalla pedana", "spinge l'impulso della pedana nella lampada", "-z", ritardo=1, gruppo=A)
# linea del tasto
add(2, 2, -2, "tasto", "Tasto esterno", "tasto di pietra sulla parete sinistra del pianerottolo, 2 blocchi prima della porta", "+x", gruppo=A)
add(1, 2, -2, "parete", "Parete del corridoio (regge il tasto)", "blocco gia' esistente della scala", gruppo=A)
add(0, 1, -2, "blocco_solido", "Supporto polvere", gruppo=A)
add(0, 2, -2, "polvere", "Linea tasto", "presa dal blocco del tasto", gruppo=A)
add(-1, 2, -2, "blocco_solido", "Supporto polvere", gruppo=A)
add(-1, 3, -2, "polvere", "Linea tasto (gradino)", gruppo=A)
add(-2, 3, -2, "blocco_solido", "Supporto polvere", gruppo=A)
add(-2, 4, -2, "polvere", "Linea tasto (in cima)", gruppo=A)
# linea della pedana
add(2, 1, 3, "pedana", "Pedana a pressione di pietra", "3 blocchi dopo la porta, nel tunnel", gruppo=A)
add(2, 0, 3, "terreno", "Pavimento sotto la pedana", gruppo=A)
add(3, 1, 3, "parete", "Restringimento tunnel", "obbliga a passare sulla pedana", gruppo=A)
add(3, 2, 3, "parete", "Restringimento tunnel", "", gruppo=A)
add(1, 0, 3, "terreno", "Supporto ripetitore (pavimento)", gruppo=A)
add(1, 1, 3, "ripetitore", "Ripetitore della pedana", "nella parete sinistra del tunnel, dietro la pedana", "-x", ritardo=1, gruppo=A,
    verifica="Il ripetitore deve prendere il segnale dalla pedana che ha alle spalle. Se non lo fa, sostituirlo con polvere.")
add(1, 2, 3, "parete", "Parete del tunnel sopra il ripetitore", gruppo=A)
add(0, 0, 3, "terreno", "Supporto polvere (pavimento)", gruppo=A)
add(0, 1, 3, "polvere", "Linea pedana", gruppo=A)
add(-1, 1, 3, "blocco_solido", "Supporto polvere", gruppo=A)
add(-1, 2, 3, "polvere", "Linea pedana (gradino)", gruppo=A)
add(-2, 2, 3, "blocco_solido", "Supporto polvere", gruppo=A)
add(-2, 3, 3, "polvere", "Linea pedana (gradino)", gruppo=A)
add(-2, 3, 2, "blocco_solido", "Supporto polvere", gruppo=A)
add(-2, 4, 2, "polvere", "Linea pedana (in cima)", gruppo=A)

ARIA_AGGIUNTE = [
    (0, 3, -2, "lascia salire la polvere da (0,2,-2) a (-1,3,-2)"),
    (-1, 4, -2, "lascia salire la polvere da (-1,3,-2) a (-2,4,-2)"),
    (0, 2, 3, "lascia salire la polvere da (0,1,3) a (-1,2,3)"),
    (-1, 3, 3, "lascia salire la polvere da (-1,2,3) a (-2,3,3)"),
    (-2, 4, 3, "lascia salire la polvere da (-2,3,3) a (-2,4,2)"),
    (-1, 4, -1, "fianco del comparatore: niente redstone"),
    (-1, 4, 1, "fianco del comparatore: niente redstone"),
]

# Contesto (solo disegno): scala che scende verso la porta e tunnel che prosegue
CONTESTO = dict(
    pianerottolo=[(x, z) for x in (2, 3) for z in (-1, -2)],
    gradini=[(x, s, -2 - s) for x in (2, 3) for s in (1, 2, 3, 4)],  # gradino alto s a z=-2-s
    tunnel_oltre=[(x, z) for x in (2,) for z in (3, 4, 5)] + [(3, 4), (3, 5)],
)

# ------------------------------------------------------------------ CONTROLLI
NEEDS_SUPPORT = {"polvere", "ripetitore", "comparatore", "pedana"}
SOLID = {"blocco_solido", "parete", "riempimento", "porta", "terreno", "lampada_rame"}


def check():
    err, pos = [], {}
    for b in B:
        k = (b["x"], b["y"], b["z"])
        if k in pos:
            err.append(f"sovrapposizione in {k}")
        pos[k] = b
    aria = [a[:3] for a in ARIA_ORIGINALE + ARIA_AGGIUNTE] + TUNNEL
    for a in aria:
        if a in pos:
            err.append(f"cella che deve restare vuota occupata: {a}")
    # supporti (y=0 e' terreno naturale se non indicato)
    for k, b in pos.items():
        if b["tipo"] in NEEDS_SUPPORT:
            below = (k[0], k[1] - 1, k[2])
            if k[1] - 1 > 0 and (below not in pos or pos[below]["tipo"] not in SOLID):
                err.append(f"{b['tipo']} in {k} senza blocco solido sotto")
    # gradini di polvere: la cella sopra la polvere piu' bassa deve essere vuota
    dust = [k for k, b in pos.items() if b["tipo"] == "polvere"]
    for (x1, y1, z1) in dust:
        for (x2, y2, z2) in dust:
            if y2 == y1 + 1 and abs(x1 - x2) + abs(z1 - z2) == 1:
                above = (x1, y1 + 1, z1)
                if above in pos and pos[above]["tipo"] in SOLID:
                    err.append(f"gradino {(x1,y1,z1)}->{(x2,y2,z2)} tagliato da blocco in {above}")
    # pistoni: niente polvere/sorgenti accanto al blocco d'ingresso
    for d in [(1, 0, 0), (-1, 0, 0), (0, 0, 1), (0, 0, -1), (0, 1, 0), (0, -1, 0)]:
        n = (0 + d[0], 4 + d[1], 0 + d[2])
        if n in pos and pos[n]["tipo"] == "polvere":
            err.append(f"polvere accanto al blocco d'ingresso in {n}")
    # misure
    orig = [k for k, b in pos.items() if b["gruppo"] == "originale"] + aria[:0]
    allorig = orig + [a[:3] for a in ARIA_ORIGINALE] + TUNNEL + INDIFF
    def bbox(ps):
        r = [(min(p[i] for p in ps), max(p[i] for p in ps)) for i in range(3)]
        return r, tuple(hi - lo + 1 for lo, hi in r)
    r0, d0 = bbox(allorig)
    comp = [k for k, b in pos.items() if b["tipo"] not in ("terreno",)]
    r1, d1 = bbox(comp)
    return err, (r0, d0), (r1, d1), len(set(allorig))


def materiali(gruppo):
    c = Counter(b["tipo"] for b in B if b["gruppo"] == gruppo)
    return dict(sorted(c.items()))


if __name__ == "__main__":
    err, (r0, d0), (r1, d1), ncelle = check()
    print("Errori:", err or "nessuno")
    print("Originale: intervalli x,y,z =", r0, "misure (L x H x P) =", d0, "celle descritte =", ncelle, "/ 72")
    print("Con modifiche (senza il terreno y=0):", r1, "misure =", d1)
    print("Materiali originale:", materiali("originale"))
    print("Materiali aggiunte:", materiali("aggiunta"))
    out = dict(
        avviso="Progetto ORIGINALE, non ricostruito dal video (download bloccato). Stesse misure richieste: 6x3x4.",
        sistema_coordinate=__doc__.split("Griglia locale")[1].split("Uso:")[0].strip(),
        misure_originale=dict(lunghezza_x=d0[0], altezza_y=d0[1], profondita_z=d0[2]),
        misure_con_modifiche=dict(lunghezza_x=d1[0], altezza_y=d1[1], profondita_z=d1[2],
                                  intervalli=dict(x=r1[0], y=r1[1], z=r1[2])),
        attivazione="segnale fisso: blocco d'ingresso alimentato = porta aperta, spento = chiusa",
        blocchi=B,
        comando_originale=COMANDO_ORIGINALE,
        aria_obbligatoria=[dict(x=a[0], y=a[1], z=a[2], motivo=a[3], gruppo=g)
                           for L, g in ((ARIA_ORIGINALE, "originale"), (ARIA_AGGIUNTE, "aggiunta")) for a in L],
        tunnel=[dict(x=t[0], y=t[1], z=t[2]) for t in TUNNEL],
        contesto=CONTESTO,
        materiali=dict(originale=materiali("originale"), aggiunte=materiali("aggiunta")),
    )
    dst = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "circuito.json")
    with open(dst, "w") as f:
        json.dump(out, f, ensure_ascii=False, indent=1)
    sys.exit(1 if err else 0)

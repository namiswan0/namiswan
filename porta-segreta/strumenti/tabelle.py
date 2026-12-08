"""Genera le tabelle strato per strato (Markdown) da circuito.json. Uso: python3 tabelle.py > tabelle.md"""
import json, os
D = json.load(open(os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "circuito.json")))
SIG = {"pistone_appiccicoso": "P", "porta": "D", "polvere": "r", "ripetitore": "R", "comparatore": "C",
       "torcia": "T", "blocco_solido": "S", "parete": "#", "riempimento": "f", "lampada_rame": "L",
       "tasto": "b", "pedana": "_", "leva": "l", "terreno": "="}
ARROW = {"+x": "→", "-x": "←", "+z": "↑", "-z": "↓"}
NOMI = {"pistone_appiccicoso": "pistone appiccicoso", "porta": "blocco porta", "polvere": "polvere di redstone",
        "ripetitore": "ripetitore", "comparatore": "comparatore", "torcia": "torcia di redstone (a muro)",
        "blocco_solido": "blocco solido", "parete": "parete/soffitto", "riempimento": "riempimento",
        "lampada_rame": "lampada di rame cerata", "tasto": "tasto di pietra", "pedana": "pedana a pressione di pietra",
        "terreno": "pavimento (esiste gia')"}
DIRN = {"+x": "verso destra (+x)", "-x": "verso sinistra (−x)", "+z": "verso il fondo/tunnel (+z)", "-z": "verso la scala (−z)"}
air = {(a["x"], a["y"], a["z"]): a for a in D["aria_obbligatoria"]}
tun = {(t["x"], t["y"], t["z"]) for t in D["tunnel"]}


def mappa(y, gruppi, xr, zr):
    pos = {(b["x"], b["y"], b["z"]): b for b in D["blocchi"] if b["gruppo"] in gruppi}
    righe = ["| z \\ x | " + " | ".join(str(x) for x in xr) + " |", "|---|" + "---|" * len(xr)]
    for z in reversed(zr):  # il fondo in alto, la scala in basso: come guardare la pianta dall'alto
        cel = []
        for x in xr:
            b = pos.get((x, y, z))
            if b:
                s = SIG[b["tipo"]] + ARROW.get(b.get("direzione") or "", "")
                if b["gruppo"] == "aggiunta": s = "**" + s + "**"
                if b.get("verifica"): s += "⚠"
            elif (x, y, z) in air and (air[(x, y, z)]["gruppo"] in gruppi):
                s = "✕"
            elif (x, y, z) in tun:
                s = "·"
            else:
                s = " "
            cel.append(s)
        righe.append(f"| {z} | " + " | ".join(cel) + " |")
    return "\n".join(righe)


def elenco(y, gruppo):
    out = []
    for b in sorted([b for b in D["blocchi"] if b["y"] == y and b["gruppo"] == gruppo and b["tipo"] not in ("parete", "riempimento", "terreno")],
                    key=lambda b: (b["z"], b["x"])):
        d = f", {DIRN[b['direzione']]}" if b.get("direzione") in DIRN else ""
        r = f", ritardo {b['ritardo']}" if b.get("ritardo") else ""
        v = " ⚠ *da verificare*" if b.get("verifica") else ""
        out.append(f"- ({b['x']}, {b['y']}, {b['z']}) **{NOMI[b['tipo']]}**{d}{r}: {b['ruolo'].lower()}" + (f"; {b['nota']}" if b['nota'] else "") + v)
    for (x, yy, z), a in sorted(air.items(), key=lambda k: (k[0][2], k[0][0])):
        if yy == y and a["gruppo"] == gruppo and not a["motivo"].startswith("testa"):
            out.append(f"- ({x}, {y}, {z}) ✕ **lasciare VUOTA**: {a['motivo']}")
    return "\n".join(out)


print("### Circuito originale (6 × 3 × 4)\n")
for y in (1, 2, 3, 4):
    print(f"#### Strato {y}\n\n{mappa(y, ('originale',), range(0, 6), range(0, 3))}\n\n{elenco(y, 'originale')}\n")
print("### Con le modifiche (8 × 6 × 4, le aggiunte sono in **grassetto**)\n")
for y in (0, 1, 2, 3, 4):
    t = "Pavimento (y = 0)" if y == 0 else f"Strato {y}"
    print(f"#### {t}\n\n{mappa(y, ('originale', 'aggiunta'), range(-2, 6), range(-2, 4))}\n\n{elenco(y, 'aggiunta')}\n")

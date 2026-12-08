"""Mini-simulatore a regole della redstone usata in questo progetto (NON e' Minecraft).

Serve a trovare errori di collegamento: un blocco nel posto sbagliato, segnali che toccano
cio' che non devono. Le regole sono quelle di Bedrock come le applico nel progetto
(niente quasi-connettivita'); i tempi sono ignorati, conta solo lo stato stabile.
Uso: python3 simula.py   (esce con codice 1 se un controllo fallisce)
"""
import json, os, sys

D = json.load(open(os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "circuito.json")))
V = {"+x": (1, 0, 0), "-x": (-1, 0, 0), "+z": (0, 0, 1), "-z": (0, 0, -1), "+y": (0, 1, 0)}
H4 = [(1, 0, 0), (-1, 0, 0), (0, 0, 1), (0, 0, -1)]
N6 = H4 + [(0, 1, 0), (0, -1, 0)]
SOLID = {"blocco_solido", "parete", "riempimento", "porta", "terreno", "lampada_rame"}
add = lambda a, b: (a[0] + b[0], a[1] + b[1], a[2] + b[2])
neg = lambda v: (-v[0], -v[1], -v[2])


def build(con_modifiche):
    W = {}
    for b in D["blocchi"]:
        if b["gruppo"] == "originale" or con_modifiche:
            W[(b["x"], b["y"], b["z"])] = dict(b)
    if not con_modifiche:
        c = D["comando_originale"]; W[(c["x"], c["y"], c["z"])] = dict(c)
    for x in range(-4, 8):  # terreno sotto tutto
        for z in range(-4, 7):
            W.setdefault((x, 0, z), dict(tipo="terreno"))
    return W


class Sim:
    def __init__(self, W):
        self.W = W
        self.on = {}        # componente -> acceso (torcia, ripetitore, comparatore, leva, tasto, pedana)
        self.dust = {}      # polvere -> potenza 0..15
        self.lit = {}       # lampada -> accesa
        self.lastp = {}     # lampada -> era alimentata
        for k, b in W.items():
            if b["tipo"] == "torcia": self.on[k] = True
            if b["tipo"] in ("leva", "tasto", "pedana", "ripetitore", "comparatore"): self.on[k] = False
            if b["tipo"] == "lampada_rame": self.lit[k] = False; self.lastp[k] = False

    def t(self, k): return self.W.get(k, {}).get("tipo")
    def solid(self, k): return self.t(k) in SOLID

    def attach(self, k):  # blocco a cui e' attaccata torcia/tasto/leva/pedana
        b = self.W[k]
        if b["tipo"] == "pedana": return add(k, (0, -1, 0))
        return add(k, neg(V[b["direzione"]]))

    def dust_links(self, k):
        out = []
        for h in H4:
            n = add(k, h)
            tn = self.t(n)
            if tn == "polvere": out.append(h); continue
            if tn in ("ripetitore", "comparatore") and V[self.W[n]["direzione"]] in (h, neg(h)): out.append(h); continue
            if tn in ("torcia", "tasto", "leva"): out.append(h); continue
            up, dn = add(n, (0, 1, 0)), add(n, (0, -1, 0))
            if self.t(up) == "polvere" and not self.solid(add(k, (0, 1, 0))): out.append(h); continue
            if self.t(dn) == "polvere" and not self.solid(n): out.append(h); continue
        return out

    def dust_points(self, k):
        L = self.dust_links(k)
        if len(L) == 0: return H4
        if len(L) == 1: return [L[0], neg(L[0])]
        return L

    def src_into(self, k, n):  # la sorgente in n alimenta direttamente la posizione k?
        b = self.W.get(n);
        if not b: return False
        tp, d = b["tipo"], add(k, neg(n))
        if tp == "torcia": return self.on[n] and n != k and self.attach(n) != k
        if tp in ("tasto", "leva", "pedana"): return self.on[n]
        if tp in ("ripetitore", "comparatore"): return self.on[n] and V[b["direzione"]] == d
        if tp == "polvere": return self.dust[n] > 0 and (d == (0, -1, 0) or d in self.dust_points(n))
        return False

    def strong(self, k):  # blocco alimentato "forte"
        if not self.solid(k): return False
        for h in N6:
            n = add(k, h); b = self.W.get(n)
            if not b: continue
            tp = b["tipo"]
            if tp == "torcia" and self.on[n] and h == (0, -1, 0): return True
            if tp in ("ripetitore", "comparatore") and self.on[n] and V[b["direzione"]] == neg(h): return True
            if tp in ("tasto", "leva", "pedana") and self.on[n] and self.attach(n) == k: return True
        return False

    def powered_block(self, k):  # forte o debole
        if not self.solid(k): return False
        if self.strong(k): return True
        return any(self.t(add(k, h)) == "polvere" and self.src_into(k, add(k, h)) for h in N6)

    def mech_powered(self, k, front=None):  # pistone / lampada
        for h in N6:
            if front is not None and h == front: continue
            n = add(k, h)
            if self.src_into(k, n): return True
            if self.powered_block(n): return True
        return False

    def step(self):
        ch = False
        # polvere: rilassamento
        for k in [k for k, b in self.W.items() if b["tipo"] == "polvere"]: self.dust.setdefault(k, 0)
        for _ in range(40):
            new = {}
            for k in self.dust:
                p = 0
                for h in N6:
                    n = add(k, h); tn = self.t(n)
                    if tn in ("torcia", "tasto", "leva", "pedana", "ripetitore", "comparatore") and self.src_into(k, n): p = 15
                    if self.strong(n): p = 15
                for h in self.dust_links(k):
                    for dy in (0, 1, -1):
                        n = add(add(k, h), (0, dy, 0))
                        if n in self.dust: p = max(p, self.dust[n] - 1)
                new[k] = p
            if new == self.dust: break
            self.dust = new
        for k, b in self.W.items():
            tp = b["tipo"]
            if tp == "torcia":
                v = not self.powered_block(self.attach(k))
            elif tp == "ripetitore":
                back = add(k, neg(V[b["direzione"]]))
                v = self.src_into(k, back) or self.powered_block(back)
            elif tp == "comparatore":
                back = add(k, neg(V[b["direzione"]]))
                v = self.t(back) == "lampada_rame" and self.lit[back]
            elif tp == "lampada_rame":
                p = self.mech_powered(k)
                if p and not self.lastp[k]: self.lit[k] = not self.lit[k]; ch = True
                self.lastp[k] = p; continue
            else:
                continue
            if self.on[k] != v: self.on[k] = v; ch = True
        return ch

    def settle(self):
        for _ in range(60):
            if not self.step(): return
        raise RuntimeError("non si stabilizza (clock o burnout?)")

    def pistons(self):
        return {k: self.mech_powered(k, front=V[b["direzione"]]) for k, b in self.W.items() if b["tipo"] == "pistone_appiccicoso"}

    def door(self):
        P = self.pistons().values()
        if all(P): return "CHIUSA"
        if not any(P): return "APERTA"
        return "META' (errore!)"


fails = []
def expect(what, got, want):
    ok = got == want
    print(f"  {'OK ' if ok else 'ERR'} {what}: {got}" + ("" if ok else f" (atteso {want})"))
    if not ok: fails.append(what)

print("== Circuito originale con la leva")
s = Sim(build(False)); s.settle()
expect("leva OFF", s.door(), "CHIUSA")
s.on[(-1, 4, 0)] = True; s.settle(); expect("leva ON", s.door(), "APERTA")
s.on[(-1, 4, 0)] = False; s.settle(); expect("leva di nuovo OFF", s.door(), "CHIUSA")

print("== Con le modifiche (lampada di rame)")
s = Sim(build(True)); s.settle()
TASTO, PEDANA = (2, 2, -2), (2, 1, 3)
def impulso(k, nome):
    s.on[k] = True; s.settle(); during = s.door()
    s.on[k] = False; s.settle()
    print(f"  ... {nome} (porta durante l'impulso: {during})")
expect("partenza", s.door(), "CHIUSA")
impulso(TASTO, "premo il tasto fuori");         expect("dopo il tasto", s.door(), "APERTA")
impulso(PEDANA, "entro e calpesto la pedana");   expect("dopo la pedana", s.door(), "CHIUSA")
impulso(PEDANA, "per uscire ricalpesto la pedana"); expect("pedana dall'interno", s.door(), "APERTA")
impulso(TASTO, "esco e premo il tasto fuori");   expect("tasto da fuori", s.door(), "CHIUSA")
for _ in range(3): impulso(TASTO, "altri impulsi col tasto")
expect("3 impulsi in piu' (dispari)", s.door(), "APERTA")
print("\nRISULTATO:", "tutto ok" if not fails else f"{len(fails)} controlli falliti: {fails}")
sys.exit(1 if fails else 0)

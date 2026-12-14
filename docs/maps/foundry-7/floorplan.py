# Draws Foundry 7's greybox floor plans (ground and upper deck) as SVG.
# Coordinates in metres: x east, z south, origin at the furnace's centre.
# Usage: python3 docs/maps/foundry-7/floorplan.py [output dir]
# (defaults to this script's folder).
import os
import sys
out = sys.argv[1] if len(sys.argv) > 1 else os.path.dirname(os.path.abspath(__file__))
S = 7  # px per metre
X0, Z0, X1, Z1 = -56, -44, 56, 64
W, H = (X1 - X0) * S, (Z1 - Z0) * S

BG, CARD, BORDER, FG, MUTED, GOLD = "#0e0d12", "#15131b", "#2a2633", "#ece6da", "#9c95a8", "#d6ae5c"
TIER = {"low": "#6fcb8e", "mid": "#72a9f2", "high": "#e8a33d", "none": "#9c95a8"}

def px(x, z): return ((x - X0) * S, (z - Z0) * S)

def rect(x0, z0, x1, z1, fill=CARD, stroke=BORDER, sw=1.5, dash=None, op=1):
    a, b = px(x0, z0); c, d = px(x1, z1)
    da = f' stroke-dasharray="{dash}"' if dash else ""
    return f'<rect x="{a}" y="{b}" width="{c-a}" height="{d-b}" fill="{fill}" fill-opacity="{op}" stroke="{stroke}" stroke-width="{sw}"{da}/>'

def text(x, z, s, size=13, color=FG, weight=400, anchor="middle", family="Geist, Inter, sans-serif"):
    a, b = px(x, z)
    return f'<text x="{a}" y="{b}" font-family="{family}" font-size="{size}" font-weight="{weight}" fill="{color}" text-anchor="{anchor}">{s}</text>'

def room(num, name, x0, z0, x1, z1, tier, note="", ceil=""):
    cx, cz = (x0 + x1) / 2, (z0 + z1) / 2
    els = [rect(x0, z0, x1, z1, fill=TIER[tier], stroke=TIER[tier], sw=1.5, op=0.10),
           rect(x0, z0, x1, z1, fill="none", stroke=TIER[tier], sw=1.5)]
    if not name:
        return els
    els.append(text(cx, cz - 0.6, f"{num} · {name}" if num else name, 14, FG, 600))
    sub = f"{abs(x1-x0)}×{abs(z1-z0)} m" + (f" · ceiling {ceil}" if ceil else "")
    els.append(text(cx, cz + 2.0, sub, 11, MUTED, family="Geist Mono, monospace"))
    if note:
        els.append(text(cx, cz + 4.2, note, 11, MUTED))
    return els

def vtext(x, z, s, size=11, color=None):
    X, Y = px(x, z)
    return f'<text x="{X:.1f}" y="{Y:.1f}" font-size="{size}" fill="{color or MUTED}" font-family="Geist, Inter, sans-serif" font-weight="600" text-anchor="middle" transform="rotate(-90 {X:.1f} {Y:.1f})">{s}</text>'

def door(x, z, w, vertical=False):
    # a gap marker: gold bar across a wall
    if vertical:
        return rect(x - 0.4, z - w / 2, x + 0.4, z + w / 2, fill=GOLD, stroke=GOLD, sw=0)
    return rect(x - w / 2, z - 0.4, x + w / 2, z + 0.4, fill=GOLD, stroke=GOLD, sw=0)

def stair(x0, z0, x1, z1, label):
    els = [rect(x0, z0, x1, z1, fill="#b39af7", stroke="#b39af7", sw=1.2, op=0.25)]
    els.append(text((x0 + x1) / 2, (z0 + z1) / 2 + 0.5, label, 11, "#b39af7", 600))
    return els

def marker(x, z, label, color, shape="circle"):
    a, b = px(x, z)
    if shape == "circle":
        m = f'<circle cx="{a}" cy="{b}" r="{1.6*S}" fill="{color}" fill-opacity="0.18" stroke="{color}" stroke-width="2"/>'
    else:  # diamond
        r = 1.6 * S
        m = f'<polygon points="{a},{b-r} {a+r},{b} {a},{b+r} {a-r},{b}" fill="{color}" fill-opacity="0.18" stroke="{color}" stroke-width="2"/>'
    return [m, text(x, z + 0.5, label, 11, color, 700)]

def frame(title, subtitle, body, legend):
    s = [f'<svg xmlns="http://www.w3.org/2000/svg" width="{W}" height="{H}" viewBox="0 0 {W} {H}">',
         f'<rect width="{W}" height="{H}" fill="{BG}"/>']
    # 4 m grid
    for gx in range(X0, X1 + 1, 4):
        a, _ = px(gx, 0)
        s.append(f'<line x1="{a}" y1="0" x2="{a}" y2="{H}" stroke="#ece6da" stroke-opacity="{0.07 if gx % 20 else 0.14}"/>')
    for gz in range(Z0, Z1 + 1, 4):
        _, b = px(0, gz)
        s.append(f'<line x1="0" y1="{b}" x2="{W}" y2="{b}" stroke="#ece6da" stroke-opacity="{0.07 if gz % 20 else 0.14}"/>')
    s.append(rect(-48, -36, 48, 36, fill="none", stroke=FG, sw=3))  # outer wall
    s += body
    s.append(text(X0 + 2, Z0 + 3, title, 20, FG, 700, "start", "Cinzel, Georgia, serif"))
    s.append(text(X0 + 2, Z0 + 5.6, subtitle, 12, GOLD, 500, "start", "Geist Mono, monospace"))
    ly = Z1 - 5
    lx = X0 + 2
    for color, label in legend:
        a, b = px(lx, ly)
        s.append(f'<rect x="{a}" y="{b-10}" width="12" height="12" fill="{color}" fill-opacity="0.6"/>')
        s.append(text(lx + 2.4, ly, label, 11, MUTED, anchor="start"))
        lx += len(label) * 1.0 + 5
    # scale bar: 20 m
    a, b = px(X0 + 2, Z1 - 1.5); c, _ = px(X0 + 22, Z1 - 1.5)
    s.append(f'<line x1="{a}" y1="{b}" x2="{c}" y2="{b}" stroke="{FG}" stroke-width="2"/>')
    s.append(text(X0 + 24, Z1 - 1.1, "20 m · grid 4 m · north up · x east, z south, origin at the furnace", 11, MUTED, anchor="start"))
    s.append("</svg>")
    return "\n".join(s)

legend = [(TIER["low"], "low loot"), (TIER["mid"], "mid loot"), (TIER["high"], "high loot"), ("#b39af7", "stairs (ramps)"),
          (GOLD, "openings"), ("#4cc38a", "extraction"), ("#e5484d", "party spawn")]

# ---------- ground floor (y = 0) ----------
PROP = "#3a3446"
g = []
g += room("", "", -48, -36, 48, -20, "mid")
g.append(text(0, -24.6, "3 · Scriptorium Line", 14, FG, 600))
g.append(text(0, -22.2, "96×16 m · open to the roof (16 m) · the long sightline", 11, MUTED, family="Geist Mono, monospace"))
g += room("", "", -48, -20, -22, 20, "low")
g.append(text(-34.5, -18.4, "2 · Seedhouse", 13, FG, 600))
# Seedhouse: vats (5 moved out of line), crystal bursts, the dosing walk.
VAT, CRYSTAL, WALK = "#2f5c5c", "#9fd3d8", "#b39af7"
for vx, vz in [(-43, -15), (-43, -3), (-43, 3), (-43, 15), (-31, -9), (-31, -3), (-31, 3), (-31, 9),
               (-40, -9), (-34, -9), (-28, -9), (-28, 3), (-40, 9)]:
    g.append(rect(vx - 1.5, vz - 1.5, vx + 1.5, vz + 1.5, fill=VAT, stroke="#3f7676", sw=1))
for bx, bz in [(-31, -6), (-34, 0), (-31, 6)]:
    a, b = px(bx, bz); r = 1.3 * S
    g.append(f'<polygon points="{a},{b-r} {a+r},{b} {a},{b+r} {a-r},{b}" fill="{CRYSTAL}" fill-opacity="0.7"/>')
g.append(rect(-38.5, -10.5, -35.5, 10.5, fill=WALK, stroke=WALK, sw=1.2, op=0.3))
g += stair(-38.5, 10.5, -35.5, 16.4, "↑N")
g.append(vtext(-37, 0, "dosing walk · +3.2 m", 10, WALK))
for x0, z0, x1, z1 in [(-38.5, -16.5, -35.5, -13.5), (-38.3, -13.3, -35.7, -10.7), (-32.3, -15.8, -29.7, -14.2),
                       (-44.4, -19.8, -41.6, -17.6), (-41.4, 13.6, -38.6, 19.8), (-35.4, 13.6, -32.6, 16.4),
                       (-32.2, 14.3, -29.8, 15.7), (-47.8, -7.4, -44.8, -4.6), (-47.8, 4.6, -44.8, 7.4),
                       (-25.8, -19.6, -22.4, -14.2), (-25.8, -5.0, -22.4, -2.4)]:
    g.append(rect(x0, z0, x1, z1, fill=PROP, stroke="#4a4458", sw=1))
g.append(text(-32, -12, "harvest", 10, MUTED))
g.append(text(-27.5, 12.6, "seeding", 10, MUTED))
g += room("", "", -22, -20, -14, 20, "none", "", "")
g.append(vtext(-18, -8, "Pipe Gallery · 8×40 m"))
g += room("5", "Lantern Furnace", -14, -14, 14, 14, "high", "open to the roof", "16 m")
g += room("", "", 14, -20, 22, 20, "none")
g.append(vtext(18, -4, "Loading Spine · 8×40 m"))
g += room("6", "Ringing Room", 22, -20, 48, 20, "mid", "rows of call-test booths", "6 m")
g += room("", "", -48, 20, -4, 36, "low")
g.append(text(-25, 34.6, "1 · Freight Receiving · 44×16 m · open to the roof", 12, FG, 600))
# Receiving dressing: the order cargo moves in (weigh, stage, lift) gives the cover.
for x0, z0, x1, z1 in [(-46, 22, -39, 22.3), (-46, 31.7, -39, 32),        # lift barriers
                       (-41.7, 24.4, -39.3, 25.6), (-41.7, 28.9, -39.3, 30.1),  # waiting loads
                       (-34.2, 26, -31.8, 27.2), (-34.2, 30, -31.8, 31.2),    # inbound lane
                       (-20, 25, -18, 28), (-20.95, 31, -18.55, 32.2),        # cask stack, outbound
                       (-27, 20.2, -15, 21.6),                                # racking
                       (-15.3, 28.7, -14.7, 29.3), (-9.3, 28.7, -8.7, 29.3),  # ward arch
                       (-12.8, 28.2, -11.2, 29.8), (-8.2, 30, -7.4, 31),      # cask on scale, console
                       (-9, 20.2, -4.2, 25.3)]:                               # office
    g.append(rect(x0, z0, x1, z1, fill=PROP, stroke="#4a4458", sw=1))
g.append(rect(-14.5, 27, -9.5, 31, fill="none", stroke="#4a4458", sw=1, dash="3 2"))
g.append(text(-21, 23.6, "racking", 10, MUTED))
g.append(text(-19, 29.6, "casks", 10, MUTED))
g.append(text(-33, 29.2, "staging", 10, MUTED))
g.append(text(-12, 32.6, "weigh &amp; ward", 10, MUTED))
g.append(text(-6.6, 26.6, "office", 10, MUTED))
g += room("", "", -4, 20, 8, 36, "none")
g.append(text(2, 22.8, "Gate Lobby", 12, FG, 600))
g += room("9", "Quarters &amp; Canteen", 8, 20, 48, 36, "low", "canteen west · bunks east", "6 m")
# furnace cage
a, b = px(0, 0)
g.append(f'<circle cx="{a}" cy="{b}" r="{5*S}" fill="none" stroke="{TIER["high"]}" stroke-width="2" stroke-dasharray="6 4"/>')
g.append(text(0, 6.6, "ward cage r 5 m", 11, TIER["high"]))
# conveyor
for c0, c1 in [(-44, -21), (-19, -1), (1, 19), (21, 44)]:
    g.append(rect(c0, -29, c1, -27, fill="#2a2633", stroke="#332e3d"))
g.append(text(0, -31.4, "conveyor (waist-high cover) · gantry overhead at +6 m", 11, MUTED))
# doors (ground)
g += [door(-35, -20, 4), door(0, -20, 6), door(35, -20, 4),        # into scriptorium
      door(-22, -12, 3, True), door(-22, 0, 4, True), door(-14, 0, 4, True),  # seedhouse - ring - furnace
      door(0, -14, 6), door(14, 0, 4, True), door(22, -4, 4, True), door(22, 8, 4, True),
      door(0, 14, 6),
      door(-30, 20, 4), door(-12, 20, 4), door(-4, 28, 4, True), door(8, 28, 4, True),
      door(2, 20, 6), door(18, 20, 4), door(35, 20, 4),
      door(-48, -30, 3, True), door(48, 28, 3, True), door(-26, 36, 8), door(-12, 36, 8), door(2, 36, 6)]
# stairs
g += stair(-26, 8, -22, 19, "ST1 ↑N")
g += stair(-13, -14, -9, -3, "ST2 ↑N")
g += stair(9, 3, 13, 14, "ST3 ↑S")
g += stair(0, 24, 4, 35, "ST4 ↑N")
g += stair(40, 21, 44, 32, "ST5 ↑N")
g += stair(-46, -35.6, -35, -32.4, "T-W ↑E")
g += stair(35, -35.6, 46, -32.4, "T-E ↑W")
# extraction & spawns
g += [rect(-46, 22, -36, 32, fill="#4cc38a", stroke="#4cc38a", sw=2, op=0.15)]
g.append(text(-41, 26.6, "E1", 12, "#4cc38a", 700))
g.append(text(-41, 28.8, "freight lift", 11, "#4cc38a", 600))
g += [rect(44, -28, 48, -24, fill="#4cc38a", stroke="#4cc38a", sw=2, op=0.15, dash="5 3")]
g.append(text(39, -25.6, "E3 airlock", 11, "#4cc38a", 700))
g += marker(-13, 42.5, "A", "#e5484d")
g.append(text(-6, 47.2, "spawn A · dock apron (outside)", 11, MUTED))
g += marker(-52, -30, "B", "#e5484d")
g += marker(52, 28, "C", "#e5484d")
g.append(rect(-48, 36, 10, 44, fill="none", stroke=BORDER, dash="6 4"))
g.append(text(-42, 40, "dock apron", 11, MUTED))
# the freighter, berthed stern-first at the west dock door; walk-through hold
for x0, z0, x1, z1 in [(-34.5, 44, -32, 52), (-20, 46, -17.5, 52)]:       # nacelles
    g.append(rect(x0, z0, x1, z1, fill=PROP, stroke="#4a4458", sw=1))
g.append(rect(-32, 36.2, -20, 55, fill="none", stroke=FG, sw=2))
g.append(door(-20, 42.5, 3, True))
g.append(text(-26, 47, "freighter", 12, FG, 600))
g.append(text(-26, 49.2, "open hold · side hatch", 10, MUTED))
open(f"{out}/ground.svg", "w").write(frame("Foundry 7 · Ground floor", "y = 0 m · 96 × 72 m footprint", g, legend))

# ---------- upper deck (y = +6) ----------
u = []
# voids
u.append(rect(-48, -36, 48, -20, fill="none", stroke=BORDER, dash="6 4"))
u.append(text(0, -34, "Scriptorium below (open to the roof)", 11, MUTED))
u.append(rect(-48, 20, -4, 36, fill="none", stroke=BORDER, dash="6 4"))
u.append(text(-26, 28, "Receiving below (open to the roof)", 11, MUTED))
# gantry
u += room("", "", -31, -30, 31, -27, "mid")
u += room("", "", -35, -36, -31, -27, "mid")
u += room("", "", 31, -36, 35, -27, "mid")
u += room("", "", -2, -27, 2, -20, "mid")
u.append(text(-17, -30.8, "Gantry · 70 m catwalk, 6 m over the conveyor", 11, TIER["mid"], 600))
u += stair(-46, -35.6, -35, -32.4, "T-W ↑E")
u += stair(35, -35.6, 46, -32.4, "T-E ↑W")
# choir loft ring
u.append(rect(-20, -20, 20, 20, fill=TIER["mid"], stroke=TIER["mid"], sw=1.5, op=0.10))
u.append(rect(-20, -20, 20, 20, fill="none", stroke=TIER["mid"], sw=1.5))
u.append(rect(-14, -14, 14, 14, fill=BG, stroke=TIER["high"], sw=1.5, dash="6 4"))
u.append(text(0, -0.5, "furnace atrium (void)", 13, TIER["high"], 600))
u.append(text(0, 2, "railing · the loft looks down 6 m", 11, MUTED))
u.append(text(0, -16.4, "4 · Choir Loft", 14, FG, 600))
u.append(text(0, 17.6, "6 m ring gallery around the void", 11, MUTED))
u += room("7", "Server Chapel", -44, -14, -22, 12, "mid", "racks as pews · uplink altar", "10 m")
u += room("8", "Bond Vault", 22, -18, 34, -6, "high", "open for now", "4 m")
u += room("10", "Executive Suite", 22, -4, 44, 16, "high", "glass wall to the atrium", "4 m")
u.append(text(33, 13.6, "pod bay on the east wall", 11, MUTED))
u.append(text(-35, -17, "Open deck", 12, MUTED, 600))
u.append(text(-35, 16, "over the Seedhouse", 11, MUTED))
u.append(text(35, 18.6, "Open deck over the Ringing Room and Quarters", 11, MUTED, 600))
u.append(text(24, 29, "the rest of the +6 deck is walkable", 11, MUTED))
u += [door(0, -20, 4), door(-20, 0, 4, True), door(-22, 0, 4, True),
      door(20, -16, 3, True), door(22, -16, 3, True), door(20, 6, 4, True), door(22, 6, 4, True),
      door(2, 20, 6), door(-24, 12, 4), door(34, 16, 4), door(44, 6, 3, True)]
u += stair(-26, 8, -22, 19, "ST1")
u += stair(-13, -14, -9, -3, "ST2")
u += stair(9, 3, 13, 14, "ST3")
u += stair(0, 24, 4, 35, "ST4")
u += stair(40, 21, 44, 32, "ST5")
u.append(text(-40, 7.4, "◂ breaker", 11, GOLD, 600))
u.append(text(38, 3.4, "console ▸", 11, GOLD, 600))
u += [rect(44, 2, 48, 10, fill="#4cc38a", stroke="#4cc38a", sw=2, op=0.2, dash="5 3")]
u.append(text(46, 0.6, "E2 pod", 11, "#4cc38a", 700))
open(f"{out}/upper.svg", "w").write(frame("Foundry 7 · Upper deck", "y = +6 m · loft, chapel, vault, suite, gantry", u, legend))
print("ok")

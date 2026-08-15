# Horizontal (fans-down) GPU mount — GIGABYTE AORUS RTX 5090 MASTER

3D-printable mount that holds a **GIGABYTE AORUS GeForce RTX 5090 MASTER** flat
on a mining rig with the **fan shroud pointing down**, leaving the fans fully
unobstructed and leaving room for a **PCIe x16 riser / extension cable**. The
card's metal I/O bracket bolts to the mount with **M3** hardware through its
normal screw holes. Every part prints on a **Bambu Lab A1 Mini**
(180 × 180 × 180 mm) flat on its base, **no support material**.

> Horizontal orientation is intentional: some RTX 5090 MASTER units have reported
> liquid-metal thermal-compound migration, and mounting the card flat keeps the
> die/compound level.

![assembly preview](preview_assembly.png)

*Ghost = the card. Left cradle = bracket end (tall bolt wall). Right cradle =
far end. The whole fan area between the two cradles is open to the air below.*

---

## What you get

The card is 360 mm long, which does **not** fit an A1 Mini in one piece, so the
mount is **two separate end cradles** plus a clamp bar for each — the fans in the
middle are never covered.

| STL | Qty | What it is | Bounding box (X×Y×Z mm) |
|-----|-----|-----------|--------------------------|
| `stl/bracket_end.stl` | 1 | Cradle for the **I/O-bracket end**, with the tall **bolt wall** (M3 slot field) | 60 × 167 × 121.6 |
| `stl/far_end.stl` | 1 | Cradle for the **opposite end** | 52 × 167 × 121.6 |
| `stl/clamp.stl` | 2 | Bolt-down clamp bar that traps the card end onto a cradle | 18 × 167 × 10 |

All three confirmed manifold and inside the A1 Mini build volume by
`scripts/check_stl.py`.

---

## ⚠️ Measure your card first

The defaults use GIGABYTE's **published** figures for this card:

| Parameter (`cad/gpu_mount.scad`) | Default | Meaning |
|----------------------------------|---------|---------|
| `card_len` | 360 mm | length, bracket end → far end |
| `card_width` | 149 mm | short dimension across the card |
| `card_thick` | 76 mm | slot thickness = height when fans point down |
| `fan_clearance` | 45 mm | open gap under the fans (also the riser room) |
| `end_support` | 18 mm | depth of card end sitting on each shelf — keep this **≤ the fan-free margin** at each end of your card |

**Verify these against your physical card with calipers before printing.** If
anything differs, edit the value at the top of `cad/gpu_mount.scad` and
re-run the build (below). Everything downstream (channel width, wall height,
clamp length, bolt positions) is derived, so one edit re-fits the whole set.

Common adjustments:
- **Riser sticks down a lot / want more airflow** → raise `fan_clearance`
  (e.g. 55–65). Cradle height stays well under the 180 mm limit.
- **Card is a snug/loose fit sideways** → tune `side_fit` (Y slack per side).
- **Clamp too tight/loose on the backplate** → tune `top_fit`.
- **Bracket screw holes don't line up** → the bolt wall is a field of five tall
  vertical **slots** on purpose; a slot tolerates any hole height. If your
  bracket's holes fall between columns, widen/renumber the loop
  (`cy = [-2:1:2]`) or nudge the column spacing (`card_width/5`).

---

## How the design meets the requirements

- **Fans unobstructed** — the two cradles only touch the extreme `end_support`
  (18 mm) at each short end of the card, outside the fan intakes. The entire fan
  band in the middle sits over open air.
- **Fans down + level** — the card rests fan-face-down on the two shelves at a
  fixed `fan_clearance` height, so it is horizontal and the compound stays level.
- **Riser room** — the same `fan_clearance` gap under the card is where the x16
  riser board/cable plugs into the gold edge connector (which runs along one
  long edge; the cradles never cover it).
- **Bolt the bracket with M3** — the bracket-end cradle's vertical wall carries a
  field of five M3 slots. Fasten the card's I/O bracket flat to the wall with
  **M3 bolts + nuts** through the bracket's normal screw holes.
- **Holds the card well** — each end is captured on three sides (shelf below,
  two side walls) and pinned from above by a bolt-down **clamp bar**; the bracket
  end is additionally bolted through the I/O bracket. Nothing can lift or slide.
- **A1 Mini printable** — every part ≤ 167 mm in every axis and prints flat with
  no overhang needing support.

---

## Bill of materials (fasteners — not printed)

| Use | Qty | Fastener |
|-----|-----|----------|
| Clamp bars → cradle side-wall bosses | 8 | M3 × ~16 mm (self-tapping into the plastic boss, or M3 + heat-set insert) |
| I/O bracket → bolt wall | 2–4 | M3 × ~12–16 mm + M3 nut (through the slots) |
| Cradles → rig frame | 4 | M5 bolt **or** zip tie through the base slots |

The clamp holes are counterbored for M3 socket-cap heads. The side-wall bosses
are pilot-drilled (`m3_pilot`) for self-tapping M3; for repeated assembly, drill
out and press an M3 heat-set insert instead.

---

## Print settings (A1 Mini)

- **Material:** PETG recommended (heat/creep resistance next to a hot GPU). PLA
  works for testing but can soften/creep under a heavy card near warm airflow.
- **Orientation:** as exported — each part sits flat on its base. No supports.
- **Walls/perimeters:** ≥ 4. **Top/bottom layers:** ≥ 5.
- **Infill:** ≥ 40 % (this card is heavy — do not skimp). Gyroid/cubic.
- **Layer height:** 0.2 mm.
- Print **one** `bracket_end`, **one** `far_end`, **two** `clamp`.

---

## Assembly

1. Screw both cradles to the rig frame through the base slots (M5 or zip ties),
   spaced so each shelf sits under an extreme end of the card. The **bracket-end**
   cradle goes where the I/O bracket is.
2. Lay the card fan-side-**down** so each short end rests on a shelf between the
   side walls.
3. Bolt the I/O bracket to the bolt wall with M3 + nuts through the slots.
4. Drop a clamp bar over each end and fasten its 4 M3 bolts down into the side-
   wall bosses until the clamp lightly pins the backplate.
5. Plug the x16 riser into the gold edge connector in the open gap beneath the
   card; confirm it clears the base (raise `fan_clearance` and reprint if not).

---

## Rebuild / verify from source

```bash
bash scripts/build.sh      # regenerate all STLs + assert manifold + fits A1 Mini
# or, if GNU make is installed:
make verify                # same gate
make preview               # regenerate preview_assembly.png
```

Render a single part manually:

```bash
openscad -D 'part="bracket_end"' -o stl/bracket_end.stl cad/gpu_mount.scad
```

Requires **OpenSCAD** (developed with 2021.01) and **python3**.

---

## Repository layout

```
cad/gpu_mount.scad     Parametric source (edit dimensions here)
stl/*.stl              Ready-to-slice deliverables
scripts/build.sh       Render every part + run the checks (build/test gate)
scripts/check_stl.py   Bounding-box + build-volume + facet assertions
Makefile               Convenience targets (build / verify / preview / clean)
preview_*.png          Rendered previews
```

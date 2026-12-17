# Battery - internal review (ProbePower, review 2026-12-16_a72bcf4)

Reviewed: 2026-12-17 | Sheet as of commit 6701191 (HEAD at the start; `Altium/Battery.SchDoc` is unchanged since a72bcf4); after fixes: no fixes
Inputs used: input pack (pictures, parts.csv, pins.csv, nets.csv, ports.csv), the sheet's SchDoc (part parameters and text only), datasheets (Keystone 54 catalogue page, Bel 0ZCG series, Diodes DMG2305UX: text, and the graphs rendered from the PDFs), requirements.md (Board, Interfaces, States, Battery, Open questions, Accepted compromises), watch-list rows for this sheet (0: the table is empty), the component library table (`ComponentLibrary/Components.csv`, P-channel MOSFET and fuse rows only, to name fix parts)
Not used: other sheets, findings.md, black boxes of other sheets, mechanical-checks.md, Gate A notes. Notes from memory: none appeared.
Seen by accident and not used: requirements.md was read whole, so the other sheets' requirement rows were seen; a directory listing and the first lines of the repo's `library/*.csv` showed the part numbers of four ICs on other sheets. No number in this document or in the black box comes from them.

The input pictures do not draw the visible `Value` parameters. Read from the SchDoc: gate resistor (R1) 10k, bulk capacitor (C1) 10u, HF capacitor (C2) 100n, PTC fuse (F1) 1.5A. These are shown on the sheet in Altium.

## Job

Take one 18650 cell on two clips and hand its voltage on as VBAT. On the way, a resettable fuse limits an over-current and a P-channel FET blocks a cell fitted the wrong way round. The sheet has no switch: VBAT is live whenever a cell is fitted.

This is the job the requirements give it. Requirements that apply: BAT-01, BAT-02, BAT-03; from the board table R-01 (cell 3.0 to 4.2 V at the clips), R-11 (this sheet's share of the off-state drain), R-13 (0 to 50 °C), R-14, R-15 (through BAT-03), R-18, R-19. R-12 and R-10 are other sheets' to meet, but this sheet adds an error to the first and a loss to the second.

## Signal path

1. **Cell clips.** Positive cell clip (BT1) on BAT_P, negative cell clip (BT2) on GND. Two identical Keystone 54 clips, so nothing mechanical stops a reversed cell.
2. **Over-current.** PTC fuse (F1), 0ZCG0150FF2C: BAT_P to VBAT_F.
3. **Reverse polarity.** Reverse-protection FET (Q1), DMG2305UX, P-channel: drain on VBAT_F (cell side), source on VBAT (load side), gate to GND through the gate resistor (R1, 10 kΩ). Cell the right way round: the body diode (drain to source) lifts VBAT, the gate-source voltage becomes −VBAT and the channel turns on. Cell reversed: the drain is at −Vcell, VBAT stays near 0 V, gate-source voltage 0 V, channel off, body diode reverse biased.
4. **Output.** Bulk capacitor (C1, 10 µF 50 V X5R 1206) and HF capacitor (C2, 100 nF 50 V X7R 0402) from VBAT to GND, the VBAT test point (TP1), and the port VBAT (output).

## Pin table

| Part | Pin | Name | Net | Datasheet requires | OK | Ref |
|---|---|---|---|---|---|---|
| positive cell clip (BT1) | 1 | BATT_P | BAT_P | cell positive end (requirements, Interfaces: BT1 +) | ✓ | 54.pdf p.1 Fig. 3 |
| negative cell clip (BT2) | 1 | BATT_P | GND | cell negative end (Interfaces: BT2 −). The pin name is the symbol's, the same one-pin symbol serves both clips | ✓ | 54.pdf p.1 Fig. 3 |
| PTC fuse (F1) | 1 | 1 | BAT_P | not polarised; at most 8 V across it, at most 100 A fault current | ✓ | 0ZCG p.1 |
| PTC fuse (F1) | 2 | 2 | VBAT_F | as pin 1 | ✓ | 0ZCG p.1 |
| reverse-protection FET (Q1) | 1 | G | NetQ1_1, to GND through gate resistor (R1) | gate-source within ±8 V; for reverse blocking the gate goes to the cell's negative side | ✓ | DMG2305UX p.2 |
| reverse-protection FET (Q1) | 2 | S | VBAT | source on the load side, so the body diode (anode drain, cathode source) points from cell to load | ✓ | DMG2305UX p.1 internal schematic |
| reverse-protection FET (Q1) | 3 | D | VBAT_F | drain on the cell side; drain-source within −20 V | ✓ | DMG2305UX p.1, p.2 |
| gate resistor (R1) | 1, 2 | | NetQ1_1, GND | carries only gate leakage (at most 100 nA) | ✓ | DMG2305UX p.2 |
| bulk capacitor (C1) | 1, 2 | | VBAT, GND | 4.2 V on a 50 V part | ✓ | parts.csv |
| HF capacitor (C2) | 1, 2 | | VBAT, GND | 4.2 V on a 50 V part | ✓ | parts.csv |
| VBAT test point (TP1) | 1 | TP | VBAT | | ✓ | |

**Symbol against the part.** DMG2305UX-7 is the SOT23 version (p.1 ordering table). The top view on p.1 shows D alone on one side and G, S on the other with G on the left. It gives positions, not numbers; with the usual SOT-23 numbering (1 and 2 on the two-pin side, 3 alone) that is G = 1, S = 2, D = 3, as on the symbol. The footprint's pad numbers were not checked (footprints are out of scope). Every pin has a PCB net (pins.csv); none is unconnected.

## Values worked out again

| Quantity | Formula and numbers | Result | Worst case (tolerance, 0–50 °C) | Requirement | OK |
|---|---|---|---|---|---|
| Q1 gate drive | gate-source voltage = −VBAT (gate at GND through R1, 100 nA × 10 kΩ = 1 mV) | −3.5 V typ | −2.7 V (cell 3.0 V, full load) to −4.2 V | threshold −0.5 to −0.9 V; on-resistance specified at −2.5 V; limit ±8 V (p.2) | ✓ |
| Q1 on-resistance | p.2: 52 mΩ typ, 100 mΩ max at −2.5 V; 40 mΩ typ at −4.5 V. × 1.15 at Tj 62 °C, × 1.22 at 82 °C (p.3 Fig. 5) | about 47 mΩ typ at 3.6 V | 40 mΩ (typ at −4.5 V; no minimum given) to 115 mΩ at typical load, 122 mΩ at 1.155 A | | ✓ |
| F1 resistance | p.1: Rmin 0.040 Ω (as delivered), R1max 0.110 Ω (after soldering or a trip). p.2: stays below R1max under the hold current and under 100 °C | | 0.040 to 0.110 Ω | | ✓ |
| Series resistance, cell to VBAT | F1 + Q1; the two clip contacts come on top (no figure in the Keystone page) | about 0.12 Ω typ | 0.080 to 0.225 Ω (0.232 Ω at 1.155 A), plus clips ? | | see BA-03 |
| Drop, cell to VBAT | I × series resistance | 66 mV at 0.55 A typ | 0.409 A: 33 to 92 mV. 0.55 A: 44 to 124 mV. 1.0 A: 80 to 225 mV. 1.155 A: 92 to 268 mV | R-12 window ±45 mV, if it is meant at the cell | BA-03 |
| VBAT | Vcell − drop | 3.53 V (3.6 V cell, 0.55 A) | 2.73 V (3.0 V cell, 1.155 A, 0.232 Ω) to 4.20 V (no load) | R-01: the board works over 3.0 to 4.2 V at the clips | for the comparison |
| F1 hold current | p.1: 1.50 A at 23 °C. p.3 derating, row "0030 thru 0300": 116 % at 0 °C, 77 % at 50 °C, 69 % at 60 °C | 1.50 A | 1.74 A at 0 °C; 1.155 A at 50 °C; 1.035 A at 60 °C (temperature at the part) | BAT-02: the whole head's battery current, every rail at peak, cell 3.0 V | BA-01 |
| F1 trip current | p.1: 3.00 A at 23 °C; same derating (p.3 curve "Percent of Hold and Trip Current") | 3.00 A | 3.48 A at 0 °C; 2.31 A at 50 °C | | |
| Efficiency needed for BAT-02 | peak output power 5.04 × 0.186 + 5.02 × 0.155 + 3.30 × 0.100 = 2.046 W. Into VBAT at the hold current: (3.0 − 1.155 × 0.232) × 1.155 = 3.16 W at 50 °C; (3.0 − 1.035 × 0.232) × 1.035 = 2.86 W at 60 °C | | converters must reach 65 % overall at 50 °C at F1, 72 % at 60 °C; with the −5 V overload of R-05 (2.236 W, survive only) 71 % and 78 % | BAT-02 | BA-01 |
| Loss in F1 and Q1 | I² × series resistance at 0.55 A | 36 mW | 24 to 68 mW = 1.2 to 3.4 % of 1.98 W from the cell | R-10 (runtime, whole head) | ✓ (stated in the black box) |
| Reversed cell, current | Q1 off: drain leakage at most 1 µA at −20 V and 25 °C (p.2); gate leakage at most 100 nA (p.2) | well under 1 µA | at most 1 µA at 25 °C; not specified at 50 °C | BAT-01: no current | ✓ (see States for the condition) |
| Off-state drain of this sheet | cell the right way, head off: Q1 gate leakage through R1 at most 100 nA (p.2) + leakage of C1 and C2 (no datasheet in the pack) | under 0.1 µA expected | 0.1 µA + capacitor leakage, assumed under 1 µA | R-11: 50 µA for the whole board | ✓ |
| Current in a tripped F1 | p.1: 0.8 W typical tripped; p.2: R = E²/W. E = Vcell − 0.6 V (Q1 body diode, p.4 Fig. 8) with VBAT shorted | 0.27 A at 3.6 V | 0.22 A at 4.2 V to 0.33 A at 3.0 V, rising as the cell empties; about 3.35 Ah / 0.27 A = 12 h to empty | BAT-03 | BA-04 |
| Short on VBAT: current and Q1 dissipation | (4.2 V − Vsd) / (F1 0.040 to 0.110 Ω + cell and clips, assumed 0.06 to 0.10 Ω); Vsd 1.10 V at 15 A, 1.18 V at 20 A (p.4 Fig. 8) | 20 A, 24 W in Q1 | 15 A and 16 W to 28 A and about 38 W | Q1 single pulse: 25 W for 1 ms, 7.4 W for 10 ms, 2.9 W for 100 ms (p.4 Fig. 9) | BA-02 |
| Inrush when a cell is fitted | peak up to (4.2 − 1.1) / 0.10 Ω = 31 A for about 0.1 to 0.2 Ω × C; energy in Q1's body diode about 1.1 V × C × 4.2 V | 46 µJ for C1 alone | 0.46 mJ per 100 µF on the net | 15 A × 8 V for 100 µs = 12 mJ (p.4 Fig. 9): reached only above about 2600 µF | ✓ |
| Gate time constant | R1 × Ciss = 10 kΩ × 808 pF (p.2) | 8 µs | | none: the body diode carries the current until the channel is on | ✓ |
| C1 at its working voltage | 10 µF, ±20 %, X5R, 50 V rating at 4.2 V (8 % of rating) | about 9 µF | about 6 to 12 µF, assumed (no capacitor datasheet in the pack) | | ✓ |

## Ratings and states

| Part | State (normal, power-up, unpowered + input driven, overload...) | Sees | Limit (page) | OK |
|---|---|---|---|---|
| PTC fuse (F1) | normal | at most 4.2 V source; current up to the head's draw | 8 V; hold 1.155 A at 50 °C (0ZCG p.1, p.3) | ✓ for voltage; current: BA-01 |
| PTC fuse (F1) | short on VBAT | 15 to 28 A; at most about 56 A even with a 15 mΩ cell (4.2 V / 0.075 Ω, assumed) | 100 A fault current at 8 V (p.1) | ✓ |
| PTC fuse (F1) | tripped, for hours | 0.8 W, about 125 °C at the part (p.2) | made for it; p.3 note 2 warns against prolonged or repeated faults | ✓ for the part; the cell: BA-04 |
| reverse-protection FET (Q1) | normal, 1.155 A | gate-source −2.7 to −4.2 V; 0.16 W (1.155² × 0.122 Ω) | ±8 V; 0.6 W continuous on the datasheet's minimum-pad board at 25 °C = 0.48 W at 50 °C (p.4 Fig. 9, DC line) | ✓ |
| reverse-protection FET (Q1) | cell reversed, VBAT at 0 V | drain-source −4.2 V, gate-source 0 V | −20 V (p.2) | ✓ |
| reverse-protection FET (Q1) | cell reversed while VBAT's capacitors still hold charge | channel on until VBAT falls under the threshold: the capacitors discharge into the cell in microseconds; drain-source at most −8.4 V; VBAT ends between 0 and 0.9 V, never negative | −20 V; pulse energy ½ × C × V², under 1 mJ per 100 µF | ✓ |
| reverse-protection FET (Q1) | cell reversed and another source holding VBAT up | channel on: the reversed cell is connected to VBAT | not a rating: the blocking is lost. This sheet cannot prevent it | condition on the other sheets, stated in the black box |
| reverse-protection FET (Q1) | cell fitted (power-up) | inrush up to 31 A for microseconds, in the body diode until the gate follows | IDM 15 A is a thermal rating (p.2 note 6); the pulse energy is 25 times under the single-pulse limit with 100 µF on the net | ✓ |
| reverse-protection FET (Q1) | short on VBAT | 16 to 38 W in the body diode for the 6 to 22 ms F1 needs | 5.4 to 9.7 W for those times (p.4 Fig. 9) | ✗ BA-02 |
| reverse-protection FET (Q1) | overload that F1 does not trip on (up to 2.31 A at 50 °C, 3.48 A at 0 °C) | I² × 0.147 Ω (max, hot): 0.78 W at 2.31 A, 1.8 W at 3.48 A; typical part 0.41 W and 0.93 W | 0.48 W at 50 °C, 0.72 W at 0 °C on minimum pads | ✗ for a maximum part, marginal for a typical one: BA-02 |
| bulk and HF capacitors (C1, C2) | every state | at most 4.2 V, plus a damped overshoot at insertion (0.1 to 0.2 Ω in series against about 0.1 Ω characteristic impedance, with 100 nH of loop inductance assumed) | 50 V | ✓ |
| gate resistor (R1) | every state | microwatts | 63 mW | ✓ |
| cell clips (BT1, BT2) | normal and short | up to 1.155 A; 15 to 28 A for milliseconds | no current rating on the catalogue page | ? |
| cell clips (BT1, BT2) | touched by the user (ESD) | BT2 is GND. BT1 reaches only F1 and Q1's drain: a positive discharge goes through the body diode into C1 (10 µF); a negative one is clamped by the cell when one is fitted | no IC behind the clip; the ESD level is an open question in the requirements for other nets only | ✓ |

**States of the requirements.**

| State | What this sheet does |
|---|---|
| Off, cell fitted, no USB | VBAT = cell voltage. The sheet draws Q1's gate leakage and the capacitors' leakage (under 1 µA) |
| On, cell only | VBAT = cell voltage − I × (0.080 to 0.225 Ω) |
| USB plugged, no cell | The sheet does not drive VBAT. If anything raises VBAT above Q1's threshold (0.5 to 0.9 V at 25 °C, about 0.45 V at 50 °C, p.2 and p.4 Fig. 7), Q1 turns on and VBAT appears on the positive clip |
| USB plugged, cell fitted | Q1 is on and conducts both ways: a VBAT pushed above the cell voltage charges the cell through F1. Keeping VBUS away from VBAT is entirely the other sheets' job |
| Cell reversed | Blocked, as long as nothing else holds VBAT above about 0.4 V |

## Dynamics

No amplifier or regulator on the sheet. What the consumers see:

- **Source resistance** 0.080 to 0.225 Ω plus the clips and the cell itself. A load step of ΔI moves VBAT by ΔI × that resistance at once, and the same step back when the load is switched off (a cut-off that senses VBAT sees the cell "recover" by this amount the moment it acts).
- **Capacitance** only C1 and C2 (about 9 µF + 0.1 µF). The sheet does not filter the consumers' ripple currents; they need their own input capacitors.
- **Start** VBAT follows the cell within microseconds of the contact; contact bounce passes straight through.

## Notes and names checked

| Text on the sheet | What the parts give | OK |
|---|---|---|
| "18650 cell" | Keystone 54 is listed for 17 to 19 mm cells, 18650 named in the footnote (54.pdf p.1) | ✓ |
| F1 value "1.5A" | hold current 1.50 A at 23 °C (0ZCG p.1); 1.155 A at 50 °C | ✓ as a nominal value; see BA-01 |
| Q1 comment "DMG2305UX-7" | the part in parts.csv | ✓ |
| Net names BAT_P, VBAT_F, VBAT | cell positive, after the fuse, after the FET | ✓ |
| Port VBAT, direction output | the sheet is the only source of VBAT; current can also flow back into the cell (Q1 on) | ✓ |
| BT1, BT2 comment "54"; library symbol "Holder,Tab,Cell,21700,SMD"; both pins named BATT_P | Keystone cat. no. 54; a borrowed one-pin symbol. Cosmetic, no effect on the netlist | ✓ |

## Omit/DNP parts

| Part | Effect of leaving it out | OK |
|---|---|---|
| none | parts.csv marks no part of this sheet as omitted | ✓ |

## Watch-list items

| Item | Result |
|---|---|
| none | `watch-list.md` has no rows yet |

## Test access

- VBAT: the VBAT test point (TP1). Cell side: the clips and the 1812 pads of F1.
- BAT-01: fit a cell reversed, measure TP1 to GND (expected 0 V). The current can only be measured with a meter in series with the cell.
- Drop of BA-03: BT1 to TP1 under load.

## Findings

| ID | Stage | Sheet | Part(s) | Type | Sev | Finding | Evidence | Proposed fix | Status | Decision | Commit |
|---|---|---|---|---|---|---|---|---|---|---|---|
| BA-01 | internal | Battery | PTC fuse (F1) | risk | C | F1 is sure not to trip only up to 1.155 A at 50 °C at the part (1.035 A at 60 °C). With the cell at 3.0 V and every rail at its peak, the head stays under that only if the converters reach 65 % overall efficiency from VBAT (72 % at 60 °C). BAT-02 is met without margin at best; the sum of the three consumers of VBAT decides it. | 0ZCG p.1: 0ZCG0150FF2C hold 1.50 A, trip 3.00 A at 23 °C. p.3 derating table, row "0030 thru 0300": 77 % at 50 °C, 69 % at 60 °C, so 1.5 × 0.77 = 1.155 A and 1.5 × 0.69 = 1.035 A. Peak output power from R-02 to R-08: 5.04 V × 0.186 A + 5.02 V × 0.155 A + 3.30 V × 0.100 A = 2.046 W. Series resistance cell to VBAT at most 0.110 Ω (F1 R1max, p.1) + 0.122 Ω (Q1: 100 mΩ max at −2.5 V gate drive, DMG2305UX p.2, × 1.22 at Tj 82 °C, p.3 Fig. 5) = 0.232 Ω. At 1.155 A: VBAT = 3.0 − 1.155 × 0.232 = 2.73 V, 3.16 W into VBAT, 2.046 / 3.16 = 65 %. At 1.035 A: 2.76 V, 2.86 W, 72 %. At 70 % efficiency the battery current is 1.06 A, which is 92 % of the 50 °C hold current. | Battery sheet, and only if the comparison's sum of the VBAT loads at a 3.0 V cell is above about 0.92 A (80 % of the 50 °C hold current): change F1 to 0ZCG0200FF2C. Same series and 1812 pads; 8 V; hold 2.0 A (1.54 A at 50 °C); trip 3.5 A; 0.020 to 0.070 Ω; 2.0 s at 8 A (0ZCG p.1, p.3). Needs a new library row; LCSC stock not checked. It makes BA-02 worse (trip at 8 A four times slower) and takes 20 to 40 mΩ off the drop of BA-03. | open | | |
| BA-02 | internal | Battery | reverse-protection FET (Q1), PTC fuse (F1) | risk | C | A short on VBAT takes away Q1's gate drive, because its gate-source voltage is −VBAT. The whole short-circuit current then flows in Q1's body diode, where it dissipates 3 to 4 times Q1's single-pulse limit for the time F1 needs to trip: Q1 is likely destroyed. If it fails as a short circuit the board goes on working, but a reversed cell is no longer blocked. With gate drive intact Q1 is also over its limit at any load from about 3 A up, which F1 passes for a second or more. This matters for R-15 if a shorted rail makes its converter pull that much from VBAT. | pins.csv: Q1 gate (pin 1) to GND through R1, source (pin 2) on VBAT, so gate-source voltage = −VBAT = 0 V with VBAT shorted. Current = (4.2 V − Vsd) / (F1 0.040 to 0.110 Ω, 0ZCG p.1, + cell and clips, assumed 0.06 to 0.10 Ω) = 15 to 28 A. Vsd = 1.10 V at 15 A, 1.18 V at 20 A (DMG2305UX p.4 Fig. 8): 16 W at 15 A, 24 W at 20 A in Q1. F1 trips after about 22 ms at 15 A and 10 ms at 20 A on average (0ZCG p.2, curve J; guaranteed is only 0.5 s at 8 A, p.1). Q1 single-pulse limit, 25 °C to Tj 150 °C (DMG2305UX p.4 Fig. 9, constant-power lines): 25 W for 1 ms, 7.4 W for 10 ms, 2.9 W for 100 ms, 1.05 W for 1 s; interpolated 5.4 W for 22 ms. 16 / 5.4 = 3.0 and 24 / 7.4 = 3.2 times the limit, a junction rise of 3 × 125 = 375 °C or more. With gate drive (VBAT above about 2 V) Q1 dissipates I² × 0.147 Ω (100 mΩ max, p.2, × 1.47 at 150 °C, p.3 Fig. 5): 3.7 W at 5 A, where F1 takes about 0.6 s (limit about 1.3 W); 9.4 W at 8 A, where F1 takes 0.1 s on average and up to 0.5 s (limit 2.9 W for 100 ms). | No part in the library fits: the P-channel rows of Components.csv are FDY102PZ (0.83 A), DMP3099L-7 and DMG2305UX-7 (both SOT-23) and DMP34M4SPS-13 (power package, no datasheet in the pack, not checked for 2.5 V gate drive). A FET that survives needs a power package (about 25 W for 20 ms in its body diode) and an on-resistance specified at 2.5 V gate drive: a new part and library row, to choose with the user. Proposed for this build: keep Q1, accept the limit, and add a bring-up step: after any short on VBAT, fit a cell reversed and check that the VBAT test point (TP1) stays within 0.1 V of GND. The black box gives the current and time Q1 survives, for the comparison to check the shorted-rail states against. | open | | |
| BA-03 | blackbox | Battery | PTC fuse (F1), reverse-protection FET (Q1) | question | B | VBAT is the only net that carries the cell voltage off this sheet, and under load it is below the cell voltage by the drop in F1 and Q1: 33 to 92 mV at the smallest battery current the typical loads allow (0.41 A), 44 to 124 mV at 0.55 A, with a nearly threefold spread between units and over temperature. A cut-off that senses VBAT acts at a cell voltage that much above its threshold, which is outside the ±45 mV window of R-12 if R-12 is meant at the cell, and CMN.VBAT1 reads the cell low by the same amount. Is R-12 meant at the cell or at VBAT? | ports.csv: the nets leaving the sheet are VBAT and GND; BAT_P and VBAT_F stay on the sheet. Series resistance: F1 0.040 Ω (Rmin) to 0.110 Ω (R1max), 0ZCG p.1; Q1 about 0.040 Ω (typical at −4.5 V gate drive; no minimum given) to 0.115 Ω (100 mΩ max at −2.5 V × 1.15 at Tj 62 °C), DMG2305UX p.2 and p.3 Fig. 5; total 0.080 to 0.225 Ω, clip contacts not counted. Typical output power from R-04, R-05, R-08: 5.04 × 0.094 + 5.02 × 0.117 + 3.30 × 0.050 = 1.226 W; with lossless converters and a 3.0 V cell that is 0.409 A. Drop = 0.409 × 0.080 = 33 mV to 0.409 × 0.225 = 92 mV; at 75 % efficiency (0.55 A) 44 to 124 mV. R-12: 2.955 to 3.045 V. | For Gate B. (a) Define R-12 and the CMN.VBAT1 reading at VBAT: a change to the requirement's wording, none to the design. The cut-off then comes 33 to 124 mV early at typical load, which is on the safe side for the cell. (b) Keep R-12 at the cell: needs a sense net from BAT_P to the sheet that measures, which is a new port, and that net follows a reversed cell to −4.2 V. (c) Partly: F1 to 0ZCG0200FF2C (0.020 to 0.070 Ω, see BA-01) takes 20 to 40 mΩ off. Recommended: (a). | open | | |
| BA-04 | internal | Battery | PTC fuse (F1) | question | C | F1 limits a short on VBAT but never disconnects it. Tripped, it goes on taking about 0.8 W from the cell: 0.22 A at 4.2 V, rising to 0.33 A at 3.0 V, and nothing between the cell and VBAT stops at 3.0 V. A short left in place empties a bare cell completely in about 12 hours. An overload below the trip current (3.0 A at 23 °C, 3.5 A at 0 °C) is not interrupted at all. These currents are within what an 18650 gives continuously (assumed: no cell datasheet in the pack); the deep discharge is what harms a bare cell. Does "safe for a bare cell" in BAT-03 include not deep-discharging it? | 0ZCG p.1: 0ZCG0150FF2C typical power 0.8 W in the tripped state, trip current 3.00 A at 23 °C; p.3 derating 116 % at 0 °C, 3.48 A. p.2: a tripped PTC passes the current that keeps it at about 125 °C, R = E²/W. With VBAT shorted E = cell voltage − 0.6 V (Q1 body diode at 0.3 A, DMG2305UX p.4 Fig. 8): 0.8 / (4.2 − 0.6) = 0.22 A; 0.8 / (3.0 − 0.6) = 0.33 A. 3.35 Ah (R-10) / 0.27 A = 12.4 h. pins.csv: the only parts between the cell and VBAT are F1 and Q1, and neither opens on low voltage. | For the user to decide. Accept, with the reason that a short on VBAT itself is a board fault and R-12 guards the cell in normal use: no change. Or add a cell-protection stage (over-discharge and short-circuit cut-off) between the cell and VBAT on this sheet: new parts and library rows, to choose with the user; none is in the library. | open | | |
| BA-05 | internal | Battery | positive cell clip (BT1) | note | C | The positive clip (BT1) holds the cell by spring arms around its body, and the body of an 18650 is its negative terminal, covered only by the cell's sleeve. If the sleeve wears through under the positive clip, the cell is shorted at the clip, ahead of F1, where nothing on the board limits the current. Mechanics are out of scope of this review; recorded because R-01 makes bare cells the normal case. | Keystone catalogue page M65p11 (54.pdf p.1), Fig. 3 and the table row for cat. no. 54: a clip that encircles a 17.0 to 19.0 mm cell, 0.30 mm spring steel, tin-nickel plated; the same clip at both ends. pins.csv: BT1.1 on BAT_P, BT2.1 on GND, F1.1 on BAT_P, so F1 comes after the clip. That the can of an 18650 is its negative terminal is a general property of these cells, not from the pack. | Nothing on the schematic. For the mechanical design: check that the clip at the positive end bears on the sleeve without cutting it when a cell is fitted many times, or give that end of the cell an insulating ring. | open | | |

## Fixes made

| Finding | Change | Commit | Verified (netlist before/after) |
|---|---|---|---|
| none in the first pass | | | |

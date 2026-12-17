# Battery - black box (ProbePower, review 2026-12-16_a72bcf4, sheet as of 6701191)

Written 2026-12-17 in the first pass, for the sheet as it stands (no fixes made; `Altium/Battery.SchDoc` is unchanged since a72bcf4). Two nets leave the sheet: VBAT and GND. The numbers are in `2-blackbox.csv`; the arithmetic and the pages behind them are here.

Datasheets: Bel 0ZCG series (PTC fuse, F1 = 0ZCG0150FF2C), Diodes DMG2305UX (reverse-protection FET, Q1), Keystone catalogue page M65p11 (cell clips BT1, BT2, cat. no. 54).

## What the sheet does, seen from outside

- **Transfer.** VBAT = Vcell − I × Rs, where Rs is the PTC fuse (F1) plus the reverse-protection FET (Q1): 0.080 to 0.225 Ω, plus the two clip contacts (no figure available). With the cell reversed or absent VBAT is about 0 V.
- **No switch.** VBAT is live whenever a cell is fitted the right way round. The sheet has no enable, no cut-off and no soft start.
- **Current.** Up to 1.155 A continuous at 50 °C at F1. Above that F1 may trip; tripped, it lets 0.16 to 0.33 A through for as long as the fault lasts.
- **Direction.** Once VBAT is above about 0.9 V, Q1 conducts both ways. The sheet does not stop current flowing from VBAT back into the cell, and with a reversed cell it blocks only while VBAT is near 0 V.
- **Draw of its own.** Under 1 µA from the cell in every state (Q1 gate leakage at most 0.1 µA, DMG2305UX p.2; capacitor leakage assumed).
- **Loss.** I² × Rs: 24 to 68 mW at 0.55 A, which is 1.2 to 3.4 % of the 1.98 W the cell gives at 3.6 V.
- **Noise.** The sheet has no active part and adds none. It offers 10 µF + 100 nF and the source resistance above; it does not filter the consumers' ripple currents.

## Nets

### VBAT (port, output; pins C1.1, C2.1, Q1.2, TP1.1)

**Voltage it gives.**

| Condition | Arithmetic | VBAT |
|---|---|---|
| Maximum: cell 4.2 V, no load | 4.2 − 0 | 4.20 V |
| Typical: cell 3.6 V, 0.55 A, Rs about 0.12 Ω | 3.6 − 0.55 × 0.12 | 3.53 V |
| Minimum: cell 3.0 V, 1.155 A, Rs 0.232 Ω | 3.0 − 1.155 × 0.232 | 2.73 V |

The clip contacts lower all three a little further; their resistance is unknown.

**Series resistance Rs.**

| Part | Minimum | Maximum | Source |
|---|---|---|---|
| PTC fuse (F1) | 0.040 Ω (Rmin, as delivered) | 0.110 Ω (R1max, after soldering or a trip; holds under the hold current and under 100 °C) | 0ZCG p.1, p.2 |
| reverse-protection FET (Q1) | about 0.040 Ω (typical at −4.5 V gate drive; the datasheet gives no minimum) | 0.115 Ω = 100 mΩ max at −2.5 V gate drive × 1.15 at Tj 62 °C; 0.122 Ω at Tj 82 °C, which it reaches at 1.155 A | DMG2305UX p.2, p.3 Fig. 5 |
| Sum | 0.080 Ω | 0.225 Ω at typical load, 0.232 Ω at 1.155 A | |

Q1's gate drive is VBAT itself (gate at GND through the gate resistor (R1)), 2.7 to 4.2 V, so the −2.5 V figures apply at the low end.

**Drop between cell and VBAT.** I × Rs: 8 to 23 mV per 100 mA; 33 to 92 mV at 0.409 A; 44 to 124 mV at 0.55 A; 80 to 225 mV at 1.0 A. Whoever reads the cell voltage on VBAT reads low by this, and it steps back the moment the load is removed (finding BA-03).

**Current it can give.**

| Temperature at F1 | Hold current (will not trip) | Trip current (will trip) | Source |
|---|---|---|---|
| 0 °C | 1.5 × 1.16 = 1.74 A | 3.0 × 1.16 = 3.48 A | 0ZCG p.1 (1.50 A, 3.00 A at 23 °C), p.3 derating row "0030 thru 0300" |
| 23 °C | 1.50 A | 3.00 A | |
| 50 °C | 1.5 × 0.77 = 1.155 A | 3.0 × 0.77 = 2.31 A | |
| 60 °C | 1.5 × 0.69 = 1.035 A | 3.0 × 0.69 = 2.07 A | |

Between the two columns F1 may or may not trip. The temperature is the one at the part, inside the head, not the ambient of R-13. Time to trip, average, from 0ZCG p.2 curve J: about 6 s at 3 A, 0.6 s at 5 A, 0.1 s at 8 A (guaranteed: 0.5 s at 8 A, p.1), 22 ms at 15 A, 10 ms at 20 A.

Tripped, F1 passes what keeps it at about 125 °C: 0.8 W typical at 23 °C (p.1, p.2). With VBAT shorted the voltage across it is Vcell − 0.6 V (Q1 body diode): 0.8 / 3.6 = 0.22 A at 4.2 V, 0.8 / 2.4 = 0.33 A at 3.0 V. At 50 °C it needs less heat, about 0.8 × (125 − 50) / (125 − 23) = 0.59 W (assumed scaling): 0.16 to 0.25 A.

**What Q1 survives.** F1 does not protect Q1 (finding BA-02). Limits from DMG2305UX p.4 Fig. 9 (single pulse, datasheet's minimum-pad board, 25 °C to Tj 150 °C): 25 W for 1 ms, 7.4 W for 10 ms, 2.9 W for 100 ms, 1.05 W for 1 s, 0.74 W for 10 s, 0.6 W continuous; × 0.8 when starting from 50 °C. Dissipation with gate drive intact (VBAT above about 2 V): I² × 0.147 Ω for a maximum part (100 mΩ × 1.47 at 150 °C, p.3 Fig. 5), I² × 0.076 Ω for a typical one.

| Current from VBAT | Maximum part: power, time it survives at 50 °C | Typical part: power, time | F1 trips after (average) |
|---|---|---|---|
| 1.8 A | 0.48 W, continuous | 0.25 W, continuous | never (below trip) |
| 3 A | 1.3 W, 0.4 s | 0.69 W, about 4 s | about 6 s at 23 °C; not certain to trip at all when colder (trip current 3.48 A at 0 °C) |
| 5 A | 3.7 W, 30 ms | 1.9 W, 0.15 s | 0.6 s |
| 8 A | 9.4 W, 4 ms | 4.9 W, 16 ms | 0.1 s (up to 0.5 s) |
| hard short (VBAT under about 1 V) | no gate drive: 16 to 38 W in the body diode (15 to 28 A × 1.1 to 1.35 V, p.4 Fig. 8); limit 5.4 to 9.7 W for the trip time: not survived | the same | 6 to 22 ms |

The PCB's real copper is out of scope; more copper than the datasheet's minimum pads raises the continuous figures, hardly the short ones.

**What it takes back.** Q1 on is a resistor in both directions. A VBAT pushed above the cell voltage drives current into the cell, limited only by Rs and F1's hold current. The parts tolerate up to 8 V on VBAT (Q1 gate-source limit, p.2; F1 8 V, p.1; capacitors 50 V), but a bare cell does not tolerate being charged this way.

**Capacitance on the net.** Bulk capacitor (C1) 10 µF ±20 % 50 V X5R 1206, at 4.2 V about 6 to 12 µF (tolerance, temperature and a small bias loss; assumed, no capacitor datasheet in the pack), and HF capacitor (C2) 100 nF 50 V X7R 0402.

**At power-up.** VBAT follows the cell within microseconds of the cell touching the clips: first through Q1's body diode, then through the channel once the gate has settled (R1 × Ciss = 10 kΩ × 808 pF = 8 µs). Contact bounce passes straight through. The inrush into the net's total capacitance is limited only by the cell, the clips and F1: up to (4.2 − 1.1) / 0.10 Ω = 31 A peak for about 0.1 to 0.2 Ω × C. Q1 takes about 1.1 V × C × 4.2 V of energy: 0.46 mJ per 100 µF, against 12 mJ allowed for 100 µs (p.4 Fig. 9). Fine up to about 1000 µF on the net.

**With no cell.** The sheet leaves VBAT floating, loaded by its 10.1 µF and under 1 µA. Q1 does not isolate the clips: if another sheet raises VBAT above Q1's threshold (0.5 to 0.9 V at 25 °C, p.2; about 0.45 V at 50 °C, p.4 Fig. 7), Q1 turns on and VBAT appears on the positive cell clip (BT1).

**With the cell reversed.** BAT_P is at −3.0 to −4.2 V. Q1 is off with −4.2 V across it (limit −20 V) and leaks at most 1 µA at 25 °C (p.2; no figure for 50 °C). VBAT sits between 0 V and −1 µA × whatever resistance the other sheets present from VBAT to GND. If VBAT's capacitors still hold charge when the cell goes in reversed, Q1 conducts until VBAT has fallen under its threshold, then blocks; VBAT does not go negative. All of this holds only while nothing else holds VBAT up: a VBAT kept above about 0.4 V by another source turns Q1 on and connects the reversed cell to it.

### GND (power port; pins BT2.1, C1.2, C2.2, R1.2)

The negative cell clip (BT2) is the board's connection to the cell's negative terminal. The whole battery current returns through it: up to 1.155 A continuous, 15 to 28 A for milliseconds in a short on VBAT. The gate resistor (R1) returns at most 0.1 µA. C1 and C2 sit between VBAT and GND. With the cell reversed, GND is the cell's positive terminal and BAT_P lies 3.0 to 4.2 V below it; nothing else on this sheet changes.

## Assumptions about the neighbours

1. **Load.** The consumers of VBAT together take at most 1.155 A with the cell at 3.0 V and 50 °C at F1 (1.035 A if the part sits at 60 °C). The rails' peak output power is 2.046 W (R-02 to R-08), so this needs at least 65 % overall efficiency from VBAT, 72 % at 60 °C (finding BA-01).
2. **Faults.** No state of another sheet, a shorted rail included, pulls more from VBAT than the table "What Q1 survives" allows (finding BA-02).
3. **No back-feed.** Nothing ever drives VBAT above the cell voltage. This sheet would pass it into the cell.
4. **Reversed or absent cell.** Nothing holds VBAT above about 0.4 V while the cell is reversed. With USB plugged in, that is for the sheets that handle VBUS to guarantee.
5. **Capacitance.** At most about 1000 µF on VBAT in total, and each consumer brings its own input capacitors.
6. **Sensing.** Whoever measures the cell voltage on VBAT allows for the drop of I × (0.080 to 0.225 Ω) and for its step when the load changes (finding BA-03).
7. **Path.** The other sheets reach the cell only through VBAT and GND; BAT_P and VBAT_F stay on this sheet.

## Against the requirements

| Requirement | What this sheet achieves | Margin |
|---|---|---|
| R-01: cell 3.0 to 4.2 V at the clips | passes it on as 2.73 to 4.20 V; Q1's gate drive of 2.7 to 4.2 V is within its specified range (−2.5 V row, 8 V limit) | Q1 gate limit: 8 / 4.2 = 1.9 |
| BAT-01: a reversed cell causes no damage and draws no current | Q1 blocks: −4.2 V of −20 V, at most 1 µA at 25 °C. Condition: assumption 4 | 4.8 on voltage |
| BAT-02: VBAT carries the battery current of the whole head, every rail at peak, cell 3.0 V | carries 1.155 A at 50 °C at F1. The demand is the other sheets' sum; from the rail powers alone it needs 65 % efficiency | none shown: BA-01 |
| BAT-03: a short or overload on VBAT is safe for a bare cell | current: yes. F1 trips within milliseconds to 0.5 s, stands the fault current (100 A rated against at most about 56 A), and holds the cell to 0.16 to 0.33 A. Not covered: the cell is discharged to empty if the short stays (BA-04), and Q1 is likely destroyed by the short (BA-02) | for the user: BA-04 |
| R-11: 50 µA for the whole board when off | this sheet's share: under 1 µA | |
| R-13: 0 to 50 °C | F1 −40 to 85 °C (0ZCG p.1), Q1 −55 to 150 °C (DMG2305UX p.2); the hold current is derated above | |
| R-12 (another sheet's) | this sheet puts a load-dependent 33 to 124 mV between the cell and the only net the cut-off can sense | BA-03 |
| R-10 (whole head) | this sheet costs 1.2 to 3.4 % of the cell's energy at typical load | |

## Unknowns

- **Clip contact resistance and current rating** (`?` in the impedance cells). The Keystone catalogue page gives neither. Every voltage above is before the two contacts.
- **Cell internal resistance.** Not in the pack. The short-circuit currents use an assumed 0.06 to 0.10 Ω for the cell and both clips together.
- **C1's effective capacitance and the capacitors' leakage.** No capacitor datasheet in the pack; both are marked assumed.
- **Q1's minimum on-resistance and its leakage at 50 °C.** The datasheet gives typical and maximum on-resistance only, and leakage at 25 °C only.
- **The battery current the head really draws.** It is the other sheets' sum, so BAT-02 cannot be closed from this sheet.

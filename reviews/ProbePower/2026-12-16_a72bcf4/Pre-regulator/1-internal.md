# Pre-regulator - internal review (ProbePower, review 2026-12-16_a72bcf4)

Reviewed: 2026-12-17 | Sheet as of commit 6701191 (the sheet is unchanged since a72bcf4: `git diff --stat a72bcf4 -- Altium/Pre-regulator.SchDoc` is empty); after fixes: no fixes (first pass)

Inputs used: input pack (pictures, parts, pins, nets, ports); datasheets TPS65131 (SLVS493E), CKNR4018Z series, PMEG2010AEB; `requirements.md` (read in full: Board, Interfaces, States, Per sheet, Open questions, Accepted compromises; used: R-01, R-04, R-05, R-10, R-11, R-13, R-15 to R-18, PRE-01, States); watch-list rows for this sheet (0: the list has none); the project library tables `library/Components_additions.csv` and `library/LCSC_parts.csv`, to name the parts of the proposed fixes; LCSC public pages for stock and part identity (2026-12-17); datasheets of two replacement candidates fetched from LCSC into scratch (PMEG4010CEH, B5819WT).

Not used: other sheets' folders, SchDocs and pictures, `findings.md`, other black boxes, the Gate A notes, `mechanical-checks.md`, `DESIGN.md`, `calculations/`. No notes about this design from memory or earlier conversations appeared in my context. The library's LCSC table carries remarks on parts of other sheets; I did not use them.

## Job

The sheet makes two regulated intermediate rails from the cell voltage VBAT: VPOS_PRE at +5.86 V with a boost converter and VNEG_PRE at −5.91 V with an inverting buck-boost converter. Both converters are in one IC, the dual converter (U3, TPS65131), and both are switched on together by PWR_ON. The rails feed the Post-regulator, which makes ±5 V from them, so this sheet gives it about 0.9 V of headroom per rail.

This matches the job in the requirements ("make the two pre-regulated rails from VBAT while PWR_ON is high"), with one difference that is finding PR-02: VPOS_PRE is not off while PWR_ON is low, it sits at VBAT minus a diode drop.

Requirements that apply: PRE-01 (output current at the peak loads, cell at 3.0 V, 0 to 50 °C). From the board rows: R-01 (cell 3.0 to 4.2 V), R-04 and R-05 (loads), R-10 (runtime, this sheet is the largest consumer), R-11 (off current, every sheet states its share), R-13 (0 to 50 °C), R-15 (short circuit), R-16 and R-17 (polarity and tracking, as far as this sheet's start-up sets them), R-18 (JLCPCB), States table.

## Signal path

1. **Input.** VBAT reaches the sheet on three ports. Input capacitors (C7 at the inverter input pins, C8 at the boost inductor) decouple it, 10 µF each.
2. **Control supply.** The dual converter's control supply pin (U3 pin 4, VIN) is fed from VBAT through the control-supply filter (R7 100 Ω, C6 100 nF).
3. **Enable.** PWR_ON goes to both enable pins (U3 pins 8 ENP and 10 ENN). Both power-save pins (U3 pins 9, 11) are grounded: fixed-frequency PWM at 1.25 to 1.5 MHz at every load.
4. **Boost converter.** VBAT, boost inductor (L1, 3.3 µH), internal switch to ground (U3 pins 1, 24), boost rectifier (D1), positive output capacitors (C9, C10, 10 µF each), VPOS_PRE. The positive feedback divider (R8 383 kΩ, R9 100 kΩ) with its feed-forward capacitor (C11 18 pF) sets 5.86 V. The battery-switch output (U3 pin 7, BSW) is left open, so there is no switch in the path VBAT, L1, D1, VPOS_PRE.
5. **Inverting converter.** VBAT, internal P-channel switch (U3 pins 5, 6 to pins 13, 14), inverter inductor (L2, 3.3 µH) to ground, inverter rectifier (D2), negative output capacitors (C14, C15), VNEG_PRE. The negative feedback divider (R10 86.6 kΩ from the 1.213 V reference, R11 422 kΩ from VNEG_PRE) with its feed-forward capacitor (C13 18 pF) sets −5.91 V.
6. **Housekeeping.** Reference capacitor (C12 220 nF), compensation capacitors (C16 10 nF on CP, C17 4.7 nF on CN), test points on both outputs (TP3, TP4).

## Pin table

| Part | Pin | Name | Net | Datasheet requires | OK | Ref |
|---|---|---|---|---|---|---|
| dual converter (U3) | 1, 24 | INP | SW_P | boost switch input: inductor and rectifier anode (p.3, p.11 Fig 8-1); abs max 17 V (p.4) | ✓ | sees VPOS_PRE + Vf, about 6.4 V |
| dual converter (U3) | 2, 3 | PGND | GND | power ground (p.3) | ✓ | |
| dual converter (U3) | 4 | VIN | NetC6_1: R7 from VBAT, C6 to GND | control supply 2.7 to 5.5 V (p.4); RC filter from INN of at least 100 Ω and 0.1 µF (p.16 §8.2.3.1); a ferrite bead instead of the resistor where the input edge is 275 mV/µs or faster (p.16 §8.2.3.2) | ✓ values; bead case open | PR-03 |
| dual converter (U3) | 5, 6 | INN | VBAT | inverter switch input 2.7 to 5.5 V, abs max 6 V (p.4); at least 4.7 µF close to the pins (p.14) | ✓ | C7 10 µF |
| dual converter (U3) | 7 | BSW | open, no-ERC marker, note "leave open" | gate output for an external P-FET battery switch; "leave the BSW pin floating" if unused (p.15 §8.2.2.5) | ✓ pin | consequence: PR-02 |
| dual converter (U3) | 8 | ENP | PWR_ON | high ≥ 1.4 V enables the boost, low ≤ 0.4 V (p.5); abs max VIN + 0.3 V (p.4) | ✓ | level is the driver's; no pull-down on this sheet |
| dual converter (U3) | 9 | PSP | GND | 0 V: power-save off (p.3, p.10) | ✓ | matches the note |
| dual converter (U3) | 10 | ENN | PWR_ON | as ENP, for the inverter | ✓ | |
| dual converter (U3) | 11 | PSN | GND | 0 V: power-save off | ✓ | |
| dual converter (U3) | 12, 20 | NC | open, no-ERC markers | not connected (p.3) | ✓ | |
| dual converter (U3) | 13, 14 | OUTN | SW_N | inverter switch output: inductor to ground and rectifier cathode (p.11); INN minus OUTN ≤ 24 V (p.4) | ✓ | 4.2 + 6.15 + 0.6 = 11 V |
| dual converter (U3) | 15 | VNEG | VNEG_PRE | negative output sense, −15 to −2 V (p.4), abs −17 V | ✓ | −5.9 V |
| dual converter (U3) | 16 | FBN | PRE_FBN | regulates to 0 V ± 24 mV; divider resistor R4 from VREF, R3 from VNEG (p.13) | ✓ | R10 from VREF, R11 from VNEG_PRE |
| dual converter (U3) | 17 | VREF | VREF | 1.213 V output; 220 nF to ground; lower resistor of the negative divider (p.3) | ✓ | C12 220 nF; load 14 µA (specified at 10 µA) |
| dual converter (U3) | 18 | CN | NetC17_2 | 4.7 nF to ground (p.15); C0G in the parts list (p.12) | ✓ | C17 4.7 nF C0G |
| dual converter (U3) | 19 | AGND | GND | analog ground, joined to PGND (p.26) | ✓ | |
| dual converter (U3) | 21 | CP | NetC16_2 | 10 nF to ground (p.15) | ✓ | C16 10 nF X7R |
| dual converter (U3) | 22 | FBP | PRE_FBP | regulates to 1.213 V (1.189 to 1.237); R1 from VPOS, R2 to ground, R2 below 200 kΩ (p.12) | ✓ | R8 383 kΩ, R9 100 kΩ |
| dual converter (U3) | 23 | VPOS | VPOS_PRE | positive output sense, VIN + 0.5 V to 15 V (p.4), abs 17 V | ✓ | 5.71 V min against 4.2 + 0.5 = 4.7 V |
| dual converter (U3) | 25 | PAD | GND | thermal pad to the PGND plane (p.26) | ✓ | |
| boost rectifier (D1) | 2 | A | SW_P | anode at the switch node (TPS65131 p.11); PMEG2010AEB pin 2 = anode (p.1) | ✓ | |
| boost rectifier (D1) | 1 | K | VPOS_PRE | cathode at the output; VR 20 V, IF 1 A (p.2) | ✓ rating; leakage ✗ | PR-01 |
| inverter rectifier (D2) | 1 | K | SW_N | cathode at the switch node (TPS65131 p.11) | ✓ | |
| inverter rectifier (D2) | 2 | A | VNEG_PRE | anode at the negative output; blocks VBAT + 5.9 V = 10.1 V of 20 V | ✓ rating; leakage ✗ | PR-01 |
| boost inductor (L1) | 1, 2 | | VBAT, SW_P | between input and switch node (p.11) | ✓ | |
| inverter inductor (L2) | 1, 2 | | SW_N, GND | between switch node and ground (p.11) | ✓ | |

Symbol against the part: the 24 pin numbers and the pad in `pins.csv` match the RGE pinout (TPS65131 p.3, Table 5-1) pin for pin. The datasheet is for TPS65130 and TPS65131; the 2 A figures (TPS65131) are used throughout. The inductor datasheet is the CKNR4018Z series sheet and lists CKNR4018Z-3R3MC (p.4). The diode datasheet is PMEG2010AEB; the "F" of PMEG2010AEBF is a packing suffix (LCSC lists C282563 as PMEG2010AEB,115).

## Values worked out again

| Quantity | Formula and numbers | Result | Worst case (tolerance, 0–50 °C) | Requirement | OK |
|---|---|---|---|---|---|
| VPOS_PRE | VFBP × (1 + R8/R9) = 1.213 × (1 + 383/100) (p.13 eq. 1) | 5.859 V | VFBP 1.189 to 1.237 V (p.5), ratio ±0.2 % and ±0.125 % drift (two makers, 25 ppm/K each, ±25 K), bias 50 nA × 383 kΩ = ±19 mV: 5.71 to 6.01 V | none on this sheet; the Post-regulator's headroom | value for the comparison |
| VNEG_PRE | VFBN × (1 + R11/R10) − VREF × R11/R10 = −1.213 × 422/86.6 (p.13 eq. 2) | −5.911 V | VREF 1.200 to 1.225 V, VFBN ±24 mV (p.5): IC alone −5.71 to −6.11 V; with ratio ±0.2 %, drift ±0.125 %, bias 50 nA × 422 kΩ = ±21 mV: −5.67 to −6.15 V | as above | value for the comparison |
| Headroom over a 5.04 V and a −5.02 V output | 5.859 − 5.04; 5.911 − 5.02 | 0.82 V; 0.89 V nominal | 5.71 − 5.04 = 0.67 V and 5.67 − 5.02 = 0.65 V at DC, less ripple and load-step dips | the Post-regulator's dropout (not this sheet's) | for the comparison |
| Boost may not go below VIN + 0.5 V | 5.71 V against 4.2 + 0.5 (p.4) | 1.0 V margin | | p.4 | ✓ |
| Feed-forward capacitor (C11) | 6.8 µs / R8 = 6.8 µs / 383 kΩ (p.15 eq. 11) | 17.8 pF, fitted 18 pF C0G | | datasheet | ✓ |
| Feed-forward capacitor (C13) | 7.5 µs / R11 = 7.5 µs / 422 kΩ (p.15 eq. 12) | 17.8 pF, fitted 18 pF C0G | | datasheet | ✓ |
| Divider currents | 1.213 V / 100 kΩ; 1.213 V / 86.6 kΩ | 12.1 µA; 14.0 µA | p.12: 5 to 10 µA, lower resistor below 200 kΩ; VREF is specified at 10 µA | datasheet | ✓ (slightly above the 10 µA test load) |
| Duty cycle, boost | 1 − VBAT/(VPOS + Vf), Vf 0.35 V | 0.52 at 3.0 V, 0.42 at 3.6 V, 0.32 at 4.2 V | limits 12.5 % and 87.5 % (p.6) | | ✓ |
| Duty cycle, inverter | (5.91 + Vf)/(VBAT + 5.91 + Vf) | 0.68 at 3.0 V, 0.64 at 3.6 V, 0.60 at 4.2 V; 0.75 at 2.7 V with the switch drop | limits 12.5 % and 87.5 % | | ✓ |
| Inductor ripple, boost | VBAT × D/(L × f), L × f = 3.3 µH × 1.38 MHz = 4.55 | 0.34 A p-p at 3.0 V, 0.30 A at 4.2 V | 2.64 µH (−20 %) × 1.25 MHz = 3.30: 0.47 A at 3.0 V | p.13 advises below 20 % of the average | ✗ PR-04 |
| Inductor ripple, inverter | same | 0.45 A at 3.0 V, 0.55 A at 4.2 V | 0.62 A at 3.0 V, 0.76 A at 4.2 V | as above | ✗ PR-04 |
| Peak inductor current, boost, 186 mA | p.13 eq. 3: VPOS × IPOS/(VBAT × 0.64) = 5.86 × 0.186/(3.0 × 0.64) = 0.57 A, plus half the ripple 0.24 A | 0.80 A | | switch limit 1.8 A min (p.5); inductor saturation 2.3 A | ✓ 2.2× |
| Peak inductor current, inverter, 155 mA | p.13 eq. 4: (VBAT + 5.91) × INEG/(VBAT × 0.64) = 8.91 × 0.155/1.92 = 0.72 A, plus 0.31 A | 1.03 A | 193 mA: 0.90 + 0.31 = 1.20 A | as above | ✓ 1.5× |
| Maximum output current, positive | p.6 Fig 6-2 at 3.0 V: 770 mA at 5 V, 440 mA at 10 V; scaled to 5.9 V | about 650 mA typ at 3.0 V, 560 mA at 2.7 V | typical curve, datasheet components, 25 °C | PRE-01: 186 mA + ground current | ✓ 3.4× typ |
| Maximum output current, negative | p.7 Fig 6-4: at 3.0 V 440 mA (−4 V) and 220 mA (−10 V); at 2.7 V 370 and 130 mA; scaled by VBAT/(VBAT + Vout) | about 340 mA typ at 3.0 V, 250 mA at 2.7 V, 510 mA at 3.6 V | as above | PRE-01: 155 mA + ground current; survive 193 mA | ✓ 2.1× (1.7×) typ at 3.0 V |
| CCM/DCM boundary, inverter | ΔIL/2 × (1 − D) = 0.276 × 0.40 at 4.2 V | 0.11 A | 0.15 A at 2.64 µH and 1.25 MHz | typical load 117 mA (R-05) | at the boundary: PR-04 |
| Output ripple, capacitive part | I × D/(f × C), C about 17 µF at 5.9 V bias (assumed −15 %) | positive 0.186 × 0.52/(1.38 MHz × 17 µF) = 4.1 mV; negative 0.155 × 0.68/(1.38 MHz × 17 µF) = 4.5 mV | 13.6 µF and 1.25 MHz: 5.7 and 6.2 mV; with ESR and edges the datasheet's own shots show 12 mV (p.22 Fig 8-35) and 30 mV p-p (p.23 Fig 8-36) | none here; R-06 is met after the Post-regulator | value for the comparison |
| Input power, typical loads (94 and 117 mA) | 5.86 × 0.094/0.89 + 5.91 × 0.117/0.80 (efficiency: p.17 Fig 8-3, p.18 Fig 8-9 and 8-11) | 0.62 + 0.87 = 1.49 W, 0.41 A at 3.6 V | 1.40 to 1.65 W | R-10 (board) | value for the comparison |
| Input current, peak loads (186 and 155 mA), 3.0 V | 5.86 × 0.186/0.88 + 5.91 × 0.155/0.78 = 1.24 + 1.18 W | 2.42 W, 0.81 A | efficiency 0.85 and 0.72, outputs +3 %: 2.65 W, 0.88 A at 3.0 V, 0.98 A at 2.7 V | PRE-01 | value for the comparison |
| Off current from the cell | (VBAT − 0.05 V)/(R8 + R9) = (VBAT − 0.05)/483 kΩ, plus ISD (p.5) | 7.4 µA at 3.6 V + 0.2 µA | 8.6 µA at 4.2 V + 1.5 µA = 10.1 µA; U3 pin leakage on VPOS, INP, INN in shutdown is not specified | R-11: 50 µA for the board | 12 to 20 % of the budget: PR-02 |
| Control-supply filter | R7 × C6 = 100 Ω × 100 nF; drop = IQ × R7 | 10 µs, corner 15.9 kHz; 30 to 50 mV at 0.3 to 0.5 mA (p.5) | IQ is given with power-save on; the forced-PWM figure is not specified | VIN pin ≥ 2.7 V (p.4) | open: PR-03 |
| Start-up time after PWR_ON | p.24 Fig 8-45 and 8-46 (3.6 V, 80 Ω load) | positive about 1.2 ms, negative about 1.6 ms | typical only | R-17 (no number) | described in the black box |

## Ratings and states

| Part | State (normal, power-up, unpowered + input driven, overload...) | Sees | Limit (page) | OK |
|---|---|---|---|---|
| dual converter (U3) | normal, cell 3.0 to 4.2 V | VIN and INN 2.95 to 4.2 V | 2.7 to 5.5 V recommended, 6 V abs (p.4) | ✓ |
| dual converter (U3) | end of discharge at peak load | VIN pin = VBAT at the sheet minus 0.05 V; input current 0.88 to 0.98 A | VIN pin ≥ 2.7 V; UVLO threshold up to 2.7 V (p.5); low-impedance supply path asked for (p.25) | ✓ if VBAT at the sheet ≥ 2.75 V: assumption on the supply path, in the black box |
| dual converter (U3) | cell inserted, PWR_ON low | INN steps to VBAT, the VIN pin follows with 10 µs | bead recommended for edges ≥ 275 mV/µs (p.16) | PR-03 |
| dual converter (U3) | switch nodes, normal | INP 6.4 to 6.7 V; INN minus OUTN up to 11 V | 17 V; 24 V (p.4) | ✓ |
| dual converter (U3) | off, VNEG_PRE still charged | FBN pulled toward −5.91 × 86.6/508.6 = −1.0 V, clamped by the pin; current ≤ 6.15 V/422 kΩ = 15 µA | −0.3 V abs (p.4); the datasheet's own circuit does the same (−1.08 V with 1 MΩ and 121 kΩ) | ✓ (15 µA through the clamp) |
| dual converter (U3) | no cell, PWR_ON driven high from outside | ENP, ENN above the VIN pin | VIN + 0.3 V abs (p.4) | not allowed: assumption in the black box |
| dual converter (U3) | dissipation at peak loads, 3.0 V | about 0.25 to 0.32 W (inverter switch 0.44 to 0.62 Ω × 0.31 A² × 0.7, boost switch, switching losses) | RθJA 34.1 °C/W (p.5): +9 to +11 K, Tj about 61 °C at 50 °C | ✓ |
| dual converter (U3) | overload of an output | switch current limit 1.8 to 2.2 A cycle by cycle, thermal shutdown at 150 °C | p.5, p.6 | ✓ survives; output sags |
| boost rectifier (D1) | normal | VR 5.7 to 6.0 V; average 0.19 A, peak 0.80 A | 20 V; 1 A at Tsp ≤ 55 °C; IFRM 3.5 A (p.2) | ✓ |
| boost rectifier (D1) | cell insertion | one resonant pulse, at most 4.2 V/0.41 Ω = 10 A for 25 µs (I²t 0.0013 A²s) | IFSM 6 A for 8 ms (I²t 0.29 A²s) (p.2) | ✓ |
| inverter rectifier (D2) | normal | VR 8.9 to 10.4 V plus ringing; average 0.16 A (0.19 A overload), peak 1.0 to 1.2 A | 20 V; 1 A; IFRM 3.5 A | ✓ |
| boost and inverter rectifiers (D1, D2) | hot, 50 °C ambient | reverse loss of tens of mW that doubles every 10 K | Rth(j-a) 400 K/W, thermal-runaway note (p.2) | ✗ PR-01 |
| boost inductor (L1), inverter inductor (L2) | normal | peak 0.80 A and 1.03 A (1.20 A) | saturation 2.3 A (2.5 typ) at a 30 % drop, 25 °C; temperature-rise current 2.8 A (p.4) | ✓ |
| boost inductor (L1), inverter inductor (L2) | U3 in current limit | peak 1.8 to 2.2 A | saturation 2.3 A at 25 °C, lower when hot | marginal, no damage (current limit acts each cycle): PR-04 |
| input and output capacitors (C7 to C10, C14, C15) | normal | 4.2 V; 6.15 V | 50 V X5R; about 10 to 15 % capacitance loss at 6 V (assumed, no datasheet in the pack) | ✓ |
| small capacitors (C6, C11 to C13, C16, C17) | normal | 4.2 V; 4.8 V; 1.2 V; 6.15 V; below 4.2 V | 50 V; 25 V; 16 V; 25 V; 25 V; 50 V | ✓ |
| divider resistors (R8 to R11), filter resistor (R7) | normal | 56 µW (R8), 83 µW (R11), 25 µW (R7) | 0.1 W, 0.063 W | ✓ |
| whole sheet | VPOS_PRE shorted to ground (not asked by R-15, which names the output rails) | DC path VBAT, L1, D1 with no limit on this sheet | D1 1 A; L1 2.8 A | relies on the over-current protection of the supply: assumption in the black box |
| whole sheet | VNEG_PRE pushed positive from outside | D2 and L2 clamp it to ground at about +0.3 V | D2 1 A | ✓ |

## Dynamics

- **Stability.** Both loops are compensated inside the IC (p.9, p.15). The external parts the datasheet asks for are fitted with its values: 10 nF on CP, 4.7 nF on CN, 220 nF on VREF, feed-forward capacitors worked out with its equations 11 and 12. Output capacitance is 20 µF nominal per rail (about 14 to 18 µF at bias), like the datasheet's 22 µF nominal example (4 × 4.7 µF 25 V, p.12); the datasheet states no minimum.
- **Inductance.** 3.3 µH is the lowest value of the range the IC is "optimized to work with" (3.3 to 6.8 µH, p.14) and falls below it at −20 %. Finding PR-04.
- **Ripple and noise.** Fixed frequency 1.25 to 1.5 MHz (p.6), power-save off. Expected ripple at the outputs about 10 to 15 mV p-p positive and 15 to 30 mV p-p negative, plus the switching edges (see "Values worked out again"). The sheet has no share of R-06; the numbers go to the black box.
- **Load steps.** The datasheet shows about ±50 mV for a 50 mA step on the positive output (p.23 Fig 8-41, at 8 V) and about ±200 mV for a 40 mA step on the negative output (p.24 Fig 8-42, at −8 V, 22 µF). These dips come out of the Post-regulator's headroom.
- **Rectifier thermal balance (PR-01).** Tj = Ta + Rth × (P_F + P_R(Tj)) with P_R = VR × D × IR(Tj). From PMEG2010AEB p.3 Fig. 2 (typical): IR at 10 V is 0.25 mA at 25 °C and 17 mA at 85 °C, a doubling every 9.9 K; at 5.9 V 0.185 mA and 7.3 mA, a doubling every 11.3 K. A steady state exists only while Ta + Rth × P_F stays below the value in the table (tangent condition Rth × dP_R/dT = 1).

  | Rectifier | VR × D | Leakage | Rth 400 K/W | Rth 300 K/W | Rth 200 K/W |
  |---|---|---|---|---|---|
  | inverter rectifier (D2), cell 4.2 V | 10.1 V × 0.60 = 6.06 V | typical | 56 °C | 60 °C | 66 °C |
  | inverter rectifier (D2), cell 4.2 V | same | at the 0.6 mA limit (3.5 × typical) | 38 °C | 42 °C | 48 °C |
  | boost rectifier (D1), cell 3.0 V | 5.9 V × 0.52 = 3.07 V | typical | 78 °C | 83 °C | 90 °C |
  | boost rectifier (D1), cell 3.0 V | same | at the limit | 58 °C | 63 °C | 69 °C |

  Forward loss of D2 (forward voltage at the inductor current of 0.3 to 0.6 A, between the 0.23 V at 0.1 A and 0.51 V at 1 A of p.3 Table 7): typical load 0.117 A × about 0.31 V = 37 mW; peak load 0.155 A × 0.39 V = 60 mW; overload 0.193 A × 0.42 V = 80 mW. At Ta = 50 °C that puts Ta + Rth × P_F at 65, 74 and 82 °C on the standard footprint (400 K/W) and at 57, 62 and 66 °C at 200 K/W. Only the cases at 200 K/W with typical leakage and loads up to the peak have a steady state: Tj 61 °C with 19 mW of reverse loss at the typical load, 68 °C with 32 mW at the peak load.

  Forward loss of D1 at the peak load: 0.186 A × about 0.36 V = 67 mW, so Ta + Rth × P_F = 77 °C at 400 K/W (at the edge of the 78 °C limit) and 63 °C at 200 K/W (inside both limits).

  The thermal resistance on this board is not known to this review (PCB layout is out of scope). The cathode tab is the heat path (p.2), and the cathode of D2 is the switch node SW_N, which a layout keeps small.

## Notes and names checked

| Text on the sheet | What the parts give | OK |
|---|---|---|
| "power-save off" at the grounded power-save pins (U3 pins 9, 11) | PSP = PSN = 0 V disables power-save (p.3, p.10) | ✓ |
| "leave open" at the battery-switch output (U3 pin 7) | allowed when no P-FET is used (p.15) | ✓ (what follows from it: PR-02) |
| Net names VPOS_PRE, VNEG_PRE, VREF, PRE_FBP, PRE_FBN, SW_P, SW_N | carry no numbers | ✓ |
| Inductor value text "3.3uH,2.5A,70mR" (L1, L2) | 3.3 µH ±20 %, DCR 70 typ / 91 max mΩ; saturation current 2.5 A typ, 2.3 A in the limit column; temperature-rise current 3.7 typ / 2.8 A (p.4) | the 2.5 A is the typical figure |
| Rectifier comment "PMEG2010AEBF" (D1, D2) | LCSC C282563 is PMEG2010AEB,115, the same part | ✓ |
| Value texts of the resistors and capacitors against their part numbers | all decode to the stated value, tolerance, voltage and dielectric | ✓, except the LCSC numbers in PR-06 |

## Omit/DNP parts

| Part | Effect of leaving it out | OK |
|---|---|---|
| none: no part on this sheet is marked Omit | | ✓ |

## Watch-list items

| Item | Result |
|---|---|
| none: the watch list has no row for this sheet | |

## Findings

| ID | Stage | Sheet | Part(s) | Type | Sev | Finding | Evidence | Proposed fix | Status | Decision | Commit |
|---|---|---|---|---|---|---|---|---|---|---|---|
| PR-01 | internal | Pre-regulator | inverter rectifier (D2), boost rectifier (D1) | risk | B | The rectifiers are an ultra-low-VF 20 V type whose reverse leakage is so high that the inverter rectifier (D2) has no thermally stable operating point at the top of the temperature range (R-13, 50 °C) on a standard footprint, and none at any load with a part at the leakage limit; thermal runaway ends with the diode destroyed and VNEG_PRE lost. The boost rectifier (D1) has more margin: it is at the edge on a standard footprint at the peak load and fails the same sum with a high-leakage part. Below runaway the leakage still costs 20 to 30 mW of the negative rail when warm. | PMEG2010AEB p.3 Table 7: IR at VR = 10 V, 25 °C: 0.17 mA typ, 0.6 mA max. p.3 Fig. 2 (typical): at 10 V 0.25 mA at 25 °C and 17 mA at 85 °C, doubling every 9.9 K. p.2: Rth(j-a) 400 K/W, Rth(j-sp) 75 K/W, and the note "thermal runaway has to be considered". D2 blocks VBAT + 5.91 V = 10.1 V for D = 0.60 of the period (cell 4.2 V): P_R = 6.06 V × IR(Tj). Forward loss: 0.117 A × 0.31 V = 37 mW (typical load), 0.155 A × 0.39 V = 60 mW (peak). Tj = Ta + Rth × (P_F + P_R(Tj)) has a solution only if Ta + Rth × P_F is below 56 °C (400 K/W), 60 °C (300 K/W), 66 °C (200 K/W) with typical leakage, and below 38, 42, 48 °C at the 0.6 mA limit. At 50 °C ambient: 50 + 400 × 0.037 = 65 °C, no solution; at 200 K/W 57 °C (Tj 61 °C, P_R 19 mW) and 62 °C at the peak load (Tj 68 °C, P_R 32 mW), no solution at the leakage limit. D1 blocks 5.9 V for D = 0.52 (cell 3.0 V), P_R = 3.07 V × IR(Tj) with IR 0.185 mA at 25 °C and 7.3 mA at 85 °C (Fig. 2): limits 78 °C (400 K/W, typical leakage), 58 °C (400 K/W, leakage limit), 69 °C (200 K/W, leakage limit), against 50 + 400 × 0.067 = 77 °C and 50 + 200 × 0.067 = 63 °C at the peak load (0.186 A × 0.36 V = 67 mW). The thermal resistance on this board is unknown to the review (layout out of scope); the cathode tab is the heat path and D2's cathode is the switch node. | Pre-regulator sheet: replace D1 and D2 with a 40 V Schottky of low leakage. Preferred: Nexperia PMEG4010CEH,115 (SOD-123F, LCSC C193342, 36,495 in stock on 2026-12-17): IR 1.1 µA typ at 10 V and 25 °C, about 0.1 mA at 85 °C, 50 µA max at 40 V; VF 0.42 V typ at 0.5 A; Rth(j-a) 330 K/W standard footprint, 150 K/W with 1 cm² of cathode copper; IFRM 7 A. It needs a new library row and a SOD-123F footprint in place of SOD-523. With no footprint change: TECH PUBLIC B5819WT (SOD-523, LCSC C5310950, 3,760 in stock, already named in library/LCSC_parts.csv): 40 V, 1 A, IR 10 µA typ and 40 µA max at 40 V and 25 °C, VF 0.42 V typ at 0.5 A, RθJA 250 °C/W, Tj max 125 °C; its datasheet has no leakage-against-temperature curve. Neither datasheet is in the review store yet. | open | | |
| PR-02 | internal | Pre-regulator | dual converter (U3) pin 7 (BSW), boost inductor (L1), boost rectifier (D1), positive feedback divider (R8, R9) | note | C | VPOS_PRE is never off. With PWR_ON low it sits at VBAT minus the drop of the boost rectifier (D1), 2.9 to 4.2 V, because the battery-switch output is left open and nothing breaks the path VBAT, L1, D1. This sheet then draws up to 10 µA from the cell (20 % of R-11) and keeps the Post-regulator's positive input powered whenever a cell is fitted. At cell insertion the positive output capacitors (C9, C10) charge through L1 in one resonant pulse and VPOS_PRE can ring up to 8.1 V and stay there. | TPS65131 p.9 §7.3.4: with the boost disabled "the external rectifying diode, together with the boost inductor, form a DC current path which could discharge the battery"; BSW exists to drive a P-FET in that path; p.15 §8.2.2.5 allows leaving it floating. Sheet: BSW open with the note "leave open"; L1 pin 1 on VBAT. Off current: (VBAT − 0.05 V)/(383 kΩ + 100 kΩ) = 6.1 µA at 3.0 V, 7.4 µA at 3.6 V, 8.6 µA at 4.2 V, plus ISD ≤ 1.5 µA (p.5) = up to 10.1 µA; U3's pin leakage on VPOS, INP and INN in shutdown is not specified. Insertion: Z0 = √(3.3 µH/20 µF) = 0.41 Ω, undamped peak 4.2 V/0.41 Ω = 10 A for π√(LC) = 25 µs; the capacitors can reach 2 × 4.2 V − 0.3 V = 8.1 V and D1 blocks the way back (discharge only through 483 kΩ and the load). | For the comparison to settle: whether the board's off current closes within R-11 and whether the Post-regulator accepts a live input of 2.9 to 8.1 V while off. If not, Pre-regulator sheet: add the battery switch the IC provides for, a P-channel FET DMG2305UX-7 (library row "MOSFET,P Ch,20V,4.2A,SOT23", LCSC C150470) between VBAT and L1 pin 1, source to VBAT, drain to L1, gate to BSW (U3 pin 7), with the boost input capacitor (C8) left on the VBAT side (TPS65131 p.11 Fig 8-1). VPOS_PRE is then 0 V while off. | open | | |
| PR-03 | internal | Pre-regulator | control-supply filter resistor (R7), control-supply filter capacitor (C6), dual converter (U3) pins 4 to 6 | risk | C | The control supply pin (U3 pin 4) follows the inverter input pins (U3 pins 5, 6) through a 100 Ω / 100 nF filter. For a fast-rising input the datasheet asks for a ferrite bead in place of that resistor; a bare cell pressed into its clips is such an edge unless the supply path slows it. Also, the drop across the 100 Ω in forced PWM is not known, and it comes straight off the margin to the 2.7 V minimum at the end of discharge. | TPS65131 p.16 §8.2.3.2: "For applications where input voltages VI with a fast rising edge (slew rate ≥ 275 mV/µs) are expected, it is recommended to replace the resistor R7 with a ferrite bead to minimize the delay between the signals on the INN pin and VIN pin", example BLM18KG101TN1. Sheet: R7 100 Ω, C6 100 nF, τ = 10 µs. With the 20 µF this sheet hangs on VBAT the edge reaches 275 mV/µs when the charging current exceeds 20 µF × 0.275 V/µs = 5.5 A, that is with a source path below 4.2 V/5.5 A = 0.76 Ω (more capacitance on VBAT elsewhere slows it in proportion). Drop: p.5 gives IQ into VIN as 300 µA typ, 500 µA max with ENP = ENN = PSP = PSN = VIN (power-save on): 30 to 50 mV; no figure for power-save off as used here; each 1 mA is 0.1 V against VIN ≥ 2.7 V (p.4) and a UVLO threshold of up to 2.7 V (p.5). | Pre-regulator sheet: replace R7 (0402, 100 Ω) with the bead the datasheet names, Murata BLM18KG101TN1 (0603, 100 Ω at 100 MHz, ordering code BLM18KG101TN1D): new library row, and an 0603 footprint at R7. Or keep R7 if the comparison shows the VBAT edge at cell insertion stays below 275 mV/µs; then measure the voltage across R7 at bring-up with both converters running. | open | | |
| PR-04 | internal | Pre-regulator | boost inductor (L1), inverter inductor (L2) | question | C | Was 3.3 µH chosen on purpose? It is the lowest value of the range the IC is optimized for and falls below it at tolerance. It gives inductor ripple of 85 to 290 % of the average current where the datasheet advises 20 %, puts the inverter on the boundary between continuous and discontinuous conduction at the typical load, and raises the ripple the Post-regulator has to reject. The 4.7 µH part of the same series would cut the ripple by 30 % but saturates below the switch current limit. | TPS65131 p.14: "optimized to work with inductance values from 3.3 µH to 6.8 µH", 4.7 µH recommended; p.13: ripple below 20 % of the average inductor current. CKNR4018Z p.4: 3.3 µH ±20 % = 2.64 µH minimum, saturation 2.3 A (2.5 typ), DCR 70 typ / 91 max mΩ. Ripple = VBAT × D/(L × f). Boost at 3.6 V: 3.6 × 0.42/(3.3 µH × 1.38 MHz) = 0.33 A p-p (0.46 A at 2.64 µH and 1.25 MHz) on an average of 0.16 A (94 mA load) to 0.39 A (186 mA at 3.0 V). Inverter at 4.2 V: 4.2 × 0.60/(3.3 µH × 1.38 MHz) = 0.55 A p-p (0.76 A worst) on 0.29 to 0.48 A; boundary load = ΔIL/2 × (1 − D) = 0.276 A × 0.40 = 0.111 A (0.153 A worst) against the typical 0.117 A of R-05. CKNR4018Z-4R7MC (p.4): 4.7 µH, DCR 90 typ / 117 max mΩ, saturation 1.9 A (2.16 typ), below the 2.2 A maximum switch current limit (TPS65131 p.5). | No change before the first build. At bring-up measure the ripple at the test points (TP3, TP4) and on the ±5 V rails over 3.0 to 4.2 V and from the typical to the peak load. If it is too high, Pre-regulator sheet: fit CKNR4018Z-4R7MC in L1 and L2 (same footprint, new library row, LCSC number to be looked up), accepting saturation in current limit. | open | | |
| PR-05 | internal | Pre-regulator | negative feedback divider (R10, R11) | question | C | Both resistors of the negative feedback divider have no LCSC source, on the sheet or in the library, so JLCPCB cannot fit them from stock (R-18). Their 0.1 % tolerance buys little here: the IC's own tolerance on VNEG_PRE is ±3.4 %. | parts.csv: R10 RNCF0402BTE86K6 and R11 RNCF0402BTE422K have an empty LCSC cell and source. library/LCSC_parts.csv, rows for both: "no ... 0.1% 0402 at LCSC/JLC: global sourcing or consign", with 1 % fallbacks Vishay CRCW040286K6FKED (C843908, 9,300 in stock on 2026-12-17) and Yageo RC0402FR-07422KL (C477738, 14,700 in stock). VNEG_PRE = VFBN × (1 + R11/R10) − VREF × R11/R10 with VREF 1.200 to 1.225 V and VFBN ±24 mV (TPS65131 p.5): IC alone 0.024 × 5.873 − 1.200 × 4.873 = −5.71 V to −0.024 × 5.873 − 1.225 × 4.873 = −6.11 V. With 0.1 % resistors, drift and bias current: −5.67 to −6.15 V. With 1 % resistors (±2 % on the ratio, 100 ppm/K): −5.54 to −6.28 V. | Designer's choice, Pre-regulator sheet. (a) Keep the 0.1 % parts and have them consigned or sourced globally, as the library table says. (b) Use the stocked 1 % parts: R10 = CRCW040286K6FKED (C843908), R11 = RC0402FR-07422KL (C477738); the smallest magnitude of VNEG_PRE falls from 5.67 V to 5.54 V, which the comparison must hold against the Post-regulator's dropout. | open | | |
| PR-06 | internal | Pre-regulator | positive feedback divider lower resistor (R9), inverter compensation capacitor (C17) | bug | D | Two LCSC numbers point to a different part than the part number beside them. R9 is named as the 25 ppm/K resistor but carries the LCSC number of the 50 ppm/K one. C17 is named as a TDK part but carries the LCSC number of a Murata equivalent. Electrically both are harmless here. | parts.csv: R9 RT0402BRD07100KL with C136979 (source: library). LCSC on 2026-12-17: C136979 is RT0402BRE07100KL (50 ppm/K, 48,150 in stock); C852472 is RT0402BRD07100KL (1,030,450 in stock); library/LCSC_parts.csv lists both rows for R9. C17: TDK C1005C0G1H472J050BA, description "verify part number at order", with C1518204, which LCSC lists as Murata GRM1555C1H472JE01D (4.7 nF C0G 5 % 50 V 0402). Effect of 50 instead of 25 ppm/K on VPOS_PRE: 25 ppm/K × 25 K × 3.83/4.83 = 0.05 %. | Library, not the sheet: in the row "RES,100k,0.1%,0.063W,0402" set the LCSC number to C852472; in the row "CAP,Cer,4.7nF,5%,50V,C0G,0402" set manufacturer and part number to Murata GRM1555C1H472JE01D, then update the two parts on the sheet from the library. | open | | |

## Fixes made

| Finding | Change | Commit | Verified (netlist before/after) |
|---|---|---|---|
| none in the first pass | | | |

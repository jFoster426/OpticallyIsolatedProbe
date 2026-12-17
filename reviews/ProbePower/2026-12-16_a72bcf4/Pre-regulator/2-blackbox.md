# Pre-regulator - black box (ProbePower, review 2026-12-16_a72bcf4, sheet as of 6701191)

Written 2026-12-17 in the first pass, for the sheet as it stands (no fixes made; the sheet is unchanged since a72bcf4). The numbers are in `2-blackbox.csv`, one row per net of `ports.csv` (5 nets). This document gives the arithmetic and the datasheet pages behind them. Datasheets: TPS65131 (SLVS493E), CKNR4018Z series, PMEG2010AEB.

Open findings that change a row when they are fixed: PR-01 (rectifiers: the output-current rows hold at 50 °C only after it), PR-02 (VPOS_PRE while off, the off current on VBAT), PR-03 (edge on VBAT), PR-05 (range of VNEG_PRE).

## What the sheet does, seen from outside

- **PWR_ON high:** VPOS_PRE = +5.86 V (5.71 to 6.01 V) and VNEG_PRE = −5.91 V (−5.67 to −6.15 V), both made from VBAT by one dual switching converter (U3) at a fixed 1.25 to 1.5 MHz.
  - VPOS_PRE = VFBP × (1 + R8/R9) = 1.213 V × (1 + 383 kΩ/100 kΩ).
  - VNEG_PRE = −VREF × R11/R10 = −1.213 V × 422 kΩ/86.6 kΩ.
- **PWR_ON low:** both converters stop and the converter IC takes ≤ 1.5 µA. VNEG_PRE is left to discharge through its load. **VPOS_PRE does not go to 0 V:** it stays at VBAT minus the forward drop of the boost rectifier (D1), 2.9 to 4.2 V, because the boost path VBAT, L1, D1 has no switch (finding PR-02).
- **Output current available** (typical curves, 25 °C): positive about 650 mA at VBAT = 3.0 V; negative about 340 mA at 3.0 V and 250 mA at 2.7 V.
- **Ripple on the outputs:** about 10 to 15 mV p-p positive and 15 to 30 mV p-p negative at the switching frequency, plus the switching edges.
- **Draw from VBAT:** 1.49 W (0.41 A at 3.6 V) at the typical loads of R-04 and R-05; 2.42 W typ, 2.65 W max (0.81 to 0.88 A at 3.0 V) at the peak loads; up to 10 µA while off. The Post-regulator's own ground current is not in these figures.
- **Start-up:** VPOS_PRE is in regulation about 1.2 ms and VNEG_PRE about 1.6 ms after PWR_ON rises (typical).

## Nets

### VBAT (power in)

| Quantity | Value | Where from |
|---|---|---|
| Works with | 2.75 to 5.5 V at the sheet | TPS65131 p.4: 2.7 to 5.5 V at the VIN and INN pins; p.5: the UVLO threshold is 2.1 to 2.7 V, so a worst-case part needs the full 2.7 V; plus IQ × R7 = 0.3 to 0.5 mA × 100 Ω = 0.03 to 0.05 V |
| Survives | −0.3 to 6 V | p.4 absolute maximum. Reverse polarity is not survived on this sheet |
| Input power, typical loads | 5.86 V × 0.094 A/0.89 + 5.91 V × 0.117 A/0.80 = 0.62 + 0.87 = 1.49 W: 0.41 A at 3.6 V, 0.50 A at 3.0 V, 0.35 A at 4.2 V | efficiency read from p.17 Fig 8-3 (5 V, forced PWM: 88.5 % at 3 V, 91 % at 4.2 V at 100 mA) and p.18 Fig 8-9 and 8-11 (−4 V and −10 V: about 82 % at 100 mA, 76 to 82 % at 150 mA and 3 V) |
| Range of the above | 1.40 to 1.65 W | efficiency 0.86 to 0.91 and 0.76 to 0.82, output voltages at their limits. The curves are for the datasheet's 4.7 µH inductors and rectifiers, so this design's figure is an estimate |
| Input current, peak loads, 3.0 V | 5.86 × 0.186/0.88 + 5.91 × 0.155/0.78 = 1.24 + 1.18 = 2.42 W: 0.81 A typ. With 0.85 and 0.72 and the outputs 3 % high: 2.65 W: 0.88 A at 3.0 V, 0.98 A at 2.7 V | as above |
| Input current, overload on the negative rail (193 mA) | 1.24 + 5.91 × 0.193/0.74 = 2.78 W: 0.93 to 0.95 A at 3.0 V | as above |
| Start-up | each switch current limit ramps to 1.8 to 2.2 A over about 1 ms; the peak depends on the load being started | p.5, p.9 §7.3.5, p.25 |
| Off | (VBAT − 0.05 V)/483 kΩ = 6.1 µA at 3.0 V, 7.4 µA at 3.6 V, 8.6 µA at 4.2 V through the positive feedback divider (R8, R9), which stays powered through L1 and D1; plus the shutdown current of U3, 0.2 µA typ, 1.5 µA max | p.5 ISD; p.9 §7.3.4. The leakage into U3's VPOS, INP and INN pins in shutdown is not specified (?) |
| Capacitance on the net | C7 + C8 = 2 × 10 µF 50 V X5R (about 19 µF at 4 V, assumed), and C6 = 100 nF behind R7 = 100 Ω | sheet |
| Ripple the sheet puts on it | the inverter's input current is a pulse train of height equal to the inductor current (0.3 to 1.2 A) at duty 0.60 to 0.68; into C7 alone: 0.53 A × 0.68 × 0.32/(1.38 MHz × 9.5 µF) = 9 mV p-p, plus the boost inductor's triangle (0.30 to 0.47 A p-p) and the edges. Estimate 10 to 20 mV p-p at the sheet; the level seen elsewhere depends on the impedance between | calc |
| Cell insertion | the positive output capacitors charge through L1 and D1: Z0 = √(3.3 µH/20 µF) = 0.41 Ω, at most 4.2 V/0.41 Ω = 10 A for π√(LC) = 25 µs when nothing else limits it | calc |

### PWR_ON (control in)

| Quantity | Value | Where from |
|---|---|---|
| Thresholds | low ≤ 0.4 V, high ≥ 1.4 V, fixed levels | p.5 |
| Input current | 0.01 µA typ, 0.1 µA max per pin, two pins (ENP, ENN) | p.5 |
| Allowed level | 0 V to the lower of 5.5 V and VIN pin + 0.3 V; the VIN pin is VBAT − 0.03 to 0.05 V, so the high level must not exceed VBAT + 0.25 V | p.4 recommended (0 to 5.5 V) and absolute maximum (−0.3 V to VIN + 0.3 V) |
| Pull resistor | none on this sheet | sheet |
| Start-up after a rising edge | positive rail about 1.2 ms, negative rail about 1.6 ms | p.24 Fig 8-45 (200 µs/div: enable at 1 div, output settled at about 7 div) and Fig 8-46 (500 µs/div: enable at 1 div, settled at about 4.3 div), both at 3.6 V into 80 Ω |
| No cell fitted | a high level would drive the unpowered IC through the pin's clamp; the current is not specified (?) | p.4 |

### VPOS_PRE (power out)

| Quantity | Value | Where from |
|---|---|---|
| Voltage, PWR_ON high | 5.859 V nominal; 5.71 to 6.01 V | VFBP 1.189 to 1.237 V (p.5); R8/R9 = 3.83 ± 0.2 % (two 0.1 % parts) and ± 0.125 % drift (25 ppm/K each, different makers, ± 25 K); bias current 50 nA × 383 kΩ = ± 19 mV (p.5). Low: 1.189 × (1 + 3.83 × 0.99675) − 0.019 = 5.709. High: 1.237 × (1 + 3.83 × 1.00325) + 0.019 = 6.009 |
| Voltage, PWR_ON low | VBAT − Vf(D1): 2.9 to 4.2 V | PMEG2010AEB p.3: 30 mV at 0.1 mA, 80 mV at 1 mA |
| Voltage right after cell insertion | between VBAT − Vf and at most 2 × 4.2 V − 0.3 V = 8.1 V, then held: D1 blocks the way back, discharge through 483 kΩ (time constant 9 s) and the load | calc (resonant charge of C9 + C10 through L1); the real value depends on the resistance of the supply path |
| Current available | about 650 mA at 3.0 V, 560 mA at 2.7 V (typ) | p.6 Fig 6-2: 770 mA at 5 V and 440 mA at 10 V output at 3.0 V; 660 and 400 mA at 2.7 V; scaled by 5/5.86 |
| Load regulation | below 2 mV from 0 to 200 mA (typ) | p.21 Fig 8-24 |
| Load step | about ± 50 mV for a 50 mA step, back within 0.5 ms (typ, at 8 V) | p.23 Fig 8-41 |
| Ripple | capacitive part I × D/(f × C) = 0.186 × 0.52/(1.38 MHz × 17 µF) = 4.1 mV, worst 0.186 × 0.52/(1.25 MHz × 13.6 µF) = 5.7 mV; with ESR and edges about 10 to 15 mV p-p | calc; p.22 Fig 8-35 shows about 12 mV p-p at 5.5 V and 275 mA with 22 µF |
| Capacitance | C9 + C10 = 2 × 10 µF 50 V X5R; about 14 to 18 µF at 5.9 V (bias loss assumed 10 to 15 %, tolerance ± 20 %) | sheet; assumed |
| Start-up | in regulation about 1.2 ms after PWR_ON, rising from VBAT − Vf | p.24 Fig 8-45 |

### VNEG_PRE (power out)

| Quantity | Value | Where from |
|---|---|---|
| Voltage, PWR_ON high | −5.911 V nominal; −5.67 to −6.15 V | VNEG = VFBN × (1 + R11/R10) − VREF × R11/R10, R11/R10 = 4.873; VREF 1.200 to 1.225 V and VFBN ± 24 mV (p.5): the IC alone gives −5.71 to −6.11 V; ratio ± 0.2 % and ± 0.125 % drift, bias 50 nA × 422 kΩ = ± 21 mV. Smallest magnitude (VREF 1.200 V, VFBN +24 mV, ratio 4.857): 0.024 − 1.176 × 4.857 = −5.688 V, and 21 mV of bias toward zero: −5.667 V. Largest magnitude (VREF 1.225 V, VFBN −24 mV, ratio 4.889): −0.024 − 1.249 × 4.889 = −6.130 V, and 21 mV of bias: −6.151 V |
| Voltage, PWR_ON low | discharges toward 0 V through the load and R11 + R10 = 509 kΩ; no active discharge | sheet; p.9 |
| Clamp | a positive voltage on the net is clamped to ground by D2 through L2 (about +0.3 V, up to 1 A) | sheet; PMEG2010AEB p.2, p.3 |
| Current available | about 340 mA at 3.0 V, 250 mA at 2.7 V, 510 mA at 3.6 V, 625 mA at 4.2 V (typ) | p.7 Fig 6-4: at 3.0 V 440 mA (−4 V) and 220 mA (−10 V); at 2.7 V 370 and 130 mA; at 3.6 V 650 and 350 mA; at 4.2 V 790 and 435 mA; scaled as VBAT/(VBAT + Vout) between the two curves. With the lowest current limit (1.8 A against 1.95 A typ), 3.3 µH instead of 4.7 µH and a hot switch, about 20 % less |
| Load regulation | magnitude rises about 3 mV per 100 mA (typ) | p.22 Fig 8-30 and 8-32 |
| Load step | about ± 200 mV for a 40 mA step, back within 1 ms (typ, at −8 V with 22 µF) | p.24 Fig 8-42 |
| Ripple | capacitive part 0.155 × 0.68/(1.38 MHz × 17 µF) = 4.5 mV, worst 6.2 mV; with ESR and edges about 15 to 30 mV p-p | calc; p.23 Fig 8-36 shows about 30 mV p-p at −8 V and 267 mA, Fig 8-38 about 15 mV p-p at 10 mA |
| Conduction mode | boundary load = ΔIL/2 × (1 − D) = 0.111 A at 4.2 V (0.153 A at 2.64 µH and 1.25 MHz): at the typical load of 117 mA the converter is at the boundary | calc; p.8 (the inverter can go discontinuous) |
| Capacitance | C14 + C15 = 2 × 10 µF 50 V X5R; about 14 to 18 µF at 5.9 V (assumed as above) | sheet; assumed |
| Start-up | in regulation about 1.6 ms after PWR_ON, from 0 V | p.24 Fig 8-46 |

### GND

Reference of both rails. It carries the sheet's input return (up to about 1 A average) and the switching loops: the inverter inductor (L2) returns its 0.45 to 0.76 A p-p ripple to ground, and the input and output capacitors carry the pulsed switch and rectifier currents. Analog ground, power ground and the thermal pad of the converter (U3) are joined on the sheet (TPS65131 p.26).

## Assumptions about the neighbours

- **Whoever supplies VBAT:**
  - keeps VBAT at this sheet at or above 2.75 V at 0.9 to 1.0 A, down to the cell cut-off. With the cut-off as low as 2.955 V at the cell (R-12) that leaves (2.955 − 2.75) V/0.95 A = about 0.2 Ω for everything between the cell clips and this sheet, and that path also carries the +3V3 current. Below 2.7 V at the IC a worst-case part goes into under-voltage lockout and may toggle (TPS65131 p.25);
  - blocks a reversed cell and never lets more than 5.5 V onto VBAT;
  - limits the current into a fault on VPOS_PRE, which this sheet does not limit;
  - gives an edge slower than 275 mV/µs at cell insertion, or the control-supply filter resistor (R7) is replaced by a bead (PR-03);
  - tolerates the 10 A, 25 µs charging pulse at cell insertion and 10 to 20 mV p-p of 1.25 to 1.5 MHz ripple on VBAT.
- **Whoever drives PWR_ON:**
  - drives it to a defined level in every state, also at cell insertion and with no firmware (this sheet has no pull-down);
  - high level between 1.4 V and VBAT + 0.25 V, low level below 0.4 V, one clean edge;
  - never drives it high while no cell is fitted.
- **Whoever loads VPOS_PRE and VNEG_PRE (the Post-regulator):**
  - takes at most 186 mA and 155 mA (193 mA in overload) plus its own ground current, and limits the current itself when its outputs are shorted;
  - works with inputs of 5.71 to 6.01 V and −5.67 to −6.15 V, less the ripple and the load-step dips above;
  - rejects 10 to 30 mV p-p at 1.25 to 1.5 MHz and the switching edges far enough for R-06;
  - accepts 2.9 to 8.1 V on VPOS_PRE while PWR_ON is low and takes next to no current from it then;
  - accepts that the positive pre-rail is present before the negative one (always, and by about 0.4 ms after PWR_ON).

## Against the requirements

| Requirement | What this sheet achieves | Margin |
|---|---|---|
| PRE-01, positive: 186 mA + ground current, cell at 3.0 V, 0 to 50 °C | about 650 mA typ with VBAT = 3.0 V at the sheet, 560 mA at 2.7 V | 3.4× typ. At 50 °C only once PR-01 is settled |
| PRE-01, negative: 155 mA + ground current, survive 193 mA | about 340 mA typ at 3.0 V, 250 mA at 2.7 V; about 20 % less at the limits | 2.1× typ (1.7× for 193 mA) at 3.0 V; 1.6× (1.3×) at 2.7 V. At 50 °C the inverter rectifier (D2) can run away thermally: PR-01 |
| R-11, this sheet's share of 50 µA | 6.1 to 8.6 µA + ≤ 1.5 µA, plus unspecified pin leakage, plus whatever the Post-regulator takes from the live VPOS_PRE | 12 to 20 % of the budget used here |
| R-10, this sheet's share | 1.49 W typ (1.40 to 1.65 W) from the cell at the typical loads, 0.41 A at 3.6 V | board sum is for the comparison; on a 12.06 Wh cell (3.35 Ah × 3.6 V) this sheet alone would run 7.3 to 8.6 h |
| R-13, 0 to 50 °C | converter: junction about 61 °C at 50 °C and peak loads. Rectifiers: PR-01 | open |
| R-15, as far as this sheet goes | the converter limits each switch to 1.8 to 2.2 A and shuts down at 150 °C; an overload behind the Post-regulator makes the pre-rail sag. A short directly on VPOS_PRE is not limited here | depends on the Post-regulator's current limit and the supply's protection |
| R-16, R-17, as far as this sheet goes | VPOS_PRE never goes negative and VNEG_PRE is clamped at +0.3 V by D2; the two pre-rails do not rise together: VPOS_PRE is at VBAT − Vf before PWR_ON, VNEG_PRE at 0 V | tracking has to come from the Post-regulator |
| R-18 | negative feedback divider (R10, R11) has no LCSC source: PR-05 | open |

## Unknowns

- **VBAT, current while off:** the leakage into the converter's VPOS, INP and INN pins in shutdown is not in the datasheet (only the shutdown current into VIN, p.5). Marked `?` in the CSV.
- **PWR_ON, no cell fitted:** the current the enable pins' clamp takes when PWR_ON is high and VBAT is absent is not specified. Marked `?`.
- **VPOS_PRE, no cell fitted:** the current into the converter's pin 23 from an external voltage is not specified. Marked `?`.
- **VIN pin current with power-save off:** the datasheet gives the quiescent current only with power-save on, so the drop across the control-supply filter resistor (R7) while both converters switch is an estimate (PR-03).
- **Capacitance at bias** of the 10 µF 50 V X5R parts: no datasheet in the pack; 10 to 15 % loss at 6 V is assumed.
- **Efficiency, ripple and maximum current** are read from the datasheet's typical curves, which were measured with its own 4.7 µH inductors and rectifiers. With this sheet's 3.3 µH inductors and rectifiers they are estimates to be checked at bring-up on the test points (TP3, TP4).
- **Thermal resistance of the rectifiers on this board** (layout is out of scope) decides PR-01.

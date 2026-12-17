# 3V3 - black box (ProbePower, review 2026-12-16_a72bcf4, sheet as of 6701191)

Written in the first pass, for the sheet as it stands (no fixes made; 3V3.SchDoc is unchanged since a72bcf4). The numbers are in `2-blackbox.csv`, one row per net in `ports.csv` (5 nets). This file gives the arithmetic and the datasheet pages behind them. Every number was worked out from the parts; the `required` column was filled afterwards.

Parts named here: cell ideal diode (U6, MAX40200AUK+T), 3.3 V buck-boost converter (U7, TPS63001DRCR), USB input resistor (R20, 2.2 Ω 0402), USB blocking diode (D7, PMEG2010AEB), cell-side capacitor (C28, 1 µF), converter input capacitor (C29, 10 µF), converter output capacitors (C30, C32, 10 µF each), output filter capacitor (C33, 10 µF), 0 Ω links (FB3, R21), converter inductor (L3, 2.2 µH).

## What the sheet does, seen from outside

```
+3V3 = 3.3 V   when  (VBAT present AND PWR_ON high)  OR  VBUS present
+3V3 = off     otherwise (disconnected from the input, decays into its load)
```

- The two sources meet on an internal node (V3V3_IN). The higher of (VBAT − 0.03 to 0.09 V) and (VBUS − 2.2 Ω × I − 0.23 V) feeds the converter. At VBUS 5.0 V that is always USB; at VBUS 4.4 V a cell above about 3.9 V feeds +3V3 while PWR_ON is high.
- PWR_ON switches only the cell path. With VBUS present, +3V3 is on whatever PWR_ON does.
- The converter runs at fixed frequency (1.25 to 1.5 MHz, power-save off) and steps down or up as needed, so +3V3 does not depend on which source is in use.
- Output: 3.224 to 3.366 V at the port for 0 to 100 mA (set-point tolerance assumed, see +3V3). Ripple by calculation 0.7 to 4.6 mV p-p plus switching spikes.
- Draw: from the cell 58 mA typ, 151 mA max while on (efficiency assumed); 0.8 µA typ, 3.5 µA max while off. From VBUS 45 mA typ, 115 mA max.
- What crosses between the sources: from the cell into an undriven VBUS 0.14 mA (25 °C) to about 2.4 mA (50 °C, worst) through the USB blocking diode (D7) while the head is on; from VBUS into the cell at most 1.5 µA steady, and up to 0.72 A for about a millisecond at the moment USB is plugged in while the head is on.

## Nets

### VBUS (power in, from the USB connector's sheet)

| Quantity | Value | How |
|---|---|---|
| Works with | 3.3 to 5.5 V | Upper: U7's recommended input maximum 5.5 V (TPS63001 p.4); at no load D7 drops under 0.1 V. Lower: U7 needs 0.33 W/0.75 = 0.44 W; with R20 held to its 63 mW (0.169 A) V3V3_IN must be ≥ 0.44/0.169 = 2.6 V, so VBUS ≥ 2.6 + 0.3 (D7) + 0.169 × 2.31 = 3.3 V |
| Survives | −15 to 6.0 V | Upper: U6's OUT pin is on V3V3_IN, absolute maximum 6 V (MAX40200 p.2); U7 7 V (TPS63001 p.4). Lower: D7 blocks 20 V (PMEG2010AEB p.2) with V3V3_IN at up to 4.2 V |
| Draws, steady | 45 mA typ, 115 mA max | Typ: VBUS 5.0 V, 50 mA load, η 0.8: 0.206 W at V3V3_IN ≈ 4.7 V. Max: VBUS 4.4 V, 100 mA load, η 0.75, R20 2.31 Ω, VF 0.29 V: 2.31·I² − 4.11·I + 0.44 = 0 → I = 0.1145 A |
| Draws, plug-in | peak about 2.1 A, time constant 21 µs, about 48 µC | (5.25 − 0.6)/2.2 Ω; 2.2 Ω × 9.5 µF; 9.5 µF × 5.05 V. After that the converter start-up, limited by R20 to 1.7 to 2.3 W: (VBUS − 0.5)²/(4 × 2.2 Ω) |
| Draws, +3V3 overloaded | up to 1.25 A | (5.0 − 0.55 − 1.7)/2.2 Ω with V3V3_IN at U7's lockout; this overheats R20 (TV-02) |
| Presents | 2.2 Ω + Schottky into 10 µF; no capacitor and no DC path to ground directly on VBUS | pins.csv: only R20 pin 1 is on VBUS |
| Gives back onto an undriven VBUS | 0.14 mA typ at 25 °C, about 0.7 mA typ and about 2.4 mA worst at 50 °C; open-circuit voltage up to the cell voltage | D7 reverse leakage with the head on from the cell (PMEG2010AEB p.3 Table 7: 0.17 mA typ, 0.6 mA max at 10 V; Fig. 2: 0.14 mA at 4 V, 25 °C, 6 mA at 85 °C; 0.14 × (6/0.14)^(25/60) = 0.67 mA at 50 °C; × 3.5 for the maximum). Nothing with the head off |
| Noise | low-pass 7.6 kHz in; about 1 to 2 mA p-p out at the switching frequency | 1/(2π × 2.2 Ω × 9.5 µF); C29's ripple 0.1 A × 0.25/(1.25 MHz × 7.2 µF) = 2.8 mV across 2.2 Ω + about 0.3 Ω |

### +3V3 (power out, to the bus connector's sheet)

| Quantity | Value | How |
|---|---|---|
| Gives | 3.224 / 3.30 / 3.366 V at the port, 0 to 100 mA, either source, 0 to 50 °C | Set point 3.3 V ±1 %: **assumed** from the adjustable version's feedback voltage (495 to 505 mV with PS/SYNC = VIN, TPS63001 p.5); the datasheet has no row for the fixed version. Line regulation 0.5 % max, load regulation 0.5 % max (p.5). Low: 3.3 × 0.98 − 0.1 A × 2 × 50 mΩ (FB3, R21; ERJ p.3) = 3.224 V. High: 3.3 × 1.02 = 3.366 V. Typical 3.305 V (Fig. 7, p.13) |
| Can source | 100 mA required; on USB about 150 to 180 mA continuous, 0.4 to 0.55 A before the input collapses; on the cell 0.8 A | USB: R20's 63 mW is reached at 0.169 A input, which is 0.64 to 0.74 W in and 0.155 to 0.18 A out (η 0.8); the path passes 1.7 to 2.3 W at most, × 0.8/3.3 V. Cell: "up to 800 mA at 3.3 V in boost mode" (TPS63001 p.1) |
| Into a short | about 0.4 A, any length of time | U7 holds its current limit at 0.4 A while the output is below 1.2 V (TPS63001 p.9); input current about 20 mA |
| Source impedance | load regulation ≤ 0.5 %, plus ≤ 0.1 Ω of links after the sense point | FB is taken at the converter output, before FB3 and R21 (pins.csv: U7.10 on V3V3_PRE) |
| Capacitance | 20 µF nominal, 14 to 19 µF effective; 30 µF if C33 is fitted | C30 + C32, 10 µF ±20 % 50 V X5R 1206, 10 % loss at 3.3 V assumed (no curve in the pack). C33: the BOM fits it, the sheet says DNP (TV-06) |
| Ripple | 0.7 to 4.6 mV p-p at 1.25 to 1.5 MHz, spikes extra; not guaranteed | Buck, 5.2 V in: ΔIL = 1.9 × 0.635/(1.25 MHz × 1.76 µH) = 0.55 A; 0.55/(8 × 1.25 MHz × 14.4 µF) + 0.55 A × 1.5 mΩ = 4.6 mV. Boost, 2.91 V in: 0.1 A × 0.118/(1.25 MHz × 14.4 µF) = 0.7 mV. Datasheet scope pictures at 500 mA: 5 to 8 mV p-p (Fig. 9 p.13, Fig. 11 p.14) |
| Steps | roughly ±50 to ±100 mV for under 1 ms when USB is plugged or pulled with the head on | **assumed**, scaled from Fig. 16 (p.14): 0.6 V input step → −30/+15 mV; here the input steps by up to 1.5 to 2 V |
| May drop out | when USB is pulled with the head on, cell near 3.0 V, load near 100 mA | C29 holds the converter input for 53 to 70 µs; U6 takes about 65 µs typ to conduct (TV-03) |
| Start | once V3V3_IN ≥ 1.9 V (TPS63001 p.5); roughly 0.2 to 1 ms | Soft start with the current limit ramping from 0.4 A (p.9); time **assumed** from Fig. 18 and 19 (p.15: 100 to 300 µs with 20 µF) |
| Driven from outside while off | about 3.3 µA; any more: `?` | feedback divider 1 MΩ (TPS63001 p.5); the path from VOUT back to VIN is not documented |
| Survives | −0.3 to 7 V | TPS63001 p.4 |

### PWR_ON (control in)

| Quantity | Value | How |
|---|---|---|
| Thresholds | low ≤ 0.6 V, high ≥ 1.2 V, hysteresis 50 mV typ | MAX40200 p.3 |
| Current | into the pin 0.5 µA typ, 2.5 µA max when high; out of the pin 0.1 µA typ, 1 µA max when low | MAX40200 p.3 |
| Survives | −0.3 to 6 V; 10 mA into the pin | MAX40200 p.2 |
| Timing | on about 65 µs typ, off about 1.6 ms typ, then the converter's start-up or run-down | MAX40200 p.3 |
| Pull resistors here | none; the pin has an "active pullup" | pins.csv (only U6 pin 3 on the net); MAX40200 p.8 |
| Driver must | hold ≤ 0.6 V while taking 1 µA, or ≥ 1.2 V while giving 2.5 µA: from less than (3.0 − 1.2)/2.5 µA = 720 kΩ at a 3.0 V cell | calculation |

### VBAT (power in, from the cell's sheet)

| Quantity | Value | How |
|---|---|---|
| Works with | 2.0 to 5.5 V | U6 1.5 to 5.5 V (MAX40200 p.2); U7 starts at 1.9 V (TPS63001 p.5) plus up to 90 mV in U6 |
| Survives | −0.3 to 6 V | MAX40200 p.2; C28 is rated 10 V. No reverse protection on this sheet |
| Draws, head off | 0.8 µA typ, 3.5 µA max | U6 supply current with EN low 0.7 / 2.5 µA (p.2) + EN low-level current 0.1 / 1 µA (p.3). U6's leakage into a loaded output while disabled is not given: `?` |
| Draws, head on, cell only | 58 mA typ, 151 mA max | 0.165 W/(0.8 × 3.57 V) at 3.6 V and 50 mA load; 0.33 W/(0.75 × 2.91 V) at 3.0 V and 100 mA load. Efficiency **assumed** 0.75 to 0.90: the datasheet's curves (Fig. 5, p.13) are for power-save mode, which this sheet turns off. No-load current at fixed frequency: `?` |
| Draws, start-up | C29 (10 µF) through U6, then up to 2.0 A for under 1 ms | U7 switch current limit 1.6 to 2.0 A (TPS63001 p.5), soft start (p.9) |
| Draws, +3V3 overloaded | up to 2.0 A until U6 shuts down at 154 °C | TPS63001 p.5; MAX40200 p.2 (1.0 A continuous), p.3 |
| Head on, USB higher | about 0: −1.5 to +1.5 µA | MAX40200 p.2, reverse operation |
| Pushed INTO VBAT | steady ≤ 1.5 µA with a cell, ≤ 5.5 µA onto the net with no cell; up to 0.72 A for 0.1 to 1.6 ms when USB is plugged in while the head is on | MAX40200 p.2 (VDD leakage with VDD = 0 V, VOUT = 5.5 V: −5.5 to +2.5 µA); (5.25 − 0.48 − 3.0)/(2.2 + 0.27) Ω; turn-off about the disable time, 1.6 ms typ (p.3, p.9) |
| Capacitance | 1 µF (C28), about 0.55 µF at 4.2 V; plus 10 µF (C29) through U6 while on | parts.csv; bias loss 35 % and −10 % tolerance **assumed** |
| Ripple put on VBAT | about 10 mA p-p at 1.25 to 1.5 MHz | C29's ripple, about 3 mV, across U6's 0.17 to 0.3 Ω |

### GND

Return for all of the above: up to 151 mA (cell) or 115 mA (USB) DC. The converter's switching currents (up to 0.55 A p-p in L3) close locally through C29, U7, L3, C30 and C32; how well is a layout matter, outside this review.

## Assumptions about the neighbours

- **Whoever drives PWR_ON** always drives it, low or high as in the table above, and holds it low from the moment a cell is fitted. This sheet has no pull-down, and U6's enable pin is not a defined off when open.
- **Whoever supplies VBAT** keeps it at or above −0.3 V, also with the cell fitted the wrong way round. This sheet has no reverse protection.
- **VBAT with no cell:** U6 can put up to 5.5 µA onto the net while USB is plugged in. If nothing loads the net it floats up; the sheets on VBAT must be content with that.
- **Whoever supplies VBUS** keeps it at or below 6.0 V and clamps ESD on it. This sheet adds no clamp and no capacitor directly on VBUS.
- **An undriven VBUS** gets 0.14 to 2.4 mA from this sheet while the head is on from the cell (as the sheet stands). If anything reads VBUS as "USB present", or a host objects to a live VBUS pin, that matters.
- **The load on +3V3** is 0 to 100 mA with about 80 µF behind a ferrite, and nothing else drives the rail. The bus link (R21) is fitted.
- **USB source** can give 115 mA steady plus the plug-in charge (48 µC into C29, then the start-up of the converter into the +3V3 capacitance).

## Against the requirements

| Requirement | What this sheet achieves | Margin |
|---|---|---|
| V33-01: +3V3 3.20 to 3.40 V, 0 to 100 mA, cell 3.0 to 4.2 V or VBUS 4.4 to 5.25 V, 0 to 50 °C | 3.224 to 3.366 V at the port, with the set-point tolerance assumed | 24 mV low, 34 mV high; not guaranteed by the datasheet (TV-04). Brief excursions at USB plug and pull (TV-03) |
| V33-02: ripple ≤ 10 mV p-p, 20 MHz | 0.7 to 4.6 mV p-p calculated, 5 to 8 mV in the datasheet's pictures at five times the load | about ×2, not guaranteed (TV-04) |
| V33-03: no current VBUS → cell, none cell → VBUS, every state | VBUS → cell: ≤ 1.5 µA steady, ≤ 0.72 A for about 1 ms at plug-in with the head on (TV-07). Cell → VBUS: 0.14 to 2.4 mA while the head is on and VBUS is not driven (TV-01); none with the head off | not met for cell → VBUS as the sheet stands |
| V33-04: survives a short on +3V3, cell or USB, any length of time | 0.4 A fold-back, about 20 mA from the input | met. A sustained overload that is not a short is not covered on USB (TV-02) |
| R-11 share: drain with the head off | 0.8 µA typ, 3.5 µA max | of 50 µA for the board |
| State table | Off: +3V3 off. On, cell only: 3.3 V down to the cut-off. USB: 3.3 V with or without a cell. USB and on: the higher source feeds | as required |

## Unknowns

| Cell | Why it is `?` or assumed |
|---|---|
| +3V3, works_min and works_max | The TPS63001 datasheet gives no output tolerance for the fixed 3.3 V version; ±1 % is taken from the adjustable version's feedback voltage |
| +3V3, when_unpowered | Current from a driven output back into an unpowered input is not documented (TPS63001) |
| VBAT, current (head on) | No efficiency data for fixed-frequency mode; 0.75 to 0.90 assumed. No-load input current at fixed frequency not given |
| VBAT, current (head off) | U6's leakage from VDD into a loaded output while disabled is not given (MAX40200) |
| PWR_ON, when_unpowered | What U6's enable pin does with VDD at 0 V is not documented |
| +3V3 and VBUS, start-up time | Taken from the datasheet's start-up pictures with 20 µF; here about 100 µF, and on USB the source is 2.2 Ω |
| Capacitance values under bias (C28, C29, C30, C32) | No DC-bias curves in the pack (generic capacitors); losses of 35 % (1 µF 10 V 0402 at 4.2 V) and 10 % (10 µF 50 V 1206 at 3.3 to 5 V) assumed |

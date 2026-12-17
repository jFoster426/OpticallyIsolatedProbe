# 3V3 - internal review (ProbePower, review 2026-12-16_a72bcf4)

Reviewed: 2026-12-17 | Sheet as of commit 6701191 (3V3.SchDoc unchanged since a72bcf4); after fixes: no fixes
Inputs used: input pack (pictures, parts, pins, nets, ports), datasheets MAX40200 (cell ideal diode U6), TPS63001 (3.3 V buck-boost converter U7), PMEG2010AEB (USB blocking diode D7), NR4018T2R2M (converter inductor L3), ERJ-2GE (0 Ω links FB3, R21); requirements sections Board, Interfaces, States and safety, 3V3 (V33-01 to V33-04), Accepted compromises; watch-list rows for this sheet: 0 (the list is empty).
Also read, only to name the parts a fix would use: the component library table (ComponentLibrary/Components.csv) and the Nexperia PMEG6002EB datasheet (the library's 60 V 200 mA SOD-523 Schottky, proposed in TV-01), fetched into scratch.
Read from the sheet file itself (3V3.SchDoc): the part parameters and the text records, to see how "DNP" is marked. From ProbePower.PrjPcb only the variant lines ("No Variations").
Not used: other sheets, findings.md, black boxes of other sheets, the Gate A notes, mechanical-checks.md, DESIGN.md, the "Open questions" section of the requirements. Notes about this design from memory or earlier conversations: none appeared in my context.

Datasheets without a text layer for the needed table or graph were read from page pictures rendered into scratch: NR4018 p.10 (rated currents), TPS63001 p.5, p.13 to p.15 (figures), PMEG2010AEB p.3 (Fig. 2).

## Job

The sheet makes the logic rail +3V3. It has two sources that are joined on the net V3V3_IN:

- the cell (VBAT), through the cell ideal diode (U6), which conducts only while PWR_ON is high;
- USB (VBUS), through the USB input resistor (R20) and the USB blocking diode (D7), whenever VBUS is present.

The 3.3 V buck-boost converter (U7) turns whatever is on V3V3_IN (2.9 V to 5.2 V) into 3.3 V. Its enable pin is tied to its own input, so +3V3 is on whenever V3V3_IN is above about 1.9 V. The two diodes are meant to keep VBUS and the cell apart.

This matches the job in the requirements ("make +3V3 from the cell while PWR_ON is high, or from VBUS whenever USB is plugged in, without ever connecting VBUS to the cell").

Requirements that apply: V33-01 (from R-07, R-08), V33-02 (R-09), V33-03 (Interfaces: VBUS never reaches the cell), V33-04 (R-15), and from the board section R-01 (cell 3.0 to 4.2 V), R-11 (drain while off, this sheet's share), R-13 (0 to 50 °C), R-18, the state table.

## Signal path

1. **Cell input.** VBAT → cell-side capacitor (C28, 1 µF) → cell ideal diode (U6, MAX40200, pin 1 VDD to pin 5 OUT) → V3V3_IN. PWR_ON drives U6's enable (pin 3). No pull resistor on PWR_ON on this sheet.
2. **USB input.** VBUS → USB input resistor (R20, 2.2 Ω 0402) → VBUS_R → USB blocking diode (D7, PMEG2010AEB Schottky) → V3V3_IN.
3. **Converter input.** V3V3_IN: converter input capacitor (C29, 10 µF), converter input test point (TP9), U7 pins VIN, EN and PS/SYNC. Control-supply filter (R22 100 Ω, C31 100 nF) feeds U7 pin VINA.
4. **Converter.** 3.3 V buck-boost converter (U7, TPS63001, fixed 3.3 V) with the converter inductor (L3, 2.2 µH) between L1 and L2. PS/SYNC is high, so it runs at fixed frequency (power-save off).
5. **Output.** V3V3_PRE: converter output capacitors (C30, C32, 10 µF each), FB sensed here. → output filter link (FB3, 0 Ω) → +3V3_FILT: output filter capacitor (C33, 10 µF, marked "DNP" by a text), +3V3 test point (TP10) → bus link (R21, 0 Ω) → port +3V3.

## Pin table

| Part | Pin | Name | Net | Datasheet requires | OK | Ref |
|---|---|---|---|---|---|---|
| cell ideal diode (U6) | 1 | VDD | VBAT | supply and anode, 1.5 to 5.5 V; at least 0.33 µF to ground | ✓ 3.0 to 4.2 V; C28 1 µF | MAX40200 p.2, p.9 |
| cell ideal diode (U6) | 2 | GND | GND | ground and substrate | ✓ | p.8 |
| cell ideal diode (U6) | 3 | EN | PWR_ON | high ≥ 1.2 V enables, low ≤ 0.6 V disables; −0.3 to 6 V; "active pullup", so not to be left open | ✓ if PWR_ON is always driven (black box) | p.3, p.2, p.8 |
| cell ideal diode (U6) | 4 | N.C. | open, no-ERC marker | internally not connected | ✓ | p.8 |
| cell ideal diode (U6) | 5 | OUT | V3V3_IN | cathode; 0.3 to 100 µF, at least 0.33 µF; −0.3 to 6 V | ✓ C29 10 µF; ≤ 5.2 V | p.3, p.9, p.2 |
| 3.3 V buck-boost converter (U7) | 1 | VOUT | V3V3_PRE | output; 15 µF nominal close to VOUT and PGND, no upper limit | ✓ C30 + C32 = 20 µF | TPS63001 p.12 |
| 3.3 V buck-boost converter (U7) | 2 | L2 | NetL3_2 | inductor | ✓ L3 2.2 µH | p.3, p.1 |
| 3.3 V buck-boost converter (U7) | 3 | PGND | GND | power ground | ✓ | p.3 |
| 3.3 V buck-boost converter (U7) | 4 | L1 | NetL3_1 | inductor | ✓ | p.3 |
| 3.3 V buck-boost converter (U7) | 5 | VIN | V3V3_IN | 1.8 to 5.5 V, start-up from 1.9 V; at least 4.7 µF close to the pin | ✓ 2.91 to 5.2 V; C29 10 µF | p.4, p.5, p.12 |
| 3.3 V buck-boost converter (U7) | 6 | EN | V3V3_IN | 1 = enabled; VIH 1.2 V | ✓ runs whenever its input is up, as intended | p.3, p.5 |
| 3.3 V buck-boost converter (U7) | 7 | PS/SYNC | V3V3_IN | 1 = power-save off (fixed frequency) | ✓ needed for the ripple limit (see Dynamics) | p.3, p.9 |
| 3.3 V buck-boost converter (U7) | 8 | VINA | U7_VINA | control supply through 100 Ω and 0.1 µF | ✓ R22 100 Ω, C31 100 nF | p.1, p.10 |
| 3.3 V buck-boost converter (U7) | 9 | GND | GND | control ground | ✓ | p.3 |
| 3.3 V buck-boost converter (U7) | 10 | FB | V3V3_PRE | "must be connected to VOUT on fixed output voltage versions" | ✓ sensed at V3V3_PRE, so the drop in FB3 and R21 is not regulated out | p.3, p.11 |
| 3.3 V buck-boost converter (U7) | 11 | PAD | GND | exposed pad is connected to PGND | ✓ | p.3 |
| USB blocking diode (D7) | 2 | A | VBUS_R | anode towards the USB side | ✓ | PMEG2010AEB p.1 |
| USB blocking diode (D7) | 1 | K | V3V3_IN | cathode towards the converter | ✓ direction; ✗ leakage, TV-01 | p.1, p.3 |

Symbol against the part: U6 is the "AUK" 5-pin SOT23 (MAX40200 p.13) and its pin numbers match p.8. U7 is the DRC 10-pin VSON and its pin numbers match TPS63001 p.3. D7 pin 1 = cathode, pin 2 = anode as PMEG2010AEB p.1. The placed D7 carries the part number PMEG2010AEBF while its library row now reads "PMEG2010AEB,115" (same type number PMEG2010AEB, p.2; a packing code).

## Values worked out again

| Quantity | Formula and numbers | Result | Worst case (tolerance, 0–50 °C) | Requirement | OK |
|---|---|---|---|---|---|
| V3V3_IN on the cell | VBAT − VF(U6). VF (SOT) 32 mV typ, 65 mV max at 100 mA; 46 mV typ, 90 mV max at 200 mA (MAX40200 p.2) | 3.57 V at a 3.6 V cell | 2.91 V (3.0 V cell, 90 mV) to 4.18 V | U7 runs from 1.8 V, starts from 1.9 V, up to 5.5 V (TPS63001 p.4, p.5) | ✓ |
| V3V3_IN on USB | VBUS − I·R20 − VF(D7), with I·V3V3_IN = Pout/η. VF(D7) 0.23 V typ, 0.29 V max at 100 mA (PMEG2010AEB p.3) | VBUS 5.0 V, 100 mA load, η 0.8: I = 92 mA, 5.0 − 0.20 − 0.23 = 4.57 V | Low: VBUS 4.4 V, R20 2.31 Ω, VF 0.29 V, η 0.75: 2.31·I² − 4.11·I + 0.44 = 0 → I = 0.1145 A → 3.85 V. High: VBUS 5.25 V, no load: about 5.2 V | same as above | ✓ |
| Current from the cell, head on | Pout/(η·V3V3_IN). η assumed 0.75 to 0.90: Fig. 5 (TPS63001 p.13) shows 85 to 91 % at 100 mA, but with power-save on; this sheet runs fixed frequency, for which the datasheet has no curve | 0.165 W/(0.8 × 3.57 V) = 58 mA at a 3.6 V cell and 50 mA load | 0.33 W/(0.75 × 2.91 V) = 151 mA at a 3.0 V cell and 100 mA load | none on this sheet (goes into R-10) | ✓ |
| +3V3 at the port | Set point 3.3 V ±1 % (taken from the adjustable version's feedback voltage 495 to 505 mV with PS/SYNC = VIN, over temperature; the fixed version has no tolerance row), line regulation 0.5 % max, load regulation 0.5 % max (TPS63001 p.5); minus I·(FB3 + R21), each ≤ 50 mΩ (ERJ p.3) | 3.30 V (Fig. 7 p.13 shows 3.305 V flat from 1 mA to 1 A) | 3.3 × 0.98 − 0.1 A × 0.1 Ω = 3.224 V to 3.3 × 1.02 = 3.366 V | V33-01: 3.20 to 3.40 V | ✓ by 24 mV at the low end, on an assumed tolerance: TV-04 |
| Ripple on +3V3, buck mode (input above 3.3 V) | ΔIL = (VIN − VOUT)·(VOUT/VIN)/(f·L); ΔV = ΔIL/(8·f·C) + ΔIL·ESR. f ≥ 1.25 MHz (p.5), L ≥ 1.76 µH (−20 %), C ≥ 2 × 10 µF × 0.8 × 0.9 = 14.4 µF (tolerance, and an assumed 10 % loss at 3.3 V bias for a 50 V part), ESR about 1.5 mΩ for the pair (assumed) | Cell 4.2 V: ΔIL = 0.9 × 0.786/2.2 = 0.32 A; ΔV = 0.32/144 + 0.5 mV = 2.7 mV p-p | USB 5.2 V: ΔIL = 1.9 × 0.635/2.2 = 0.55 A; ΔV = 3.8 + 0.8 = 4.6 mV p-p | V33-02: ≤ 10 mV p-p | ✓ by calculation, spikes not included: TV-04 |
| Ripple on +3V3, boost mode (input below 3.3 V) | ΔV = Iout·D/(f·C), D = 1 − VIN/VOUT | 2.91 V in, 100 mA: D = 0.118; 0.1 × 0.118/(1.25 MHz × 14.4 µF) = 0.7 mV p-p, plus spikes from the chopped output current | same | V33-02 | ✓ by calculation: TV-04 |
| USB input resistor (R20) dissipation, normal | I²·R | 0.092² × 2.2 = 19 mW | 0.1145² × 2.31 = 30 mW | 63 mW rating | ✓ 48 % |
| Power the USB path can pass | (VBUS − VF)²/(4·R20), VF about 0.5 V near 1 A (PMEG2010AEB p.3) | (5.0 − 0.5)²/8.8 = 2.3 W | (4.4 − 0.5)²/8.8 = 1.7 W | needs ≤ 0.33 W/0.75 = 0.44 W | ✓ ×3.9; in a +3V3 overload this becomes heat in R20: TV-02 |
| Cell drain with the head off | U6 supply current with EN low 0.7 µA typ, 2.5 µA max (MAX40200 p.2) + EN low-level current 0.1 µA typ, 1 µA max, out of the pin into whatever holds PWR_ON low (p.3). V3V3_IN is then at 0 V, so U7 and D7 take nothing | 0.8 µA | 3.5 µA. Not included: U6's leakage from VDD into a loaded OUT while disabled, which the datasheet does not give | this sheet's share of R-11 (50 µA for the board) | ✓ |
| Leakage cell → VBUS, head on, USB not driven | D7 reverse current at the cell voltage (PMEG2010AEB p.3 table and Fig. 2) | about 0.14 mA at 25 °C | about 0.7 mA typ at 50 °C, about 2.4 mA with the table's max/typ ratio | V33-03: none | ✗ TV-01 |
| Leakage VBUS → cell, USB plugged | U6 reverse: current at VDD −1.5 to +1.5 µA at 0.1 V reverse (MAX40200 p.2); with VDD at 0 V and OUT at 5.5 V: −5.5 to +2.5 µA | 0.07 µA typ | 1.5 µA with a cell, 5.5 µA into the VBAT net without one | V33-03: none | note, TV-07 |
| Hold-up of V3V3_IN when USB is pulled, head on | C29 alone feeds U7 until U6 conducts. Time for V3V3_IN to fall from the cell voltage V0 to U7's lockout (1.8 V max, TPS63001 p.5) at constant power P: t = C·(V0² − 1.8²)/(2·P) | 3.0 V cell, 100 mA load, P = 0.39 W, C = 9.5 µF: 9.5 µF × 5.76/0.78 = 70 µs | 53 µs with C = 7.2 µF (−20 %, −10 % bias) | U6 forward turn-on about 65 µs typ, no maximum (MAX40200 p.3, p.9) | ✗ no margin: TV-03 |
| Inductor (L3) peak current | Boost (TPS63001 p.12 eq. 4): Iout/(η(1−D)) + VIN·D/(2·f·L). Buck: Iout + ΔIL/2 | Boost, 2.91 V in: 0.1/(0.85 × 0.882) + 2.91 × 0.118/(2 × 2.2) = 0.21 A. Buck, 5.2 V in: 0.1 + 0.275 = 0.38 A | at U7's current limit: 2.0 A max (p.5) | saturation 2.7 A, temperature-rise current 1.44 A (NR4018 p.10) | ✓ |
| Control-supply filter (R22, C31) | 100 Ω, 100 nF: corner 1/(2π·R·C); drop = 50 µA × 100 Ω (VINA current 50 µA max, p.5) | 15.9 kHz; 5 mV | same | datasheet values 100 Ω and 0.1 µF (p.10) | ✓ |
| Capacitors at U6 | VDD: C28 1 µF 10 V X7R 0402, about 0.55 µF at 4.2 V bias (assumed 35 % loss, −10 %). OUT: C29 10 µF. CIN ≈ COUT/10 is recommended for a 10 µF output (p.9) | 1 µF and 10 µF | 0.55 µF and 7.2 µF | each ≥ 0.33 µF, OUT ≤ 100 µF (MAX40200 p.3, p.9) | ✓ |
| Current into a short on +3V3 | U7 folds its average current limit back while the output is below 1.2 V: "At 0 V at the output ... will not exceed about 400 mA" (TPS63001 p.9) | 0.4 A in FB3, R21 and the short; input current about 20 mA (0.4² × (0.1 + 0.1 + 0.07 + 0.15) Ω ≈ 70 mW plus switching loss) | same | V33-04 | ✓ for a short, cell or USB |

## Ratings and states

| Part | State (normal, power-up, unpowered + input driven, overload...) | Sees | Limit (page) | OK |
|---|---|---|---|---|
| cell ideal diode (U6) | head on, cell only | 4.2 V at VDD, up to 151 mA, 14 mW | 5.5 V operating, 1.0 A continuous (SOT), 312 mW (MAX40200 p.2) | ✓ |
| cell ideal diode (U6) | USB plugged, head on or off | up to 5.2 V at OUT (5.45 V if the USB source is at 5.5 V), above VDD by up to 2.2 V | 6 V on any pin; blocks 6 V in either direction when disabled (p.1, p.2) | ✓ 0.5 V margin |
| cell ideal diode (U6) | USB plugged in while the head is on from a low cell | reverse current up to (5.25 − 0.48 − 3.0)/(2.2 + 0.27) = 0.72 A for its turn-off time, about 0.1 to 1.6 ms | 1.0 A continuous | ✓; see TV-07 |
| cell ideal diode (U6) | no cell, USB plugged | VDD at 0 V, OUT at up to 5.2 V | blocks; up to 5.5 µA appears at VDD (p.2) | ✓; stated in the black box |
| cell ideal diode (U6) | +3V3 overloaded (not shorted) on a low cell: U7 at its current limit in boost mode | up to 2.0 A (TPS63001 p.5) | 1.0 A continuous; thermal shutdown at 154 °C (p.3) | over the rating until it shuts itself off; not a state the requirements name (V33-04 names a short) |
| cell ideal diode (U6) | cell fitted the wrong way round (R-14) | whatever the VBAT net does | −0.3 V minimum on VDD (p.2) | this sheet has no protection of its own: assumption in the black box |
| 3.3 V buck-boost converter (U7) | normal, both sources | 2.91 to 5.2 V in, 100 mA out, about 0.06 to 0.11 W lost, 5 K rise at 48.7 °C/W | 5.5 V recommended, 7 V absolute, 125 °C junction (TPS63001 p.4, p.16) | ✓ |
| 3.3 V buck-boost converter (U7) | +3V3 shorted, any length of time | 0.4 A average inductor current | folds back by itself (p.9) | ✓ |
| 3.3 V buck-boost converter (U7) | +3V3 held up from outside while this sheet has no input | 3.3 V on VOUT and FB with VIN at 0 V | 7 V absolute (p.4); FB divider about 1 MΩ (p.5); current back to VIN not documented | ✓ ratings; `?` for the current |
| USB blocking diode (D7) | USB powering, 100 mA load | 0.115 A, 0.29 V, 33 mW | 1 A at solder point ≤ 55 °C (PMEG2010AEB p.2) | ✓ |
| USB blocking diode (D7) | plug-in, C29 empty | peak (5.25 − 0.6)/2.2 = 2.1 A, time constant 2.2 Ω × 9.5 µF = 21 µs | IFRM 3.5 A, IFSM 6 A (p.2) | ✓ |
| USB blocking diode (D7) | head on from the cell, USB not driven | 3.0 to 4.2 V reverse | 20 V (p.2); leakage 0.14 to 2.4 mA | ✓ voltage; ✗ leakage, TV-01 |
| USB input resistor (R20) | normal | 30 mW | 63 mW | ✓ |
| USB input resistor (R20) | plug-in, C29 empty | 2.1² × 2.2 = 9.8 W peak, 21 µs, energy ½ × 9.5 µF × 4.95² = 116 µJ | pulse rating of the CRGCQ0402 not in the pack | `?` TV-02 |
| USB input resistor (R20) | +3V3 overloaded while on USB | 2.3 W at the maximum-power point (1.02 A), 3.4 W if V3V3_IN sits at U7's lockout (1.25 A) | 63 mW | ✗ TV-02 |
| converter inductor (L3) | normal | 0.38 A peak, 0.15 A average | 2.7 A saturation, 1.44 A for 40 K rise (NR4018 p.10) | ✓ |
| converter inductor (L3) | U7 at its current limit | 2.0 A | below saturation; above the 1.44 A heating current only while an overload lasts | ✓ |
| 0 Ω links (FB3, R21) | normal; short; overload | 0.1 A; 0.4 A; up to 1.2 A (U7's output capability, TPS63001 p.1) | 1 A rated, 2 A for 5 s (ERJ p.3) | ✓; over the rated current only in a sustained overload |
| capacitors (C28; C29, C30, C32, C33; C31) | every state | ≤ 4.2 V; ≤ 5.2 V; ≤ 5.2 V | 10 V; 50 V; 50 V | ✓ |
| control-supply resistor (R22) | every state | 50 µA | 63 mW | ✓ |

States from the requirements table:

| State | What the sheet does | OK |
|---|---|---|
| Off, cell fitted, no USB | PWR_ON low: U6 disabled, V3V3_IN at 0 V, U7 below lockout, +3V3 off. Cell drain 0.8 µA typ, 3.5 µA max | ✓ |
| On, cell only | U6 conducts, +3V3 = 3.3 V down to the cut-off (V3V3_IN 2.91 V, U7 boosts). D7 leaks from the cell into VBUS | ✓ for +3V3; ✗ V33-03, TV-01 |
| USB plugged, head off or no cell | VBUS through R20 and D7, +3V3 = 3.3 V. U6 disabled, blocks; µA into the cell or the VBAT net | ✓ |
| USB plugged, head on | The higher of (VBAT − 0.03 to 0.09 V) and (VBUS − 0.2 V − 0.23 V) feeds U7. At VBUS 5.0 V that is USB for any cell; at VBUS 4.4 V a cell above 3.9 V feeds +3V3 | ✓ as the state table says |
| Power-up on the cell | PWR_ON high → U6 on in about 65 µs → C29 charges → U7 starts above 1.9 V with its current limit ramping from 0.4 A (TPS63001 p.9) | ✓ |
| Power-up on USB | V3V3_IN rises with 21 µs, U7 starts by itself. The USB path passes at most 1.7 to 2.3 W while U7 charges the output capacitance (about 100 µF with ProbeControl's) at up to its current limit; V3V3_IN may dip towards the lockout for some hundred microseconds. Cannot be settled from the datasheet | check on the bench (Dynamics) |
| Power-down | PWR_ON low, no USB: U6 off in about 1.6 ms, U7 runs C29 down to its lockout (1.5 to 1.8 V) and stops; +3V3 is then disconnected from the input (p.8) and decays into the load | ✓ |

## Dynamics

**Converter loop.** U7 is internally compensated for 2.2 µH and about 15 µF (TPS63001 p.10, p.12). L3 is 2.2 µH ±20 %, the output has 20 µF (30 µF with C33) and "no upper limit". The source impedance is small against the converter's negative input resistance in normal use: on USB 2.2 Ω against V²/P = 3.85²/0.44 = 34 Ω; on the cell about 0.3 Ω. In a +3V3 overload on USB the two meet (2.3 W: 2.3²/2.3 = 2.3 Ω) and V3V3_IN collapses to the lockout, which is the mechanism behind TV-02.

**Fixed frequency.** PS/SYNC is high, so power-save is off. That is needed: in power-save the datasheet shows roughly 30 to 60 mV p-p (Fig. 12, Fig. 13, p.14, 100 mV per division), far above V33-02. The price is efficiency at light load; the datasheet's efficiency curves (Fig. 3, Fig. 5) are all with power-save on, so the input current of this sheet at light load is not known from it (black box, Unknowns).

**Ripple.** Calculated above: 0.7 to 4.6 mV p-p at the switching frequency (1.25 to 1.5 MHz), switching spikes not included. The datasheet's scope pictures, at 500 mA with 2 × 10 µF 6.3 V 0603: about 5 to 8 mV p-p in buck mode (Fig. 9, p.13, 4.2 V in), about 30 mV p-p in boost mode (Fig. 10, 2.4 V in), about 8 mV p-p with the input equal to the output (Fig. 11, p.14). Scaled to this sheet (100 mA, input never below 2.9 V, more capacitance) boost mode comes to a few millivolts. So V33-02 is met by estimate with a margin of about two, without a guaranteed figure, and without data for the region where the input crosses 3.3 V, which every discharge passes: TV-04.

**Line steps.** Fig. 16 (p.14): a 0.6 V input step gives about −30 and +15 mV at the output (300 mA, 20 µF). Plugging or pulling USB with the head on steps V3V3_IN by up to 1.5 to 2 V within tens of microseconds, so +3V3 may move by roughly ±50 to ±100 mV for under a millisecond (scaled, not guaranteed). V33-01 is a static limit; the black box states the transient.

**Hand-over when USB is pulled.** See the hold-up row and TV-03.

**Load steps.** Fig. 14 and 15 (p.14): a 400 mA step gives about ±100 mV with 20 µF. A 50 mA step from ProbeControl with about 100 µF on the rail scales to a few millivolts.

**Start-up on USB.** See the states table. The claim that can be checked: the USB path passes at most (VBUS − 0.5)²/(4 × 2.2 Ω) = 1.7 to 2.3 W; U7's limit during start-up allows up to 1.8 A × 1.2 to 3.3 V = 2.2 to 5.9 W into the output capacitance (TPS63001 p.5, p.9). C29 holds only ½ × 9.5 µF × 4.5² = 0.1 mJ against the ½ × 100 µF × 3.3² = 0.54 mJ the output needs. Whether U7 really asks for its full limit is not specified, so this is a bench item, not a finding: scope V3V3_IN (TP9) and +3V3 (TP10) at plug-in with ProbeControl attached.

## Notes and names checked

| Text on the sheet | What the parts give | OK |
|---|---|---|
| Net name +3V3; U7 value TPS63001DRCR | TPS63001 is the fixed 3.3 V version (p.1, p.13 Fig. 7) | ✓ |
| "U7 steps down above a 3.3 V input and steps up below it, so +3V3 holds 3.3 V down to the cutoff." | Buck above, boost below the output voltage (p.9); runs from 1.8 V; at the 3.0 V cut-off V3V3_IN is 2.91 V | ✓ |
| "USB plugged in: V3V3_IN sits near 4.5 V, above the cell, so U6 blocks and USB runs the MCU." | 4.57 V at VBUS 5.0 V and 100 mA. At VBUS 4.4 V it is 3.85 V, and a cell above about 3.9 V then feeds +3V3 while the head is on. The state table allows that ("whichever is higher"), so the note describes the nominal case only | ✓ nominal |
| "Fit R21 only once ProbeControl takes 3.3 V from bus pin 12." | Requirements, Interfaces: +3V3 is on J2 pin 10; pin 12 is CMN.VBAT1; ProbeControl has no 3.3 V converter of its own. R21 is an ordinary fitted part | ✗ TV-05 |
| "FB3 is a 0R link and C33 is not fitted. To filter +3V3 further, fit a 0402 ferrite at FB3 and 10 uF at C33." and the text "DNP" at C33 | FB3 is ERJ-2GE0R00X, 0 Ω ✓. C33 is an ordinary placed 10 µF part with no Omit value; the project has no variants | ✗ TV-06 |
| the same note: "fit a 0402 ferrite at FB3" | U7 senses before FB3, so a ferrite's DC resistance comes off +3V3: it must stay below about 0.2 Ω (TV-04) | caution |
| L3 comment "2.2uH,2.7A,60mR" and description "2.7A ... 60mOhm max" | 2.7 A is the saturation current; the temperature-rise current is 1.44 A, and the rated current is the lower of the two; DC resistance 0.060 Ω ±20 % (NR4018 p.10) | ✗ TV-08 |
| Designator FB3 on a resistor | explained by the note | ✓ |
| U7 and L3 descriptions "footprint shared with ..., check against ..." | footprints are out of scope for this review (requirements, Accepted compromises) | not checked |

## Omit/DNP parts

| Part | Effect of leaving it out | OK |
|---|---|---|
| (none is marked Omit in parts.csv) | | |
| output filter capacitor (C33), "DNP" by text only | Fitted: 30 µF at U7's output, allowed (no upper limit, TPS63001 p.12). Left out: 20 µF, still above the 15 µF recommended. Works either way; the sheet and the BOM disagree | TV-06 |
| bus link (R21), "fit only once ..." by note only | Left out: +3V3 does not reach the bus, ProbeControl has no supply. It has to be fitted | TV-05 |

## Watch-list items

| Item | Result |
|---|---|
| (no rows for this sheet; the watch list is empty) | |

## Test access

TP9 (V3V3_IN) and TP10 (+3V3_FILT, the same node as V3V3_PRE through the 0 Ω link) let both sources, the hand-over and the output be measured. With R21 lifted, +3V3 can be tested without the bus. VBAT, VBUS and PWR_ON have no test point on this sheet.

## Findings

| ID | Stage | Sheet | Part(s) | Type | Sev | Finding | Evidence | Proposed fix | Status | Decision | Commit |
|---|---|---|---|---|---|---|---|---|---|---|---|
| TV-01 | internal | 3V3 | USB blocking diode (D7) | bug | B | With the head on from the cell and VBUS not driven (USB unplugged, or plugged into a host that is off), the USB blocking diode (D7) leaks from the cell into VBUS: about 0.14 mA at 25 °C and about 0.7 mA at 50 °C typical. An unloaded VBUS pin then sits near the cell voltage. V33-03 asks for no current from the cell into VBUS in every state. | PMEG2010AEB p.3 Table 7: IR 0.17 mA typ, 0.6 mA max at VR = 10 V, 25 °C. p.3 Fig. 2 (typical): at VR = 4 V about 0.14 mA at 25 °C and about 6 mA at 85 °C; on the log scale at 50 °C: 0.14 mA × (6/0.14)^(25/60) = 0.67 mA; with the table's max/typ ratio 3.5: about 2.4 mA. Path (pins.csv): VBAT → cell ideal diode (U6, on) → V3V3_IN → D7 pin 1 (K) → pin 2 (A) → VBUS_R → USB input resistor (R20) → VBUS. With the head off U6 is disabled and V3V3_IN is at 0 V, so nothing flows then. | In 3V3.SchDoc replace D7 by PMEG6002EB,115 (library row "DIODE,Schottky,60V,200mA,SOD523", LCSC C426869, 5873 in stock at LCSC on 2026-12-17, same SOD-523 footprint). Leakage 2 µA typ, 10 µA max at 10 V, 25 °C (PMEG6002EB p.3 table); Fig. 2: about 1 µA at 4 V, 25 °C and about 7 µA at 50 °C, which is 100 times lower. Costs: forward drop 0.42 V typ, 0.47 V max at 100 mA instead of 0.23 V, so V3V3_IN on USB is about 0.2 V lower (3.65 V at VBUS 4.4 V, still fine for U7); rating 0.2 A at 25 °C (p.2) against 0.12 A worst-case steady current (57 mW, 23 K rise at 400 K/W); IFSM 2.5 A (8 ms) and IFRM 2 A against a plug-in peak of about (5.25 − 0.95)/2.2 = 2.0 A lasting some 20 µs (VF about 0.95 V at 1 A, p.3 Fig. 1); the diode then becomes the weakest part of the USB path in a +3V3 overload (TV-02). If "none" must mean a guaranteed few microamps, the alternative is a second ideal diode MAX40200AUK+T with a 1 µF capacitor at its input in place of D7 (5.5 µA max, MAX40200 p.2): a new part and placement, to be decided by the user. | open | | |
| TV-02 | internal | 3V3 | USB input resistor (R20) | risk | C | The USB input resistor (R20) is a 63 mW 0402. Normal load uses 30 mW of it, but every USB plug-in puts a 9.8 W, 21 µs pulse in it, plugging in with the head on from a low cell puts up to 1.1 W in it for about a millisecond, and a +3V3 overload (anything from about 0.18 A up to U7's current limit, a dead short excepted) puts 2.3 to 3.4 W in it for as long as it lasts. | Normal: 0.1145 A² × 2.31 Ω = 30 mW. Plug-in, converter input capacitor (C29) empty: (5.25 − 0.6)/2.2 = 2.1 A, 2.1² × 2.2 = 9.8 W, time constant 2.2 Ω × 9.5 µF = 21 µs, energy ½ × 9.5 µF × 4.95² = 116 µJ. Plug-in with the head on, cell at 3.0 V: reverse current through the still-on cell ideal diode (U6) (5.25 − 0.48 − 3.0)/(2.2 + 0.27) = 0.72 A → 1.1 W until U6 turns off (disable time 1.6 ms typ, MAX40200 p.3). Overload: the path's maximum-power point is (VBUS − VF)/(2·R20) = 4.5/4.4 = 1.02 A → 2.3 W; if V3V3_IN falls to U7's lockout (1.7 V): (5.0 − 0.55 − 1.7)/2.2 = 1.25 A → 3.4 W. The rating is reached at √(0.063/2.2) = 0.169 A, which is a +3V3 load of about 0.18 A at VBUS 5.0 V (0.74 W in, η 0.8). A dead short is safe: U7 folds back to 0.4 A and takes about 20 mA from its input (TPS63001 p.9). The pulse rating of the fitted CRGCQ0402J2R2 is not in the pack. | In 3V3.SchDoc replace R20 by a 2.2 Ω 5 % 1206 anti-surge thick-film resistor of 0.5 W or more, for example Panasonic ERJ-P08J2R2V (0.66 W). The library has no 2.2 Ω above 0402, so this needs a new library row (the 1206 footprint RESC3216X06N exists); stock not checked (no distributor keys on this machine). This covers the plug-in pulses and +3V3 loads up to about 0.4 A (0.66 W is reached at 0.55 A through R20). Not covered: a sustained +3V3 overload above that on USB still overheats it; V33-04 only names a short, which is safe as it is. | open | | |
| TV-03 | internal | 3V3 | cell ideal diode (U6), converter input capacitor (C29) | risk | C | When USB is pulled while the head is on, the converter input capacitor (C29) alone feeds U7 until the cell ideal diode (U6) starts to conduct. At a 3.0 V cell and 100 mA load C29 holds U7's input above its lockout for 53 to 70 µs; U6's turn-on is about 65 µs typical with no maximum given. +3V3 can drop out for a moment at USB removal near the end of the cell's charge. | U7 lockout 1.5 V min, 1.7 V typ, 1.8 V max, VINA falling (TPS63001 p.5). U6: enable time 65 µs typ, power-up delay 65 µs typ, no maximum (MAX40200 p.3); "turn-on and turn-off times for enable and disable responses are similar to those of forward and reverse bias conditions" (p.9). Hold-up at constant input power P = 0.33 W/0.85 = 0.39 W: t = C·(V0² − 1.8²)/(2·P) = 9.5 µF × (9 − 3.24)/0.78 = 70 µs; with C = 7.2 µF (10 µF −20 %, −10 % assumed at bias): 53 µs. At 50 mA load (P = 0.2 W) it is 137 µs, at a 3.6 V cell and 100 mA 118 µs, so only the corner low cell and high load is at risk. | In 3V3.SchDoc add a second 10 µF 50 V X5R 1206 (library row "CAP,Cer,10uF,50VDC,X5R,1206", CL31A106MBHNNNE, the part already used for C29) from V3V3_IN to GND next to C29: hold-up becomes 106 to 140 µs, and the dip after 65 µs stops at 2.3 V. It doubles the plug-in pulse in the USB input resistor (R20) to about 230 µJ and the plug-in charge taken from VBUS to about 95 µC, so do TV-02 with it. Confirm on the bench either way: pull USB with the cell at 3.0 to 3.1 V and 100 mA on +3V3, scope TP9 and TP10. | open | | |
| TV-04 | internal | 3V3 | 3.3 V buck-boost converter (U7), output filter link (FB3) | risk | C | The two numbers this sheet must hold on +3V3 rest on data the datasheet does not guarantee. Accuracy: the TPS63001 datasheet has no tolerance row for the fixed 3.3 V version; with the ±1 % of the adjustable version the worst case at the port is 3.224 to 3.366 V, inside V33-01 by only 24 mV at the low end. Ripple: 0.7 to 4.6 mV p-p by calculation and 5 to 8 mV p-p in the datasheet's scope pictures at 500 mA, against 10 mV, with nothing for the region where the input crosses 3.3 V. | TPS63001 p.5: "VFB TPS63000 feedback voltage, PS/SYNC = VIN: 495, 500, 505 mV"; line regulation 0.5 %, load regulation 0.5 % (max column); no output-voltage row for TPS63001. 3.3 × (1 − 0.01 − 0.005 − 0.005) = 3.234 V; drop in output filter link (FB3) and bus link (R21), each ≤ 50 mΩ (ERJ p.3): 0.1 A × 0.1 Ω = 10 mV → 3.224 V; high end 3.3 × 1.02 = 3.366 V. Ripple: buck at 5.2 V in: ΔIL = 1.9 × 0.635/(1.25 MHz × 1.76 µH) = 0.55 A, ΔV = 0.55/(8 × 1.25 MHz × 14.4 µF) + 0.8 mV = 4.6 mV; boost at 2.91 V in: 0.1 × 0.118/(1.25 MHz × 14.4 µF) = 0.7 mV. Scope pictures: Fig. 9 and 10 (p.13), Fig. 11 (p.14), 10 mV per division. | No change to the sheet. At bring-up measure +3V3 at TP10 with the cell path at 3.0 V, 3.3 V, 3.5 V and 4.2 V and with USB at 4.4 V and 5.25 V, each at 0 and 100 mA: the DC value must stay within 3.21 to 3.39 V and the ripple below 10 mV p-p in 20 MHz. If the ripple is too high, use the sheet's own provision (ferrite at FB3, C33 fitted), with a ferrite of at most 0.2 Ω DC resistance, because U7 senses before FB3: 0.1 A × (0.2 + 0.05) Ω = 25 mV takes all of the 34 mV between 3.234 V and 3.20 V but 9 mV. | open | | |
| TV-05 | internal | 3V3 | bus link (R21) | bug | D | The note "Fit R21 only once ProbeControl takes 3.3 V from bus pin 12." is out of date twice. +3V3 is on bus J2 pin 10 (pin 12 carries CMN.VBAT1), and ProbeControl has no 3.3 V converter of its own, so the bus link (R21) has to be fitted; it is an ordinary fitted part on the sheet. | Requirements, Interfaces, J2 table: "10, +3V3, out: R-07, R-08, R-09. ProbeControl takes it through a ferrite and has no 3.3 V converter of its own" and "12, CMN.VBAT1". 3V3.SchDoc text record at (110, 524); R21 is ERJ-2GE0R00X with no Omit value (parts.csv, omit column empty). | In 3V3.SchDoc change the note to: "R21 links +3V3 to the bus (J2 pin 10). ProbeControl has no 3.3 V supply of its own, so R21 is fitted. Lift it to test this board's 3.3 V alone." Text only. | open | | |
| TV-06 | internal | 3V3 | output filter capacitor (C33) | question | D | The sheet says the output filter capacitor (C33) is not fitted (the text "DNP" beside it and the note), but C33 is an ordinary placed 10 µF part, so the BOM and the assembly will fit it. Electrically both are fine; the sheet and the BOM disagree. Which is intended? | 3V3.SchDoc: C33 has DesignItemId "CAP,Cer,10uF,50VDC,X5R,1206" and part number CL31A106MBHNNNE; "DNP" is a free text record at (1272, 757), not a parameter; parts.csv omit column is empty for C33; ProbePower.PrjPcb: "Variant=[No Variations]". Fitted, U7 has 30 µF at its output, which TPS63001 p.12 allows (no upper limit). | Recommended: keep C33 fitted. In 3V3.SchDoc delete the text "DNP" and change the note to "FB3 is a 0R link; C30, C32 and C33 give 30 uF. To filter +3V3 further, fit a 0402 ferrite of at most 0.2 ohm at FB3." Text only. If C33 is to stay out instead, it must become an Omit part: the library has "CAP,Omit" rows for 0402, 0805 and 1210 only, so that needs a new row "CAP,Omit,1206". | open | | |
| TV-07 | internal | 3V3 | cell ideal diode (U6) | note | D | In the other direction (VBUS into the cell) the cell ideal diode (U6) is not an absolute block either. Steady: up to 1.5 µA into the cell, and up to 5.5 µA into the VBAT net when no cell is fitted. At the moment USB is plugged in while the head runs from the cell, U6 is still on and up to 0.72 A flows into the cell until it turns off, about 0.1 to 1.6 ms, at most about 1.2 mC. | MAX40200 p.2: "Quiescent current in reverse operation, current drawn from VDD, VOUT − VDD = 0.1 V: −1.5, 0.072, 1.5 µA"; "VDD leakage current, VDD = 0 V, VOUT = 5.5 V: −5.5, −0.55, +2.5 µA". Transient: (VBUS 5.25 V − VF(D7) 0.48 V − cell 3.0 V)/(R20 2.2 Ω + U6 on-resistance 0.17 Ω + 0.1 Ω) = 0.72 A; disable time 1.6 ms typ (p.3), turn-off on reverse bias "similar" (p.9); 0.72 A × 1.6 ms = 1.2 mC = 0.3 µAh. | No change proposed: both are far below anything that matters to an 18650 (R-11 allows the board 50 µA of drain). Recorded so that V33-03 and the Interfaces sentence "no charging and no back-feed, in any state" are decided knowingly. | open | | |
| TV-08 | internal | 3V3 | converter inductor (L3) | note | D | The comment and description of the converter inductor (L3) give "2.7A" and "60mOhm max". 2.7 A is the saturation current; the rated current is the temperature-rise current 1.44 A, and the DC resistance is 0.060 Ω ±20 %. Nothing is wrong on this sheet (0.38 A peak in use, 2.0 A at U7's current limit, below saturation). | NR4018 p.10, row NR4018T2R2M: 2.2 µH ±20 %, DC resistance 0.060 Ω (±20 %), Idc1 (saturation, inductance down 30 %) 2,700 mA, Idc2 (40 °C rise) 1,440 mA; footnote: the rated current is the value that satisfies both. TPS63001 p.5: switch current limit 1600 to 2000 mA. | No change on the sheet. In the library row "IND,2.2uH,2.7A,60mR,NR4018T2R2M,4x4mm" correct the description to "Isat 2.7 A, Irms 1.44 A, 60 mOhm ±20 %" when the library is next edited, so the part is not reused at 2.7 A. | open | | |

## Fixes made

| Finding | Change | Commit | Verified (netlist before/after) |
|---|---|---|---|
| (none in the first pass) | | | |

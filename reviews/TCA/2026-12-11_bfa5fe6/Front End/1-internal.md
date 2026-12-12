# Front End - internal review (TCA, review 2026-12-11_bfa5fe6)

Reviewed: 2026-12-12 | Sheet as of commit bfa5fe6 (Front End.SchDoc unchanged since; checked with `git diff` and `git status`); after fixes: cef57e4 (fixes 0ff011e and cef57e4, library c3520a0 and c21bf04 in ComponentLibrary)
Inputs used: input pack (sheet pictures, parts, pins, nets, ports), the sheet's note text read from the SchDoc, datasheets: OPA817 (SBOS847B, Dec 2024), OPA695 (SBOS293J, Mar 2025), BAV99L (onsemi Rev. 14), BLM15PX471SN1D (Murata), SGC3S series outline drawing (Sprague-Goodman, scanned), U.FL-R-SMT-1 (Hirose), Würth 61300311121; requirements: Board (R-01 to R-16), Interfaces, States, Front End (FE-01 to FE-06), accepted compromises; watch-list rows: 1 (+2V50REF capacitance).
Not used: other sheets, findings.md, other black boxes, Gate A notes, mechanical checks.
**Memory notes appeared:** this window was started from the Probe_Power_Board repo, so that project's memory index loaded. It holds one-line design-history notes about TCA (part choices for this sheet, earlier bandwidth estimates, that a review answer key exists). They were not opened or used; every statement below comes from the inputs listed above.

Finding IDs are `FE-Fnn`, because the requirements already use FE-01 to FE-06 for this sheet.

## Job

Turn the differential voltage between the probe's two inputs at J1 (+IN pin 3, −IN pin 1, both measured against J1 pin 2 = COM) into one single-ended voltage, OUT = −0.2 × (+IN − −IN) + REF, with 1 MΩ inputs that survive ±50 V. Drive it through a 49.9 Ω source termination into the line to the calibration relay. Also give the head MCU a slow copy of U6's output level (OFFSET) for the zero loop, and give U.FL test taps on the three amplifier outputs.

This matches the job in the requirements. No finding on the job itself.

Requirements that apply: FE-01 to FE-06; R-02, R-03, R-04, R-05, R-11, R-12/R-14 (noise share), R-13 (bandwidth share), R-15, R-16; States (power-up, rails in any order, overload).

## Signal path

1. **Input header J1:** pin 3 +IN, pin 2 COM (probe reference), pin 1 −IN.
2. **Compensated 10:1 dividers, one per input:** −IN: 909 kΩ (R12) ∥ 0.8 pF (C38) over 100 kΩ (R13) ∥ 2–6 pF trimmer (C39) to COM. +IN: R47 ∥ C40 over R48 ∥ C41, same values.
3. **Input clamps:** dual diodes D4 (−IN node) and D5 (+IN node) to ±5V0AMP.
4. **Followers:** 22.1 Ω (R46, R49) into OPA817 unity-gain followers U11 (−IN leg) and U12 (+IN leg). FB is tied to IN−, PD to +5V0AMP, the thermal pad to COM.
5. **Difference amplifier U6 (OPA695 current-feedback amp):**
   - + input: U11_OUT through R50 249 Ω, with R51 499 Ω to REF (C18 100 nF on REF).
   - − input: U12_OUT through R34 249 Ω, with R15 499 Ω feedback.
   - Result: U6_OUT = (R15/R34)(U11 − U12) + REF.
6. **Output:** R16 49.9 Ω source termination to port OUT (net NetK1_7, to the relay on Switch).
7. **OFFSET monitor:** U6_OUT → ferrite L1 → R19 + R18 (2 kΩ) → OFFSET, with R17 1 kΩ to +2V50REF and C20 100 nF to COM. Port OFFSET goes to Connectors (CMN.AN0).
8. **Test taps:** 953 Ω (R55, R56, R57) from U6_OUT, U11_OUT and U12_OUT to the U.FL connectors J6, J7 and J8.

## Pin table

| Part | Pin | Name | Net | Datasheet requires | OK | Ref |
|---|---|---|---|---|---|---|
| input header (J1) | 1 | − | NetC38_1 (−IN) | −IN per Interfaces | ✓ | req. Interfaces |
| input header (J1) | 2 | − | COM | probe reference, between the signal pins | ✓ | req. Interfaces |
| input header (J1) | 3 | − | NetC40_1 (+IN) | +IN; 250 V AC working, 3 A, 25 mating cycles | ✓ (see FE-F12) | 61300311121 p.2 |
| −IN clamp (D4) | 1 | A | −5V0AMP | style 11: pin 1 anode → conducts when node < −5 V − VF | ✓ | BAV99 p.1 |
| −IN clamp (D4) | 2 | C | +5V0AMP | pin 2 cathode → conducts when node > +5 V + VF | ✓ | BAV99 p.1 |
| −IN clamp (D4) | 3 | C/A | NetC38_2 (−IN node) | common pin; VR ≤ 100 V | ✓ | BAV99 p.1 |
| +IN clamp (D5) | 1, 2, 3 | A, C, C/A | −5V0AMP, +5V0AMP, NetC40_2 | as D4 | ✓ | BAV99 p.1 |
| −IN follower (U11) | 1 | PD | +5V0AMP | high = enabled; "connect PD to VS+" if unused; enable above VS+ − 1 V | ✓ | OPA817 p.3, p.7, p.16 |
| −IN follower (U11) | 2 | FB | NetU11_2 (= IN−) | FB tied to IN− for G = 1 (RF = 0); internal 0.7 Ω to OUT | ✓ | OPA817 p.5, p.15 |
| −IN follower (U11) | 3 | IN− | NetU11_2 | follower feedback | ✓ | OPA817 p.15 |
| −IN follower (U11) | 4 | IN+ | NetR46_2 | input within VS− to VS+ (abs max), ≤ ±10 mA; linear range +2.0 / −3.4 V over temperature | ✓ in normal use (overload: FE-F06, FE-F07) | OPA817 p.4, p.6 |
| −IN follower (U11) | 5 | VS− | −5V0AMP | total supply 6–12.6 V, abs max 13 V; supply dV/dt ≤ 1 V/µs | ✓ (dV/dt: FE-F08) | OPA817 p.4 |
| −IN follower (U11) | 6 | NC | open (no-ERC marker) | "no internal connection to die" | ✓ | OPA817 p.3 |
| −IN follower (U11) | 7 | OUT | U11_OUT | ±30 mA continuous; drives R50+R51 (748 Ω to REF) and the J7 tap (1003 Ω when a scope is fitted) | ✓ | OPA817 p.4 |
| −IN follower (U11) | 8 | VS+ | +5V0AMP | as pin 5; 100 nF C42 at the pin | ✓ | OPA817 p.4, p.20 |
| −IN follower (U11) | 9 | PAD | COM | "any potential between the supplies; best practice ground" | ✓ | OPA817 p.3 |
| +IN follower (U12) | 1–9 | as U11 | +5V0AMP, NetU12_2, NetU12_2, NetR49_2, −5V0AMP, open, U12_OUT, +5V0AMP, COM | as U11; OUT drives R34 249 Ω into U6's inverting node and the J8 tap | ✓ | OPA817 p.3–7 |
| difference amp (U6) | 1 | VOUT | U6_OUT | swing ±3.65 V min (100 Ω), ±3.55 V over temperature; ±90 mA min | ✓ | OPA695 p.6 |
| difference amp (U6) | 2 | −VS | −5V0AMP | total supply 5–12 V, abs max 13 V; 100 nF C17 at the pin | ✓ | OPA695 p.4 |
| difference amp (U6) | 3 | +IN | NetR50_2 | CMIR ±3.1 V (±3.0 V over temperature); 450 kΩ ∥ 2 pF | ✓ in normal use | OPA695 p.5 |
| difference amp (U6) | 4 | −IN | NetR15_1 | Rf ≈ 495 Ω at noise gain 3 (Figure 7-2); IIN ≤ ±10 mA, VID ≤ ±1.2 V | ✓ normal; overload FE-F07 | OPA695 p.4, p.31 |
| difference amp (U6) | 5 | DIS | +5V0AMP | open or > 3.5 V (3.7 V over temperature) = enabled | ✓ | OPA695 p.6, p.29 |
| difference amp (U6) | 6 | +VS | +5V0AMP | 100 nF C15 at the pin | ✓ | OPA695 p.3 |
| tap U.FLs (J6, J7, J8) | 1 / 2 | RF / GND | TAP_U6, TAP_U11, TAP_U12 / COM | 50 Ω, DC–6 GHz, 30 mating cycles | ✓ | U.FL p.2 |
| OFFSET ferrite (L1) | 1, 2 | − | NetL1_1, U6_OUT | 470 Ω ± 25 % at 100 MHz, 1 A, 0.22 Ω max; carries ≤ 2.2 mA | ✓ | BLM15PX p.3 |

**Symbol against the part:** OPA817 DTK pins 1–9 (p.3), OPA695 DBV pins 1–6 (p.3) and BAV99 SOT-23 style 11 (p.1) all match `pins.csv`. Each datasheet covers the package ordered. The trimmer's datasheet is the Sprague-Goodman SGC3S series drawing; it lists SGC3S060 but does not explain the `NM` suffix, and the library's manufacturer field reads "EW Electronics" (FE-F17).

## Values worked out again

Assumptions used throughout:
- k = divider ratio. Resistor TCR ±25 ppm/°C is **assumed**, because no resistor datasheets were fetched.
- Temperature range 0–50 °C, i.e. ±25 °C from a 25 °C build.
- Rails ±5.0 V nominal.
- Calculations are in `fe_calc.py` (session scratch); every formula used is shown below.

| Quantity | Formula and numbers | Result | Worst case (tolerance, 0–50 °C) | Requirement | OK |
|---|---|---|---|---|---|
| Divider ratio | k = R13/(R12+R13) = 100k/1009k | 0.099108 = 1/10.090 (−0.89 % from 1/10) | ±0.18 % per divider (0.1 %); ±0.29 % with TCR | "10:1" (note) | ✗ FE-F01 |
| U6 ratio | R15/R34 = R51/R50 = 499/249 | 2.0040 (+0.20 %) | see the gain row | 2 | (✗ FE-F01) |
| Gain J1 → U6_OUT, ideal amps | −k × R15/R34 | −0.19861 (−0.69 %) | | FE-01 −0.2 | ✗ FE-F01 |
| U6 loop gain (CFB, finite ZOL) | 1/(1 + (Rf + Ri·NG)/ZOL), Rf + Ri·NG = 499 + 20 × 3.004 = 559 Ω | −0.19 % at ZOL 300 kΩ (typ) | −1.23 % (45 kΩ min); −1.35 % (41 kΩ, −40 to 85 °C) | | FE-F02 |
| Followers' gain | 1/(1 + 1/AOL) | −0.013 % (78 dB) | −0.025 % (72 dB over temperature) | | ✓ |
| Resistor spread on the differential gain | all 8 resistors at the extremes (8-corner search) | | ±0.38 % (0.1 % alone); ±0.62 % with TCR; Monte Carlo 99 % of boards within ±0.25 % | | FE-F02 |
| R16 into the far-end load | RL/(RL + 49.9 Ω); the note names a 10 kΩ bleed (R38) at the far end | −0.50 % if R38 returns to COM | | | FE-F02 (for comparison) |
| **Total gain error J1 → OUT** | sum of the rows above | −0.88 % typical (−1.38 % with the bleed) | −2.7 % to −0.07 % (−3.2 % to −0.6 % with the bleed) | FE-05 ±0.5 % | ✗ FE-F01, FE-F02 |
| REF → OUT gain | R50/(R50+R51) × (1 + R15/R34) = 0.33289 × 3.00402 | +1.0000 | | | ✓ |
| Input resistance | R12 + R13 | 1.009 MΩ | ±0.1 % | R-03 1 MΩ | ✓ |
| Input capacitance | Ct·Cb/(Ct+Cb) = 0.85 × 7.7/8.55 pF, plus J1 pin and trace (~0.3 pF, assumed) | ≈ 1.1 pF | | R-03 ~1 pF | ✓ |
| Compensation: bottom C needed | Cb = Ct × R12/R13 = 9.09 × Ct; Ct = 0.8 ± 0.1 pF + ~0.05 pF across the 0603 | 7.7 pF | 6.4–8.6 pF | | see next row |
| Trimmer setting needed | Cb − fixed bottom C. Fixed: OPA817 IN+ 2.6–2.9 pF (OPA817 p.19, p.6) + BAV99 2 × 0.5 pF at 5 V (BAV99 p.2 Fig. 3) + pads/traces ≈ 0.7 pF (assumed) = 4.0–5.5 pF | ≈ 3.2 pF | 0.9–4.6 pF | SGC3S060: Cmin < 2.2, Cmax > 6.0 pF | ✓ nominal; low-end corner FE-F10 |
| Divider corner (where the capacitors take over) | 1/(2π × (R12∥R13 = 90.1 kΩ) × (Ct + Cb ≈ 8.5 pF)) | 207 kHz | | | info |
| Common-mode range at J1 | OPA817 input range × 1/k: +2.0 / −3.4 V guaranteed over temperature (p.6) × 10.09 | +20.2 / −34.3 V (typ +27.2 / −39.4 V) | moves by 10 V per volt of rail | R-04 +20 / −38 V | ✗ FE-F06 |
| Clamp threshold at J1 | (5.0 V + VF 0.5 V) × 10.09 | ≈ ±55 V, so the clamps hardly conduct inside R-05 when powered | | R-05 ±50 V | ✓ |
| OFFSET | (U6_OUT × R17 + V(+2V50REF) × (R18+R19))/(R17+R18+R19) = U6_OUT/3 + 2/3 × V(+2V50REF) | U6_OUT/3 + 2.000 V at 3.000 V | ratio ±0.13 % (0.1 %) | FE-02 | ✓ (with 3.0 V; name FE-F16) |
| OFFSET source and bandwidth | R17 ∥ (R18+R19) = 667 Ω; with C20 100 nF: 1/(2π × 667 × 100n) | 667 Ω, 2.39 kHz (τ 66.7 µs) | | | ✓ |
| OFFSET range | U6_OUT from −3.55 to +3.55 V (U6 swing limit) | 0.82–3.18 V | | ADC full scale open (req. open questions) | for comparison |
| Tap ratio | 50/(953 + 50) | 1/20.06; 1003 Ω load on the amplifier | R55–R57 1 % | note "20:1, about 1 k" | ✓ |
| Static offset at OUT (before auto-zero) | OPA695: ±4 mV × 3 + IB+ ±41 µA × 166 Ω × 3 + IB− ±70 µA × 499 Ω; OPA817: ±0.5 mV × 2 legs × 2 | ±67 mV from U6, ±2 mV from the followers | over −40 to 85 °C limits | R-07 after auto-zero | FE-F18 (for comparison) |
| Offset drift at OUT | OPA695 15 µV/°C × 3 + 160 nA/°C × 499 + 180 nA/°C × 166 × 3 = 215 µV/°C; OPA817 2 × 3.5 × 2 = 14 µV/°C | ≤ 5.7 mV over 25 °C = 0.57 % FS at J1 | max limits (p.5, OPA817 p.5) | R-07 ±1 % FS | FE-F18 |
| Clamp leakage offset | BAV99 typ 3 nA at 25 °C, ≈ 30 nA at 55 °C (p.2 Fig. 2); assumed imbalance ≤ 15 nA × 90 kΩ | ≤ 1.4 mV at the node → ≤ 2.7 mV at OUT, varies with common mode | typical curves only | | ✓ (small) |
| Supply current per rail | 2 × 23.5 mA (OPA817) + 14 mA (OPA695) | 61 mA typ | 2 × 24.7 + 18 = 67 mA quiescent, plus ≤ 8 mA of load current | R-10 budget (board) | for black box |

## Ratings and states

| Part | State | Sees | Limit (page) | OK |
|---|---|---|---|---|
| top divider caps (C38, C40) | powered, input ±50 V | 50 − 4.96 = 45 V across | 50 V rating (part description) | ✓, but 10 % margin |
| top divider caps (C38, C40) | unpowered, input ±50 V, node clamped at a rail + ~0.5 V | ≈ 49.5 V | 50 V | ✗ margin ~1 %: FE-F09 |
| top divider resistors (R12, R47) | ±50 V | 45–49.5 V, 2.7 mW | 0603 thin film, assumed ≥ 75 V working | ✓ (assumed) |
| followers (U11, U12) IN+ | powered, input ±50 V | node ±4.96 V (inside VS− to VS+ at ±5.0 V rails); beyond VS+ by ~0.2 V at −5 % rails, current ≤ 50 V/909 kΩ = 55 µA | VI within the supplies, II ±10 mA (OPA817 p.4); diodes carry 10 mA (p.15) | ✓ (current-limited) |
| followers (U11, U12) IN+ | unpowered, input ±50 V | node at rail ± ~0.5 V (BAV99 at 55 µA, p.2 Fig. 1); ≤ 55 µA DC shared with the internal diode | II ±10 mA | ✓ |
| followers (U11, U12) IN+ | unpowered, 50 V step in 1 ns | 0.8 pF × 50 V/1 ns = 40 mA for 1 ns into D4/D5; ≈ (0.85 − 0.7)/22.1 Ω ≈ 7 mA into the internal diode | BAV99 IFSM 2 A for 1 µs (p.1); II ±10 mA | ✓ |
| +5V0AMP / −5V0AMP rails | unpowered, input +50 V | 55 µA forced into the off rail | | ✓ (negligible) |
| difference amp (U6) −IN | powered, one input beyond about ±34 V, U6 output saturated | 11–13 mA when REF ≥ about 1.2 V (table in Dynamics) | IIN ±10 mA continuous, VID ±1.2 V (OPA695 p.4) | ✗ FE-F07 |
| difference amp (U6) +IN | −IN at +50 V | V+ = (2 × 3.85 + REF)/3 = 2.6–3.4 V | VI ±VS (p.4); CMIR ±3.0 V (linear only) | ✓ |
| followers and U6 | rails switched on or off | dV/dt set by the source of ±5V0AMP (other boards) | OPA817 supply dV/dt ≤ 1 V/µs (p.4) | ? FE-F08 |
| followers and U6 | one rail up, the other at 0 V | OPA817 total 5 V < 6 V (not working, within abs max); OPA695 runs single-supply, so U6_OUT can sit anywhere within the live rail | abs max 13 V | ✓ safe; OUT undefined (black box) |
| difference amp (U6) | power-up | DIS rises with +5V0AMP; disabled (output high-Z, 2.5 pF) until about 3.5 V | p.6 | ✓; OUT undefined (black box) |
| OPA695 thermal | normal, 50 °C ambient | (10 V × 15.6 mA + ~25 mW) × 164 °C/W ≈ +30 °C → TJ ≈ 80 °C | TJ 150 °C (p.4) | ✓ |
| OPA817 thermal | normal, 50 °C ambient | ≈ 0.25 W × 64.9 °C/W ≈ +16 °C → 66 °C | 150 °C (p.4) | ✓ |
| source termination (R16, 0.1 W) | normal, into ≥ 10 kΩ | < 2 mW | 0.1 W | ✓ (a short at OUT would put 0.3 W in it; not a named state) |
| tap resistors (R55–R57, 63 mW) | scope fitted, output at 3.9 V | 15 mW | 63 mW | ✓ |
| decoupling (C15, C17, C42–C45, 25 V X7R) | 5 V DC | ~10–20 % loss at DC bias | | ✓ |
| trimmers (C39, C41) | ≤ 5 V | | 500 VDC working (SGC3S drawing) | ✓ |
| BAV99 (D4, D5) | ≤ 10 V reverse | | 100 V (p.1) | ✓ |
| input header (J1) | ±50 V | | 250 V AC working (p.2) | ✓ |

## Dynamics

**Stability.**
- **Followers (U11, U12):** unity-gain stable (OPA817 p.1, p.16; 55° phase margin). FB is tied to IN− as recommended for G = 1 (p.15).
  - Their outputs feed 249 Ω (R50, R34) and 953 Ω (R56, R57), so downstream capacitance is isolated. Only the output pad and trace capacitance sits directly on the pin.
  - p.11 Fig. 6-22 recommends 75 Ω isolation from 2 pF upwards. Keep the R50/R34/R56/R57 pads tight to pin 7 (layout check, not a finding).
- **Difference amp (U6):** current-feedback.
  - R15 = 499 Ω at noise gain 3.004 matches Figure 7-2 (p.31), which reads about 495 Ω at NG 3. There is no capacitor across R15 ✓.
  - The output sees R16, R15, R55, L1 and their pads. p.32: parasitic loads > 2 pF begin to degrade response, so this is a layout item.
  - R16 isolates the line ✓.

**Bandwidth (FE-03 ≥ 700 MHz; R-13 TCA share ≥ 425 MHz).** Model:
- OPA817 at G = 1: 800 MHz, about 0.2 dB peaking, so 2nd order with Q 0.8 (p.5, p.8 Fig. 6-1).
- OPA695 at NG 3 with Rf 499 Ω: 900 MHz (p.5: G = +2 with Rf 511 Ω gives 900 MHz; Rf + Ri·NG is 559 Ω against 551 Ω), 2nd order with Q 0.707.
- 22.1 Ω × OPA817 Cin 2.9 pF: pole at 2.48 GHz.
- **U6 + input pole:** the input sees R50 ∥ R51 = 166 Ω and its own 2 pF (p.5), plus layout capacitance. Pole at 479 MHz with 2.0 pF, 383 MHz with 2.5 pF. Only the −IN path has this pole; the +IN path enters U6's low-impedance inverting node.

| Path | −3 dB |
|---|---|
| +IN driven, −IN at COM (U12 → R34 → U6 −IN) | ≈ 680 MHz |
| −IN driven, +IN at COM (U11 → R50 → U6 +IN) | 446 MHz (2.0 pF) / 380 MHz (2.5 pF) |
| symmetric differential drive (average of the two) | 514 / 468 MHz |

FE-03 is not met; the +IN path is marginal and the −IN path misses by about 40 % (FE-F05). With the Switch (1.5 GHz) and E-O (700 MHz) shares, the TCA would come to about 390 MHz against R-13's 425 MHz.

**Slew and full-scale bandwidth.**
- U6 output ±1 V at full scale: 5000 V/µs gives 2π·f·1 V ≤ SR up to 800 MHz. The 2 Vpp large-signal bandwidth is 540 MHz (p.1, at G = +8).
- Followers: 0.5 Vpp for a symmetric full-scale differential, 1 Vpp single-ended. p.8 Fig. 6-3 shows about 700 MHz at 0.5 Vpp, falling towards about 250 MHz at 2 Vpp (p.5).
- So full-scale signals near 500 MHz are slew-limited. This is not a requirement item; noted for the black box.

**Common-mode rejection (FE-06: 60 / 30 / 20 dB at DC / 100 MHz / 300 MHz after trim).**

The dividers attenuate common mode and differential signals by the same factor, so U6's own CMRR maps 1:1 to the input:
- common mode at U6's inputs = (2/3) × k × Vcm;
- output error = 3 × that / CMRR_U6 = 0.198 Vcm/CMRR_U6;
- against a differential gain of 0.1986, the J1-referred CMRR equals CMRR_U6.

| Contribution | DC | 10 MHz | 100 MHz | 300 MHz | Source |
|---|---|---|---|---|---|
| OPA695 CMRR (input-referred) | 51 dB min (50 dB over temp), 65 typ | 26.5 dB typ | 8 dB typ | ≈ 0 dB (extrapolated, −19 dB/decade) | OPA695 p.5, p.16 Fig. 5-19 |
| Resistor ratios (0.1 %), no DC trim | 46 dB worst (42 dB with TCR); Monte Carlo median 61 dB, 1 % of boards < 50 dB | same | same | same | 8-corner and Monte Carlo calculation |
| −IN/+IN path mismatch (U6 + input pole) | 0 | 32–34 dB | 12–14 dB | 3–5 dB | bandwidth model above |
| Divider capacitive mismatch | 0 | trimmed by C39/C41 | trimmed | trimmed | |
| Followers' CMRR difference | ≥ 78 dB (84 dB min each) | | | | OPA817 p.6 |
| **Result** | 42–46 dB worst, ≈ 56–58 dB typ | ≈ 24 dB | ≈ 4–14 dB | ≈ 0–5 dB | |
| FE-06 | 60 dB | | 30 dB | 20 dB | |

- The trimmers only change the real, frequency-flat divider ratio above about 200 kHz.
- U6's CMRR roll-off and the path-mismatch term are both about 90° out of phase with the input (they rise at 20 dB/decade), so a real trim cannot cancel them. The note's last trim step ("touch up C39 / C41 for the smallest output") can only remove the divider mismatch.
- There is no DC trim at all.
- Results: FE-F03 (DC) and FE-F04 (100 / 300 MHz).

**Noise (FE-04 ≤ 0.3 % FS rms; FS taken as 5 V at J1, 1 V at OUT).**
- U6, referred to its output:
  - en 2 nV/√Hz × NG 3 = 6.0 nV/√Hz;
  - in− 22 pA × 499 Ω = 11.0;
  - in+ 14 pA × 166 Ω × 3 = 7.0;
  - R15, R34 and R50∥R51 thermal noise = 2.9, 4.1 and 5.0.
  - Total 16.0 nV/√Hz (OPA695 p.5, p.15).
- Followers: 4.5 nV/√Hz × 2 × √2 = 12.7 nV/√Hz (OPA817 p.5).
- Divider kT/C: √(kT/7.7 pF) = 23 µV rms per leg → 66 µV at OUT.
- Total 20.4 nV/√Hz at OUT. Over a 700–900 MHz single-pole noise bandwidth (× 1.57) that is 0.68–0.77 mV rms at OUT, 0.07–0.08 % FS. ✓ with about 4× margin.
- REF and the ±5 V rails are not counted here; see the black box.
  - REF reaches OUT 1:1.
  - The OPA695's PSRR− is 20 dB at 10 MHz and about 2 dB at 100 MHz (p.16 Fig. 5-19), so rail noise at U6 reaches OUT almost unattenuated × 3 (FE-F11).

**Overload current into U6's inverting input** (followers saturated at −3.7 / +3.85 V, U6 output at ±3.85 V). The current is (U12 − V+)/R34 + (U6_OUT − V+)/R15, with V+ = (2·U11 + REF)/3.

| Overload | REF 0 V | REF 1.0 V | REF 2.0 V | REF 2.5 V |
|---|---|---|---|---|
| +IN ≤ about −34 V (U12 at −3.7 V) | −7.1 mA | −9.2 mA | −11.2 mA | −12.2 mA |
| −IN ≥ about +34 V (U11 at +3.85 V) | −7.7 mA | −9.7 mA | −11.7 mA | −12.8 mA |
| +IN ≥ about +34 V or −IN ≤ about −34 V | +7.7 / +7.1 mA | +5.7 / +5.1 mA | +3.7 / +3.1 mA | +2.7 / +2.1 mA |

The limit is ±10 mA continuous (OPA695 p.4). If the input buffer cannot supply the current, V− departs from V+ and VID exceeds ±1.2 V instead.

**Temperature drift of the compensation.**
- The trimmers are N470 (−470 ± 60 ppm/°C, SGC3S drawing); the top caps are C0G. Over ±25 °C the trimmer (≈ 3 pF of 7.7 pF) moves 0.035 pF, i.e. 0.46 % of the bottom capacitance.
- So the gain above 200 kHz moves about +0.5 % against DC at 0 °C or 50 °C after a 25 °C trim. Both legs move together, so CMRR barely changes (FE-F13).

## Notes and names checked

| Text on the sheet | What the parts give | OK |
|---|---|---|
| "J1 ... 3 = +IN, 2 = REF (head COM), 1 = −IN" | pins right; J1.2 is COM. This sheet also has a net named REF (U6's zero input from Amp Bias), which is a different net | ✗ naming, FE-F14 |
| "Pins 1 and 3 swapped names on 2026-12-10 (U5 is now non-inverting); the copper did not change" | history; U5 is on E-O, not checkable here | – |
| "Each input is a 10:1 compensated divider (909 k with 0.8 pF over 100 k with the 2-6 pF trimmer)" | 10.09:1 | ✗ FE-F01, FE-F15 |
| "1 Mohm in parallel with about 1 pF to REF" | 1.009 MΩ ∥ ≈ 1.1 pF to COM (not to net REF) | ✓ values, ✗ name, FE-F14 |
| "D4 / D5 clamp the follower inputs a diode drop beyond the rails" | ✓ (orientation checked, BAV99 p.1) | ✓ |
| "R46 / R49 (22.1 ohm ...) feed U11 / U12 (OPA817, PD high, pad to COM)" | ✓ (OPA817 p.3) | ✓ |
| "U6 (OPA695, gain 2 ...: R15 499 over R34 249, matched by R51 / R50) gives OUT = 0.2 x (J1.1 - J1.3) + REF = -0.2 x (+IN - -IN) + REF" | sign ✓; magnitude 0.1986 with ideal amps, 0.1982 typical with the OPA695's ZOL | ✗ magnitude, FE-F01 |
| "The E-O sheet inverts once more, so more volts at +IN still give more light" | other sheet; for the comparison stage | – |
| "REF now subtracts, and 1 V of REF is 5 V at the input" | REF → OUT +1.000; 1 V of REF = 5.035 V at J1 | ✓ |
| "OFFSET (CMN.AN0) = U6 OUT / 3 + 2.0 V" | ✓ with 3.0 V on +2V50REF | ✓ (FE-F16) |
| "an LMH6703 would cut the common-mode range ... and CMRR (47 dB, not 65)" | the OPA695's 65 dB is typical; minimum 51 dB, 50 dB over temperature (p.5); 8 dB at 100 MHz (p.16). LMH6703 not on this sheet | ✗ FE-F15 |
| "Common-mode range about REF: +20 / -38 V (OPA817 inputs +2.1 / -3.9 V, x 10)" | −3.9 V is the OPA817's typical value; guaranteed −3.5 V (25 °C), −3.4 V (−40 to 85 °C) → −34.3 V; +2.0 V over temperature → +20.2 V | ✗ FE-F06, FE-F15 |
| "Connect REF next to the inputs" | means J1.2 / COM (layout) | ✗ naming, FE-F14 |
| "Survives about +/-50 V on either input (0.8 pF C0G rated 50 V; 909 k in 0603)" | caps see 45 V powered, ≈ 49.5 V unpowered | ✓ survives; margin FE-F09 |
| Trim procedure (+IN with C41, −IN with C39, then both together) | nets ✓ (C41 on +IN, C39 on −IN); the last step cannot reach FE-06 at HF | ✓ / FE-F04 |
| "R12, R13, R47, R48, R15, R34, R50 and R51 are 0.1 %" | ✓ parts.csv | ✓ |
| "R16 is now the only termination ... (source termination; R38 on the E-O sheet is a 10 k bleed)" | R16 49.9 Ω series ✓; the bleed costs −0.50 % of gain if it returns to COM | ✓ / FE-F02 |
| "R55, R56, R57 (953 ohm) feed U.FL ... 20:1 into a 50 ohm scope input, about 1 k of load" | 20.06:1, 1003 Ω | ✓ |
| "J6 (U6_OUT) = 0.2 x input + REF: about +/-50 mV at the scope for +/-5 V in" | J6 = (REF − 0.2 × (+IN − −IN))/20.06; ±50 mV ✓; sign and the REF/20 offset missing | ✗ minor, FE-F15 |
| "J7 is the -IN leg (J1 pin 1, trim C39), J8 the +IN leg (J1 pin 3, trim C41)" | ✓ (J7 on U11, J8 on U12) | ✓ |
| Power port "+2V50REF" | the requirements give the board reference as 3.0 V (Amp Bias job); this sheet's OFFSET formula needs 3.0 V | ✗ name, FE-F16 |
| Power ports "+5V0AMP", "-5V0AMP" | made elsewhere; assumed ±5.0 V | – |

## Omit/DNP parts

None on this sheet (the omit column is empty for all 39 parts).

## Watch-list items

| Item | Result |
|---|---|
| Total low-ESR capacitance on +2V50REF stays ≤ about 10 µF | This sheet puts no capacitor directly on +2V50REF. C20 (100 nF) sits behind R17 (1 kΩ), so the reference sees an RC, not a low-ESR capacitance. Contribution: 0 µF direct. ✓ |

## Findings

| ID | Stage | Sheet | Part(s) | Type | Sev | Finding | Evidence | Proposed fix | Status | Decision | Commit |
|---|---|---|---|---|---|---|---|---|---|---|---|
| FE-F01 | internal | Front End | input dividers (R12/R13, R47/R48), difference-amp resistors (R15/R34, R51/R50) | bug | B | The nominal gain is −0.1986, not −0.2: the dividers are 100k/(909k+100k) = 1/10.09 (−0.89 %) and U6's ratio 499/249 = 2.004 (+0.20 %), so −0.69 % before any tolerance. That alone breaks FE-05 (±0.5 %), and calibration cannot see it. | Values table; FE-01, FE-05 | R13 and R48 → 101 kΩ 0.1 % 0603 (k = 0.1000 exactly; input 1.010 MΩ; the trimmer needs ~0.1 pF less). Optionally R15 and R51 → 498 Ω 0.1 % for 2.000 (otherwise +0.20 % is left). New library rows. Alternative without parts: declare FE-01 as −0.1986 and use it in firmware | fixed | fix: R48 → 101 kΩ (Panasonic ERA-3AEB1013V); R13 stays 100 kΩ, trimmed by R66 (FE-F03); R15/R34, R51/R50 kept (user, 2026-12-12) | 0ff011e |
| FE-F02 | internal | Front End | difference amp (U6), all 0.1 % resistors, source termination (R16) | bug | B | Even with nominal values corrected, FE-05 (±0.5 %, uncalibrated) cannot be guaranteed:<br>• the OPA695's finite ZOL costs −0.19 % typ and −1.35 % worst (41 kΩ over temperature);<br>• 0.1 % resistors give ±0.38 % worst case, ±0.62 % with an assumed 25 ppm/°C TCR;<br>• if the far-end bleed (R38, 10 kΩ, named in this sheet's note) returns to COM, R16 costs another −0.50 %.<br>The accepted compromise ("accuracy rests on 0.1 % parts") leaves out U6's ZOL and the termination divider. | OPA695 p.5 (ZOL 45 kΩ min, 41 kΩ −40 to 85 °C), p.30 model; values table: −2.7 % to −0.07 % as drawn | Designer's choice:<br>(a) one-time per-board gain calibration of J1 → U6_OUT at bring-up (DC calibrator at J1, DMM at J6 unterminated), with the constant stored for the scope end; this covers ZOL, tolerances and the R16 divider, leaving about ±0.3 % drift;<br>(b) inject the calibration source ahead of the dividers (other sheets);<br>(c) relax FE-05.<br>R16/R38 → comparison stage | open | | |
| FE-F03 | internal | Front End | input dividers, U6 resistors, difference amp (U6) | bug | B | DC CMRR misses FE-06 (60 dB):<br>• 0.1 % resistors alone give 46 dB worst (42 dB with TCR; 1 % of boards below 50 dB);<br>• the OPA695 itself guarantees only 51 dB (50 dB over temperature);<br>• nothing on the sheet trims DC; C39/C41 act only above ~200 kHz.<br>Typical result ≈ 56–58 dB. | CMRR table; OPA695 p.5 | Designer's choice:<br>• ratio-matched divider pairs (≤ 0.02 %) and a 0.01 % U6 network (still capped by the OPA695's 50–51 dB);<br>• or a DC CM trim (e.g. R13 as 97.6 kΩ + 5 kΩ trimmer, set with the same DC on both inputs), which can also null the OPA695's part;<br>• or relax FE-06 at DC to about 45 dB | fixed | fix: 2 kΩ trimmer pot in series with R13 at its COM end, R48 → 101 kΩ (user, 2026-12-12; chosen over select-on-test and no trim) | 0ff011e |
| FE-F04 | internal | Front End | difference amp (U6), U6 + input network (R50, R51) | bug | B | FE-06 at 100 MHz (30 dB) and 300 MHz (20 dB) is out of reach for this topology:<br>• the J1-referred CMRR equals the OPA695's own CMRR, which is 8 dB typical at 100 MHz and falling at −19 dB/decade;<br>• the −IN/+IN path mismatch from the U6 + input pole adds 12–14 dB at 100 MHz and 3–5 dB at 300 MHz;<br>• both are ~90° terms that the capacitive trim cannot cancel. | OPA695 p.16 Fig. 5-19; CMRR table | Designer's choice:<br>• relax FE-06 / R-15 at HF;<br>• or try a phase trim (small trimmer at U6 +IN, or across R50) to cancel the 90° term over a band, with bench work;<br>• or change the subtractor (e.g. an inverting summer with matched inverting and non-inverting stages, or a fully differential amp). New parts and PCB work | open | | |
| FE-F05 | internal | Front End | U6 + input network (R50, R51), difference amp (U6) | bug | B | FE-03 (700 MHz) is not met:<br>• the −IN path is 380–446 MHz because R50∥R51 (166 Ω) and U6's 2 pF input (+ layout) make a 383–479 MHz pole;<br>• the +IN path is ≈ 680 MHz (marginal); symmetric differential drive ≈ 470–514 MHz;<br>• the TCA would then be ≈ 390 MHz against R-13's 425 MHz. | OPA695 p.5 (450 kΩ ∥ 2 pF); bandwidth model | R50/R51 → 100 Ω / 200 Ω 0.1 % (pole ≈ 955 MHz, −IN path ≈ 590 MHz; U11 and REF then see 300 Ω), or a lead capacitor across R50 (~4–5 pF C0G, tuned on the bench, watch U11's capacitive load). Both need library rows; neither lifts the +IN path above ~680 MHz | open | | |
| FE-F06 | internal | Front End | followers (U11, U12) | bug | B | The −38 V of R-04 uses the OPA817's typical −3.9 V input limit. The guaranteed limit is −3.5 V at 25 °C and −3.4 V over temperature, i.e. −34.3 V at J1. +20 V is just met (+20.2 V). Both move 10 V per volt of rail. | OPA817 p.6 (and its note 1: range for CMRR > 77 dB) | Relax R-04 to −34 / +20 V (guaranteed), or keep −38 V marked typical; the sheet cannot extend it without wider rails | open | | |
| FE-F07 | internal | Front End | difference amp (U6) | risk | B | With one input beyond about ±34 V (inside R-05's ±50 V) and REF above about 1.2 V, U6's inverting input must carry 10–13 mA (or its inputs separate by more than ±1.2 V). Both are beyond the absolute maxima (±10 mA continuous, ±1.2 V). | overload table; OPA695 p.4 | Designer's choice:<br>• accept (≤ 30 % over a continuous rating, only during that overload);<br>• or clamp the divider nodes at about ±3.5 V instead of ±5 V (needs other clamp rails);<br>• or raise R34 and R50, which with Rf fixed at ~495 Ω (p.31) changes the gain | open | | |
| FE-F08 | internal | Front End | followers (U11, U12) | question | B | The OPA817's absolute maximum supply slew is 1 V/µs at turn-on and turn-off ("to keep the edge-triggered ESD absorption devices across the supply pins off"). Nothing on this sheet limits how fast ±5V0AMP ramp; that is set where the rails are switched. | OPA817 p.4 note 2 | Comparison stage: check the ramp rate of ±5V0AMP at the bus switch and on hot-plug | open | | |
| FE-F09 | internal | Front End | top divider capacitors (C38, C40) | risk | C | At R-05's ±50 V with the board unpowered, the 50 V C0G caps see about 49.5 V (45 V powered). That leaves no voltage margin. | ratings table | C38, C40 → 0.8 pF C0G rated ≥ 100 V (new library row); keep 0402 to hold the parasitics | fixed | fix: 0.9 pF ± 0.05 pF 100 V C0G 0201, Murata GRM0335C2AR90WA01J (no such part in 0402; user chose 0201, 2026-12-12) | cef57e4 |
| FE-F10 | internal | Front End | trimmers (C39, C41), top caps (C38, C40) | risk | C | The trimmer setting needed is ≈ 3.2 pF nominal but 0.9–4.6 pF over C38's ±0.1 pF and the estimated parasitics. The SGC3S060's guaranteed minimum is only "< 2.2 pF", so a low top cap with high parasitics may not trim. | values table; SGC3S drawing | Check the trim position on the first board; fallback C38/C40 → 1.0 pF (raises the needed trim by ~1.8 pF) | fixed | fixed with FE-F09: 0.9 pF ± 0.05 pF centres the trim (≈ 3.8 pF nominal, 2.3–4.7 pF over tolerances) | cef57e4 |
| FE-F11 | internal | Front End | difference amp (U6), followers (U11, U12), decoupling (C15, C17, C42–C45) | risk | C | Each supply pin has one 100 nF X7R, but no bulk. The datasheets show 2.2–6.8 µF bulk (OPA817) and 6.8 µF + 0.1 µF with an optional 10 nF across the rails (OPA695). The OPA695's PSRR is only 20 dB at 10 MHz and ~2 dB at 100 MHz, so rail noise at U6 reaches OUT at up to 2.4 times its size. | OPA817 p.20; OPA695 p.28 Fig. 6-1, p.16 Fig. 5-19 | Comparison stage: confirm bulk on ±5V0AMP near these parts; otherwise add 2.2–4.7 µF per rail (and optionally a ferrite per rail) on this sheet | open | | |
| FE-F12 | internal | Front End | input header (J1) | question | C | J1 is rated for 25 mating cycles. If probe leads are plugged and unplugged at J1 in normal use, it will wear out early. | 61300311121 p.2 | Designer: is J1 a fixed lead connection or a user connector? If user, choose a higher-cycle part | open | | |
| FE-F13 | internal | Front End | trimmers (C39, C41) | note | C | The N470 trimmers drift −470 ppm/°C against the C0G top caps. The gain above ~200 kHz moves ~0.5 % against DC at 0 °C or 50 °C after a 25 °C trim, seen as a 0.5 % step in pulse response. Both legs move together, so CMRR is not affected. | SGC3S drawing (N470 ± 60) | Accept, or trim at operating temperature; a C0G/NP0 trimmer of the same range would remove it | open | | |
| FE-F14 | internal | Front End | notes, input header (J1) | note | D | The notes call J1 pin 2 / COM "REF" ("2 = REF (head COM)", "to REF", "about REF", "-IN on REF", "Connect REF next to the inputs"). The sheet also has a different net named REF: U6's zero input from Amp Bias. | notes table | Call J1.2 "COM (probe reference)" in the notes; keep REF for the zero net | open | | |
| FE-F15 | internal | Front End | notes | note | D | Several numbers in the notes are typical or out of date:<br>• "10:1" (10.09:1);<br>• "−38 V" (typical, −34 V guaranteed);<br>• "CMRR ... 65" (typical; 51 dB min, 8 dB at 100 MHz);<br>• "J6 = 0.2 x input + REF" (should read (REF − 0.2 × (+IN − −IN))/20). | notes table | Update the notes after the decisions on FE-F01 to FE-F06. Since 0ff011e / cef57e4 the notes also still say "909 k with 0.8 pF over 100 k", "0.8 pF C0G rated 50 V", and lack the R66 DC trim step (notes rewrite not chosen for now, user 2026-12-12) | open | | |
| FE-F16 | internal | Front End | OFFSET network (R17) | note | D | The power port +2V50REF says 2.50 V, but the requirements give the board reference as 3.0 V, and this sheet's OFFSET = U6_OUT/3 + 2.0 V needs 3.0 V. | requirements (Amp Bias job); values table | Comparison stage: rename the net (+3V00REF) on every sheet. Not changed here: it is an interface net | open | | |
| FE-F17 | internal | Front End | trimmers (C39, C41), most parts | question | D | (1) The library gives the trimmer's manufacturer as "EW Electronics", while SGC3S060NM is a Sprague-Goodman part number and the datasheet is Sprague-Goodman's.<br>(2) 29 of the 39 parts here have no LCSC number, so R-16 (JLC can place every part) cannot be checked from the sheet; the SMD trimmer and the WSON OPA817 are the likeliest gaps. | parts.csv; SGC3S drawing | Library: correct the manufacturer; add LCSC numbers or note which parts are consigned | open | | |
| FE-F18 | internal | Front End | difference amp (U6) | note | C | Before auto-zero, U6 can put up to ±67 mV of offset at OUT (±0.34 V at J1, 6.7 % FS), so the zero (REF) must reach at least ±70 mV around its nominal. Worst-case drift is ≤ 5.7 mV at OUT over ±25 °C (0.57 % FS at J1), i.e. more than half of R-07's ±1 % unless auto-zero repeats when the temperature changes. | values table; OPA695 p.5 | Comparison stage: REF range on Amp Bias; firmware: repeat auto-zero with temperature | open | | |

## Proposed fixes (2026-12-12, waiting for decisions)

Proposed at the user's request after the findings were presented. Nothing is changed yet. The numbers come from `fe_fix.py` (session scratch), using the models and assumptions above.

The proposals fall into three groups:
- **A:** sheet edits that do not depend on the subtractor decision (FE-F04).
- **B:** sheet edits that wait for that decision.
- **C:** requirement changes, comparison-stage items and library items.

### Group A: sheet edits, independent of FE-F04

| Finding | Change on this sheet | What it does | Library |
|---|---|---|---|
| FE-F01 + FE-F03 | **+IN bottom resistor (R48):** 100 kΩ → 101 kΩ 0.1 % 0603.<br>**−IN bottom resistor (R13):** stays 100 kΩ; add a 2 kΩ SMD cermet trimmer (rheostat: wiper tied to one end) between R13 pin 2 and COM.<br>R15/R34 and R51/R50 stay 499/249: their +0.20 % offsets the OPA695's typical −0.19 % loop loss. | **Ratios:** +IN divider 0.10000; −IN divider trimmable 0.09911–0.10089.<br>**Gain:** nominal −0.2004 with ideal amps, −0.2000 typical (FE-01).<br>**DC CMRR after the trim:** ≥ 60 dB at the trim temperature, because the trim nulls the resistor and OPA695 DC terms together. At 0 or 50 °C: about 50 dB worst with independent ±25 ppm/°C resistors, ≥ 60 dB if R12, R13, R47 and R48 track within about 10 ppm/°C.<br>**HF:** the trimmer sits at the COM end of the bottom leg, so the HF trim is unaffected. Above about 200 kHz the bottom leg is set by its capacitance (≈ 8.5 pF, 187 Ω at 100 MHz). R13's branch then carries about 0.2 % of the leg current, and the pot is 1 % of that branch. The pot's own RC (≈ 1 kΩ × 1 pF) only acts near 160 MHz, where the branch no longer matters.<br>**Placement:** the R13–pot point sits at about 1 % of the node voltage, ≤ 2 kΩ to COM. Keep R13 at the node and run a few mm of trace from its COM end to the pot, away from the divider node and the J1 traces. Leakage across the pot is harmless: 10 MΩ shifts the divider by about 0.0001 %.<br>**Trim order:** DC trim first, then C39. Turning the pot later without re-trimming C39 leaves a step of 0.9 × the pot change in the pulse response, around 186 kHz. | new rows: RES 101k 0.1 % 0603 (Stackpole RNCF0603BTE101K, to confirm); 2 kΩ SMD trimmer (Bourns TC33X class, to confirm) with footprint |
| FE-F03 alternatives to the pot | **(i) Select-on-test resistor:** R13 = 100 kΩ plus a 0402 0.1 % resistor at the same spot, fitted as 1.00 kΩ by default. Replace it with a value from 0 Ω to 2 kΩ after measuring each board's DC CM error. Same result as the pot, no moving part, but a solder rework per board.<br>**(ii) No DC trim:** R13 → 101 kΩ like R48. FE-06 at DC is then 42–46 dB guaranteed, about 57 dB typical. | Needed only for differential use with a large DC common mode.<br>**Single-ended use** (J1 pin 2 tied to −IN): the common mode is at most Vd/2 and scales with the signal. It shows up as a gain error, which the per-board calibration absorbs because it uses the same connection.<br>**J1-referred error at 34 V common mode:** 270 mV (42 dB) / 170 mV (46 dB) / 48 mV (57 dB) / 34 mV (60 dB) / 11 mV (70 dB, trimmed at 25 °C), i.e. 5.4 / 3.4 / 0.96 / 0.68 / 0.22 % FS. | (i) existing 0402 0.1 % rows; (ii) the 101k row only |
| FE-F09 + FE-F10 | **Top divider caps (C38, C40):** 0.8 pF 50 V → 0.9 pF ± 0.05 pF C0G rated ≥ 100 V (0402 if available, else 0603) | ≤ 49.5 V on a ≥ 100 V part.<br>Trimmer setting ≈ 4.05 pF nominal, 2.6–5.0 pF at the corners: inside 2.2–6.0 pF with margin at both ends.<br>Input ≈ 0.86 pF + pin.<br>Divider corner 186 kHz. | new row |
| FE-F11 | **Bulk capacitors:** one 10 µF X7R 0603 (GRM188Z71A106KA73D) +5V0AMP–COM and one −5V0AMP–COM, near U6, U11 and U12.<br>**Across the rails:** 10 nF X7R 0402 (GCM155R71E103KA37D) between +5V0AMP and −5V0AMP at U6. | Bulk as OPA817 p.20 and OPA695 p.27–28 ask, about 4–5 µF effective at 5 V.<br>No ferrite: a bead into 10 µF rings on a hot-plug (Q ≈ 2, about 45 % overshoot) and would make FE-F08 worse.<br>HF rail noise stays a comparison item. | existing rows |
| FE-F02 | Add a note with the per-board gain calibration procedure below | FE-05 holds after calibration: ≤ ±0.3 % worst over 0–50 °C, left by TCR and ZOL drift. Needs FE-05 restated (group C). | none |
| FE-F03 | Add a note with the DC CM trim procedure below, before the C39/C41 steps | | none |
| FE-F14 | Notes: J1 pin 2 becomes "COM (probe reference)" everywhere; "REF" is kept for the zero net only | | none |

### Group B: wait for the FE-F04 decision (apply if U6 stays)

| Finding | Change | What it does | Library |
|---|---|---|---|
| FE-F05 | **Across R50:** add 4.7 pF C0G 0402 ± 0.1 pF (GRM1555C1H4R7BA01D), lead compensation of U6's + input (C = 2 × (2 pF + layout)) | **Bandwidth:** −IN path 635–700 MHz (from 380–446); symmetric drive 660–690 MHz.<br>**Path mismatch:** 25–38 dB at 100 MHz, 22–34 dB at 300 MHz (from 12–14 and 3–5 dB).<br>**FE-03:** still just under 700 MHz, so re-split (group C).<br>**Risk:** U11 then sees about 1.6 pF through the capacitor. Check U11's step at J7 on the first board; 3.9 pF (existing row) is the fallback. | existing row |
| FE-F07 | No change; record as an accepted compromise (group C) | | |
| FE-F15 | Notes rewritten with the final numbers | | |

### Group C: decisions, comparison stage, library

| Finding | Proposal |
|---|---|
| FE-F04 | Decide whether R-15 / FE-06 at 100 and 300 MHz are firm.<br>**(1) Relax them** to what this topology gives (≈ 8 dB at 100 MHz, ≈ 0 dB at 300 MHz). That makes the probe barely differential at HF, so not recommended.<br>**(2) Replace U6 with a subtractor whose amplifiers see no common mode:**<br>(2a) a fully differential amplifier used single-ended with Vocm = REF. It needs a part rated for ±5 V (e.g. the LMH6552 family); its HF CMRR and input range must be checked from its datasheet. One stage, so bandwidth is similar to now.<br>(2b) an extra OPA695 inverter on the −IN leg, with U6 as an inverting summer and a trimmed RC lag in the +IN leg. CMRR comes from path matching (estimated ≈ 36 dB at 100 MHz, ≈ 17 dB at 300 MHz), but three stages take the bandwidth to ≈ 500 MHz, below the 572 MHz that R-13 needs.<br>**Recommended:** (2a) as a separate design study before the PCB update. It would supersede the group B items. |
| FE-F02 | FE-05 → "±0.5 % after the per-board front-end calibration, 0–50 °C". The head stores G_FE and the scope end applies it (comparison stage / firmware). |
| FE-F05 | FE-03 700 → 600 MHz. With Switch 1500 MHz and E-O 700 MHz the TCA is then 436 MHz, which meets R-13's 425 MHz; the FE share R-13 needs is 572 MHz. With the lead capacitor the sheet gives ≈ 660–690 MHz, so the TCA would be ≈ 464 MHz. |
| FE-F06 | R-04 → +20 / −34 V guaranteed per input pin at ±5.0 V rails (−39 V typical). Nothing on this sheet can widen it. |
| FE-F07, FE-F13 | Add to the accepted compromises:<br>• U6's inverting input carries up to 12.8 mA while an input is beyond about ±34 V and REF > 1.2 V;<br>• the gain above 200 kHz moves ≤ 0.6 % against DC over 0–50 °C after a 25 °C trim. |
| FE-F08 | Comparison stage: ±5V0AMP must ramp at ≤ 1 V/µs where they are switched (soft-start there).<br>Local fallback, only if the source is fast: 1 Ω + 22 µF per rail (τ 22 µs, ≤ 0.23 V/µs). It costs 75 mV of rail and 0.76 V of common-mode range at J1. |
| FE-F12 | If J1 is a user connector: a 3-pin 2.54 mm header on the same footprint rated ≥ 100 mating cycles (part to choose). If the leads stay fitted: no change. |
| FE-F16 | Comparison / Gate B: rename +2V50REF → +3V00REF on every sheet. |
| FE-F17 | Library:<br>• confirm the trimmer's maker (rows SGC3S060NM and SGC3S300NM say EW Electronics, with footprint EWELECTRONICS_SGC3S; the datasheet on file is Sprague-Goodman's);<br>• add LCSC numbers, or mark the parts JLC cannot place as consigned. |
| FE-F18 | Comparison stage: Amp Bias must give REF ≥ nominal ± 70 mV.<br>Firmware: re-run auto-zero when the head temperature moves by more than 5 °C (≤ 1.1 mV at OUT, 0.11 % FS, between zeros). |

### Decisions (user, 2026-12-12)

- **FE-F01 + FE-F03:** fix with the trimmer pot. R48 → 101 kΩ; 2 kΩ trimmer in series with R13 at its COM end. Chosen over select-on-test and no trim.
- **FE-F09 + FE-F10:** fix. C38, C40 → 0.9 pF ± 0.05 pF 100 V C0G 0402 (Murata GRM1555C2AR90WA01D).
- **FE-F11** (supply bulk) and the notes rewrite (FE-F14, FE-F15 and the procedure notes): not now. They stay open. Until the notes are rewritten they still describe 100 k and 0.8 pF.
- **FE-F04:** design study first, as a separate task after this sheet: a fully differential amp used single-ended in place of U6. Group B (FE-F05 lead capacitor) and FE-F07 wait for it.
- Group C items stay open for Gate B and the comparison stage.

### Procedures for the notes

**DC CM trim (FE-F03), before the C39/C41 steps:**
1. Tie +IN and −IN together.
2. Apply +10 V, then −10 V, against J1 pin 2.
3. Read U6_OUT at J6 with a DMM.
4. Turn the trimmer until both readings agree within 0.4 mV. That is 80 dB at the trim; 4 mV would be 60 dB.

**Front-end gain calibration (FE-F02), after the trims:**
1. Warm up 10 min, relay in normal position, REF at its working code.
2. Tie J1 pin 2 to −IN. Apply +4.000 V, then −4.000 V, to +IN from a calibrator, or from a supply read with a 6½-digit DMM.
3. Read U6_OUT at J6 with the DMM, unterminated (953 Ω into 10 MΩ: −0.01 %).
4. Compute G_FE = −(U6(+4 V) − U6(−4 V))/8 V. Store it, times 10k/(10k + 49.9) if the bleed R38 returns to COM.
5. Repeat with +IN tied to pin 2 and −IN driven. The two gains should agree within 0.05 % if the DC trim is right.

## Fixes made

| Finding | Change | Commit | Verified (netlist before/after) |
|---|---|---|---|
| FE-F01, FE-F03 | **R48:** 100 kΩ → 101 kΩ (ERA-3AEB1013V).<br>**R66 (new):** 2 kΩ TC33X-2-202E between R13 pin 2 and COM, wiper on end 1. R66 is placed below R13; its labels sit right of the wiper loop. | 0ff011e (library c3520a0) | Netlist: new net R13.2–R66.3; COM gains R66.1, R66.2 and loses R13.2; nothing else. Other streams byte-identical, old UniqueIDs kept, none duplicated, 1249 → 1275 records. Drawn and checked. |
| FE-F09, FE-F10 | **C38, C40:** 0.8 pF 50 V 0402 → 0.9 pF ± 0.05 pF 100 V C0G 0201 (GRM0335C2AR90WA01J, LCSC C1517582). Symbol CAP,NPOL (draws the same), footprint CAPC1005X06N → CAPC0603X03N. | cef57e4 (library c21bf04) | Netlist unchanged. Only the two parts' text records changed; other streams byte-identical. |

**Open after the fixes:**
- **R66 footprint:** BOURNS_TC33X-2 is named in the library row but not built. Build it before Update PCB, from Bourns' TC33X-2 land pattern: pad 2 (wiper) 1.6 × 1.5 mm at (0, +1.45); pads 1 and 3 1.2 × 1.2 mm at (∓1.0, −1.8).
- **101 kΩ part:** ERA-3AEB1013V's existence and an LCSC source are still to confirm (the series sells 102 kΩ as ERA3AEB1023V).
- **PCB:** C38/C40 move to 0201 pads and R66 is new; both arrive with the Update PCB after the review.
- **TC33 cautions (datasheet p.2):** no aqueous cleaning, care with flux.

## The sheet after the fixes (cef57e4)

| Quantity | Before | After |
|---|---|---|
| +IN divider ratio R48/(R47+R48) | 0.099108 | 101k/1010k = 0.100000 (±0.18 %) |
| −IN divider ratio | 0.099108 fixed | (100k + R66)/(1009k + R66). R66 runs from 40 Ω (2 % of its value) to 2 kΩ ± 25 %, so the ratio is adjustable from −0.85 % to between +0.45 % and +1.3 % about 0.1000. |
| Nominal gain J1 → U6_OUT (ideal amps, legs matched) | −0.19861 (−0.69 %) | −0.2004 (+0.20 %); typical −0.2000 with the OPA695's −0.19 % loop loss |
| Worst-case gain error (no calibration) | −2.7 % to −0.07 % | −1.8 % to +0.8 %: +0.20 nominal, 0 to −1.35 ZOL, ±0.62 tolerances and TCR, −0.03 followers. FE-05 still needs FE-F02; R16 into the 10 kΩ bleed adds −0.50 % if the bleed returns to COM. |
| DC CMRR | 42–46 dB worst, ≈ 57 dB typical | ≥ 60–70 dB at the trim temperature; about 50 dB worst at 0 or 50 °C with independent ±25 ppm/°C resistors (R66 adds ±250 ppm/°C on ≈ 1 % of the leg: negligible) |
| Top cap voltage at ±50 V unpowered | 49.5 V on 50 V | 49.5 V on 100 V |
| Trimmer setting needed | ≈ 3.2 pF (0.9–4.6 pF) | ≈ 3.8 pF (2.3–4.7 pF); 0201 parasitic across the cap ≈ 0.02 pF |
| Input capacitance (each input to COM) | ≈ 0.77 pF + pin | ≈ 0.83 pF + pin ≈ 1.1–1.2 pF |
| Input resistance | 1.009 MΩ both | +IN 1.010 MΩ, −IN 1.009–1.011 MΩ |
| Divider corner | 207 kHz | ≈ 190 kHz |
| Common-mode range at J1 (guaranteed, ±5.0 V rails) | +20.2 / −34.3 V | +20.0 / −34.0 V (exact 10:1 divider; typical +27 / −39 V) |

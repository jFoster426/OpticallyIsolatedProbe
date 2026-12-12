# Switch - internal review (TCA, review 2026-12-11_bfa5fe6)

Reviewed: 2026-12-12 | Sheet as of commit bfa5fe6 (`New Prototype/TCA/Switch.SchDoc` unchanged at f491712); after fixes: a9eef03 (sheet commits dee3400, d2a0d08, a9eef03; library ComponentLibrary d07e938; watch list 7b0fc90)

Inputs used: input pack (`input/`: pictures, parts, pins, nets, ports, datasheets.md), the sheet's own SchDoc (netlist and parameters, read with the altium-files toolkit), datasheets IM03GR (TE IM Relay, Rev. 0116), NTE4153NT1G (onsemi NTA4153N/D Rev. 8), PMEG2010AEBF (Nexperia, 1 Oct 2022), and the IM03GR line of `reviews/datasheets/index.csv`; requirements sections Board (R-01 to R-16), Interfaces, States and safety, Switch (SW-01, SW-02), Accepted compromises; watch-list rows for this sheet: 0 (no row names Switch). For the fixes: the ComponentLibrary rows of the parts involved. To choose a free designator for the new capacitor, the designator texts (C numbers only) of the TCA sheets and the designator list of TCA.PcbDoc, read by script.

Not used: other sheets, `findings.md`, other black boxes, `review.md` beyond this sheet's table row, `mechanical-checks.md`.
- **Requirements lines seen but not used:** a keyword search of `requirements.md` printed three lines from outside the allowed sections: the Calibration job line, CAL-01 and one Open-questions row. None of them is used here.
- **Watch-list text seen but not used:** printing the watch list's header also showed the first 200 characters of two rows for other sheets (Connectors/Amp Bias). Not used here.
- **Memory notes seen but not used:** this window ran from another project folder, and that project's memory index (loaded automatically) holds notes about the TCA design from earlier sessions. None of them is used here; every statement below comes from the inputs listed above.

**After the fixes** the sheet has six parts:
- decoupling capacitor (C49), new;
- gate resistor (R30), now 1 kΩ 1 % (was 0.1 %);
- gate pull-down (R31), now 10 kΩ 1 % (was 5 %);
- calibration relay (K1), relay driver (Q1) and flyback diode (D3), unchanged.

The input pack still shows the sheet before the fixes. The tables below give the values after the fixes; where a number changed, the old one is noted.

## Job

The sheet chooses what reaches the E-O Converter. In normal use the calibration relay (K1) is unpowered and connects the Front End output (IN) straight to OUT. When the head MCU drives COIL high, the relay connects the calibration level (CAL) to OUT instead, so the link from the E-O input onwards can be calibrated. A low-side FET switches the relay coil from +5V0AMP, and a Schottky diode catches the coil's flyback.

This matches the job in the requirements ("route either the Front End output (normal) or the calibration source (CAL) to the E-O Converter").

Requirements that apply: SW-01, SW-02; the board rows that touch this path: R-06 and R-07 (accuracy of the path), R-08 (OUT behaviour while switching), R-10 (coil draw), R-11 (0–50 °C), R-13 (bandwidth share), R-14 (noise share), R-16 (buildable); States and safety (relay default); Interfaces (GPIO0 = relay coil); Accepted compromise on K1's unused pole.

## Signal path

1. **Coil drive.** COIL (port from Connectors; GPIO0 of the head MCU per Interfaces) → gate resistor (R30, 1 kΩ 1 %; 0.1 % before SW-04) → gate of the relay driver (Q1, NTE4153N). The gate pull-down (R31, 10 kΩ 1 %; 5 % before SW-05) goes to COM. The driver's source is on COM; its drain drives coil − (K1 pin 8).
2. **Relay coil.** Coil + (K1 pin 1) is on +5V0AMP. The flyback diode (D3, PMEG2010AEB) has its anode on the drain and its cathode on +5V0AMP. Since SW-03, a decoupling capacitor (C49, 100 nF X7R) runs from coil + to COM, with a sheet note to place it next to K1 pin 1.
3. **Signal pole (pole B of K1).** Common, pin 6 → OUT (to the E-O Converter). NC, pin 7 ← IN (from the Front End). NO, pin 5 ← CAL (from Calibration).
4. **Unused pole (pole A of K1).** Pins 2, 3 and 4 are open (accepted compromise, Gate A 2026-12-11).

No other parts, notes or test points are on the sheet.

## Pin table

| Part | Pin | Name | Net | Datasheet requires | OK | Ref |
|---|---|---|---|---|---|---|
| calibration relay (K1) | 1 | COILP | +5V0AMP | coil +; monostable drawing marks + on pin 1 (IM p.2, "Terminal assignment"). Rated 5 V for coil code 03 (p.1) | ✓ | |
| calibration relay (K1) | 8 | COILN | NetD3_2 (driver drain) | coil − (p.2) | ✓ | |
| calibration relay (K1) | 6 | C | OUT | pole B common; at rest closed to pin 7 (p.2 drawing) | ✓ | |
| calibration relay (K1) | 7 | NC | IN | pole B rest contact. Rest = probe input, as SW-02 asks | ✓ | |
| calibration relay (K1) | 5 | NO | CAL | pole B operate contact | ✓ | |
| calibration relay (K1) | 3 | C | open | pole A common; unused on purpose (accepted compromise) | ✓ | |
| calibration relay (K1) | 2 | NC | open | pole A rest contact; unused | ✓ | |
| calibration relay (K1) | 4 | NO | open | pole A operate contact; unused | ✓ | |
| relay driver (Q1) | 1 | G | gate node (R30, R31) | gate; VGS ±6 V max (NTE4153N p.1); VGS(th) 0.45–1.1 V (p.2); ESD-protected gate | ✓ | |
| relay driver (Q1) | 2 | S | COM | source (SC-89 pinout 1 G, 2 S, 3 D, p.1) | ✓ | |
| relay driver (Q1) | 3 | D | NetD3_2 | drain; VDSS 20 V (p.1) | ✓ | |
| flyback diode (D3) | 1 | K | +5V0AMP | cathode (PMEG p.1 pinning). Clamps coil − at +5V0AMP + VF | ✓ | |
| flyback diode (D3) | 2 | A | NetD3_2 | anode | ✓ | |
| gate resistor (R30) | 1, 2 | | COIL / gate node | | ✓ | |
| gate pull-down (R31) | 1, 2 | | gate node / COM | | ✓ | |
| decoupling capacitor (C49), added by SW-03 | 2 / 1 | | +5V0AMP / COM | 100 nF X7R 50 V 0402 (Murata GRM155R71H104KE14D); 50 V rating on a 5 V rail | ✓ | |

**Symbol against the part:**
- **Relay (K1).** IM03GR decodes as IM, coil code 03 (5 V standard monostable), standard performance, G = SMT gull wing, R = reel (p.4 product code). The datasheet covers that variant. All eight pin numbers and the + / − coil marks on the symbol (+ next to pin 1, − next to pin 8) match the p.2 drawing.
- **Driver (Q1).** NTE4153NT1G is the SC-89 type and is active; only NTA4153NT1 is discontinued (p.4).
- **Diode (D3).** PMEG2010AEB, SOD-523: pin 1 = K, pin 2 = A (p.1).

## Values worked out again

Supply assumption: +5V0AMP is 5.0 V ±5 % (4.75–5.25 V). This is assumed from the net name; the black box states it as the range this sheet needs. Coil copper tempco +0.393 %/K. Q1 RDS(on) ≤ 0.36 Ω, which is 275 mΩ max at VGS 2.5 V (p.2) × 1.3 for 50 °C.

| Quantity | Formula and numbers | Result | Worst case (tolerance, 0–50 °C) | Requirement | OK |
|---|---|---|---|---|---|
| Coil resistance | 178 Ω ±10 % at 23 °C (IM p.1) × (1 + 0.00393 (T − 23)) | 178 Ω | 145.7 Ω (0 °C, −10 %) to 216.6 Ω (50 °C, +10 %) | | ✓ |
| Coil current, relay on | V / (R_coil + RDS(on)) | 28.0 mA | 21.9 mA (4.75 V, 216.6 Ω) to 35.9 mA (5.25 V, 145.7 Ω) | R-10: only while calibrating | ✓ |
| Coil power | I² R_coil | 140 mW | 104–188 mW. Umax at 0 A contact current is about 2.4 × Unom = 12 V at 0 °C and about 2.0 × Unom = 10 V at 50 °C (p.1 graph), far above 5.25 V | | ✓ |
| Must-operate voltage | 3.75 V at 23 °C (p.1 table); p.1 graph: about 0.69 × Unom at 0 °C, 0.83 × at 50 °C. Copper scaling gives 3.41 V and 4.15 V, the same | 3.75 V | 4.15 V at 50 °C, cold coil. Hot coil: 188 mW is not reached at 50 °C. There P = 5.25²/177.2 = 156 mW, × 150 K/W (p.2 Rth) = 23 K, so the coil is at 73 °C and needs 4.49 V (graph about 0.9 × Unom). The hot-coil case is re-operating right after a long energised spell | Must pull in at 0–50 °C (R-11) | ✓ margin 0.60 V cold, 0.25 V hot at 4.75 V |
| Voltage at the coil when on | +5V0AMP − I × RDS(on) = 5.0 − 0.028 × 0.36 | 4.99 V | ≥ 4.75 − 0.036 × 0.36 = 4.74 V | ≥ 4.49 V (row above) | ✓ |
| Release | Urel ≥ 0.50 V at 23 °C (p.1), about 0.1 × Unom over 0–50 °C (graph). Off-state coil voltage = Q1 IDSS × R_coil ≤ 100 nA (p.2, at 16 V) × 216.6 Ω | 22 µV | 22 µV ≪ 0.5 V | relay must drop out | ✓ |
| Gate divider | R31 / (R30 + R31), both ±1 % after SW-04/SW-05 (was R31 ±5 %, R30 ±0.1 %: 0.9048–0.9130) | 0.909 | 0.9074 to 0.9107 | | ✓ |
| Gate voltage, COIL high | 3.3 V × 0.909; at a pessimistic VOH of 2.9 V: 2.9 × 0.9074 | 3.00 V | ≥ 2.63 V, above 2.5 V where RDS(on) ≤ 275 mΩ is specified (p.2) | Interfaces: GPIO0 drives the coil. 3.3 V logic assumed | ✓ |
| COIL high needed | VGS ≥ 1.85 V: RDS(on) ≤ 0.7 Ω is specified at 1.8 V (p.2); VGS(th) rises 2.15 mV/K, so 0 °C adds 54 mV. 1.85 / 0.9074 | | COIL ≥ 2.04 V | | ✓ with 3.3 V logic |
| COIL low needed | Q1 stays below threshold: VGS(th) min 0.45 V − 2.15 mV/K × 25 K = 0.396 V at 50 °C (p.2). 0.396 / 0.9107 | | COIL ≤ 0.43 V. At threshold ID = 250 µA, far below the coil's hold current (0.5 V / 216.6 Ω = 2.3 mA) | | ✓ with CMOS VOL |
| Largest pull-up on COIL that keeps Q1 off (MCU in reset, pin high-Z) | 3.3 × R31 / (R30 + R31 + Rpu) ≤ 0.396 V, with R31 = 10.1 kΩ and R30 = 0.99 kΩ | | Rpu ≥ 73 kΩ to 3.3 V (81 kΩ to 3.6 V); was 76 kΩ with the 5 % R31 | States: relay at rest at power-up | assumption on ProbeControl (black box) |
| Load on GPIO0 when high | 3.3 V / (R30 + R31) | 0.30 mA | 0.297–0.303 mA | | ✓ |
| Gate RC | (R30 ∥ R31) × CISS = 909 Ω × 110 pF (p.2) | 0.1 µs | | | ✓ |
| Gate leakage error | IGSS ≤ 1 µA at 4.5 V (p.2) × 909 Ω | ≤ 0.9 mV | | | ✓ |
| Flyback clamp | drain peak = +5V0AMP + VF(D3 at 36 mA). VF ≤ 190 mV at 10 mA, ≤ 290 mV at 100 mA (PMEG p.3) | 5.2 V | ≤ 5.25 + 0.29 = 5.54 V | VDSS 20 V (Q1 p.1) | ✓ |
| D3 reverse leakage while the relay is on | VR ≈ 5 V. Fig. 2 (p.3): about 0.15 mA typ at 25 °C, about 6 mA typ at 85 °C. Log interpolation gives 0.70 mA typ at 50 °C. Table max/typ ratio 0.6/0.17 = 3.5 | 0.15 mA | ≤ 2.5 mA at 50 °C (estimate) | R-10: only while calibrating | ✓ |
| Total +5V0AMP draw, relay on | coil + D3 leakage | 28.2 mA | 21.9–38.4 mA | R-10 | ✓ (calibration only) |
| Q1 dissipation | (38.4 mA)² × 0.36 Ω | | ≤ 0.53 mW vs 300 mW (p.1) | | ✓ |
| D3 dissipation, relay on | 5.25 V × 2.5 mA = 13 mW; × 400 K/W (p.2) = 5 K rise. No thermal runaway | | 13 mW | | ✓ |
| Switch-over time to CAL | operate ≤ 3 ms + bounce ≤ 5 ms (IM p.1) | 1 ms + 1 ms typ | ≤ 8 ms | firmware waits | ✓ (black box) |
| Switch-over time back to IN | release with diode in parallel ≤ 5 ms + bounce ≤ 5 ms (p.1). Schottky clamp = the slow "with diode" case | 3 ms + 1 ms typ | ≤ 10 ms | firmware waits | ✓ (black box) |
| Gain difference, CAL path vs IN path | each path uses its own contact (5–6 or 7–6). Contact R < 50 mΩ initial (p.1). Error ≤ R_contact / (R_s + R_load) | | ≤ 0.05 % into 50 Ω + 50 Ω; ≤ 0.005 % into ≥ 1 kΩ | R-06 ±1 % | ✓ |
| Offset in the path | thermoelectric potential < 10 µV (p.1); leakage through ≥ 1 GΩ open-contact insulation (p.2) at ≤ 5 V is ≤ 5 nA, × R_s ≤ 50 Ω = 0.25 µV | | ≤ 10 µV. 0.002 % of a 0.5 V full scale; the real OUT full scale is not known on this sheet | R-07 ±1 % FS | ✓ |

R30 was a 0.1 % thin-film part. Nothing on this sheet needs better than 5 %: the divider must only give ≥ 2.04 V and ≤ 0.43 V at the logic levels (SW-04). Both gate resistors are now 1 % rows that carry LCSC numbers.

The decoupling capacitor (C49) is 100 nF on +5V0AMP. A 50 V X7R part at 5 V bias keeps most of its value, and nothing here depends on the exact value.

## Ratings and states

| Part | State | Sees | Limit (page) | OK |
|---|---|---|---|---|
| relay driver (Q1) | normal, COIL 0–3.3 V | VGS 0–3.01 V | ±6 V (p.1) | ✓ |
| relay driver (Q1) | COIL driven up to ±6.59 V (6 / 0.9107) | VGS ±6.0 V | ±6 V (p.1); gate ESD-protected, R30 limits the current | ✓ survives COIL within ±6.5 V |
| relay driver (Q1) | turn-off | VDS ≤ 5.54 V (D3 clamp) | 20 V (p.1) | ✓ |
| relay driver (Q1) | on | ID ≤ 38.4 mA, 0.53 mW | 915 mA, 300 mW (p.1) | ✓ |
| flyback diode (D3) | relay on | VR ≤ 5.25 V | 20 V (p.2) | ✓ |
| flyback diode (D3) | turn-off | IF ≤ 36 mA for a few ms | IF 1 A, IFRM 3.5 A (p.2) | ✓ |
| calibration relay (K1) | coil on | 4.74–5.25 V | Umax ≥ 10 V at 0–50 °C (p.1 graph) | ✓ |
| calibration relay (K1) | contacts, any state | signal levels of a few volts and mA | 2 A, 220 VDC, 60 W (p.1); minimum switching voltage 100 µV (p.1) | ✓ |
| whole sheet | power-up, rails in any order | Coil off until COIL is high and +5V0AMP is up. COIL high with +5V0AMP down: Q1 on, no coil current. +5V0AMP up with COIL low or open: R31 holds Q1 off. OUT stays on IN throughout | | ✓ SW-02 |
| whole sheet | power-down | coil current (if on) decays through D3; relay returns to rest (IN) | | ✓ |
| whole sheet | MCU in reset, GPIO0 high-Z | R31 holds the gate at COM: relay at rest | needs no pull-up < 73 kΩ on GPIO0 (row above) | ✓ (black-box assumption) |
| whole sheet | TCA unpowered, COIL driven high | GPIO0 sees 11 kΩ to COM, 0.3 mA; no path into any rail (Q1 gate only) | | ✓ |
| whole sheet | TCA unpowered, IN/CAL/OUT driven | relay at rest: IN connected to OUT through the contact, CAL open. The sheet adds no clamp and no path to a rail | | ✓ (neighbours' clamps are theirs) |
| whole sheet | change-over (each calibration) | OUT is open while the contact moves: break-before-make form C, then bounce up to 5 ms (p.1). The E-O input is undriven for up to about 8–10 ms | R-08 depends on the E-O input having a DC path | **SW-01** |
| whole sheet | input overload on IN | passes to OUT unchanged | contacts 220 VDC | ✓ (overload limits are the neighbours') |

## Dynamics

No amplifiers on this sheet: no stability, slew or gain checks apply. The relay's RF behaviour is all that matters.

**What the datasheet gives (IM p.2, 50 Ω):**

| | 100 MHz | 900 MHz |
|---|---|---|
| Insertion loss | 0.03 dB | 0.33 dB |
| VSWR | 1.06 | 1.49 |
| Isolation | 37.0 dB | 18.8 dB |

Capacitance: ≤ 1 pF between open contacts, ≤ 2 pF contact to coil, ≤ 2 pF between adjacent contacts. There is no data above 900 MHz.

**Lumped model from the 900 MHz VSWR:**
- |Γ| = 0.49 / 2.49 = 0.197, so x = 2|Γ|/√(1 − |Γ|²) = 0.401.
- As a shunt capacitance: C = x / (2π f Z0) = 1.42 pF. As a series inductance: L = x Z0 / (2π f) = 3.55 nH. The relay is a mix of both; either bound is used below.
- Mismatch loss at 900 MHz is 0.17 dB, so 0.16 dB of the 0.33 dB is dissipation and leakage.

**SW-01 (≥ 1500 MHz):**
- **In 50 Ω, doubly terminated** (the datasheet's case):
  - Mismatch at 1.5 GHz: x = 0.67, so 0.46 dB.
  - Dissipation, scaled with f: 0.26 dB.
  - Total about −0.7 dB at 1.5 GHz. The lumped model alone reaches −3 dB at 4.5 GHz.
  - SW-01 is met only by extrapolation. Resonances of the package above 900 MHz are unknown (SW-02).
- **With a series-terminated source driving a high-impedance load,** the relay's shunt capacitance, the pads and the load form one pole: f = 1 / (2π R_s C_total). For 1.5 GHz, R_s × C_total must be ≤ 106 ps, which means C_total ≤ 2.1 pF at R_s = 50 Ω or ≤ 4.2 pF at 25 Ω. The relay alone is about 1.4 pF equivalent, plus ≤ 1 pF to the open contact's net. Whether SW-01 holds then depends on the Front End's output impedance and the E-O input's capacitance (SW-02, for the comparison stage).
- **R-13 (425 MHz share):** the relay's own loss is about 0.07 dB in 50 Ω (0.33 dB × (425/900)²). With a 50 Ω source into a high-impedance load it is 0.15 dB for 1.4 pF, 0.43 dB for 2.4 pF and 0.81 dB for 3.4 pF total.

**Isolation and crosstalk:**
- **At rest,** CAL couples into OUT through ≤ 1 pF (37 dB isolation at 100 MHz, 18.8 dB at 900 MHz). CAL is a DC level in normal use, so this matters only if CAL changes while the relay is at rest (black-box assumption).
- **While calibrating,** IN couples into OUT the same way. At DC the leak is negligible (≥ 1 GΩ). A fast signal at the probe input during calibration leaks in at those levels.
- **Unused pole.** Leaving pole A open (accepted compromise) is also the better choice for bandwidth: a floating pole puts no extra shunt capacitance to COM on the signal pole. Tying it to COM would add up to 2 pF (adjacent contacts).

**Noise:**
- The contacts add nothing measurable: 50 mΩ gives 0.03 nV/√Hz.
- **Coupling from +5V0AMP.** In normal use the coil sits at +5V0AMP potential at both ends. Pin 1 is on the rail; pin 8 connects to it through the coil and D3's 19–25 pF (PMEG p.3). The coil has ≤ 2 pF to the contacts (IM p.2). High-frequency noise on +5V0AMP therefore reaches OUT, attenuated by 2π f × 2 pF × R_s:

  | Frequency | Coupling (R_s = 50 Ω) |
  |---|---|
  | 10 MHz | −44 dB |
  | 100 MHz | −24 dB |
  | 425 MHz | about −12 dB |

  Before the fix the sheet had no decoupling at the coil (SW-03).

  **After SW-03:** the decoupling capacitor (C49) holds coil + at COM through its ESL and via, about 1 nH: 0.6 Ω at 100 MHz, 2.7 Ω at 425 MHz. Assume at least 5 nH of rail track to the next capacitor on +5V0AMP (3.1 Ω and 13 Ω). The rail noise at the coil then drops to about 0.17 of its value, −15.5 dB. Coupling into OUT becomes about −40 dB at 100 MHz and −27 dB at 425 MHz (50 Ω source). Coil − follows through D3's 19–25 pF and Q1's 16 pF COSS. With less track inductance the gain is smaller; the PCB stage should place C49 at K1 pin 1 with its own via to COM.

**Switching transients.**
- **COIL.** COIL edges reach the drain only through Q1's CRSS (12 pF, p.2); the drain is tied to +5V0AMP through the coil and D3, so nothing reaches the signal contacts except through the ≤ 2 pF above.
- **Turn-off.** The coil current moves into D3 and circulates locally, so the rail sees a ≤ 36 mA step down.
- **Turn-on.** The current ramps with the coil's L/R. The inductance is not given in the datasheet.

## Notes and names checked

| Text on the sheet | What the parts give | OK |
|---|---|---|
| Title "Switch" | the sheet's job | ✓ |
| K1 comment "RELAY,DPDT,5V,IM03GR" | 2 form C (p.1), coil code 03 = 5 V (p.1) | ✓ |
| K1 coil marks "+" (by pin 1), "−" (by pin 8) | p.2: + on pin 1, − on pin 8 | ✓ |
| R30 "1k,0.1%,0.063W,0402" (before SW-04); now "1k,1%,0.063W,0402" | was RT0402BRE071KL (B = 0.1 %); now CRCW04021K00FKED (F = 1 %), 1 kΩ, 0402 | ✓ |
| R31 "10k,5%,0.063W,0402" (before SW-05); now "10k,1%,0.063W,0402" | was RMCF0402JT10K0 (J = 5 %); now CRCW040210K0FKED (F = 1 %), 10 kΩ | ✓ |
| C49 "100nF,10%,50V,X7R,0402" and the note "Place next to K1 pin 1" (added by SW-03) | GRM155R71H104KE14D: 100 nF ±10 %, 50 V, X7R, 0402; C49 is wired to K1 pin 1's net | ✓ |
| Q1 and D3 comments (= part number) | NTE4153NT1G, PMEG2010AEBF | ✓ |
| Power port +5V0AMP on the coil | 5 V coil | ✓ (if the rail is 5 V ±5 %) |
| Ports IN, OUT, CAL, COIL | IN at the rest contact, OUT at the common, CAL at the operate contact, COIL on the driver gate | ✓ |
| Port directions: IN, CAL, COIL input; OUT output | as used | ✓ |

## Omit/DNP parts

None on this sheet.

## Test access

There are no test points or taps on this sheet. How each function can be checked:
- **Coil drive.** Probe the driver drain on D3's anode pad (net NetD3_2): 5 V at rest, about 0 V when energised.
- **Relay position.** Seen through the link: OUT follows IN or CAL.
- **SW-01 bandwidth.** Cannot be measured on its own on the board: it shows only as part of the whole TCA response. Whether taps elsewhere bracket the relay is not visible from this sheet.

This is adequate for a two-state switch. No finding.

## Watch-list items

| Item | Result |
|---|---|
| (none for Switch) | |

## Findings

| ID | Stage | Sheet | Part(s) | Type | Sev | Finding | Evidence | Proposed fix | Status | Decision | Commit |
|---|---|---|---|---|---|---|---|---|---|---|---|
| SW-01 | internal | Switch | calibration relay (K1); OUT | question | A (only if the E-O input has no DC path; otherwise not a problem) | Every change-over leaves OUT undriven. The relay is break-before-make (form C): to CAL, operate ≤ 3 ms then bounce ≤ 5 ms; back to IN, release ≤ 5 ms (with D3) then bounce ≤ 5 ms. Nothing on this sheet holds OUT, so the E-O Converter's input floats for up to 8–10 ms, several times during bounce. If that input has no DC path to a defined level, bias current drifts it toward a rail and the laser drive is undefined, which puts R-08 at stake. | IM p.1 (operate, release, bounce), p.2 drawing; pins.csv: OUT has only K1.6 on this sheet | No change on this sheet. (1) Comparison stage: confirm from the E-O Converter's black box that its input has a DC path (resistor to COM or a termination) and that the laser stays within R-08 with that input open. (2) First board: toggle COIL about 10 times while watching the laser current monitor (LD_MON) or the receiver output; no excursion past full scale during the change-over. (3) Fallback, only if (1) finds no DC path: add a resistor to COM at the E-O input, there rather than here. On this sheet it would load both IN and CAL and change the OUT interface. | open | user 2026-12-12: probably fine; no change on this sheet. Settle in the comparison stage (E-O input DC path) and on the first board (toggle COIL, watch LD_MON) | |
| SW-02 | internal | Switch | calibration relay (K1) | risk | C | SW-01 (≥ 1500 MHz) is not shown by the relay datasheet: its RF data stops at 900 MHz (0.33 dB, VSWR 1.49, in 50 Ω). Extrapolating a lumped model gives about −0.7 dB at 1.5 GHz in 50 Ω. With a series-terminated source into a high-impedance load, though, the path is one pole set by R_s × C_total. It meets 1.5 GHz only if C_total ≤ 2.1 pF at 50 Ω (≤ 4.2 pF at 25 Ω), and the relay alone is about 1.4 pF plus ≤ 1 pF to the open contact. | IM p.2; Dynamics above | No change on this sheet. (1) Comparison stage: check the Front End's output impedance and the E-O input capacitance against R_s × C_total ≤ 106 ps. (2) Watch-list row (needs the user's OK): "First board: measure the TCA response with the relay in both positions; SW-01 rests on extrapolation above 900 MHz." (3) Fallback, only if the bench shows a problem: an RF-specified relay with data past 1.5 GHz. That means a new part, footprint and library row. | open | user 2026-12-12: no change on this sheet; comparison stage checks R_s × C_total; watch-list row added | 7b0fc90 (watch list) |
| SW-03 | internal | Switch | calibration relay (K1), flyback diode (D3) | risk | C | In normal use the relay coil sits at +5V0AMP potential at both ends, with ≤ 2 pF to the signal contacts. High-frequency noise on +5V0AMP couples into OUT: with a 50 Ω source −44 dB at 10 MHz, −24 dB at 100 MHz, about −12 dB at 425 MHz. The sheet has no decoupling at the coil, so the coil's AC potential is whatever the rail trace has at the relay. | IM p.2 (contact to coil ≤ 2 pF); PMEG p.3 (Cd 19–25 pF); Dynamics above | Add a 100 nF capacitor from K1 pin 1 (+5V0AMP) to COM, placed next to the relay: library row "CAP,Cer,100nF,10%,50V,X7R,0402" (Murata GRM155R71H104KE14D, LCSC C77020). Through its ESL and via (about 1 nH) it puts the coil end at COM: 0.6 Ω at 100 MHz, 2.7 Ω at 425 MHz. Against ≥ 5 nH of rail track to the next capacitor (3.1 Ω at 100 MHz, 13 Ω at 425 MHz), that cuts the coupling by about 15 dB at both frequencies. Pin 8 follows through D3's 19–25 pF and Q1's 16 pF COSS. Adds 100 nF to +5V0AMP and one part with an LCSC number. | fixed | user 2026-12-12: fix | dee3400 |
| SW-04 | internal | Switch | gate resistor (R30) | note | D | The gate resistor is a 0.1 % thin-film part (RT0402BRE071KL), and its library row has no LCSC number. Any 1 kΩ 1–5 % part works: the divider only has to give ≥ 2.04 V and ≤ 0.43 V. | parts.csv; Values above; Components.csv row "RES,1k,0.1%,0.063W,0402" | Swap R30 to the library row "RES,1k,1%,0.063W,0402" (Vishay CRCW04021K00FKED, LCSC C71623). Keep R30's UniqueID so its PCB placement stays, and check its pin ends after the swap. The divider becomes 0.9039–0.9138 (0.9074–0.9107 with R31 at 1 %, see SW-05). Thresholds stay at COIL high ≥ 2.05 V and low ≤ 0.43 V. This changes a part number, so it needs the user's OK. | fixed | user 2026-12-12: fix | d2a0d08 |
| SW-05 | internal | Switch | calibration relay (K1), gate pull-down (R31), relay driver (Q1), flyback diode (D3) | note | D | Library and parameter gaps for this sheet's parts, which JLC assembly needs filled (R-16). (1) The relay (K1) library row has no description, comment or LCSC number; it is LCSC C2153100 per the datasheet index. Its HelpURL ("IM_Relay_I_Type") returned HTTP 403 to prep. (2) The gate pull-down (R31) row has no LCSC number, and its description has a broken "±" (U+FFFD) in the library itself. (3) The relay driver (Q1, C383275) and the flyback diode (D3, C282563) have LCSC numbers in the library, but the parts placed on the sheet don't carry the parameter: the sheet has not been refreshed from the database since the column was added. The gate resistor (R30) is covered by SW-04. Its old row's "±" is valid UTF-8, but Altium reads the CSV as ANSI and shows "Â±". That affects every row with a "±" (171 rows), and 100 rows carry U+FFFD like R31's old row: a library-wide clean-up, outside this sheet. | parts.csv; SchDoc parameters; Components.csv; datasheets/index.csv | (1) Fill K1's library row: description, comment, LCSC C2153100, and a HelpURL that resolves. (2) Swap R31 to the library row "RES,10k,1%,0.063W,0402" (Vishay CRCW040210K0FKED, LCSC C71617), keeping its UniqueID. (3) Then run Update Parameters From Database on this sheet in Altium, so K1, Q1 and D3 carry their LCSC numbers. | fixed | user 2026-12-12: fix | a9eef03; ComponentLibrary d07e938 |

## Fixes made

| Finding | Change | Commit | Verified (netlist before/after) |
|---|---|---|---|
| SW-03 | Added the decoupling capacitor (C49): library row CAP,Cer,100nF,10%,50V,X7R,0402 (Murata GRM155R71H104KE14D, LCSC C77020). It runs from the +5V0AMP wire at K1 pin 1 (new junction) to a new COM port, with the note "Place next to K1 pin 1". New UniqueID: Update PCB will add C49 unplaced. | dee3400 | The netlist changed only by C49.2 on +5V0AMP and C49.1 on COM. Only records were added; the other streams are identical; no duplicate UniqueIDs. Rendered and checked by eye. |
| SW-04 | Gate resistor (R30): row RES,1k,0.1%,0.063W,0402 → RES,1k,1%,0.063W,0402 (Vishay CRCW04021K00FKED, LCSC C71623). Text only: both symbols draw the same and the footprint is the same. UniqueID OPGOBZCV kept; LCSC Part Number parameter added. | d2a0d08 | Netlist unchanged; only R30's records changed; other streams identical. |
| SW-05 | Gate pull-down (R31): row RES,10k,5%,0.063W,0402 → RES,10k,1%,0.063W,0402 (Vishay CRCW040210K0FKED, LCSC C71617). Text only, UniqueID NYFHZEMI kept. Relay (K1) refreshed from its library row (description, HelpURL, Vendor 1 LCSC C2153100). LCSC Part Number parameter added to K1, Q1 (C383275), D3 (C282563) and R31. Library: the K1 row was filled in ComponentLibrary d07e938, committed alone; two uncommitted 1206 rows from another session were left out. | a9eef03 | Netlist unchanged; UniqueIDs of K1, Q1, R30, R31 and D3 the same as at bfa5fe6; other streams identical. |

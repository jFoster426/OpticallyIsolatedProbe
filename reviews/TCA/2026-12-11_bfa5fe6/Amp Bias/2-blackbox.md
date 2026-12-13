# Amp Bias - black box (TCA, review 2026-12-11_bfa5fe6, sheet as of 394ef56)

**Updated at Gate B (F-080, 8bd2100):** The REF amp (U2) is now the OPA2994IDR (SOIC-8), TI's replacement for the out-of-stock LM7332, with the same pin-out. The LM7332 figures used below (SNOSAV4C) are equal to the OPA2994's (SBOSAF2D) or more conservative: offset 2.3 mV max (4 mV used), bias current 1.5 µA max (2 µA used), 1.35 / 1.93 mA per amplifier, 24 MHz, gain ≥ 75 dB, unlimited capacitive load, continuous output short. Nothing in this black box changes.

**Updated at Gate B (F-012, d10cb00):** the power port +2V50REF is renamed +3V00REF on this sheet. The PCB keeps the old net name until Update PCB, so the CSV's `net` column and the text below still say +2V50REF.

Written 2026-12-12 after the internal check and its fixes (afb1da3, 3f54146, f56beb4, 394ef56). It describes the sheet as it now is:
- bias DAC (U3) MCP4726A0T-E/CH with VREF on +2V50REF;
- summing resistors R3 = R5 = 10k, R7 = 4k99;
- reference input bypass (C1) 1 µF.

The input pack shows the sheet before the fixes, so `pins_here` in the CSV was corrected for two nets: U3.6 moved from COM to +2V50REF. Numbers come from this sheet's parts and datasheets only (LM7332 SNOSAV4C, MCP4726 DS22272C, REF30xx SBVS032F); the requirements were read afterwards for the `required` column.

## What the sheet does, seen from outside

- **+2V50REF (out):** a 3.000 V precision reference (U1, REF3030), 2.981–3.017 V over 0–50 °C with up to 25 mA total load. This sheet takes 3.0 mA of that itself.
- **REF (out):** a programmable DC level set over I2C4.
  - REF = V(+2V50REF) × (1 − 2.004·D/4096), D = the 12-bit code of the bias DAC (U3, address 0x60).
  - D = 0 gives +3.0 V; D = 4095 gives −3.0 V; zero at D ≈ 2044; 1.47 mV per code.
  - REF falls as D rises. At its zero, REF depends neither on the reference value nor on +5V0AMP.
  - It is a slow output: closed loop about 8 kHz, with 10 µF (C8) on the pin.
- **I2C4_SCL, I2C4_SDA:** the bias DAC's bus pins. Thresholds are referred to +5V0AMP (VIH ≥ 3.5 V); there are no pull-ups on this sheet.
- **Supplies (typical at REF = 0 V):** +5V0AMP 6.3 mA, −5V0AMP 6.0 mA. Maximum over codes and temperature: 8.5 mA and 8.1 mA. Not included: what other sheets draw from +2V50REF and what REF delivers to its load.

## Nets

### REF (reference-out)

**Transfer.**
- Inverter (U2A): V(U2A out) = −(R1/R2)·V(+2V50REF) = −3.0 V.
- Bias DAC (U3), with VREF buffered and gain 1 (DS22272C p.36, p.42): V(DAC) = V(+2V50REF)·D/4096.
- Summing amp (U2B): REF = −(R5/R3)·V(U2A out) − (R5/R7)·V(DAC) = V(+2V50REF)·[1 − (10k/4.99k)·D/4096] = 3.0 V × (1 − 2.004·D/4096).

**Range** (guaranteed adjustable span; at the ends, U1's tolerance does not cancel):

| Error at the end of the range | Top (D = 0) | Bottom (D = 4095) |
|---|---|---|
| Nominal REF | +3.000 V | −3.010 V |
| DAC: zero-scale ≤ 30.8 LSB × 0.73 mV = 22.6 mV / full-scale ≤ 82 LSB = 60 mV (DS22272C p.4), × 2.004 | 45 mV | 120 mV |
| U1: ±6 mV initial, 10.5 mV drift, 2.5 mV load (× REF/Vref ≈ 1) | 19 mV | 19 mV |
| VOS: ±4 mV × 2 + ±4 mV × 4 | 24 mV | 24 mV |
| Bias current: ±2 µA × (10 kΩ + 1 kΩ) | 22 mV | 22 mV |
| Resistor ratios: ±0.2 % on two ratios (top) / three (bottom), × 3.0 V | 12 mV | 18 mV |
| Guaranteed | ≥ +2.88 V | ≤ −2.81 V |

The CSV gives −2.81 to +2.88 V. `works_typ` is left empty because the value is whatever firmware sets.

**Static error at the zero** (removed by auto-zero, listed so the comparison knows the size):
- VOS: ±4 mV × noise gain 2 (U2A) + ±4 mV × noise gain 4 (U2B) = ±24 mV (LM7332 p.6).
- Bias current: ±2 µA × R5 10 kΩ + ±2 µA × R1 1 kΩ = ±22 mV.
- Resistor ratios: 3 × ±0.2 % × 3.0 V = ±18 mV.
- DAC errors × 2.004: about ±60 mV.
- Total about ±125 mV, so the zero code lies within about ±85 codes of 2044.

**Drift over 0–50 °C at REF ≈ 0 V** (between auto-zeros):
- U1's drift cancels, because both terms of REF scale with V(+2V50REF): ∂REF/∂Vref = REF/Vref = 0.
- Resistor ratios: three ratios, each multiplying 3.0 V. With TCR assumed ±25 ppm/°C (not in the pack), the worst case is 3 × 50 ppm/°C × 50 °C × 3.0 V = 22.5 mV; typical tracking of about 5 ppm/°C gives about 1.3 mV RSS.
- VOS drift: 2.5 µV/°C typ × (2 + 4) × 50 °C = 0.75 mV.
- DAC offset drift: ±2 ppm/°C × 3.0 V × 2.004 × 50 °C = 0.6 mV.
- DAC gain drift: −3 ppm/°C (p.4) × 1.5 V × 2.004 × 50 °C = 0.45 mV.
- Total: about 3 mV typical, about 25 mV worst.

**Output impedance:**
- DC: the LM7332's open-loop output impedance is about 6 kΩ at low frequency (p.13 Fig. 5-31). AOL is 80 dB typ and 70 dB min over temperature with RL = 10 kΩ (p.6), i.e. about 1.6×10⁴ typ and 5×10³ min unloaded. With β = 1/4 the loop gain is about 4000 typ and 1260 min. Zout = 6 kΩ/(1 + T) ≈ 1.5 Ω typ and 4.8 Ω worst. So every mA of load change moves REF by about 1.5–5 mV.
- Around 10 kHz the loop gain falls to 1 and C8 takes over: |Z(C8 ≈ 8 µF)| = 2 Ω at 10 kHz and 20 mΩ at 1 MHz.
- Above C8's self-resonance (≈ 1–2 MHz), its ESL of about 1–1.5 nH (not in the pack) gives ≈ 0.7 Ω at 100 MHz and ≈ 3–4 Ω at 425 MHz at C8's pads, plus the trace.

**Load and drive:**
- This sheet itself loads REF with R5 only (≤ 0.3 mA).
- The LM7332 supplies ±60 mA with 1 V headroom (p.14); REF has ≥ 2 V headroom to each rail.
- Short-circuit current is ≥ 50 mA (p.6), but at VS = 10 V a short is allowed for 1.5 ms only (p.4 note 3).
- C8 = 10 µF on the pin: stable, phase margin ≈ 50° at gain +1 (p.14 Fig. 6-1), overshoot ≈ 25 % (p.13 Fig. 5-32).

**Dynamics:** loop crossover ≈ 8 kHz (estimate: β = 1/4, A = 24 MHz/f, the Zo curve, C8). A code change therefore settles in about 0.1–0.5 ms after the I2C write; the DAC itself settles in 6 µs (p.1).

**Noise** (ENBW ≈ 1.57 × 10 kHz ≈ 16 kHz):
- At REF ≈ 0 V, U1's noise cancels.
- LM7332: 14.7 nV/√Hz × √(2² + 4²) = 66 nV/√Hz.
- Resistors (10k: 12.9 nV/√Hz, 4k99: 9.1 nV/√Hz, R7 times gain 2): about 26 nV/√Hz.
- Total ≈ 71 nV/√Hz → ≈ 9 µVrms, plus DAC noise, which DS22272C does not give.
- At REF = ±3 V, U1's noise (≈ 0.94 µV/√Hz, REF30xx p.3) shows at full weight: ≈ 120 µVrms.
- 0.1–10 Hz: ≤ 33 µVpp × |REF|/3.0 V, plus op-amp 1/f.

**At power-up:**
- An unprogrammed DAC starts with VDD as reference and code 000h (DS22272C p.42), so V(DAC) = 0 and REF = +3.0 V until firmware writes the configuration and a code.
- A programmed DAC loads its stored configuration and code at POR, so REF = the stored value, anywhere from −3.0 to +3.0 V.
- During supply ramps REF stays inside that range.
- With only one rail up, REF sits near 0 V (U2 cannot drive past the missing rail).

**Unpowered:** REF is U2's output pin. ESD diodes go to ±5V0AMP and C8 10 µF to COM; abs max (V−) − 0.5 V to (V+) + 0.5 V (p.4). Driving REF while this sheet is off back-feeds both rails.

### I2C4_SCL (digital-in) and I2C4_SDA (bidir)

- **Levels:** VIL ≤ 0.3·VDD and VIH ≥ 0.7·VDD (DS22272C p.6) with VDD = +5V0AMP = 5.0 V, i.e. ≤ 1.5 V and ≥ 3.5 V. +3V3 logic does not meet VIH.
- **SDA output:** open-drain, VOL ≤ 0.4 V at 3 mA.
- **Load:** leakage ±1 µA, ≤ 3 pF per pin (p.6).
- **Abs max:** −0.3 V to VDD + 0.3 V, ≤ 2 mA into SDA/SCL (p.3).
- **Address:** 1100000 = 0x60, fixed by the "A0" order code (p.83). The part answers general call.
- **Speed:** 100 kHz, 400 kHz or 3.4 MHz.
- **Pull-ups:** R4 and R6 (to +5V0AMP) are Omit. The bus needs pull-ups elsewhere.
- **EEPROM:** a write takes 25–50 ms, during which the DAC ignores commands; endurance is 1 million cycles (p.6).
- **Unpowered:** with +5V0AMP off, a high level on either line flows through U3's ESD diode into +5V0AMP. U3 never drives a line high.

### +2V50REF (reference-out)

- **Voltage:**
  - REF3030: 2.994–3.006 V at 25 °C (REF30xx p.3).
  - Drift ≤ 50 ppm/°C over 0–70 °C by the box method, which bounds the spread to 50e-6 × 70 × 3.0 V = 10.5 mV.
  - Load regulation ≤ 100 µV/mA × 25 mA = 2.5 mV; line regulation ≤ 375 µV/V × 0.25 V = 0.1 mV.
  - Result: 2.981–3.017 V over 0–50 °C.
- **Load:**
  - Sources up to 25 mA (p.3); short to COM continuous (p.2); a series reference, so it does not sink.
  - This sheet draws 3.0 mA through R2 into U2A's virtual ground, plus U3's VREF pin: buffered, so high-impedance; ≈ 14 µA if ever set to unbuffered.
  - That leaves ≤ 22 mA for other sheets.
- **Impedance:**
  - About 0.02 Ω below 100 Hz, rising to about 0.5 Ω at 1 kHz (p.5, typ).
  - C2 (10 µF, about 8–9 µF at 3 V) holds the net above a few kHz.
  - The datasheet only cautions about low-ESR, high capacitance (p.8: ≤ 10 µF on the most sensitive variant), so the total low-ESR capacitance on the net should stay about ≤ 10 µF.
  - Behaviour around 2–20 kHz is not specified.
- **Noise:**
  - 94 µVrms over 10 Hz–10 kHz, 33 µVpp over 0.1–10 Hz (p.3).
  - Ripple on +5V0AMP passes with PSRR ≈ 80 dB at DC, 45 dB at 1 kHz, 25 dB at 10 kHz and 5 dB at 100 kHz (p.5, REF3025 typ), partly filtered by C2.
- **Power-up:** follows +5V0AMP up to 3.0 V (≈ 1 mV dropout unloaded), then settles in about 120 µs (p.3) plus C2 charging (≤ 45 mA, about 0.7 ms).
- **Unpowered:** if another sheet drives the net while +5V0AMP is off, U3 pin 6 (ESD to its VDD = 0 V) and U2A's input (through R2) clamp it at about 0.3–0.6 V.
- **Changed by the fixes:** U3 pin 6 is a new pin on this net (approved with option B).

### +5V0AMP (power-in)

- **Works from 3.4 V to 5.5 V:**
  - U1 needs ≥ 3.05 V (p.3).
  - U3 needs ≥ 2.7 V and, in buffered mode, VDD ≥ VREF + 0.04 V = 3.04 V.
  - U2B must swing to +3.0 V (the nominal top) with ≤ 0.3 V lost to the rail (10 kΩ, over temperature, LM7332 p.6).
  - Upper limit: U1 and U3 operate to 5.5 V.
- **Survives up to 6.5 V:** U3's abs max (p.3). U1 is rated 7.0 V; U2 is rated 33 V across both rails.
- **Current** (sum of the parts, in mA):

  | Case | U1 Iq | R2 | U3 IDD | U3 output | U2 IS | U2B sourcing | Total |
  |---|---|---|---|---|---|---|---|
  | REF = 0 V, typical | 0.042 | 3.0 | 0.21 | 1.5 V / 4.99k = 0.30 | 2.7 | 0 | 6.25 |
  | Code 000h, maximum | 0.059 | 3.006 | 0.40 | 0 | 4.46 | 3.0 V / 10k = 0.30 | 8.2 |
  | Code FFFh, maximum | 0.059 | 3.006 | 0.40 | 0.60 | 4.46 | 0 | 8.5 |

  Add what REF sources into its load, and what other sheets draw from +2V50REF (that current comes from +5V0AMP through U1).
- **Capacitance on the net:**
  - C4 10 µF X5R 1206 (about 6–7 µF at 5 V).
  - C1 1 µF (about 0.5 µF at 5 V).
  - C3 and C7, 100 nF each.
  - About 11.2 µF nominal.
- **Ripple:**
  - REF at its zero hardly sees it: only through U3's supply rejection (no figure given) and U2's (≥ 78 dB at DC, p.6).
  - +2V50REF passes ripple above about 10 kHz almost unattenuated. On REF that reaches only the part away from the zero (× REF/3.0 V), and only below about 8 kHz.
- **Power-up:** any ramp ≥ 1 V/s (U3 POR, DS22272C p.4). A slow, soft rise makes U1 draw more than its quiescent current for a moment (REF30xx p.8).
- **Back-feed paths into this rail:**
  - I2C4_SDA/SCL (U3 ESD) if the bus is driven high.
  - REF (U2 ESD) if REF is driven.
  - +2V50REF (U3 VREF ESD) if it is driven.

### −5V0AMP (power-in)

- **Works from −27 V to −3.4 V:**
  - U2A must reach −3.0 V while sinking 3.3 mA, and U2B −3.0 V, each with ≤ 0.4 V lost to the rail (p.6).
  - The total U2 supply must stay ≤ 32 V (p.5).
- **Survives:** down to −28 V (33 V across both rails, p.4); up to +0.5 V, because U2's inputs sit at COM and must stay above (V−) − 0.5 V.
- **Current** (mA):

  | Case | U2 IS | R1 | R3 | U2B sinking | Total |
  |---|---|---|---|---|---|
  | REF = 0 V, typical | 2.7 | 3.0 | 0.3 | 0 | 6.0 |
  | Maximum | 4.46 | 3.0 | 0.3 | 0.3 | 8.1 |

  Add what REF sinks from its load.
- **Capacitance on the net:** C6 10 µF + C5 100 nF.
- **Ripple:** U2's supply rejection is ≥ 78 dB at DC, and C8 filters REF above about 8 kHz, so millivolt-level ripple is harmless.

### COM (power-in, the ground)

- **DC current into COM:** only about 0.25 mA (U1 and U3 quiescent). The bias currents (R2/R1, R7/R5/R3) run from rail to rail through U2, not through COM. Add the return of REF's external load.
- **Reference point:** every voltage this sheet delivers is referred to COM at U1.3, U2.3/U2.5, U3.2 and C8. A voltage between that COM and the COM where REF or +2V50REF is used adds to them 1:1.
- **Capacitance:** C1–C8 return to COM, about 41 µF nominal.

## Assumptions about the neighbours

- **REF's user (Front End):**
  - Loads REF with a high, constant impedance. A signal-dependent current, such as a resistor from REF into a node that moves with the signal, would move REF by about 1.5–5 mV per mA.
  - Never shorts REF.
  - Decouples REF locally if it needs REF as an AC ground near 425 MHz.
  - Shares a low-impedance COM with this sheet.
  - Interfaces lists J1 pin 2 as "REF (head COM)". This sheet assumes J1 pin 2 is on COM, not on this REF net, so the probe's ground lead never lands on an op-amp output. The comparison must check this.
- **I2C master and pull-ups (Connectors / Calibration / head MCU):**
  - Pull-ups to a rail ≥ 3.5 V, i.e. +5V0AMP (not +3V3).
  - The master drives SCL and SDA open-drain, so the bus cannot go high while +5V0AMP is off.
  - Nothing else on I2C4 sits at 0x60. A General Call Reset also resets every other general-call device on the bus.
- **Firmware:**
  - Once: store VREF1:VREF0 = 11 (buffered) and G = 0 plus the zero code (≈ 0x7FC) in U3's EEPROM.
  - At boot: write the calibrated code before the laser path is used.
  - Do not write the EEPROM on every auto-zero.
- **Other users of +2V50REF (Calibration, E-O Converter, Front End):**
  - Draw ≤ 22 mA in total and never drive the net.
  - Keep the net's total low-ESR capacitance near ≤ 10 µF, C2 included.
- **Supplies (bus from ProbeControl):** +5V0AMP regulated 4.75–5.25 V and −5V0AMP −4.75 to −5.25 V. Low ripple above 10 kHz on +5V0AMP if the users of +2V50REF need it.

## Against the requirements

| Requirement | What this sheet achieves | Margin |
|---|---|---|
| Amp Bias job: "the 3.0 V board reference (net +2V50REF)" | 2.981–3.017 V, ≤ 25 mA in total | met |
| Amp Bias job: "REF = 3.0 V − bias DAC (U3), which sets the zero" | Since option B: REF = 3.0 V × (1 − 2.004·D/4096) = 3.0 V − 2 × V(DAC), adjustable at least −2.81 to +2.88 V | Function met. The requirement text still describes the old circuit: the user should update it to "REF = 3.0 V − 2 × bias DAC, −3.0 to +3.0 V" |
| Interfaces: bias DAC (U3) at 0x60 on I2C4 | 0x60 (MCP4726A0) | met |
| States: rails in any order | REF ≈ 0 V with one rail; otherwise inside −3.0 to +3.0 V | comparison: R-08 at those values |
| States: DACs at their reset code | Unprogrammed: REF = +3.0 V. Programmed: the stored code | comparison: R-08 at +3.0 V and at the stored code |
| R-07: offset after auto-zero ±1 % FS, 0–50 °C | REF steps of 1.47 mV; drift at REF ≈ 0 about 3 mV typ, 25 mV worst; static errors removed by auto-zero | depends on REF's gain to the output (Front End); AB-04 asks for a drift budget |
| R-10: battery runtime (TCA estimate 112 mA / 79 mA) | 6.3 mA / 6.0 mA typical (5.6 % / 7.6 % of the estimate), 8.5 / 8.1 mA max | lower than before the fixes (9.0 / 8.7 mA) |
| R-11: 0–50 °C | every number above holds over 0–50 °C | — |
| R-13: TCA bandwidth ≥ 425 MHz | REF is a DC level, not in the signal path; its impedance at 425 MHz is about 3–4 Ω at C8 plus the trace | for the Front End to judge |
| R-14: TCA noise ≤ 0.7 % FS rms | REF ≈ 9 µVrms at its zero, ≈ 120 µVrms at ±3 V (≈ 16 kHz band); quiet above it (C8) | met unless REF has a large gain to the output |
| R-16: JLC-buildable | LCSC numbers in the library: MCP4726 C191581, REF3030 C38423, 10k C190095, 1 µF C528974. No LCSC number in the library for: LM7332 (U2), 1k RT0402 (R1, R2), 4k99 RNCF0402 (R7), 100 nF GRM155 (C3, C5, C7), 10 µF CL31A106 (C2, C4, C6, C8) | sourcing check for Gate B |

## Unknowns

- **DAC output noise and supply rejection:** DS22272C gives neither, so REF's noise floor at its zero and the exact +5V0AMP rejection are not quantified (`?` in spirit; the CSV states "not specified").
- **U2B's loop into C8:** the closed-loop bandwidth (~8 kHz) and the DC output impedance (1.5 Ω typ, ≤ 5 Ω) are estimates from Fig. 5-31 and the AOL spec, not datasheet figures.
- **+2V50REF near 2–20 kHz:** the REF3030's behaviour with C2 there is not specified, only cautioned about. Its survival with a voltage forced onto the output is not specified either (`?` in the CSV).
- **Resistor tempco:** not in the input pack. The worst-case drift assumes ±25 ppm/°C.
- **REF's load and J1 pin 2:** the load REF really sees, and whether J1 pin 2 is on REF or COM, belong to the Front End and Connectors black boxes.

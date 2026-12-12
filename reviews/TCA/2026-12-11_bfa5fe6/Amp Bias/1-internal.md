# Amp Bias - internal review (TCA, review 2026-12-11_bfa5fe6)

Reviewed: 2026-12-12 | Sheet as of commit bfa5fe6 (unchanged at d249433, `git status` clean); after fixes: 394ef56 (fix commits afb1da3, 3f54146, f56beb4, 394ef56; library ComponentLibrary 65c7dd6). The sections up to "Findings" describe the sheet as found; "After the fixes" describes it as it now is.
Inputs used: input pack (sheet pictures, parts, pins, nets, ports, datasheets.md); datasheets LM7332 (SNOSAV4C, Aug 2026), MCP4725 (DS22039D), REF30xx (SBVS032F); requirements: Board (R-01 to R-16), Interfaces, States and safety, Amp Bias, Accepted compromises; watch-list rows: 1; the SchDoc's text records (read with the altium-files toolkit to get the exact note texts and the I2C harness port).
Not used: other sheets, findings.md, black boxes of other sheets, mechanical-checks.md.

**Context that appeared and was not used.** Two things reached this window that the method says it should not see:
- This window was started from the power-board repo (Probe_Power_Board), whose memory index loaded one-line notes about the TCA design history (front-end parts, laser, earlier bandwidth and review work). None of them was used here; every statement below comes from the pack, the datasheets and the requirements.
- While checking the review folder, the first 60 lines of `review.md` were printed, which include the Gate A notes. What they say about this sheet: the bias amp (U2) had its LM7332 datasheet link shortened (parameter only), and the pull-ups R4 and R6 appear in a list of Omit parts "for the sheet reviews". Neither changes a conclusion below.

## Job

The sheet makes two DC voltages for the rest of the board. A 3.0 V precision reference (U1) drives the board reference net (+2V50REF, which really carries 3.0 V). A bias DAC (U3) and a dual op-amp (U2) form REF = 3.0 V − V(DAC), which goes to the Front End and sets the zero. The head MCU sets the DAC over I2C4.

Requirements that apply: Amp Bias job ("the 3.0 V board reference (net +2V50REF) and REF = 3.0 V − bias DAC (U3), which sets the zero"); R-07 (offset after auto-zero ±1 % FS, 0–50 °C); R-10 (battery runtime: this sheet's draw); R-11 (0–50 °C); R-14 (TCA noise share 0.7 % FS rms); R-16 (JLC-buildable); Interfaces: bias DAC (U3) at I2C address 0x60; States: the laser stays within R-08 with the DACs at their reset code and with the rails in any order.

My reading of the job matches the requirement.

## Signal path

1. **3.0 V reference (U1, REF3030)** from +5V0AMP; reference input bypass (C1, 100 nF); reference output capacitor (C2, 10 µF). Output = net +2V50REF, also used by Calibration, E-O Converter and Front End. TP5 on it.
2. **Inverter (U2A, LM7332)** with inverter resistors (R2 in, R1 feedback, both 1 kΩ 0.1 %): V(U2A out) = −(R1/R2)·3.0 V = −3.0 V.
3. **Bias DAC (U3, MCP4725A0)**: 12-bit, its reference is its own supply +5V0AMP, so V(DAC) = 5.0 V·D/4096. DAC bypass (C7, 100 nF). Address pin A0 to COM. I2C pull-ups (R4, R6) are Omit.
4. **Summing amp (U2B)**: inverting summer at virtual ground, summing resistors R3 (from U2A), R7 (from the DAC) and R5 (feedback), all 1 kΩ 0.1 %: REF = −(R5/R3)·V(U2A) − (R5/R7)·V(DAC) = 3.0 V − V(DAC).
5. **REF output capacitor (C8, 10 µF X5R)** directly on U2B's output, then the port REF (to Front End). TP6 on REF.
6. Supply decoupling for U2: C3 100 nF + C4 10 µF on +5V0AMP, C5 100 nF + C6 10 µF on −5V0AMP. TP3 (+5V0AMP), TP4 (−5V0AMP).

## Pin table

| Part | Pin | Name | Net | Datasheet requires | OK | Ref |
|---|---|---|---|---|---|---|
| 3.0 V reference (U1) | 1 | IN | +5V0AMP | VREF + 0.05 V ≤ VIN ≤ 5.5 V over temperature, i.e. 3.05–5.5 V (REF30xx p.3); abs max 7.0 V (p.2); 0.47 µF supply bypass "always recommended" (p.8) | ✓ voltage; bypass is C1 = 100 nF | AB-06 |
| 3.0 V reference (U1) | 2 | OUT | +2V50REF | No output capacitor needed; with a capacitive load, care with low-ESR high capacitance, "REF3012 should only have a low-ESR capacitance of 10 µF or less" (p.8). C2 is a 10 µF X5R MLCC (low ESR). The REF3030 is the less sensitive variant, so 10 µF is inside the stated limit; other sheets' capacitance on +2V50REF adds to it (black box) | ✓ (comparison to sum the net) | |
| 3.0 V reference (U1) | 3 | GND | COM | ground | ✓ | |
| bias op-amp (U2) | 1 | OUTA | NetR1_2 (R1.2, R3.1) | Swing to within 0.40 V of the rail, RL = 2 kΩ, over temperature (LM7332 p.6). Here −3.0 V into R1 ∥ R3 = 500 Ω to virtual grounds (6 mA sink): 2.0 V headroom to −5 V | ✓ | |
| bias op-amp (U2) | 2 | INA− | NetR1_1 (R1.1, R2.2) | Virtual ground 0 V; CMVR (V−) − 0.1 to (V+) + 0.1 (p.6) | ✓ | |
| bias op-amp (U2) | 3 | INA+ | COM | 0 V lies in the main input pair range V− < VCM < (V+) − 2 V (p.6 CMRR conditions) | ✓ | |
| bias op-amp (U2) | 4 | V− | −5V0AMP | VS = V+ − V− = 10 V within 2.7–32 V (p.5); abs max 33 V (p.4). Decoupled by C5 100 nF + C6 10 µF; datasheet asks ≈ 0.01 µF close plus > 4.7 µF (p.20) | ✓ | |
| bias op-amp (U2) | 5 | INB+ | COM | as pin 3 | ✓ | |
| bias op-amp (U2) | 6 | INB− | NetR3_2 (R3.2, R5.1, R7.2) | Virtual ground 0 V | ✓ | |
| bias op-amp (U2) | 7 | OUTB | REF | Output −1.8 to +3.0 V (values below), ≥ 2 V from either rail. Drives C8 = 10 µF directly: "unlimited capacitive loads without oscillations" (p.1, p.14); phase margin ≈ 50° at 10 µF, gain +1 (p.14 Fig. 6-1); overshoot ≈ 25–40 % between 1 µF and 5 µF, gain −1 (p.13 Fig. 5-32). Output short: continuous only for VS ≤ 6 V; for VS > 6 V (here 10 V) 1.5 ms (p.4 note 3) | ✓ (short limit goes into the black box) | |
| bias op-amp (U2) | 8 | V+ | +5V0AMP | as pin 4; C3 100 nF + C4 10 µF | ✓ | |
| bias DAC (U3) | 1 | VOUT | NetR7_1 (R7.1) | Specifications hold at RL = 5 kΩ ∥ CL = 100 pF (MCP4725 p.3); "capable of driving loads up to 1000 pF in parallel with 5 kΩ", output "drops slowly as the load resistance decreases after about 3.5 kΩ" (p.19). Here R7 = 1 kΩ to a virtual ground: 3.0 mA at REF = 0 V, ≈ 4.8 mA at code FFFh, where VOUT ≈ 4.8 V instead of 5.0 V (p.9 Fig. 2-15). Abs max output current ±25 mA (p.3) | ✗ load 5× the specified one | AB-02 |
| bias DAC (U3) | 2 | VSS | COM | ground, analog ground (p.13) | ✓ | |
| bias DAC (U3) | 3 | VDD | +5V0AMP | 2.7–5.5 V (p.3), abs max 6.5 V (p.3). VDD is also the DAC reference: "any variation or noises on the VDD line can affect directly on the DAC output" (p.19 §5.3). Bypass 0.1 µF + 10 µF within 4 mm (p.13, p.34): C7 100 nF here; the 10 µF is C4, shared with U2 (its distance is a PCB question) | ✓ voltage; the reference role is AB-03 | AB-03 |
| bias DAC (U3) | 4 | SDA | I2C4_SDA | Open-drain, needs a pull-up (p.13); VIH ≥ 0.7·VDD = 3.5 V, VIL ≤ 0.3·VDD = 1.5 V (p.4); VOL ≤ 0.4 V at 3 mA (p.4); leakage ±1 µA, 3 pF (p.4); abs max −0.3 V to VDD + 0.3 V, ±2 mA per input pin (p.3). Pull-up on this sheet (R4) is Omit | ✓ if pulled up elsewhere to a rail ≥ 3.5 V (black box) | |
| bias DAC (U3) | 5 | SCL | I2C4_SCL | as SDA; pull-up R6 is Omit | ✓ same condition | |
| bias DAC (U3) | 6 | A0 | COM | Logic 0 needs ≤ 0.2·VDD (p.4). Address 1100 A2 A1 A0; the "A0" ordering option has A2 A1 = 00 (p.23, p.47), so 1100000 = 0x60, as the Interfaces section requires | ✓ | |
| test points (TP3–TP6) | 1 | TP | +5V0AMP, −5V0AMP, +2V50REF, REF | one per rail and output | ✓ | |

The symbol pin numbers match the datasheet pinouts for the ordered packages: LM7332 VSSOP-8 (DGK) pins 1 OUTA … 8 V+ (LM7332 p.3); MCP4725 SOT-23-6 pins 1 VOUT, 2 VSS, 3 VDD, 4 SDA, 5 SCL, 6 A0 (p.13); REF3030 SOT23-3 pins 1 IN, 2 OUT, 3 GND (p.1). Each datasheet covers the ordered variant (LM7332MMX/NOPB = DGK; MCP4725A0T-E/CH = address option A0, SOT-23-6; REF3030AIDBZR = 3.0 V, DBZ).

## Values worked out again

Nominal values first, then the worst case over tolerances and 0–50 °C. "Worst" adds the limits linearly.

| Quantity | Formula and numbers | Result | Worst case (tolerance, 0–50 °C) | Requirement | OK |
|---|---|---|---|---|---|
| Reference (U1) | REF3030 | 3.000 V | 2.994–3.006 V at 25 °C (p.3); drift 50 ppm/°C max over 0–70 °C by the box method (p.3 note 2) bounds the spread to 50e-6 × 70 × 3.0 = 10.5 mV, so 2.984–3.017 V over 0–50 °C. Typical 20 ppm/°C: ±1.5 mV about 25 °C | Amp Bias job: 3.0 V | ✓ |
| Inverter output (U2A) | −(R1/R2)·3.0 V = −(1k/1k)·3.0 | −3.000 V | Ratio ±0.2 % → ±6 mV; VOS ±4 mV × noise gain 2 = ±8 mV (p.6); IB ±2 µA × R1 1 kΩ = ±2 mV; plus U1's ±17 mV → −2.967 to −3.033 V | none (sheet note says −2.5 V) | ✓ value; note wrong (AB-01) |
| REF transfer (U2B) | REF = −(R5/R3)·V(U2A) − (R5/R7)·V(DAC) = 3.0 V − V(DAC) | slope −1 V/V from the DAC | Each ratio ±0.2 %; VOS ±4 mV × noise gain 1 + R5/(R3 ∥ R7) = 3 → ±12 mV; IB ±2 µA × R5 = ±2 mV | Amp Bias job: REF = 3.0 V − DAC | ✓ |
| DAC output | V(DAC) = VDD·D/4096 (p.19 Eq. 5-1), VDD = +5V0AMP = 5.0 V | 1 LSB = 1.221 mV (p.19 Table 5-1) | Offset 0 to +0.75 % FSR = 0 to +37.5 mV at code 0; gain error ±2 % FSR (p.3); both stated at 5 kΩ load, not at 1 kΩ | none | see AB-02 |
| REF top (code 000h) | 3.0 − V(DAC) | +3.000 V | 3.0 V − (0…37.5 mV) and the static errors of U2 (about ±40 mV, rows above) → about +2.92 to +3.06 V | sheet note says +2.5 V max | ✓ reaches it |
| REF bottom (code FFFh) | 3.0 − 5.0·4095/4096 | −1.999 V ideal | Into R7 = 1 kΩ the DAC gives ≈ 4.8 V at FFFh (p.9 Fig. 2-15, typical, 25 °C), ±2 % FSR gain error (±0.1 V) → REF ≈ −1.7 to −1.9 V | sheet note says −2.5 V min | ✗ note; range question AB-04 |
| REF resolution | 5.0 V / 4096 at REF (slope −1) | 1.22 mV per code | — | none given | — |
| REF at REF = 0 V | D = 3.0/5.0 × 4096 | code ≈ 2458 (0x99A) | The static errors above (U1 ±17 mV, ratios ±18 mV, VOS ±20 mV, IB ±4 mV, DAC offset +37.5 mV, DAC gain ±60 mV at this code) sum to about ±150 mV, i.e. the zero code lies within about ±125 codes of 2458. Auto-zero finds it; the range keeps 2 V of margin each way | R-07 (after auto-zero) | ✓ |
| REF sensitivity to +5V0AMP | ∂REF/∂VDD = −D/4096 | −0.60 V/V at REF = 0 V; 0 at code 0; −1.0 at full code | A 10 mV change of +5V0AMP moves REF by 6 mV at REF = 0 V | R-07 via the Front End gain | AB-03 |
| REF drift 0–50 °C at REF ≈ 0 V (auto-zero not repeated) | U1: typ 20 ppm/°C × 50 °C × 3.0 V = 3.0 mV, max 10.5 mV (box spread). Three resistor ratios each × 3.0 V: TCR ±25 ppm/°C assumed (YAGEO ordering code "E" in RT0402BRE07; the TCR is not in the pack): worst 50 ppm/°C × 50 °C × 3.0 V = 7.5 mV each, 22.5 mV for three; typical tracking ~5 ppm/°C → about 1.3 mV RSS. VOS drift 2.5 µV/°C typ × (2 + 3) × 50 °C = 0.6 mV. DAC offset drift 2 ppm/°C FSR and gain drift −3 ppm/°C typ (p.3) → about 1 mV | typ ≈ 6 mV | worst ≈ 35 mV from the datasheet maxima and the assumed resistor TCR (VOS, IB and DAC drifts have only typical values), plus 0.6 × Δ(+5V0AMP) | R-07 ±1 % FS; REF's gain to the output is not on this sheet | AB-04 |
| U1 load from this sheet | 3.0 V / R2 1 kΩ | 3.0 mA | 3.006 mA; U1 can source 25 mA (load regulation 100 µV/mA max, p.3) → 0.3 mV drop | — | ✓ |
| +5V0AMP draw (this sheet) | U1 Iq 0.042 + R2 3.0 + U3 IDD 0.21 + U3 out V(DAC)/1k + U2 IS 2.7 + U2B sourcing max(0, REF)/1k [mA] | 8.95 mA at REF = 0 V (V(DAC) = 3.0 V) | Max over codes with max IQ (U1 0.059, U3 0.40, U2 4.46 mA over temperature, p.3/p.6): code 000h 0.059 + 3.006 + 0.40 + 0 + 4.46 + 3.0 = 10.9 mA; code FFFh 0.059 + 3.006 + 0.40 + 4.8 + 4.46 + 0 = 12.7 mA. Not counted: REF's external load, other sheets' load on +2V50REF (both through this sheet's parts) | R-10 (estimate there: TCA 112 mA on +5V0AMP) | ✓ (8 % of the TCA's draw) |
| −5V0AMP draw (this sheet) | U2 IS 2.7 + U2A sink (R1 + R3: 3.0 + 3.0) + U2B sink max(0, −REF)/1k [mA] | 8.7 mA at REF = 0 V | 4.46 + 6.0 + 1.8 = 12.3 mA at code FFFh | R-10 (TCA 79 mA on −5V0AMP) | ✓ (11 % of the TCA's draw) |
| U2B loop bandwidth into C8 | Not given by the datasheet. Estimate: loop gain T = β·A(f)·Zc/(Zo + Zc), β = 1/3, A = 24 MHz/f (p.7), Zo from p.13 Fig. 5-31 (≈ 6 kΩ below 2 kHz, ≈ 1.5 kΩ at 10 kHz, ≈ 300 Ω at 100 kHz), C8 ≈ 8 µF at 3 V bias: at 10 kHz T ≈ (1/3)·2400·(2.0 Ω / 1.5 kΩ) ≈ 1.1 | crossover ≈ 10 kHz | 5–30 kHz (estimate) | — | ✓ (DC reference) |

## Ratings and states

| Part | State | Sees | Limit (page) | OK |
|---|---|---|---|---|
| inverter and summing resistors (R1, R2, R3, R5) | normal | ≤ 3.0 V across 1 kΩ: 9 mW | 63 mW (0402 rating in parts.csv) | ✓ |
| summing resistor (R7) | normal, code FFFh | 4.8 V across 1 kΩ: 23 mW | 63 mW | ✓ (self-heating ≈ 23 mW in 0402 shifts its ratio by a few hundred ppm of V(DAC), about 1 mV; calibrated) |
| capacitors (C1–C8) | normal | ≤ 5 V | 25 V (100 nF X7R), 50 V (10 µF X5R); 10 µF 1206 keeps most of its value at 3–5 V | ✓ |
| bias op-amp (U2) | normal | 10 V × 2.7 mA + 2 V × 6 mA (U2A sink) + ≤ 2 V × 3 mA (U2B) ≈ 45 mW → +8 °C (RθJA 170 °C/W, p.5) | TJ 150 °C (p.4) | ✓ |
| bias op-amp (U2) | REF shorted to COM, +5V0AMP or −5V0AMP (REF leaves the sheet; TP6 is on it) | short-circuit current ±50 mA min at VS = 5 V, ±62 mA at 32 V (p.6); ≈ 5 V × 85 mA ≈ 0.4 W → TJ ≈ 50 + 72 = 122 °C | Allowed short-circuit duration 1.5 ms for VS > 6 V (p.4 note 3) | ✗ for a lasting short (black box: REF must not be shorted) |
| 3.0 V reference (U1) | REF3030 output shorted | 45 mA short-circuit current, continuous to ground allowed (p.2, p.3) | — | ✓ |
| all | power-up, both rails | U1 output follows VIN up to 3.0 V and settles in about 120 µs (p.3) plus C2 charging at up to 45 mA. U3 holds its output off below VPOR ≈ 2 V, then loads its EEPROM code (p.19 §5.4.1). REF passes through values between −1.8 and +3.0 V and settles at 3.0 V − 5.0 V·(EEPROM code)/4096: +0.5 V with the factory code 0x800 (p.21 Table 5-3); the last stored code after any EEPROM write. If +5V0AMP rises slower than 1 V/ms the EEPROM load may fail (p.20 §5.4.2) and the output is not defined | R-08 / States: laser safe with the DACs at their reset code | see AB-05 (REF's whole range must be safe) |
| bias op-amp (U2) | +5V0AMP up, −5V0AMP at 0 V | V− = COM: inputs at COM are inside (V−) − 0.1 V (p.6). U2A cannot go negative, so it sits near 0 V; U2B then wants REF = −V(DAC) < 0 and also sits near 0 V | (V−) − 0.5 V on any pin (p.4) | ✓ REF ≈ 0 V |
| bias op-amp (U2), bias DAC (U3), 3.0 V reference (U1) | −5V0AMP up, +5V0AMP at 0 V | U1 and U3 off (0 V); U2 V+ = 0 V; REF cannot go positive, so it sits near 0 V | — | ✓ REF ≈ 0 V |
| bias DAC (U3) | +5V0AMP off, I2C high (driven by the MCU or pulled to a live rail) | SDA/SCL above VDD + 0.3 V forward-bias U3's ESD diodes into +5V0AMP | −0.3 V to VDD + 0.3 V, ±2 mA per input pin (p.3) | conditional: safe only if nothing drives the bus high while +5V0AMP is off (black box, watch list) |
| bias op-amp (U2) | unpowered, REF driven from outside | REF is U2's output pin: ESD diodes to ±5V0AMP, plus C8 | (V−) − 0.5 V to (V+) + 0.5 V (p.4) | conditional (black box) |
| bias op-amp (U2) | input differential at power-up | inputs are joined by back-to-back diodes; any current is limited by the 1 kΩ resistors to ≤ 3 mA | 10 mA (p.4 note 5) | ✓ |
| bias DAC (U3) | output load | 3.0–4.8 mA into R7 | ±25 mA abs max (p.3); specs at 5 kΩ | ✓ rating; AB-02 for accuracy |

## Dynamics

- **Inverter (U2A):** gain −1, noise gain 2, load 500 Ω and no capacitance. The LM7332 is unity-gain stable (p.7 Fig. 5-24 shows G = 1). ✓
- **Summing amp (U2B) with C8 = 10 µF on its output:** noise gain 3. The LM7332 is built for unlimited capacitive load and lowers its own bandwidth to stay stable (p.14–15). Phase margin is about 50° at 10 µF and gain +1 (p.14 Fig. 6-1); a noise gain of 3 only adds margin. Overshoot is about 25 % near 5 µF (p.13 Fig. 5-32, gain −1). Stable; a DAC step at REF settles with some overshoot in roughly 0.1–0.5 ms (loop crossover estimated at 10 kHz above). ✓
- **Bandwidth:** REF is a DC level. It is not in the 425 MHz signal path (R-13), but what the Front End sees there is its impedance at high frequency. Below about 10 kHz the loop holds REF (closed-loop output resistance ≈ 1 Ω at gain +1, 100 kHz, p.6; about 3 Ω at noise gain 3). Above that, C8 holds it: |Z| ≈ 1/(2π·f·8 µF), 20 mΩ at 1 MHz. Past C8's self-resonance (≈ 1–2 MHz for a 1206 MLCC), its ESL of about 1–1.5 nH dominates: ≈ 0.7 Ω at 100 MHz and ≈ 3–4 Ω at 425 MHz at C8's pads, plus the trace to the Front End. That part is an estimate; the 1206 ESL is not in the pack.
- **Noise at REF** (bandwidth limited by U2B into C8, ENBW ≈ 1.57 × 10 kHz ≈ 16 kHz):
  - 3.0 V reference (U1): 94 µVrms over 10 Hz–10 kHz (p.3), i.e. ≈ 0.94 µV/√Hz, at gain +1 to REF → ≈ 120 µVrms. This bound ignores C2's filtering.
  - bias op-amp (U2): 14.7 nV/√Hz (p.7) × noise gain 2 (U2A) and 3 (U2B) → ≈ 54 nV/√Hz → ≈ 7 µVrms.
  - resistors: 1 kΩ gives 4 nV/√Hz each, negligible.
  - bias DAC (U3): no noise figure in the datasheet → unknown.
  - +5V0AMP noise × 0.6 (at REF = 0 V) within ≈ 10 kHz → depends on the supply (comparison).
  - 0.1–10 Hz: 33 µVpp from U1 (p.3).

  For scale: 120 µVrms is 0.024 % of a ±0.5 V full scale. If REF reached the output at unity gain against the divided ±0.5 V input, that would be well inside R-14 (0.7 % FS rms). Ripple on +5V0AMP is the unknown (AB-03).
- **Slew:** not relevant at DC; at power-up U2B charges C8 at its short-circuit current (≥ 50 mA → ≥ 6 V/ms). ✓

## Notes and names checked

| Text on the sheet | What the parts give | OK |
|---|---|---|
| "-2.5 V" at the inverter output (U2A pin 1) | −3.0 V (−(R1/R2) × 3.0 V from U1 = REF3030) | ✗ AB-01 |
| "Iout(max) = 3.75 mA" over the summing resistor (R7) | DAC output current = V(DAC)/1 kΩ: 3.0 mA at REF = 0 V, ≈ 4.8 mA at code FFFh. 3.75 mA matches no code limit on the sheet | ✗ AB-01 |
| "-2.5 V ≤ V(REF) ≤ 2.5 V" at the REF port (stored as UTF-8 text; the plain fallback reads "-2.5 V = V(REF) = 2.5 V") | ≈ −1.8 V to +3.0 V | ✗ AB-01 |
| Net name +2V50REF | 3.000 V (REF3030). The requirements accept the name ("the 3.0 V board reference (net +2V50REF)"). It is an interface net on four sheets, so this window does not rename it | ✗ name; noted in AB-01, not proposed |
| "Test points (2026-12-10): TP3 +5.0 V, TP4 -5.0 V, TP5 3.000 V (U1), TP6 REF = 3.0 V - DAC (U3)." | TP5 = 3.000 V ✓; TP6 = 3.0 V − V(DAC) ✓ | ✓ |
| U1 description "3V ±0.2% 3.05V~5.5V 25mA" | REF3030 p.3 | ✓ |
| Part values on the sheet (1k 0.1 %, 100n, 10u) | match parts.csv | ✓ |
| I2C drawing: SDA and SCL labels on wires that end in open space; the I2C harness port (bidirectional, HarnessType I2C) is not wired, and there is no harness connector on the sheet | The PCB netlist (pins.csv `pcb_net`) has U3 pins 4/5 on I2C4_SDA / I2C4_SCL, so the connection exists through the harness definition, but a reader cannot see it on the sheet | ✗ readability, AB-07 |

## Omit/DNP parts

| Part | Effect of leaving it out | OK |
|---|---|---|
| I2C pull-ups to +5V0AMP (R4, R6) | U3's SDA and SCL are open-drain and need pull-ups (MCP4725 p.13). Without R4/R6 the bus needs pull-ups on another sheet, to a rail ≥ 3.5 V (VIH = 0.7·VDD, p.4). The watch list describes the bus as "pulled up to +5V0AMP" | ✓ if the comparison finds them (black box) |

## Watch-list items

| Item | Result |
|---|---|
| Nets that reach the head MCU (here I2C4_SDA, I2C4_SCL): current into whichever side is unpowered | This sheet hangs no pull-up on the bus (R4, R6 Omit). Into this sheet: with +5V0AMP off, any high level on SDA/SCL above about 0.3–0.6 V feeds U3's ESD diodes into +5V0AMP (abs max VDD + 0.3 V, ±2 mA per pin, MCP4725 p.3), and from there U1, U2 and the rail's capacitors. With the pull-ups on +5V0AMP and an open-drain master, the bus cannot go high while +5V0AMP is off, so nothing flows; a push-pull or internally pulled-up MCU pin would back-feed. Out of this sheet: U3 only pulls low, so it never drives the unpowered MCU. Recorded in the black box for the comparison |

## Test access

TP5 (+2V50REF) and TP6 (REF) check the reference and the whole REF function: write a code, measure TP6, and V(DAC) = TP5 − TP6. The inverter output (−3.0 V) can be probed on the pads of R1/R3, the DAC output on R7. TP3/TP4 give the rails. ✓

## Findings

Listed in order of severity.

| ID | Stage | Sheet | Part(s) | Type | Sev | Finding | Evidence | Proposed fix | Status | Decision | Commit |
|---|---|---|---|---|---|---|---|---|---|---|---|
| AB-03 | internal | Amp Bias | bias DAC (U3), summing amp (U2B) | risk | C | The bias DAC's reference is its supply, +5V0AMP, not the 3.0 V reference (U1). REF = 3.0 V − 5.0 V·D/4096 therefore moves by −D/4096 per volt of +5V0AMP (−0.6 V/V at REF = 0 V). A 10 mV change on +5V0AMP (temperature, battery, a load step on the rail) moves REF by 6 mV, and +5V0AMP ripple below about 10 kHz reaches REF scaled by 0.6. Whether this breaks R-07 or R-14 depends on REF's gain to the output and on +5V0AMP's regulation, neither of which is on this sheet. It becomes a B if REF reaches the output at about unity gain against a ±0.5 V full scale (1 % FS = 5 mV) | MCP4725 p.19 §5.3, p.34 §8.3; calculation in "Values worked out again" | Recommended, option B in "Proposed changes in detail": bias DAC (U3) → MCP4726A0T-E/CH (same footprint and pins 1–5, address 0x60), pin 6 VREF → +2V50REF, R3/R5 → 10k and R7 → 4k99 0.1 %. Then REF = 3.0 V·(1 − 2.004·D/4096) and the zero no longer depends on +5V0AMP or on U1. Alternative: keep the DAC, state +5V0AMP's allowed drift and ripple as a requirement on the supply, and optionally filter U3's supply (22 Ω + 10 µF) against ripple | fixed | fix, option B (user 2026-12-12) | afb1da3, 3f54146 |
| AB-04 | internal | Amp Bias | summing amp (U2B), bias DAC (U3) | question | C | The parts give REF from about −1.8 V to +3.0 V in 1.22 mV steps, with drift over 0–50 °C of about 6 mV typical and up to about 35 mV worst case (plus 0.6 × Δ+5V0AMP). The sheet note intends −2.5 to +2.5 V, which suggests it was drawn for a 2.5 V reference. The requirements give neither the REF range the zero must cover nor REF's drift budget. Is −1.8 to +3.0 V enough, and is the asymmetry intended? | Values table (REF top/bottom, drift); sheet note | Comparison: take the needed REF range and REF's gain to the output from the Front End black box, and check range, resolution and drift against R-07 | open (range part settled by option B: −3.0 to +3.0 V; drift budget still to be set) | range: fix, option B (user 2026-12-12); drift budget: open | afb1da3 |
| AB-02 | internal | Amp Bias | bias DAC (U3), summing resistor (R7) | risk | C | The bias DAC drives the summing resistor (R7, 1 kΩ) into U2B's virtual ground: 3.0 mA at REF = 0 V and about 4.8 mA at full code. Its specifications hold at 5 kΩ. At 1 kΩ its full-code output falls to about 4.8 V, so REF bottoms out near −1.8 V instead of −2.0 V, and offset, gain error and INL are not specified. The 1 kΩ network also costs about 9 mA on each rail | MCP4725 p.3 (conditions RL = 5 kΩ), p.19 §5.1.2, p.9 Fig. 2-15; values table | Option A: summing resistors (R3, R5, R7) 1k → 4k99 0.1 % 0402 (row exists, RNCF0402BTE4K99). Same transfer, the DAC at its specified load, REF reaches −2.0 V, about 2.4 mA less per rail, bias-current error ±10 mV (removed by auto-zero). Inverter resistors (R1, R2) stay 1k, because at higher values U2A would need a compensation capacitor. Option B also fixes this (R7 4k99, R3/R5 10k). Part-number change; the row has no LCSC number (R-16) | fixed | fix, by option B (user 2026-12-12) | afb1da3 |
| AB-05 | internal | Amp Bias | bias DAC (U3) | risk | C | REF at power-up is set by the DAC's EEPROM: +0.5 V with the factory code 0x800, otherwise the last code stored. If +5V0AMP rises slower than 1 V/ms the EEPROM may not load, and the output is then undefined. So REF at reset can be anywhere from −1.8 to +3.0 V. The States requirement (laser safe with the DACs at their reset code) must therefore hold for every REF in that range | MCP4725 p.19 §5.4.1, p.20 §5.4.2, p.21 Table 5-3 | Comparison: check R-08 for REF from −1.8 V to +3.0 V. Firmware: send a General Call Reset after power-up (p.20) and store only a safe code in EEPROM | open (changed by option B, see "After the fixes": REF at reset is +3.0 V for an unprogrammed DAC, otherwise the stored code; check R-08 over −3.0 to +3.0 V) | | |
| AB-01 | internal | Amp Bias | inverter (U2A), summing resistor (R7), REF output | bug | D | Three notes on the sheet are out of date. "-2.5 V" at the inverter output: actually −3.0 V. "Iout(max) = 3.75 mA" at R7: actually 3.0 mA at REF = 0 V and about 4.8 mA at full code. "-2.5 V ≤ V(REF) ≤ 2.5 V": actually about −1.8 to +3.0 V. The net name +2V50REF (3.0 V) has the same origin, but it is an interface name the requirements accept, so it is not proposed here | Notes table; SchDoc text records 617–619 | Rewrite the three texts, for example "-3.0 V", "I(R7) = V(DAC)/1k, 5 mA max", "REF = 3.0 V - DAC: -1.8 V to +3.0 V". Text only, netlist unchanged | fixed (texts as in "Fixes made") | fix (user 2026-12-12) | 394ef56 |
| AB-06 | internal | Amp Bias | 3.0 V reference (U1), reference input bypass (C1) | risk | D | The reference's supply bypass is 100 nF; the datasheet "always" recommends 0.47 µF. The rail has a 10 µF capacitor (C4) on this sheet, but how far it is from U1 is a PCB question | REF30xx p.8 | Change C1 to 1 µF X7R 0402 (library row "CAP,Cer,1uF,10%,10V,X7R,0402", GRM155Z71A105KE01D, LCSC C528974); about 0.5 µF at 5 V bias. If the comparison finds switching ripple on +5V0AMP, also put 10 Ω (row exists) in series with U1's input: corner ≈ 16 kHz, where U1's supply rejection has fallen to about 25 dB. Part-number change: needs the user's OK | fixed (C1 1 µF; the 10 Ω stays conditional on the comparison) | fix (user 2026-12-12) | f56beb4 |
| AB-07 | internal | Amp Bias | bias DAC (U3), I2C harness port | note | D | The SDA and SCL wires end in open space and the I2C harness port is not wired to them, so the sheet does not show how U3 reaches the bus. The connection exists (U3 pins 4/5 are on I2C4_SDA / I2C4_SCL in the PCB netlist) through the harness definition | SchDoc records 295–297 (port at x = 100, labels at x = 320, no harness connector records); pins.csv | Draw a harness connector, or wire the labels to the port. That changes how an interface is drawn, so it is left to the designer and the comparison stage, not done in this window | open (for the user in Altium) | | |

## Proposed changes in detail (2026-12-12, for the user's decision)

Extra source used for this section: the MCP4726 datasheet (Microchip DS22272C, downloaded to the session scratch folder, not to the review store), read only as a candidate replacement part. Library rows were checked in ComponentLibrary (branch experimental/300mhz-probe).

### Two ways to fix the REF circuit (AB-02, AB-03, AB-04, AB-05 together)

**Option A: keep the bias DAC (U3, MCP4725) and change three resistors.**
- Summing resistors (R3, R5, R7): 1k → 4k99 0.1 % 0402 (row "RES,4k99,0.1%,0.063W,0402", RNCF0402BTE4K99).
- Transfer unchanged: REF = 3.0 V − V(DAC). The DAC now sees 4.99 kΩ, which matches the 5 kΩ its specifications assume (MCP4725 p.3), so full code reaches ≈ 5.0 V (p.9 Fig. 2-15) and REF spans about −2.0 to +3.0 V.
- Current: the DAC output drops from 3.0 to 0.6 mA, and U2A's sink through R3 from 3.0 to 0.6 mA, so about 2.4 mA less on each rail.
- Cost: bias current error at REF grows from ±2 mV to ±10 mV (±2 µA × 4.99 kΩ, LM7332 p.6), static and removed by auto-zero. U2B keeps a noise gain of 3 and is still stable into C8.
- Does not fix AB-03: REF still moves 0.6 V per volt of +5V0AMP.
- If the comparison finds ripple on +5V0AMP, a filter in the DAC's supply (22 Ω, row RC0402FR-0722RL, plus 10 µF) gives a corner at 720 Hz. U3 draws ≤ 1.4 mA, so it drops ≤ 31 mV. It cuts ripple, not DC drift.

**Option B (recommended): a DAC with its own reference pin, locked to the 3.0 V reference.**
- Bias DAC (U3): MCP4725A0T-E/CH → MCP4726A0T-E/CH.
  - Same SOT-23-6 package and pins 1–5 (DS22272C p.33). Pin 6 changes from A0 to VREF.
  - The "A0" order code is fixed at address 1100000 = 0x60 (p.83), so the address required by the Interfaces section is kept.
  - The footprint SOTFL95P260X145-6 of the MCP4725 row can be reused.
- Pin 6: COM → +2V50REF. Buffered VREF accepts 0.01 V to VDD − 0.04 V (p.36), so 3.0 V from a 5.0 V supply fits. U1 is powered from the same +5V0AMP, so VREF can never exceed VDD.
- Configuration stored once in the DAC's EEPROM by firmware: VREF1:VREF0 = 11 (VREF buffered), G = 0 (gain 1). V(DAC) = 3.0 V·D/4096.
- Summing resistors: R3 and R5 → 10k 0.1 % (row "RES,10k,0.1%,0.063W,0402", RNCF0402BTE10K0); R7 → 4k99 0.1 %. Inverter resistors (R1, R2) stay 1k.
- Transfer: REF = (R5/R3)·3.0 V − (R5/R7)·V(DAC) = 3.0 V·(1 − 2.004·D/4096).
  - D = 0 gives +3.00 V; D = 4095 gives −3.01 V; zero at D ≈ 2044 (0x7FC).
  - 1.47 mV per code at REF.
  - The DAC sees 4.99 kΩ and gives at most 3.0 V, i.e. ≤ 0.6 mA.
- What it fixes:
  - **AB-03:** both terms of REF now come from U1. At REF = 0 V, REF no longer depends on U1 (∂REF/∂Vref = REF/Vref = 0) nor on +5V0AMP, which now only enters through the DAC's own supply rejection. U1's noise also largely cancels at REF = 0 V, because it reaches U2B through both paths with opposite signs.
  - **AB-04:** range −3.0 to +3.0 V, covering the ±2.5 V the sheet note intended.
  - **AB-02:** the DAC at its specified load.
  - **AB-05:** an unprogrammed DAC starts at code 000h with VDD as reference (p.42), i.e. REF = +3.0 V, a defined value. The supply may ramp as slowly as 1 V/s (p.3) instead of needing ≥ 1 V/ms.
- Costs:
  - A new library row and symbol for MCP4726A0T-E/CH (pin 6 named VREF), and an LCSC number to find (R-16). This is a part-number change.
  - U3 pin 6 joins +2V50REF, an interface net. It adds a high-impedance input, but the review rules treat that net as an interface, so it needs your explicit OK and goes into the black box for the comparison.
  - The PCB needs U3 pin 6 re-routed from COM to +2V50REF (after the review).
  - U2B's noise gain rises to 1 + 10k/(10k ∥ 4.99k) = 4, which is still stable into C8 (more noise gain only adds phase margin).
  - Bias current error at REF is ±20 mV (±2 µA × 10 kΩ), static and removed by auto-zero.
  - Firmware must write the configuration once.
- Optional: inverter resistors (R1, R2) → 10k would save another 2.7 mA per rail. They would need a small C0G capacitor (about 10 pF) across R1, because the larger resistance and U2A's input capacitance add a pole near its 12 MHz crossover. Not proposed unless the battery budget (R-10) needs it.

**How the options compare** (drift over 0–50 °C at REF ≈ 0 V, auto-zero not repeated; resistor TCR assumed ±25 ppm/°C):

| | Now | Option A | Option B | Option B + matched thin-film array |
|---|---|---|---|---|
| REF range | −1.8 to +3.0 V | −2.0 to +3.0 V | −3.0 to +3.0 V | −3.0 to +3.0 V |
| Step at REF | 1.22 mV | 1.22 mV | 1.47 mV | 1.47 mV |
| REF per volt of +5V0AMP | −0.6 | −0.6 | DAC supply rejection only | same |
| U1 drift at REF | 3 mV typ, 10.5 mV max | same | cancels | cancels |
| Resistor ratio drift | 1.3 mV typ, 22.5 mV worst | same | same | ≤ 2.3 mV worst (5 ppm/°C tracking) |
| Op-amp and DAC drift | ≈ 1.6 mV typ | ≈ 1.6 mV typ | ≈ 1.4 mV typ | same |
| Total drift | ≈ 6 mV typ, ≈ 35 mV worst, + 0.6·Δ(+5V0AMP) | same | ≈ 3 mV typ, ≈ 25 mV worst | ≈ 3 mV typ, ≈ 4 mV worst |
| Draw per rail (at REF = 0 V) | ≈ 9 mA | ≈ 6.5 mA | ≈ 6.3 mA | same |
| Parts changed | — | 3 resistor values | DAC part number, pin 6 net, 3 resistor values | plus an array part and footprint |

The matched array is only worth it if the comparison shows the worst case matters.

### AB-04: what to decide

Add a REF line to the Amp Bias requirements, for example: "REF range at least −2.5 to +2.5 V; step ≤ 2 mV; drift between auto-zeros ≤ X mV over 0–50 °C". X follows from R-07 once the Front End black box gives REF's gain to the output. Example: at unity gain against ±0.5 V full scale, the whole ±1 % FS offset budget is ±5 mV, so REF should take about half, 2.5 mV. Typical units of option B meet that; the current circuit does not.

### AB-05: firmware and production steps (both options)

1. In production, store the code that gives REF ≈ 0 V in the DAC's EEPROM: about 0x99A now and with option A, about 0x7FC with option B. Store a different code if the comparison finds another REF value safer for the laser (R-08).
2. At boot, write the calibrated code to the DAC register (fast write) before the laser path is used. With the MCP4725, if +5V0AMP may rise slower than 1 V/ms, send a General Call Reset first (MCP4725 p.20). It also resets any other device on I2C4 that answers general call.
3. Do not write EEPROM on every auto-zero. Endurance is 1 million cycles, and a write takes 25–50 ms during which the DAC ignores commands (MCP4725 p.4).
4. Comparison: check R-08 for every REF the DAC can produce: −1.8 to +3.0 V now, −3.0 to +3.0 V with option B.

### AB-01: new note texts

Do this last, so the notes match whichever option is chosen. Write the texts in plain ASCII ("<=") and drop the `%UTF8%Text` copy of record 619.

| Record | Now | No change / option A | Option B |
|---|---|---|---|
| 618 (inverter output) | -2.5 V | -3.0 V | -3.0 V |
| 617 (over R7) | Iout(max) = 3.75 mA | I(R7) = V(DAC)/1k, 5 mA max (option A: /4k99, 1.0 mA max) | I(R7) = V(DAC)/4k99, 0.6 mA max |
| 619 (REF port) | -2.5 V ≤ V(REF) ≤ 2.5 V | REF = 3.0 V - V(DAC): -1.8 V (A: -2.0 V) to +3.0 V | REF = 3.0 V x (1 - 2 D/4096): -3.0 V to +3.0 V |
| 717 (test points) | ... TP6 REF = 3.0 V - DAC (U3) | unchanged | ... TP6 REF = 3.0 V - 2 x DAC (U3) |

The net name +2V50REF (3.0 V) could be renamed board-wide (e.g. +3V00REF) at Gate B. It is on four sheets, so not in this window.

### AB-06: reference supply

- Reference input bypass (C1): 100 nF → 1 µF X7R 10 V 0402 (row "CAP,Cer,1uF,10%,10V,X7R,0402", GRM155Z71A105KE01D, LCSC C528974). At 5 V bias this is roughly 0.5 µF, which meets the 0.47 µF recommendation (REF30xx p.8).
- A capacitor alone does not stop fast ripple. The REF30xx supply rejection is 80 dB at DC but only about 45 dB at 1 kHz, 25 dB at 10 kHz and 5 dB at 100 kHz (REF30xx p.5 PSRR curve, REF3025). Ripple above about 10 kHz on +5V0AMP therefore reaches +2V50REF almost unattenuated.
- If the comparison finds switching ripple on +5V0AMP, add 10 Ω in series with U1's input (row "RES,10R,1%,0.063W,0402", ERJ-2RKF10R0X). With 1 µF that gives a corner near 16 kHz. It drops at most 10 Ω × 25 mA = 0.25 V, leaving ≥ 4.7 V against the 3.05 V minimum (REF30xx p.3).

### AB-07: drawing the I2C link

The sheet's harness definition file (`Amp Bias.Harness`) reads `I2C=SDA,SCL`. That is how the labels reach the bus, but nothing on the sheet shows it. In Altium:
1. Place a harness connector of type I2C with entries SDA and SCL.
2. Wire the SDA and SCL wires to the two entries.
3. Run a signal harness from the connector to the I2C port.
4. Save. I then re-extract the netlist to confirm that U3 pin 4 is still on I2C4_SDA and pin 5 on I2C4_SCL, and that nothing else changed.

The toolkit has never written harness records, so this edit is for Altium, not for an outside edit.

## After the fixes (sheet at 394ef56)

This section is the internal check of the sheet as it now is. Rows not repeated here are unchanged from the sections above: U1 pins, U2 pins, decoupling, test access, the watch-list result.

**Circuit now.**
- Bias DAC (U3): MCP4726A0T-E/CH, with its reference pin VREF (pin 6) on +2V50REF.
- Firmware sets it once to VREF buffered, gain 1: V(DAC) = 3.0 V·D/4096.
- Summing resistors: R3 = R5 = 10k, R7 = 4k99 (all 0.1 %). Inverter resistors R1 = R2 = 1k as before.
- REF = (R5/R3)·(R1/R2)·3.0 V − (R5/R7)·V(DAC) = 3.0 V·(1 − 2.004·D/4096).
- Reference input bypass (C1): 1 µF.

**Pin table, bias DAC (U3, MCP4726A0T-E/CH, DS22272C).** The symbol's pin numbers match the SOT-23-6 pinout (p.33).

| Pin | Name | Net | Datasheet requires | OK |
|---|---|---|---|---|
| 1 | VOUT | NetR7_1 | Specs at RL = 5 kΩ, CL = 100 pF (p.4). Here 4.99 kΩ to a virtual ground, V(DAC) 0 to 3.0 V, ≤ 0.60 mA. Abs max 40 mA (p.3) | ✓ |
| 2 | VSS | COM | ground | ✓ |
| 3 | VDD | +5V0AMP | 2.7–5.5 V (p.4); abs max 6.5 V (p.3). Bypass C7 100 nF (C4 10 µF on the rail) | ✓ |
| 4, 5 | SDA, SCL | I2C4_SDA, I2C4_SCL | VIH ≥ 0.7·VDD = 3.5 V, VIL ≤ 0.3·VDD (p.6), the same as before; ±2 mA input current abs max (p.3); pull-ups elsewhere (R4, R6 Omit) | ✓ if pulled up to ≥ 3.5 V (black box) |
| 6 | VREF | +2V50REF | Buffered: 0.01 V to VDD − 0.04 V (p.36); 3.000 V with VDD 5.0 V gives 1.96 V margin. Abs max VSS − 0.3 V to VDD + 0.3 V (p.3); U1 runs from +5V0AMP, so VREF ≤ VDD in every state. Sink current ≤ 40 µA abs max (p.3); the unbuffered ladder (≈ 210 kΩ, p.36) would take 14 µA | ✓ |

Address: order code A0 = 1100000 = 0x60 (p.83), as the Interfaces section requires.

**Values.**

| Quantity | Formula and numbers | Result | Worst case | OK |
|---|---|---|---|---|
| REF top (code 000h) | 3.0 V × (1 − 0) | +3.000 V | DAC zero-scale error ≤ 30.8 LSB × 0.73 mV = 22.6 mV (p.4, stated with VDD as reference) × 2.004 = 45 mV, plus U1 19 mV, VOS 24 mV, IB 22 mV and two ratios 12 mV → ≥ +2.88 V | ✓ |
| REF bottom (code FFFh) | 3.0 × (1 − 2.004 × 4095/4096) | −3.010 V | DAC full-scale error ≤ 82 LSB = 60 mV (p.4) × 2.004 = 120 mV, plus U1 19 mV, VOS 24 mV, IB 22 mV and three ratios 18 mV → ≤ −2.81 V | ✓ covers the ±2.5 V the sheet originally intended |
| Step at REF | 2.004 × 3.0 V/4096 | 1.47 mV | — | ✓ |
| Zero code | D = 4096/2.004 | ≈ 2044 (0x7FC) | Static errors at the zero: VOS ±4 mV × noise gain 2 (U2A, then gain 1) + ±4 mV × noise gain 4 (U2B) = ±24 mV; IB ±2 µA × R5 10 kΩ = ±20 mV and × R1 1 kΩ = ±2 mV; ratios 3 × ±0.2 % × 3.0 V = ±18 mV; DAC zero-scale + gain errors × 2.004, about ±60 mV. Total about ±125 mV, so the zero code lies within about ±85 codes of 2044. U1's ±6 mV cancels at the zero | ✓ |
| Sensitivity to U1 at REF = 0 V | ∂REF/∂Vref = REF/Vref | 0 | — | ✓ AB-03 |
| Sensitivity to +5V0AMP | through the DAC's supply rejection only (no PSRR figure in DS22272C) | small, not quantified | ? | ✓ (no longer ratiometric) |
| Drift 0–50 °C at REF ≈ 0 V | U1 cancels. Resistor ratios: 1.3 mV typ, 22.5 mV worst (TCR ±25 ppm/°C assumed, as above). VOS drift 2.5 µV/°C × (2 + 4) × 50 °C = 0.75 mV. DAC offset drift ±2 ppm/°C of 3.0 V × 2.004 × 50 °C = 0.6 mV; gain drift −3 ppm/°C (p.4) × 1.5 V × 2.004 × 50 °C = 0.45 mV | ≈ 3 mV typ | ≈ 25 mV worst (resistor TCR dominates) | AB-04: budget still to be set |
| +5V0AMP draw | U1 0.042 + R2 3.0 + U3 0.21 + V(DAC)/4.99k + U2 2.7 + U2B sourcing max(0, REF)/10k [mA] | 6.25 mA at REF = 0 V (V(DAC) = 1.50 V) | Code 000h: 0.059 + 3.006 + 0.40 + 0 + 4.46 + 0.30 = 8.2 mA; code FFFh: 0.059 + 3.006 + 0.40 + 0.60 + 4.46 + 0 = 8.5 mA. Plus REF's external load and other sheets' load on +2V50REF | ✓ (was 9.0 / 12.7 mA) |
| −5V0AMP draw | U2 2.7 + R1 3.0 + R3 3.0/10k + U2B sink max(0, −REF)/10k [mA] | 6.0 mA at REF = 0 V | 4.46 + 3.0 + 0.3 + 0.3 = 8.1 mA | ✓ (was 8.7 / 12.3 mA) |
| Resistor power | R7 ≤ 3.0²/4.99k; R3, R5 ≤ 3.0²/10k | 1.8 mW; 0.9 mW | 63 mW rating | ✓ |
| Reference input bypass (C1) | 1 µF X7R 10 V 0402 | ≈ 0.5 µF at 5 V bias | REF30xx p.8: 0.47 µF | ✓ AB-06 |

**Dynamics.**
- Summing amp (U2B): noise gain is now 1 + 10k/(10k ∥ 4.99k) = 4.0. It still drives C8 = 10 µF; a higher noise gain only lowers the loop crossover (about 8 kHz by the estimate above) and adds phase margin. ✓
- Inverter (U2A): unchanged, but now loaded by R1 1k ∥ R3 10k = 0.9 kΩ (3.3 mA). ✓
- Noise at REF: U1's noise reaches U2B through both paths with opposite signs, so at REF = 0 V it largely cancels within the shared bandwidth.
  - LM7332: about 67 nV/√Hz (14.7 nV/√Hz × noise gains 2 and 4) → about 8.5 µVrms in 16 kHz.
  - 10k resistors: 12.8 nV/√Hz each, negligible.
  - DAC noise: not given in DS22272C.
  - Well inside R-14 at any plausible gain from REF to the output. ✓

**States.**
- Power-up, unprogrammed DAC: factory configuration is VDD as reference, gain 1, normal mode, code 000h (p.42). V(DAC) = 0, so REF = +3.0 V until firmware writes the configuration and code.
- Power-up, programmed DAC: the stored configuration and code are loaded at POR, so REF = the stored value.
- Supply ramp: as slow as 1 V/s is allowed (p.4), against ≥ 1 V/ms for the MCP4725.
- Below VPOR ≈ 2.2 V (p.4): the output is off.
- REF can therefore be anywhere from −3.0 to +3.0 V at reset; the comparison must check R-08 over that range (AB-05).
- Single-rail states: unchanged, REF sits near 0 V.
- I2C back-feeding with +5V0AMP off: unchanged.
- VREF with +5V0AMP off: U1 is off too, so nothing is driven into pin 6.

**Notes and names now.** "-3.0 V" at U2A out ✓; "Iout(max) = 0.6 mA" over R7 ✓ (2.999 V / 4.99 kΩ); "-3.0 V ≤ V(REF) ≤ 3.0 V" at the REF port ✓ (nominal; guaranteed at least −2.81 to +2.88 V); test-point note "TP6 REF = 3.0 V - 2 x DAC (U3)" ✓. The net name +2V50REF (3.0 V) is unchanged; a board-wide rename is for Gate B.

**Interface change for the comparison.** U3 pin 6 is a new pin on +2V50REF, a net in `ports.csv`. It is a high-impedance buffered input; in unbuffered mode it would draw ≈ 14 µA. The user approved this as part of option B on 2026-12-12, and the black box records it.

**What the PCB needs** (after the review, through Update PCB):
- U3's part number changes; the footprint does not.
- U3 pin 6 moves from COM to +2V50REF, so its copper must be re-routed.
- R3, R5, R7 and C1 change value on the same footprints.

**Firmware needs.** Once, write VREF1:VREF0 = 11 (buffered) and G = 0 into the DAC's EEPROM (DS22272C p.42) together with the zero code (≈ 0x7FC, or a safer code if the comparison finds one). At boot, write the calibrated code before the laser path is used.

## Fixes made

| Finding | Change | Commit | Verified |
|---|---|---|---|
| AB-03 (and AB-02, range part of AB-04) | Bias DAC (U3) MCP4725A0T-E/CH → MCP4726A0T-E/CH (UniqueID XFAHQGWR kept, pin 6 renamed VREF); U3 pin 6 moved from COM to +2V50REF (wire to COM shortened, its junction removed, new stub and +2V50REF power port); R3, R5 → RES,10k,0.1%,0.063W,0402; R7 → RES,4k99,0.1%,0.063W,0402. Library row and symbol: ComponentLibrary 65c7dd6 | afb1da3 | Netlist: only U3.6 moved from COM to +2V50REF. Other streams byte-identical, load and save reproduce the bytes, no duplicate UniqueIDs. Render checked |
| AB-03 follow-up | Removed an empty field my first edit left before ComponentDescription in R3, R5, R7 | 3f54146 | Netlist unchanged; round trip identical |
| AB-06 | C1 → CAP,Cer,1uF,10%,10V,X7R,0402 (symbol CAP,NPOL draws the same as the old one) | f56beb4 | Netlist unchanged; round trip identical |
| AB-01 | Notes: "-2.5 V" → "-3.0 V"; "Iout(max) = 3.75 mA" → "Iout(max) = 0.6 mA"; "-2.5 V ≤ V(REF) ≤ 2.5 V" → "-3.0 V ≤ V(REF) ≤ 3.0 V" (both stored keys); test-point note "TP6 REF = 3.0 V - DAC" → "TP6 REF = 3.0 V - 2 x DAC". The longer texts proposed earlier were not used, because they would run into the REF label and port | 394ef56 | Netlist unchanged; round trip identical; render checked |

All edits were made from outside Altium with Altium closed. Altium has not opened the edited sheet yet.

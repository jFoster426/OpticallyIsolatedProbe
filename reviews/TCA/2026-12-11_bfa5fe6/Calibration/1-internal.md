# Calibration - internal review (TCA, review 2026-12-11_bfa5fe6)

Reviewed: 2026-12-12 | Sheet as of commit bfa5fe6 (unchanged at HEAD f491712); after fixes: **836b184** (fixes fcbe1f2, 1353b91, ac967c1, 836b184; library row ComponentLibrary bc8fbe5). The sections up to "Findings" describe the sheet as reviewed (bfa5fe6). "Sheet after the fixes" at the end describes it as it now is.
Inputs used: input pack (`input/`), the full note text read from `Calibration.SchDoc` (the long note runs off the edge of `sheet.png`), datasheets: LM7332 (SNOSAV4C, rev. Aug 2026), MCP4725 (DS22039D), Hirose U.FL; requirements sections Board, Interfaces, States and safety, Calibration, Accepted compromises; the two watch-list rows that name Calibration.
Not used: other sheets, `findings.md`, other black boxes, Gate A notes, `mechanical-checks.md`. **Notes from memory:** this window ran from another project, and that project's memory index was loaded into context automatically. The index carries one-line notes about earlier TCA work (part choices and changes). None of them was used here, and no memory topic file about TCA was opened. One tools note (how to render datasheet pages on this machine) was read for method only.

Convention: CAL full scale (FS) is taken as 1 V, from "±1 V at J10 is full scale" in the Calibration requirement. So CAL-01 (±0.3 % FS) is **±3 mV**. If FS meant the 2 V span, every "% FS" below halves. V_REF is the voltage on the net `+2V50REF`, taken as 3.000 V from the sheet notes and the Calibration requirement (see CA-08). V_5V is the voltage on `+5V0AMP`. Finding IDs use `CA-` (not `C-`, which reads like a capacitor, nor `CAL-`, which is the requirement prefix).

## Job

The sheet makes a DC calibration level, CAL, set over I2C. A 12-bit DAC and a reference inverter feed a summing amplifier: CAL = 0.332 × (V_REF − V_DAC). CAL goes to the calibration relay on the Switch sheet; that relay feeds it to the laser driver in place of the probe signal. A U.FL (J10) on CAL also lets a generator drive the laser path directly (R45 lifted, R59 fitted as 49.9 Ω), and TP8 lets the level be measured.

This matches the job in the requirements, except that the requirement's formula holds only into an open circuit (CA-03).

Requirements that apply: CAL-01 (CAL known to ±0.3 % FS, 0–50 °C), via R-06 (gain accuracy after scope-end calibration). Also R-08 and States (CAL must not overdrive the laser in any state, though K1 at rest keeps CAL away from it), R-10 (battery: this sheet's rail current), R-11 (0–50 °C), R-16 (JLC parts). The Interfaces section sets the calibration DAC (U10) at I2C address 0x61. R-13/R-14 (bandwidth, noise) do not apply directly: in normal use the relay at rest isolates CAL.

## Signal path

1. **Reference inverter (U9A, R24, R8):** V_A = −(R8/R24) × V_REF = −3.000 V. R24 runs from `+2V50REF` into U9A's virtual ground.
2. **Calibration DAC (U10, MCP4725A0T-E/CH):** V_DAC = V_5V × code/4096, 0 to V_5V. Its reference is its own supply, `+5V0AMP` (MCP4725 p.1, p.13 §3.2, p.19 §5.3). Address pin A0 is tied high, giving 0x61.
3. **Summing amplifier (U9B, R25, R29, R27):** V_B = −R27 × (V_A/R25 + V_DAC/R29) = 0.332 × (V_REF − V_DAC). The summing node is a virtual ground, so R29 loads the DAC with 1 kΩ to 0 V, and R25 loads U9A.
4. **Output (R45 100 Ω):** from V_B onto the CAL net, which leaves through port `CAL` to the Switch sheet. On the CAL net: J10 (U.FL, injection), R59 (Omit, 49.9 Ω termination for injection) and TP8.
5. **I2C (R26, R28 10 kΩ):** pull-ups to `+5V0AMP` on SDA and SCL (nets I2C4_SDA/SCL).

Overall sign: a higher DAC code gives a lower CAL.

## Pin table

| Part | Pin | Name | Net | Datasheet requires | OK | Ref |
|---|---|---|---|---|---|---|
| calibration DAC (U10) | 1 | VOUT | NetR29_1 (R29 to U9B's virtual ground) | 0 V to VDD. Accuracy specified at RL = 5 kΩ to VSS, CL = 100 pF (p.3); drives ≤1000 pF ∥ 5 kΩ (p.3, p.19); output sags below about 3.5 kΩ (p.19 §5.1.2, Fig. 2-15 p.9) | ✗ 1 kΩ load, up to 5.0 mA | CA-04 |
| calibration DAC (U10) | 2 | VSS | COM | ground, low-impedance (p.13) | ✓ | |
| calibration DAC (U10) | 3 | VDD | +5V0AMP | 2.7–5.5 V operating, 6.5 V abs max (p.3). **Also the DAC reference** (p.13 §3.2, p.19 §5.3). 0.1 µF + 10 µF within 4 mm (p.13, p.34) | ✓ supply; ✗ as a reference | CA-01 |
| calibration DAC (U10) | 4 | SDA | I2C4_SDA | open-drain, pull-up to VDD (p.13). VIH ≥ 0.7 VDD = 3.5 V, VIL ≤ 0.3 VDD = 1.5 V, VOL ≤ 0.4 V at 3 mA (p.4). Pin limits −0.3 V to VDD + 0.3 V, ±2 mA (p.3) | ✓ R26 10 kΩ to +5V0AMP | black box |
| calibration DAC (U10) | 5 | SCL | I2C4_SCL | as SDA | ✓ R28 10 kΩ to +5V0AMP | black box |
| calibration DAC (U10) | 6 | A0 | +5V0AMP | VA0-Hi ≥ 0.8 VDD (p.4). Address 1100 A2 A1 A0; the A0 ordering option sets A2 A1 = 00 (p.27, p.47), so A0 = 1 gives 1100001 = **0x61** | ✓ matches the Interfaces requirement | |
| calibration DAC (U10) | – | C30 | +5V0AMP | 0.1 µF ceramic at VDD (p.13) | ✓ C30 100 nF; the 10 µF is C16 on the same rail (placement not checked here) | |
| cal amplifier (U9) | 1 | OUT A | NetR8_2 | swing within 0.35 V of either rail at 2 kΩ (p.6); ±60 mA with 1 V headroom (p.14) | ✓ −3.0 V, sinks 6.0 mA, 2 V headroom | |
| cal amplifier (U9) | 2 | IN− A | NetR8_1 | CMVR (V−) − 0.1 V to (V+) + 0.1 V (p.6); input current ≤ 10 mA beyond rails (p.4) | ✓ virtual ground, 0 V | |
| cal amplifier (U9) | 3 | IN+ A | COM | as above | ✓ 0 V | |
| cal amplifier (U9) | 4 | V− | −5V0AMP | VS = V+ − V− = 2.7–32 V (p.5), 33 V abs max (p.4); 0.01 µF close plus > 4.7 µF (p.20) | ✓ 10 V; C32 100 nF + C33 10 µF | |
| cal amplifier (U9) | 5 | IN+ B | COM | CMVR | ✓ 0 V | |
| cal amplifier (U9) | 6 | IN− B | NetR25_2 | CMVR | ✓ virtual ground | |
| cal amplifier (U9) | 7 | OUT B | NetR27_2 | swing as pin 1 | ✓ +1.0 to −0.66 V, ≤ 3.1 mA | |
| cal amplifier (U9) | 8 | V+ | +5V0AMP | as pin 4 | ✓ C10 100 nF + C16 10 µF | |
| injection U.FL (J10) | 1 | RF | CAL | 50 Ω, DC–6 GHz (Hirose p.1) | ✓ (which footprint pad is the centre contact was not checked here) | |
| injection U.FL (J10) | 2 | GND | COM | ground | ✓ | |
| CAL test point (TP8) | 1 | TP | CAL | – | ✓ | |

The symbol pinouts match the datasheets for the packages ordered: MCP4725 SOT-23-6 Table 3-1 (p.13), LM7332 DGK (VSSOP-8) Fig. 4-1 (p.3). The no-ERC markers on U9 pins 2 and 6 only silence "no driving source".

## Values worked out again

| Quantity | Formula and numbers | Result | Worst case (tolerance, 0–50 °C) | Requirement | OK |
|---|---|---|---|---|---|
| Inverter gain | −R8/R24 = −1k/1k | −1.000 → V_A = −3.000 V | ratio ±0.2 %; U9A output impedance adds about +0.17 % typ, +0.5 % worst (below) | – | ✓ |
| Summing gains | R27/R25 = R27/R29 = 332/1000 | k = 0.3320 | each ratio ±0.2 % | – | ✓ |
| Transfer | V_B = R27 × (V_REF × (R8/R24)/R25 − V_DAC/R29) | CAL = 0.332 × (V_REF − V_DAC) (unloaded) | see error budget | Calibration job text | ✓ (unloaded; CA-03) |
| R27 for +FS at code 0 | k = 1.0 V / 3.0 V = 0.3333 → 333 Ω; 332 Ω chosen | +0.996 V at code 0 (99.6 % FS) | – | ±1 V FS | ✓ |
| CAL vs code (V_5V = 5.000 V) | code 0 / 100 / 2048 / 2458 / 3900 / 4095 | +0.996 / +0.955 / +0.166 / 0.000 / −0.585 / −0.664 V | the negative end moves 33 mV per 0.1 V of V_5V; the DAC sags above about code 3900 at 1 kΩ (Fig. 2-15) | – | range is asymmetric: CA-06 |
| Code for CAL = 0 | 4096 × V_REF / V_5V = 4096 × 3/5 | 2457.6 | moves with V_5V (CA-01) | – | – |
| Resolution | 0.332 × 5.0 V / 4096 | 0.41 mV per LSB = 0.04 % FS | INL ±14.5 LSB max (p.3) = ±5.9 mV at CAL | – | ✓ |
| Sensitivity to V_REF | ∂CAL/∂V_REF = R27·R8/(R24·R25) | 0.332 V/V at every code | – | – | interface (black box) |
| Sensitivity to V_5V | ∂CAL/∂V_5V = −0.332 × code/4096 | −0.008 (code 100), −0.199 (code 2458), −0.324 (code 4000) V/V | – | CAL-01: ±3 mV ⇒ V_5V held to ±9 mV (code 4000) … ±15 mV (CAL ≈ 0) | ✗ CA-01 |
| Load divider (note: 10 k bleed R38) | R38/(R38 + R45 + Zout_U9B) = 10 000/(10 000 + 100 + ~1) | 0.9900 (−1.00 %) | R38 tolerance × 1 % (unknown, other sheet) | CAL-01 ±0.3 % | ✗ CA-03 |
| Reference current | V_REF / R24 = 3.0 V / 1 kΩ | 3.00 mA, constant | ±0.1 % | – | heavy: CA-04 |
| U9A output current | V_A/R8 + V_A/R25 = 3 mA + 3 mA | sinks 6.0 mA | – | – | heavy: CA-04 |
| DAC output current | V_DAC / R29 | ≤ 5.0 mA (code 4095) | 5× the 5 kΩ spec load | MCP4725 p.3 | ✗ CA-04 |
| U9B output current | V_B/R27 + V_B/(R45 + 10 k) | +3.1 mA (code 0) … −2.0 mA (code 4095) | – | – | ✓ |
| Noise gains | U9A: 1 + R8/R24; U9B: 1 + R27/R25 + R27/R29 | 2.000; 1.664 | – | – | ✓ |
| U9 closed-loop output impedance (estimate) | Zo_OL ≈ 6.5 kΩ below 2 kHz (Fig. 5-31 p.13). Unloaded A_OL = A_OL(10 kΩ) × (10 k + 6.5 k)/10 k: 80 dB typ, 70 dB min (p.6) → 16 500 typ, 5 200 min. Zcl = Zo/(1 + A·β) | U9A (β = 0.5): 0.79 Ω typ, 2.5 Ω worst; × 6 mA = 4.7 / 15 mV on V_A → **1.6 / 5.0 mV on CAL**. U9B (β = 0.601): 0.66 / 2.1 Ω; × V_B/R27 → **−0.20 % / −0.65 % gain on CAL** | estimate; drifts with A_OL | – | ✗ CA-04 |
| Resistor power | R29: V_DAC²/R29 ≤ 25 mW; R24, R8, R25: 9 mW each; R27 ≤ 3 mW | R29 at 40 % of its 63 mW rating | R29 self-heats roughly 10–30 °C at high codes (0402 rating 63 mW at 70 °C, 155 °C max element): R27/R29 shifts 0.03–0.08 % → up to about 1 mV on CAL, nonlinear in code | – | ✗ CA-04 |
| I2C pull-ups | 5 V / 10 kΩ per line when low; t_r = 0.8473 × R × C | 0.5 mA per line; ≤ 1000 ns (100 kHz) needs C_bus ≤ 118 pF; ≤ 300 ns (400 kHz) needs ≤ 35 pF (these pull-ups alone) | ±5 % R | – | ✓ (bus totals: comparison) |

### Error budget for CAL against CAL-01 (±3 mV)

Each entry is the source's limit times its sensitivity from the table above (worst: linear sum of magnitudes; typ: root-sum-square). Datasheet limits: DAC offset 0.02 % typ / 0.75 % FSR max, gain error −0.1 % typ / ±2 % FSR max, INL ±2 / ±14.5 LSB (MCP4725 p.3); op-amp Vos ±0.35 / ±4 mV, Ib about 0.33 µA typ (Fig. 5-25) / ±2 µA max (LM7332 p.6, p.12). Resistors ±0.1 % each, as ordered. The offset of U9A reaches CAL × 0.664; the offset of U9B × 1.664. Ib flows through R8 (× 0.332) and through R27.

**Untrimmed** (CAL taken as given by the formula):

| Source | code 100 (CAL +0.955 V) worst / typ | code 2458 (CAL 0 V) worst / typ | code 4000 (CAL −0.625 V) worst / typ |
|---|---|---|---|
| DAC offset | 12.5 / 0.3 mV | 12.5 / 0.3 | 12.5 / 0.3 |
| DAC gain error | 0.8 / 0.04 | 19.9 / 1.0 | 32.4 / 1.6 |
| DAC INL | 5.9 / 0.8 | 5.9 / 0.8 | 5.9 / 0.8 |
| Resistor ratios (0.1 %) | 4.0 / 2.0 | 4.0 / 2.0 | 5.2 / 2.5 |
| U9 offsets | 9.3 / 0.6 | 9.3 / 0.6 | 9.3 / 0.6 |
| U9 bias currents | 1.3 / 0.2 | 1.3 / 0.2 | 1.3 / 0.2 |
| U9 output impedance (estimate) | 11.5 / 2.6 | 5.3 / 1.7 | 9.4 / 2.1 |
| DAC ROUT (1 Ω) × load | 0.04 / 0.04 | 1.0 / 1.0 | 1.6 / 1.6 |
| **Total (worst: linear sum; typ: RSS)** | **45 / 3.4 mV** | **59 / 3.2 mV** | **78 / 4.1 mV** |

Untrimmed, the sheet's own errors reach 4.5–7.8 % FS worst case and 0.32–0.41 % FS typical, against ±0.3 % FS. That is before V_REF, V_5V and the R45 load. CAL-01 needs a one-time measurement of CAL per board (CA-02).

**After a one-time measurement at 25 °C** (what is left is drift over 0–50 °C, ΔT = ±25 °C):

| Source | worst | typ |
|---|---|---|
| Resistor TCR, ±25 ppm/°C each (assumed from the part-number codes RT0402B**R E**…, RNCF0402B**T**E…; no datasheet in the pack), R27 is a different maker from R25/R29 so the ratios need not track | 2.5–3.3 mV | 1.2–1.5 mV |
| DAC offset drift ±2 ppm/°C, gain drift −3 ppm/°C (p.3) | 0.1–0.2 | 0.1 |
| U9 Vos drift: 2.5 µV/°C typ (p.6), no maximum given; 10 µV/°C assumed worst | 0.6 | 0.15 |
| U9 bias-current drift (20 % assumed) | 0.3 | 0.02 |
| U9 output-impedance error drift (25 % of the static error assumed) | 1.3–2.9 | 0.4–0.9 |
| **Sheet total (worst linear / typ RSS)** | **4.8–6.7 mV** | **1.3–1.7 mV** |
| plus, from other sheets: 0.332 × ΔV_REF; (0.008…0.324) × ΔV_5V | see CA-01 | |

Even after the measurement, the worst case misses ±3 mV. The typical case leaves about √(3² − 1.7²) ≈ 2.5 mV RSS for V_REF and V_5V together. With V_5V at a sensitivity of up to 0.324 V/V, that means `+5V0AMP` must hold within about ±5 mV (±0.1 %) between the bench measurement and use. That is CA-01.

### Rail currents drawn by this sheet

| Rail | code 0 | code 2458 | code 4095 | Made of |
|---|---|---|---|---|
| +5V0AMP | 6.0 typ / 8.0 max mA | 5.9 / 8.0 | 7.9 / 10.0 | U9 Iq 2.7 typ / 4.46 max over temp (p.6); U10 IDD 0.21 / 0.40 (p.3); U10 sourcing V_DAC/R29; U9B sourcing V_B/R27; + up to 1 mA in the I2C pull-ups while a line is low |
| −5V0AMP | 8.7 / 10.5 | 8.7 / 10.5 | 10.7 / 12.5 | U9 Iq; U9A sinking 6.0 mA (always); U9B sinking at codes above 2458 |
| +2V50REF | 3.0 mA | 3.0 | 3.0 | R24 into U9A's virtual ground (+ U9A Ib ≤ 2 µA) |

These currents flow all the time. The relay at rest keeps CAL unused, but nothing on this sheet can be shut down except U10's output stage, and U9A's 6 mA does not change with U10's state.

## Ratings and states

| Part | State | Sees | Limit (page) | OK |
|---|---|---|---|---|
| calibration DAC (U10) | normal | VDD = +5V0AMP; VOUT into 1 kΩ to virtual ground, ≤ 5.0 mA | VDD 2.7–5.5 V, abs 6.5 V; output pins ±25 mA (p.3) | ✓ rating; ✗ accuracy load (CA-04) |
| calibration DAC (U10) | power-up | loads the code and power-down bits from EEPROM; factory default 0x800 = mid-scale, PD = 00 (p.21 Table 5-3) → V_DAC = 2.5 V → **CAL = +0.166 V**. The EEPROM load is guaranteed only if VDD ramps ≥ 1 V/ms (p.4, p.20 §5.4.2); otherwise the output code is undefined until a write or a General Call Reset | any code gives CAL within −0.66…+1.0 V once both rails are up | ✓ (firmware writes the code before use: black box) |
| calibration DAC (U10) | power-down modes PD = 01/10/11 | VOUT to VSS through 1 k/100 k/500 kΩ (p.20) → V_DAC = 0 → CAL = +0.996 V | – | ✓ (not a low-power state for the sheet: U9 stays on) |
| calibration DAC (U10) | −5V0AMP and V_REF up, +5V0AMP at 0 V | U9B's summing node falls to about −0.7 V (V_A = −3 V through R25 against R27 to U9B's output, stuck near 0 V), so U10 VOUT is pulled below VSS through R29 | −0.3 V abs; ±2 mA input / ±25 mA output pin current (p.3) | ✓ within current: the clamp passes about 0.2 mA (VOUT about −0.5 V). Outside the −0.3 V voltage rating, but current-limited by R29 |
| calibration DAC (U10) | +5V0AMP at 0 V, I2C lines pulled high elsewhere | SDA/SCL above VDD → U10's clamp diodes and R26/R28 feed +5V0AMP | ±2 mA per input pin (p.3) | ✓ if the other side limits the current to ≤ 2 mA (black box, watch list) |
| cal amplifier (U9) | normal | ±5 V supplies, outputs −3.0 V and −0.66…+1.0 V, inputs at 0 V | p.4–p.6 | ✓ |
| cal amplifier (U9) | +5V0AMP up, −5V0AMP at 0 V | runs 0…5 V; both outputs try to go negative and sit near 0 V; inputs stay inside the rails | CMVR, ±10 mA (p.4) | ✓ CAL ≈ 0 to +0.35 V |
| cal amplifier (U9) | −5V0AMP up, +5V0AMP at 0 V | runs −5…0 V; U9A makes −3 V; U9B wants +1 V, sits near 0 V | as above | ✓ CAL ≈ 0 V |
| cal amplifier (U9) | ±5V0AMP at 0 V, +2V50REF up | R24 drives U9A pin 2 above V+ → (3.0 − 0.5)/1 kΩ ≈ 2.5 mA through U9A's clamp into +5V0AMP | input current ≤ 10 mA (p.4, p.17) | ✓ (back-feeds +5V0AMP: black box) |
| cal amplifier (U9) | either supply floating instead of at 0 V | U9's 2.7 mA quiescent current charges the floating rail's 10 µF; outputs not defined | – | CAL bounded only by the rails, −5…+5 V: stated in the black box for the Switch/E-O sheets |
| CAL net | generator into J10 with R45 still fitted, board powered | U9B holds V_B through 100 Ω; ±1 V generator → ≤ 13 mA | U9 short-circuit ≥ ±50 mA (p.6) | ✓ |
| CAL net | generator into J10, R45 fitted, board unpowered | through R45 into U9B's output clamps: (1 − 0.5)/(50 + 100) ≈ 3.3 mA | ≤ 10 mA guidance (p.17) | ✓ for ±1 V; the note's "lift R45" avoids it |
| R29 | normal, code 4095 | 25 mW | 63 mW (0402) | ✓ rating; self-heating error CA-04 |
| R24, R8, R25 | normal | 9 mW each | 63 mW | ✓ |
| R59 when fitted as 49.9 Ω | injection, ±1 V | 20 mW | 63 mW | ✓ |
| C16, C33 (10 µF 50 V X5R 1206) | 5 V bias | 10 % of rating; keeps most of its capacitance | – | ✓ |
| C10, C30, C32 (100 nF 25 V X7R 0402) | 5 V bias | 20 % of rating | – | ✓ |
| U9 package | normal | about 51 mW (27 mW quiescent + 12 mW U9A + 12 mW U9B) × 169.6 °C/W ≈ 9 °C rise (p.5) | Tj 150 °C | ✓ |

R-08 and States: CAL reaches the laser path only through the relay (K1), which at rest selects the probe input (States). With both rails up, CAL stays within −0.70…+1.01 V at any code (adverse tolerances, V_5V = 5.0 V; the negative end grows 33 mV per +0.1 V on +5V0AMP). With a rail missing it stays between COM and the live rail. With a rail floating it is bounded only by ±5 V. Whether that is safe for the laser is a question for the Switch and E-O sheets. This sheet only states the bounds (black box).

## Dynamics

- **Stability.** U9A runs at noise gain 2 and U9B at 1.664. The LM7332 is unity-gain stable (fu = 11 MHz at G = +1, p.7) and "drives unlimited capacitive loads" (p.14). R45 (100 Ω) isolates U9B from the CAL net's capacitance (relay, trace, J10, TP8). Fig. 5-32 (p.13) shows ≤ 25 % small-signal overshoot with 50 Ω isolation. Feedback goes to the inverting inputs on both halves (R8: pin 1 → 2; R27: pin 7 → 6). ✓
- **Bandwidth and settling.** CAL is a DC source. U9B's closed-loop bandwidth is about 24 MHz/1.664 ≈ 14 MHz, slewing at 35 V/µs (p.6–7). A code change settles in the DAC's 6 µs (400h→C00h, 0.55 V/µs, p.3), so CAL is ready about 10 µs after the I2C write's ACK. CAL cannot be used as a fast step source.
- **Noise.** U9 en ≈ 11 nV/√Hz above 10 kHz (Fig. 5-28 p.12) × 1.664 = 18 nV/√Hz. U9A adds 11 × 2 × 0.332 = 7 nV/√Hz, and resistors and in × R about 3 nV/√Hz. Total about 20 nV/√Hz; over a 22.7 MHz noise bandwidth (14 MHz × 1.57) that is about 95 µV rms = 0.01 % FS. To this add the DAC's own noise (not specified in the MCP4725 datasheet), 0.332 × the noise on `+2V50REF`, and (0.008…0.324) × the noise on `+5V0AMP` (the DAC reference, CA-01). The LM7332's PSRR ≥ 78 dB (p.6) makes −5V0AMP noise negligible. In CAL mode the scope end can average, so noise is not the limit; drift is.
- **R-13/R-14.** In normal use CAL is behind the open relay contact. How much of CAL's noise couples into the signal path through the contact capacitance is for the Switch sheet; the black box gives CAL's source impedance and noise for that.

## Notes and names checked

| Text on the sheet | What the parts give | OK |
|---|---|---|
| "−2.5 V" at U9A's output | −(R8/R24) × V_REF = **−3.0 V** (with V_REF = 3.0 V as the notes say) | ✗ CA-07 |
| "Iout(max) = 3.75 mA" at R29 | V_DAC/R29 = **5.0 mA** at code 4095 (4.76 mA at code 3900) | ✗ CA-07 |
| "−5.0 V ≤ V(CAL) ≤ 5.0 V" at CAL | working range **+0.996 to −0.664 V**; ±5 V is only the rail bound in a supply fault | ✗ reads as the working range: CA-07 |
| "R27 is 332 ohm (was 1 k) … CAL = 0.33 x (3.0 V − DAC)" | 0.332 × (V_REF − V_DAC), unloaded | ✓ unloaded; loaded ✗ CA-03 |
| "… drives U5's high-impedance input through R45 (100 ohm) and the 10 k bleed R38." | a 10 kΩ load makes CAL 0.990 × the formula | ✗ CA-03 |
| "The laser sees the same CAL range as before but with the opposite sign …" | U5 is not on this sheet | not checkable here (comparison) |
| "R27 and R45 are 0.1 %." | RNCF0402BTE332R, RNCF0402BTE100R: 0.1 % | ✓ |
| "J10 sits on CAL … lift R45, fit 49.9 ohm at R59, switch K1 to CAL. +/-1 V at J10 is full scale. R59 is not fitted in normal use." | J10 pin 1 and R59 pin 2 are on CAL; R59 is Omit; 49.9 Ω ∥ the 10 k bleed = 49.65 Ω terminates a 50 Ω generator (−0.3 % mismatch); ±1 V FS agrees with the Calibration requirement | ✓ (K1 is on Switch) |
| "TP8 is CAL: 0.332 x (3.0 V − DAC)." | TP8 is on CAL. It reads the unloaded value with K1 at rest and 0.990 × that with K1 in CAL (CA-03) | ✗ CA-03 |
| Power port "+2V50REF" | carries 3.0 V per this sheet's notes and the Calibration requirement | ✗ name, interface: CA-08 |
| Harness port "I2C" (HarnessType I2C) | no harness connector or signal harness on the sheet; SDA and SCL reach the bus by net label (pins.csv: I2C4_SDA/SCL on the PCB) | ✗ decoration: CA-09 |

## Omit/DNP parts

| Part | Effect of leaving it out | OK |
|---|---|---|
| injection termination (R59) | Not needed in normal use. CAL is driven by U9B through R45. Fitted (49.9 Ω) only for generator injection, with R45 lifted | ✓ |

## Test access

| Function | Access | OK |
|---|---|---|
| CAL level | TP8 (1 mm pad) and J10 (U.FL, needs a high-impedance probe: a 50 Ω scope input divides CAL by 3 through R45) | ✓ |
| DAC output, U9A output, V_REF at this sheet | no test points; probe R29 pin 1, R25 pin 1, R24 pin 1 | ✓ adequate for a prototype |
| Injection into the laser path | J10 with R45 lifted and R59 fitted | ✓ |

## Watch-list items

| Item | Result |
|---|---|
| Back-feeding on TCA nets that reach the head MCU (this sheet: I2C4_SDA, I2C4_SCL) | Two paths exist here. (1) `+5V0AMP` up and the MCU unpowered: R26/R28 pull each line to 5 V through 10 kΩ, so up to (5.0 − 0.6)/10 k ≈ 0.44 mA per line (0.9 mA for both) flows into the MCU pins' clamps if they clamp to the MCU's own supply. (2) `+5V0AMP` at 0 V and the MCU side holding a line high: current flows through R26/R28 (V/10 kΩ, 0.33 mA at 3.3 V) and through U10's SDA/SCL clamps into `+5V0AMP`. U10 allows ±2 mA per pin (p.3), so the other side must limit it. In case (2) the lines are also held low, so I2C cannot work while `+5V0AMP` is off. The numbers are in the black box; checking them against the MCU is the comparison's job. |
| Total low-ESR capacitance on `+2V50REF` ≤ about 10 µF | This sheet adds **0 µF** to `+2V50REF` (only R24 connects). ✓ It does load the net with 3.0 mA DC (CA-04). |

## Findings

| ID | Stage | Sheet | Part(s) | Type | Sev | Finding | Evidence | Proposed fix | Status | Decision | Commit |
|---|---|---|---|---|---|---|---|---|---|---|---|
| CA-01 | internal | Calibration | calibration DAC (U10) | risk | B | The calibration DAC uses its supply `+5V0AMP` as its reference, so CAL = 0.332 × (V_REF − V_5V × code/4096) moves −0.20 V/V (at CAL = 0) to −0.32 V/V (code 4000) with `+5V0AMP`. To keep CAL within ±3 mV (CAL-01), `+5V0AMP` must hold within about ±9–15 mV if it got the whole budget, or about ±5 mV (±0.1 %) after the sheet's own drift, between the bench measurement and use, over 0–50 °C and battery state. Even a one-time trim does not remove this. | MCP4725 p.1, p.13 §3.2, p.19 §5.3 (VREF = VDD); sensitivity and budget in "Values worked out again" | **P2:** MCP4726A1T-E/CH (LCSC C623442; 0x61; same footprint). Pin 6 = VREF to `+2V50REF` through a new 10k0; buffered, G = 1; EEPROM written once per board. With R29 5k11 (P1): CAL = 3.0 V × (0.3333 − 0.6654 × code/4096), ±1.0 V, independent of `+5V0AMP`. Datasheet DS22272C checked. | fixed | fix (user 2026-12-12, "full set") | 1353b91 (library bc8fbe5) |
| CA-02 | internal | Calibration | calibration DAC (U10), cal amplifier (U9), R8, R24, R25, R27, R29 | question | B | CAL-01 cannot be met by design. Untrimmed, the sheet's own CAL error is up to 45–78 mV (4.5–7.8 % FS) worst case and 3.2–4.1 mV (0.32–0.41 % FS) typical RSS. It is dominated by the DAC's offset (0.75 % FSR) and gain error (±2 % FSR) and U9's offset (±4 mV). A per-board measurement of CAL is needed: at TP8, at least two codes, K1 switched to CAL, stored in the head. After it, drift over 0–50 °C is 1.3–1.7 mV typical RSS but 4.8–6.7 mV worst case (CA-04, CA-05). Is that measurement part of the plan? | MCP4725 p.3; LM7332 p.6; error-budget tables above | Designer's call. (a) Write the per-board CAL measurement into CAL-01's condition and the bring-up procedure (no hardware change). (b) Precision parts instead: a DAC with ≤ 0.1 % gain error and an external reference, plus a precision dual op-amp (Vos ≤ 0.1 mV). Both are part changes. | open | pending: the user to decide P4 (per-board CAL measurement written into CAL-01) |  |
| CA-03 | internal | Calibration | output resistor (R45); bleed R38 (named in this sheet's note, on another sheet) | risk | B | The sheet's own note says CAL drives U5's input "through R45 (100 ohm) and the 10 k bleed R38". If R38 is a 10 kΩ shunt at U5's input, CAL there is 10 000/10 101 = **0.990 ×** the formula, −1.0 % (−10 mV at +1 V, 3 × CAL-01). The formula in the notes, at TP8 and in the requirement's job text leaves this out. Also, TP8 reads 1 % higher with K1 at rest (no load) than in CAL position. | note text (SchDoc records 549–551, 626); arithmetic in "Values worked out again" | **P3:** keep R45 at 100 Ω, because it limits U9B's current into a short at J10/TP8 (LM7332 p.4 note 3). Put the load into the formula and notes, and measure TP8 with K1 in CAL position (P4), which captures the divider. The rejected alternative was R45 → 10 Ω (0.1 % error), which lets a short at J10 reach U9B's current limit. The comparison confirms R38's value and where it goes. | fixed (sheet notes) | fix by P3: R45 kept at 100 R for short protection; the requirement job text still needs the load factor (user) | ac967c1 |
| CA-04 | internal | Calibration | R24, R8, R25, R29, R27; calibration DAC (U10); cal amplifier (U9) | risk | C | The 1 kΩ network into virtual grounds is heavy. (1) The DAC drives 1 kΩ (≤ 5.0 mA), 5× its 5 kΩ specified load; at code FFFh it reaches only about 4.8 V (Fig. 2-15), so codes above about 3900 are not usable. (2) R24 draws a constant 3.0 mA from the shared `+2V50REF`. (3) U9A sinks 6 mA and U9B up to 3 mA; with the LM7332's ≈6.5 kΩ open-loop output impedance this gives an estimated 0.2–0.65 % gain error that drifts with A_OL. (4) R29 dissipates up to 25 mW and self-heats about 10–30 °C, a code-dependent ratio error of up to about 1 mV. (5) The sheet draws about 6–10 mA from `+5V0AMP` and 9–12.5 mA from `−5V0AMP` all the time (R-10 budget). | MCP4725 p.3, p.9 Fig. 2-15/2-16, p.19 §5.1.2; LM7332 p.6, p.13 Fig. 5-31; currents table | **P1:** scale the network about 10×, all Stackpole RNCF 0.1 % ±25 ppm/°C: R24, R8 → 10k0; R25 → 10k2; R29 → 5k11 (with P2); R27 → 3k40. DAC load 5.11 kΩ (≥ 5 kΩ spec), reference 0.30 mA, U9 output currents ≤ 0.6 mA, R29 1.8 mW, about 3 mA less on `+5V0AMP` and 6 mA less on `−5V0AMP`. Cost: the bias-current error grows (static, removed by P4; drift ≤ 1.35 mV worst). All rows exist in the library. | fixed | fix (user 2026-12-12, "full set"), with C50/C51 for stability | fcbe1f2 |
| CA-05 | internal | Calibration | R27 (Stackpole RNCF) vs R25, R29, R8, R24 (Yageo RT) | risk | C | The CAL gains are resistor ratios, but R27 comes from a different maker and series than R25/R29. At ±25 ppm/°C each (assumed from the part-number codes; no datasheets in the pack), the ratios can drift apart by 0.125 % over 0–50 °C, which is 2.5–3.3 mV on CAL worst case. That alone is about the whole CAL-01 budget after the CA-02 measurement. | drift table above | **P1:** all five from Stackpole RNCF0402BTE (0.1 %, ±25 ppm/°C confirmed, RNCF p.9). ±10 or ±5 ppm/°C grades exist in the same series (RNCF p.1–2) if the worst case must fit. | fixed | fix (user 2026-12-12); holds only if JLC fits the RNCF series (CA-10) | fcbe1f2 |
| CA-06 | internal | Calibration | cal amplifier (U9B: R27, R25, R29) | question | C | CAL spans +0.996 V (code 0) to −0.664 V (code 4095), and only about −0.58 V at code 3900, the top usable code with the 1 kΩ load. So negative full scale is about 60 % of positive. The net name `+2V50REF` and the "−2.5 V" label suggest the stage was sized for a 2.5 V reference. With 3.0 V the range is lopsided. Does the scope-end calibration need a point near −FS? | CAL vs code in "Values worked out again" | **P2** gives +1.000 / −0.996 V, symmetric, from V_REF alone (R29 = R25/2). Without P2: R27 402 Ω with R25 1.21 kΩ gives +0.997 V at code 0 and −1.0 V near V_DAC = 4.97 V, where the 1 kΩ load sags. | fixed | fix (user 2026-12-12) | 1353b91 |
| CA-07 | internal | Calibration | – (sheet text) | bug | D | Three labels are out of date: "−2.5 V" at U9A's output is −3.0 V; "Iout(max) = 3.75 mA" at R29 is 5.0 mA; "−5.0 V ≤ V(CAL) ≤ 5.0 V" gives the rail bound, not the working range +0.996…−0.664 V. | Notes table above | Change the labels to "−3.0 V", "Iout(max) = 5.0 mA" (or the CA-04 value) and "−0.66 V ≤ V(CAL) ≤ +1.0 V (rail bound ±5 V in a supply fault)". | fixed | fix (user 2026-12-12) | ac967c1 |
| CA-08 | internal | Calibration | power port `+2V50REF` | note | D | The net is named for 2.50 V but carries 3.0 V according to this sheet's notes and the Calibration requirement. It is a power port (interface), so it is not changed here. | sheet notes; requirements Calibration job | For the comparison stage: rename the net project-wide (e.g., `+3V00REF`) or confirm the voltage. | open | for the comparison stage (interface) |  |
| CA-09 | internal | Calibration | harness port `I2C` | note | D | The `I2C` harness port has nothing connected on this sheet (no harness connector or signal harness). SDA and SCL reach the bus by net label only; the PCB nets show the connection is real. The port is misleading and may raise an ERC warning. | SchDoc record 72; no RECORD 215–218 on the sheet; pins.csv | Port: not changed here (interface). Comparison/Gate B: remove the port or wire SDA/SCL into it through a harness connector. | open | for the comparison stage (interface) |  |
| CA-10 | internal | Calibration | cal amplifier (U9), 0.1 % resistors, capacitors | question | D | The library has no LCSC number for U9 (LM7332MMX/NOPB) or for any passive on this sheet; only U10 (C144198) and J10 (C88374) have one. R-16 (JLC can place every part) cannot be confirmed from the pack. Found while pricing the fixes: the library row `RES,10k,0.1%,0.063W,0402` names Stackpole RNCF0402BTE10K0 but carries LCSC C190095, which is Yageo RT0402BRD0710KL; the RNCF parts showed no LCSC stock, and 10k2, 5k11 and 3k40 have no LCSC number. | parts.csv `lcsc` column | Check JLC/LCSC stock for these parts in the BOM check; add LCSC numbers to the library. | open | for the BOM check |  |

## Proposed changes (2026-12-12; P1, P2, P3, P5 approved and applied, P4 pending)

Datasheets read for these proposals, beyond the input pack: Microchip MCP4706/4716/4726, DS22272C (ww1.microchip.com/downloads/en/DeviceDoc/22272C.pdf), and Stackpole RNCF series, rev. 5/20/2026 (seielect.com/catalog/sei-rncf.pdf). Both were downloaded on 2026-12-12 and are not yet in `reviews/datasheets/`. The library rows named below exist in ComponentLibrary (branch experimental/300mhz-probe) unless marked "new".

P1 and P2 are one circuit and should go in together. P3–P5 stand alone.

### P1: resistor network ×10, one series (CA-04, CA-05)

| Part | Now | Proposed | Library row |
|---|---|---|---|
| inverter input (R24) | 1k 0.1 % Yageo RT0402BRE071KL | **10k0** 0.1 % ±25 ppm/°C, Stackpole RNCF0402BTE10K0 | exists, LCSC C190095 |
| inverter feedback (R8) | 1k (same) | **10k0** RNCF0402BTE10K0 | exists, C190095 |
| summing input from the inverter (R25) | 1k (same) | **10k2** RNCF0402BTE10K2 | exists, LCSC number to find |
| summing input from the DAC (R29) | 1k (same) | **5k11** RNCF0402BTE5K11 (with P2; without P2 it would be 10k2) | exists, LCSC number to find |
| summing feedback (R27) | 332R RNCF0402BTE332R | **3k40** RNCF0402BTE3K40 | exists, LCSC number to find |

- RNCF "BTE" = 0.1 %, 7" paper tape, ±25 ppm/°C (RNCF p.9 ordering table). All five are now one series from one maker, so the ratios can track (CA-05).
- The DAC load is 5.11 kΩ, above the "> 5 kΩ" the DAC's specifications need (MCP4726 p.4, p.38). That is why the set is 10k2/5k11/3k40 rather than 10k/4k99/3k32.
- Effects:
  - reference current 3.0 → 0.30 mA;
  - U9A sinks 0.59 mA (was 6.0); U9B carries ≤ 0.3 mA (was 3.1); the DAC sources ≤ 0.59 mA (was 5.0);
  - R29 dissipates 1.8 mW (was 25 mW);
  - the output-impedance error falls to 0.16–0.49 mV (U9A) and 0.03–0.10 % gain (U9B).
- Rails: +5V0AMP 3.2–3.5 mA typ / ≤ 5.5 mA max (was 5.9–7.9 / ≤ 10); −5V0AMP 3.3–3.7 / ≤ 5.5 mA (was 8.7–10.7 / ≤ 12.5). That saves about 3 mA and 6 mA respectively (R-10).
- Cost: the bias-current error grows to ≤ 13.5 mV untrimmed worst case (2.2 mV typ). It is static, so P4's measurement removes it; its drift is ≤ 1.35 mV worst (10 % of 2 µA assumed), 0.1 mV typ. Bias-current compensation resistors on U9's + inputs (4k99 and 1k69) would cut this further, but they add two parts and move U9 pins 3 and 5 off COM, so they are not proposed.
- If ±25 ppm/°C is not tight enough, the same values exist as RNCF ±10 ppm/°C (TCR code T) and ±5 ppm/°C (RNCF p.1–2). Those need new library rows and LCSC numbers.
- **Added 2026-12-12 (stability): P1 also needs two feedback capacitors.**
  - Today's margin is already thin. At noise gain 2 the LM7332's loop crosses over near 10 MHz, where its open-loop phase is about −135° (Fig. 5-23 p.11; Fig. 5-24 shows about 4 dB peaking at G = −1). That leaves about 45°.
  - The inverting input's capacitance (not given in the datasheet; 3–5 pF with pads assumed) forms a pole with Rf ∥ Rg:
    - today: 500 Ω → ≥ 64 MHz, harmless;
    - after P1: U9A 5 kΩ → 6–11 MHz, adding 40–50° of lag at crossover, so it **may oscillate**; U9B 1.7 kΩ → 19–31 MHz, adding 20–30°, so it rings.
  - Fix: a **100 pF C0G** across each feedback resistor (inverter feedback R8, summing feedback R27). Library row `CAP,Cer,100pF,50VDC,C0G,0402` exists. With Cf ≫ Cin the high-frequency noise gain falls to about 1, and the LM7332 is unity-gain stable (fu 11 MHz, p.7).
  - Time constants: 10 k × 100 p = 1 µs and 3.4 k × 100 p = 0.34 µs, against the DAC's 6 µs settling, so CAL is unaffected. They also cut CAL's noise bandwidth to about 0.5 MHz.
  - Two 0402 parts, new designators.

### P2: calibration DAC with a reference pin (CA-01, CA-06)

| Part | Now | Proposed |
|---|---|---|
| calibration DAC (U10) | MCP4725A0T-E/CH; pin 6 = A0 on +5V0AMP | **MCP4726A1T-E/CH** (LCSC C623442, low stock). Same SOT-23-6 footprint SOTFL95P260X145-6; pins 1–5 unchanged; pin 6 = VREF (p.33). Address 1100001 = **0x61** (A1 option, p.46), unchanged. Library row **new**: a copy of the MCP4726A0T-E/CH row (same symbol MCP4726A0T-E_CH.SchLib and footprint), part number, address and LCSC changed |
| U10 pin 6 | +5V0AMP | to `+2V50REF` through a **new 10k0** (RNCF0402BTE10K0, the same row as R24; designator to be assigned) |
| R29 | 1k | 5k11 (P1) |
| firmware, once per board | – | write to U10's EEPROM: VREF1:VREF0 = 11 (VREF pin, buffered), G = 0 (1×), PD = 00, DAC code 0x800. A new part ships with VREF = VDD and code 0x000 (p.42) |

- Result: CAL = V_REF × (R27/R25 − R27/R29 × code/4096) = 3.0 V × (0.33333 − 0.66536 × code/4096):
  - code 0 → +1.000 V; code 2048 → +0.002 V (zero at code 2052); code 4095 → −0.996 V;
  - over the specified-linearity codes 100–4000 (p.4): +0.951 to −0.949 V;
  - 0.49 mV per LSB.
- CAL no longer depends on +5V0AMP (CA-01). It is now ratiometric to V_REF, which scales CAL: ∂CAL/∂V_REF = CAL/V_REF, zero at CAL = 0 and 0.33 V/V at ±FS. The range is symmetric ±1.0 V (CA-06).
- **Why buffered mode with a 10 kΩ in series.** The VREF pin is limited to VDD + 0.3 V and 40 µA sunk, with a ±20 mA input-clamp rating (p.3).
  - If `+2V50REF` is up while `+5V0AMP` is off, the reference would drive the pin's clamp directly. The 10 kΩ limits that to 0.27 mA.
  - The buffered input takes 0.01–0.04 V to VDD − 0.04 V (p.5, p.36), and 3.0 V is fine whenever +5V0AMP ≥ 3.04 V. Its input current is not specified; a CMOS input draws nA, so the 10 kΩ costs about 0.01 mV.
  - In unbuffered mode the 210 kΩ ± 20 % ladder would form a divider with the resistor (p.36), so the resistor only works in buffered mode.
  - If the 40 µA line is meant to cover the clamp too, the resistor must be ≥ 68 kΩ. If the comparison shows `+2V50REF` can never exceed `+5V0AMP` + 0.3 V, the resistor can be a wire and unbuffered mode used.
- Accuracy class as before: offset 0.75 % FSR, gain ±2 % FSR, INL ±14.5 LSB (p.4). So P4's measurement is still needed.
- Power-up: CAL ≈ 0 V once the EEPROM holds 0x800 (it was +0.166 V). A fresh part gives +1.0 V until configured; the relay at rest keeps CAL from the laser either way.
- The EEPROM loads with VDD ramps down to 1 V/s (p.4). The MCP4725 needed 1 V/ms.
- The laser path now sees CAL down to −1.0 V (was −0.66 V). That is −FS by the requirement's own definition. The comparison checks it against U5 and the laser.
- `+2V50REF`: this sheet now draws 0.30 mA plus the VREF input's leakage, and adds no capacitance (watch list ✓).

### P3: output resistor stays 100 Ω; formula and measurement include the load (CA-03)

- No part change. The output resistor (R45) protects U9B: CAL is on an exposed U.FL (J10) and a test pad (TP8). With 100 Ω a short there draws ≤ 10 mA. The LM7332 allows indefinite output shorts only at VS ≤ 6 V, and only 1.5 ms above that (p.4 note 3); this sheet runs at 10 V. At 10 Ω a short would reach the 50–85 mA current limit.
- The 1 % divider with the 10 k bleed (R38) is fixed and known. P4 measures CAL at TP8 under that load (K1 in CAL position), so the divider drops out. What is left is R38's temperature coefficient × 1 %, negligible.
- Text changes are in P5. The requirement's job text should say the formula holds into the load, not open-circuit (P4).

### P4: per-board CAL measurement (CA-02); wording for the requirement and the bring-up procedure

Proposed CAL-01 condition (the user owns `requirements.md`): "0–50 °C, after a one-time per-board measurement of CAL at TP8 with K1 switched to CAL, at every DAC code the calibration uses, stored in the head; the scope-end calibration uses the stored values."
- "At every code" matters: the DAC's INL (±14.5 LSB max = ±7.1 mV at CAL, p.4) is not removed by a two-point fit.
- Job text: "CAL = 3.0 V × (0.3333 − 0.6654 × code/4096) at U9B (P1/P2), × R38/(R38 + R45) at U5's input."

What is left after the measurement, over 0–50 °C, with P1/P2 and ±25 ppm/°C resistors:

| | worst (linear, by spec) | typ (RSS) |
|---|---|---|
| this sheet (resistor TCR, DAC drift, U9 Vos and Ib drift, output impedance) | 4.9–6.3 mV | 1.3–1.7 mV |
| with ±10 ppm/°C resistors | 3.4–4.1 mV | 0.6–0.8 mV |
| `+2V50REF` drift | |CAL|/V_REF × ΔV_REF: 0.33 V/V at ±FS, 0 at zero | |
| `+5V0AMP` | **none** (was 0.2–0.32 V/V) | |

- Typically, 1.7 mV RSS leaves √(3² − 1.7²) ≈ 2.5 mV for the reference. That means V_REF must hold within ±7.5 mV (±0.25 %) over 0–50 °C at ±FS.
- The worst case by spec still exceeds ±3 mV. It is set by resistor TCR and by U9's offset and bias-current drift, for which no maxima are given (assumed 10 µV/°C and 10 %). Closing it fully needs ±5 ppm/°C resistors and a precision op-amp; not proposed.

Bring-up steps for the watch list (the user approves the rows):
1. Write U10's EEPROM configuration (P2).
2. Measure CAL at TP8 with K1 in CAL position at each calibration code (P4).

### P5: labels and notes (CA-07, plus P1–P3)

| Text now | Proposed text |
|---|---|
| "−2.5 V" (U9A output) | "−3.0 V" |
| "Iout(max) = 3.75 mA" (R29) | "Iout(max) = 0.59 mA" |
| "−5.0 V ≤ V(CAL) ≤ 5.0 V" | "−1.0 V ≤ V(CAL) ≤ +1.0 V (±5 V rail bound in a supply fault)" |
| "300 MHz version (2026-12-10): R27 is 332 ohm … through R45 (100 ohm) and the 10 k bleed R38." | "Calibration (review 2026-12-12): U10 MCP4726 uses +2V50REF (3.0 V) as reference via R(new) 10k, buffered, gain 1; CAL = 3.0 V × (0.3333 − 0.6654 × code/4096) at R45, ±1.0 V; × R38/(R38 + R45) = 0.990 at U5's input with the 10 k bleed R38." |
| "The laser sees the same CAL range as before but with the opposite sign: a positive CAL now reads as a negative input. R27 and R45 are 0.1 %." | "A positive CAL reads as a negative input at the laser. All network resistors are RNCF 0.1 % ±25 ppm/°C; R45 100 Ω limits U9B's current into a short at J10/TP8." |
| "TP8 is CAL: 0.332 x (3.0 V - DAC)." | "TP8 is CAL. Measure it with K1 switched to CAL (the 10 k bleed loads R45)." |
| (new) | "U10 EEPROM, once per board: VREF1:VREF0 = 11, G = 0, PD = 00, code 0x800." |

### Not changed on this sheet

- CA-08 (`+2V50REF` name) and CA-09 (`I2C` harness port) are interfaces, so they go to the comparison.
- CA-10: the LCSC numbers for 10k2, 5k11 and 3k40 and for the op-amp (U9) are for the BOM check. The new MCP4726A1 row gets C623442.

### Cost of P1–P5 (LCSC/JLC prices as found 2026-12-12; check before ordering)

| Item | Change | Cost |
|---|---|---|
| calibration DAC (U10) | MCP4725A0T-E/CH (C144198, about $0.95 each at qty 1, $0.60 at 1000+, 14–30 k in stock; one LCSC snapshot flags it "not recommended for new designs", not verified) → MCP4726A1T-E/CH (C623442, $2.93 at qty 1, $1.69 at 1000+, **64–128 in stock**) | about +$2 per board; low stock is a supply risk (Digi-Key and Farnell also list it) |
| network resistors | 5 values change and one 10 k is added; 0.1 % thin-film 0402 costs about $0.02 (Yageo RT, stocked) to $0.10 (Stackpole RNCF) each | cents per board |
| JLC assembly | extended-part loading fee about $3 per unique extended part per order. The DAC swap is one-for-one; up to +3–4 new resistor lines (10k2, 5k11, 3k40, maybe 10k0) minus lines that leave the board (1k, 332R, if no other sheet uses them) | about +$3 to +$12 per order |
| PCB | one new 0402 resistor; U10 pin 6 re-routed from +5V0AMP to it and on to +2V50REF; five value changes on unchanged footprints | small rework at the post-review PCB update |
| firmware / bring-up | U10 EEPROM configuration once per board (P2); per-board CAL measurement at TP8 and a stored table (P4, needed with or without P1/P2) | a few minutes per board with a DMM, plus storing and using the table |
| performance | without P4, the untrimmed worst case grows (64–101 mV, was 45–78; typ about the same, 3.3–4.2 mV), because the DAC now spans 3 V and is weighted 0.665, and the bias-current error is ×10. Resolution 0.41 → 0.49 mV per LSB. U9B bandwidth 14 → 12 MHz and noise gain 1.66 → 2.0, both irrelevant for a DC source | none once P4 is done |
| saving | about 3 mA on +5V0AMP and 6 mA on −5V0AMP, about 45 mW, roughly 5 % of the TCA's estimated ±5 V power (R-10) | – |

**Sourcing problem found while pricing (adds to CA-10):** the library row "RES,10k,0.1%,0.063W,0402" names Stackpole RNCF0402BTE10K0 but carries LCSC C190095, which is **Yageo RT0402BRD0710KL**. At LCSC the Stackpole part showed no stock ($0.0986); the Yageo one is stocked (about 68 k, $0.017). So JLC would fit Yageo under a Stackpole row. The other RNCF rows here (332R, 100R, 10k2, 5k11, 3k40) have no LCSC number at all, and no LCSC listing was found for Yageo RT0402B at 10k2, 5k11 or 3k4. Before P1 is applied, the five values should be picked from one series that LCSC actually stocks (likely Yageo RT0402B, possibly at nearby E24/E96 values), and the library rows corrected. P1's "one series" claim holds only for the series actually fitted.

### Risk and board space of P1–P5

**Board space** (the PCB was not opened in this window; footprints from the library):

| Change | Footprint | Added area |
|---|---|---|
| 5 resistor values (P1) | same 0402 (RESC1005X04N) | 0 |
| DAC swap (P2) | same SOT-23-6 (SOTFL95P260X145-6) | 0 |
| 10 kΩ in series with VREF (P2) | 0402 | one 0402, about 1.6 × 1.0 mm courtyard. Can be dropped if the comparison shows `+2V50REF` cannot exceed `+5V0AMP` + 0.3 V |
| 2 × 100 pF C0G feedback caps (P1 stability) | 0402 | two 0402, best right across R8 and R27 at U9's pins |
| U10 pin 6 trace | – | pin 6 leaves `+5V0AMP` and needs `+2V50REF`, which reaches this sheet only at R24 (U9A's input). Length depends on how far U10 sits from R24 |
| P3, P4, P5 | – | 0 |

Total: three 0402 parts (about 5 mm² with courtyards) and one re-routed trace.

**Checked on the PCB (2026-12-12, user's permission; read-only copy of TCA.PcbDoc, hash E62D08D7…).** Exact clearance check with shapely against every other net's pads, tracks, vias and copper regions on L1, L3 and L32; the board's rule is 0.15 mm. No existing part has to move.

| New part | Planned position (mm, board origin) | Min clearance | Connections |
|---|---|---|---|
| VREF series resistor, R90 (10k0) | top, (−0.95, 10.6), vertical, VREF end toward U10 pin 6 | 0.30 mm | VREF end: a 1.3 mm top stub to U10 pin 6. U10 pin 6's old stub and via to +5V0AMP at (−0.7, 7.85) go away; pin 3 keeps its own +5V0AMP via. +2V50REF end: one via, then an L3 run of about 12 mm along y ≈ 10.6 and down x ≈ 6.9 (0.26 mm from the I2C via at (6.29, 7.85)), joining the +2V50REF L3 trace at (6.9, 6.15). L1 and L32 are blocked between U10 and R24 by the I2C tracks (L32 y 8.75, L3 y 7.85) and two L1 tracks (y 7.2, 6.5); the area above U10 (y 9.3–12) is empty on all three layers |
| R8's compensation capacitor, C50 (100 pF C0G) | top, (4.40, 2.45), vertical, right of R8 | 0.23 mm | two short top tracks to R8's pads |
| R27's compensation capacitor, C51 (100 pF C0G) | bottom, (−3.80, 2.70), vertical, under R27, in the 1.1 mm strip between the via column at x −4.5 and C16's pads and pours | 0.175 mm (the tightest) | via on NetR25_2 at (−3.63, 4.10), between R27 and R29 on their own net, clearance 0.255; via on NetR27_2 at (−3.55, 1.05), beside R27's output trace, clearance 0.175; short bottom tracks. Fallback: nudge the NetL1_1 / −5V0AMP vias at x −4.5 or C16 |

Designators R90, C50 and C51 are free on the board and on every TCA sheet. R66 was planned first and checked free, but a parallel Front End review window gave R66 to its 2k trimmer at 02:34 (0ff011e), three minutes before this window's 1353b91; the VREF resistor was renamed R90 (836b184). C49 is already used on another sheet by a part not yet on the board, found by a count-only search of the sheets' designator texts. These positions are a plan for the post-review PCB update. The PCB was not changed.

**Risk:**

| Risk | From | Likelihood / impact | Mitigation |
|---|---|---|---|
| U9A oscillates or U9B rings with ~10 kΩ resistors | P1 | likely without Cf / CAL noisy or wrong | the two 100 pF C0G caps (above) |
| Wrong DAC variant fitted (A0 = 0x60 clashes with the bias DAC on I2C4) | P2 | low / bus conflict, both DACs wrong | BOM check of the suffix; I2C scan at bring-up |
| DAC not configured (a fresh part or a lost EEPROM falls back to VDD as reference, p.42). CAL then still looks plausible but is wrong: code 2048 gives about −0.66 V instead of 0 | P2 | medium / silent calibration error | firmware reads the configuration bits back before every calibration; at bring-up check CAL ≈ 0 at code 2052 |
| MCP4726A1 out of stock (64–128 at LCSC) | P2 | medium / delay | buy ahead, or Digi-Key/Farnell |
| Reference outlives `+5V0AMP`: 0.27 mA into U10's VREF clamp through the 10 kΩ, inside the ±20 mA clamp rating but above the "40 µA sunk by VREF" line (p.3) | P2 | low, depends on the reference sheet / part stress | the comparison checks the supply order; use 68 kΩ if the 40 µA line is read as covering the clamp |
| VREF input current not specified in buffered mode (× 10 kΩ) | P2 | low / static offset | removed by the P4 measurement |
| Laser path now driven to −1.0 V in calibration (was −0.66 V) | P2 | low (−FS by definition) / laser path at its swing limit | the comparison checks it against U5 and the laser |
| Odd E96 values not stocked; JLC substitutes another series and the TCR tracking is lost | P1 | medium / drift budget | pick values from one stocked series first (Cost section) |
| Bias-current error × 10 | P1 | certain / static, ≤ 13.5 mV untrimmed | removed by P4; drift ≤ 1.35 mV |
| Per-board measurement skipped or done with K1 at rest | P3, P4 | medium / several % FS, or 1 % from the R45 divider | bring-up checklist and watch list; TP8 note (P5) |
| Sheet edited from outside Altium (adds 1 DAC swap, 3 new parts, values) | all | low / file or netlist damage | backup, netlist diff, one commit per finding, the user's Update PCB as the final check |
| **Doing nothing** | – | certain / CAL-01 missed (CA-01: ±0.1 % on `+5V0AMP` needed) | – |

### How the edit would be made

1. Library: add the MCP4726A1T-E/CH row. ComponentLibrary has someone else's uncommitted edits in `Components.csv`; only the new row would be committed.
2. Sheet: edit from outside with Altium closed, or the user edits in Altium. Verify that the netlist differs only at U10 pin 6, the new resistor and the changed values.
3. Commits:
   - CA-04/CA-05: values;
   - CA-01/CA-06: DAC and VREF;
   - CA-07/CA-03: text.
4. The new resistor needs a free designator. Either the user assigns it at annotation, or this window reads only the designator column of `00-top/parts.csv`.

## Fixes made

The user approved P1 (with both compensation capacitors), P2, P3 and P5 on 2026-12-12 ("full set"). P4 (the requirement wording) is still the user's to decide. Edits were made from outside Altium (Altium not running), with `sch-rowswap/sheet_edit.py` for the row swaps and `linktest-gen/edit.py` (ESheet) for parts, wires and texts. Each stage was checked before install: netlist against the previous stage, only the `FileHeader` stream changed, no duplicate UniqueID, every old part keeps its UniqueID, the live file equal to the stage it replaced.

| Finding | Change | Commit | Verified (netlist before/after) |
|---|---|---|---|
| CA-04, CA-05 | R24, R8 → 10k0; R25, R29 → 10k2; R27 332R → 3k40 (all Stackpole RNCF0402BTE, 0.1 %, ±25 ppm/°C). New C50 (across R8) and C51 (across R27), 100 pF C0G 0402. R25's labels moved to its left | fcbe1f2 | only C50.1/C50.2 and C51.1/C51.2 added, to the nets of R8's pins (U9.2, U9.1) and R27's pins (U9.6, U9.7); nothing else moved |
| CA-01, CA-06 | U10 MCP4725A0T-E/CH → MCP4726A1T-E/CH (library row added: ComponentLibrary bc8fbe5); U10 pin 6 renamed A0 → VREF (the only symbol difference); pin 6 off +5V0AMP, through new R90 (10k0) to +2V50REF; R29 → 5k11 | 1353b91 | U10.6 left +5V0AMP; new net U10.6–R90.1; R90.2 on +2V50REF (with R24.1); nothing else |
| CA-07, CA-03 (text) | labels: −3.0 V, Iout(max) = 0.59 mA, "−1.0 V <= V(CAL) <= +1.0 V (rail bound ±5 V in a supply fault)"; notes rewritten for the new circuit: formula, 0.990 load factor with R38, TP8 measured with K1 in CAL, U10 EEPROM settings | ac967c1 | identical to 1353b91 |
| CA-01 (designator) | VREF series resistor R66 → R90; R66 is the Front End trimmer (0ff011e) | 836b184 | identical apart from the name; project-wide designator scan: no duplicates except multi-part ICs |

## Sheet after the fixes (836b184)

Datasheets used beyond the input pack: Microchip MCP4706/4716/4726 DS22272C and Stackpole RNCF (both downloaded 2026-12-12; not yet in `reviews/datasheets/`).

**Circuit.**
- CAL at R45, unloaded = V_REF × (R27/R25 − R27/R29 × code/4096) = 3.000 V × (0.33333 − 0.66536 × code/4096).
  - Code 0 gives +1.000 V; code 2048 gives +0.002 V (zero at code 2052); code 4095 gives −0.996 V.
  - Over the specified-linearity codes 100–4000: +0.951 to −0.949 V.
  - 0.49 mV per LSB.
- At U5's input, behind the 10 kΩ bleed named in the notes: × 10 000/(10 000 + 100 + ~1) = 0.990.
- The reference (R24, R8 = 10k0) still gives V_A = −V_REF.
- The DAC (U10, MCP4726A1T-E/CH) runs with VREF buffered (VREF1:VREF0 = 11), G = 1: V_DAC = V_REF × code/4096, 0–3.0 V.
  - Its load is R29 = 5.11 kΩ to U9B's virtual ground, above the 5 kΩ its specifications need (p.4, p.38).
  - Its output stays ≥ 2 V below VDD; VOUT(max) is VDD − 0.04 V (p.5).
- +5V0AMP is now only U10's supply. CAL no longer depends on it (CA-01).

**Pin-table changes** (all other rows as in the pin table above):

| Part | Pin | Name | Net | Datasheet requires | OK | Ref |
|---|---|---|---|---|---|---|
| calibration DAC (U10, MCP4726A1T-E/CH) | 3 | VDD | +5V0AMP | 2.7–5.5 V, 6.5 V abs max (p.3–4); supply only now | ✓ | |
| calibration DAC (U10) | 6 | VREF | (unnamed R90.1) | buffered input 0.01/0.04 V to VDD − 0.04 V (p.5, p.36); pin ≤ VDD + 0.3 V; 40 µA sunk; ±20 mA input clamp (p.3) | ✓ 3.0 V through 10 kΩ; with +5V0AMP off and the reference up, ≤ 0.27 mA | P2 |
| calibration DAC (U10) | – | address | – | A1 option = 1100001 = 0x61 (p.46); responds to General Call Reset and Wake-up (p.37, p.41) | ✓ 0x61 as required | |
| VREF series resistor (R90, 10k0) | 1 / 2 | – | U10.6 / +2V50REF | – | ✓ | new |
| R8's compensation capacitor (C50, 100 pF C0G) | 1 / 2 | – | U9.2 node / U9.1 node | C0G (value sets a frequency) | ✓ | new |
| R27's compensation capacitor (C51, 100 pF C0G) | 1 / 2 | – | U9.6 node / U9.7 node | C0G | ✓ | new |

**Values, after.**
- Noise gains at DC: U9A 2.000, U9B 1 + 3.40/10.2 + 3.40/5.11 = 1.999. Both fall to about 1 above Rf·Cf: U9A 159 kHz, U9B 468 kHz.
- Currents:
  - reference 3.0 V / 10 k = 0.30 mA; U9A sinks 0.59 mA;
  - the DAC sources ≤ 0.59 mA; U9B carries ≤ 0.30 mA through R27 plus ≤ 0.1 mA into R45;
  - resistor power ≤ 1.8 mW (R29).
- Rails: +5V0AMP 3.2–3.5 mA typ, ≤ 5.5 mA max; −5V0AMP 3.3–3.7 mA typ, ≤ 5.5 mA max; +2V50REF 0.30 mA plus U10's VREF input current (buffered, CMOS; not specified).

**Stability.**
- With Cf ≫ Cin (100 pF against an assumed 3–5 pF), the input-capacitance pole is cancelled: Rf·Cf ≥ Rg·Cin on both halves.
- The high-frequency feedback factor is Cf/(Cf + Cin) ≈ 0.95–0.97, so each half runs like a unity-gain follower near crossover. The LM7332 is unity-gain stable (fu 11 MHz at Av = +1, p.7; Fig. 5-24).
- The 100 Ω output resistor (R45) still isolates the CAL net's capacitance.

**Bandwidth, settling, noise.**
- CAL is a DC source with a 468 kHz pole (R27·C51). A code change settles in about 10 µs: the DAC's 6 µs (p.5) plus 0.34 µs.
- Noise at CAL: about 50 µV rms from U9 and the resistors, mostly op-amp voltage noise at noise gain ~1 up to fu (0.005 % FS). Add the DAC's own noise (not specified) and (CAL/V_REF) × the reference noise.

**Accuracy against CAL-01.**
- Untrimmed: 64–101 mV worst case, 3.3–4.2 mV typical. The DAC's offset and gain error now weigh 0.665 instead of 0.332, and the bias-current error is about × 10.
- After the per-board measurement of P4, over 0–50 °C: drift 1.3–1.7 mV typical (RSS), 4.9–6.3 mV worst case, plus |CAL|/V_REF × ΔV_REF.
- No +5V0AMP term. CA-02 stays open until P4 is decided.

**States, after.**
- Power-up: U10 loads its configuration and code from EEPROM (ramp ≥ 1 V/s, p.4).
  - A factory-fresh part has VREF = VDD and code 0x000 (p.42–43), so CAL = +1.0 V until firmware configures it.
  - Once configured with code 0x800, CAL powers up at +0.002 V.
- Range with both rails up, any code, all errors adverse, at V_REF = 3.000 V: −1.09 V to +1.03 V. It scales with V_REF. With a rail missing or floating, CAL is bounded by the rails as before.
- Reference up while ±5V0AMP is off: 0.25 mA flows through R24 into U9A's input clamp and 0.27 mA through R90 into U10's VREF clamp. That is about 0.5 mA from `+2V50REF` into `+5V0AMP`, within both parts' ratings.

**Still open after the fixes.**
- CA-02: P4 wording for CAL-01; the user's decision.
- CA-03: the requirement's job text should include the 0.990 load factor; the user's document.
- CA-08, CA-09: interfaces, for the comparison.
- CA-10: LCSC numbers and stock for the RNCF rows and the LM7332.
- Firmware: the U10 EEPROM configuration.
- The PCB update: placement plan in "Risk and board space".

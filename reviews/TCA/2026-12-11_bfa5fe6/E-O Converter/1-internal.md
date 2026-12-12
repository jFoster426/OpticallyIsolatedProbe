# E-O Converter - internal review (TCA, review 2026-12-11_bfa5fe6)

Reviewed: 2026-12-12 | Sheet as of commit bfa5fe6 (the SchDoc is unchanged up to f491712); after fixes: be7bc15 (sheet), ComponentLibrary 54db0ed
Inputs used: input pack; datasheets LMH6703 (TI SNOSAF2E, 31 p.), T13DA-RYZ-W-I (Lasermate Rev.00, 3 p.), PMEG6002EB (Nexperia 2023, 8 p.), Murata NTC catalogue R44E (NCP18XH103F03RB, 44 p.), Hirose U.FL (12 p.); requirements: Board (R-01 … R-16), Interfaces, States and safety, E-O Converter (EO-01 … EO-03), Accepted compromises; watch-list rows: 1; the sheet's own SchDoc (note text only).
Not used: other sheets, findings.md, other black boxes, Gate A notes, mechanical-checks.md. **Memory notes:** this window ran from the Probe_Power_Board project, whose memory index loaded into context automatically. That index holds one-line notes about this design, among them part swaps and values on this sheet and a 2026-12-10 line that mentions "D7 ringing and full-scale slew caveats". I did not open those notes or use them; every finding below is worked out from the input pack and the datasheets. Two findings (EO-03 D7 and the laser node, EO-07 full-scale bandwidth) have the same topic as that index line, so the reader should know they are not blind to it. Future sheet windows should run from the team repo folder, as the skill asks.

Conventions in this document: FS = the full-scale laser current swing of ±9.3 mA (U5 input ±1.0 V; see V-3); "% FS" is relative to that amplitude. The +2V50REF net is taken as 3.0 V (the sheet's own note and the watch-list row both name a REF3030); see EO-08. Datasheet pages are the `=== page N ===` markers of the text extracts.

## Job

Turn the analog signal at the sheet input (IN, from the calibration relay K1 on Switch) into laser light: the laser driver amp (U5) amplifies by +2 and drives the laser's cathode through 201 Ω, on top of a fixed bias current drawn from −5V0AMP, so the light follows the signal (inverted: more volts at IN give less light). Report the laser's state to the head MCU: monitor-photodiode light (LD_MON), laser temperature (LD_TEMP), cathode voltage (LD_K_MON) and bias-rail voltage (LD_BIAS_MON). Provide a 20:1 U.FL test tap of the amp output.

This matches the job in the requirements ("U5 gain +2, about 10 mA per volt at the laser; report bias, light, temperature and the −5 V rail").

Requirements that apply: EO-01 (≥700 MHz, U5 input to light), EO-02 (≤0.6 % FS rms noise in the light), EO-03 = R-08 and States (laser within 5 mW peak, 100 mA, 2 V reverse in every state), R-02 (full scale, through the sheet's swing), R-06/R-07/R-11 (gain and offset over 0–50 °C, as far as this sheet adds to them), R-10 (current draw), R-13/R-14 (the TCA shares EO-01/EO-02 come from), Interfaces "Fibre out" (idle at threshold + 14 mA, swing threshold + 4 to + 24 mA) and "Bus power and analog" (LD_MON, LD_TEMP, LD_K_MON, LD_BIAS_MON to the MCU ADC).

## Signal path

1. **Input** IN (NetK1_6): input hold resistor (R38, 10 k 0.1 %) to COM keeps the input defined while K1 changes over; it is also the lower leg of the calibration injection divider named in the "Cal" note (R45 is on another sheet). No termination here: the note says the line is source-terminated on Front End (R16).
2. **Driver amp** (U5, LMH6703 current-feedback, SOT-23-6): non-inverting gain 1 + R35/R36 = 2 (feedback R35 562 Ω, gain resistor R36 562 Ω to COM). Disable pin tied to +5V0AMP (always on). Decoupled by C11 100 nF + C12 10 µF (+5V0AMP) and C13 100 nF + C14 10 µF (−5V0AMP).
3. **Modulation resistors** (R9 ∥ R54, 402 Ω each = 201 Ω) from U5_OUT into the laser cathode node LD_K: 4.98 mA per volt of U5 output, flowing out of the laser when U5 rises (less light).
4. **Bias**: bias resistors (R10 ∥ R53, 221 Ω each = 110.5 Ω) from LD_K to LD_BIAS; LD_BIAS is −5V0AMP through bias feed resistor (R41, 10 Ω), filtered by C34 10 µF + C35 100 nF. Sets about 21–27 mA with U5 at 0 V.
5. **Laser** (D1, Lasermate T13DA-RST2-A-I, 1310 nm DFB TOSA with isolator, ST): anode = case on COM, cathode on LD_K. Reverse clamp Schottky (D7, PMEG6002EB) across it, anode on LD_K, cathode on COM. Test pad TP2 on LD_K.
6. **Monitor photodiode** (inside D1): cathode on +2V50REF, anode into the monitor load resistor (R39, 3k16 0.1 %) with C36 100 nF → LD_MON (TP1), about 500 Hz.
7. **Temperature**: NTC (RT1, 10 k B3380) from +2V50REF over R52 (10 k 0.1 %) → LD_TEMP with C46 100 nF (TP10).
8. **Cathode monitor**: R60/R61 (10 k each, 0.1 %) between LD_K and +2V50REF → LD_K_MON with C47 100 nF.
9. **Bias monitor**: R62 (33k2) / R63 (10 k) between LD_BIAS and +2V50REF → LD_BIAS_MON with C48 100 nF. TP7 on LD_BIAS.
10. **Test tap**: tap resistor (R58, 953 Ω) from U5_OUT to the U.FL (J9): 20:1 into a 50 Ω scope.

## Pin table

| Part | Pin | Name | Net | Datasheet requires | OK | Ref |
|---|---|---|---|---|---|---|
| laser driver amp (U5) | 1 | OUT | U5_OUT | output; load ≥100 Ω tested; capacitive load 5–120 pF needs R_ISO. Here 201 Ω to LD_K ∥ 1124 Ω feedback ∥ 1003 Ω tap (with 50 Ω scope); only pad/trace capacitance on the pin, LD_K's capacitance is behind 201 Ω | ✓ | LMH6703 p.3, p.5, p.10 Fig 21 |
| laser driver amp (U5) | 2 | V− | −5V0AMP | negative supply, ±4 to ±6 V operating, ±6.75 V abs max; 0.1 µF at the pin plus ≥2.2 µF nearby | ✓ (C13 100 nF, C14 10 µF; placement is a PCB matter) | p.3, p.4, p.17 |
| laser driver amp (U5) | 3 | +IN | IN (NetK1_6) | non-inverting input, 1 MΩ ∥ 0.8 pF; abs max V− to V+; linear CM range ±1.9 V; bias current −7 µA typ, −23 µA max (out of the pin) | ✓ (FS ±1.0 V plus trim; see V-7) | p.3, p.4, p.5, p.6 |
| laser driver amp (U5) | 4 | −IN | NetR35_1 | inverting input (≈30 Ω); R_F from the table for the package: 560 Ω for SOT-23-6 at G = 2; no capacitor across R_F; keep the node small | ✓ R35 = 562 Ω, R36 = 562 Ω, no capacitor | p.12 Fig 27 and §8.2, p.13, p.17 |
| laser driver amp (U5) | 5 | SD (drawn D\I\S\) | +5V0AMP | active-low shutdown: > 2.0 V or floating = enabled; must never go more than 0.8 V below the supply midpoint | ✓ tied to V+, which is never below the midpoint | p.6, p.14 |
| laser driver amp (U5) | 6 | V+ | +5V0AMP | positive supply as pin 2 | ✓ (C11 100 nF, C12 10 µF) | p.3, p.4, p.17 |
| laser (D1) | 1 | PD anode | LD_MON | monitor PD; reverse bias ≤ 15 V; reverse current ≤ 5 mA; Im 100–1000 µA at Pf, specified at Vrp = 5 V | ✓ Vrp = 3.0 V − LD_MON = 0.2–2.8 V, Im ≤ 1.9 mA (responsivity at < 5 V assumed the same) | T13DA p.2, p.3 |
| laser (D1) | 2 | LD anode (case) | COM | anode is the case | ✓ | p.3 |
| laser (D1) | 3 | LD cathode | LD_K | forward current ≤ 100 mA; reverse ≤ 2 V; peak light ≤ 5 mW | see Ratings and EO-01 | p.2 |
| laser (D1) | 4 | PD cathode | +2V50REF | PD reverse bias source | ✓ (but see EO-06: no local bypass) | p.3 |
| reverse clamp Schottky (D7) | 2 | A | LD_K | anode | ✓ conducts only when LD_K > 0 (laser reversed) | PMEG6002EB p.1 |
| reverse clamp Schottky (D7) | 1 | K | COM | cathode (marking bar) | ✓ | p.1 |
| U.FL tap (J9) | 1 | RF | TAP_U5 | centre contact, 50 Ω, DC–6 GHz | ✓ | U.FL p.1–2 |
| U.FL tap (J9) | 2 | GND | COM | ground contact | ✓ (footprint ground tabs are a mechanical-check item) | U.FL p.2 |
| test pads (TP1, TP2, TP7, TP10) | 1 | TP | LD_MON, LD_K, LD_BIAS, LD_TEMP | — | ✓ | — |

Symbol against the part: U5's symbol is the OPA695 symbol; its pin numbers 1 OUT, 2 V−, 3 +IN, 4 −IN, 5 SD, 6 V+ match the LMH6703 DBV (SOT-23-6) pinout (p.3), and LMH6703MF/NOPB is the DBV package (p.20 orderable list). D1's pins 1–4 match the "Type A" table (T13DA p.3); the footprint's pad-to-lead mapping is for the mechanical checks. D7: the datasheet is for PMEG6002EB; the ordered PMEG6002EB-QX is its AEC-Q101 variant, taken as electrically the same (assumed).

## Values worked out again

Laser numbers use LD_K = −V_f with V_f = 0.9–1.5 V (datasheet: 1.1 V typ, 1.5 V max at Pf, p.2; no minimum) and laser dynamic resistance r_d = 5 Ω (assumed; not in the datasheet). −5V0AMP is taken as −5.00 V nominal; its tolerance is not known on this sheet, so ±2 % and ±5 % are shown. Resistor TCRs for the 1 % thick-film parts are assumed ±100 ppm/K (no datasheet in the pack).

| # | Quantity | Formula and numbers | Result | Worst case (tolerance, 0–50 °C) | Requirement / sheet text | OK |
|---|---|---|---|---|---|---|
| V-1 | Amp gain | 1 + R35/R36 = 1 + 562/562 | +2.000 | ±1 % (1 % parts at opposite ends: 1 + 567.6/556.4 = 2.020); drift ≤ ±0.25 % over ±25 K (0.5 × 200 ppm/K × 25 K) | +2 (EO job) | ✓ (calibrated out, R-06) |
| V-2 | Modulation transfer | 1/(R9 ∥ R54) = 1/201 Ω; current divider at LD_K: (201 ∥ 110.5 ∥ 10 k)/(… + r_d) = 71.1/76.1 | 4.98 mA/V ideal, 4.65 mA/V with r_d 5 Ω at U5_OUT; ×2 = 9.3 mA/V at IN | 8.9–9.95 mA/V at IN for r_d 8–0 Ω; resistor drift ±0.25 % | "about 10 mA per volt", "5 mA per volt as U5 rises" | ✓ (sign: more U5 volts = less light) |
| V-3 | Full scale at IN | ±10 mA (interface: threshold + 4 … + 24 mA) / 9.3 mA/V | ±1.08 V at IN, ±2.15 V at U5_OUT | ±1.0 V if r_d → 0 | interface "Fibre out" | ✓ |
| V-4 | Bias feed | LD_BIAS = −5V0AMP + 10 Ω × I; I = (−V_f − LD_BIAS)/110.5 → I = (5 − 1.1)/120.5 | 32.4 mA, LD_BIAS −4.675 V | 28.6–36.4 mA (V_f 1.5–0.9 V, −5V0AMP −5.00…−5.25 V) | note "TP7 about −4.69 V", "steady 31 mA" | ✓ |
| V-5 | Laser current at U5 = 0 V | I = (LD_K − LD_BIAS)/110.5 + (LD_K − 0)/201 + (LD_K − LD_K_MON)/10 k = 32.4 − 5.5 − 0.2 | 26.7 mA (V_f 1.1) | 21.3 mA (V_f 1.5) … 29.3 mA (V_f 0.9); 20.5–31.4 mA with −5V0AMP ±5 % | note "about 24 mA with U5 at 0 V" | ✓ as "about"; range is 21–27 mA for V_f 1.5–1.1 |
| V-6 | Swing at FS | 26.7 ∓ 2.15 V × 4.65 mA/V | 16.7 … 36.7 mA around V-5 | — | note "14 to 34 mA for ±2 V" (uses 24 mA and 5 mA/V) | ✓ (consistent within the "about") |
| V-7 | Idle trim room through REF | U5 swing (±3.2 V guaranteed at our load, assumed between ±3.14 V at 100 Ω over temperature and ±3.3 V unloaded, p.6; ±3.45 V typ) minus ±2.15 V FS | ±1.05 V at U5_OUT → ±4.9 mA of idle | typ ±1.3 V → ±6.0 mA | bring-up note (idle via REF or R10/R53) | see EO-02 |
| V-8 | Max laser current (U5 at its negative limit) | V-5 with U5 = −3.45 V: 32.4 + (−1.1 + 3.45)/201 − 0.2 | 43.8 mA | 46.6 mA (U5 −3.5 V, −5V0AMP −5.25 V, R −1 %); 39.6 mA with R9 = R54 = 634 Ω | note "U5 at its 3.4 V limit reaches threshold + 31 mA" | ✗ see EO-01 |
| V-9 | Slope allowed for 5 mW at V-8 | s ≤ 5 mW/(I_max − Ith) | I_max 44 mA: 0.132 / 0.147 / 0.172 mW/mA for Ith 6 / 10 / 15 mA | I_max 47 mA: 0.122 / 0.135 / 0.156 | datasheet slope ≥ 0.1 mW/mA (2.0 mW at Ith + 20 mA), no maximum (p.2) | ✗ see EO-01 |
| V-10 | Bias sensitivity to −5V0AMP | dI/dV = 1/(110.5 + 10) (LD_K held by the laser) | 8.3 mA/V = 0.089 % FS per mV | — | R-07 ±1 % FS | see EO-04 |
| V-11 | Bias sensitivity to laser V_f | dI/dV_f = −(1/110.5 + 1/201 + 1/20 k) | −13.3 mA/V = 0.14 % FS per mV | V_f drift with temperature is not in the datasheet | R-07 | absorbed by the LD_TEMP-indexed correction (temperature-correlated) |
| V-12 | Bias drift from R10/R53 TCR | 32.4 mA × 100 ppm/K × 25 K | ±0.08 mA = ±0.87 % FS | R10/R53 also self-heat (64 mW each) | R-07 | see EO-04 |
| V-13 | U5 output offset | (V_OS 9 mV + 23 µA × 50 Ω) × 2 + 44 µA × 562 Ω (worst, p.5; formula p.13) | ±45 mV → ±0.22 mA (2.4 % FS), static | drift 0–50 °C: (22 µV/K × 2 + 70 nA/K × 562 Ω) × 25 K = 2.1 mV → 0.1 % FS | R-07 after auto-zero | ✓ |
| V-14 | IN while K1 changes over | +IN bias current (out of the pin) × R38: 7 µA × 10 k | +70 mV at IN (U5 +0.14 V, laser −0.65 mA) | +230 mV (23 µA) → laser −2.1 mA | note "R38 holds the input" | ✓ (holds within +0.07…+0.23 V, not at 0 V) |
| V-15 | LD_MON | 3.16 kΩ × Im; Im at idle = Im(Ith+20) × 14/20 | 0.221 … 2.21 V for Im(Ith+20) = 0.1 … 1 mA | at Ith + 24 mA: 0.38 … 3.79 V (saturates near +2V50REF) | note "0.22 to 2.2 V at the idle point" | ✓ |
| V-16 | LD_MON corner | 1/(2π × 3.16 k × 100 n) | 504 Hz | — | note "500 Hz" | ✓ |
| V-17 | LD_TEMP | 3.0 V × R52/(R52 + RT1); RT1 = 27.219 / 10.000 / 4.161 kΩ at 0 / 25 / 50 °C (p.17) | 0.806 / 1.500 / 2.118 V | RT1 ±1 %, B ±1 %: ±4 mV (±0.15 K) at 25 °C | note "0.8 V at 0 C, 2.2 V at 50 C" | ✗ 2.12 V at 50 °C (EO-09) |
| V-18 | LD_TEMP slope | 3.0 × 10 k × 376.6 Ω/K/(20 k)² (dR/dT from the 20/30 °C table values) | 28.2 mV/K | — | note "28 mV per C" | ✓ |
| V-19 | RT1 current and self-heating | 3.0/(RT1 + 10 k); P = V²/RT1 | 0.08–0.21 mA, ≤ 0.23 mW → ≤ 0.23 K at 1 mW/K | permissive current 0.31 mA (p.12) | — | ✓ |
| V-20 | LD_K_MON | (3.0 V + LD_K)/2 | 0.95 V at LD_K −1.1 V | 0.75 V (−1.5 V) … 1.05 V (−0.9 V); 1.65 V with D7 clamping (+0.3 V) | note "about 0.7 to 0.9 V" | ✗ minor (EO-09) |
| V-21 | LD_BIAS_MON | 3.0 × 33.2/43.2 + LD_BIAS × 10/43.2 = 2.3056 + 0.2315 × LD_BIAS | 1.222 V | 1.206–1.241 V (LD_BIAS −4.75…−4.60 V) | note "2.306 V + 0.2315 × LD_BIAS, about 1.22 V" | ✓ |
| V-22 | Monitor corners | 100 nF with 5 k (C46 at 25 °C, C47) and 7.69 k (C48) | 318 Hz, 318 Hz, 207 Hz | C46: 218 Hz at 0 °C, 541 Hz at 50 °C | — | ✓ |
| V-23 | Test tap ratio | 50/(953 + 50) | 1/20.06: ±107 mV for ±2.15 V | — | note "20:1, about ±100 mV" | ✓ |
| V-24 | LD_BIAS filter | C34 (10 µF X5R, ≈ 8 µF at 4.7 V, assumed) with R41 ∥ 110.5 Ω = 9.2 Ω | 2.2 kHz | — | — | ✓ (rail noise below 2 kHz passes; see EO-04) |
| V-25 | Supply draw | see black box: U5 11 mA typ / 15 mA max (p.6) on each rail, plus output current; bias path 32.4 mA on −5V0AMP | +5V0AMP 16.5 mA typ (idle); −5V0AMP 43.4 mA typ | +5V0AMP 34 mA (U5 held at +2 V); −5V0AMP 70 mA (overload, U5 at −3.45 V) | R-10 (board total) | for the comparison stage |

## Ratings and states

| Part | State | Sees | Limit (page) | OK |
|---|---|---|---|---|
| laser (D1) | normal, full scale | 14–34 mA (V-6), light ≤ s × 24 mA | 100 mA, 5 mW (T13DA p.2) | ✓ for s ≤ 0.2 mW/mA (note's claim holds) |
| laser (D1) | input overload; or both rails up with the DACs at any code | U5 at its negative limit: 43.8 mA typ, 46.6 mA worst (V-8) = Ith + 29 … 41 mA | 100 mA ✓; 5 mW needs s ≤ 0.12–0.17 mW/mA (V-9), not bounded by the datasheet | ✗ EO-01 |
| laser (D1) | −5V0AMP up, +5V0AMP down | U5 runs on 0/−5 V and is enabled (SD = 0 V is 2.5 V above the −2.5 V midpoint, p.14), its input is at its positive rail, the output can sit anywhere in about −3.45 … −1.55 V → laser 35–44 mA | as above | ✗ EO-01 (same bound) |
| laser (D1) | +5V0AMP up, −5V0AMP down | LD_BIAS ≈ 0 V; U5 output +1.55 … +3.45 V pushes LD_K positive; D7 clamps at ≤ 0.3 V (≤ 16 mA: (3.45 − 0.3)/201) | reverse 2 V (p.2); D7 V_F 300 mV max at 10 mA, 470 mV at 100 mA (PMEG p.3) | ✓ |
| laser (D1) | power-down, either rail first | C34 holds LD_BIAS for about 0.1 ms (10 µF × 10 Ω); the laser current stays inside the bounds above | as above | ✓ apart from EO-01 |
| laser (D1) | ESD on TP2 | TP2 exposes the laser cathode; D7 clamps the positive (reverse) direction only | ESD-sensitive (p.3 notes) | note: handle TP2 with ESD care; not a finding |
| monitor PD (in D1) | any | reverse bias ≤ 3.0 V; current ≤ 1 mA × 37/20 = 1.9 mA at overload | 15 V, 5 mA (p.2) | ✓ |
| laser driver amp (U5) | normal | ±5 V supplies (assumed within ±5 %) | ±4…±6 V operating, ±6.75 V abs max (p.4) | ✓ |
| laser driver amp (U5) | unpowered, IN driven by the source | input ESD path into the rails; current limited only by the source (R16 on Front End, per the note) | abs max: input within the rails (p.4); no clamp-current rating given | assumption in the black box |
| laser driver amp (U5) | dissipation | 12.5 mA × 10 V + output 5.5 mA × 5 V ≈ 0.15 W; 182 K/W → +28 K → Tj ≈ 78 °C at 50 °C ambient | 150 °C (p.4) | ✓ |
| reverse clamp (D7) | normal | 0.9–1.5 V reverse; leakage µA | 60 V, 200 mA, 300 mW (PMEG p.2) | ✓ |
| modulation resistors (R9, R54) | U5 at +3.45 V, LD_K −1.5 V | 61 mW each | 0603 0.1 W | ✓ (note's "120 mW for the pair" ✓) |
| bias resistors (R10, R53) | LD_K −0.9 V, −5V0AMP −5.25 V | 72 mW each (36 mA in the pair) | 0603 0.1 W | ✓ (72 %) |
| bias feed (R41) | as above | 13 mW | 0402 0.063 W | ✓ |
| tap resistor (R58) | U5 ±3.45 V into 50 Ω | 11 mW | 0402 0.063 W | ✓ |
| feedback (R35, R36) | U5 ±3.45 V | 5 mW each | 0402 0.063 W | ✓ |
| capacitors | C12, C14 (50 V X5R) at 5 V; C34 at 4.7 V; 25 V X7R 100 nF parts at ≤ 5 V | DC bias loss small at ≤ 10 % of rating (assumed) | — | ✓ |
| MCU ADC inputs (other sheet) | +2V50REF absent while −5V0AMP is up | LD_BIAS_MON −1.08 V (source via R62 33.2 k: ≤ 0.13 mA into a clamp), LD_K_MON −0.55 V (via R60 10 k: ≤ 0.08 mA) | MCU limits are on ProbeControl | EO-11 (for the comparison) |

## Dynamics

**U5 stability.** Current feedback, SOT-23-6, G = +2: R_F = 562 Ω against the 560 Ω the datasheet optimises the SOT-23-6 for (p.12 §8.2, Fig 27); no capacitor across R_F; R_G = 562 Ω ≫ the 20 Ω practical minimum (p.13). Output load is resistive (201 Ω into a low-impedance node, 1124 Ω, 1003 Ω); the LD_K node's 15–22 pF sits behind 201 Ω, so it does not appear as a capacitive load on the pin (Fig 21 concerns direct loads of 5–120 pF). Stable. ✓

**U5 bandwidth.** Small signal 1.2 GHz (0.5 Vpp, RL 100 Ω; p.5, Fig 1 shows about +1 dB peaking near 800 MHz); 750 MHz at 2 Vpp; 500 MHz at 4 Vpp (p.5 LSBW, Fig 2). Full scale at U5_OUT is ±2.15 V = 4.3 Vpp, so full-scale signals see about 500 MHz (EO-07). Slew 4200 V/µs (4 V step): full-power bandwidth for 2.15 V peak = 4200/(2π × 2.15) = 311 MHz for a sine, i.e. a full-scale step is slew-limited (rise about 0.8 ns for 3.4 V 10–90 %).

**Laser.** tr/tf 0.1 ns typ, 0.2 ns max (20–80 %) at Ib = Ith (p.2). Single-pole equivalent: 20–80 % = 1.386 τ → τ ≤ 0.144 ns → ≥ 1.1 GHz (2.2 GHz typ). This is specified at threshold, the slowest bias point; at Ith + 14 mA the laser is faster.

**Laser cathode node (LD_K).** The node carries D7 (14 pF typ, 20 pF max at 1 V, PMEG p.3) plus about 1.5 pF of pads (TP2, R60, R10/R53, R9/R54). Between the node and the laser die sit the TOSA leads and bond wires (inductance not in the datasheet; 2–5 nH assumed for leads bent down into holes). Model (U5 as an ideal source, 201 Ω, node with 110.5 Ω and 10 k to AC ground, laser branch L + r_d):

| L (lead) | r_d | D7 as drawn (14 pF + 1.5 pF) | D7 with 33 Ω in series | clamp of 2 pF |
|---|---|---|---|---|
| 2 nH | 5 Ω | peak +5.1 dB at 853 MHz; at 700 MHz +4.2 dB; −3 dB 1.37 GHz | flat (−0.4 dB at 700 MHz); −3 dB 2.4 GHz | +1.0 dB at 700 MHz; peak +5.9 dB at 1.8 GHz |
| 3 nH | 5 Ω | peak +5.7 dB at 706 MHz; −3 dB 1.13 GHz | −0.4 dB at 700 MHz; −3 dB 1.6 GHz | +1.4 dB; peak at 1.5 GHz |
| 5 nH | 5 Ω | peak +6.1 dB at 551 MHz; −3 dB 876 MHz | −1.2 dB at 700 MHz; −3 dB 994 MHz | +2.2 dB; peak at 1.1 GHz |
| 3 nH | 8 Ω | peak +3.3 dB at 666 MHz | −1.0 dB at 700 MHz; −3 dB 1.5 GHz | +1.3 dB |

With D7 as drawn the node resonance falls at 470–850 MHz, inside or just above the 700 MHz the sheet must pass, with 2.4–5.7 dB of peaking at 700 MHz. A series resistor of about 33 Ω turns D7's capacitance into a damper and flattens the response (EO-03). The model's L and r_d are assumptions; the conclusion that matters is where D7 puts the resonance, which follows from its datasheet capacitance.

**EO-01 on paper.** Rise times added in quadrature: U5 0.35/1.2 GHz = 0.29 ns; laser 10–90 % ≤ 0.2 ns × 1.585 = 0.32 ns (0.16 ns typ); node 0.35/(0.86–1.37 GHz) = 0.26–0.41 ns as drawn, 0.15–0.35 ns damped. Typical laser, damped node: 0.38–0.49 ns → 710–920 MHz. Worst-case laser and an undamped 5 nH node: 0.62 ns → 560 MHz. So EO-01 is met with the typical laser; the margin depends on D7 and the lead inductance, and the datasheet's laser maximum is at threshold (pessimistic for our bias).

**Noise (EO-02, ≤ 0.6 % FS rms).** U5 output noise √((2.3 nV × 2)² + (18.5 pA × 562 Ω)² + (3 pA × 50 Ω × 2)² + 2 × (3.05 nV)² + (0.91 nV × 2)²) = 12.4 nV/√Hz (p.5; 50 Ω source assumed) → 57 pA/√Hz in the laser; resistor current noise of 201 Ω, 110.5 Ω and 10 k: 15 pA/√Hz. Laser RIN −154 dB/Hz typ, −145 dB/Hz max at 2 mW (p.2); noise = P_idle × √(RIN × B), P_idle/FS = 14/9.3.

| Noise bandwidth | Electrical | RIN typ | RIN max | Total (RIN max) |
|---|---|---|---|---|
| 470 MHz (300 MHz link × 1.57) | 0.015 % FS | 0.065 % FS | 0.184 % FS | 0.18 % FS rms |
| 1.1 GHz (700 MHz × 1.57) | 0.023 % FS | 0.100 % FS | 0.281 % FS | 0.28 % FS rms |

✓ with ≥ 2× margin. Assumptions: RIN is specified at 2.2 GHz and 2 mW only; idle light is 1.4–2.8 mW; reflections are blocked by the isolator. −5V0AMP noise reaches the laser through V-10 (8.3 mA/V) below the 2.2 kHz LD_BIAS corner: 1.1 mV rms of rail noise there adds 0.1 % FS. U5's supply rejection is 48 dB min at low frequency (p.6) and about 20 dB at 100 MHz (Fig 18).

## Notes and names checked

| Text on the sheet | What the parts give | OK |
|---|---|---|
| D1 data: threshold 10 typ / 15 max mA, ≥ 2 mW at Ith + 20 mA, 5 mW, 100 mA, 2 V reverse | T13DA p.2 | ✓ |
| "R10 and R53 in parallel (110 ohm) … set about 24 mA with U5 at 0 V" | 26.7 mA at V_f 1.1 V, 21.3 mA at 1.5 V (V-5) | ✓ as "about" |
| "R9 and R54 in parallel (201 ohm) take 5 mA away per volt … 14 to 34 mA for ±2 V" | 4.98 mA/V ideal, 4.65 with r_d (V-2) | ✓ |
| "U5 … non-inverting, gain +2 (R35 = R36 = 562 ohm)"; "non-inverting at gain 2 near 1.2 GHz" | V-1; p.5 SSBW 1.2 GHz | ✓ |
| "inverting stages of these amplifiers stop near 550 MHz" | design rationale; p.7 Fig 4 (A_V = −1) | ✓ (not this sheet's circuit) |
| "The cathode drive inverts, and J1 pin 3 is now +IN, so more volts at +IN still give more light" | on this sheet more volts at IN give less light; the rest depends on Front End and Switch | for the comparison stage |
| "R16 (Front End) is the only line termination; R38 (10 k) holds the input while K1 changes over" | IN is 10 kΩ ∥ ≈ 1.3 pF; holds within +0.07…+0.23 V (V-14) | ✓ |
| "Keep R9, R54, R10, R53, D7 and U5 within a few mm of the leads" | consistent with the node analysis | ✓ |
| Bring-up: "set the idle to threshold + 14 mA with REF (about 10 mA per volt; more REF, less light) or R10 / R53" | 9.3 mA/V at IN; REF's sign is set on other sheets | ✓ here |
| "swing … threshold + 4 to + 24 mA, under the 5 mW peak for slopes up to 0.2 mW/mA" | 24 × 0.2 = 4.8 mW | ✓ |
| "input overload (U5 at its 3.4 V limit) reaches threshold + 31 mA: if the measured slope is above 0.15 mW/mA, fit 634 ohm" | true only when the idle is set with U5 at 0 V; with REF trimming, or a low threshold, or cold, the overload current is 44–47 mA regardless of the idle (V-8) | ✗ EO-01 |
| "TP2 … laser current = (TP2 − LD_BIAS)/110 ohm + (TP2 − U5 output)/201 ohm" | omits the R60 term (−0.2 mA) that the other note has | ✗ minor (EO-09) |
| "R10 / R53 carry a steady 31 mA (100 mW for the pair); R9 / R54 see up to 120 mW for the pair with U5 at +3.5 V" | 32.4 mA, 116 mW (V_f 1.1) … 29 mA, 93 mW (V_f 1.5); R9/R54 ≤ 122 mW pair | ✓ |
| "D7 keeps the laser from being reverse biased (2 V maximum)" | ≤ 0.3 V | ✓ |
| LD_MON: "cathode on +2V50REF, 3.0 V from the REF3030" | the net is named 2.50 V | ✗ EO-08 |
| "R39 is 0.1 % thin film because it is the reference for the auto-zero" | the monitor's tracking error is ±1.0 dB typ, ±1.5 dB max (p.2), far above 0.1 % | ? EO-05 |
| "0.1 to 1 mA at threshold + 20 mA gives 0.22 to 2.2 V at the idle point"; "flattens above about 2.8 V … above 40 % of positive full scale"; "C36 filters it (500 Hz)" | V-15, V-16; 2.8 V reached at Ith + 17.7 mA = 37 % of the positive swing | ✓ |
| "Cal: the cal amplifier gives a third of its old swing (R27 332 ohm) and reaches U5 through R45 and R38 … R16, R38, R45 are 0.1 %" | R38 is 0.1 % (RNCF0603BTE10K0) ✓; the rest is on other sheets | for the comparison stage |
| LD_TEMP: "RT1 … sits right beside the laser can (the can is too low to put it under)" | RT1's library description says "on the board under the laser can" | ✗ EO-10 |
| "about 1.5 V at 25 C and 28 mV per C (0.8 V at 0 C, 2.2 V at 50 C)" | 1.500 V, 28.2 mV/K, 0.806 V, **2.118 V** (V-17) | ✗ EO-09 |
| "Test access … U5 output at 20:1, about ±100 mV at the scope for full scale" | V-23 | ✓ |
| "LD_K_MON (CMN.AN3) = 1.5 V + LD_K / 2, about 0.7 to 0.9 V" | 0.75–1.05 V (V-20) | ✗ minor (EO-09) |
| "LD_BIAS_MON … = 2.306 V + 0.2315 × LD_BIAS, about 1.22 V"; "Laser current = (LD_K − LD_BIAS)/110.5 + (LD_K − U5 out)/201 + (LD_K − LD_K_MON)/10 k, with U5 out = 2 × U5 input" | V-21; KCL at LD_K with the signs right | ✓ |
| "TP7 is LD_BIAS (about −4.69 V), TP10 is LD_TEMP (about 1.5 V at 25 C, +28 mV per C)" | −4.675 V; V-17/18 | ✓ |
| Layout of the notes | the "Test access" block (x 1150) is drawn over the right end of the "LD_TEMP" block (x 850): both are hard to read on the sheet | ✗ EO-09 |

## Omit/DNP parts

None: no part on this sheet is fitted as Omit/DNP.

## Watch-list items

| Item | Result |
|---|---|
| Total low-ESR capacitance on +2V50REF stays about ≤ 10 µF (REF30xx output caution) | This sheet puts no capacitor directly on +2V50REF. C46, C47 and C48 (100 nF each) sit behind RT1 (≥ 4.2 kΩ) and R61/R63 (10 kΩ), so they do not load the reference output as low-ESR capacitance. Contribution: 0 µF. Any fix for EO-06 must keep this (use a series resistor before a capacitor). ✓ |

## Test access

Laser cathode (TP2), bias rail (TP7), monitor light (TP1), temperature (TP10) and the amp output (J9, 20:1 into 50 Ω; a DMM on J9 reads U5_OUT through 953 Ω). With these the laser current, idle, swing, monitor scale and temperature can all be measured on the bench. The amp input (IN) has no test point on this sheet; J9 shows it as 2 × IN. ✓

## Findings

| ID | Stage | Sheet | Part(s) | Type | Sev | Finding | Evidence | Proposed fix | Status | Decision | Commit |
|---|---|---|---|---|---|---|---|---|---|---|---|
| EO-01 | internal | E-O Converter | laser (D1), laser driver amp (U5), modulation resistors (R9, R54), bias resistors (R10, R53) | risk | B | In any state where the amp output reaches its negative limit (input overload, DACs at any code, or −5V0AMP up with +5V0AMP down), the laser current is 44 mA typ, 47 mA worst, whatever the idle is set to. That is Ith + 29 … 41 mA. The 5 mW limit (R-08, EO-03) then holds only for slopes ≤ 0.12–0.17 mW/mA, and the datasheet gives only a minimum slope (0.1 mW/mA), no maximum, no minimum threshold and no temperature data. The bring-up note's "threshold + 31 mA" holds only when the idle is set with U5 at 0 V; with REF trimming or a low-threshold laser it does not. Cold (0 °C) lowers the threshold and raises the slope, so the margin shrinks further. | V-8, V-9; T13DA p.2; LMH6703 p.6, Fig 26 (swing ±3.45 V typ, no max); p.14 (SD with +5 V absent) | P1 (active bias sink, so the bound is idle + 16.7 mA = Ith + 31 mA in every state, with a bring-up slope check) and P7 (note). Minimum without hardware: P7 alone. | open | note fixed now (P7, commit 994f757); hardware (P1) held until the first laser is measured (user 2026-12-12) | 994f757 (note) |
| EO-02 | internal | E-O Converter | laser driver amp (U5), bias resistors (R10, R53), laser (D1) | risk | B | The bias current is fixed (−5V0AMP through 120.5 Ω), so every idle correction, including the in-use temperature correction "added to REF", has to come out of U5's swing. U5 has ±1.05 V of DC room beyond full scale (±4.9 mA of idle) guaranteed, ±1.3 V (±6.0 mA) typical. A DFB threshold typically moves −3…−6 mA to 0 °C and +4…+10 mA to 50 °C (assumed T0 = 50–70 K; the datasheet gives no threshold-versus-temperature data). At 50 °C with a 10–15 mA-threshold laser, either the light-increasing half of full scale clips in U5, or the bottom of the swing (threshold + 4 mA) drops below threshold. | V-7; LMH6703 p.6; T13DA p.2 (Ith 10 typ / 15 max at 25 °C only); assumed T0 | P1 (the bias carries the temperature correction; U5 keeps its full room). Minimum without hardware: measure Ith at 0/25/50 °C at bring-up. | open | P1 held until the first laser is measured: threshold at 0/25/50 °C (user 2026-12-12) |  |
| EO-03 | internal | E-O Converter | reverse clamp Schottky (D7), laser (D1) | risk | C | The reverse clamp (D7) puts 14 pF typ / 20 pF max on the laser cathode node. With the TOSA lead inductance this makes a resonance at about 470–850 MHz, with 2.4–5.7 dB of peaking at 700 MHz in the laser current (model with 2–5 nH and 5–8 Ω, assumed). This is ringing in the light inside the band EO-01 must pass. | PMEG6002EB p.3 (Cd); model table in Dynamics | Add about 33 Ω (0402, 1 %) in series with D7. This makes D7 a damper: the model is flat to ≥ 1 GHz. The reverse clamp still holds, at ≤ 0.3 V + 16 mA × 33 Ω = 0.83 V < 2 V. Alternatively, check the light's step response on the bench first. | fixed | fix (P2), user 2026-12-12; fit 0 Ω if the bench shows no ringing | 893a21f; library e38ba9a |
| EO-04 | internal | E-O Converter | bias feed (R41), bias resistors (R10, R53) | risk | C | The laser's zero (idle light) follows −5V0AMP at 8.3 mA/V = 0.09 % FS per mV. ±1 % FS after auto-zero (R-07) therefore needs the rail to stay within about ±11 mV of its auto-zero value over 0–50 °C and load, or firmware has to correct from LD_BIAS_MON (0.21 mV at the ADC per mV of rail). R10/R53 (1 % thick film, ±100 ppm/K assumed) add up to ±0.9 % FS over ±25 K and drift as they self-heat (64 mW each). | V-10, V-12, V-21 | P1 removes it (rail, V_f and R10/R53 drift). Without P1: 0.1 % / ≤ 25 ppm/K parts at R10/R53 and the rail stability recorded in the black box. | open | P1 held (see EO-02); rail stability goes into the black box |  |
| EO-05 | internal | E-O Converter | monitor load resistor (R39), laser (D1) | question | C | The LD_MON note says R39 is 0.1 % because "firmware brings the idle light back to a stored LD_MON reading". The monitor photodiode's tracking error is ±1.0 dB typ, ±1.5 dB max over −40…85 °C. Prorated to 0–50 °C (±0.4 dB typ, ±0.6 dB max), holding LD_MON constant can leave the fibre light 10–15 % of the idle (15–23 % FS) away, which is 100× R39's tolerance. Which mechanism is meant to hold R-07 over temperature: the LD_MON hold, or the LD_TEMP-indexed REF correction (the other note)? | T13DA p.2 (tracking error); V-15 | If the LD_TEMP-indexed correction holds R-07, change the note: LD_MON is a same-temperature health check, or its stored target is indexed by LD_TEMP. R39 can stay. | fixed | fix (P4): note reworded, R39 stays | be7bc15 |
| EO-06 | internal | E-O Converter | laser (D1) pin 4 | risk | C | The monitor photodiode's cathode (D1 pin 4) sits straight on +2V50REF with no local bypass. The photocurrent's signal part (±0.05–0.47 mA at full scale, DC to GHz) flows in the reference net and returns through C36 and COM, wherever +2V50REF is decoupled on the other sheets. This puts signal-correlated current on a reference net shared with Amp Bias, Calibration and Front End. | T13DA p.2 (Im 0.1–1 mA at Pf; PD 10–20 pF); nets.csv | P3: 100 Ω from +2V50REF to D1 pin 4, 1 µF to COM at the pin. | fixed | fix (P3), user 2026-12-12 | 9f82bf8; library 587423c |
| EO-07 | internal | E-O Converter | laser driver amp (U5) | question | C | At full scale (4.3 Vpp at U5_OUT) U5's bandwidth is 500 MHz (LSBW at 4 Vpp), and a full-scale step is slew-limited (about 311 MHz full-power bandwidth). Both are below the 700 MHz of EO-01, but above R-13's 425 MHz. Does EO-01 apply to small signals only (as usual for "−3 dB"), or at full scale too? | LMH6703 p.5 (LSBW, SR), p.7 Fig 2 | P5: treat EO-01 as small-signal; record the full-scale figure as an accepted compromise. | open | P5 proposed (small-signal reading); requirement decision for the comparison stage |  |
| EO-08 | internal | E-O Converter | (net) +2V50REF | note | D | The net is named +2V50REF but this sheet's notes, and every monitor formula on it (LD_TEMP 1.5 V at 25 °C, LD_K_MON = 1.5 V + LD_K/2, LD_BIAS_MON = 2.306 V + …), use 3.0 V (REF3030). With 2.50 V every monitor value scales by 0.833, and LD_MON's linear range ends about 0.5 V lower. | sheet notes; V-17, V-20, V-21 | Interface name; not changed here. For the comparison stage: confirm the voltage, then rename the net or fix the notes. | open | for the comparison stage (P6) |  |
| EO-09 | internal | E-O Converter | sheet notes | note | D | Note corrections: LD_TEMP at 50 °C is 2.12 V, not 2.2 V; LD_K_MON spans about 0.75–1.05 V, not 0.7–0.9 V; the TP2 laser-current formula lacks the (TP2 − LD_K_MON)/10 k term the other note has; the overload sentence is wrong as stated (EO-01). The "Test access" note block overlaps the "LD_TEMP" block. | V-17, V-20; note texts; sheet.png | Edit the note texts and move the "Test access" block clear of the "LD_TEMP" block (this sheet). | fixed | fix (P7), user 2026-12-12 | 994f757 |
| EO-10 | internal | E-O Converter | NTC (RT1) | note | D | RT1's description says "on the board under the laser can", but the sheet note says it sits beside the can (the can is 0.3 mm off the board, no parts under it). | parts.csv; note text | Change the description in the library row (DbLib): "beside the laser can, joined to it with thermal epoxy". | fixed | fix (P8), user 2026-12-12 | 6f94c97; library 54db0ed |
| EO-11 | internal | E-O Converter | cathode monitor (R60, R61), bias monitor (R62, R63) | note | C | While +2V50REF is absent and −5V0AMP is present (e.g. +5V0AMP, which presumably feeds the reference, still coming up), LD_BIAS_MON sits at −1.08 V and LD_K_MON at −0.55 V. The MCU's ADC pins then source up to 0.13 mA and 0.08 mA through their clamp diodes. | V-20, V-21 with 0 V reference | Comparison stage: check against the MCU's injected-current limit. Nothing to change here if it is within it. | open | for the comparison stage (P9) |  |

## Fix proposals (2026-12-12, waiting for the user's yes)

**P1: active bias current sink (EO-01, EO-02, EO-04).** Replace the resistor bias (R10, R53, R41, C34, C35; net LD_BIAS) with a current sink from LD_K to −5V0AMP:
- sink transistor (new, MMBT3904 SOT-23): collector to LD_K through a new 33 Ω 0603 collector resistor (isolates its ≈ 4 pF and damps the node);
- emitter resistor (new, 30.1 Ω 0.1 % 25 ppm/K 0603) to −5V0AMP, with 100 nF at its rail end;
- sink op amp (new, any ±5 V unity-gain-stable precision part with inputs to about −3 V, e.g. OPA196 SOT-23-5; DbLib and JLC to be checked) driving the base through 1 k;
- four set resistors, 0.1 %: set voltage V_SET → 24.9 k → non-inverting input → 10.0 k → −5V0AMP; emitter → 10.0 k → inverting input → 24.9 k → COM. With equal ratios the loop gives V_E − V(−5V0AMP) = (10.0/24.9) × V_SET, so I_bias = V_SET × 13.3 mA/V; 40 mA at V_SET = 3.0 V is the hard ceiling. Rail sensitivity with 0.1 % parts ≤ 1.2 mV/V at the emitter = 0.0004 % FS per mV of −5V0AMP (today 0.089 %, about 200× less).

Set point, two variants:
- **B (recommended): firmware-set.** A third I2C DAC on I2C4 with its reference on +2V50REF. Its non-volatile default sets a safe idle at power-up, and its output is 0 V (laser off) when the reference is absent. Firmware sets I_bias = Ith(T) + 14 mA from a table against LD_TEMP, logged at calibration, the way REF is logged today. This needs I2C4 and +3V3 on this sheet (or the DAC on another sheet plus one new net). That is an interface change, which this window may not draw; it goes to the comparison stage and Gate B.
- **A: on-sheet analog.** A second 10 k NTC (NCP18XH103F03RB) beside the can, in a divider from +2V50REF: series Ry, NTC ∥ Rp, bottom Rx. These are fitted per laser from Ith at 0/25/50 °C. Example: a 10 mA, T0 = 60 K laser is tracked within 1.2 mA over 0–50 °C with Rx 9.31 k, Ry 200 Ω, Rp 15.0 k; the residual stays on REF.

Other changes in P1: bias monitor R62 goes to −5V0AMP, so LD_BIAS_MON reads the rail, 2.306 + 0.2315 × V(−5V0AMP) = 1.148 V (port unchanged, meaning "−5 V rail" as the note says). TP7 moves to the sink emitter (I_bias = (TP7 − V(−5V0AMP))/30.1 Ω).

Effect: U5's DC output stays near 0 V, so its full room beyond full scale (±1.14 V = ±5.5 mA) is left for residual corrections (EO-02). The overload bound becomes idle + 4.85 mA/V × 3.45 V = idle + 16.7 mA in every state, i.e. Ith + 31 mA at any temperature (EO-01). Bring-up rule: measure the slope at 0 °C; if s > 0.16 mW/mA, fit 634 Ω at R9 and R54, which gives Ith + 24.6 mA and s ≤ 0.2 mW/mA. The bias no longer depends on the rail (about 200× less) or on the laser's V_f (EO-04).

Correction made while costing the proposal: the four set resistors' mismatch acts on the whole 5 V rail. Static 0.1 % gives up to 0.21 mA (2.3 % FS), which bring-up trims out. Drift with ±25 ppm/K parts is up to ±0.13 mA (±1.4 % FS) over ±25 K; ±10 ppm/K tracking gives ±0.6 % FS. That is not better than today's R10/R53 (±0.9 % FS). Like today it is temperature-correlated, so the LD_TEMP table absorbs the repeatable part. A matched thin-film array (≤ 5 ppm/K tracking) or a set reference riding on −5V0AMP would cut it.

Without the 110 Ω shunt the modulation gain rises 4 % (4.85 mA/V at U5_OUT) and the node loses damping, so P2 is required: model ≤ 1.1 dB peak, −3 dB ≥ 870 MHz. Sink noise about 0.7 nA/√Hz below 1 MHz = 0.008 % FS. Transistor ≤ 73 mW; resistors within rating. Supply draw falls: −5V0AMP carries the idle (≈ 24 mA for a 10 mA-threshold laser) instead of 32.4 mA, and U5 no longer sources 5.5 mA DC from +5V0AMP. The sink op amp adds ≤ 0.5 mA.

New fault mode (found while costing): with −5V0AMP up and the op amp's +5V0AMP missing, or the op amp's inputs balanced at a zero set point, its output is undefined. If it drives the base high, the sink saturates and only R_C + R_E (63 Ω) limit the current: (5 − 1.1 − 0.2)/63.1 Ω ≈ 59 mA, plus U5's share. That is worse than today's 44–47 mA. It must be designed out: offset the set divider so that a zero set point drives the output firmly low, add a base pull-down to −5V0AMP, and check the op amp's behaviour with one rail missing. Then verify it on the bench.

**P2: damper in the D7 leg (EO-03).** New 33 Ω 1 % 0402 (JLC Basic C25105) between LD_K and the clamp Schottky D7's anode. Laser reverse clamp ≤ 0.3 V + 16 mA × 33 Ω = 0.83 V < 2 V. Model: flat to ≥ 0.95–2.4 GHz with today's bias, ≤ 1.1 dB peak with P1.

**P3: local photodiode feed (EO-06).** New 100 Ω 1 % 0402 (JLC Basic C25076) from +2V50REF to D1 pin 4 (new local net) and new 1 µF 25 V X5R 0402 (JLC Basic C52923) from that net to COM at the pin. Corner 1.6 kHz: the signal-band photocurrent returns locally. Photodiode bias drops 7–70 mV at idle, ≤ 0.19 V at overload. Nothing lands directly on +2V50REF, so the watch-list row still holds.

**P4: LD_MON note (EO-05).** Reword: LD_MON (scale 3.16 kΩ × Im) is a same-temperature check of the idle light; the monitor's tracking error over temperature is ±1 dB typ, ±1.5 dB max, so the temperature law comes from LD_TEMP (the REF table, or with P1-B the bias table). R39 stays.

**P5: full-scale bandwidth (EO-07).** Treat EO-01 as a small-signal figure. Record as an accepted compromise: at full scale, U5 gives about 500 MHz and slew-limited steps (≈ 0.8 ns 10–90 %). Meeting 700 MHz at full scale would need a smaller U5 swing (more mA/V, which worsens EO-01) or a faster driver; not proposed.

**P6: reference net name (EO-08).** Comparison stage: confirm the reference voltage. If it is 3.0 V, rename +2V50REF to +3V00REF on every sheet at Gate B. Nothing on this sheet.

**P7: notes (EO-09, and EO-01's sentence).** LD_TEMP "2.1 V at 50 C"; LD_K_MON "about 0.75 to 1.05 V"; the TP2 formula gains "+ (TP2 − LD_K_MON)/10 k"; the bring-up overload sentence states the real bound (as in P1, or for today's circuit: "with the input overloaded the laser gets 44–47 mA whatever the idle; measure the fibre power there at bring-up, ≤ 4.5 mW with a cold margin"); move the "Test access" block below the LD_TEMP block. Notes are rewritten for whatever P1–P3 change.

**P8: RT1 description (EO-10).** DbLib row and the part's description on the sheet: "NTC Thermistor 10k 1% B25/50 3380K 0603 - beside the laser can (the can sits 0.3 mm off the board), joined to it with thermally conductive epoxy, for drift compensation".

**P9: negative monitor levels at power-up (EO-11).** No change here: ≤ 0.14 mA into the MCU's clamps. The comparison stage checks it against the MCU's injected-current limit.

## Risks the proposals add (2026-12-12)

| Proposal | Risk it retires (and how sure) | Risk it adds | Containment |
|---|---|---|---|
| P2 | Ringing at 470–850 MHz. Model only: lead inductance and r_d are assumed. | Laser reverse clamp ≤ 0.83 V instead of 0.3 V (limit 2 V). Weaker against fast positive spikes on LD_K, e.g. ESD on TP2. −0.4 to −1.6 dB at 700 MHz in the model. | Footprint fitted 33 Ω; fit 0 Ω if the bench shows no ringing, which restores today's circuit. ESD care at TP2. |
| P3 | Signal current on +2V50REF. Its effect depends on how other sheets use the reference, so it is unproven from this sheet. | Photodiode bias −7…−70 mV at idle, −0.19 V at overload: LD_MON's saturation point drops by that much. | None needed. |
| P4, P7, P8 | Wrong notes. | P7's new bring-up rule makes someone overload the input on purpose to measure peak light; on a high-slope laser that test itself can pass 5 mW. P8 edits a shared library row. | Write the test as a ramp: lower the idle first, step U5 down while watching the power meter, stop at 4.5 mW. |
| P5 | — | Full-scale edges are slew-limited (≈ 0.8 ns) and visible to users. | A requirement decision, not a circuit risk. |
| P6 | A misleading net name. | A project-wide rename can split the net silently if one sheet keeps the old name. | Do it at Gate B with a netlist compare before and after. |
| P1 (sink) | In normal operation: overload = idle + 16.7 mA at any temperature (EO-01), U5 headroom (EO-02), rail and V_f dependence (EO-04). Threshold data are assumed, so the size of EO-01/02 is not proven either. | (1) The fault case is no better than today. A failed or partly powered op amp can saturate the sink (≈ 59 mA, + 16.7 mA from U5). Even with a passive ceiling, a fault gives ceiling + 16.7 mA, about today's 44–47 mA unless the ceiling is set per laser. (2) A new feedback loop that must be shown not to oscillate. (3) The node loses its 110 Ω damping, so P2 becomes mandatory. (4) Temperature drift is not improved (±1.4 % FS worst). (5) A: per-unit fitting errors, NTC lag during warm-up, hand rework of 0402 parts by the laser. B: laser bias depends on firmware, I2C and the DAC's power-up value; I2C lines next to the laser; DAC stock (32 at LCSC). (6) LD_BIAS_MON changes meaning, so firmware must follow. (7) About 11 new parts in an already-routed corner. | A passive V_be current limit (second small transistor across the emitter resistor), with its ceiling set per laser just above the 50 °C idle. An offset so a zero set point drives the sink off. A base pull-down. Simulation, then a bench check of power-up in every rail order. |

Conclusion: the cheap set (P2 with its 0 Ω fallback, P3, P4, P7, P8) retires more risk than it adds. P1 adds new failure modes and, without a per-laser ceiling, does not improve the worst case. Its benefits are in normal operation, and how much they matter depends on threshold and slope data the datasheet does not give. Measure the first laser (slope at 0 °C; threshold at 0/25/50 °C), then decide on P1.

## Fixes made

| Finding | Change | Commit | Verified (netlist before/after) |
|---|---|---|---|
| EO-03 | New damper R70 (RES,33R,1%,0.063W,0402; new library row, JLC Basic C25105) between LD_K and D7's anode; D7 and its COM symbol moved 50 units down (UniqueID kept) | 893a21f (library e38ba9a) | netlist differs only by D7.2 → new net with R70.2, R70.1 on LD_K; other streams identical; no duplicate UniqueIDs |
| EO-06 | D1 pin 4 now on a local net: R71 (RES,100R,1%,0.063W,0402) to +2V50REF, C70 (CAP,Cer,1uF,10%,25V,X5R,0402; new library row, JLC Basic C52923) to COM; +2V50REF symbol moved up (UniqueID kept) | 9f82bf8 (library 587423c) | new net D1.4 + R71.2 + C70.2; +2V50REF swaps D1.4 for R71.1; COM gains C70.1; nothing else |
| EO-10 | RT1 description: "beside the laser can … thermally conductive epoxy" (library row and sheet) | 6f94c97 (library 54db0ed) | netlist unchanged |
| EO-09, EO-01 note | Note corrections (LD_TEMP 2.1 V at 50 °C, LD_K_MON 0.75–1.05 V, TP2 formula, R10/R53 29–34 mA); overload sentence states the 44–47 mA bound and the ramped check; D7/R70 note; keep-close list gains R70, R71, C70; Test access block moved under the LD_TEMP block | 994f757 | netlist unchanged; only note records changed |
| EO-05 | LD_MON note: same-temperature check, drift correction from LD_TEMP; names the R71/C70 feed; flattening about 2.7 V | be7bc15 | netlist unchanged |

New designators R70, R71 and C70 were chosen above the board's highest (R65, C49) to keep clear of other review windows adding parts the same day; the comparison stage checks uniqueness. To find free numbers I read only the designators of the other TCA sheets. The PCB is not updated: Update PCB after the review adds R70, R71 and C70 unplaced.

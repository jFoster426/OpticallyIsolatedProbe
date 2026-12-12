# E-O Converter - black box (TCA, review 2026-12-11_bfa5fe6, sheet as of be7bc15)

**Updated at Gate B (F-012, d10cb00):** the power port +2V50REF is renamed +3V00REF on this sheet. The PCB keeps the old net name until Update PCB, so the CSV's `net` column and the text below still say +2V50REF.

Worked out from this sheet's parts and datasheets only (see `1-internal.md` for the arithmetic: V-n refers to its "Values worked out again" table). Numbers assume +2V50REF = 3.0 V (the sheet's notes and the watch list name a REF3030; the net name says 2.50 V: EO-08), −5V0AMP = −5.00 V nominal, laser forward voltage 0.9–1.5 V and laser dynamic resistance 5 Ω (assumed; not in the datasheet). FS = ±10 mA of laser current = ±1.08 V at IN.

**Pins moved by fixes** (the CSV's `pins_here` was pre-filled from the input pack, before the fixes, and is corrected):
- +2V50REF: D1.4 left the net (EO-06); R71.1 joined it. Now R61.2 R63.2 R71.1 RT1.1.
- COM: C70.1 joined (EO-06). D7.1 is still on COM (EO-03 only moved D7's anode to the new R70 net).

## What the sheet does, seen from outside

- **IN → light.** Laser current I = I0 − 9.3 mA/V × V(IN): inverted, so more volts at IN give less light. The range is 8.9–9.95 mA/V for laser r_d 8–0 Ω. I0 = 21–27 mA at V(IN) = 0 (laser V_f 1.5–1.1 V, −5V0AMP −5.00 V) and moves 8.3 mA per volt of −5V0AMP. Light = slope × (I − Ith); the slope is ≥ 0.1 mW/mA, with no maximum in the datasheet. U5_OUT = 2 × V(IN) (test tap J9: U5_OUT/20 into 50 Ω). Full scale ±1.08 V at IN gives ±10 mA, the interface's threshold + 4 … + 24 mA around an idle of threshold + 14 mA. The idle is set at bring-up by the DC level at IN (REF, on other sheets) or by R10/R53.
- **Bandwidth.** IN → U5_OUT: 1.2 GHz small signal, 750 MHz at 2 Vpp, 500 MHz at 4 Vpp (LMH6703 p.5). Full-scale steps are slew-limited (≈ 0.8 ns 10–90 %). IN → light, small signal: 0.70–0.89 GHz with the typical laser, 0.61–0.72 GHz with the datasheet's slowest laser (which is specified at threshold, its slowest bias point).
- **Noise added.** 6.2 nV/√Hz referred to IN; in the light, 0.18 % FS rms over 470 MHz or 0.28 % over 1.1 GHz, almost all of it the laser's RIN (−145 dB/Hz max).
- **Peak laser current in any state.** 44 mA typ, 47 mA worst, reached whenever U5 sits at its negative limit: input overload, any DC level at IN, or −5V0AMP up before +5V0AMP. Whether that stays under 5 mW depends on the laser's slope (finding EO-01, open).
- **Monitors.** Four slow (207–541 Hz) analog outputs to the head MCU's ADC, all referred to +2V50REF: light (LD_MON), temperature (LD_TEMP), cathode voltage (LD_K_MON), bias rail (LD_BIAS_MON).
- **Total draw.** +5V0AMP 16.5 mA typ, 34 mA max. −5V0AMP 43 mA typ, 70 mA max (overload). +2V50REF 0.9 mA typ, 2.5 mA max.

## Nets

### NetK1_6 (IN), analog input from Switch (calibration relay K1)
| Quantity | Value | Source |
|---|---|---|
| Works with | signal ±1.08 V FS plus DC trim, total within ±1.6 V (U5 output must stay inside its ±3.2 V swing; input CM range ±1.9 V) | LMH6703 p.6; V-3, V-7 |
| Survives | powered: between the rails (−5 … +5 V); unpowered: about ±0.3 V, or current-limited by the source (U5's input ESD path; no rating given) | p.4 |
| Load presented | 10.0 kΩ 0.1 % (R38) ∥ ≈ 1.3 pF to COM (U5 +IN 0.8 pF + pads, assumed). Not terminated: the line must be source-terminated. Also the lower leg of the calibration injection divider named on the sheet (R45 on another sheet + R38). | p.6; sheet note |
| Current | V/10 kΩ (±0.11 mA at FS) into R38, plus U5's +IN bias current flowing out of the pin: 7 µA typ, 23 µA max | p.5 |
| Transfer | I_laser = I0 − 9.3 mA/V × V(IN); U5_OUT = 2 V(IN) + offset (≤ ±45 mV worst, drift 2.1 mV over 0–50 °C) | V-2, V-13 |
| Noise tolerated | noise at IN goes to the light at 9.3 mA/V: 46 nV/√Hz (1 mV rms over 470 MHz) costs 0.1 % FS rms | calc |
| Undriven | R38 holds IN at +70 mV typ, +230 mV max (U5 bias current), i.e. the laser −0.65 … −2.1 mA from idle while K1 changes over | V-14 |
| At power-up | U5 is on as soon as it has supplies; with only −5V0AMP up its output sits somewhere in −3.45 … −1.55 V regardless of IN | p.14 |

### LD_MON, analog output (monitor-photodiode light) to Connectors → MCU CMN.AN1
| Quantity | Value | Source |
|---|---|---|
| Gives | 3.16 kΩ × Im. At the idle (threshold + 14 mA): 0.22–2.21 V over the datasheet's Im spread; ≈ 1.6 V after the bring-up fit of R39. Linear to about 2.7 V; saturates near +2V50REF + ≈ 0.4 V (≈ 3.4 V; photodiode forward voltage assumed) | T13DA p.2; V-15 |
| Output impedance | 3.16 kΩ 0.1 % ∥ 100 nF (C36) ∥ photodiode 10–20 pF; for 0.1 % accuracy the load must be ≥ 3.2 MΩ effective (ADC average input current ≤ 0.1 µA) | calc |
| Bandwidth | 504 Hz | V-16 |
| Transfer | Im ≈ 5–50 µA per mA above threshold at 25 °C; tracks the fibre light only to ±1 dB typ, ±1.5 dB max over −40 … 85 °C | T13DA p.2 |
| At power-up | 0 V with the laser off; with the laser lit but +2V50REF absent, ≤ ≈ 0.4 V (photovoltaic) | assumed |
| MCU unpowered | sources at most the photocurrent (≤ 1.9 mA) into the MCU pin's clamp | calc |

### LD_TEMP, analog output (laser temperature) to Connectors → MCU CMN.AN2
| Quantity | Value | Source |
|---|---|---|
| Gives | +2V50REF × 10 k/(10 k + R_NTC): 0.806 / 1.500 / 2.118 V at 0 / 25 / 50 °C (3.0 V reference); ±4 mV (±0.15 K) from RT1 tolerance | NCP18 p.12, p.17; V-17 |
| Slope | 28.2 mV/K at 25 °C; 27.8 mV/K average 0–25 °C, 24.7 mV/K average 25–50 °C | p.17 table |
| Output impedance | 7.3 k / 5.0 k / 2.9 k (0 / 25 / 50 °C) ∥ 100 nF (C46) | calc |
| Bandwidth | 218 / 318 / 541 Hz | V-22 |
| Ratiometric | yes, to +2V50REF; an ADC with another reference reads its tolerance as temperature (0.1 % ≈ 0.05 K) | calc |
| MCU unpowered | sources ≤ 0.65 mA (50 °C) through RT1 into the pin clamp | calc |

### LD_K_MON, analog output (laser cathode voltage) to Connectors → MCU CMN.AN3
| Quantity | Value | Source |
|---|---|---|
| Gives | (+2V50REF + LD_K)/2: 0.75–1.05 V in operation (LD_K −1.5 … −0.9 V); 1.65 V when D7 clamps (−5V0AMP absent); −0.55 V when +2V50REF is absent and the laser is on | V-20 |
| Output impedance | 5.0 kΩ (R60 ∥ R61, 0.1 %) ∥ 100 nF (C47); 318 Hz | calc |
| Transfer | laser V_f = +2V50REF − 2 × LD_K_MON | calc |
| Negative state | ≤ 0.08 mA flows out of the MCU pin's clamp at −0.55 V (EO-11) | calc |

### LD_BIAS_MON, analog output (bias rail) to Connectors → MCU ADC1_SPR
| Quantity | Value | Source |
|---|---|---|
| Gives | 0.7685 × +2V50REF + 0.2315 × LD_BIAS = 1.206–1.241 V in operation (LD_BIAS −4.75 … −4.60 V; LD_BIAS = −5V0AMP + 0.29 … 0.36 V); −1.08 V when +2V50REF is absent and −5V0AMP present; 2.306 V when −5V0AMP is absent | V-21 |
| Sensitivity | 0.212 V per V of −5V0AMP (0.2315 × 0.917) | calc |
| Output impedance | 7.69 kΩ ∥ 100 nF (C48); 207 Hz | calc |
| Negative state | ≤ 0.13 mA flows out of the MCU pin's clamp at −1.08 V (EO-11) | calc |

### +2V50REF, reference input (photodiode bias and monitor reference)
| Quantity | Value | Source |
|---|---|---|
| Works with | 2.5–3.3 V. The photodiode needs reverse bias above LD_MON's range; every monitor scales with it; the notes and formulas assume 3.0 V | V-15–V-21 |
| Survives | to 15 V (photodiode reverse rating); other loads are resistive | T13DA p.2 |
| Draws | 0.47 mA min, 0.9 mA typ, 2.5 mA max: RT1/R52 0.08–0.21 mA; R61/R60 0.15–0.23 mA; R63/R62 0.17–0.18 mA; photodiode through R71 0.07–0.7 mA at the idle, up to 1.9 mA at overload | calc |
| Capacitance hung on it | none directly. C46/C47/C48 (100 nF each) sit behind ≥ 4.2 kΩ; C70 (1 µF) sits behind R71 (100 Ω) | schematic |
| Injects | the photocurrent's low-frequency part, which follows the signal's DC and slow content (±0.05–0.47 mA at FS); above 1.6 kHz it returns locally through C70 | calc (EO-06 fix) |
| Noise tolerated | its noise reaches only the monitors (filtered ≤ 541 Hz), not the light | calc |
| Absent while −5V0AMP is up | LD_K_MON and LD_BIAS_MON go negative (see their rows); the laser is unaffected | calc |

### +5V0AMP, power input
| Quantity | Value | Source |
|---|---|---|
| Works with | 4.0–6.0 V (U5 ±4 … ±6 V); abs max 6.75 V | LMH6703 p.4 |
| Draws | U5 11 mA typ, 15 mA max over temperature, plus its output current: 5.5 mA at idle into LD_K; up to 15.4 mA (U5 held at +2 V) + 1.8 mA feedback + 2 mA tap. Total 16.5 mA typ, 34 mA max | p.6; V-25 |
| Capacitance | C11 100 nF + C12 10 µF (≈ 8 µF at 5 V, X5R, assumed) | parts |
| Ripple tolerated | U5 PSRR 48 dB min at low frequency, ≈ 20 dB at 100 MHz: 10 mV of ripple at 100 MHz costs ≈ 0.1 % FS | p.6, Fig 18 |
| Sequencing | +5V0AMP up first (or together) is the benign order: with +5 V and no −5 V the laser is off and reverse-clamped at ≤ 0.83 V (D7 + R70) | calc |

### −5V0AMP, power input (also sets the laser bias)
| Quantity | Value | Source |
|---|---|---|
| Works with | U5: −4.0 … −6.0 V. Laser bias: 8.3 mA/V (0.089 % FS per mV). The bring-up trim absorbs any fixed value, but for R-07 the rail must stay within ±11 mV of its auto-zero value over 0–50 °C, load and battery. For the light peak, no more negative than about −5.25 V (assumed) | V-10; p.4 |
| Survives | −6.75 V (U5 abs max); more negative raises the laser's peak current (≈ 60 mA at −6.75 V) | p.4; calc |
| Draws | U5 11 / 15 mA + bias path 32.4 mA typ (36.4 mA at −5.25 V, V_f 0.9 V) + U5 sinking up to 18.2 mA at overload. Total 43 mA typ, 70 mA max | V-4, V-25 |
| Capacitance | C13 100 nF + C14 10 µF directly; C34 10 µF + C35 100 nF behind R41 (10 Ω) | parts |
| Ripple tolerated | passes to the light below ≈ 2.2 kHz (R41/C34 corner) at 8.3 mA/V: 1.1 mV rms in-band costs 0.1 % FS; attenuated 20 dB/decade above | V-24 |
| Sequencing | −5V0AMP up before +5V0AMP drives the laser at 35–44 mA until +5V0AMP arrives (EO-01) | p.14; calc |

### COM, return and reference
- Carries the laser's anode current: 21–47 mA DC, plus ±9.3 mA at signal frequencies, which returns between D1's case and U5's decoupling. D1's metal case and ST receptacle are COM, so the panel nut or end wall it touches is tied to COM.
- Return for all decoupling (C11–C14, C34, C35, C70) and for the monitor filters.

## Assumptions about the neighbours

- **IN (Switch, Front End):** IN is driven from a series-terminated line (this end is open, 10 kΩ). The source keeps IN within ±1.6 V including the DC trim, and inverts so that more volts at J1 +IN give less volts at IN (the sheet note says J1 pin 3 = +IN gives more light). The source stays within the rails, or limits current, while U5's rails are off.
- **ADC (ProbeControl via Connectors):** high-impedance inputs (average current ≤ 0.1 µA), full scale ≥ 2.7 V for LD_MON, clamp current tolerated: ≤ 1.9 mA on LD_MON, ≤ 0.65 mA on LD_TEMP, ≤ 0.13 mA flowing out on LD_BIAS_MON and LD_K_MON in the negative states. Its reference is +2V50REF, or a known ratio to it.
- **+2V50REF (Amp Bias):** 2.5–3.3 V, 3.0 V assumed. It sources up to 2.5 mA, with the photocurrent's slow part varying with the signal.
- **±5 V rails (Connectors, from ProbeControl):** ±4 … ±6 V for U5. −5V0AMP holds within ±11 mV between auto-zero and use (R-07). Prefer +5V0AMP no later than −5V0AMP.
- **Firmware:** temperature correction comes from LD_TEMP (REF table); LD_MON is a same-temperature check.

## Against the requirements

| Requirement | What this sheet achieves | Margin |
|---|---|---|
| EO-01 ≥ 700 MHz, U5 input to light | 0.70–0.89 GHz small signal with the typical laser; 0.61–0.72 GHz with the datasheet's slowest laser; ≈ 500 MHz at full-scale swing | 0 … +27 % typical; may miss with the slowest laser or at full scale (EO-07 open) |
| EO-02 ≤ 0.6 % FS rms | 0.18 % (470 MHz) … 0.28 % (1.1 GHz) with RIN at its maximum | ≥ 2× |
| EO-03 / R-08 / States | 100 mA and 2 V reverse: met in every state (≤ 47 mA; reverse ≤ 0.83 V). 5 mW: not guaranteed; peak current 44–47 mA in any state; holds only if slope × (I_peak − Ith) ≤ 5 mW | open (EO-01): per-unit bring-up check written on the sheet |
| R-02 full scale | ±1.08 V at IN → ±10 mA; U5 has ±1.05 V of DC room left (guaranteed swing) | thin once temperature correction is added (EO-02 open) |
| R-07 offset over 0–50 °C | rail sensitivity 0.089 % FS/mV; bias-resistor drift ≤ ±0.9 % FS; laser threshold drift by the LD_TEMP table | depends on the rail (±11 mV) and the table |
| R-10 runtime | +5V0AMP 16.5 mA typ; −5V0AMP 43 mA typ | for the board total |
| R-13 (TCA share 425 MHz) | see EO-01; this sheet is not the TCA's bottleneck at small signal if the typical laser holds | — |
| Interface "Fibre out" | idle threshold + 14 mA after bring-up trim; swing ±10 mA at ±1.08 V | met |

## Unknowns

- Laser slope maximum, threshold minimum and threshold/slope against temperature: not in the datasheet. They decide EO-01 and EO-02; measure the first unit at 0/25/50 °C.
- Laser dynamic resistance and the TOSA lead inductance: assumed 5–8 Ω and 2–5 nH; they set the node response.
- Laser forward-voltage minimum (0.9 V assumed); the photodiode's forward voltage at saturation (≈ 0.4 V assumed).
- +2V50REF's actual voltage (3.0 V from the notes, against the 2.50 V net name); −5V0AMP's tolerance; the ADC's full scale (an open question in the requirements).

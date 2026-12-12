# Connectors - black box (TCA, review 2026-12-11_bfa5fe6, sheet as of edd4ea5)

The sheet as it is after the review fixes:
- CN-01 (c448b8d): R64 330 Ω 1 %, R65 10 kΩ 1 %.
- CN-02/03 (edd4ea5): beads L2, L5, L7–L10 replaced by 1 kΩ R80–R85; 10 nF C80–C84 on the five ADC lines.

The input pack predates these fixes, so the `pins_here` cells of FIBER_RX, OFFSET, LD_MON, LD_TEMP, LD_K_MON, LD_BIAS_MON and COM were corrected by hand (see Nets).

Written from this sheet's parts and datasheets only. The head MCU on ProbeControl is not visible from here. Every MCU number below is marked assumed:
- 3.3 V logic and ADC full scale 0–3.3 V;
- ADC sampling capacitance C_s ≈ 10 pF, at ≤ 100 kS/s per channel;
- pin leakage ≤ 1 µA;
- injection limit ≈ ±5 mA per pin;
- GPIO output 25–50 Ω.

The harness port "I2C" has no net and no CSV row (finding CN-04).

## What the sheet does, seen from outside
- **Five ADC lines** (TCA node → bus):
  - Each passes through a 1 kΩ 1 % series resistor to the bus net, with 10 nF X7R from the bus net to COM.
  - Transfer: CMN.x = x through one pole at 1/(2π·(1 kΩ + R_source)·10 nF), 15.9 kHz with R_source = 0. Gain 1 at DC, non-inverting.
  - Pairs: OFFSET → CMN.AN0 (R81, C80); LD_MON → CMN.AN1 (R82, C81); LD_TEMP → CMN.AN2 (R83, C82); LD_K_MON → CMN.AN3 (R84, C83); LD_BIAS_MON → CMN.ADC1_SPR (R85, C84).
- **FIBER_RX** (Digital Receiver → MCU): through 1 kΩ (R80) to CMN.FIBER_RX, non-inverting, edge ≈ 22 ns into 10 pF.
- **COIL** (MCU → Switch): CMN.GPIO0 through bead L6 (≤ 0.22 Ω DC), non-inverting. No pull-down on this sheet.
- **I2C4 SDA/SCL** (bidirectional): through beads L3/L4 (≤ 0.22 Ω DC). No pull-ups on this sheet.
- **Power**: +5V0AMP, −5V0AMP, +3V3 and COM pass straight between header and socket, pin N to pin N. This sheet draws nothing from them, and no other part on it uses +3V3. The only load is COM, which gets C80–C84 (each behind 1 kΩ) and the J11 circuit.
- **J11, probe-compensation output** (not a sheet net):
  - CMN.GPIO1 → R64 330 Ω → COMP, with R65 10 kΩ to COM.
  - Square wave 3.18–3.20 V high, 0 V low, from 316–369 Ω.
  - Edge 7.7–8.9 ns (10–90 %) into 11 pF.
  - ≤ 10.1 mA into a short.
- **Total draw per rail from this sheet**: 0 on ±5V0AMP and +3V3. On GPIO1, ≤ 0.32 mA DC while COMP is high (3.2 V / 10 kΩ).

## Nets

### ADC monitor lines: OFFSET, LD_MON, LD_TEMP, LD_K_MON, LD_BIAS_MON
All five are built the same way; OFFSET also has the test point TP9 on the TCA side.

| Quantity | Arithmetic | Result | Source |
|---|---|---|---|
| Series resistance | 1 kΩ ± 1 % | 990–1 010 Ω | CRCW04021K00FKED row (C71623) |
| Shunt at the bus side | 10 nF ± 10 %, X7R 25 V; DC bias at ≤ 5 V costs up to about 20 % | 8–11 nF | GCM155R71E103KA37D row (C126526); bias loss assumed |
| Corner, R_source = 0 | 1/(2π · 1 kΩ · 10 nF) | 15.9 kHz (14.5–20 kHz) | calc |
| Corner with a source resistance | 1/(2π · (1 kΩ + R_source) · 10 nF) | e.g. 1.4 kHz at R_source = 10 kΩ | calc |
| Settling after a step | 5 τ = 5 · (1 kΩ + R_source) · 10 nF | ≥ 50 µs | calc |
| DC error from ADC sampling | f_s · C_s · ΔV · (1 kΩ + R_source) = 100 k · 10 p · 3.3 · 1 k | ≤ 3.3 mV with R_source = 0 (0.1 % of 3.3 V) | calc, MCU numbers assumed |
| DC error from ADC leakage | 1 µA · 1 kΩ | ≤ 1 mV | calc, assumed |
| Total DC error this sheet adds | 3.3 + 1 | ≤ 4.3 mV (0.13 % of 3.3 V) | calc |
| Single-sample charge kick at the ADC | C_s / C · ΔV = 10 p / 10 n · 3.3 V | 3.3 mV, recovers with τ = 10 µs | calc |
| Kick seen at the TCA node | 3.3 mV · R_source/(R_source + 1 kΩ) | ≈ 0 for an op-amp output; 3 mV at R_source = 10 kΩ | calc |
| Load on the TCA node | DC: ADC input only; AC: 1 kΩ + 10 nF to COM | ≥ 1 kΩ at every frequency, ≈ 1 kΩ above 16 kHz | calc |
| Capacitance hung directly on the TCA node | resistor and TP9 pads | ≈ 0 pF (the 10 nF sits behind 1 kΩ) | |
| Bus noise reaching the TCA node | single pole | ≈ 36 dB down at 1 MHz, > 60 dB at 100 MHz | calc |
| Current into an unpowered MCU pin | (V − 0.6 V)/1 kΩ | ≤ 4.4 mA at 5 V | calc |
| Survives (powered and unpowered MCU, ≤ 5 mA injection) | MCU on: −0.3 − 5 mA·1 kΩ to 3.6 + 5 mA·1 kΩ; MCU off: ±(0.6 + 5) | −5.3 … +5.6 V together (to +8.6 V with the MCU powered) | calc, injection limit assumed |
| Resistor dissipation at the survival limit | 5 V² / 1 kΩ | 25 mW of 63 mW | calc |

`works` is 0–3.3 V: the ADC's full scale, which is an open question in the requirements.

### FIBER_RX
- **Path:** 1 kΩ (R80) into the MCU input on CMN.FIBER_RX. The bus line also goes on through J3/J4 to the rest of the stack.
- **Edge:** 2.2 · 1 kΩ · 10 pF = 22 ns. With 30 pF on the far side it is 66 ns. That suits 1 Mbit/s (≤ 2.2 % of a bit) and reaches up to about 10 Mbit/s.
- **Logic** (assumed 3.3 V CMOS): VIL ≤ 0.99 V, VIH ≥ 2.31 V. No pull-up on this sheet.
- **Current into the MCU pin:**
  - With the MCU unpowered, a 5 V high sends (5 − 0.6)/1 kΩ = 4.4 mA.
  - With the MCU powered and a pin that is not 5 V tolerant, (5 − 3.6)/1 kΩ = 1.4 mA.
- **Open-drain case:** if the receiver output is open-drain with its pull-up on the MCU side, the low level rises by V · 1 kΩ/(R_pu + 1 kΩ), about 0.3 V for 10 kΩ to 3.3 V.
- **Crosstalk:** GPIO0 on J3 pin 2 couples through about 0.5 pF (assumed). A 5 ns edge gives about 0.3 V for a few ns into the 1 kΩ, below VIL/VIH.

### COIL
- **Path:** the MCU's GPIO0 through bead L6. The bead is ≤ 0.22 Ω at DC and 353–588 Ω at 100 MHz, rated 1 A (BLM15PX471 p.3).
- **Levels** (assumed 3.3 V push-pull): VOL ≤ 0.4 V and VOH ≥ 2.9 V at 8 mA.
- **At power-up and reset:** GPIO0 is high-Z (assumed), so COIL floats. This sheet has no pull-down, so **Switch must hold its relay driver off by itself**. The requirement that K1 unpowered selects the probe input depends on it.
- **When unpowered:** with the TCA off and GPIO0 high, GPIO0 sources into Switch's input. The current is set by Switch.

### I2C4_SCL, I2C4_SDA
- **Path:** beads L4/L3 between CMN.I2C4_x (the MCU) and I2C4_x (the TCA's DACs). Low-level shift 3 mA · 0.22 Ω = 0.7 mV.
- **Pull-ups:** none on this sheet, so the high level is whatever rail the pull-ups elsewhere use. The MCU pins must tolerate that rail, which is an open question in the requirements.
- **Survival:** nothing here limits current into the MCU pins, so the survival limits are the MCU's own (`?` in the CSV).
- **Unpowered:** with the MCU unpowered and the pull-ups powered, (V_pu − V_clamp)/R_pu flows into the MCU clamps.

### +5V0AMP, −5V0AMP, +3V3
| Net | Contacts per connector | Rating | Resistance | Load |
|---|---|---|---|---|
| +5V0AMP | 3 (pins 1, 3, 5) | 3 × 1.0 A | ≤ 6.7 mΩ (3 × 20 mΩ in parallel) | the TCA's ~112 mA (R-10) plus pass-through |
| −5V0AMP | 3 (pins 2, 4, 6) | 3 × 1.0 A | ≤ 6.7 mΩ | ~79 mA plus pass-through |
| +3V3 | 1 (pin 10) | 1.0 A | 20 mΩ | 0 on TCA, pass-through only |

No capacitance on this sheet. Ripple: nothing here uses these rails, so this sheet sets no limit.

### COM
- **Contacts:** pins 7, 8, 16 on J2/J5 and 7, 10, 16 on J3/J4, each 1.0 A, 20 mΩ.
- **Parts on this sheet:** C80–C84 (5 × 10 nF, each behind 1 kΩ to a TCA monitor node), R65 (COMP pull-down) and J11 pin 2.
- **Return currents:**
  - ≤ 0.32 mA DC through R65 while COMP is high;
  - ≤ 10.1 mA if J11 is shorted;
  - the charge of C80–C84 (ΔV · 10 nF per step).
- **Assumed:** COM = REF = the MCU's ground across the bus.

### J11 and CMN.GPIO1 (bus side; not in ports.csv)
| Quantity | Arithmetic | Result |
|---|---|---|
| COMP high, open | 3.3 · 10 000/(10 000 + 330); limits 3.3 · 9 900/10 283 and 3.3 · 10 100/10 427 | 3.195 V (3.18–3.20 V) |
| COMP high, one probe input (1 MΩ to REF, R-03) | 3.3 · 9 901/10 231 | 3.19 V (64 % of the R-02 full scale) |
| Source resistance | (326.7–383.3 Ω) ∥ (9.9–10.1 kΩ) | 316–369 Ω |
| Edge, 10–90 %, into 11 pF | 2.2 · 316…369 Ω · 11 pF | 7.7–8.9 ns, plus GPIO1's own edge |
| Short across J11 | 3.3 V/(326.7 + 0…50 Ω) | 8.8–10.1 mA |
| R64 in a short, GPIO1 held high | 3.3²/326.7 | 33 mW of 63 mW |
| Load on GPIO1 when COMP is high | 3.2 V/10 kΩ | 0.32 mA |
| COMP while GPIO1 is high-Z | 10 kΩ · 1 µA | ≤ 10 mV |

## Bus side, as ProbeControl sees the TCA (for the board-to-board comparison)
| Bus net | What the TCA hangs on it |
|---|---|
| CMN.AN0–AN3, CMN.ADC1_SPR | 10 nF X7R to COM, plus 1 kΩ to the TCA monitor node |
| CMN.FIBER_RX | driven through 1 kΩ from the Digital Receiver |
| CMN.GPIO0 | bead L6 to COIL (Switch) |
| CMN.GPIO1 | 330 Ω to COMP, then 10 kΩ to COM and J11 pin 1 |
| CMN.I2C4_SDA/SCL | beads L3/L4 to the TCA's I2C (pull-ups elsewhere on TCA) |
| CMN.FIBER_TX, CMN.AMP_EN, CMN.SPI1_*, CMN.USB_DP/DM, CMN.VBAT, +3V3 | pass-through, nothing on TCA |

## Assumptions about the neighbours
- **Front End (OFFSET), E-O Converter (LD_MON, LD_TEMP, LD_K_MON, LD_BIAS_MON):**
  - Each source tolerates the new load: none at DC, ≈ 1 kΩ to COM above ≈ 16 kHz.
  - Its resistance R_source adds to the 1 kΩ in the corner and in the sampling error.
  - Its level stays within the ADC's full scale.
  - The sheet note "TP9 is OFFSET = 2.0 V + U6 out / 3" is taken as Front End's transfer: assumed (note).
- **Digital Receiver (FIBER_RX):** push-pull output at 3.3 V logic, or 5 V if the MCU pin is 5 V tolerant, at ≤ 1 Mbit/s.
- **Switch (COIL):**
  - holds its relay driver off while COIL floats (MCU in reset);
  - draws no more than the MCU pin's rating.
- **Amp Bias, Calibration (I2C4):** provide the pull-ups; the rail they pull to must suit the MCU pins.
- **Consuming sheets (power):** decouple ±5V0AMP themselves; this sheet adds no capacitance to the rails.
- **ProbeControl (bus):** header/socket pin N mates pin N. No other board drives CMN.AN0–AN3 or CMN.ADC1_SPR, which now carry 10 nF.

## Against the requirements
| Requirement | What this sheet achieves | Margin |
|---|---|---|
| Interfaces: monitors to AN0–AN3, ADC1_SPR | OFFSET → AN0, LD_MON → AN1, LD_TEMP → AN2, LD_K_MON → AN3, LD_BIAS_MON → ADC1_SPR, each through 1 kΩ / 10 nF | matches |
| R-07 offset after auto-zero ±1 % FS | ≤ 4.3 mV DC error on the OFFSET reading (0.13 % of 3.3 V), with aliasing filtered from 16 kHz up | ≈ 7× |
| Interfaces: FIBER_RX ≤ 1 Mbit/s | 22 ns edges through R80 | ≈ 45× in edge time |
| Interfaces: GPIO0 relay coil | passes GPIO0 to COIL | no pull-down here: Switch must hold the default (States) |
| Interfaces: J11 1 kHz compensation output | 3.19 V square, 316–369 Ω, 8–9 ns edges, ≤ 10.1 mA into a short | within R-02 (64 % FS) |
| R-10 rail currents through the bus | 3 contacts per rail, 1.0 A each; TCA ≈ 112 / 79 mA | ≈ 27× per rail before pass-through |
| R-11 0–50 °C | parts rated −40/−55 to +105/+125 °C | ✓ |
| R-16 JLC | LCSC numbers on R65, R80–R85, C80–C84 | R64 (330 Ω row), the beads L3, L4, L6, and J11 still have none (CN-05) |
| Watch list: back-feeding into an unpowered MCU | ADC lines and FIBER_RX limited to ≤ 4.4 mA per pin; I2C and COIL not limited here | comparison checks the I2C pull-up rail and the MCU limits |

## Unknowns
- **ADC full scale** (`works_max` 3.3 V assumed): an open question in the requirements.
- **MCU injection limit, sampling capacitance and rate, GPIO drive:** all assumed. The survival range −5.3 … +5.6 V and the DC error ≤ 4.3 mV rest on them.
- **I2C works_max and survives (`?`):** set by the MCU pins and the pull-up rail, neither visible here.
- **Bead impedance below 100 MHz:** the datasheet gives only the 100 MHz value (BLM15PX471 p.3). This affects L3, L4 and L6.

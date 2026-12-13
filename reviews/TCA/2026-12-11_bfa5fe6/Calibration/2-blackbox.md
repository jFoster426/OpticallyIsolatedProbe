# Calibration - black box (TCA, review 2026-12-11_bfa5fe6, sheet as of 836b184)

**Updated at Gate B (F-080, 8bd2100):** The calibration amp (U9) is now the OPA2994IDR (SOIC-8), TI's replacement for the out-of-stock LM7332, with the same pin-out. The LM7332 figures used below (SNOSAV4C) are equal to the OPA2994's (SBOSAF2D) or more conservative: offset 2.3 mV max (4 mV used), bias current 1.5 µA max (2 µA used), 1.35 / 1.93 mA per amplifier, 24 MHz, gain ≥ 75 dB, unlimited capacitive load, continuous output short. Nothing in this black box changes.

**Updated at Gate B (F-012, d10cb00):** the power port +2V50REF is renamed +3V00REF on this sheet. The PCB keeps the old net name until Update PCB, so the CSV's `net` column and the text below still say +2V50REF.

Written from this sheet's parts, its datasheets (LM7332 SNOSAV4C; MCP4726 DS22272C; Hirose U.FL; Stackpole RNCF), the requirements and the sheet's own notes. Other sheets were not read. The CSV beside this file has one row per net in `ports.csv`.

**Pins changed by the fixes** (the CSV's `pins_here` is corrected for them):
- `+2V50REF` gains R90.2 (now R24.1, R90.2).
- `+5V0AMP` loses U10.6 (U10's pin 6 is now VREF).
- No other interface net changed. C50, C51 and R90's other end are internal.

## What the sheet does, seen from outside

A DC calibration source. Over I2C (address 0x61), a 12-bit code sets

  CAL (at R45, open) = V_REF × (0.33333 − 0.66536 × code/4096)

- With V_REF = 3.000 V: +1.000 V at code 0, +0.002 V at code 2048 (zero at code 2052), −0.996 V at code 4095. Each code step is 0.49 mV.
- A higher code gives a lower CAL.
- CAL depends only on V_REF (on net `+2V50REF`), not on `+5V0AMP`.
- CAL leaves through 100 Ω (R45), so into a load RL it is × RL/(RL + 100 Ω). With the 10 kΩ bleed this sheet's note names (R38, beyond the calibration relay K1), that is × 0.990.
- It is a DC source: one pole at 468 kHz (R27 × C51), settling about 10 µs after an I2C write.

**Total draw:** +5V0AMP 3.2–3.5 mA typical (≤ 5.5 mA max), −5V0AMP 3.3–3.7 mA typical (≤ 5.5 mA max), `+2V50REF` 0.30 mA. All flow all the time; the circuit has no shutdown.

**Accuracy:** the static error of the sheet is large. Untrimmed it is 64–101 mV worst case, 3.3–4.2 mV typical, mostly the DAC's offset and gain error (DS22272C p.4). CAL is only "known" to CAL-01's ±3 mV after a per-board measurement of CAL at TP8, with K1 switched to CAL, at each code used. After that, drift over 0–50 °C is:
- 1.3–1.7 mV typical (RSS), 4.9–6.3 mV worst case;
- plus |CAL|/V_REF × ΔV_REF;
- arithmetic in `1-internal.md` (P4 and "Sheet after the fixes").

## Nets

### CAL (port, output; to Switch)
- **Level:**
  - Nominal +1.000 V to −0.996 V over codes 0–4095, at V_REF = 3.000 V; it scales with V_REF.
  - Worst case at any code with both rails up, all errors adverse: −1.09 V to +1.03 V. This sums the DAC gain error (±2 %), DAC offset (≤ 22.5 mV) and INL (±14.5 LSB) (p.4); U9's Vos (±4 mV × 2.67) and Ib (±2 µA × 6.73 kΩ) (LM7332 p.6); and the 0.1 % resistor ratios.
- **Source impedance:**
  - At DC: 100 Ω (R45) plus U9B's closed-loop output impedance, 0.8–2.5 Ω. That is 6.5 kΩ open-loop (LM7332 Fig. 5-31) over a loop gain of 2 600–8 250.
  - Up to 300 MHz: about 100–160 Ω, R45 plus the LM7332's open-loop output impedance above its loop bandwidth (60–300 Ω, Fig. 5-31).
- **Load:**
  - Any fixed load works, because the per-board measurement takes it into account. It must not change between measurement and use.
  - Keeping the load loss itself ≤ 0.3 % needs RL ≥ 33 kΩ. The 10 kΩ bleed gives −1.0 %, which the measurement captures.
- **Short to COM:** ≤ 10 mA (1 V / 100 Ω). R45 is there for that: the LM7332 allows indefinite shorts only at VS ≤ 6 V (p.4), and this sheet runs at 10 V.
- **Survives:** an external source on CAL feeds U9B's output clamps through R45. Keep that current ≤ 10 mA, which means within about ±6.5 V when powered and about ±1.5 V when unpowered (LM7332 p.4, p.17).
- **At power-up:**
  - A factory-fresh U10 uses VDD as its reference at code 0x000 (DS22272C p.42–43), so CAL = +1.0 V until firmware configures it.
  - After the one-time configuration (VREF1:VREF0 = 11, G = 0, PD = 00, code 0x800 stored in EEPROM), CAL starts at +0.002 V.
  - While a rail is missing or floating, CAL can sit anywhere between the rails (−5 to +5 V). This sheet relies on the calibration relay (K1) at rest to keep CAL away from the laser path (States requirement).
- **Noise:** about 50 µV rms from U9 and the resistors (op-amp voltage noise at noise gain about 1 up to about 11 MHz), plus (CAL/V_REF) × the reference's noise, plus the DAC's own noise (not specified in DS22272C).
- **Injection:** for generator injection at J10, R45 is lifted and R59 fitted as 49.9 Ω (sheet note). The CAL net then carries the generator's signal, ±1 V full scale, into K1. Nothing on this sheet loads it except R59.

### I2C4_SDA, I2C4_SCL (net labels; to Amp Bias, Connectors)
- 10 kΩ ±5 % pull-ups to `+5V0AMP` on this sheet (R26 on SDA, R28 on SCL). Each draws 0.5 mA while its line is low.
- The calibration DAC (U10, MCP4726A1T-E/CH):
  - address 0x61 (A1 ordering option, DS22272C p.46);
  - VIH ≥ 0.7 × VDD (3.5 V at 5.0 V, 3.85 V at 5.5 V); VIL ≤ 0.3 × VDD;
  - SDA open-drain, VOL ≤ 0.4 V at 3 mA; leakage ±1 µA; pin capacitance 3 pF (p.6);
  - pins −0.3 V to VDD + 0.3 V, ≤ 2 mA input current (p.3).
- U10 answers General Call Reset and Wake-up (p.37, p.41). A General Call Reset sent for another device reloads U10's EEPROM settings.
- Rise time with these pull-ups alone: t_r = 0.8473 × 10 kΩ × C_bus. 100 kHz (≤ 1000 ns) allows C_bus ≤ 118 pF; 400 kHz (≤ 300 ns) allows ≤ 35 pF.
- Back-feeding (watch list):
  - `+5V0AMP` up, MCU unpowered: up to (5.0 − 0.6)/10 k ≈ 0.44 mA per line into the MCU's pins.
  - `+5V0AMP` at 0 V: R26/R28 hold both lines low, so the bus cannot work. A line driven high elsewhere feeds `+5V0AMP` through 10 kΩ and through U10's clamp (≤ 2 mA allowed).

### +2V50REF (power port; from Amp Bias)
- **Works with:** 0.04 V to (+5V0AMP − 0.04 V), U10's buffered-VREF range (p.5, p.36). CAL is sized for 3.000 V, the value in this sheet's notes; the net's name says 2.50 V (CA-08).
- **Draws:** 0.30 mA = 3.000 V / 10.0 kΩ (R24 into U9A's virtual ground), constant over code. U10's VREF input (buffered CMOS, behind R90 10 kΩ) adds an unspecified, presumably nA-level, current. Input impedance: 10 kΩ to a virtual ground.
- **Capacitance hung on it:** 0. No capacitor on this sheet touches it (watch list ✓).
- **Sensitivity:** ∂CAL/∂V_REF = CAL/V_REF: 0.333 V/V at ±FS, 0 at CAL = 0.
  - 1 mV at CAL full scale = 3 mV on V_REF, from DC to about 470 kHz.
  - For CAL-01 after the per-board measurement, the typical budget leaves about ±7.5 mV (±0.25 %) for V_REF drift over 0–50 °C.
- **Survives:** with `+5V0AMP` up, ≤ +5V0AMP + 0.7 V. That limit holds if U10's 40 µA VREF limit (p.3) covers its clamp; through 10 kΩ that is 0.4 V of overdrive. Otherwise the ±20 mA clamp rating applies.
- **When this sheet is unpowered** (±5V0AMP at 0 V) and V_REF = 3.0 V: 0.25 mA through R24 into U9A's clamp plus 0.27 mA through R90 into U10's VREF clamp, both into `+5V0AMP`.
- **Assumes:** a low-impedance source; ≤ 1 Ω keeps the 0.30 mA load's error ≤ 0.3 mV.

### +5V0AMP (power port)
- **Works with:** 4.5–5.5 V; strictly U10 needs ≥ 2.7 V and ≥ V_REF + 0.04 V. Survives ≤ 6.5 V (U10 VDD, p.3).
- **Draws:**
  - U9: 2.7 mA typ, 4.46 mA max over temperature (LM7332 p.6).
  - U10: 0.21 / 0.40 mA (DS22272C p.4).
  - U10 sourcing into R29: ≤ 3.0/5.11 k = 0.59 mA.
  - U9B sourcing: ≤ 0.30 mA through R27, plus ≤ 0.1 mA into R45.
  - Total 3.2–3.5 mA typical, ≤ 5.5 mA max, plus ≤ 1 mA in the I2C pull-ups while lines are low.
- **Capacitance:** 10.2 µF nominal (C16 10 µF X5R 50 V, about 8 µF at 5 V; C10 and C30 100 nF X7R).
- **Ripple tolerance:** CAL no longer depends on this rail. It reaches CAL only through U9's PSRR (≥ 78 dB) and U10's (not specified).
- **Power-up:** U10 loads its EEPROM if VDD ramps ≥ 1 V/s (p.4).

### −5V0AMP (power port)
- **Works with:** −5.5 V to −3.4 V. U9A must make −3.0 V with about 0.4 V of headroom (LM7332 swing ≤ 0.35 V at 2 kΩ, p.6).
- **Draws:** U9 quiescent 2.7 / 4.46 mA, U9A's 0.59 mA sink, and U9B's ≤ 0.3 mA sink at high codes. Total 3.3–3.7 mA typical, ≤ 5.5 mA max.
- **Capacitance:** 10.1 µF nominal (C33 10 µF X5R, C32 100 nF).
- **Ripple:** reaches CAL only through U9's PSRR ≥ 78 dB.

### COM (power port)
- The return for everything above. J10's shield goes here, and R59 when fitted.
- Any ground offset between this sheet and the laser driver's input (U5) adds directly to CAL as seen there.

## Assumptions about the neighbours

- **Switch (CAL):**
  - The calibration relay (K1) at rest keeps CAL off the laser path. In CAL position, CAL drives U5's input in parallel with the 10 kΩ bleed R38 (this sheet's note).
  - That load is fixed, and the per-board measurement at TP8 is taken with K1 switched to CAL.
  - The laser path tolerates −1.0 V to +1.0 V steady (±FS by definition) and, while a rail is missing, any level between the rails, unless K1 is guaranteed at rest then.
- **Reference (`+2V50REF`):** 3.000 V, low impedance, drift ≤ about ±0.25 % over 0–50 °C. It does not rise above `+5V0AMP` + 0.3 V for long, or the 0.27 mA through R90 is acceptable.
- **I2C master (head MCU, via Connectors):**
  - open-drain, and tolerates 5 V on SDA/SCL;
  - no other device at 0x61;
  - firmware writes U10's configuration (VREF1:VREF0 = 11, G = 0, PD = 00, code 0x800) to EEPROM once per board and reads it back before each calibration;
  - firmware stores the per-board CAL table.
- **Supplies:** ±5V0AMP within ±10 %. Every number on this sheet holds at 4.5–5.5 V.

## Against the requirements

| Requirement | What this sheet achieves | Margin |
|---|---|---|
| Calibration job: CAL = 0.332 × (3.0 V − DAC), ±1 V FS | CAL = 3.0 V × (0.3333 − 0.6654 × code/4096), +1.000 / −0.996 V; × 0.990 at U5's input. The job text was amended to this (3c535ad) | ±1 V reached (symmetric to 0.4 %) |
| CAL-01: CAL known to ±0.3 % FS (±3 mV), 0–50 °C | Not by design (64–101 mV worst, 3.3–4.2 mV typ untrimmed). After a per-board measurement: 1.3–1.7 mV typ drift, 4.9–6.3 mV worst, + V_REF drift | CAL-01 now has that measurement as its condition (3c535ad): met typically if V_REF drifts ≤ ±0.25 %; not met worst case by spec |
| Interfaces: calibration DAC at I2C 0x61 | MCP4726A1T-E/CH = 0x61 | ✓ |
| R-08 / States: laser safe in every state | CAL −1.09…+1.03 V steady at any code; between the rails while a rail is missing; relies on K1 at rest | depends on Switch and E-O |
| R-10: battery runtime | 3.2–3.5 mA on +5V0AMP, 3.3–3.7 mA on −5V0AMP (was 5.9–7.9 and 8.7–10.7 before the fixes) | about 3 % and 5 % of the TCA's estimated rail currents |
| R-16: JLC can build | U10 LCSC C623442 (64–128 in stock); RNCF 0.1 % rows have no LCSC numbers, and the 10k row's C190095 is a Yageo part (CA-10) | open, BOM check |
| R-13 / R-14: bandwidth, noise | Not in the signal path in normal use. CAL's source impedance is 100–160 Ω and its noise about 50 µV rms, behind K1's open contact | for Switch |

## Unknowns

- **The DAC's output noise and its VREF input current in buffered mode:** neither is specified in DS22272C. Both are assumed small; the input current flows through 10 kΩ, so 10 nA gives 0.1 mV.
- **Which of U10's VREF limits applies to its clamp:** 40 µA sunk or the ±20 mA clamp rating. This decides the `+2V50REF` overdrive limit above.
- **The LM7332's DC open-loop output impedance under a few-hundred-µA load:** only a small-signal curve (Fig. 5-31) is given. The output-impedance errors are estimates, and after the fixes they are ≤ 0.1 %.
- **Load capacitance on CAL beyond this sheet:** trace, K1 contact and U5. CAL is a DC source and the LM7332 drives any capacitance (p.14), so it matters only for settling.

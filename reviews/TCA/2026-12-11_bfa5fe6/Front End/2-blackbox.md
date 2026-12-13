# Front End - black box (TCA, review 2026-12-11_bfa5fe6, sheet as of cef57e4)

**Updated at Gate B (F-081, 6f466cf):** the divider resistors R12 and R47 (909 kΩ) and R48 (101 kΩ) are now 0805 Yageo RT parts: same value, 0.1 % and ±25 ppm/°C, rated 150 V. Nothing at the sheet's interfaces changes. 0805 adds about 0.05–0.1 pF across each top resistor, which moves the trimmer setting by up to about 0.9 pF, still inside its range.

**Updated at Gate B (F-012, d10cb00):** the power port +2V50REF is renamed +3V00REF on this sheet. The PCB keeps the old net name until Update PCB, so the CSV's `net` column and the text below still say +2V50REF.

**Updated at Gate B (F-044 / FE-F11, 88b5d1d):** C85 and C86 (10 µF X7R 0603, one per rail, about 4–5 µF at 5 V) and C87 (10 nF from +5V0AMP to −5V0AMP) are now on this sheet, so its rails have bulk. The rail rows of the CSV are updated; the 'no bulk' text below is superseded.

The sheet as it is after the two review fixes:
- 0ff011e: R48 101 kΩ, plus the 2 kΩ DC trimmer R66 in series with R13;
- cef57e4: C38, C40 0.9 pF 100 V 0201.

Every number comes from this sheet's parts and datasheets; the `required` column of the CSV was filled afterwards. Calculations are in the session's `fe_calc.py` / `fe_fix.py` and in `1-internal.md`.

## What the sheet does, seen from outside

**Transfer.**
- **Dividers:** +IN (J1.3) and −IN (J1.1) are each divided against COM (J1.2):
  - +IN: k+ = R48/(R47+R48) = 101k/1010k = 0.1000;
  - −IN: k− = (R13 + R66)/(R12 + R13 + R66), trimmed with R66 to equal k+ at DC.
- **Followers:** U11 (−IN leg) and U12 (+IN leg) pass them at gain 0.9999 (OPA817, AOL ≥ 72 dB).
- **Difference amp:**

  U6_OUT = (R15/R34)·(U11 − U12) + [R50/(R50+R51)]·(1 + R15/R34)·REF = 2.004·(U11 − U12) + 1.000·REF

  so **U6_OUT = REF − 0.2004 × (V(+IN) − V(−IN)) + Vos**. With the OPA695's finite ZOL the typical gain is −0.2000.
- **Sign:** more volts at +IN give a lower U6_OUT.
- **At the line end:** OUT is U6_OUT through 49.9 Ω (R16), so a high-impedance load at the end of a 50 Ω line sees U6_OUT × RL/(RL + 49.9).

**Probe input J1 (not a sheet port, but the board's input; for the system view).**
- Each input to COM: 1.010 MΩ (−IN 1.009–1.011 MΩ with the trim) ∥ ≈ 0.83 pF + pin, i.e. ≈ 1.1–1.2 pF.
- Full scale ±5 V differential.
- Common mode per pin +20.0 / −34.0 V guaranteed over 0–50 °C at ±5.0 V rails (+27 / −39 V typical): the OPA817 input range (+2.0 / −3.4 V, OPA817 p.6) × 10.0.
- Survives ±50 V on either input, powered or not. The clamps (D4, D5) to the ±5 V rails carry ≤ 55 µA DC, and the top capacitors see ≤ 49.5 V on a 100 V rating.
- Beyond about ±34 V on one input, U6's inverting input carries 10–13 mA, against an absolute maximum of 10 mA (FE-F07, open).

**Bandwidth.** −3 dB from J1 to OUT, into a high-impedance line end:

| Drive | −3 dB |
|---|---|
| +IN driven | ≈ 680 MHz |
| −IN driven | 380–446 MHz |
| symmetric | 470–514 MHz |

The −IN path is lower because R50∥R51 (166 Ω) and U6's 2 pF input plus layout form a 383–479 MHz pole (FE-F05, open). Full-scale signals (2 Vpp at U6) are slew-limited near 540 MHz.

**Noise.**
- This sheet's own: 0.68–0.77 mV rms at OUT over a 700–900 MHz bandwidth, 0.07–0.08 % of the 1 V full scale at OUT.
- REF noise adds 1:1.
- Rail noise adds through the OPA695's poor HF PSRR (see the rails).

**Common-mode rejection (J1-referred).**
- DC: ≥ 60–70 dB at the trim temperature, about 50 dB worst at 0 or 50 °C with independent ±25 ppm/°C resistors.
- 10 MHz ≈ 24 dB, 100 MHz ≈ 8–14 dB, 300 MHz ≈ 0–5 dB. These are limited by the OPA695's own CMRR (OPA695 p.16, Fig. 5-19) and the −IN/+IN path mismatch (FE-F04, open).

**Draw per rail.** +5V0AMP and −5V0AMP each: 61 mA typical, ≤ 75 mA in normal use, ≤ 95 mA with an input in overload.

## Nets

### REF (input, from Amp Bias)

- **Load:** REF feeds R51 (499 Ω) to U6's + input, which also gets U11_OUT through R50 (249 Ω), plus C18 100 nF to COM.
- **Current:** REF sees 748 Ω to U11_OUT, so it supplies I = (REF − U11_OUT)/748 Ω, with U11_OUT = V(−IN)/10.0.
  - −IN at COM and REF = 2 V: 2.7 mA.
  - Across the guaranteed input range (U11_OUT +2.0 … −3.4 V) with REF within ±2.55 V: −6.1 … +7.9 mA.
  - In overload (U11_OUT +3.85 / −3.9 V): up to ±8.6 mA.
  - The current moves with −IN at −0.13 mA per volt.
- **Range that works:** U6_OUT = REF ± 1.0 V at full scale must stay within U6's guaranteed swing of ±3.55 V (100 Ω, over temperature; OPA695 p.6), so −2.55 V ≤ REF ≤ +2.55 V. A higher REF clips the negative-differential side: at REF = 3.0 V the output can rise only 0.55 V, i.e. full scale on the negative side only down to −2.75 V at J1.
- **Survives:** U6's + input (V+ = (249·REF + 499·U11)/748) must stay within ±VS (OPA695 p.4). With U11 at the opposite extreme that gives REF within about ±7.3 V. C18 is rated 25 V.
- **Transfer:** REF → U6_OUT = 249/748 × 3.004 = +1.000. 1 V of REF is 4.99 V at J1.
- **Source impedance needed:**
  - A source impedance Zs adds to R51. That shifts the + input ratio and costs common-mode rejection of Zs/1494 (FE-06) and gain of Zs/1497. The DC trim nulls a constant Zs; a Zs that varies with frequency is not trimmed.
  - So keep |Zs| ≤ 0.5 Ω from DC to about 1 MHz, which costs ≤ 0.03 %, about 70 dB. Above that, C18 (1.6 Ω at 1 MHz, falling) takes over.
  - The driver must be stable with 100 nF directly on its output.
- **Noise:** REF noise and drift reach OUT 1:1. To stay inside FE-04 (≤ 3 mV rms at OUT) with this sheet's own 0.77 mV, REF may carry ≤ 2.9 mV rms from DC to 700 MHz.
- **Unpowered:** with this sheet unpowered and REF driven to V, about (V − 0.6)/499 Ω flows into U6 pin 3's ESD diode and back-feeds +5V0AMP. That is ≤ 10 mA for V ≤ 5.6 V.
- **Zero range:** U6's static offset at OUT is up to ±67 mV over temperature (FE-F18), so REF must reach its nominal ± 70 mV.

### OFFSET (output, to Connectors: CMN.AN0, the head MCU's ADC)

- **Transfer:** OFFSET = (U6_OUT·R17 + V(+2V50REF)·(R18+R19))/(R17+R18+R19) = U6_OUT/3 + 2/3·V(+2V50REF), i.e. U6_OUT/3 + 2.000 V at 3.000 V. Ratio ±0.13 % (0.1 % parts).
- **Range:** U6_OUT ±3.55 V (linear) gives 0.82–3.18 V. With U6 saturated (±4.05 V at most, OPA695 p.6) it gives 0.65–3.35 V. At zero input OFFSET = 2.000 V + REF/3.
- **Source:** 667 Ω (1 k ∥ 2 k) ∥ 100 nF (C20); pole at 2.39 kHz (τ 66.7 µs); 12-bit settling ≈ 8.3 τ = 0.55 ms. L1 and 2 kΩ keep the branch off U6's output at HF.
- **Load:** needs ≥ 1 MΩ and ≤ 1 µA leakage for ≤ 0.67 mV error. C20 supplies the ADC's sampling charge.
- **Power-up:** follows U6_OUT and +2V50REF with τ 66.7 µs. While U6 is disabled (+5V0AMP < 3.5 V) OFFSET = 2/3 × V(+2V50REF).
- **Unpowered sides:**
  - This sheet powered, MCU unpowered: up to about 4 mA flows into the MCU pin's clamp, (3.0 − 0.5)/1k + (U6_OUT − 0.5)/2k, back-feeding the MCU supply.
  - This sheet unpowered: the pin sees about 0 V through 667 Ω.

### NetK1_7 = OUT (output, to Switch: relay K1, then E-O)

- **Value:** OUT = REF − 0.2004 × (+IN − −IN), plus up to ±70 mV of U6 offset before the zero is set.
- **Linear range:** ±3.55 V. Saturation at ±3.85 V (no load, over temperature) to ±4.05 V (typical).
- **Output impedance:** 49.9 Ω (R16, 0.1 %) in series with U6's closed-loop impedance (0.02 Ω at 100 kHz, rising at HF). This is source termination only.
  - Into a high-impedance line end the gain is RL/(RL + 49.9): −0.50 % with the 10 kΩ bleed that the sheet's note names on E-O (if it returns to COM).
  - A 50 Ω far-end termination would halve the gain.
- **Drive:** U6 drives ±70 mA min (OPA695 p.6). A short at OUT puts 78 mA through R16, i.e. 0.3 W in a 0.1 W part. That is not a required state.
- **Gain error, uncalibrated:** −1.8 % to +0.8 %:
  - +0.20 % nominal;
  - 0 to −1.35 % from the OPA695's ZOL (45 kΩ min, 41 kΩ over temperature, OPA695 p.5);
  - ±0.62 % from resistor tolerance and an assumed ±25 ppm/°C TCR;
  - −0.03 % from the followers.
  - Typical +0.01 %.
- **Bandwidth and noise:** as above.
- **Power-up:**
  - U6 is disabled (output high-Z, 2.5 pF) until +5V0AMP passes about 3.5 V (OPA695 p.6, DIS tied to +5V0AMP).
  - With one rail missing, U6 runs single-supply, so OUT can sit anywhere between COM and the live rail.
  - Once up: OUT = REF ± 70 mV.
  - With an input overloaded: ±3.85 to ±4.05 V.
- **Unpowered:** with this sheet unpowered and the line driven from the far end, current flows into U6's output ESD diodes through 49.9 Ω. Keep |V| ≤ about 1.1 V for ≤ 10 mA.

### +2V50REF (input; the requirements give it as the 3.0 V board reference)

- **Load:** R17 (1 kΩ) to the OFFSET node, then 2 kΩ to U6_OUT. The reference supplies I = (V − U6_OUT)/3 kΩ:
  - 1.0 mA at U6_OUT = 0;
  - up to 2.35 mA at U6_OUT = −4.05 V;
  - −0.35 mA at U6_OUT = +4.05 V. **The reference must sink up to 0.35 mA** whenever U6_OUT > V.
- **Capacitance:** none directly on the net; C20 (100 nF) sits behind 1 kΩ, so the reference sees an RC, not a low-ESR capacitor (watch list: 0 µF from this sheet).
- **Noise:** reaches OFFSET × 2/3, inside a 2.4 kHz monitor, so it is tolerant.
- **Unpowered sides:**
  - Reference powered, U6 unpowered: ≤ 1 mA into U6's output clamp via 3 kΩ.
  - Reference unpowered, U6 powered: ≤ 1.35 mA pushed into the reference output.
- **Value:** the OFFSET formula on this sheet needs 3.000 V; the net name says 2.50 V (FE-F16).

### +5V0AMP and −5V0AMP (power in)

- **Current:**
  - Quiescent: 2 × OPA817 (23.5 mA typ, 24.7 mA max over temperature; OPA817 p.6) + OPA695 (14 mA typ, 18 mA max; OPA695 p.6) = 61 mA typ, 67 mA max per rail.
  - Load currents (U6 into R15/R34, OFFSET, R16 and a scope on J6; U11/U12 into R50+R51 and R34) add ≤ 8 mA in normal use and up to about 28 mA with an input overloaded.
  - Total: ≤ 75 mA normal, ≤ 95 mA overload, per rail.
- **Range:**
  - Function: total supply 6–12.6 V (OPA817) and 5–12 V (OPA695), so 12 V total is the upper working limit (±6 V), and 13 V total is the absolute maximum.
  - The common-mode range follows the rails at 10 V per volt: positive limit (V+ − 3.0 V) × 10, negative limit (V− + 1.6 V) × 10, from OPA817 p.6 over temperature. **R-04's +20 V needs +5V0AMP ≥ 5.00 V; there is no margin.**
- **Capacitance:** 3 × 100 nF X7R per rail (C15, C42, C44 / C17, C43, C45), about 270 nF each at 5 V. No bulk on this sheet. The datasheets ask for 2.2–6.8 µF nearby (OPA817 p.20; OPA695 p.28), so FE-F11 is open.
- **Ripple tolerated:** for ≤ 1 mV at OUT, from U6's PSRR (OPA695 p.16 Fig. 5-19) × noise gain 3:

  | Band | +5V0AMP | −5V0AMP |
  |---|---|---|
  | below 100 kHz (PSRR about 51 dB) | ≈ 100 mV rms | ≈ 100 mV rms |
  | near 1 MHz (PSRR− about 40 dB) | ≈ 50 mV | ≈ 30 mV |
  | near 10 MHz (PSRR− about 20 dB, PSRR+ about 30 dB) | ≈ 10 mV | ≈ 3 mV |
  | near 100 MHz (PSRR− about 2 dB, PSRR+ about 9 dB) | ≈ 1 mV | ≈ 0.4 mV |

  The followers (PSRR 80 dB at DC, OPA817 p.6) matter less.
- **Power-up and power-down:** **ramp ≤ 1 V/µs on both rails**. This is the OPA817's absolute maximum supply dV/dt ("to keep the edge-triggered ESD absorption devices across the supply pins off", p.4). Rails in any order are safe: neither part exceeds 13 V total, and inputs stay current-limited.
- **Unpowered with J1 driven:** ±50 V at an input forces ≤ 55 µA into the rail through D4/D5.

### COM

- **Role:** COM is the head ground and also J1 pin 2, the probe's reference input. The probe measures +IN and −IN against COM, and the isolated head floats with whatever J1.2 is clipped to. R-03, R-04 and R-05 are all referred to it.
- **Currents:** the supply returns, plus the divider currents (V(+IN) + V(−IN))/1.01 MΩ, ≤ 100 µA at ±50 V.
- **Assumption about layout:** the divider bottoms (R48, R66, C39, C41), C18 on REF and the amplifiers' decoupling share one solid COM. Voltage between those points looks like a differential signal.

## Assumptions about the neighbours

- **REF driver (Amp Bias):**
  - holds REF within ±2.55 V (and inside nominal ± 70 mV for the zero);
  - sources and sinks ≥ 8.6 mA;
  - has |Zout| ≤ 0.5 Ω from DC to 1 MHz;
  - is stable with C18 = 100 nF on its output;
  - adds ≤ 2.9 mV rms of noise up to 700 MHz.
- **+2V50REF source (Amp Bias):** gives 3.000 V and can sink 0.35 mA.
- **OFFSET load (Connectors, head MCU ADC):**
  - high impedance (≥ 1 MΩ, ≤ 1 µA);
  - its input range covers 0.65–3.35 V;
  - it tolerates up to about 4 mA of clamp current if the MCU is unpowered while this sheet is powered (or the MCU side limits it).
- **OUT load (Switch, then E-O):**
  - a 50 Ω path through K1 to a high-impedance input;
  - only the 10 kΩ bleed named in this sheet's note, with no 50 Ω termination;
  - the laser stays safe with OUT anywhere from −4.05 to +4.05 V, including power-up, one-rail-missing and overload (R-08 is E-O's).
- **±5V0AMP (bus, via Connectors):**
  - ±5.00 V or wider in magnitude (+20 V common mode needs ≥ 5.00 V);
  - ≤ 12 V total;
  - ramp ≤ 1 V/µs;
  - bulk ≥ 2.2 µF nearby;
  - ripple inside the table above.
- **COM:** one ground for the dividers, REF decoupling and amplifiers; J1.2 is COM.

## Against the requirements

| Requirement | What this sheet achieves | Margin |
|---|---|---|
| FE-01 gain −0.2 | −0.2004 ideal, −0.2000 typical (after 0ff011e) | +0.2 % / 0 % |
| FE-02 OFFSET = U6 OUT/3 + 2.0 V | U6_OUT/3 + 2/3·V(+2V50REF) = U6_OUT/3 + 2.000 V at 3.000 V | met; ratio ±0.13 % |
| FE-03 ≥ 700 MHz | +IN ≈ 680 MHz, −IN 380–446 MHz, symmetric 470–514 MHz | −27 to −46 % on the −IN path (FE-F05) |
| FE-04 ≤ 0.3 % FS rms | 0.07–0.08 % own; REF and rail noise extra | × 4 before REF and rails |
| FE-05 ±0.5 %, uncalibrated | −1.8 % to +0.8 % (−0.5 % more into a 10 k bleed) | not met; per-board calibration proposed (FE-F02) |
| FE-06 60 / 30 / 20 dB | DC ≥ 60 dB at the trim temperature, about 50 dB worst at 0 or 50 °C; ≈ 8–14 dB at 100 MHz; ≈ 0–5 dB at 300 MHz | DC met at trim; HF not met (FE-F04, design study) |
| R-03 1 MΩ ∥ 1 pF | 1.010 MΩ ∥ ≈ 1.1–1.2 pF | met |
| R-04 +20 / −38 V | +20.0 / −34.0 V guaranteed, +27 / −39 V typical | 0 V / −4 V (FE-F06) |
| R-05 ±50 V | survives; caps 49.5 V on 100 V parts; clamps ≤ 55 µA; U6 −input 10–13 mA beyond ±34 V | U6 −input 0–30 % over its 10 mA rating (FE-F07) |
| R-13 TCA ≥ 425 MHz | with this sheet as is the TCA comes to ≈ 390 MHz; with the −IN path fixed, ≈ 464 MHz | FE-F05 |
| Watch list: +2V50REF ≤ 10 µF low-ESR | 0 µF direct | met |

## Unknowns

- **REF's working value** is set by the laser bias on E-O and the bias DAC on Amp Bias. It decides OUT's resting point, the REF current, the clipping margin (REF must be ≤ 2.55 V for full scale both ways) and whether FE-F07 applies (it does above about 1.2 V).
- **Full scale of the MCU ADC** on OFFSET (an open question in the requirements).
- **The REF driver:** drive, output impedance against frequency, and stability into 100 nF.
- **The 3.0 V reference's sink capability** (0.35 mA needed).
- **The rails:** ramp rate, noise spectrum, and bulk elsewhere on ±5V0AMP.
- **Where the 10 kΩ bleed (R38, E-O) returns:** it sets the −0.50 % term.
- **U6's real + input capacitance with layout,** which sets the −IN bandwidth (380–446 MHz here).
- **The OPA695's CMRR phase,** not given in the datasheet, so the HF rejection after trim is only bounded.
- **Parts:** ERA-3AEB1013V's existence and source are to confirm; R66's footprint (BOURNS_TC33X-2) is not built yet.

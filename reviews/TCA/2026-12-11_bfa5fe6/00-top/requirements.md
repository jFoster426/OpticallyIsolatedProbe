# TCA requirements

Status: confirmed 2026-12-12 by the user; amended at Gate B 2026-12-12 with the user's decisions (R-04, R-07 and its zero, R-10, FE-05, the Amp Bias job, Interfaces, States, open questions answered, accepted compromises; findings F-001 to F-015 and the sheet findings named in each row)
Source: interview 2026-12-11/12, drafted from the notes on the TCA sheets (commit bfa5fe6) and the previous versions (main TCA, ProbeHead (A)).

The TCA is the transmitter board of the optically isolated differential probe head. It turns a differential input voltage into 1310 nm analog light in a fibre to the receiver board (ProbeAmp) at the scope. It also has a calibration source, the head-side zero and temperature monitors, and a digital fibre receiver for data coming down to the head.

## Board

| ID | Requirement | Min | Typ | Max | Unit | Condition | Priority | Source |
|---|---|---|---|---|---|---|---|---|
| R-01 | Link bandwidth, −3 dB | 300 | | | MHz | whole link: probe input (J1) to receiver output at the scope | must | user 2026-12-12 |
| R-02 | Differential full-scale input at J1 | −5 | | +5 | V | +IN − −IN (±0.5 V after the 10:1 dividers) | must | user 2026-12-12 (previous versions: ±2 V at an SMA input, no dividers) |
| R-03 | Input impedance, each input to REF | | 1 MΩ ∥ 1 pF | | | | must | Front End note |
| R-04 | Common-mode range about COM (J1 pin 2) | −32 | | +19.5 | V | guaranteed at the power board's rails (+5V0AMP ≥ 4.96 V, −5V0AMP ≥ 4.87 V in magnitude); about −39 / +27 V typical | must | Front End note; Gate B 2026-12-12 (F-003, FE-F06): was −38 / +20 V, which the OPA817 reaches only typically |
| R-05 | Survive on either input, unpowered or powered | −50 | | +50 | V | DC; survival only, not measurement range | must | Front End note, user 2026-12-12 |
| R-06 | DC gain accuracy after scope-end calibration | | | ±1 | % | 0–50 °C | must | user 2026-12-12 |
| R-07 | Offset after auto-zero | | | ±1 | % FS | 0–50 °C, with the auto-zero and the user zero defined in "Zero" below; split in R-07a–c | must | user 2026-12-12; zero defined at Gate B 2026-12-12 (F-001) |
| R-08 | Laser within its absolute maxima: 5 mW peak, 100 mA, 2 V reverse | | | | | always: overload, power-up, power-down | must | D1 datasheet, E-O note |
| R-10 | Battery runtime of the head | 6 | | | h | one 18650 of the 3350 mAh class (NCR18650GA), whole head | must | user 2026-12-12; estimate updated at Gate B 2026-12-12 (F-002): TCA 94 mA typ on +5V0AMP and 117 mA on −5V0AMP, 6.7 h (power board DESIGN.md §4.8; 6.0 h with a 3000 mAh cell). The 2026-12-10 estimate (112 / 79 mA, 7.4 h) is superseded |
| R-11 | Operating temperature (accuracy holds over it) | 0 | | 50 | °C | ambient | must | user 2026-12-12 |
| R-12 | Noise, whole link | | | 1 | % FS rms | full bandwidth | must | user 2026-12-12 |
| R-13 | TCA share of the bandwidth: J1 to laser light, −3 dB | 425 | | | MHz | ProbeAmp gets the same; two similar roll-offs give about 300 MHz | must | R-01 split, user 2026-12-12 |
| R-14 | TCA share of the noise, referred to full scale | | | 0.7 | % FS rms | full bandwidth; ProbeAmp the same; adds to about 1 % | must | R-12 split, user 2026-12-12 |
| R-15 | Common-mode rejection, J1 to output | 60 / 30 / 20 | | | dB | at DC / 100 MHz / 300 MHz, after the per-board trim of C39 and C41 | must | user 2026-12-12 |
| R-16 | Buildable by JLCPCB, fabrication and assembly (parts and packages JLC can place) | | | | | hand-reworkable packages are not required | must | user 2026-12-12 |

Bandwidths (R-01, R-13 and the per-sheet FE-03, SW-01, EO-01) are small-signal −3 dB figures (Gate B 2026-12-12, EO-07).

### Zero (R-07), defined at Gate B 2026-12-12 (F-001)

- **Auto-zero (automatic).**
  1. Firmware switches the calibration relay (K1) to CAL, with the calibration DAC at its per-board zero code (CAL known from the TP8 measurement).
  2. The scope end reads the link's zero and sends a corrected bias DAC code down the fibre.
  3. Firmware switches K1 back.

  It runs at power-up and whenever LD_TEMP moves by more than 2 K, and takes about 20 ms plus the link's turnaround, during which the output shows the CAL level. It removes the drift of the laser driver (U5), the laser and its bias, −5V0AMP and the receiver.
- **User zero.** BTN_CAL on ProbeControl, with the probe tips shorted to J1 pin 2. It also removes the difference amp's (U6) offset and REF's error.

| ID | Share of R-07 | Max | Unit | Condition |
|---|---|---|---|---|
| R-07a | Front End offset drift plus REF drift, between user zeros | ±0.6 | % FS | 0–50 °C |
| R-07b | Link offset (U5 onwards) after an auto-zero | ±0.3 | % FS | until the next auto-zero |
| R-07c | Bias DAC step | ±0.07 | % FS | |

## Interfaces to other boards

- **Bus power and analog (J2/J5, to ProbeControl):**
  - In: +5V0AMP and −5V0AMP from the power board's regulator (U4, TPS7A3901: +5.04 V ±1.5 %, −5.02 V ±3 %, 150 mA per rail), +3V3, VBAT.
  - Out to the head MCU's ADC: OFFSET (AN0), LD_MON (AN1), LD_TEMP (AN2), LD_K_MON (AN3), LD_BIAS_MON (ADC1_SPR).
  - ADC: STM32G473 on ProbeControl, one ADC per line. Full scale 0 V to +3V3, because VREF+ is tied to +3V3; so readings ratiometric to the 3.0 V reference carry +3V3's error (F-008). LD_MON lands on PA9, a USB-C dead-battery pin: firmware sets UCPD1_DBDIS (F-009).
- **Bus digital (J3/J4, to ProbeControl):**
  - I2C4: bias DAC (U3) at 0x60, calibration DAC (U10) at 0x61. Pulled up to +5V0AMP by 10 kΩ on the TCA (R26/R28), in parallel with the 10 kΩ inside ProbeControl's level shifter (TCA9406): about 4.9 kΩ. The MCU's pins sit on the shifter's 3.3 V side (F-011).
  - GPIO0: relay coil, MCU PB9, push-pull, low = probe input. ProbeControl currently names it SPI1_CS2; its owner renames it (F-005).
  - GPIO1: probe-compensation square wave. No other board may use this line; the power board's power-off on it is not fitted (F-004).
  - FIBER_RX: received fibre data, 3.3 V CMOS into MCU PC11 (UART4, RXINV).
- **Fibre out (D1, ST, 1310 nm, to ProbeAmp):** idle at threshold + 14 mA. At J1 full scale the swing is ±9.3 mA around it (±8.7 to ±10.0 mA), so the light stays between about threshold + 4.7 and + 23.3 mA. More volts at J1 +IN give more light, and ProbeAmp gives more output for more light (its Gain Scaling note). The scope end's gain constant includes × 0.99503 (R16 into R38). Gate B 2026-12-12 (F-010, F-014).
- **Fibre in (D2, to the digital receiver):** control data from the scope end, up to 1 Mbit/s (user 2026-12-12).
- **J1 probe input:** pin 3 +IN, pin 2 COM (probe reference; not the REF net), pin 1 −IN (F-013).
- **J11:** 1 kHz probe-compensation output.
- **Test taps:** J6–J10 U.FL.

## States and safety

- At power-up, power-down, with the rails coming up or going down in any order, with both DACs at their reset code and with an input overload, the laser stays within R-08 (user 2026-12-12).
- The calibration relay (K1), unpowered, selects the probe input (normal use), not CAL (user 2026-12-12).
- Firmware stores only the calibrated zero code in the bias DAC's (U3) EEPROM. It configures the calibration DAC (U10) and reads it back before K1 is first energised. Either DAC, otherwise, can drive the laser driver (U5) to its limit (Gate B 2026-12-12, AB-05, EO-01).

## Per sheet

### Front End
Job: turn the differential probe input into one voltage, OUT = −0.2 × (+IN − −IN) + REF.

| ID | Requirement | Min | Typ | Max | Unit | Condition | Priority | From |
|---|---|---|---|---|---|---|---|---|
| FE-01 | Gain from J1 (differential) to OUT | | −0.2 | | V/V | | must | Front End note |
| FE-02 | OFFSET monitor | | U6 OUT / 3 + 2.0 | | V | | must | Front End note |
| FE-03 | Bandwidth, J1 to OUT, −3 dB | 700 | | | MHz | | must | R-13 split, user 2026-12-12 |
| FE-04 | Noise at OUT, referred to full scale | | | 0.3 | % FS rms | full bandwidth | must | R-14 split, user 2026-12-12 |
| FE-05 | Gain error, J1 to OUT | | | ±0.5 | % | 0–50 °C, after the per-board front-end gain calibration (procedure in the Front End notes); the head stores G_FE × 0.99503 and the scope end applies it | must | user 2026-12-12; calibration condition Gate B 2026-12-12 (FE-F02) |
| FE-06 | Common-mode rejection | 60 / 30 / 20 | | | dB | DC / 100 MHz / 300 MHz, after trim | must | R-15 |

### Switch
Job: route either the Front End output (normal) or the calibration source (CAL) to the E-O Converter.

| ID | Requirement | Min | Typ | Max | Unit | Condition | Priority | From |
|---|---|---|---|---|---|---|---|---|
| SW-01 | Bandwidth of the relay path, −3 dB | 1500 | | | MHz | | must | R-13 split, user 2026-12-12 |
| SW-02 | Unpowered relay selects the probe input | | | | | | must | user 2026-12-12 |

### E-O Converter
Job: drive the laser so its light follows the signal: U5 gain +2, about 10 mA per volt at the laser; report bias, light, temperature and the −5 V rail to the MCU.

| ID | Requirement | Min | Typ | Max | Unit | Condition | Priority | From |
|---|---|---|---|---|---|---|---|---|
| EO-01 | Bandwidth, U5 input to laser light, −3 dB | 700 | | | MHz | | must | R-13 split, user 2026-12-12 |
| EO-02 | Noise in the light, referred to full scale | | | 0.6 | % FS rms | full bandwidth; laser noise included | must | R-14 split, user 2026-12-12 |
| EO-03 | Laser always within its absolute maxima | | | | | see R-08 and States | must | R-08 |

### Amp Bias
Job: the 3.0 V board reference (net +3V00REF, named +2V50REF before Gate B, F-012) and REF = 3.0 V × (1 − 2·D/4096), −3.0 to +3.0 V, set by the bias DAC (U3), which sets the zero (amended at Gate B 2026-12-12, F-013).

### Calibration
Job: a DAC-set calibration level, CAL = V_REF × (0.3333 − 0.6654 × code/4096) at R45 (open), with V_REF = 3.0 V on +3V00REF (was +2V50REF): +1.0 V at code 0 to −1.0 V at code 4095. At U5's input CAL is × R38/(R38 + R45) = 0.990 with the 10 k bleed R38. ±1 V at J10 is full scale.

| ID | Requirement | Min | Typ | Max | Unit | Condition | Priority | From |
|---|---|---|---|---|---|---|---|---|
| CAL-01 | CAL level known to within | | | ±0.3 | % FS | 0–50 °C, after a one-time per-board measurement of CAL at TP8 with K1 switched to CAL, at every DAC code the calibration uses, stored in the head; the scope-end calibration uses the stored values | must | R-06 split, user 2026-12-12; measurement condition user 2026-12-12 (CA-02) |

Amended 2026-12-12 by the user (Calibration review): job formula after the fixes (calibration DAC with VREF from +2V50REF, symmetric ±1 V, CA-01/CA-06) and the 0.990 load factor of R45 into R38 (CA-03); per-board measurement added to CAL-01 (CA-02).

### Digital Receiver
Job: receive the data sent down the fibre to the head and hand it to the MCU on FIBER_RX.

### Connectors
Job: the bus connections to ProbeControl, with filtering on the analog monitor lines, and the probe-compensation output J11.

## Open questions

All three were answered by the comparison stage on 2026-12-12 (00-top/3-comparison.md, "Open questions from the requirements").

| Item | Answer |
|---|---|
| Full scale of the head MCU's ADC inputs (AN0–AN3, ADC1_SPR) | 0 V to +3V3 (ProbeControl ties VREF+ to +3V3); one ADC per line (STM32G473, DS12712) |
| Logic level the MCU needs on FIBER_RX | 3.3 V CMOS on PC11 (FT_f): VIH ≥ 2.31 V, VIL ≤ 0.99 V; the receiver gives 2.64–3.23 V / ≈ 0 V |
| Are the head MCU's I2C4 pins (ProbeControl) 5 V tolerant? | They never see 5 V: ProbeControl's TCA9406 translates to 3.3 V (and PC6/PB7 are FT_f anyway) |

## Accepted compromises / out of scope

- The calibration relay (K1) has a second, unused pole; its pins 2, 3 and 4 are open on purpose (Gate A, 2026-12-11).
- The calibration source enters after the difference amplifier (U6), so calibration cannot check the input dividers or that stage; their accuracy rests on 0.1 % parts (Front End note).
- The head cannot send its temperature to the receiver, so gain drift needs the scope-end auto-calibration (E-O note).
- Laser eye safety is out of scope for this prototype: with the fibre unplugged the ST port can emit up to about 5 mW at 1310 nm. To be handled later, for example with an enclosure warning (user 2026-12-12).

Added at Gate B, 2026-12-12 (findings in findings.md):
- **Full-scale bandwidth (EO-07):** at full-scale swing the TCA is about 323–367 MHz (slew-limited steps, ≈ 0.8 ns); the requirements are small-signal.
- **Overload of the difference amp (FE-F07):** U6's inverting input carries up to 12.8 mA (abs max 10 mA) while one input is beyond about ±34 V and REF is above 1.2 V. In use REF stays within about ±0.94 V, so this happens only with an unconfigured bias DAC (REF = +3.0 V).
- **Divider trimmer drift (FE-F13):** the gain above about 200 kHz moves up to 0.6 % against DC over 0–50 °C after a 25 °C trim; common-mode rejection is not affected.
- **Mid-band rejection (F-007):** between about 10 kHz and 1 MHz the common-mode rejection is about 50–60 dB, set by REF's source impedance (1.5–4.8 Ω at DC); R-15's points are met.
- **±5 V regulator margin (F-002):** with every maximum together −5V0AMP draws about 155 mA against U4's 150 mA rating (193 mA with an input overloaded, current limit ≥ 200 mA). Both rail currents are measured on the first board; LT3045 + LT3094 is the fallback.
- **Light-monitor leakage (F-009):** PA9 leaks up to ±4.5 µA, about ±1.2 % on LD_MON, which tracks the fibre light only to ±1 dB anyway.
- **ADC reference (F-008):** monitor readings are against +3V3; firmware corrects with VREFINT and per-board stored readings.
- **Two I2C pull-up sets (F-011):** about 4.9 kΩ in all, as described under Interfaces.
- **Line-end capacitance (F-006):** the pole of R16 into the relay (K1) and U5's input (1.3–4.7 pF) is not known until the first board is measured (watch list). An RF-specified relay is the fallback.

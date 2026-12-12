# TCA requirements

Status: confirmed 2026-12-12 by the user
Source: interview 2026-12-11/12, drafted from the notes on the TCA sheets (commit bfa5fe6) and the previous versions (main TCA, ProbeHead (A)).

The TCA is the transmitter board of the optically isolated differential probe head. It turns a differential input voltage into 1310 nm analog light in a fibre to the receiver board (ProbeAmp) at the scope. It also has a calibration source, the head-side zero and temperature monitors, and a digital fibre receiver for data coming down to the head.

## Board

| ID | Requirement | Min | Typ | Max | Unit | Condition | Priority | Source |
|---|---|---|---|---|---|---|---|---|
| R-01 | Link bandwidth, −3 dB | 300 | | | MHz | whole link: probe input (J1) to receiver output at the scope | must | user 2026-12-12 |
| R-02 | Differential full-scale input at J1 | −5 | | +5 | V | +IN − −IN (±0.5 V after the 10:1 dividers) | must | user 2026-12-12 (previous versions: ±2 V at an SMA input, no dividers) |
| R-03 | Input impedance, each input to REF | | 1 MΩ ∥ 1 pF | | | | must | Front End note |
| R-04 | Common-mode range about REF | −38 | | +20 | V | | must | Front End note |
| R-05 | Survive on either input, unpowered or powered | −50 | | +50 | V | DC; survival only, not measurement range | must | Front End note, user 2026-12-12 |
| R-06 | DC gain accuracy after scope-end calibration | | | ±1 | % | 0–50 °C | must | user 2026-12-12 |
| R-07 | Offset after auto-zero | | | ±1 | % FS | 0–50 °C | must | user 2026-12-12 |
| R-08 | Laser within its absolute maxima: 5 mW peak, 100 mA, 2 V reverse | | | | | always: overload, power-up, power-down | must | D1 datasheet, E-O note |
| R-10 | Battery runtime of the head | 6 | | | h | one 18650, whole head | must | user 2026-12-12 (estimate 2026-12-10: TCA about 112 mA on +5V0AMP and 79 mA on −5V0AMP, 7.4 h) |
| R-11 | Operating temperature (accuracy holds over it) | 0 | | 50 | °C | ambient | must | user 2026-12-12 |
| R-12 | Noise, whole link | | | 1 | % FS rms | full bandwidth | must | user 2026-12-12 |
| R-13 | TCA share of the bandwidth: J1 to laser light, −3 dB | 425 | | | MHz | ProbeAmp gets the same; two similar roll-offs give about 300 MHz | must | R-01 split, user 2026-12-12 |
| R-14 | TCA share of the noise, referred to full scale | | | 0.7 | % FS rms | full bandwidth; ProbeAmp the same; adds to about 1 % | must | R-12 split, user 2026-12-12 |
| R-15 | Common-mode rejection, J1 to output | 60 / 30 / 20 | | | dB | at DC / 100 MHz / 300 MHz, after the per-board trim of C39 and C41 | must | user 2026-12-12 |
| R-16 | Buildable by JLCPCB, fabrication and assembly (parts and packages JLC can place) | | | | | hand-reworkable packages are not required | must | user 2026-12-12 |

## Interfaces to other boards

- **Bus power and analog (J2/J5, to ProbeControl):** +5V0AMP, −5V0AMP, +3V3, VBAT in; OFFSET (AN0), LD_MON (AN1), LD_TEMP (AN2), LD_K_MON (AN3), LD_BIAS_MON (ADC1_SPR) out to the head MCU's ADC; the ADC's full scale is an open question (below).
- **Bus digital (J3/J4, to ProbeControl):** I2C4: bias DAC (U3) at 0x60, calibration DAC (U10) at 0x61. GPIO0: relay coil. GPIO1: probe-compensation square wave. FIBER_RX: received fibre data.
- **Fibre out (D1, ST, 1310 nm, to ProbeAmp):** idle at threshold + 14 mA, swing threshold + 4 to + 24 mA at full scale.
- **Fibre in (D2, to the digital receiver):** control data from the scope end, up to 1 Mbit/s (user 2026-12-12); the logic level the MCU needs is an open question (below).
- **J1 probe input:** pin 3 +IN, pin 2 REF (head COM), pin 1 −IN.
- **J11:** 1 kHz probe-compensation output.
- **Test taps:** J6–J10 U.FL.

## States and safety

- At power-up, power-down, with the rails coming up or going down in any order, with both DACs at their reset code and with an input overload, the laser stays within R-08 (user 2026-12-12).
- The calibration relay (K1), unpowered, selects the probe input (normal use), not CAL (user 2026-12-12).

## Per sheet

### Front End
Job: turn the differential probe input into one voltage, OUT = −0.2 × (+IN − −IN) + REF.

| ID | Requirement | Min | Typ | Max | Unit | Condition | Priority | From |
|---|---|---|---|---|---|---|---|---|
| FE-01 | Gain from J1 (differential) to OUT | | −0.2 | | V/V | | must | Front End note |
| FE-02 | OFFSET monitor | | U6 OUT / 3 + 2.0 | | V | | must | Front End note |
| FE-03 | Bandwidth, J1 to OUT, −3 dB | 700 | | | MHz | | must | R-13 split, user 2026-12-12 |
| FE-04 | Noise at OUT, referred to full scale | | | 0.3 | % FS rms | full bandwidth | must | R-14 split, user 2026-12-12 |
| FE-05 | Gain error, J1 to OUT, uncalibrated | | | ±0.5 | % | 0–50 °C; calibration cannot correct this stage | must | user 2026-12-12 |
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
Job: the 3.0 V board reference (net +2V50REF) and REF = 3.0 V − bias DAC (U3), which sets the zero.

### Calibration
Job: a DAC-set calibration level, CAL = V_REF × (0.3333 − 0.6654 × code/4096) at R45 (open), with V_REF = 3.0 V on +2V50REF: +1.0 V at code 0 to −1.0 V at code 4095. At U5's input CAL is × R38/(R38 + R45) = 0.990 with the 10 k bleed R38. ±1 V at J10 is full scale.

| ID | Requirement | Min | Typ | Max | Unit | Condition | Priority | From |
|---|---|---|---|---|---|---|---|---|
| CAL-01 | CAL level known to within | | | ±0.3 | % FS | 0–50 °C, after a one-time per-board measurement of CAL at TP8 with K1 switched to CAL, at every DAC code the calibration uses, stored in the head; the scope-end calibration uses the stored values | must | R-06 split, user 2026-12-12; measurement condition user 2026-12-12 (CA-02) |

Amended 2026-12-12 by the user (Calibration review): job formula after the fixes (calibration DAC with VREF from +2V50REF, symmetric ±1 V, CA-01/CA-06) and the 0.990 load factor of R45 into R38 (CA-03); per-board measurement added to CAL-01 (CA-02).

### Digital Receiver
Job: receive the data sent down the fibre to the head and hand it to the MCU on FIBER_RX.

### Connectors
Job: the bus connections to ProbeControl, with filtering on the analog monitor lines, and the probe-compensation output J11.

## Open questions

| Item | Who answers | By when |
|---|---|---|
| Full scale of the head MCU's ADC inputs (AN0–AN3, ADC1_SPR) | comparison stage: ProbeControl sheets and MCU datasheet | before Gate B |
| Logic level the MCU needs on FIBER_RX | comparison stage: ProbeControl | before Gate B |
| Are the head MCU's I2C4 pins (ProbeControl) 5 V tolerant? The TCA pulls its I2C up to +5 V. | comparison stage: check the ProbeControl MCU datasheet | before Gate B |

## Accepted compromises / out of scope

- The calibration relay (K1) has a second, unused pole; its pins 2, 3 and 4 are open on purpose (Gate A, 2026-12-11).
- The calibration source enters after the difference amplifier (U6), so calibration cannot check the input dividers or that stage; their accuracy rests on 0.1 % parts (Front End note).
- The head cannot send its temperature to the receiver, so gain drift needs the scope-end auto-calibration (E-O note).
- Laser eye safety is out of scope for this prototype: with the fibre unplugged the ST port can emit up to about 5 mW at 1310 nm. To be handled later, for example with an enclosure warning (user 2026-12-12).

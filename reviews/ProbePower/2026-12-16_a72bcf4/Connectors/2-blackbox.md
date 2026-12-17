# Connectors - black box (ProbePower, review 2026-12-16_a72bcf4, sheet as of 6701191)

Written 2026-12-17 in the first pass, for the sheet as it stands (unchanged since a72bcf4, no fixes made). The `pins_here` cells of the CSV are as the input pack gave them. Findings are in `1-internal.md` (CO-01 to CO-06).

## What the sheet does, seen from outside

The sheet is wire, two headers and 22 test taps. It has no active part, no capacitor, no pull-up or pull-down, no clamp and no series part between a port and its bus pin.

- **Port to bus pin: the same node.** 0 Ω on the sheet. Beyond the pin, the mated contact adds at most 20 mΩ per pin (header drawing p.1). Whatever is at the port is at the bus pin: level, ripple, edges. The sheet regulates nothing and filters nothing.
- **Each tap:** `tap connector = net × 50 / (953 + 50) = net / 20.06` into a 50 Ω input (19.64 to 20.49 over 1 %, 0 to 50 °C and a 50 Ω ±1 % input). Same sign. While a 50 Ω input is plugged in, the net carries 1003 Ω to ground. With nothing plugged in, the net carries ≥ 500 MΩ at DC and, for edges, 953 Ω in series with the stub (trace and open receptacle, assumed ≤ 5 pF).
- **Draw per rail from this sheet's own parts:** 0 mA. Only a plugged 50 Ω input draws: 5.02 mA from +5V0AMP, 5.01 mA from −5V0AMP, 3.29 to 3.39 mA from +3V3.
- **From the cell while the head is off:** 0 µA. No part on the sheet connects to the cell; the worst leakage is 8.4 nA through an open tap connector on a line another sheet holds at the cell voltage.
- **The sheet is the board's edge.** The loads on the rails are on the other two boards. They are not in this sheet's numbers; the CSV names them in `current` and `required` from R-04, R-05 and R-08 so that the comparison can count them once.

## Nets

### Arithmetic used in every row

| Quantity | Calculation | Result |
|---|---|---|
| Tap resistor over tolerance and temperature | 953 Ω ±1 % ±0.25 % (100 ppm/°C assumed, ±25 K) | 941.1 to 964.9 Ω |
| Tap ratio | (953 + 50)/50; worst case 1 + 941.1/50.5 and 1 + 964.9/49.5 | 20.06; 19.64 to 20.49 |
| Load of a plugged tap | 953 + 50; 941.1 + 49.5 and 964.9 + 50.5 | 1003 Ω; 991 to 1015 Ω |
| Survives, any tapped net | tap shorted, resistor at its 63 mW: √(0.063 × 953) | ±7.7 V continuous |
| Open tap, DC | U.FL insulation ≥ 500 MΩ at 100 V DC (p.2); ≥ 10 MΩ in the 95 % RH test (p.2, item 8) | ≤ 10 nA at 5.04 V; ≤ 0.5 µA humid |
| Open tap, edges | 953 Ω × ≤ 5 pF (stub assumed) | τ ≤ 4.8 ns; corner ≥ 33 MHz |
| Tap bandwidth into 50 Ω | 1/(2π × (50 ∥ 953) Ω × 5 pF) = 1/(2π × 47.5 × 5 pF) | ≥ 0.67 GHz |
| Tap into 1 MΩ ∥ 15 pF with 1 m of coax (100 pF, assumed) | ratio (10⁶ + 953)/10⁶; 1/(2π × 953 × 115 pF) | 1.001 : 1; 1.45 MHz |
| Pin rating | 1.0 A per pin, 20 mΩ per contact, 500 V AC, −40 to +105 °C (header drawing p.1) | |

With taps open the sheet stands far more than 7.7 V (U.FL withstanding 200 V AC, p.2; header 500 V AC). The 7.7 V figure is the worst case of a shorted tap and is the one in the CSV.

### +5V0AMP, −5V0AMP, +3V3 (ports in, bus pins out)

| | +5V0AMP | −5V0AMP | +3V3 |
|---|---|---|---|
| Bus pins | J2.1, J2.3, J2.5 | J2.2, J2.4, J2.6 | J2.10 |
| Pin capacity | 3.0 A | 3.0 A | 1.0 A |
| Pin current at the required load | 186 mA / 3 = 62 mA | 155 mA / 3 = 52 mA (193 mA: 64 mA) | 100 mA |
| Drop in the mated contacts, beyond this board's pins | 0.186 × 6.7 mΩ = 1.2 mV | 0.155 × 6.7 mΩ = 1.0 mV | 0.100 × 20 mΩ = 2.0 mV |
| Tap | R37 / J19 | R38 / J20 | R40 / J22 |
| Tap draw into 50 Ω | 5.04 / 1003 = 5.02 mA | 5.02 / 1003 = 5.01 mA | 3.30 / 1003 = 3.29 mA (3.39 mA at 3.40 V) |
| Tap resistor power, plugged / shorted | 24.1 / 26.7 mW of 63 mW | 23.9 / 26.4 mW | 11.0 / 12.1 mW |
| At the scope | 251 mV DC; 1 mV p-p shows as 50 µV p-p | −250 mV DC; 50 µV p-p | 165 mV DC; 10 mV p-p shows as 0.5 mV p-p |
| Capacitance this sheet adds | 0 | 0 | 0 |

R-02, R-03 and R-07 are stated at this board's bus pins, and the port and the pin are one node on the sheet. So the provider has to deliver the required voltage and ripple at the port itself, less whatever the copper between them drops (layout, not in this document).

### CMN.AMP_EN (J1.5 in from the bus, port out to Latch and Lockout)

- The sheet hands the line on unchanged: 0 Ω, no pull, no filter, no clamp.
- From the bus (requirements, other board): open when the button is released, 1 kΩ to ground when it is pressed.
- Tap (R28 / J10): open, it is ≥ 500 MΩ. With a 50 Ω input it is 1003 Ω to ground, which is the same as the pressed button within 0.3 % (CO-03). With a 1 MΩ input it reads 1:1, but plugging in a discharged cable pulls about 115 pF through 953 Ω from the line, a dip whose size depends on the pull-up on the other sheet.

### CMN.GPIO1 (J1.4, port out to Latch and Lockout)

- The sheet hands the line on unchanged: 0 Ω, no pull, no drive.
- The requirements say this board does not use the net and must neither load nor drive it. The port exists all the same (CO-02). What this sheet itself hangs on the net is the open tap (R27 / J9): ≥ 500 MΩ, and ≤ 5 pF behind 953 Ω. A 50 Ω input on J9 would load it with 1003 Ω.

### CMN.USB_DP, CMN.USB_DM (J1.12, J1.14, ports bidirectional)

- Straight through, D+ on pin 12 and D− on pin 14, no swap. No series resistor, no ESD part, no choke, no pull on this sheet.
- On the pin row: GND (10), D+ (12), D− (14), GND (16).
- Open taps (R33 / J15, R35 / J17): a 953 Ω shunt at the pin for fast edges, reflection −45/(2 × 953 + 45) = −2.3 % on a 45 Ω line (assumed); ≤ 5 pF behind 953 Ω below 33 MHz.
- The capacitance of the header pin and pads directly on the line is layout and is not known here (`?` in the CSV, with ≤ 2 pF assumed).
- A 50 Ω input on J15 pulls an idle D+ to 3.3 V × 940/(1500 + 940) = 1.27 V (1.5 kΩ pull-up and 15 kΩ host pull-down assumed): USB stops (CO-03).

### CMN.VBAT1 (port in from Latch and Lockout, J2.12 out)

- Straight through, 0 Ω, no filter capacitor on this sheet.
- Open tap (R42 / J24): ≥ 500 MΩ (≥ 10 MΩ at 95 % RH), so a divider with source resistance Rs is pulled low by at most Rs / 500 MΩ. For Rs = 500 kΩ that is 0.1 %.
- A 50 Ω input on J24 reads the true level only from a source far below 1 kΩ: the reading is low by Rs / (Rs + 1003 Ω).

### GND

- Bus pins: J1.7, J1.10, J1.16, J2.7, J2.8, J2.16. Six pins, 6 A, ≤ 3.3 mΩ in the mated contacts.
- Ground current through the bus: I(+5V0AMP) + I(+3V3) − I(−5V0AMP). Typical 94 + 50 − 117 = 27 mA. At most 186 + 100 − 0 = 286 mA, which drops 1.0 mV between the boards' grounds.
- The 22 U.FL shells and the ground test point (TP8) are on this net: a plugged tap ties the probe's ground to the scope's earth.

### Bus nets that do not leave the sheet (not in ports.csv, no CSV row)

These 14 nets touch only their header pin and their tap resistor. No other sheet of this board is on them (`nets.csv`). They are listed because this sheet is all the board shows the other boards on these pins.

| Net | Bus pin | Tap | What this board presents on the pin |
|---|---|---|---|
| CMN.FIBER_RX | J1.1 | R24 / J6 | open tap only |
| CMN.GPIO0 | J1.2 | R25 / J7 | open tap only |
| CMN.FIBER_TX | J1.3 | R26 / J8 | open tap only |
| CMN.I2C4_SCL | J1.6 | R29 / J11 | open tap only; no pull-up on this board |
| CMN.I2C4_SDA | J1.8 | R30 / J12 | open tap only; no pull-up on this board |
| CMN.SPI1_CS1 | J1.9 | R31 / J13 | open tap only |
| CMN.SPI1_MISO | J1.11 | R32 / J14 | open tap only |
| CMN.SPI1_MOSI | J1.13 | R34 / J16 | open tap only |
| CMN.SPI1_SCK | J1.15 | R36 / J18 | open tap only |
| CMN.AN0 | J2.9 | R39 / J21 | open tap only |
| CMN.AN1 | J2.11 | R41 / J23 | open tap only |
| CMN.AN2 | J2.13 | R43 / J25 | open tap only |
| CMN.ADC1_SPR | J2.14 | R44 / J26 | open tap only |
| CMN.AN3 | J2.15 | R45 / J27 | open tap only |

"Open tap only" means: ≥ 500 MΩ to ground at DC (≥ 10 MΩ at 95 % RH), 953 Ω in series with ≤ 5 pF (assumed) for edges, no drive, no pull, no clamp; ±7.7 V survived. With a 50 Ω input plugged in: 1003 Ω to ground. The board has one connector per bus, so these nets end here and are not carried on to a third board (CO-01).

## Assumptions about the neighbours

- **Post-regulator (±5V0AMP):** regulates at the port to R-02 and R-03 at every load up to the R-04 and R-05 peaks, with ripple already within R-06 there, because this sheet adds no capacitance and no filtering. Short-circuit current of each rail ≤ 3.0 A (three pins of 1.0 A), for R-15.
- **3V3 (+3V3):** regulates at the port to R-07 with ripple within R-09 there. Short-circuit current ≤ 1.0 A: the rail leaves through the single pin J2.10.
- **Latch and Lockout (CMN.AMP_EN):** provides the pull-up, the debounce and any protection the line needs. This sheet passes the bus pin to it with 0 Ω.
- **Latch and Lockout (CMN.GPIO1):** presents no load and no drive, as the requirements demand. If it does connect something there, that is CO-02.
- **Latch and Lockout (CMN.VBAT1):** sets the level and source resistance; this sheet adds only the open tap.
- **USB (CMN.USB_DP, CMN.USB_DM):** keeps the pair's impedance and holds the ESD protection at the USB socket. This sheet adds only the header pins and two open taps.
- **The other boards:** mate with J1 and J2 pin n to pin n, pin 1 at the same corner and the odd and even rows not exchanged. The header drawing carries no pin numbers, so this rests on the footprints of both sides. Their loads are those of R-04, R-05 and R-08; their capacitance (about 90 µF on +5V0AMP, about 80 µF on +3V3) is not on this sheet.
- **The stack:** this board is at an end of it. It has one connector per bus (CO-01).
- **The bench:** a tap is read with a 50 Ω ±1 % input on rails and push-pull lines, and with a 1 MΩ input elsewhere (CO-03). A scope on a tap or on TP8 earths the probe's ground.

## Against the requirements

| Requirement | What this sheet achieves | Margin |
|---|---|---|
| CN-01, bus pins as in the Interfaces tables | all 32 pins of J1 and J2 are on the nets the tables name | met. "Pass through" for the unused pins: not as drawn, the nets end at this board (CO-01). CMN.GPIO1 has a port although the table says the board does not use it (CO-02) |
| CN-02, a tap gives 20 : 1 into 50 Ω (should) | 20.06 : 1; 19.64 to 20.49 worst case | −1.8 % to +2.5 % about 20 |
| CN-03, an unplugged tap does not disturb its net (must) | ≥ 500 MΩ at DC; 953 Ω in series with ≤ 5 pF (assumed) for edges; −2.3 % reflection on the USB pair | met on every net, on the assumption of the stub capacitance |
| R-02, R-03, R-07, voltage at the bus pins | port and pin are one node; nothing on the sheet drops voltage | the whole tolerance is left to the provider and the copper |
| R-04, R-05, R-08, load currents | 62 mA, 52 mA (64 mA in overload) and 100 mA per pin against 1.0 A | ≥ 10 times |
| R-06, R-09, ripple at the bus pins | the sheet adds none and removes none | the taps cannot show the limits: 50 µV and 0.5 mV at the scope (CO-04) |
| R-11, drain while off | 0 µA (≤ 0.01 µA of leakage) | the whole 50 µA is left to the other sheets |
| R-13, 0 to 50 °C | U.FL −40 to +90 °C (p.2), header −40 to +105 °C (drawing) | met |
| R-15, short on a rail | pins carry 3.0 A (±5 V rails) and 1.0 A (+3V3) continuously | met if the providers limit below that (comparison) |
| R-18, JLCPCB | header C41376040 and U.FL C88374 are on the sheet and in stock at LCSC on 2026-12-17; the tap resistors carry no LCSC number on the sheet (CO-05) | |
| R-19, hand rework (should) | headers and U.FL: leads outside the body; tap resistors 0402 (CO-06) | |

## Unknowns

- **Capacitance directly on the USB lines** (`?` in `capacitance_on_net` of CMN.USB_DP and CMN.USB_DM): header pin and pads, set by the layout. Assumed ≤ 2 pF.
- **Stub capacitance of every tap** (trace from the tap resistor to the U.FL, plus the receptacle): layout, and the U.FL datasheet gives no capacitance. Assumed ≤ 5 pF throughout; the DC numbers do not depend on it.
- **Pin 1 and row order of the headers against the mating parts:** the header drawing has no pin numbers. Rests on the footprints of this board and the other two.
- **Tap resistor temperature coefficient and working voltage:** no datasheet in the pack for the resistor. ±100 ppm/°C and 50 V are assumed; they move the tap ratio by ±0.25 % and limit nothing here.
- **Levels on CMN.AMP_EN, CMN.GPIO1 and the USB pair:** the sheet has no part that sets or limits them, so their `works` cells are empty (does not apply), not unknown.

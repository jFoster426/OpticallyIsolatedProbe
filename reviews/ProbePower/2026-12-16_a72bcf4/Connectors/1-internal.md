# Connectors - internal review (ProbePower, review 2026-12-16_a72bcf4)

Reviewed: 2026-12-17 | Sheet as of commit 6701191 (the sheet is unchanged since a72bcf4: `git diff --stat a72bcf4 -- Altium/Connectors.SchDoc` is empty); after fixes: no fixes
Inputs used: input pack; datasheets HX PZ1.27-2x8P TP (one scanned drawing, read from the page picture) and U.FL-R-SMT-1(80) (text, 12 pages); requirements: Board, Interfaces, States, Connectors (CN-01 to CN-03), Accepted compromises; watch-list rows for this sheet: 0 (the list is empty); the sheet's own SchDoc (part parameters and note texts); the component library table (`ComponentLibrary/Components.csv`, rows for the parts on this sheet); LCSC product pages for the three C-numbers on this sheet (read 2026-12-17).
Not used: other sheets, findings.md, black boxes of other sheets, mechanical-checks.md, the Gate A notes, the Open questions section of the requirements. Notes from memory: none appeared in my context.

## Job

The sheet is the board's edge towards the other two boards of the stack. It puts the three rails, the cell-voltage signal, the button line and the USB pair on two 2x8 headers with 1.27 mm pitch (digital bus header J1, power and analog bus header J2), and it ties the other bus pins to nothing but a test tap. Every bus net that is not ground has such a tap: a 953 Ω resistor to a U.FL receptacle, which reads 20:1 on a 50 Ω scope input. One ground test point (TP8).

This matches the job in the requirements, with one exception: the notes on the sheet describe a header and a socket per bus (J3, J4) that pass the unused pins through. The sheet has one connector per bus (finding CO-01).

Requirements that apply: CN-01, CN-02, CN-03. Board rows that are stated "at the bus connector" and so pass through this sheet: R-02 to R-09. Also R-11 (drain while off), R-13 (0 to 50 °C), R-15 (short on a rail: pin current), R-18 (JLCPCB), R-19 (hand rework).

## Signal path

There are no active parts. Three kinds of path:

1. **Rails and signals this board uses (8 ports).** Port to bus pin, 0 Ω on the sheet.
   - +5V0AMP: port (in) to power and analog bus header (J2) pins 1, 3, 5.
   - −5V0AMP: port (in) to J2 pins 2, 4, 6.
   - +3V3: port (in) to J2 pin 10.
   - CMN.VBAT1: port (in) to J2 pin 12.
   - CMN.AMP_EN: digital bus header (J1) pin 5 to port (out).
   - CMN.GPIO1: J1 pin 4 to port (out).
   - CMN.USB_DP, CMN.USB_DM: J1 pins 12, 14 to ports (bidirectional).
2. **Bus pins this board does not use (14 nets).** J1 pins 1, 2, 3, 6, 8, 9, 11, 13, 15 and J2 pins 9, 11, 13, 14, 15. Each ends at its tap resistor. No other sheet touches these nets (`nets.csv`, other_sheets empty).
3. **Test taps (22).** Net, tap resistor 953 Ω, U.FL centre pin; U.FL shell to GND.

Ground: J1 pins 7, 10, 16 and J2 pins 7, 8, 16, the 22 U.FL shells, the ground test point (TP8).

| Net | Bus pin | Tap resistor | Tap connector |
|---|---|---|---|
| CMN.FIBER_RX | J1.1 | R24 | J6 |
| CMN.GPIO0 | J1.2 | R25 | J7 |
| CMN.FIBER_TX | J1.3 | R26 | J8 |
| CMN.GPIO1 | J1.4 | R27 | J9 |
| CMN.AMP_EN | J1.5 | R28 | J10 |
| CMN.I2C4_SCL | J1.6 | R29 | J11 |
| CMN.I2C4_SDA | J1.8 | R30 | J12 |
| CMN.SPI1_CS1 | J1.9 | R31 | J13 |
| CMN.SPI1_MISO | J1.11 | R32 | J14 |
| CMN.USB_DP | J1.12 | R33 | J15 |
| CMN.SPI1_MOSI | J1.13 | R34 | J16 |
| CMN.USB_DM | J1.14 | R35 | J17 |
| CMN.SPI1_SCK | J1.15 | R36 | J18 |
| +5V0AMP | J2.1, J2.3, J2.5 | R37 | J19 |
| −5V0AMP | J2.2, J2.4, J2.6 | R38 | J20 |
| CMN.AN0 | J2.9 | R39 | J21 |
| +3V3 | J2.10 | R40 | J22 |
| CMN.AN1 | J2.11 | R41 | J23 |
| CMN.VBAT1 | J2.12 | R42 | J24 |
| CMN.AN2 | J2.13 | R43 | J25 |
| CMN.ADC1_SPR | J2.14 | R44 | J26 |
| CMN.AN3 | J2.15 | R45 | J27 |

22 taps for 22 non-ground bus nets (13 on J1, 9 on J2): none is missing and none is doubled.

## Pin table

Header drawing = HX PZ1.27-2x8P TP p.1 (scanned drawing): 1.0 A per pin, contact resistance 20 mΩ max, withstanding 500 V AC, −40 to +105 °C. The drawing carries no pin numbers, so "pin n" below is the symbol's and the footprint's numbering (odd pins in one row, even pins in the other). U.FL = U.FL-R-SMT-1(80).

### Digital bus header (J1)

| Part | Pin | Name | Net | Datasheet / requirement asks | OK | Ref |
|---|---|---|---|---|---|---|
| digital bus header (J1) | 1 | 1 | CMN.FIBER_RX | CN-01: pass through, test tap only | ✓ tap R24/J6; "pass through": CO-01 | Interfaces, J1 table |
| digital bus header (J1) | 2 | 2 | CMN.GPIO0 | CN-01: pass through, test tap only | ✓ tap R25/J7; CO-01 | Interfaces, J1 table |
| digital bus header (J1) | 3 | 3 | CMN.FIBER_TX | CN-01: pass through, test tap only | ✓ tap R26/J8; CO-01 | Interfaces, J1 table |
| digital bus header (J1) | 4 | 4 | CMN.GPIO1 | CN-01: pin 4, not used by this board, not loaded, not driven | pin ✓; the net leaves the sheet through a port: CO-02 | Interfaces, J1 table |
| digital bus header (J1) | 5 | 5 | CMN.AMP_EN | CN-01: pin 5, button line into the board | ✓ | Interfaces, J1 table |
| digital bus header (J1) | 6 | 6 | CMN.I2C4_SCL | CN-01: pass through, test tap only | ✓ tap R29/J11; CO-01 | Interfaces, J1 table |
| digital bus header (J1) | 7 | 7 | GND | CN-01: GND | ✓ | Interfaces, J1 table |
| digital bus header (J1) | 8 | 8 | CMN.I2C4_SDA | CN-01: pass through, test tap only | ✓ tap R30/J12; CO-01 | Interfaces, J1 table |
| digital bus header (J1) | 9 | 9 | CMN.SPI1_CS1 | CN-01: pass through, test tap only | ✓ tap R31/J13; CO-01 | Interfaces, J1 table |
| digital bus header (J1) | 10 | 10 | GND | CN-01: GND | ✓ | Interfaces, J1 table |
| digital bus header (J1) | 11 | 11 | CMN.SPI1_MISO | CN-01: pass through, test tap only | ✓ tap R32/J14; CO-01 | Interfaces, J1 table |
| digital bus header (J1) | 12 | 12 | CMN.USB_DP | CN-01: pin 12, USB data | ✓ ground on pin 10 beside it | Interfaces, J1 table |
| digital bus header (J1) | 13 | 13 | CMN.SPI1_MOSI | CN-01: pass through, test tap only | ✓ tap R34/J16; CO-01 | Interfaces, J1 table |
| digital bus header (J1) | 14 | 14 | CMN.USB_DM | CN-01: pin 14, USB data | ✓ ground on pin 16 beside it | Interfaces, J1 table |
| digital bus header (J1) | 15 | 15 | CMN.SPI1_SCK | CN-01: pass through, test tap only | ✓ tap R36/J18; CO-01 | Interfaces, J1 table |
| digital bus header (J1) | 16 | 16 | GND | CN-01: GND | ✓ | Interfaces, J1 table |

### Power and analog bus header (J2)

| Part | Pin | Name | Net | Datasheet / requirement asks | OK | Ref |
|---|---|---|---|---|---|---|
| power and analog bus header (J2) | 1 | 1 | +5V0AMP | CN-01: pins 1, 3, 5; ≤ 1.0 A per pin | ✓ 62 mA per pin at the 186 mA peak | Interfaces, J2 table; header drawing |
| power and analog bus header (J2) | 2 | 2 | −5V0AMP | CN-01: pins 2, 4, 6; ≤ 1.0 A per pin | ✓ 52 mA per pin at 155 mA, 64 mA at 193 mA | Interfaces, J2 table; header drawing |
| power and analog bus header (J2) | 3 | 3 | +5V0AMP | as pin 1 | ✓ | |
| power and analog bus header (J2) | 4 | 4 | −5V0AMP | as pin 2 | ✓ | |
| power and analog bus header (J2) | 5 | 5 | +5V0AMP | as pin 1 | ✓ | |
| power and analog bus header (J2) | 6 | 6 | −5V0AMP | as pin 2 | ✓ | |
| power and analog bus header (J2) | 7 | 7 | GND | CN-01: GND | ✓ | Interfaces, J2 table |
| power and analog bus header (J2) | 8 | 8 | GND | CN-01: GND | ✓ | Interfaces, J2 table |
| power and analog bus header (J2) | 9 | 9 | CMN.AN0 | CN-01: pass through, test tap only | ✓ tap R39/J21; CO-01 | Interfaces, J2 table |
| power and analog bus header (J2) | 10 | 10 | +3V3 | CN-01: pin 10; ≤ 1.0 A | ✓ 100 mA on the one pin (10 % of rating) | Interfaces, J2 table; header drawing |
| power and analog bus header (J2) | 11 | 11 | CMN.AN1 | CN-01: pass through, test tap only | ✓ tap R41/J23; CO-01 | Interfaces, J2 table |
| power and analog bus header (J2) | 12 | 12 | CMN.VBAT1 | CN-01: pin 12, cell voltage ÷ 2 out | ✓ | Interfaces, J2 table |
| power and analog bus header (J2) | 13 | 13 | CMN.AN2 | CN-01: pass through, test tap only | ✓ tap R43/J25; CO-01 | Interfaces, J2 table |
| power and analog bus header (J2) | 14 | 14 | CMN.ADC1_SPR | CN-01: pass through, test tap only | ✓ tap R44/J26; CO-01 | Interfaces, J2 table |
| power and analog bus header (J2) | 15 | 15 | CMN.AN3 | CN-01: pass through, test tap only | ✓ tap R45/J27; CO-01 | Interfaces, J2 table |
| power and analog bus header (J2) | 16 | 16 | GND | CN-01: GND | ✓ | Interfaces, J2 table |

All 32 pins match the two tables under Interfaces (CN-01). Along each row the rails are flanked by ground: +5V0AMP (5) next to GND (7), −5V0AMP (6) next to GND (8), the USB pair (12, 14) between GND (10) and GND (16).

### Taps and test point

| Part | Pin | Name | Net | Datasheet asks | OK | Ref |
|---|---|---|---|---|---|---|
| tap connectors (J6 to J27), each | 1 | RF | its own tap resistor's pin 2, nothing else | centre contact (SIG); 50 Ω, DC to 6 GHz | ✓ | U.FL p.2, p.3 |
| tap connectors (J6 to J27), each | 2 | GND | GND | the two outer terminals are GND | ✓ on the sheet. That both outer pads carry pin 2 is a footprint matter (not checked) | U.FL p.3 |
| tap resistors (R24 to R45), each | 1 | 1 | the bus net (table above) | | ✓ | pins.csv |
| tap resistors (R24 to R45), each | 2 | 2 | the U.FL centre pin of its tap | | ✓ | pins.csv |
| ground test point (TP8) | 1 | TP | GND | | ✓ | pins.csv |

Symbol against the part:
- **Bus headers (J1, J2):** the drawing shows the 2x8 land pattern (1.27 mm pitch, 0.74 × 2.50 mm pads, rows 6.50 mm over all) but no pin numbers and no pin 1 mark. Which corner is pin 1, and that odd and even pins are the two rows, is set by the footprint and by the mating part on the other boards. Not checkable from this sheet; it is in the black box as an assumption.
- **Tap connectors (J6 to J27):** the symbol's library reference is the library's SMA symbol (`Conn,RF,SMA,Fem,50R,Thru`); the part and footprint are the U.FL (`HIROSE_U.FL-R-SMT-1`). The library row is built that way, the pins (1 = RF, 2 = GND) fit. No finding.
- **No pin on the sheet is unconnected.** `pcb_net` agrees with the sheet net on every pin.

## Values worked out again

Tap resistor: 953 Ω ±1 % (part value). Temperature coefficient ±100 ppm/°C is assumed (thick film 0402; no datasheet in the pack): ±0.25 % over 0 to 50 °C about 25 °C. So 941.1 to 964.9 Ω.

| Quantity | Formula and numbers | Result | Worst case (tolerance, 0–50 °C) | Requirement | OK |
|---|---|---|---|---|---|
| Tap ratio into 50 Ω | (953 + 50) / 50 | 20.06 : 1 | exact 50 Ω: (941.1 + 50)/50 = 19.82 to (964.9 + 50)/50 = 20.30. Scope input 50 Ω ±1 % (assumed): 1 + 941.1/50.5 = 19.64 to 1 + 964.9/49.5 = 20.49 | CN-02: 20 : 1 typ | ✓ (−1.8 % to +2.5 %) |
| Load a plugged tap puts on its net | 953 + 50 | 1003 Ω to GND | 991 to 1015 Ω | CN-03 speaks only of nothing plugged in | see CO-03 |
| Error of the reading from the net's source resistance Rs | reading × (Rs + 1003)/1003 = true level | Rs = 40 Ω: reads 3.8 % low; Rs = 1 kΩ: reads 50 % low | | none | note in the black box |
| Tap current, +5V0AMP, 50 Ω plugged | 5.04 V / 1003 Ω | 5.02 mA | | adds to R-04 while measuring | ✓ (2.7 % of the 186 mA peak) |
| Tap current, −5V0AMP, 50 Ω plugged | 5.02 V / 1003 Ω | 5.01 mA | | adds to R-05 while measuring | ✓ |
| Tap current, +3V3, 50 Ω plugged | 3.30 V / 1003 Ω; 3.40 V / 1003 Ω | 3.29 mA; 3.39 mA | | adds to R-08 while measuring | ✓ |
| Level at the scope, DC | 5.04/20.06; 5.02/20.06; 3.30/20.06 | 251 mV; 250 mV; 165 mV | | | |
| Ripple at the scope | 1 mV p-p / 20.06; 10 mV p-p / 20.06 | 50 µV p-p; 0.50 mV p-p | | R-06, R-09 are to be verified somewhere | CO-04 |
| Unplugged tap, DC | U.FL insulation ≥ 500 MΩ at 100 V DC (p.2); 5.04 V / 500 MΩ | ≤ 10 nA | ≥ 10 MΩ in the 95 % RH test (p.2, item 8): ≤ 0.5 µA | CN-03 | ✓ |
| Unplugged tap, AC | 953 Ω in series with the stub (trace and open U.FL). Stub capacitance is layout; assumed ≤ 5 pF: 953 Ω × 5 pF | τ ≤ 4.8 ns | | CN-03 | ✓ (see Dynamics) |
| Pin current, +5V0AMP | 186 mA / 3 pins | 62 mA per pin | rating 1.0 A (header drawing) | R-04 | ✓ |
| Pin current, −5V0AMP | 155 mA / 3; overload 193 mA / 3 | 52 mA; 64 mA per pin | rating 1.0 A | R-05 | ✓ |
| Pin current, +3V3 | 100 mA / 1 pin | 100 mA | rating 1.0 A | R-08 | ✓ |
| Ground pins | 6 pins (J1: 7, 10, 16; J2: 7, 8, 16). Ground current = I(+5) + I(+3V3) − I(−5): typ 94 + 50 − 117 = 27 mA; most 186 + 100 − 0 = 286 mA | ≤ 48 mA per pin | rating 1.0 A | | ✓ |
| Drop in the mated contacts (beyond this board's pins) | 20 mΩ max per contact. +5V0AMP: 0.186 A × 20/3 mΩ; −5V0AMP: 0.155 A × 20/3 mΩ; +3V3: 0.100 A × 20 mΩ; GND: 0.286 A × 20/6 mΩ | 1.2 mV; 1.0 mV; 2.0 mV; 1.0 mV | | R-02, R-03, R-07 are stated at this board's pins, so these drops fall on the other boards' side | note in the black box |

## Ratings and states

Tap resistor rating: 0.063 W (part value). Its working-voltage limit (50 V for 0402) is assumed.

| Part | State | Sees | Limit (page) | OK |
|---|---|---|---|---|
| tap resistor on +5V0AMP (R37) | 50 Ω scope plugged into J19 | (5.02 mA)² × 953 Ω = 24.1 mW | 63 mW | ✓ 38 % |
| tap resistor on +5V0AMP (R37) | tap shorted (centre to shell) | 5.04² / 953 = 26.7 mW | 63 mW | ✓ 42 % |
| tap resistor on −5V0AMP (R38) | plugged; shorted | 23.9 mW; 5.02² / 953 = 26.4 mW | 63 mW | ✓ |
| tap resistor on +3V3 (R40) | plugged; shorted at 3.40 V | 11.0 mW; 12.1 mW | 63 mW | ✓ |
| any tap resistor | highest net voltage it stands with the tap shorted | √(0.063 W × 953 Ω) = 7.7 V (8.2 V into 50 Ω) | 63 mW | ✓ no net here exceeds 5.04 V |
| scope's 50 Ω input | on a ±5 V tap | 0.25 V DC, 1.3 mW | (the instrument's) | ✓ |
| tap connectors (J6 to J27) | any | ≤ 5.04 V, ≤ 5.3 mA | 200 V AC withstanding (p.2); −40 to +90 °C (p.2); 30 mating cycles (p.2, item 5) | ✓. Bench use: a tap is good for 30 plug-ins |
| bus headers (J1, J2) | normal | ≤ 5.04 V, ≤ 100 mA per pin | 1.0 A, 500 V AC, −40 to +105 °C (header drawing) | ✓ |
| bus header (J2) pin 10 | +3V3 shorted on another board, for any time (R-15) | the +3V3 source's short-circuit current, all in one pin | 1.0 A | ✓ only if that current is ≤ 1.0 A: stated in the black box for the comparison |
| bus header (J2) pins 1, 3, 5 and 2, 4, 6 | a rail shorted on another board (R-15) | the rail's short-circuit current over 3 pins | 3 × 1.0 A | ✓ only if ≤ 3.0 A: stated in the black box |
| whole sheet | head off, cell fitted, no USB | no part on the sheet connects to the cell. The rails and CMN.VBAT1 are at 0 V. If another sheet pulls CMN.AMP_EN up from the cell, the open tap connector (J10) leaks ≤ 4.2 V / 500 MΩ = 8.4 nA | R-11: 50 µA for the board | ✓ this sheet takes 0 µA (≤ 0.01 µA) |
| whole sheet | USB plugged, head off | +3V3 live, ±5 V off: taps and pins see ≤ 3.40 V | as above | ✓ |
| whole sheet | another board unpowered, or this one | passive: no clamp, no pull, nothing to back-feed. Bus pin to port is 0 Ω, so this sheet limits no current between boards | | ✓ (stated in the black box) |
| user-touched points | ESD into a tap | the U.FL centre is recessed in its grounded shell; a strike on it reaches the net through 953 Ω. No clamp on this sheet | checks.md asks for a finding when only a small resistor stands between a hand-touched pin and an IC | ✓ 953 Ω and a shrouded contact; the bus headers are inside the stack |
| ground | a tap or TP8 in use | the scope's earth is tied to the probe's ground | States: USB ground is the probe's ground, never on a live or floating circuit | the same rule holds for a plugged tap (user rule) |

Short at a tap, as seen from the driving pin (checks.md, pins a user can touch): 3.3 V / 953 Ω = 3.5 mA from a logic pin, 5.04 V / 953 Ω = 5.3 mA from a rail. No driver limit is at risk.

## Dynamics

No amplifiers. Three points:

- **Tap bandwidth into 50 Ω.** The stub capacitance sits across the scope side: 50 Ω ∥ 953 Ω = 47.5 Ω with ≤ 5 pF (assumed) gives 1/(2π × 47.5 Ω × 5 pF) = 0.67 GHz. Every signal on this bus is far below that.
- **Tap into a 1 MΩ input.** Ratio 1.001 : 1. With 1 m of coax (about 100 pF, assumed) and 15 pF of scope input: 1/(2π × 953 Ω × 115 pF) = 1.45 MHz.
- **Unplugged tap on the USB pair (CN-03).** Above about 1/(2π × 953 Ω × 5 pF) = 33 MHz the line sees a 953 Ω shunt at the pin. On a 45 Ω line (90 Ω pair, assumed) that reflects −45 / (2 × 953 + 45) = −2.3 %. Below that frequency it sees ≤ 5 pF behind 953 Ω. Harmless at full speed; small at high speed.

## Notes and names checked

| Text on the sheet | What the parts give | OK |
|---|---|---|
| "J1 header and J3 socket: digital pair." | J1 is on the sheet. There is no J3 on it, and no other sheet touches the unused bus nets | ✗ CO-01 |
| "J2 header and J4 socket: power and analog pair." | J2 is on the sheet. There is no J4 on it | ✗ CO-01 |
| "Pins with a name but no port are not used on this board; the two connectors of a pair pass them through." | First half: the 14 nets without a port touch only their header pin and tap resistor ✓. But CMN.GPIO1 has a port, and the requirements say this board does not use it (CO-02). Second half: one connector per bus, so nothing is passed through (CO-01) | ✗ CO-01, CO-02 |
| "Test taps: every bus net of J1 (left column) and J2 (right column)" | 13 taps on J1's nets in the left column, 9 on J2's in the right; all 22 non-ground nets | ✓ |
| "through 953R" | 22 × 953 Ω 1 % 0402 | ✓ |
| "to a U.FL on the battery side" | 22 × U.FL-R-SMT-1(80). The side is layout | not checked (PCB out of scope) |
| "20:1 into a 50 ohm input" | 20.06 : 1 (19.64 to 20.49) | ✓ |
| "Each resistor sits behind its connector pin." | layout | not checked (PCB out of scope) |
| "Leave it out and the tap, with its trace and connector, is off the net." | the tap net holds only the resistor's pin 2 and the U.FL centre | ✓ |
| Net names +5V0AMP, −5V0AMP, +3V3 | this sheet makes none of them; the names agree with R-02, R-03, R-07 | ✓ |
| Net name CMN.VBAT1 | the requirements say it carries the cell voltage ÷ 2, not the cell voltage | name only; the black box states it |
| Port directions | rails and CMN.VBAT1 in, CMN.AMP_EN out, USB bidirectional: as the signals flow. CMN.GPIO1 out | ✓, CMN.GPIO1: CO-02 |

## Omit/DNP parts

| Part | Effect of leaving it out | OK |
|---|---|---|
| none marked Omit | all 22 tap resistors and connectors are fitted as drawn. The requirements call the taps optional: leaving a tap resistor out takes its tap off the net and changes nothing else | ✓ |

## Watch-list items

| Item | Result |
|---|---|
| none for this sheet | the watch list has no rows yet |

## Buildable (R-18) and hand rework (R-19)

| Part | LCSC number | LCSC page, read 2026-12-17 | OK |
|---|---|---|---|
| bus headers (J1, J2) | C41376040 (on the sheet) | HX PZ1.27-2x8P TP, hanxia, 4,295 in stock | ✓ |
| tap connectors (J6 to J27) | C88374 (on the sheet) | U.FL-R-SMT-1(80), HRS, 257,175 in stock | ✓ |
| tap resistors (R24 to R45) | none on the sheet; C2076894 in the library row | C2076894 is ERJ2RKF9530X, Panasonic, 30,700 in stock. The sheet names YAGEO RC0402FR-07953RL | ✗ CO-05 |

Hand rework: the 1.27 mm headers and the U.FL receptacles have their leads outside the body. The tap resistors are 0402 (CO-06).

## Findings

| ID | Stage | Sheet | Part(s) | Type | Sev | Finding | Evidence | Proposed fix | Status | Decision | Commit |
|---|---|---|---|---|---|---|---|---|---|---|---|
| CO-01 | internal | Connectors | digital bus header (J1), power and analog bus header (J2) | question | C | The notes on the sheet describe a header and a socket per bus ("J1 header and J3 socket", "J2 header and J4 socket", "the two connectors of a pair pass them through"), but the sheet has one connector per bus: no J3 and no J4 on it, and no other sheet is on the unused bus nets. As drawn the board can only sit at an end of the stack, and the 14 unused bus nets end at their tap resistors. If it is meant to sit between the other two boards, the sockets are missing and the "pass through" of CN-01 is not met (then severity B). | Note texts read from Connectors.SchDoc (three text records, quoted here). input/parts.csv lists J1, J2, J6 to J27 and no J3, J4. input/nets.csv: CMN.FIBER_RX has 2 pins (J1.1, R24.1) and an empty other_sheets cell; the same holds for the other 13 unused nets, so no second connector is on them anywhere on the board. Requirements, Interfaces: "all others: pass through; this board only offers a test tap on them". | If the board is an end board: Connectors sheet, text only. Change the three notes to "J1 header: digital bus.", "J2 header: power and analog bus." and "Pins with a name but no port are not used on this board; they end at their test tap." If it must sit mid-stack: add two sockets, library row "CONN,Rcpt,2x8 Pin,1.27mm,SMD" (HCTL PM127-2-08-S-4.3, LCSC C3975134), as J3 and J4, pin for pin on the nets of J1 and J2 (two new footprints on the PCB). | open | | |
| CO-02 | internal | Connectors | digital bus header (J1) pin 4, port CMN.GPIO1 | question | B | CMN.GPIO1 leaves this sheet through an output port towards Latch and Lockout. The requirements say this board does not use the net, and that no board other than the TCA may load or drive it (it carries the TCA's 1 kHz probe-compensation output). Whatever is connected to it on Latch and Lockout is against that; this sheet cannot see what it is. | input/ports.csv row "lbl:CMN.GPIO1 port:CMN.GPIO1, port, output, pins J1.4 R27.1, other_sheets Latch and Lockout". Port record in Connectors.SchDoc: Name=CMN.GPIO1, IOType=1 (output). Requirements, Interfaces, J1 table, pin 4: "not used by this board: it carries the TCA's 1 kHz probe-compensation output, and no other board may load or drive it". The sheet's own note: "Pins with a name but no port are not used on this board", so a pin with a port is one the board uses. | Not this sheet's to change (a port). Comparison stage: read what Latch and Lockout connects to CMN.GPIO1. If nothing may be there: remove the port CMN.GPIO1 on the Connectors sheet and its counterpart on Latch and Lockout, leaving J1 pin 4 on its tap resistor (R27) only. If the connection is wanted: correct the J1 table under Interfaces instead. | open | | |
| CO-03 | internal | Connectors | tap resistors and connectors on CMN.AMP_EN (R28/J10), I2C (R29/J11, R30/J12), USB (R33/J15, R35/J17), CMN.VBAT1 (R42/J24), CMN.GPIO1 (R27/J9), analog pins (R39/J21, R41/J23, R43/J25, R44/J26, R45/J27) | risk | C | A tap with a 50 Ω input plugged in loads its net with 1003 Ω to ground. That is harmless on the rails and on push-pull outputs, but it changes the state of every net that is held by a resistor. On CMN.AMP_EN it is the same as pressing ProbeControl's button (1 kΩ to ground). On the I2C lines no legal pull-up can hold a high level. On USB D+ the idle level falls to about 1.3 V, so the PC sees no device. On CMN.VBAT1, CMN.GPIO1 and the analog pins it loads the source. These taps cannot be used the way the sheet's note says (20:1 into 50 Ω). | Arithmetic: 953 Ω + 50 Ω = 1003 Ω. CMN.AMP_EN: requirements, Interfaces, J1 pin 5: "Pressed, it connects the line to ground through 1 kΩ; released, the line is open". I2C: high level = 3.3 V × 1003/(1003 + Rp); the smallest pull-up the bus allows is (3.3 − 0.4) V / 3 mA = 967 Ω, which gives 1.68 V, below VIH = 0.7 × 3.3 = 2.31 V; a high level needs Rp ≤ 430 Ω. USB full speed (assumed standard values: 1.5 kΩ pull-up to 3.3 V in the device, 15 kΩ pull-down in the host): 1003 ∥ 15000 = 940 Ω, 3.3 V × 940/(1500 + 940) = 1.27 V, below the 2.0 V VIH. CMN.GPIO1: Interfaces, "no other board may load or drive it". With a 1 MΩ input instead: ratio 1.001, bandwidth 1/(2π × 953 Ω × 115 pF) = 1.45 MHz (1 m of coax at 100 pF/m and 15 pF, assumed). | Connectors sheet, text only, no part changes. Add under the tap note: "A 50 ohm input loads the net with 1 kohm (3.3 mA at 3.3 V): use it on the rails and on push-pull outputs. On AMP_EN (1 kohm to ground is a button press), I2C4, USB, VBAT1, AN0-AN3, ADC1_SPR and GPIO1 use a 1 Mohm input: 1:1, about 1.4 MHz with 1 m of cable." | open | | |
| CO-04 | internal | Connectors | rail tap resistors and connectors (R37/J19, R38/J20, R40/J22) | note | C | The rail taps cannot show the ripple limits. 1 mV p-p on ±5V0AMP (R-06) is 50 µV p-p at the scope, and 10 mV p-p on +3V3 (R-09) is 0.5 mV p-p, on top of 0.25 V DC that a 50 Ω input cannot AC-couple away. The first is below the noise of a general scope at 20 MHz bandwidth (assumed: about 100 µV rms at 1 mV/div). The taps serve for levels and sequencing; ripple has to be measured somewhere else. | Arithmetic: 1 mV / 20.06 = 50 µV; 10 mV / 20.06 = 0.50 mV; 5.04 V / 20.06 = 251 mV. A lower tap resistor does not rescue it: with the tap shorted the 0402 must stay within 63 mW, so R ≥ 5.04² / 0.063 = 403 Ω, which gives (403 + 50)/50 = 9 : 1 and 110 µV for 1 mV. | Connectors sheet, text only, no part changes. Add to the tap note: "Rail taps show level and sequencing, not ripple: 1 mV on the rail is 50 uV at the scope. Measure ripple at the bus pins, 1:1 and AC-coupled." | open | | |
| CO-05 | internal | Connectors | tap resistors (R24 to R45) | bug | D | The 22 tap resistors on the sheet carry a different manufacturer part number than their library row, and no LCSC number. A bill of materials made from the sheet names YAGEO RC0402FR-07953RL with an empty vendor number; the part the library and the LCSC number point at is Panasonic ERJ-2RKF9530X. Electrically the two are the same (953 Ω, 1 %, 0402). | Connectors.SchDoc, parameters of R24 (identical on all 22): Manufacturer 1 = YAGEO, Manufacturer 1 Part Number = RC0402FR-07953RL, Vendor 1 and Vendor 1 Part Number empty. Library Components.csv, row "RES,953R,1%,0.063W,0402": Panasonic Electronic Components, ERJ-2RKF9530X, LCSC, C2076894. LCSC product page C2076894, read 2026-12-17: ERJ2RKF9530X, PANASONIC, 30,700 in stock. input/parts.csv pairs the YAGEO number with C2076894 and lcsc_source = library. | Connectors sheet: update R24 to R45 from their library row "RES,953R,1%,0.063W,0402" (Tools, Update Parameters From Database): Manufacturer 1 = Panasonic Electronic Components, Manufacturer 1 Part Number = ERJ-2RKF9530X, Vendor 1 = LCSC, Vendor 1 Part Number = C2076894. Value, footprint (RESC1005X04N) and netlist stay as they are. This changes the part number on the sheet, so it needs the user's explicit yes. | open | | |
| CO-06 | internal | Connectors | tap resistors (R24 to R45) | question | D | The tap resistors are 0402. They are the parts on this sheet that the note expects to be left out or fitted by hand, and R-19 asks for hand-reworkable packages where a choice exists. A choice exists (an 0603 row is in the library), but 0402 keeps the stub at the 1.27 mm header pin short, which the note also asks for. Is 0402 the intended choice here? | input/parts.csv: R24 to R45 = "953R,1%,0.063W,0402". Sheet note: "Each resistor sits behind its connector pin. Leave it out and the tap, with its trace and connector, is off the net." R-19: "Hand-reworkable packages where a choice exists" (should). Library Components.csv has the row "RES,953R,1%,0.1W,0603" (Stackpole RMCF0603FT953R, footprint RESC1608X05N, no LCSC number). | None if 0402 is intended (answer: not a problem). Otherwise: Connectors sheet, R24 to R45 to library row "RES,953R,1%,0.1W,0603" (Stackpole RMCF0603FT953R); that row needs an LCSC number first (R-18), and the PCB needs 22 larger footprints at the header pins. | open | | |

## Fixes made

| Finding | Change | Commit | Verified (netlist before/after) |
|---|---|---|---|
| none in the first pass | | | |

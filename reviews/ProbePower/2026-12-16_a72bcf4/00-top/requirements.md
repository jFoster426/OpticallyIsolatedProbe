# ProbePower requirements

Status: confirmed 2026-12-17 by the user (interview 2026-12-16/17 and read-back 2026-12-17). Three open questions are left open until Gate B at the user's word; they are listed under "Open questions" and the sheet reviews treat them as unknowns.
Source: interview 2026-12-16/17, drafted from DESIGN.md (revised 2026-12-12), the notes on the sheets (commit a72bcf4) and the TCA review's confirmed requirements (OpticallyIsolatedProbe, reviews/TCA/2026-12-11_bfa5fe6). First review of this board.

The probe power board is the supply board of the optically isolated probe head. It stacks with ProbeControl (MCU board) and the TCA (analog transmitter) on two 2x8 bus connectors. From one 18650 cell it makes the two amplifier rails and the logic rail, switches the head on and off, and passes USB data to the MCU.

## Board

| ID | Requirement | Min | Typ | Max | Unit | Condition | Priority | Source |
|---|---|---|---|---|---|---|---|---|
| R-01 | Input: one bare (unprotected) Li-ion 18650 cell, 65 mm | 3.0 | 3.6 | 4.2 | V | at the cell clips; the board meets every row below over this whole range | must | user, interview 2026-12-17 (bare cells are the normal case) |
| R-02 | +5V0AMP at the bus connector (J2 pins 1, 3, 5) | 4.96 | 5.04 | | V | at every load from 0 to the R-04 peak, over R-01 and R-13 | must | user, interview 2026-12-16/17; the minimum is TCA requirement R-04 |
| R-03 | −5V0AMP at the bus connector (J2 pins 2, 4, 6), magnitude | 4.87 | 5.02 | | V | at every load from 0 to the R-05 peak, over R-01 and R-13 | must | user, interview 2026-12-16/17; the minimum is TCA requirement R-04 |
| R-04 | Load on +5V0AMP | | 94 | 186 | mA | typical; peak with every TCA part at its maximum and the TCA's calibration relay on | must | user, interview 2026-12-16/17 (TCA review rail budget) |
| R-05 | Load on −5V0AMP | | 117 | 155 | mA | typical; peak with every TCA part at its maximum. With a TCA input overloaded the load reaches 193 mA: the board must survive that, R-03 need not hold | must | user, interview 2026-12-16/17 (TCA review rail budget) |
| R-06 | Ripple and noise on +5V0AMP and on −5V0AMP at the bus connector | | | 1 | mV p-p | 20 MHz bandwidth, any load up to the peaks | must | user, interview 2026-12-16/17 |
| R-07 | +3V3 at the bus connector (J2 pin 10) | 3.20 | 3.30 | 3.40 | V | ±3 %; at every load of R-08; on the cell down to the cut-off (R-12), and on USB alone. The MCU's ADC reference is this rail | must | user, interview 2026-12-16/17 |
| R-08 | Load on +3V3 | | 50 | 100 | mA | ProbeControl: MCU, display, oscillator, LEDs | must | user, read-back 2026-12-17 (DESIGN.md §1.4) |
| R-09 | Ripple on +3V3 at the bus connector | | | 10 | mV p-p | 20 MHz bandwidth (the bandwidth is taken from R-06) | must | user, interview 2026-12-16/17 |
| R-10 | Battery runtime of the whole head | 6 | | | h | one 3350 mAh class cell (NCR18650GA), typical loads of R-04, R-05, R-08 | must | user 2026-12-12 (TCA requirement R-10), confirmed 2026-12-17 |
| R-11 | Battery drain with the head switched off | | | 50 | µA | cell fitted, no USB, over R-01 | must | user, interview 2026-12-17 |
| R-12 | Cell cut-off: the board switches itself off when the cell falls below | 2.955 | 3.0 | 3.045 | V | without firmware; it stays off until a button is pressed with the cell above 3.1 V | must | user, interview 2026-12-17 |
| R-13 | Operating temperature | 0 | | 50 | °C | ambient | must | user, interview 2026-12-17 (same as the TCA) |
| R-14 | Survives a cell fitted the wrong way round | | | | | no damage and no current, for any length of time | must | user, read-back 2026-12-17 (DESIGN.md §2) |
| R-15 | Survives a short circuit on any output rail | | | | | +5V0AMP, −5V0AMP or +3V3 shorted to ground, or the two amplifier rails to each other, for any length of time: no damage to the board, safe for a bare cell, and the board works again once the short is removed (a button press may be needed) | must | user, interview 2026-12-17 |
| R-16 | Neither amplifier rail is ever pulled to the wrong polarity | | | 0.5 | V | at start-up, at shut-down, and with the other rail missing or shorted | must | user, interview 2026-12-17 |
| R-17 | The two amplifier rails rise together and fall together | | | | | no number set | should | user, interview 2026-12-17 |
| R-18 | Buildable by JLCPCB, fabrication and assembly | | | | | | must | user, interview 2026-12-17 |
| R-19 | Hand-reworkable packages where a choice exists | | | | | | should | user, interview 2026-12-17 |

## Interfaces to other boards

- **Cell (BT1 +, BT2 −):** one bare 18650, 65 mm. The board does not charge the cell.
- **USB-C (J5), to a PC:** (user, read-back 2026-12-17) USB 2.0 device port of the MCU on ProbeControl; D+ and D− pass straight through to the bus. CC1 and CC2 present the board as a device. VBUS (4.4 to 5.25 V) powers +3V3 only. VBUS never reaches the cell: no charging and no back-feed, in any state.
- **Bus, digital (J1, to ProbeControl and TCA):**

  | Pin | Net | This board |
  |---|---|---|
  | 5 | CMN.AMP_EN | in: ProbeControl's power button. Pressed, it connects the line to ground through 1 kΩ; released, the line is open (ProbeControl's 10 kΩ pull-down position is left unfitted). Nothing else drives it. User, interview 2026-12-17 |
  | 12, 14 | CMN.USB_DP, CMN.USB_DM | USB data from J5 |
  | 4 | CMN.GPIO1 | not used by this board: it carries the TCA's 1 kHz probe-compensation output, and no other board may load or drive it (TCA requirements, Interfaces) |
  | 7, 10, 16 | GND | ground (the other boards call it COM) |
  | all others | | pass through; this board only offers a test tap on them |

- **Bus, power and analog (J2, to ProbeControl and TCA):** pins as on the sheets at a72bcf4 (user, interview 2026-12-16/17; DESIGN.md §1.2 is out of date on pins 10 and 12).

  | Pin | Net | This board |
  |---|---|---|
  | 1, 3, 5 | +5V0AMP | out: R-02, R-04, R-06. The other boards hang about 90 µF on it in total (user, read-back 2026-12-17) |
  | 2, 4, 6 | −5V0AMP | out: R-03, R-05, R-06 |
  | 10 | +3V3 | out: R-07, R-08, R-09. ProbeControl takes it through a ferrite and has no 3.3 V converter of its own. ProbeControl hangs about 80 µF on it (user, read-back 2026-12-17) |
  | 12 | CMN.VBAT1 | out: cell voltage divided by 2, to an MCU ADC input through a ferrite; 0 V while the head is off |
  | 7, 8, 16 | GND | ground |
  | 9, 11, 13, 14, 15 | CMN.AN0–AN3, CMN.ADC1_SPR | pass through; test tap only |

- **Test taps (J6–J27):** (user, read-back 2026-12-17) every non-ground bus net has an optional tap, a resistor to a U.FL receptacle that gives 20:1 into a 50 Ω scope input. A tap with nothing plugged in must not disturb its net.

## States and safety

User, read-back 2026-12-17 (drafted from DESIGN.md §0 and §2), except where a row above gives its own source.

| State | +3V3 | ±5V0AMP | Cell drain |
|---|---|---|---|
| Off, cell fitted, no USB | off | off | R-11 |
| On, cell only | 3.3 V from the cell | on | load |
| USB plugged, head off or no cell | 3.3 V from VBUS | off | none beyond R-11 |
| USB plugged, head on | 3.3 V from VBUS or the cell, whichever is higher | on, from the cell | the amplifier rails only, while VBUS is higher |

- When a cell is fitted the board comes up off. Each button press toggles on and off. Both buttons work by default: ProbeControl's (through the bus) and the board's own (SW1). User 2026-12-05, confirmed 2026-12-17.
- Nothing appears on the amplifier rails at the bus while the head is off (R-16 covers the polarity).
- A hung MCU cannot flatten the cell: the cut-off (R-12) works without firmware.
- USB ground is the probe's ground. USB is never plugged in while the probe is on a live or floating circuit. This is a rule for the user, not a circuit.

## Per sheet

Jobs: user, read-back 2026-12-17. The rows only hand board rows to the sheet that has to meet them; a row without a number is one the sheet review answers by describing what the sheet does.

Every sheet states the current it takes from the cell while the head is off; the board total must stay within R-11.

### Battery
Job: take the cell and hand on VBAT, protected against a reversed cell and against an over-current.

| ID | Requirement | Min | Typ | Max | Unit | Condition | Priority | From |
|---|---|---|---|---|---|---|---|---|
| BAT-01 | A reversed cell causes no damage and draws no current | | | | | any length of time | must | R-14 |
| BAT-02 | VBAT carries the battery current of the whole head | | | | | every rail at its peak load together, cell at 3.0 V | must | R-02 to R-08 |
| BAT-03 | A short or overload on VBAT is safe for a bare cell | | | | | | must | R-01, R-15 |

### Latch and Lockout
Job: turn the board on and off from either button (PWR_ON), force it off when the cell is flat, and give the MCU the cell voltage divided by 2.

| ID | Requirement | Min | Typ | Max | Unit | Condition | Priority | From |
|---|---|---|---|---|---|---|---|---|
| LL-01 | Each press of ProbeControl's button or of the board's own button toggles PWR_ON | | | | | bus line as in Interfaces: 1 kΩ to ground pressed, open released | must | States |
| LL-02 | PWR_ON is off when a cell is fitted | | | | | | must | States |
| LL-03 | Cut-off without firmware | 2.955 | 3.0 | 3.045 | V | cell falling; off until a button press above 3.1 V | must | R-12 |
| LL-04 | CMN.VBAT1 is the cell voltage divided by 2 while on, 0 V while off | | 0.5 | | V/V | accuracy: open question | must | Interfaces |
| LL-05 | CMN.GPIO1 is neither loaded nor driven | | | | | | must | Interfaces |

### Pre-regulator
Job: make the two pre-regulated rails (VPOS_PRE positive, VNEG_PRE negative) from VBAT while PWR_ON is high, for the Post-regulator.

| ID | Requirement | Min | Typ | Max | Unit | Condition | Priority | From |
|---|---|---|---|---|---|---|---|---|
| PRE-01 | Delivers the Post-regulator's input current at the peak loads | | | | | R-04 and R-05 peaks together, cell at 3.0 V, 0–50 °C | must | R-02 to R-05 |

### Post-regulator
Job: regulate +5V0AMP and −5V0AMP from the pre-regulated rails while PWR_ON is high.

| ID | Requirement | Min | Typ | Max | Unit | Condition | Priority | From |
|---|---|---|---|---|---|---|---|---|
| POST-01 | +5V0AMP | 4.96 | 5.04 | | V | 0 to 186 mA, 0–50 °C | must | R-02, R-04 |
| POST-02 | −5V0AMP, magnitude | 4.87 | 5.02 | | V | 0 to 155 mA, 0–50 °C; survives 193 mA | must | R-03, R-05 |
| POST-03 | Ripple and noise on each rail | | | 1 | mV p-p | 20 MHz bandwidth | must | R-06 |
| POST-04 | Neither rail pulled to the wrong polarity | | | 0.5 | V | start-up, shut-down, other rail missing or shorted | must | R-16 |
| POST-05 | Both rails rise and fall together | | | | | | should | R-17 |
| POST-06 | Survives a short on either output, to ground or to the other rail | | | | | any length of time | must | R-15 |
| POST-07 | Nothing on the outputs while PWR_ON is low | | | | | | must | States |

### USB
Job: pass USB 2.0 data between J5 and the bus, protect the lines against ESD, and hand VBUS to the 3V3 sheet.

| ID | Requirement | Min | Typ | Max | Unit | Condition | Priority | From |
|---|---|---|---|---|---|---|---|---|
| USB-01 | A PC recognises the board as a USB 2.0 device and supplies VBUS | | | | | | must | Interfaces |
| USB-02 | D+, D−, CC1 and CC2 are protected against ESD at the connector | | | | | level: open question | must | Interfaces |

### 3V3
Job: make +3V3 from the cell while PWR_ON is high, or from VBUS whenever USB is plugged in, without ever connecting VBUS to the cell.

| ID | Requirement | Min | Typ | Max | Unit | Condition | Priority | From |
|---|---|---|---|---|---|---|---|---|
| V33-01 | +3V3 | 3.20 | 3.30 | 3.40 | V | 0 to 100 mA; cell 3.0 to 4.2 V, or VBUS 4.4 to 5.25 V; 0–50 °C | must | R-07, R-08 |
| V33-02 | Ripple on +3V3 | | | 10 | mV p-p | 20 MHz bandwidth | must | R-09 |
| V33-03 | No current from VBUS into the cell, and none from the cell into VBUS | | | | | every state of the table above | must | Interfaces |
| V33-04 | Survives a short on +3V3 | | | | | any length of time, on the cell or on USB | must | R-15 |

### Connectors
Job: carry the rails and signals to the bus connectors (J1, J2) and give every non-ground bus net a test tap.

| ID | Requirement | Min | Typ | Max | Unit | Condition | Priority | From |
|---|---|---|---|---|---|---|---|---|
| CN-01 | Bus pins as in the two tables under Interfaces | | | | | | must | Interfaces |
| CN-02 | A tap gives 20:1 into a 50 Ω scope input | | 20 | | :1 | | should | Interfaces |
| CN-03 | A tap with nothing plugged in does not disturb its net | | | | | | must | Interfaces |

## Open questions

The sheet reviews treat these as unknowns and do not guess.

| Item | Who answers | By when |
|---|---|---|
| Accuracy needed of the battery-sense voltage on CMN.VBAT1 (LL-04) | user | Gate B |
| ESD level required at the USB-C connector and on the button line (USB-02) | user | Gate B |
| A number for rail tracking (R-17), if one is wanted | user | Gate B |

## Accepted compromises / out of scope

- **±5 V regulator rating (accepted, user 2026-12-12, confirmed 2026-12-17):** the post-regulator (U4, TPS7A3901) is rated 150 mA per rail, and the peaks of R-04 and R-05 are above that. Decision: keep it for the first build and measure both rail currents at bring-up. The sheet review notes this and does not re-argue the choice of part; R-02 and R-03 still stand.
- **Out of scope:** PCB layout, mechanics, footprints; the other boards' own circuits.

# USB - black box (ProbePower, review 2026-12-16_a72bcf4, sheet as of 6701191)

First pass: the sheet as it stands, no fixes made (USB.SchDoc is unchanged since a72bcf4). The numbers are in `2-blackbox.csv`, one row per net in `ports.csv` (4 nets); this document shows where they come from. Part names: USB-C receptacle (J5), USB ESD clamp array (U5), VBUS bypass capacitor (C27), VBUS test point (TP7), CC pull-downs (R18 on CC1, R19 on CC2).

Sources: TPD4E1U06 and USB4110 datasheets by page. The USB 2.0, Type-C and Power Delivery specifications are not in the datasheet store; their numbers are from memory and marked "assumed".

## What the sheet does, seen from outside

- **Data:** CMN.USB_DP is the receptacle's D+ and CMN.USB_DM its D-, straight through. Nothing is in series and nothing pulls the lines up or down. Each line carries one channel of the ESD clamp array (U5) to GND: about 1 pF, ≤ 10 nA.
- **Power:** VBUS is the host's VBUS handed on unchanged: VBUS = host VBUS − I × 25 mΩ at most. The sheet adds 100 nF (C27) and a test point (TP7), and nothing else: no clamp, switch, fuse, ferrite or bleed.
- **Device marking:** 5.11 kΩ from each CC pin to GND (R18, R19) tells a Type-C host that a device is attached, so the host switches VBUS on. This works with the board unpowered. The CC nets do not leave the sheet.
- **Ground:** the cable's ground and the connector shell are tied straight to GND at the receptacle.
- **Draw per rail:** the sheet has no supply of its own. From VBUS it takes about 1 nA (C27 leakage, assumed). From the cell it takes nothing in any state: no net on the sheet is fed from the cell. Its share of R-11 is 0 µA.

## Nets

### CMN.USB_DP and CMN.USB_DM (bidirectional)

Pins here: D+ on J5 A6 and B6 and U5 pin 6; D- on J5 A7 and B7 and U5 pin 1.

| Quantity | Value | From |
|---|---|---|
| Passes without clamping | 0 to 5.5 V | recommended I/O voltage (TPD4E1U06 p.4); stand-off 5.5 V at 10 µA (p.5) |
| Clamp turns on | above 6.5 to 8.5 V at 1 mA; below about −0.7 V at 1 mA | breakdown (p.5); diode curve, Fig 5-5 (p.6) |
| Survives at J5 | ±15 kV contact, ±15 kV air (IEC 61000-4-2); 3 A, 45 W at 8/20 µs; 80 A EFT | p.4 |
| Residual behind the clamp, positive strike | about 21 V at 16 A, 32 V at 30 A | TLP curve Fig 5-1 (p.6), read from the graph |
| Residual behind the clamp, negative strike | about −9.5 V at 16 A, −14.5 V at 30 A | TLP curve Fig 5-2 (p.6), read from the graph |
| Clamp voltage, slow surge | 11 V at 1 A, 15 V at 3 A (8/20 µs) | p.5 |
| Dynamic resistance | 1.0 Ω line to GND, 0.6 Ω GND to line | p.5 |
| Shunt capacitance | 0.8 pF typ, 1.0 pF max at 2.5 V; about 1.15 pF typ at 0 V; plus two J5 contacts (not given) | p.5; Fig 5-7 (p.7) |
| Mismatch between the two lines | 0.025 pF typ, 0.07 pF max | p.5 |
| Leakage | ≤ 10 nA at 2.5 V | p.5 |
| Series resistance | ≤ 50 mΩ, one receptacle contact | USB4110 p.1 |
| Bandwidth of the clamp | flat to 1 GHz, −3 dB at about 3 GHz in 50 Ω | Fig 7-2 (p.11) |

For reference, the IEC 61000-4-2 contact waveform at 8 kV is 30 A at the first peak and 16 A after 30 ns (assumed, from the standard). TI's own 8 kV capture (Fig 5-3, p.6) shows a spike of about 150 V for under a nanosecond, then about 20 V for some tens of nanoseconds.

The series impedance this sheet adds between the receptacle and the bus is zero. Whatever is on the far side of the bus sees the residual voltages above directly, and sees VBUS if a damaged cable shorts a data line to it.

### VBUS (power out, to the 3V3 sheet)

Pins here: J5 A4/B9 and A9/B4, C27 pin 1, TP7.

| Quantity | Value | From |
|---|---|---|
| Level | the host's, less the drop below. 4.4 V at the least is taken from the requirement (assumed); the most is 5.5 V by Type-C vSafe5V (assumed), against 5.25 V in the requirement: US-03 | not set by this sheet |
| Drop across the receptacle | I × (50 mΩ / 4 + 50 mΩ / 4) = 2.5 mV at 0.1 A, 12.5 mV at 0.5 A | USB4110 p.1: 50 mΩ max per contact after test; four VBUS and four GND contacts in parallel |
| Current it can pass | 5 A on the VBUS pins together | USB4110 p.1 |
| Current the host allows | 0.1 A until the device is configured, 0.5 A after | USB 2.0, assumed |
| Capacitance on the net | 100 nF nominal; 76.5 to 126.5 nF over ±10 % and ±15 % (X7R), before DC-bias loss at 5 V, which is unknown | library row for C27 |
| Survives | 48 V (J5), 50 V (C27) | USB4110 p.1; library row |
| Leakage of this sheet | about 1 nA | C27 insulation resistance, assumed 500 MΩ·µF |

**Hot-plug.** With an A-to-C cable VBUS is live when the plug goes in; with a C-to-C cable the host switches it on after it sees the pull-down. A step from a cable into ceramic capacitance rings. The peak is V × (1 + e^(−πζ/√(1−ζ²))) with ζ = R / (2 √(L/C)), and can never pass 2 × V: 10.5 V at 5.25 V, 11.0 V at 5.5 V.

Estimate for a 1 m cable, L = 0.6 µH and loop R = 0.3 to 0.6 Ω (both assumed), at 5.25 V:

| Total capacitance on VBUS | √(L/C) | ζ | Peak | Rings at |
|---|---|---|---|---|
| 0.1 µF (C27 alone) | 2.45 Ω | 0.06 to 0.12 | 8.8 to 9.6 V | 650 kHz |
| 1.1 µF | 0.74 Ω | 0.20 to 0.41 | 6.6 to 8.0 V | 196 kHz |
| 2.3 µF | 0.51 Ω | 0.29 to 0.59 | 5.8 to 7.3 V | 135 kHz |
| 4.8 µF | 0.35 Ω | 0.42 to 0.85 | 5.3 to 6.5 V | 94 kHz |
| 10.1 µF | 0.24 Ω | 0.62 to 1.23 | 5.25 to 5.7 V | 65 kHz |

The capacitance to use is what the capacitors really have at 5 V bias, not their marked value.

**ESD on VBUS.** Nothing clamps it. A discharge shares its charge with the capacitance on the net: the rise is V × 150 pF / (C + 150 pF).

| Total capacitance on VBUS | Rise at 8 kV | Rise at 15 kV |
|---|---|---|
| 76.5 nF (C27 at its least) | 15.7 V | 29.4 V |
| 100 nF (C27 nominal) | 12.0 V | 22.5 V |
| 1.1 µF | 1.1 V | 2.0 V |
| 10.1 µF | 0.12 V | 0.22 V |

**Unplugged.** VBUS is open at the receptacle. The sheet has no bleed resistor, so C27 keeps its charge until the consumer drains it, and anything the consumer leaks into VBUS appears on the receptacle's VBUS contacts.

### GND

Pins here: J5 A1/B12, A12/B1 and the shell (pin 0), U5 pin 2, C27 pin 2, R18 pin 2, R19 pin 2.

- The USB cable's ground and shield are joined to board GND at the receptacle with no impedance and no isolation. With a PC at the other end, board GND is at the PC's ground. This is so whenever a cable is plugged in, with the board powered or not.
- Currents this sheet puts into GND: the VBUS return (equal to what the 3V3 sheet draws from VBUS; J5 GND pins rated 6.25 A together, USB4110 p.1), up to 0.38 mA through each CC pull-down (1.939 V / 5.174 kΩ), and ESD current at U5 pin 2 and at the shell (about 30 A peak at 8 kV, assumed from IEC 61000-4-2).
- Contact resistance of the ground path: ≤ 12.5 mΩ (four contacts of 50 mΩ in parallel, USB4110 p.1).

### Nets that stay on the sheet

CC1 and CC2 do not leave the sheet, so they have no row. For the board's edge at the receptacle: each presents 5.046 to 5.174 kΩ to GND (5.11 kΩ 1 %, TCR ±100 ppm/K assumed, 0 to 50 °C), and sits at 0.32 to 1.94 V depending on the current the host advertises. Neither has an ESD clamp (US-01). SBU1 and SBU2 are open.

## Assumptions about the neighbours

- **3V3 sheet (VBUS):**
  - It is the only load on VBUS.
  - It brings the total VBUS capacitance to between 1 and 10 µF (USB 2.0 device limit, assumed) and limits its own inrush.
  - It survives the hot-plug peak that its capacitance gives in the table above, VBUS up to 5.5 V, and the ESD rise.
  - It never drives VBUS, and leaks nothing into it that matters on an open receptacle.
  - It discharges VBUS after unplugging if anything depends on VBUS falling.
- **Bus side of D+ and D- (the Connectors sheet, then the MCU on ProbeControl):**
  - The MCU end supplies the D+ pull-up and any series termination.
  - It tolerates the ESD residual and a short to VBUS with no series impedance from this sheet.
  - Whatever else hangs on the two bus nets keeps the total capacitance within the USB budget (of the order of 10 pF per line with the transceiver for high speed, assumed); this sheet uses about 1 pF plus the receptacle.
- **Host:** a USB 2.0 host or a Type-C host port. It supplies 5 V only (the board never negotiates a higher voltage, having only pull-downs on CC).
- **Ground:** board GND may be tied to the PC's ground whenever USB is plugged in.

## Against the requirements

| Requirement | What this sheet achieves | Margin |
|---|---|---|
| USB-01: a PC recognises the board as a USB 2.0 device and supplies VBUS | Rd of 5.046 to 5.174 kΩ on each CC pin separately, against 4.59 to 5.61 kΩ (assumed from the Type-C spec). D+ and D- reach the bus with about 1 pF and ≤ 50 mΩ added. Recognition itself needs the MCU's pull-up on D+, which is not on this sheet | 9.9 % below, 7.8 % above on Rd |
| USB-02: D+, D-, CC1 and CC2 protected against ESD at the connector (level open) | D+ and D-: clamped by U5, rated ±15 kV contact and air, residual about 21 V at 16 A. CC1 and CC2: not protected (US-01) | D+ and D-: 7 kV above the 8 kV contact level of IEC 61000-4-2 level 4. CC1, CC2: not met |
| Interfaces: D+ and D- pass straight through to the bus | yes, nothing in series | |
| Interfaces: CC1 and CC2 present the board as a device | yes, one pull-down each | |
| Interfaces: VBUS (4.4 to 5.25 V) powers +3V3 only | on this sheet VBUS reaches only C27, TP7 and the port; ports.csv names the 3V3 sheet as the only other sheet. The level is the host's: up to 5.5 V is possible (US-03) | none at the top if the host is at 5.5 V |
| Interfaces: VBUS never reaches the cell | no net of this sheet is fed from or leads to the cell | |
| States: USB ground is the probe's ground | cable ground and shell tied straight to GND | |
| R-11 (share): cell drain with the head off | 0 µA | |
| R-13: 0 to 50 °C | J5 −40 to 85 °C (USB4110 p.1), U5 −40 to 125 °C (TPD4E1U06 p.4) | 35 K |

## Unknowns

- **Capacitance of the receptacle (J5) on D+ and D-:** the GCT drawing gives none. The `capacitance_on_net` and `impedance` cells of the two data rows carry a "?" for it.
- **DC-bias loss of C27 at 5 V:** the capacitor's datasheet is not in the store. The `capacitance_on_net` cell of the VBUS row gives 76.5 nF as the least before that loss.
- **Cable inductance and resistance:** the hot-plug figures use assumed values for a 1 m cable. The 2 × V bound does not depend on them.
- **USB specification values:** from memory, marked "assumed" in the `source` column.

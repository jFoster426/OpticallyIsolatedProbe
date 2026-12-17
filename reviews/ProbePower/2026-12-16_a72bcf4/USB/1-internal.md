# USB - internal review (ProbePower, review 2026-12-16_a72bcf4)

Reviewed: 2026-12-17 | Sheet as of commit 6701191 (USB.SchDoc is unchanged since a72bcf4); after fixes: no fixes (first pass)

Inputs used: the input pack (pictures, parts, pins, nets, ports); USB.SchDoc itself (label and wire positions, part parameters); the datasheets TPD4E1U06 (text, and the graphs on p.1, 6, 7 and 11) and USB4110 (text and drawing); requirements.md (Board, Interfaces, States, USB, Open questions, Accepted compromises); the watch-list rows for USB (there are none); the component library tables (Components.csv of the DbLib, and library/LCSC_parts.csv in the repo) for part rows.

Not used: other sheets' folders, SchDocs and pictures, findings.md, 3-comparison.md, other sheets' black boxes, the Gate A notes, mechanical-checks.md.

Notes about this design in my context: no memory index and no project notes were loaded. Three things outside the reading limits passed through my context while I worked, and none was used:

- requirements.md was read whole, so the "Per sheet" rows of the other sheets were seen. They only hand board rows to sheets.
- A search of DESIGN.md for the path of the component library printed ten of its lines (45, 128-131, 158, 169, 174, 189, 230). They name parts chosen for other sheets, among them the 3.3 V regulator and the parts that OR the cell and VBUS. DESIGN.md is not an input of a sheet review. The two VBUS findings below (US-02, US-03) were worked out before that search, from this sheet and the USB standards alone, and they are left open on what the VBUS consumer tolerates. Nothing in this document or in the black box rests on those lines.
- The first lines of library/LCSC_parts.csv show sourcing notes for two resistors of other sheets.

Standards: the USB 2.0, USB Type-C and USB Power Delivery specifications are not in the datasheet store. Their numbers are quoted from memory and marked "spec, assumed". A verifier should check them against the documents.

## Job

The sheet is the board's USB-C port. It takes VBUS from the cable and hands it on to the 3V3 sheet, passes D+ and D- straight through to the bus for the MCU on ProbeControl, clamps ESD on D+ and D-, and marks the board as a USB device with a pull-down on each CC pin so that a Type-C host switches VBUS on. It also joins the cable's ground and the connector shell to board ground.

This matches the job in the requirements in all but one point: "protect the lines against ESD" is done for D+ and D- only, not for CC1 and CC2 (US-01).

Requirements that apply: USB-01, USB-02; Interfaces (USB-C J5; bus J1 pins 12 and 14); States (the two "USB plugged" rows; USB ground is the probe's ground); board rows R-11 (this sheet's share of the off-state drain), R-13, R-18, R-19. Open question: the ESD level of USB-02.

## Signal path

1. **USB-C receptacle (J5), GCT USB4110-GF-A:** 16-contact USB 2.0 Type-C receptacle. The two VBUS pads are tied together. D+ of both plug orientations (A6, B6) are tied, and so are D- (A7, B7). SBU1 and SBU2 are left open with no-ERC markers. The ground pads and the shell (pin 0) go to GND.
2. **CC pull-downs (R18 on CC1, R19 on CC2), 5.11 kΩ 1 % each to GND:** the Rd of a Type-C device. One resistor per CC pin, not shared.
3. **USB ESD clamp array (U5), TPD4E1U06DBVR:** pin 6 on D+, pin 1 on D-, pin 2 to GND. The other two channels (pins 3, 4) and NC (pin 5) are unconnected with no-ERC markers.
4. **D+ and D-** leave the sheet as CMN.USB_DP and CMN.USB_DM with nothing in series: no resistor, no choke, no pull-up or pull-down.
5. **VBUS:** VBUS bypass capacitor (C27, 100 nF 50 V X7R) to GND, VBUS test point (TP7), then the port VBUS. ports.csv names the 3V3 sheet as the only other sheet on this net.

There is no IC with a supply pin on the sheet, and no net fed from the cell.

## Pin table

| Part | Pin | Name | Net | Datasheet requires | OK | Ref |
|---|---|---|---|---|---|---|
| USB-C receptacle (J5) | A1/B12 | GND | GND | GND, mates first (USB4110 p.1) | ✓ | |
| USB-C receptacle (J5) | A12/B1 | GND | GND | GND, mates first (p.1); 6.25 A for the GND pins together | ✓ | |
| USB-C receptacle (J5) | A4/B9 | VBUS | VBUS | VBUS, mates first (p.1); 5 A for the VBUS pins together, 48 V DC | ✓ | |
| USB-C receptacle (J5) | A9/B4 | VBUS | VBUS | same | ✓ | |
| USB-C receptacle (J5) | A5 | CC1 | CC1 | CC1 (p.1), 1.25 A. A device puts Rd = 5.1 kΩ ±10 % to ground on each CC pin separately (spec, assumed) | ✓ for Rd (R18); no ESD clamp | US-01 |
| USB-C receptacle (J5) | B5 | CC2 | unnamed (PCB: NetJ5_B5) | CC2 (p.1); its own Rd | ✓ for Rd (R19); no ESD clamp; label off the wire | US-01, US-04 |
| USB-C receptacle (J5) | A6 | DP1 | CMN.USB_DP | Dp1 (p.1); tied to Dp2 so either plug orientation works | ✓ | |
| USB-C receptacle (J5) | B6 | DP2 | CMN.USB_DP | Dp2 (p.1) | ✓ | |
| USB-C receptacle (J5) | A7 | DN1 | CMN.USB_DM | Dn1 (p.1) | ✓ | |
| USB-C receptacle (J5) | B7 | DN2 | CMN.USB_DM | Dn2 (p.1) | ✓ | |
| USB-C receptacle (J5) | A8 | SBU1 | none, no-ERC marker | SBU1 (p.1); not used by USB 2.0 | ✓ | |
| USB-C receptacle (J5) | B8 | SBU2 | none, no-ERC marker | SBU2 (p.1); not used by USB 2.0 | ✓ | |
| USB-C receptacle (J5) | 0 | SH | GND | SHELL = GND in the pin table (p.1) | ✓ | |
| USB ESD clamp array (U5) | 1 | D1+ | CMN.USB_DM | ESD channel, "connect to data line as close to the connector as possible" (TPD4E1U06 p.3); 0 to 5.5 V (p.4) | ✓ | |
| USB ESD clamp array (U5) | 6 | D1- | CMN.USB_DP | same | ✓ | |
| USB ESD clamp array (U5) | 2 | GND | GND | "connect to ground" (p.3) | ✓ | |
| USB ESD clamp array (U5) | 3 | D2+ | none, no-ERC marker | spare ESD channel; nothing forbids leaving it open | allowed, but see finding | US-01 |
| USB ESD clamp array (U5) | 4 | D2- | none, no-ERC marker | spare ESD channel | allowed, but see finding | US-01 |
| USB ESD clamp array (U5) | 5 | NC | none, no-ERC marker | "can be left floating, grounded, or connected to VCC" (p.3) | ✓ | |

Symbol against the part:

- **USB-C receptacle (J5):** the 13 symbol pins and their names match the pin table of the GCT drawing (p.1), including the four shared pads (A1/B12, A4/B9, A9/B4, A12/B1). Footprint model GCT_USB4110-GF-A.
- **USB ESD clamp array (U5):** pin numbers match Figure 4-2, the DBV (SOT-23-6) pinout (p.3). The ordered part TPD4E1U06DBVR is the DBV package (p.14), and the footprint model is DBV0006A, the package drawing on p.18.
- **Channel names:** the channel called D1+ sits on D- and D1- on D+. The four channels are identical and may be used for any line (p.11, 7.2.2.1), so this is only a naming point.
- **PCB:** every pin has the same net on the PCB as on the sheet (pins.csv); none is "(not on PCB)".

Passives: VBUS bypass capacitor (C27) pin 1 VBUS, pin 2 GND. CC1 pull-down (R18) pin 1 CC1, pin 2 GND. CC2 pull-down (R19) pin 1 the unnamed CC2 net, pin 2 GND. VBUS test point (TP7) pin 1 VBUS.

Supplies and decoupling: none to check. U5 is passive and has no supply pin (p.11, 7.3).

## Values worked out again

Tolerances: R18 and R19 are 1 % thick film; TCR ±100 ppm/K is assumed (the resistor's datasheet is not in the store), which is ±0.25 % over 25 ± 25 K. Together ±1.25 %: 5.046 to 5.174 kΩ.

| Quantity | Formula and numbers | Result | Worst case (tolerance, 0-50 °C) | Requirement | OK |
|---|---|---|---|---|---|
| Rd on CC1 and on CC2 (R18, R19) | 5.11 kΩ × (1 ± 0.0125) | 5.11 kΩ | 5.046 to 5.174 kΩ | USB-01. Type-C device: 5.1 kΩ ±10 % = 4.59 to 5.61 kΩ (spec, assumed) | ✓ margin 9.9 % below, 7.8 % above |
| One Rd per CC pin | R18 only on CC1, R19 only on CC2 | separate | | a shared Rd is pulled low by a cable's Ra and the host then sees no device (spec, assumed) | ✓ |
| CC voltage, host with a current source | 80 µA ±20 %, 180 µA ±8 %, 330 µA ±8 % (spec, assumed) × Rd | 0.409, 0.920, 1.686 V | 0.323-0.497, 0.836-1.006, 1.532-1.844 V | host's "device present" windows 0.25-1.5, 0.45-1.5, 0.85-2.45 V (spec, assumed) | ✓ |
| CC voltage, host with a resistor to 4.75-5.5 V | V × Rd / (Rp + Rd); Rp = 56 kΩ ±20 %, 22 kΩ ±5 %, 10 kΩ ±5 % (spec, assumed) | 0.418, 0.943, 1.691 V | 0.332-0.569, 0.852-1.091, 1.542-1.939 V | same windows | ✓ |
| Power in each Rd | normal: 1.939² / 5174; CC shorted to VBUS at 5.5 V: 5.5² / 5046 | 0.73 mW; 6.0 mW | | 63 mW (0.063 W, library row) | ✓ |
| VBUS capacitance on this sheet (C27) | 100 nF ±10 %, X7R ±15 % | 100 nF | 76.5 to 126.5 nF, before the DC-bias loss of a 50 V part at 5 V (curve not in the store: ?) | a USB 2.0 device shows 1 to 10 µF on VBUS (spec, assumed); the rest must come from the consumer | see US-02 |
| VBUS drop across J5 | I × (50 mΩ / 4 + 50 mΩ / 4): four VBUS and four GND contacts in parallel, 50 mΩ max each after test (p.1) | 2.5 mV at 0.1 A, 12.5 mV at 0.5 A | | none | ✓ |
| Shunt capacitance on D+ and on D- | U5: 0.8 pF typ, 1.0 pF max at 2.5 V (p.5); about 1.15 pF typ at 0 V (Fig 5-7, p.7); plus two J5 contacts (not given in the drawing: ?) | about 1 pF plus J5 | | USB 2.0 high speed allows of the order of 10 pF per line with the transceiver (spec, assumed) | ✓ |
| Series resistance in D+ and in D- | one J5 contact per line | ≤ 50 mΩ | | none | ✓ |
| ESD residual on D+ and D- behind U5 | TLP curves, Fig 5-1 and 5-2 (p.6); 8/20 µs clamp (p.5) | about +21 V at 16 A, +32 V at 30 A; about -9.5 V at 16 A; 11 V at 1 A and 15 V at 3 A | dynamic resistance 1.0 Ω to GND, 0.6 Ω from GND (p.5) | USB-02, level open | stated, not judged |
| ESD on a CC pin | IEC 61000-4-2 network 150 pF / 330 Ω: V × 5110 / (330 + 5110) | 7.5 kV across R18 or R19 at 8 kV | nothing clamps it | USB-02 | ✗ US-01 |
| ESD on VBUS | charge sharing: V × 150 pF / (C + 150 pF) | +12.0 V at 8 kV, +22.5 V at 15 kV (C = 100 nF) | +15.7 V and +29.4 V with C27 at 76.5 nF | USB-02 does not name VBUS | see US-02 |
| VBUS peak at hot-plug | step into L-C: V × (1 + e^(-πζ/√(1-ζ²))), ζ = R / (2 √(L/C)); bound 2 × V | bound 10.5 V at 5.25 V, 11.0 V at 5.5 V | estimate 8.8 to 9.6 V with C27 alone (L = 0.6 µH, R = 0.3 to 0.6 Ω, assumed for a 1 m cable; √(L/C) = 2.45 Ω, ζ = 0.06 to 0.12, 650 kHz) | none | see US-02 |
| Current from the cell with the head off | no net on this sheet is fed from the cell (nets: VBUS, CMN.USB_DP, CMN.USB_DM, CC1, CC2, GND) | 0 µA | 0 µA | R-11, this sheet's share | ✓ |

## Ratings and states

| Part | State (normal, power-up, unpowered + input driven, overload...) | Sees | Limit (page) | OK |
|---|---|---|---|---|
| USB ESD clamp array (U5) | normal, D+ and D- signalling | 0 to 3.6 V (USB 2.0, spec, assumed) | 0 to 5.5 V recommended (p.4); leakage ≤ 10 nA at 2.5 V (p.5) | ✓ |
| USB ESD clamp array (U5) | fault: a data line shorted to VBUS in the cable | 5.25 V; 5.5 V from a Type-C host at its upper limit | stand-off 5.5 V at 10 µA; breakdown 6.5 V min at 1 mA (p.5) | ✓, no margin at 5.5 V |
| USB ESD clamp array (U5) | ESD on D+ or D- at J5 | 8 kV contact, 15 kV air (IEC 61000-4-2 level 4) | ±15 kV contact, ±15 kV air (p.4) | ✓ |
| USB ESD clamp array (U5) | board unpowered, host connected | lines at 0 V through the host's pull-downs | passive part, no supply (p.11) | ✓ |
| USB ESD clamp array (U5) | 0 to 50 °C | | -40 to 125 °C (p.4) | ✓ |
| VBUS bypass capacitor (C27) | normal | 5.25 V (5.5 V) | 50 V | ✓ |
| VBUS bypass capacitor (C27) | hot-plug | ≤ 11 V | 50 V | ✓ |
| VBUS bypass capacitor (C27) | ESD on VBUS, C27 the only capacitance | 5.5 + 15.7 = 21 V at 8 kV; 5.5 + 29.4 = 35 V at 15 kV | 50 V | ✓ |
| CC pull-downs (R18, R19) | normal | ≤ 1.94 V, 0.73 mW | 63 mW | ✓ |
| CC pull-downs (R18, R19) | CC shorted to VBUS, or VCONN on the unused CC pin | 5.5 V, 6.0 mW, 1.1 mA | 63 mW | ✓ |
| CC pull-downs (R18, R19) | ESD on CC1 or CC2 | up to 7.5 kV at 8 kV, until something flashes over | pulse rating not in the store: ? | ✗ US-01 |
| USB-C receptacle (J5) | VBUS current | what the 3V3 sheet draws; the host allows 0.1 A before configuration and 0.5 A after (USB 2.0, spec, assumed) | 5 A for the VBUS pins, 6.25 A for the GND pins (p.1) | ✓ |
| USB-C receptacle (J5) | VBUS voltage | ≤ 5.5 V | 48 V DC (p.1) | ✓ |
| USB-C receptacle (J5) | 0 to 50 °C | | -40 to 85 °C (p.1) | ✓ |

States of the board, as the requirements name them:

- **Off, cell fitted, no USB:** the sheet is dead. VBUS is open at J5 and held only by C27; nothing on the sheet discharges it or loads it. D+ and D- see the clamp's leakage only. Cell current 0.
- **USB plugged (head off, no cell, or head on):** VBUS appears once the host sees Rd (a Type-C host), or at once (a Type-A host with an A-to-C cable). The sheet does not switch, limit or filter it beyond C27. The cable's ground and shell are on board GND from the moment the shell touches.
- **Rails in any order, reset codes:** nothing on the sheet has a supply or a logic state.
- **Board unpowered with the data lines driven from the bus side:** the clamp is to GND only. There is no diode from D+ or D- to VBUS or to any rail, so the lines cannot back-feed anything on this sheet.

## Dynamics

No amplifier, regulator or clocked part on the sheet.

- **Data lines:** U5 is flat to 1 GHz and 3 dB down at about 3 GHz in 50 Ω (Fig 7-2, p.11). TI's design example is USB 2.0 at 240 MHz (Table 7-1, p.11). The match between the two lines is 0.025 pF typ, 0.07 pF max (p.5). The sheet adds no series resistance or filter, so it sets no corner of its own. Trace impedance and the stub where the two D+ pads and the two D- pads join are layout, which is out of scope.
- **VBUS:** the only reactive part is C27. Its behaviour at hot-plug and under ESD is worked out above and in US-02.

## Notes and names checked

There is no free text on the sheet. Names:

| Text on the sheet | What the parts give | OK |
|---|---|---|
| Net label VBUS | on both VBUS pads of J5 (p.1) | ✓ |
| Net label CC1 | on J5 pin A5 = CC1 (p.1) | ✓ |
| Net label CC2 | meant for J5 pin B5 = CC2 (p.1), but not attached to the wire | ✗ US-04 |
| Net labels and ports CMN.USB_DP, CMN.USB_DM | on Dp1 + Dp2 (A6, B6) and Dn1 + Dn2 (A7, B7) (p.1) | ✓ |
| U5 description "0.8pF Unidirectional 5.5V Standoff 6.5V Breakdown SOT-23-6" | 0.8 pF typ, stand-off 5.5 V, breakdown 6.5 V min (p.5), SOT-23 (p.1) | ✓ |
| J5 description "24 (16+8 Dummy) Position" | 16 contacts in the pin table (p.1) | ✓ |
| Port VBUS drawn as an output | VBUS leaves this sheet as a supply | ✓ |

## Omit/DNP parts

| Part | Effect of leaving it out | OK |
|---|---|---|
| none | no part on the sheet is marked Omit (parts.csv) | ✓ |

## Test access

| Function | Where to measure | OK |
|---|---|---|
| VBUS present and its level | VBUS test point (TP7) | ✓ |
| CC voltage (which current the host advertises) | pads of the CC pull-downs (R18, R19), 0402 | possible, no test point |
| D+ and D- | nothing on this sheet; the requirements put a tap on every bus net on the Connectors sheet | not judged here |
| ESD clamp fitted and the right way round | diode test from D+ and D- to GND at J5: about 0.7 V one way (Fig 5-5, p.6) | ✓ |

## Watch-list items

| Item | Result |
|---|---|
| none | the watch list has no rows for this sheet |

## Findings

| ID | Stage | Sheet | Part(s) | Type | Sev | Finding | Evidence | Proposed fix | Status | Decision | Commit |
|---|---|---|---|---|---|---|---|---|---|---|---|
| US-01 | internal | USB | USB ESD clamp array (U5) pins 3 and 4; CC pull-downs (R18, R19); USB-C receptacle (J5) pins A5 and B5 | bug | B | CC1 and CC2 have no ESD protection, although USB-02 requires it. Each goes from the receptacle only to its 5.11 kΩ pull-down, while two channels of the clamp array are left unconnected. | requirements.md USB-02: "D+, D-, CC1 and CC2 are protected against ESD at the connector" (must). pins.csv: net CC1 = J5.A5 and R18.1 only; net NetJ5_B5 (CC2) = J5.B5 and R19.1 only; U5.3 (D2+) and U5.4 (D2-) have no net and a no-ERC marker. Stress without a clamp: the IEC 61000-4-2 network (150 pF, 330 Ω) at 8 kV puts 8000 × 5110 / (330 + 5110) = 7.5 kV across an 0402 resistor; its pulse rating is not in the datasheet store. A pull-down that opens, or shifts by a large factor, stops a Type-C host from switching VBUS on in that plug orientation (USB-01); a smaller shift takes it out of the 5.1 kΩ ±10 % the standard asks (spec, assumed). TPD4E1U06 p.11: the four channels are identical and each supports 0 to 5.5 V; p.5: leakage ≤ 10 nA, 1.0 pF max. | USB sheet: wire U5 pin 3 (D2+) to CC1 and U5 pin 4 (D2-) to the CC2 wire (J5 pin B5 to R19 pin 1), and delete the no-ERC markers on those two pins. No new part. CC stays at ≤ 1.94 V in normal use and ≤ 5.5 V if shorted to VBUS, inside the clamp's 5.5 V stand-off. Its leakage moves the CC voltage by ≤ 10 nA × 5.11 kΩ = 51 µV. | open | | |
| US-02 | internal | USB | VBUS bypass capacitor (C27); USB-C receptacle (J5) VBUS pins | risk | C | VBUS leaves the sheet with 100 nF on it and nothing else: no clamp, no damping, no bulk capacitance, no series part. Hot-plug can ring it to nearly twice its level, an ESD strike on VBUS lifts it by 12 V per 8 kV, and 100 nF is a tenth of the least capacitance USB 2.0 asks of a device. All three are left to the VBUS consumer on the 3V3 sheet, so its capacitance and absolute maximum decide whether this is harmless or damaging. | pins.csv: net VBUS = J5.A4/B9, J5.A9/B4, C27.1, TP7.1 and the port, nothing else. Hot-plug: a step into an undamped L-C peaks at up to 2 × V = 10.5 V at 5.25 V (11 V at 5.5 V). Estimate with a 1 m cable (L = 0.6 µH, loop R = 0.3 to 0.6 Ω, both assumed): peak = V × (1 + e^(-πζ/√(1-ζ²))) with ζ = R / (2 √(L/C)). C = 0.1 µF: ζ = 0.06 to 0.12, peak 8.8 to 9.6 V. C = 1.1 µF: 6.6 to 8.0 V. C = 4.8 µF: 5.3 to 6.5 V. C = 10.1 µF: 5.25 to 5.7 V. ESD: ΔV = V × 150 pF / (C + 150 pF) = 12.0 V at 8 kV on 100 nF, 15.7 V with C27 at 76.5 nF (-10 % and -15 %), 1.1 V on 1.1 µF. USB 2.0 Table 7-7: a device shows 1 to 10 µF on VBUS (spec, assumed). C27 itself is rated 50 V and is safe. | No change on this sheet now. Settle it at the comparison from the 3V3 sheet's VBUS capacitance and the absolute maximum of what it connects to VBUS, using the figures in the Evidence cell. If a clamp at J5 is then wanted: a unidirectional TVS from VBUS to GND beside J5, Littelfuse SMF6.0A (SOD-123FL, 6.0 V stand-off). It is not in the library (new row and footprint), and its datasheet is not in the store and must be read first. The library's 5 V part ("DIODE,TVS,5.0V,SOD882", ESDSLC5V0LB-TP) has a 5.0 V working voltage, below the VBUS maximum, so it does not fit. | open | | |
| US-03 | internal | USB | USB-C receptacle (J5) VBUS pins | question | C | The requirements give VBUS as 4.4 to 5.25 V. This sheet passes the host's VBUS on unchanged (it drops at most 13 mV at 0.5 A), and a USB Type-C host may hold VBUS as high as 5.5 V. Is 5.25 V meant as the limit the VBUS consumer is designed and checked for? | requirements.md, Interfaces: "VBUS (4.4 to 5.25 V) powers +3V3 only". USB Power Delivery and Type-C: vSafe5V is 4.75 V min, 5.5 V max; the USB 2.0 "VBUS Max Limit" change raised 5.25 V to 5.5 V (standards quoted from memory, not in the datasheet store). Drop on this sheet: 0.5 A × (12.5 mΩ + 12.5 mΩ) = 12.5 mV, from USB4110 p.1: contact resistance 50 mΩ max after test, four VBUS and four GND contacts in parallel. | No sheet change. Either the user confirms 5.25 V as the limit, or the VBUS maximum in requirements.md (Interfaces) becomes 5.5 V and the 3V3 sheet is checked at 5.5 V. | open | | |
| US-04 | internal | USB | CC2 pull-down (R19); USB-C receptacle (J5) pin B5 | bug | D | The net label CC2 is not attached to its wire. The net from J5 pin B5 to R19 has no name on the sheet and is called NetJ5_B5 on the PCB. Electrically nothing is wrong. | USB.SchDoc: net label "CC2" at (280, 490). The wire from J5 pin B5 runs (190, 640), (220, 640), (220, 490), (260, 490) and ends there; the next wire goes down from (260, 490) to R19 pin 1 at (260, 480). The label sits 20 units past the end of the wire. nets.csv: row "lbl:CC2" has pin_count 0. pins.csv: J5.B5 and R19.1 are on PCB net NetJ5_B5. | USB sheet: move the label "CC2" onto the wire, to (240, 490). If US-01 is fixed by extending that wire to U5 pin 4 at (420, 490), the wire then passes under the label at (280, 490) and this is fixed with it. The PCB net becomes CC2 at the next Update PCB. | open | | |
| US-05 | internal | USB | USB-C receptacle (J5); CC pull-downs (R18, R19) | note | D | The placed J5, R18 and R19 carry no LCSC part number; only their library rows do. A bill of materials made from the sheet lacks the number for three of the six parts, which R-18 (assembly by JLCPCB) needs. | USB.SchDoc part parameters: J5 has Vendor 1 = Digikey, 2073-USB4110-GF-A-1-ND; R18 and R19 have Vendor 1 = Digikey, 13-AC0402FR-075K11LCT-ND; none has an "LCSC Part Number" parameter. parts.csv: lcsc_source = library for J5 (C5143397), R18 and R19 (C274895), against "sheet" for U5 and C27. Components.csv rows "Conn,USB-C,SMD" and "RES,5k11,1%,0.063W,0402" end in C5143397 and C274895. | USB sheet, in Altium: Tools, Update From Libraries, for J5, R18 and R19, parameters only. That adds "LCSC Part Number" = C5143397 (J5) and C274895 (R18, R19). No netlist change. | open | | |
| US-06 | internal | USB | USB-C receptacle (J5) | note | D | The project's LCSC table says the receptacle (GCT USB4110-GF-A, LCSC C5143397) was out of stock at LCSC when the table was made. R-18 needs it buildable by JLCPCB. Stock was not checked again in this review. | library/LCSC_parts.csv, row "Conn,USB-C,SMD": GCT, USB4110-GF-A, J5, C5143397, match "exact", note "listed out of stock when checked". | No sheet change. Check the stock of C5143397 before ordering (part-stock skill). If it is still out, have JLCPCB source USB4110-GF-A globally, or consign it (DigiKey 2073-USB4110-GF-A-1-ND). | open | | |

Does a fix change an interface (a port, a power port or a net in ports.csv)?

| ID | Changes an interface | Why |
|---|---|---|
| US-01 | no | CC1 and CC2 are local nets; only U5's two spare pins and two markers change |
| US-02 | no | a clamp at J5 would be this sheet's own part on VBUS; the VBUS row of the black box would follow it. The remedy may instead lie on the 3V3 sheet, which is for the comparison |
| US-03 | no | no sheet change; a change to requirements.md |
| US-04 | no | a local net gets its name; the PCB net NetJ5_B5 is renamed CC2 |
| US-05 | no | parameters only |
| US-06 | no | no sheet change |

## Fixes made

| Finding | Change | Commit | Verified (netlist before/after) |
|---|---|---|---|
| none | first pass: no fixes | | |

## Blocked, and numbers that could not be obtained

- **USB standards:** not in the datasheet store. The values marked "spec, assumed" (Rd window, host currents and pull-ups, vSafe5V, the 1 to 10 µF device capacitance, the high-speed capacitance budget) are from memory.
- **CC pull-downs (R18, R19), Yageo AC0402:** no datasheet in the store (generic part). TCR is assumed ±100 ppm/K; the pulse and ESD rating is unknown.
- **VBUS bypass capacitor (C27), Murata GRM155R71H104KE14D:** no datasheet in the store. The DC-bias loss at 5 V is not included in the 76.5 nF minimum.
- **USB-C receptacle (J5):** the GCT drawing gives no contact capacitance or impedance, so J5's share of the capacitance on D+ and D- is unknown.
- **SMF6.0A (named in US-02):** not in the library and no datasheet in the store.

None of these stopped a check; they are the cells marked "?" or "assumed".

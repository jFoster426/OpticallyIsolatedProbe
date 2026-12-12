# Connectors - internal review (TCA, review 2026-12-11_bfa5fe6)

Reviewed: 2026-12-12 | Sheet as of commit bfa5fe6 (unchanged at f491712, the branch head when this review started); after fixes: edd4ea5 (CN-01 in c448b8d, CN-02/03 in edd4ea5)
Inputs used: input pack (`input/`), `New Prototype/TCA/Connectors.SchDoc` (port, note and parameter records), `Connectors.Harness`; datasheets BLM15PX471SN1D (Murata reference spec, 11 p.), HX PZ1.27-2x8P TP (Hanxia drawing, scanned, 1 p.), PM127-2-08-S-4.3 (family drawing PM127-2-N-S-4.3-XX, 1 p.), 61300211121 (Würth WR-PHD, 6 p.); requirements sections Board (R-01 to R-16), Interfaces, States and safety, Connectors, Open questions, Accepted compromises; watch-list rows for Connectors (1).
Not used: other sheets, findings.md, black boxes of other sheets, mechanical-checks.md, the Gate A notes.
Notes from memory: this window was started from another repository's folder (Probe_Power_Board), whose memory index loads automatically and holds short summaries of earlier TCA design work: the front-end topology, J1 pinning, laser part, test taps and earlier reviews. They were not used, and no memory topic file was opened. Every claim below comes from the inputs listed above. The MCU limits below are marked as assumptions. They are inferred from the pin names written on the sheet (PB3, PC4, PB14), not taken from memory.

Finding IDs use the prefix CN (Connectors). The pin table, values and ratings below describe the sheet at bfa5fe6, the evidence for the findings. The sheet after the fixes is described in "Fixes made" and in 2-blackbox.md.

## Job
The sheet connects the TCA to the head's board stack. Two 16-pin, 1.27 mm bus connector pairs carry every bus net straight through, pin N to pin N. One pair carries power and analog: header J2 and socket J5. The other carries digital: header J3 and socket J4. The TCA takes ±5V0AMP and COM from the bus. It hands five analog monitors to the head MCU's ADC, I2C4 to its two DACs, GPIO0 to the calibration relay driver and FIBER_RX to the MCU, each through a series ferrite bead. It also makes a 1 kHz probe-compensation output at J11 from GPIO1. The sheet holds no active parts.

Requirements that apply: Interfaces (bus J2/J5 and J3/J4, J11), R-10 (TCA rail currents pass through the bus pins), R-11 (0–50 °C), R-16 (JLC buildable), R-06/R-07 (the monitors feed calibration and auto-zero), States and safety (power-up in any order; the relay default depends on COIL at reset), watch-list row 1 (back-feeding into the MCU).

My reading matches the requirement's job ("the bus connections to ProbeControl, with filtering on the analog monitor lines, and the probe-compensation output J11"), with one qualification. The only "filtering" on the sheet is one series bead per line, with no capacitor (CN-03).

## Signal path
| Block | Parts | Path |
|---|---|---|
| Analog/power bus, pass-through | power/analog header (J2), power/analog socket (J5) | pins 1/3/5 +5V0AMP, 2/4/6 −5V0AMP, 7/8/16 COM, 10 +3V3, 12 CMN.VBAT, 9/11/13/15 CMN.AN0–AN3, 14 CMN.ADC1_SPR; J2 pin N = J5 pin N |
| Digital bus, pass-through | digital header (J3), digital socket (J4) | 1 CMN.FIBER_RX, 2 CMN.GPIO0, 3 CMN.FIBER_TX, 4 CMN.GPIO1, 5 CMN.AMP_EN, 6 CMN.I2C4_SCL, 8 CMN.I2C4_SDA, 9/11/13/15 SPI1 CS1/MISO/MOSI/SCK, 12/14 USB DP/DM, 7/10/16 COM; J3 pin N = J4 pin N |
| Monitor beads (TCA sheets → MCU ADC) | OFFSET bead (L5), LD_MON bead (L7), LD_TEMP bead (L8), LD_K_MON bead (L9), LD_BIAS_MON bead (L10) | OFFSET → CMN.AN0, LD_MON → AN1, LD_TEMP → AN2, LD_K_MON → AN3, LD_BIAS_MON → ADC1_SPR; OFFSET test point (TP9) on the TCA side of L5 |
| I2C beads | SDA bead (L3), SCL bead (L4) | CMN.I2C4_SDA/SCL ↔ I2C4_SDA/SCL (labels to Amp Bias, Calibration) |
| Relay drive bead | coil bead (L6) | CMN.GPIO0 → COIL (port to Switch) |
| Fibre data bead | FIBER_RX bead (L2) | FIBER_RX (port DIG, from Digital Receiver) → CMN.FIBER_RX |
| Probe-compensation output | series resistor (R64, 100 Ω 1 %), hold-low resistor (R65, 10 kΩ 5 %), comp header (J11, 2.54 mm) | CMN.GPIO1 → R64 → COMP → J11 pin 1; R65 COMP → COM; J11 pin 2 = COM |
| Not used on TCA (pass-through only) | (none) | +3V3, CMN.VBAT, CMN.FIBER_TX, CMN.AMP_EN, SPI1, USB |

## Pin table
The header and socket of each pair carry the same net on the same pin, so each row below covers both parts. Requirement per contact: ≤ 1.0 A, 20 mΩ max contact resistance, 500 V AC withstanding, −40 to +105 °C (HX PZ1.27 p.1; PM127 p.1). Pin numbering: the socket drawing marks the rows "1P" and "2P" (PM127 p.1), so the numbering zig-zags: odd pins in one row, even pins in the other, as on the symbol. The header drawing shows no numbers (HX p.1).

### Analog/power bus: header (J2) and socket (J5)
| Pin | Net | Load on TCA | Datasheet requires | OK |
|---|---|---|---|---|
| 1, 3, 5 | +5V0AMP | TCA draw ≈ 112 mA (R-10 estimate) over 3 pins = 37 mA/pin, plus any pass-through | ≤ 1.0 A per contact | ✓ |
| 2, 4, 6 | −5V0AMP | ≈ 79 mA over 3 pins = 26 mA/pin, plus pass-through | ≤ 1.0 A | ✓ |
| 7, 8, 16 | COM | rail return; net ≈ 33 mA from TCA (112 − 79) | ≤ 1.0 A | ✓ |
| 9 | CMN.AN0 | L5 → OFFSET | signal, µA | ✓ |
| 10 | +3V3 | not used on TCA | | ✓ |
| 11 | CMN.AN1 | L7 → LD_MON | signal | ✓ |
| 12 | CMN.VBAT | not used on TCA | | ✓ |
| 13 | CMN.AN2 | L8 → LD_TEMP | signal | ✓ |
| 14 | CMN.ADC1_SPR | L10 → LD_BIAS_MON | signal | ✓ |
| 15 | CMN.AN3 | L9 → LD_K_MON | signal | ✓ |

Adjacent contacts differ by at most 10 V (+5V0AMP opposite −5V0AMP), against 500 V AC withstanding ✓.

### Digital bus: header (J3) and socket (J4)
| Pin | Net | Use on TCA | Datasheet requires | OK |
|---|---|---|---|---|
| 1 | CMN.FIBER_RX | L2 ← FIBER_RX | ≤ 1.0 A | ✓ |
| 2 | CMN.GPIO0 | L6 → COIL | | ✓ |
| 3 | CMN.FIBER_TX | not used | | ✓ |
| 4 | CMN.GPIO1 | R64 → J11 | | ✓ |
| 5 | CMN.AMP_EN | not used | | ✓ |
| 6 | CMN.I2C4_SCL | L4 | | ✓ |
| 7, 10, 16 | COM | return | | ✓ |
| 8 | CMN.I2C4_SDA | L3 | | ✓ |
| 9, 11, 13, 15 | CMN.SPI1_CS1, _MISO, _MOSI, _SCK | not used | | ✓ |
| 12, 14 | CMN.USB_DP, _DM | not used; sit between COM pins 10 and 16 | | ✓ |

### Other parts
| Part | Pin | Net | Datasheet requires | OK | Ref |
|---|---|---|---|---|---|
| comp header (J11) | 1 | COMP | ≤ 3 A, 250 V AC working (61300211121 p.2) | ✓ | |
| comp header (J11) | 2 | COM | same | ✓ | |
| series resistor (R64) | 1 / 2 | CMN.GPIO1 / COMP | 0.063 W | ✗ in a J11 short | CN-01 |
| hold-low resistor (R65) | 1 / 2 | COM / COMP | 0.063 W; 1.1 mW used | ✓ | |
| beads L2–L10 | 1 / 2 | bus side / TCA side (each as in the signal-path table) | ≤ 1000 mA at 85 °C, DCR ≤ 0.20 Ω (0.22 Ω after test), 470 Ω ±25 % at 100 MHz (BLM15PX471 p.3) | ✓ | CN-02, CN-03 |
| OFFSET test point (TP9) | 1 | OFFSET | (none) | ✓ | |

Symbol against the part: the bead, R and J11 symbols are two-pin. The connector symbols use the zig-zag numbering of the socket drawing. Both connector datasheets are for the exact variant ordered: "HX PZ1.27-2x8P TP" is the drawing title. PM127-2-08-S-4.3 decodes as 2 rows, 08 pins per row, S = vertical SMD, 4.3 mm body, no "-P" suffix, so no locating posts (PM127 p.1 ordering code). Whether the footprints place pin N of J2 over pin N of the mating part on the next board is a PCB check, not done here.

## Values worked out again
Assumptions, from nothing on this sheet:
- The head MCU's GPIO high level is V_OH = 3.3 V (+3V3 logic), with 0–50 Ω driver resistance.
- Its pin leakage is ≤ 1 µA.
- The capacitance at the far end of a bead (ADC pin plus trace) is about 10 pF.
- A clip lead plus the probe input is about 11 pF (1 pF from R-03 and 10 pF assumed for the lead).

| # | Quantity | Formula and numbers | Result | Worst case (tolerance, 0–50 °C) | Requirement | OK |
|---|---|---|---|---|---|---|
| 1 | COMP high level, J11 open | V_OH·R65/(R65+R64+R_drv) = 3.3·10 000/10 100 | 3.267 V | 3.3·9 500/9 651 = 3.248 V to 3.3·10 500/10 599 = 3.269 V, i.e. 0.984–0.991 × V_OH | Interfaces: "1 kHz probe-compensation output"; R-02 ±5 V FS | ✓ (65 % of FS) |
| 2 | COMP high level with one probe input on J11 (R-03: 1 MΩ to REF = COM) | R65∥1 MΩ = 9.90 kΩ → 3.3·9 901/10 051 | 3.251 V | −0.5 % vs open | | ✓ |
| 3 | J11 source resistance | (R64+R_drv) ∥ R65 | 99 Ω | 98–149 Ω | | ✓ |
| 4 | J11 edge | τ = 149 Ω × 11 pF = 1.6 ns; 10–90 % = 2.2 τ | 3.6 ns + the GPIO's own edge | | edge ≪ probe input time constant 1 MΩ × 1 pF = 1 µs ≪ half period 500 µs | ✓ |
| 5 | COMP while GPIO1 is high-Z (MCU reset) | R65 × I_leak = 10 kΩ × 1 µA | ≤ 10 mV | | note "R65 holds it low" | ✓ |
| 6 | GPIO1 current with J11 pin 1 shorted to pin 2 | V_OH/(R64+R_drv) | 3.3/99 = 33 mA | 3.3/151 = 22 mA to 33 mA | typical 3.3 V MCU pin absolute maximum 20–25 mA (assumed; MCU datasheet not in this window) | ✗ CN-01 |
| 7 | R64 power in that short | I²·R64 | GPIO1 held high: 0.110 W; toggling at 50 %: 0.055 W | with 50 Ω driver: 0.048 / 0.024 W | 0.063 W (RMCF0402, parts.csv) | ✗ static, CN-01 |
| 8 | DC error a bead adds to a monitor | DCR × I_leak = 0.22 Ω × 1 µA | 0.22 µV | | R-07 ±1 % FS | ✓ |
| 9 | Corner the bead forms with the far-end capacitance | 1/(2π · 470 Ω · 10 pF) | ≈ 34 MHz (rough: the bead is not a pure resistor) | 353–588 Ω at 100 MHz → 27–45 MHz | job: "filtering on the analog monitor lines" | ? CN-03 |
| 10 | I2C low level shift from a bead | 3 mA (Fm sink, assumed) × 0.22 Ω | 0.7 mV | | | ✓ |
| 11 | FIBER_RX edge through a bead | ≤ 588 Ω × 10 pF | τ ≤ 6 ns | | 1 Mbit/s (Interfaces): 1 µs bit | ✓ |
| 12 | Rail current per contact (TCA only) | +5V0AMP 112 mA / 3; −5V0AMP 79 mA / 3 | 37 mA; 26 mA | | 1.0 A per contact | ✓ (≈ 3 A per rail left for pass-through, no derating stated) |
| 13 | Rail drop across a mated pair | 112 mA × (2 × 20 mΩ)/3 | 1.5 mV | | | ✓ |

No value on this sheet sets an accuracy, gain or frequency of the signal chain. The beads' DC error is negligible against R-06/R-07.

## Ratings and states
| Part | State | Sees | Limit (page) | OK |
|---|---|---|---|---|
| bus connectors (J2–J5) | normal | ≤ 10 V between adjacent contacts, ≤ 37 mA per contact from TCA | 500 V AC, 1.0 A (HX p.1, PM127 p.1) | ✓ |
| comp header (J11) | normal, short | 3.3 V, ≤ 33 mA | 250 V AC, 3 A (61300211121 p.2) | ✓ |
| beads (L2–L10) | normal | mA-level signals; COIL current set by Switch (assumed < 100 mA) | 1000 mA at 85 °C, 600 mA at 125 °C (p.3) | ✓ |
| series resistor (R64) | J11 shorted, GPIO1 high | up to 0.110 W | 0.063 W | ✗ CN-01 |
| head MCU GPIO1 (off-sheet) | J11 shorted | 22–33 mA | 20–25 mA typical (assumed) | ✗ CN-01 |
| head MCU pins ↔ TCA nets | MCU unpowered with TCA powered, or the reverse; rails in any order | series impedance added here: ≤ 0.22 Ω (beads), 100 Ω (GPIO1) | MCU injection limit (off-sheet) | ? CN-02 |
| COMP | power-up, MCU in reset | GPIO1 high-Z, R65 holds COMP at ≤ 10 mV | | ✓ |
| COIL | power-up, MCU in reset | GPIO0 high-Z; no pull-down on this sheet, so COIL floats unless Switch holds its driver off | States: K1 unpowered selects the probe input | passed to the black box (Switch must hold off) |
| any | rails in any order | no active parts on this sheet | | ✓ |

## Dynamics
The sheet has no amplifiers, so no stability check applies. The 300 MHz signal path does not pass through the sheet, so it takes no share of R-13 or R-14 directly. Two dynamic effects reach other sheets and go into the black box:
- **Monitor lines** (OFFSET, LD_MON, LD_TEMP, LD_K_MON, LD_BIAS_MON): DC to roughly 30 MHz pass essentially unattenuated. Above that the bead's 353–588 Ω (at 100 MHz) isolates the TCA node from the bus wiring and the ADC pin. The datasheet gives impedance only at 100 MHz (p.3), with no curve, so the corner is approximate. The ADC's sampling-charge kicks and any noise coupled onto the bus lines reach the TCA nodes through the bead, with nothing on this sheet to absorb them.
- **Digital lines** (I2C, FIBER_RX, COIL): the bead adds up to about 6 ns of edge time (row 11), which is harmless at 400 kHz I2C and 1 Mbit/s fibre data. The bead is a power-line type ("For DC power line", p.3). Ringing with line capacitance cannot be judged without the impedance curve. It is not a finding.

## Notes and names checked
| Text on the sheet | What the parts give | OK |
|---|---|---|
| "2026-12-10: L9 and L10 take the laser monitors to CMN.AN3 and CMN.ADC1_SPR (ProbeControl PC4 and PB14)." | LD_K_MON bead (L9): LD_K_MON ↔ CMN.AN3; LD_BIAS_MON bead (L10): LD_BIAS_MON ↔ CMN.ADC1_SPR. PC4/PB14 is ProbeControl's, not checkable here | ✓ |
| "J11 is a probe-compensation output: firmware toggles CMN.GPIO1 (ProbeControl PB3) at 1 kHz; R65 holds it low." | GPIO1 → R64 → J11 pin 1, R65 to COM (rows 1, 5). 1 kHz and PB3 are firmware/ProbeControl, not checkable | ✓ |
| "Clip one input lead to J11 pin 1, the other lead and REF to pin 2." | J11 pin 2 = COM = REF (Interfaces: J1 pin 2 REF = head COM). A 0 → 3.25 V step is within R-02 ±5 V | ✓ |
| "TP9 is OFFSET = 2.0 V + U6 out / 3." | TP9 is on OFFSET ✓. The transfer is made on Front End and cannot be checked here. It goes into the black box as "assumed (note)" | (not checkable here) |
| L2–L6 show "470R"; L7–L10 show the Value parameter "470" (their Comment "470R,0402" is hidden) | all nine are BLM15PX471SN1D, 470 Ω at 100 MHz | ✓ (inconsistent text only) |
| Port "DIG" on the net labelled FIBER_RX | the net has two names | ✗ CN-04 |
| Harness port "I2C" (Connectors.Harness: I2C = SDA, SCL) | no harness connector, wire or entry on the sheet; carries nothing | ✗ CN-04 |
| +5V0AMP, −5V0AMP, +3V3 | names only; no part on this sheet sets or loads them | ✓ |

## Omit/DNP parts
| Part | Effect of leaving it out | OK |
|---|---|---|
| (none) | No part on this sheet is marked Omit/DNP. | ✓ |

## Test access
| Function | How to verify | OK |
|---|---|---|
| bus pass-through | probe at the connector pads | ✓ |
| monitor lines | TP9 on OFFSET; the other four at their bead pads; also read by the MCU ADC | ✓ |
| probe-compensation output | J11 itself | ✓ |

## Watch-list items
| Item | Result |
|---|---|
| Check every TCA net that reaches the head MCU (I2C pulled up to +5V0AMP, AN0–AN3, ADC1_SPR, FIBER_RX, GPIO0, GPIO1) for back-feeding into whichever side is unpowered. | All of these nets cross this sheet. Between the MCU pin and the TCA circuit the sheet adds only a bead (≤ 0.22 Ω DC), or 100 Ω for GPIO1. It adds no clamp and no pull-up. Any back-feed current is therefore set by the source sheets' output impedance and level and by the MCU's clamps. No part here limits it. Recorded as CN-02 for the comparison stage, which can see both sides. |

## Findings
| ID | Stage | Sheet | Part(s) | Type | Sev | Finding | Evidence | Proposed fix | Status | Decision | Commit |
|---|---|---|---|---|---|---|---|---|---|---|---|
| CN-01 | internal | Connectors | probe-comp series resistor (R64), hold-low resistor (R65), comp header (J11) | risk | C | A short across J11 (pin 1 to pin 2, e.g. two clip leads touching) makes the head MCU's GPIO1 source 22–33 mA (3.3 V over 100 Ω plus 0–50 Ω driver). That exceeds the 20–25 mA per-pin absolute maximum typical of 3.3 V MCUs. If GPIO1 is left high, R64 dissipates up to 0.11 W against its 0.063 W rating. J11 is also a hand-touched pin that reaches the MCU through only 100 Ω, with no clamp. | rows 6–7 above; R64 RMCF0402 0.063 W (parts.csv); the MCU limit must be confirmed from the ProbeControl MCU datasheet (comparison) | R64 100R → 1k0 1 % 0402. The short current falls to ≤ 3.3 mA and 11 mW. COMP becomes 2.97–3.02 V, the source resistance ≈ 0.9 kΩ and the edge ≈ 23 ns into 11 pF, still ≪ the 1 µs input time constant. Optional: R65 10k → 100k to keep ≈ 3.27 V. Part-number change, needs the user's OK | fixed | fix, with R64 = 330 Ω instead of 1 kΩ (the middle option; user 2026-12-12) | c448b8d |
| CN-02 | internal | Connectors | monitor beads (L5, L7–L10), I2C beads (L3, L4), FIBER_RX bead (L2), coil bead (L6) | risk | C | Nothing on this sheet limits current between the TCA nets and the head MCU's pins when one side is unpowered (TCA powered with the MCU off, or the reverse, including rails coming up in any order). The beads add ≤ 0.22 Ω at DC, so any back-feed current is set only by the source sheets and the MCU's clamps. | watch-list row 1; BLM15PX471 p.3 (DCR); pins.csv | For the comparison stage: take each source's level and output impedance from its black box and the MCU's injection limit from its datasheet. If a limit is needed, the place is here: a series resistor per line (e.g. 1 kΩ in place of, or beside, L5, L7–L10 and L2), ideally together with CN-03 | fixed for the ADC lines and FIBER_RX; I2C (L3, L4) and COIL (L6) left to the comparison | fix (user 2026-12-12) | edd4ea5 |
| CN-03 | internal | Connectors | monitor beads (L5, L7–L10) | question | C | The "filtering on the analog monitor lines" (sheet job) is one series bead per line with no capacitor on this sheet: 470 Ω ±25 % at 100 MHz, ≤ 0.22 Ω at DC. It isolates at tens to hundreds of MHz but gives no low-pass below roughly 30 MHz, so it is not an anti-alias filter for the ADC. The ADC's sampling kicks also pass back onto OFFSET, LD_MON, LD_TEMP, LD_K_MON and LD_BIAS_MON unabsorbed. Is RF isolation the intent, or is an RC filter wanted? | parts.csv (no capacitor on the sheet); BLM15PX471 p.3; row 9 | If an RC filter is wanted: series R (shared with CN-02) plus a capacitor to COM on the bus side of each line, sized in the comparison from the source impedances and the ADC's sampling time | fixed | fix: an RC filter is wanted (user 2026-12-12) | edd4ea5 |
| CN-04 | internal | Connectors | (ports) | bug | D | Two ports do not match their wiring. The harness port "I2C" (harness type I2C = SDA, SCL in Connectors.Harness) has no harness connector or wire, so it carries nothing: I2C leaves through the I2C4_SDA/SCL labels. The port "DIG" sits on the net labelled FIBER_RX, which gives the net two names. | SchDoc port record IndexInSheet 30 (Name=I2C, HarnessType=I2C); ports.csv (port:I2C has no net or pins); Connectors.Harness | Delete the I2C harness port, rename DIG to FIBER_RX, and update the matching top-sheet entries. Both are port changes, so they are left to Gate B and not made in this window | open | | |
| CN-05 | internal | Connectors | beads (L2–L10), R64, R65, comp header (J11) | note | D | R-16: the placed parts carry no LCSC part number (parts.csv lcsc empty). Checked against the library rows: the bead row, the 10 kΩ 5 % row (R65) and the J11 row have none, so the JLC BOM is incomplete for them. The 100 Ω row (R64) has C106232 in the library; the placed part was simply never updated from it. The bead's datasheet was fetched from LCSC C333978. J11 is through-hole. | parts.csv; Components.csv rows; reviews/datasheets/index.csv (source URL) | Fill the LCSC column of the bead and J11 rows in the component library (not a sheet change), then run Altium's "Update Parameters From Database" so placed parts carry the values | open: R65, R80–R85 and C80–C84 now carry LCSC numbers; left are R64 (the 330 Ω row has none), the bead row (L3, L4, L6) and J11 | | |

## Proposed fixes (detail, 2026-12-12; decisions and commits in "Fixes made")
All parts below are existing rows of the component library. Each swap changes a part number, so each needs the user's OK. No port, power port or net name changes. COM gains five capacitor pins, and the five monitor nets and FIBER_RX change which part they reach on this sheet. The black box will show both.

Assumptions as in "Values worked out again", plus: the head MCU's ADC samples with C_s ≈ 10 pF, at up to 100 kS/s per channel; the five monitors are read as DC or slow values (≤ 1 kHz).

### CN-01: probe-compensation output
| Part | Now | Proposed | Library row (LCSC) |
|---|---|---|---|
| series resistor (R64) | 100 Ω 1 % RMCF0402FT100R | 1 kΩ 1 % CRCW04021K00FKED | RES,1k,1%,0.063W,0402 (C71623) |
| hold-low resistor (R65) | 10 kΩ 5 % RMCF0402JT10K0 (no LCSC) | 10 kΩ 1 % CRCW040210K0FKED (also closes CN-05 for R65) | RES,10k,1%,0.063W,0402 (C71617) |

| Quantity | Formula and numbers | Result |
|---|---|---|
| COMP high, J11 open | 3.3·10 000/(10 000+1 000+0…50); limits 3.3·9 900/10 960 and 3.3·10 100/11 090 | 3.00 V (2.98–3.01 V) |
| COMP high, one probe input on J11 | 3.3·9 901/10 951 | 2.98 V (60 % of R-02 FS) |
| Source resistance | (990–1 060 Ω) ∥ (9.9–10.1 kΩ) | 0.90–0.96 kΩ |
| Edge into 11 pF | 2.2 × 0.96 kΩ × 11 pF | 23 ns, ≪ the 1 µs input time constant |
| Short across J11 | 3.3 V / 990 Ω | ≤ 3.3 mA (was 22–33 mA) |
| R64 power, short, GPIO1 held high | 3.3² / 990 | 11 mW of 63 mW (was 110 mW) |

**Applied with R64 = 330 Ω** (row RES,330R,1%,0.063W,0402, YAGEO RC0402FR-07330RL, no LCSC number in the library). Recomputed: COMP high 3.3·10 000/10 330 = 3.195 V (3.18–3.20 V over tolerance), source resistance 316–369 Ω, edge 2.2 · 369 Ω · 11 pF = 8.9 ns (7.7 ns nominal), short across J11 ≤ 3.3 V/326.7 Ω = 10.1 mA, R64 in that short ≤ 33 mW of 63 mW.

Proposed-value effect (1 kΩ, not applied): the compensation square wave is about 3.0 V instead of 3.25 V, and no requirement sets its amplitude. R65 = 100 kΩ would restore about 3.27 V, but it is not proposed.

### CN-02 and CN-03: monitor lines and FIBER_RX
| Line | Now | Proposed |
|---|---|---|
| OFFSET → CMN.AN0 | bead (L5) | 1 kΩ 1 % (C71623) in place of L5, plus 10 nF X7R 25 V 0402 (GCM155R71E103KA37D, C126526) from CMN.AN0 to COM, placed near J2/J5 |
| LD_MON → CMN.AN1 | bead (L7) | the same: 1 kΩ in place of L7, 10 nF from CMN.AN1 to COM |
| LD_TEMP → CMN.AN2 | bead (L8) | the same, CMN.AN2 |
| LD_K_MON → CMN.AN3 | bead (L9) | the same, CMN.AN3 |
| LD_BIAS_MON → CMN.ADC1_SPR | bead (L10) | the same, CMN.ADC1_SPR |
| FIBER_RX → CMN.FIBER_RX | bead (L2) | 1 kΩ 1 % (C71623) in place of L2, no capacitor |
| I2C4 SDA/SCL | beads (L3, L4) | no change: the back-feed current here is set by the pull-ups on the I2C sheets, and the 5 V tolerance is an open question for the comparison |
| GPIO0 → COIL | bead (L6) | no change: the comparison checks that Switch holds its driver off while GPIO0 is high-Z. If it does not, add 100 kΩ from COIL to COM here |

The capacitor goes on the bus side, behind the resistor. There it is the ADC's charge reservoir, and the resistor keeps it off the source's output (no op-amp sees 10 nF directly).

| Quantity | Formula and numbers | Result |
|---|---|---|
| Corner, source impedance 0 | 1/(2π · 1 kΩ · 10 nF); C 8–11 nF with ±10 % and DC bias | 15.9 kHz (14.5–20 kHz); lower with the source's own resistance |
| Attenuation, bus noise ↔ TCA node | single pole above the corner | ≈ 36 dB at 1 MHz, > 60 dB at 100 MHz (the bead today: ≈ 0 dB below 30 MHz) |
| ADC charge kick, worst single sample | 10 pF / 10 nF × 3.3 V | 3.3 mV (0.1 % of 3.3 V), recovers with τ = 10 µs |
| DC error from repeated sampling | f_s · C_s · ΔV · 1 kΩ = 100 k · 10 p · 3.3 · 1 k | ≤ 3.3 mV at 100 kS/s, 0.33 mV at 10 kS/s; vs R-07 ±1 % FS ✓ |
| DC error from ADC leakage | 1 µA × 1 kΩ | ≤ 1 mV |
| Injection per pin, source at a ±5 V rail, MCU off or overdriven | (5 V − 0.6 V) / 1 kΩ | ≤ 4.4 mA (was limited only by the source); the MCU's limit is confirmed in the comparison |
| FIBER_RX edge | 2.2 × 1 kΩ × 10 pF | 22 ns, ≤ 2.2 % of a 1 Mbit/s bit ✓ |
| FIBER_RX injection, 5 V output into a 3.3 V pin | (5 − 3.3 − 0.6) V / 1 kΩ | 1.1 mA powered; ≤ 4.4 mA with the MCU off |

What the comparison stage must confirm for this fix:
- Each of the five TCA source nodes tolerates the new load: none at DC, about 1 kΩ to COM above about 16 kHz. Op-amp outputs will. The OFFSET node needs checking with Front End.
- The source resistances add to the 1 kΩ in the corner and the sampling error.
- No other board on the bus also drives the five CMN lines, since 10 nF now hangs on them.

Effect on requirements: R-07 is helped (aliasing and bus noise are filtered, at a DC error ≤ 0.1 % FS); the watch-list back-feed is bounded at ≤ 4.4 mA per pin; R-13/R-14 are unchanged unless OFFSET is a node of the fast path (comparison); R-16 is met for the new parts (all have LCSC numbers).

### CN-04: ports (Gate B, not this window)
- Delete the "I2C" harness port on Connectors and its sheet entry on the top sheet. First check on the top sheet what that entry is wired to.
- Rename the port "DIG" to FIBER_RX, and its top-sheet entry with it.
- The PCB net names are unchanged, so nothing changes on the PCB.

### CN-05: LCSC numbers
- R64 and R65 are covered by the CN-01 rows. L2, L5 and L7–L10 disappear with CN-02.
- Left: the bead row "Ferrite,470R@100MHz,0402" (L3, L4, L6). The datasheet was fetched from LCSC C333978; confirm on LCSC before entering it.
- Also left: the J11 row "Term,Header,2 Pin,Top,2.54mm". Look up an LCSC number, or use an equivalent 2.54 mm 1×2 header that has one.
- Then run Altium's "Update Parameters From Database" so that the sheet's parts carry the values. R64's old row already had C106232 in the library, yet the sheet instance shows none.

### Risks and board area of the proposed fixes
Footprint courtyards, measured from the library (`ComponentLibrary/Footprints`, layer 71): bead INDC1005X05N 1.90 × 1.00 mm (pads 0.64 × 0.57 at ±0.49 mm); resistor RESC1005X04N 2.20 × 0.95 mm (pads 0.65 × 0.80 at ±0.55 mm); capacitor CAPC1005X06N 2.50 × 1.10 mm (pads 0.60 × 0.85 at ±0.575 mm).

| Item | Added board area | Risks |
|---|---|---|
| CN-01 R64 1 kΩ, R65 10 kΩ 1 % | none (same RESC1005X04N footprint) | (1) J11's edge becomes ≈ 23 ns into 11 pF, so it carries little energy above ≈ 15 MHz. At 100 Ω the edge is set by the GPIO itself (its speed setting, not known here). If the C39/C41 trim for R-15 (CMRR at 100/300 MHz) is meant to be done on J11's square wave, 1 kΩ weakens it. Middle option: 330 Ω gives ≤ 10 mA into a short, 33 mW, an edge of ≈ 8–9 ns and 3.18 V. (2) The amplitude falls to ≈ 3.0 V; nothing in the requirements depends on it. |
| CN-02/03, five monitor beads → 1 kΩ | +0.19 mm² each (0.30 mm longer, 0.05 mm narrower), +1 mm² for five | (1) **New load on the five TCA source nodes**: none at DC, ≈ 1 kΩ to COM above ≈ 16 kHz. Today's load is the bead plus the bus wiring. Fine for op-amp outputs. If OFFSET is a node of the fast path, it must be checked against Front End before applying. (2) **Slower monitors**: firmware must wait ≥ 5·(1 kΩ + R_source)·10 nF (≥ 50 µs) after any change before reading. That matters only if a monitor drives fast laser protection (R-08). (3) A high-impedance source (e.g. a thermistor divider) lowers the corner further and its sampling error (f_s·C_s·ΔV·R_source) is unchanged: today the same error appears as incomplete settling. (4) The new pads sit 0.06 mm further out. Traces ending at the old pad centres still land on the new pads, but neighbours closer than 0.15 mm to the longer courtyard would need moving (PCB check). |
| CN-02/03, five 10 nF capacitors | 5 × 2.75 mm² courtyard + a COM via and a stub each: ≈ 16–18 mm², e.g. a 5.5 × 3.2 mm block near J2/J5 | (5) **Bus lines are shared**: the capacitors hang on CMN.AN0–AN3 and ADC1_SPR, which pass through to the rest of the stack. If any other board drives those lines, it now sees 10 nF (comparison). (6) Needs placement room and a COM via per capacitor close to the bus connector; whether that exists near J2/J5 is a PCB question not answered here. |
| CN-02 FIBER_RX bead (L2) → 1 kΩ | +0.19 mm² | (7) Edge ≈ 22 ns with 10 pF; if the far side is 30 pF, ≈ 66 ns. Fine at 1 Mbit/s, marginal at ≥ 10 Mbit/s. (8) If the receiver output is open-drain and the pull-up sits on the MCU side, the low level rises by V·1 kΩ/(R_pu + 1 kΩ): 0.3 V with 10 kΩ to 3.3 V. (9) A 1 kΩ-driven line picks up more crosstalk from the next bus pins (GPIO0 on J3 pin 2): ≈ 0.3 V for a few ns from a 5 ns edge through 0.5 pF, below the logic thresholds. |
| CN-04 port names | none | The top-sheet entries must change with the ports in one edit, and the netlist must be compared before and after. If the "I2C" entry is wired to a harness on the top sheet, look before deleting. |
| CN-05 LCSC numbers | none (a substitute J11 must keep the 2.54 mm 2-pin footprint) | A wrong C-number makes JLC place a wrong part: check each against MPN and package on LCSC. A substitute J11 may differ in pin length or housing height. |

Total area for all items: ≈ 17–19 mm² (five capacitors with vias, plus 1.1 mm² for six longer resistors). CN-01, CN-04 and CN-05 add none.

## Fixes made
| Finding | Change | Commit | Verified (netlist before/after) |
|---|---|---|---|
| CN-01 | Series resistor (R64) 100 Ω RMCF0402FT100R → 330 Ω 1 % RC0402FR-07330RL; hold-low resistor (R65) 10 kΩ 5 % RMCF0402JT10K0 → 10 kΩ 1 % CRCW040210K0FKED (LCSC C71617). Same places, UniqueIDs, symbols and footprint. | c448b8d | netlist identical before and after (34 nets); pins, graphics and model records unchanged; only part data changed |
| CN-02/03 | Beads L2, L5, L7, L8, L9, L10 → 1 kΩ 1 % CRCW04021K00FKED (C71623) as R80 (FIBER_RX), R81 (OFFSET), R82 (LD_MON), R83 (LD_TEMP), R84 (LD_K_MON), R85 (LD_BIAS_MON). Each keeps its bead's UniqueID, so Update PCB should change the footprint in place and keep the placement. New 10 nF X7R GCM155R71E103KA37D (C126526) C80–C84 from CMN.AN0, AN1, AN2, AN3, ADC1_SPR to COM, hung at the left end of each line (x = 1010). R64's input wire now starts at x = 1050 (label moved with it) to clear C84's COM text. The note "L9 and L10 take the laser monitors" now reads "R84 and R85 (were L9, L10)", and a dated note on the filters was added. Designators R80–R85 and C80–C84 leave a gap above the board's R71/C70 for the other review windows. | edd4ea5 | 13 nets changed, exactly the intended ones (bead pins → resistor pins of the same number, capacitor pin 1 on each CMN line, pin 2 on COM); the other 21 nets identical; other streams byte-identical; no duplicate UniqueID; reload-and-save byte-stable; drawing checked |

Still to do outside this window: Design » Update PCB in Altium (5 new capacitors to place near J2/J5; 6 footprints change from INDC1005X05N to RESC1005X04N in place), and the comparison-stage checks listed under the CN-02/03 proposal.

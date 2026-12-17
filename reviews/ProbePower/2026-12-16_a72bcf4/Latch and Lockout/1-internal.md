# Latch and Lockout - internal review (ProbePower, review 2026-12-16_a72bcf4)

Reviewed: 2026-12-17 | Sheet as of commit 6701191 (the SchDoc is unchanged since the review commit a72bcf4: `git diff --stat a72bcf4` is empty); after fixes: no fixes
Inputs used: input pack (pictures, parts.csv, pins.csv, nets.csv, ports.csv, datasheets.md); datasheets MAX16054 (9 pages), TPS3840 (pages 1 to 9, 17 to 30), NTE4153N (pages 1, 2, 4), PTS525 (pages 1, 2; the switch schematic read from the PDF page); requirements: Board, Interfaces, States and safety, Latch and Lockout (LL-01 to LL-05), Open questions, Accepted compromises; watch-list rows for this sheet: 0 (the list is empty); the sheet's own SchDoc (text, port, wire and parameter records, read only); the component library table (ComponentLibrary/Components.csv) and the repo's library/LCSC_parts.csv, only the rows of this sheet's parts and of parts a fix could use; LCSC product pages of four C-numbers on 2026-12-17.
Not used: other sheets, findings.md, black boxes of other sheets, the Gate A notes, mechanical-checks.md, DESIGN.md, the calculations folder. Notes from memory: none appeared in my context. One remark in library/LCSC_parts.csv (row of the supervisor, U2) mentions a part of another sheet; it was not used.

## Job

The sheet is the head's on/off switch. A push-button latch (U1), powered straight from the cell rail VBAT, toggles PWR_ON on every press of the board's own button (SW1) or of ProbeControl's button, which arrives on the bus line CMN.AMP_EN through a 0 Ω link (R23). A 3.0 V supervisor (U2) watches VBAT through a 10 ms filter and holds the latch cleared while the cell is flat, so the head goes off without firmware and stays off until a press with the cell recovered. A divider from PWR_ON gives the MCU half the cell voltage on CMN.VBAT1 while the head is on and 0 V while it is off. A transistor that could let firmware switch the head off (Q2, from CMN.GPIO1) is drawn but its series resistor (R5) is not fitted.

This agrees with the job in the requirements ("turn the board on and off from either button, force it off when the cell is flat, and give the MCU the cell voltage divided by 2").

Requirements that apply: LL-01, LL-02, LL-03, LL-04, LL-05; board rows R-01 (cell 3.0 to 4.2 V), R-11 (50 µA with the head off, this sheet's share), R-12 (cut-off), R-13 (0 to 50 °C), R-18, R-19; Interfaces J1 pins 4 and 5, J2 pin 12, test taps; States and safety (comes up off, each press toggles, a hung MCU cannot flatten the cell).

## Signal path

1. **Buttons to the latch input.** Board power button (SW1) from BTN_N to GND. Bus-button link (R23, 0 Ω) joins the bus line CMN.AMP_EN to BTN_N. BTN_N goes to the power latch (U1) pin 1, which has its own 32 to 100 kΩ pull-up to VBAT, a 50 ms debouncer and ±25 V, ±15 kV ESD tolerance.
2. **Latch.** Power latch (U1, MAX16054) on VBAT with its decoupling capacitor (C3, 100 nF). Every debounced falling edge on pin 1 toggles OUT (pin 5) = PWR_ON. CLEAR (pin 3) high forces OUT low. The inverted output (pin 4) is not used.
3. **Flat-cell lockout.** Supervisor supply filter (R4 10 kΩ, C5 1 µF) makes VBAT_SNS from VBAT. The 3.0 V cell supervisor (U2, TPS3840PH30, push-pull, active high) drives UVLO high when VBAT_SNS is below 3.0 V and low again 100 mV higher. UVLO is the latch's CLEAR.
4. **Firmware kill (not fitted).** CMN.GPIO1, kill series resistor (R5, Omit), gate pull-down (R6, 100 kΩ), kill transistor (Q2) with its drain on KILL_N = the supervisor's manual-reset input (U2 pin 4). With R5 out, the gate sits at 0 V and KILL_N is pulled up inside U2.
5. **Battery sense.** Battery-sense divider (R2 100 kΩ from PWR_ON, R3 100 kΩ to GND) with its filter capacitor (C4, 100 nF) gives CMN.VBAT1.
6. **Test access.** PWR_ON test point (TP2).

## Pin table

| Part | Pin | Name | Net | Datasheet requires | OK | Ref |
|---|---|---|---|---|---|---|
| power latch (U1) | 1 | IN | BTN_N | push-button from IN to GND; internal pull-up 32/63/100 kΩ to VCC; VIL 0.65 V, VIH 2.0 V at VCC 2.7 V and 2.5 V at 5 V; ±25 V range (MAX16054 p.2, p.3) | ✓ as long as the bus line is open when released | LK-03 |
| power latch (U1) | 2 | GND | GND | ground (p.3) | ✓ | |
| power latch (U1) | 3 | CLEAR | UVLO | high forces OUT low; VCLEAR_IL 0.7 V, VCLEAR_IH 2.0 V at VCC 2.7 V and 2.4 V at 5 V; ±1 µA; −0.3 to 6 V to GND, not tied to VCC (p.2, p.3). Driven push-pull by the supervisor (U2) | ✓ | |
| power latch (U1) | 4 | OUT (inverted) | not connected, no-ERC marker | CMOS output, may be left open (p.3) | ✓ | |
| power latch (U1) | 5 | OUT | PWR_ON | CMOS output; VOH ≥ VCC − 1.0 V at 0.4 mA, VOL ≤ 0.4 V at 1.6 mA; short to GND allowed for any time; −0.3 V to VCC + 0.3 V (p.2) | ✓ on this sheet (load 200 kΩ); the divider reads its level | LK-02 |
| power latch (U1) | 6 | VCC | VBAT | 2.7 to 5.5 V; abs max 6 V; 0.1 µF or more to GND in noisy surroundings (p.2, p.3). C3 100 nF is on the pin | ✓ | |
| 3.0 V cell supervisor (U2) | 1 | RESET (active high) | UVLO | push-pull; high when VDD is below VIT− or MR is low; VOH ≥ 0.8 × VDD at 2 mA, VOL ≤ 0.2 V at 2 mA (TPS3840 p.4, p.6) | ✓ | |
| 3.0 V cell supervisor (U2) | 2 | VDD | VBAT_SNS | supply and monitored input; 1.5 to 10 V, abs max 12 V; 0.1 to 1 µF at the pin (p.5, p.17). Fed through R4 10 kΩ with C5 1 µF on the pin | ✓, the 10 kΩ shifts the threshold by 3 to 9 mV | LK-01 |
| 3.0 V cell supervisor (U2) | 3 | GND | GND | ground (p.4) | ✓ | |
| 3.0 V cell supervisor (U2) | 4 | MR (active low) | KILL_N | low (≤ 0.6 V) asserts reset; internal 100 kΩ pull-up to VDD; may float; must not go above VDD (p.4, p.5, p.6). Only the kill transistor (Q2) drain is on it | ✓ | |
| 3.0 V cell supervisor (U2) | 5 | CT | not connected, no-ERC marker | open gives the shortest delay, 50 µs; keep stray capacitance under 5 pF (p.4, p.28) | ✓ | |
| kill transistor (Q2) | 1 | G | NetQ2_1 | VGS within ±6 V; VGS(th) 0.45 to 1.1 V (NTE4153N p.1, p.2). Held at 0 V by R6 100 kΩ; R5 not fitted | ✓ off | LK-04 |
| kill transistor (Q2) | 2 | S | GND | SC-89 pin 2 = source (p.1) | ✓ | |
| kill transistor (Q2) | 3 | D | KILL_N | SC-89 pin 3 = drain (p.1); VDS ≤ 20 V; sees ≤ 4.2 V | ✓ | |
| board power button (SW1) | 1, 2 | contact A (1 and 2 joined inside) | GND | PTS525 SM15 schematic: 1 and 2 are one terminal, 3 and 4 the other, the contact between them (PTS525 p.2 drawing) | ✓ | |
| board power button (SW1) | 3, 4 | contact B (3 and 4 joined inside) | BTN_N | as above; 15 V DC, 20 mA max (p.1); sees 4.2 V, 131 µA | ✓ | |

Symbol against the part: the four pinouts in pins.csv match the datasheets for the ordered packages (MAX16054AZT+T, 6-pin thin SOT23, p.1 and p.3; TPS3840PH30DBVR, SOT-23-5, p.4, and "PH30" is push-pull active-high 3.0 V with 0.100 V hysteresis, p.30; NTE4153NT1G, SC-89, p.1; PTS525 SM15, p.2).

Sourcing remark, not a finding: the supervisor (U2) has no LCSC number on the sheet or in the library row. library/LCSC_parts.csv already records this ("PH30 not stocked at LCSC/JLC: global sourcing or consign"), so R-18 rests on that for this part.

## Values worked out again

| Quantity | Formula and numbers | Result | Worst case (tolerance, 0–50 °C) | Requirement | OK |
|---|---|---|---|---|---|
| BTN_N level, ProbeControl's button pressed | VBAT × 1 kΩ / (1 kΩ + Rpu), Rpu = 32/63/100 kΩ (MAX16054 p.2) | 0.056 V at 3.6 V, 63 kΩ | max 4.2 × 1/33 = 0.127 V | VIL ≤ 0.65 V (p.2); LL-01 | ✓ margin 0.52 V |
| BTN_N level, SW1 pressed | contact ≤ 0.1 Ω (PTS525 p.1) × 131 µA | 0 V | 0 V | VIL ≤ 0.65 V | ✓ |
| BTN_N level, both released | pull-up to VBAT, line open | VBAT | VBAT | VIH 2.0 V at 2.7 V, 2.5 V at 5 V: 2.07 V at 3.0 V, 2.33 V at 4.2 V (interpolated) | ✓ if the line is open |
| Smallest load to ground that still reads released | Rpu,max × VIH / (VBAT − VIH) = 100 kΩ × 2.07 / (3.0 − 2.07) | 223 kΩ | 223 kΩ at 3.0 V; 125 kΩ at 4.2 V. Use ≥ 250 kΩ (≤ 9 µA of leakage) | LL-01: "open released" | see LK-03 |
| Largest load to ground that surely reads pressed | Rpu,min × VIL / (VBAT − VIL) = 32 kΩ × 0.65 / (4.2 − 0.65) | 5.86 kΩ | 5.86 kΩ at 4.2 V; 8.85 kΩ at 3.0 V | LL-01: 1 kΩ pressed | ✓ margin 5.8 times |
| Debounce against switch bounce | debounce 50 ms typ, 20 to 80 ms at 25 °C, 5 to 99 ms over −40 to 125 °C (MAX16054 p.2); SW1 bounce ≤ 10 ms (PTS525 p.1) | 50 ms | a press must last up to 99 ms to be sure | LL-01 | ✓ |
| Cut-off at U2 pin 2 (VBAT_SNS falling) | 3.0 V × (1 ± 1.5 %) (TPS3840 p.6) | 3.000 V | 2.955 to 3.045 V | LL-03: 2.955 / 3.0 / 3.045 V | ✓ at the pin |
| Drop across R4 | 10 kΩ × (IDD 0.3 typ, 0.7 max µA (p.6) + Q2 IDSS ≤ 0.1 µA through the MR pull-up (NTE4153N p.2) + C5 leakage ≤ 0.08 µA assumed) | 3 mV | 1 to 9 mV | | |
| Cut-off at this sheet's VBAT pin | VIT− + drop across R4 | 3.003 V | 2.956 to 3.054 V | LL-03: 2.955 / 3.0 / 3.045 V | max is 9 mV over: LK-01 |
| Release level (switch-on possible again) | VIT− + VHYS, VHYS 75/100/125 mV (p.6), + drop across R4 | 3.103 V | 3.031 to 3.179 V | LL-03: "a button press above 3.1 V", no tolerance given | see LK-01 |
| Lockout filter | τ = R4 × C5 = 10 kΩ × 1 µF; corner 1/(2π τ) | 10 ms, 16 Hz | about 5 to 11 ms (C5 ±10 % and DC bias at 3 to 4.2 V on a 10 V 0402 X7R, assumed: no datasheet) | none | ✓ |
| Delay from a VBAT step to PWR_ON low | τ × ln((V1 − V2)/(VIT− − V2)) + tP_HL 30 µs max (p.7) + CLEAR to OUT 0.2 µs (MAX16054 p.2); for 3.3 V to 2.8 V: 10 ms × ln(0.5/0.2) | 9.2 ms | 5 to 10 ms for that step | none | ✓ |
| Time after fitting a cell until a press can switch on | τ × ln(VBAT/(VBAT − VIT+)) + tSTRT ≤ 0.35 ms (p.7); 4.2 V: ln(4.2/1.1) = 1.34; 3.6 V: ln(3.6/0.5) = 1.97; 3.3 V: ln(3.3/0.2) = 2.80 | 13 ms, 20 ms, 28 ms | 32 ms at 3.3 V with VIT+ at 3.17 V; longer as the cell nears the release level | LL-02 | ✓ |
| CLEAR high level from the supervisor | U2 VOH ≥ 0.8 × VDD at 2 mA (p.6); the load is ≤ 1 µA, so about VDD; at the cut-off 0.8 × 2.955 | ≥ 2.36 V | ≥ 2.36 V; follows VBAT below that | VCLEAR_IH 2.0 V at 2.7 V, 2.4 V at 5 V: 2.05 V at 3.0 V (MAX16054 p.2) | ✓ |
| CLEAR low level from the supervisor | U2 VOL ≤ 0.2 V at 2 mA (p.6) | about 0 V | ≤ 0.2 V | VCLEAR_IL ≤ 0.7 V | ✓ |
| MR (KILL_N) level, kill transistor off | VDD − RMR 100 kΩ (p.6) × IDSS ≤ 0.1 µA (NTE4153N p.2, 25 °C) | VDD − 0.01 V | not specified hot; 1 µA would still give VDD − 0.1 V | V MR_H ≥ 0.7 × VDD (p.6) | ✓ |
| Gate of the kill transistor, R5 not fitted | R6 100 kΩ to GND, gate leakage ≤ 1 µA at ±4.5 V (p.2), none at 0 V | 0 V | 0 V | below VGS(th) min 0.45 V (0.40 V at 50 °C with −2.15 mV/°C) | ✓ |
| PWR_ON high level | VBAT − Ron × I; Ron ≤ 1.0 V / 0.4 mA = 2.5 kΩ (MAX16054 p.2); typ from the p.3 curve: VOH 2.91 V at VCC 3.0 V, 3.94 V at 4.0 V, at 0.4 mA, so 0.15 to 0.25 kΩ; I = VBAT/200 kΩ = 15 to 21 µA on this sheet | VBAT − 4 mV | VBAT − 52 mV at 4.2 V with this sheet's load only; VBAT − 1.0 V at 0.4 mA | none on this sheet | ✓ |
| PWR_ON low level | VOL ≤ 0.4 V at 1.6 mA (p.2); nothing on this sheet sources current into it | 0 V | ≤ 0.4 V at 1.6 mA | none on this sheet | ✓ |
| CMN.VBAT1 / VBAT | R3 / (R2 + R3 + Ron) = 100 / (100 + 100 + 0.2) | 0.4995 | min 99 / (99 + 101 + 2.5) = 0.4889; max 101/200 = 0.5050; resistor drift 200 ppm/°C mismatch × 25 °C × 0.5 = ±0.25 % (TCR ±100 ppm/°C assumed): 0.4877 to 0.5063 | LL-04: 0.5 V/V, accuracy open | nominal ✓; see LK-02 |
| CMN.VBAT1 with the head off | PWR_ON at 0 V, no current | 0 V | 0 V | LL-04: 0 V while off | ✓ |
| CMN.VBAT1 source resistance, corner, settling | R2 ∥ R3 = 50 kΩ; with C4 100 nF: τ = 5 ms, corner 32 Hz; 4.6 τ and 6.9 τ | 50 kΩ; 23 ms to 1 %, 35 ms to 0.1 % | C4 ±10 % | none | ✓ |
| Effect of other loads on the sense | per µA drawn from PWR_ON: Ron × 1 µA × 0.5; per µA drawn from CMN.VBAT1: 50 kΩ × 1 µA | −0.1 mV; −50 mV | −1.25 mV; −50 mV | LL-04 accuracy open | see LK-02 |
| Current from VBAT, head off | U1 ICC (p.3 curve: 3.75 µA at 3 V, 6.95 µA at 5 V, 25 °C; 5.7 µA at 4.2 V interpolated; +0.1 µA at 50 °C) + U2 IDD 0.3 µA | 4.1 µA at 3.0 V, 6.0 µA at 4.2 V | U1 20 µA max (p.2, at 5 V) + U2 0.7 µA max + leakages = 21 µA | R-11: 50 µA for the whole board | ✓ share: 12 % typ, 42 % max |
| Current from VBAT, head on | off current + VBAT/200 kΩ (15 to 21 µA) | 19 to 27 µA | 42 µA, plus what the other sheets draw from PWR_ON | none | ✓ |
| Extra current while a button is held | VBAT / Rpu | 57 µA at 3.6 V | 30 to 131 µA | none (momentary) | ✓ |

## Ratings and states

| Part | State (normal, power-up, unpowered + input driven, overload...) | Sees | Limit (page) | OK |
|---|---|---|---|---|
| power latch (U1) pin 6 | normal, cell 3.0 to 4.2 V | 3.0 to 4.2 V | 2.7 to 5.5 V operating, 6 V abs max (MAX16054 p.2) | ✓ |
| power latch (U1) | cell fitted (power-up) | VCC rises from 0 | "OUT is in the off state upon power-up"; OUT low for 1.0 V ≤ VCC ≤ UVLO 1.8 to 2.4 V (p.1, p.2 note 3, p.5). The supervisor also holds CLEAR high for the first 13 to 32 ms | ✓ LL-02 |
| power latch (U1) | cell flat, 2.4 to 2.7 V | below the 2.7 V operating minimum, above its own UVLO | not specified; CLEAR is held high by the supervisor (about VBAT, above VCLEAR_IH 2.0 V), so OUT stays low | ✓ |
| power latch (U1) pin 3 | cell pulled out while on: VBAT falls faster than VBAT_SNS (10 ms) | CLEAR up to about 3 V above a collapsing VCC, from C5 through U2's output | CLEAR −0.3 to 6 V to GND, not referred to VCC (p.2) | ✓ |
| power latch (U1) pin 1 | bus line or SW1 at any level, powered or not | 0 to 4.2 V | ±25 V working, ±30 V abs max; ESD ±15 kV HBM, ±8 kV contact, ±15 kV air, in every power state (p.2, p.5) | ✓ |
| power latch (U1) pin 5 | PWR_ON shorted to GND | short | continuous short allowed (p.2) | ✓ |
| power latch (U1) pin 5 | no cell, PWR_ON pulled high from another sheet | above VCC + 0.3 V = 0.3 V: current through the output into the dead VBAT rail, no series limit on this sheet | −0.3 V to VCC + 0.3 V (p.2) | depends on the neighbours: stated in the black box |
| power latch (U1) pin 5 | no cell, CMN.VBAT1 driven from outside at 3.3 V | through R2 100 kΩ: ≤ 30 µA into the output | as above | ✓ limited by R2 |
| 3.0 V cell supervisor (U2) pin 2 | all states | 0 to 4.2 V | 1.5 to 10 V operating, 12 V abs max (TPS3840 p.5) | ✓ |
| 3.0 V cell supervisor (U2) | VDD below 0.95 V (first 3 ms after a cell is fitted) | RESET not defined | VPOR 0.95 V (p.6, p.20). U1 is in its own power-up reset at that time | ✓ |
| 3.0 V cell supervisor (U2) pin 4 | kill transistor off | VDD through 100 kΩ | must not exceed VDD (p.5) | ✓ |
| 3.0 V cell supervisor (U2) pin 1 | load | ≤ 1 µA (U1 CLEAR) | ±5 mA recommended (p.5) | ✓ |
| kill transistor (Q2) | all states, R5 not fitted | VDS ≤ 4.2 V, VGS 0 V | 20 V, ±6 V (NTE4153N p.1) | ✓ |
| board power button (SW1) | pressed | 4.2 V open, 131 µA closed | 15 V DC, 20 mA; −20 to 70 °C (PTS525 p.1) | ✓ |
| battery-sense divider (R2, R3) | head on | 4.2 V across 200 kΩ: 44 µW each | 63 mW | ✓ |
| supervisor supply resistor (R4) | cell fitted | 4.2 V across 10 kΩ for about 10 ms: 1.8 mW peak | 63 mW | ✓ |
| capacitors (C3, C4) | normal | 4.2 V, 2.1 V | 50 V X7R | ✓ |
| supervisor supply capacitor (C5) | normal | 4.2 V | 10 V X7R, 0402: loses capacitance at this bias (amount assumed, no datasheet); it only sets the 10 ms filter | ✓ |
| whole sheet | reversed cell | relies on the sheet that supplies VBAT: U1 pin 6 allows −0.3 V only (MAX16054 p.2) | | stated in the black box |
| whole sheet | VBAT dips while on | U1 resets and PWR_ON drops if VBAT falls below its UVLO (1.8 to 2.4 V) at any instant; the supervisor trips if the 10 ms-filtered value falls below the cut-off | MAX16054 p.2, p.5 | stated in the black box: the size of the dips is another sheet's number |
| whole sheet | output rail shorted (R-15) | VBAT may collapse: the latch is cleared or reset, the head goes off and needs a press | allowed by R-15 ("a button press may be needed") | ✓ |

## Dynamics

No amplifiers on this sheet. Timings that matter:

- Press to toggle: 50 ms typ (20 to 80 ms at 25 °C, 5 to 99 ms over the part's full range), MAX16054 p.2. PWR_ON changes on the press, not on the release.
- Cut-off: the supervisor sees VBAT through 10 kΩ × 1 µF (16 Hz). A dip of ΔV lasting t moves VBAT_SNS by ΔV × (1 − exp(−t/τ)): a 0.5 V dip for 1 ms moves it 48 mV. After the filter the supervisor needs 15 µs typ, 30 µs max, and ignores glitches shorter than about 10 µs at 5 % overdrive (TPS3840 p.7); the latch then needs 0.2 µs.
- After a cut-off the load is gone and the cell recovers. If it recovers past the release level the supervisor lets go of CLEAR, but the latch stays low until a press (toggle flip-flop held in clear, MAX16054 p.4 diagram), so the head cannot chatter on and off by itself.
- CMN.VBAT1 follows PWR_ON with τ = 5 ms.

## Notes and names checked

| Text on the sheet | What the parts give | OK |
|---|---|---|
| "Power button: U1 toggles PWR_ON on each press." | each debounced falling edge on IN toggles OUT (MAX16054 p.4) | ✓ |
| "U1 pin 1 has an internal 63k pull-up, and a press pulls BTN_N to GND." | 63 kΩ typ, 32 to 100 kΩ (p.2); SW1 pulls to GND directly, the bus button through 1 kΩ (0.06 V typ) | ✓ |
| "R23 fitted (default): the ProbeControl button (bus line CMN.AMP_EN) and SW1 both work." | R23 is 0 Ω and fitted; the two buttons are in parallel | ✓ |
| "R23 not fitted: only SW1 works, and the bus line is ignored." | R23 is the only part on CMN.AMP_EN | ✓ |
| "ProbeControl must leave out its 10k from the button line to ground (R12 on that board, 23 Nov files). With that 10k fitted the line never goes high, so neither button works while R23 is fitted." | with 10 kΩ to GND the line sits at VBAT × 10/(10 + 32 to 100) = 0.27 to 1.0 V, below VIH 2.0 V: never read as released | ✓, and the same holds for any load under about 250 kΩ: LK-03 |
| "Dashed = optional firmware power-off. Without it, leave MR (pin 4) open." | nothing on the sheet is drawn dashed; R5 is Omit, R6 and Q2 are fitted; CMN.GPIO1 is the TCA's 1 kHz output in the requirements | ✗ LK-04 |
| Net name UVLO | high = cell below the cut-off (TPS3840PH, active high) | ✓ |
| Net name KILL_N | low = off (MR active low) | ✓ |
| Net name BTN_N | low = pressed | ✓ |
| Net name VBAT_SNS | the filtered supply of the supervisor, which is also what it measures | ✓ |
| Net name CMN.VBAT1 | half of VBAT (ratio 0.4995 typ), not VBAT | ✓ as the requirement describes it |
| Part value "Supervisor ... 3.0V Threshold" (U2) | TPS3840PH30: VIT− 3.0 V, hysteresis 0.100 V (p.30) | ✓ |

## Omit/DNP parts

| Part | Effect of leaving it out | OK |
|---|---|---|
| kill series resistor (R5) | CMN.GPIO1 reaches nothing on this sheet but R5's pad; the kill transistor's gate is held at 0 V by R6; MR floats high inside the supervisor. Cut-off and latch work without it. LL-05 needs it left out | ✓ |

## Watch-list items

| Item | Result |
|---|---|
| (no rows for this sheet; the watch list is empty) | |

## Test access

- Toggle and cut-off: PWR_ON test point (TP2). With a bench supply in place of the cell, PWR_ON falling while the supply is lowered gives the cut-off; the release level is found by pressing the button at stepped supply voltages. UVLO, VBAT_SNS and BTN_N have no test point; the pins of U1 and U2 can be probed. Enough to verify each function.
- Battery sense: CMN.VBAT1 on the bus, with a high-impedance meter (50 kΩ source). Not with a 50 Ω scope on the tap (LK-02).

## Findings

| ID | Stage | Sheet | Part(s) | Type | Sev | Finding | Evidence | Proposed fix | Status | Decision | Commit |
|---|---|---|---|---|---|---|---|---|---|---|---|
| LK-01 | internal | Latch and Lockout | supervisor supply filter (R4, C5), 3.0 V cell supervisor (U2) | risk | C | The cut-off seen at this sheet's VBAT pin is 2.956 to 3.054 V (3.003 V typ), so its upper end is 9 mV above the 3.045 V of LL-03. The level above which a press switches on again is 3.031 to 3.179 V, against the single figure 3.1 V in LL-03. Any drop between the cell and VBAT at the load current adds to both when they are measured at the cell. | TPS3840 p.6: VIT− accuracy ±1.5 % over −40 to 125 °C, so the 3.0 V part trips at 2.955 to 3.045 V at U2 pin 2; VHYS 75/100/125 mV for VIT− 1.6 to 3.0 V, so release at 3.030 to 3.170 V; IDD 0.3 µA typ, 0.7 µA max. R4 = 10 kΩ carries IDD, plus the kill transistor's leakage through U2's 100 kΩ MR pull-up (NTE4153N p.2: IDSS ≤ 0.1 µA at 25 °C), plus C5's leakage (assumed ≤ 0.08 µA, no datasheet): 10 kΩ × 0.3 µA = 3 mV typ; 10 kΩ × (0.7 + 0.1 + 0.08) µA = 9 mV max. Cut-off max = 3.045 + 0.009 = 3.054 V, min = 2.955 + 0.001 = 2.956 V. Release max = 3.170 + 0.009 = 3.179 V. | No part change proposed: accept, and read LL-03 at this sheet's VBAT pin as 2.956 to 3.054 V with release at 3.031 to 3.179 V. If 3.045 V has to hold: R4 from 10 kΩ to 1 kΩ (library row "RES,1k,1%,0.063W,0402", Vishay CRCW04021K00FKED, LCSC C71623), which cuts the drop to 0.9 mV max but shortens the filter from 10 ms to 1 ms. | open | | |
| LK-02 | internal | Latch and Lockout | battery-sense divider (R2, R3), power latch (U1) pin 5 | question | C | The battery-sense divider is fed from the latch output PWR_ON, not from VBAT, so CMN.VBAT1 = (VBAT − Ron × I) × R3/(R2 + R3 + Ron), where I is everything the other sheets draw from PWR_ON. With this sheet alone the ratio is 0.4995 typ and 0.4877 to 0.5063 guaranteed (−2.5 % to +1.3 % of 0.5). Every µA drawn from PWR_ON elsewhere lowers the reading by a further 0.1 mV typ, 1.25 mV max, and every µA drawn from CMN.VBAT1 by 50 mV. The accuracy LL-04 needs is an open question, so this cannot be passed or failed yet. | MAX16054 p.2: VOH ≥ VCC − 1.0 V at 0.4 mA source, so Ron ≤ 2.5 kΩ. MAX16054 p.3 curve "Output logic level vs supply voltage": VOH 2.91 V at VCC 3.0 V and 3.94 V at 4.0 V, at 0.4 mA, so Ron about 0.15 to 0.25 kΩ typ. R2 = R3 = 100 kΩ 1 % (YAGEO RC0402FR-07100KL; TCR ±100 ppm/°C assumed, no datasheet). Typ 100/(200 + 0.2) = 0.4995. Min 99/(99 + 101 + 2.5) = 0.4889, less 0.25 % (200 ppm/°C mismatch × 25 °C × 0.5) = 0.4877. Max 101/200 = 0.5050, plus 0.25 % = 0.5063. Source resistance at CMN.VBAT1 = R2 ∥ R3 = 50 kΩ: 1 µA is 50 mV. A 50 Ω scope on the net's test tap (20:1 into 50 Ω per the requirements, about 1 kΩ to ground) divides the reading by 51. | None until the accuracy number is set at Gate B. Then, in order of cost: (a) no hardware change, one gain calibration point per board in firmware (the error is proportional to VBAT as long as the PWR_ON loads are resistive); (b) R2 and R3 to 100 kΩ 0.1 % (library row "RES,100k,0.1%,0.063W,0402", YAGEO RT0402BRD07100KL, LCSC C852472), which takes ±1 % out of the tolerance term and leaves the Ron term (−0.1 % typ, −1.2 % max). | open | | |
| LK-03 | internal | Latch and Lockout | power latch (U1) pin 1, bus-button link (R23) | risk | C | With R23 fitted, the bus line CMN.AMP_EN idles at the cell voltage (3.0 to 4.2 V, above the 3.3 V logic rail) through the latch's own 32 to 100 kΩ pull-up, also while the head is off. The buttons work only if everything else on that line, on all three boards, is at least 250 kΩ to ground in total and has no path to a rail below VBAT (a 3.3 V pin or its clamp diode). A load of 5.8 kΩ or less reads as a held button, which includes a 50 Ω scope plugged into the line's test tap. A DC path on the line also drains the cell while the head is off, by up to 131 µA against the 50 µA of R-11. | MAX16054 p.2: IN pull-up 32/63/100 kΩ to VCC; VIL 0.65 V; VIH 2.0 V at VCC 2.7 V and 2.5 V at 5 V, which is 2.07 V at 3.0 V and 2.33 V at 4.2 V by straight-line interpolation. Released, at VBAT 3.0 V with a 100 kΩ pull-up: the load to ground must be ≥ 100 kΩ × 2.07/(3.0 − 2.07) = 223 kΩ, or leak ≤ 9 µA. Pressed is guaranteed for ≤ 32 kΩ × 0.65/(4.2 − 0.65) = 5.86 kΩ. Drain with the line held low: 4.2 V / 32 kΩ = 131 µA. Test tap: requirements, Interfaces, "a resistor to a U.FL receptacle that gives 20:1 into a 50 Ω scope input", about 1 kΩ to ground when plugged, the same as ProbeControl's pressed button (1 kΩ). R23 is 0 Ω, so this sheet adds no series resistance. | No part change on this sheet. Add one line to the note under the power latch (U1): "The bus line idles at the cell voltage (up to 4.2 V) through 32 to 100 k. Only the button may be on it: less than 250 k to ground, or any 3.3 V pin, stops both buttons." The comparison stage checks the Connectors tap and the sibling boards against the limits in the black-box row CMN.AMP_EN. | open | | |
| LK-04 | internal | Latch and Lockout | firmware power-off option: kill series resistor (R5, not fitted), gate pull-down (R6), kill transistor (Q2) | bug | D | The note under the supervisor reads "Dashed = optional firmware power-off. Without it, leave MR (pin 4) open", but nothing on the sheet is drawn dashed: R5 is the only part marked Omit, while R6 and Q2 are drawn solid and are fitted. The option also cannot be used as drawn. The requirements give CMN.GPIO1 to the TCA's 1 kHz compensation output (LL-05), so with R5 fitted the head would switch itself off the first time that line rises above the kill transistor's threshold, and the line would be loaded. | SchDoc text record: "Dashed = optional firmware power-off. Without it, leave MR (pin 4) open."; all 38 wire records have the default solid style and the sheet has no free line or rectangle. parts.csv: R5 value Omit; R6 (100 kΩ) and Q2 (NTE4153NT1G) are not Omit. Requirements, Interfaces, J1 pin 4: "not used by this board: it carries the TCA's 1 kHz probe-compensation output, and no other board may load or drive it". NTE4153N p.2: VGS(th) 0.45 to 1.1 V, CISS 110 pF. TPS3840 p.4, p.6: MR below 0.6 V drives RESET high. MAX16054 p.3: "Pull CLEAR high to force OUT low". | Replace the note text by: "Firmware power-off is not used: CMN.GPIO1 carries the TCA's 1 kHz compensation output (LL-05). Never fit R5. Q2 is held off by R6, and MR (U2 pin 4) is pulled up inside U2." No part or net changes. Taking R5, R6, Q2 and the CMN.GPIO1 port off the sheet would be cleaner, but that removes a port and is for Gate B. | open | | |
| LK-05 | internal | Latch and Lockout | kill series resistor (R5), kill transistor (Q2) | risk | C | The repo's parts table library/LCSC_parts.csv disagrees with the sheet for two parts of this sheet. It lists R5 as a fitted 1 kΩ 1 % resistor, while the sheet has R5 as Omit; and it gives the kill transistor (Q2) as LRC LSI1012XT1G with the remark "check the datasheet", while the library row gives the onsemi part itself. If an assembly order is made from that table, R5 is fitted, which arms the kill circuit on CMN.GPIO1 (see LK-04): the head switches itself off when the TCA's 1 kHz output goes high. | library/LCSC_parts.csv: row "RES,1k,1%,0.063W,0402", Vishay CRCW04021K00FKED, Qty 1, Designators R5, C71623, exact; row "MOSFET,N Ch,20V,915mA", Designators Q2, C383275, Match "equivalent", "LRC LSI1012XT1G ... pins 1 G / 2 S / 3 D as NTE4153N: check the datasheet". Sheet at 6701191: R5 is library part "RES,Omit,0402", value Omit (parts.csv, omit = yes). In the sheet's previous commit d225bc6 R5 was "RES,1k,1%,0.063W,0402", so the table still shows the older state although both files were last committed together in a72bcf4. parts.csv row Q2: lcsc C79836, lcsc_source library. LCSC product pages on 2026-12-17: C79836 is NTE4153NT1G, 120 in stock; C383275 is LSI1012XT1G, 45,580 in stock. This review read the NTE4153N datasheet only. On this sheet Q2 only has to stay off; what matters is the pinout 1 G / 2 S / 3 D (NTE4153N p.1) and a drain leakage well under 1 µA, because that current flows through R4 (1 µA is 10 mV on the cut-off). | Bring library/LCSC_parts.csv in line with the sheets before any order: delete R5 from the 1 kΩ row (it is Omit), and for Q2 either enter C79836 (onsemi NTE4153NT1G, the part this review covers) or keep C383275 only after the LRC LSI1012XT1G datasheet has been fetched and its pinout and IDSS checked. No change to the sheet. | open | | |

## Fixes made

| Finding | Change | Commit | Verified (netlist before/after) |
|---|---|---|---|
| (none in the first pass) | | | |

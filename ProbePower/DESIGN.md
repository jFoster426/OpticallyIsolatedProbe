# Probe Power Board — design

Status: proposal, revised 2026-12-28 (±5 V post-regulator changed to TPS7A49 + TPS7A30 because the TPS7A3901 is out of stock; **read §0.1 first**, the sections after it still describe the TPS7A3901), revised 2026-12-12 (load budget and runtime for the 300 MHz TCA, §1.4 and §4.8; firmware power-off not fitted because CMN.GPIO1 is the TCA's probe-comp output, §5.3; both from the TCA schematic review), revised 2026-11-22 (ground net renamed from COM to GND and supply rails moved onto sheet ports; FB1 and FB2 changed to 0 Ω links and an optional filter added on +3V3; the cell holder replaced by two Keystone 54 clips and a first part placement written, §6.1; 3.3 V rail restored on 2026-11-21 after being removed on 2026-11-17). Nothing here has been built or simulated. Datasheet values were read from the current TI / ADI / Diodes / Bel / Keystone PDFs; load currents are estimates from the TCA and ProbeControl schematics (§1.4) and should be replaced with measurements.

Single 18650 in, `+5V0AMP` / `-5V0AMP` / `+3V3` out, USB-C data passed to the MCU, USB power feeding only the 3.3 V rail. The 3.3 V parts came back with new designators (U6, U7, L3, D7, R20–R22, C28–C32, TP9, TP10); no existing designator changed. `+3V3` comes from a buck-boost converter so that it holds 3.3 V until the board switches off.

## 0. At a glance

```
                 F1 PTC      Q1 rev-polarity PFET
 BT1 18650 (+) ──[1.5A]──────[DMG2305UX]──┬──────────────── VBAT ────────────────────────┐
                                          │                                              │
   CMN.AMP_EN (button to GND) ──► U1 MAX16054 push-on/push-off latch ──► PWR_ON          │
                                   ▲ CLEAR                               │               │
                 U2 TPS3840PH30 ───┘ (forces OFF below 3.0 V)            │               │
                                                                         │               │
   PWR_ON ──► U3 TPS65131 (1.38 MHz forced PWM)                          │               │
                 boost     +5.86 V ──FB1──┐                              │               │
                 inverter  −5.91 V ──FB2──┤ U4 TPS7A3901 ──► +5V0AMP / −5V0AMP (bus J2)  │
                                                                         │               │
   PWR_ON ──► U6 MAX40200 ideal diode (VBAT ► V3V3_IN) ◄─────────────────┴───────────────┘
   USB VBUS ──R20 2R2──D7 Schottky──────► V3V3_IN ──► U7 TPS63001 buck-boost ──► +3V3 ──R21──► bus J2.12*
   USB D+/D− ──U5 ESD──► CMN.USB_DP / CMN.USB_DM (bus J1.12 / J1.14)
   PWR_ON ──100k/100k──► CMN.VBAT0 (= VBAT/2 to MCU ADC)
```
\* J2.12 needs a matching change on ProbeControl, see §1.5 item 1. Until then R21 stays out.

| State | +3V3 | ±5V0AMP | Battery drain |
|---|---|---|---|
| Off (battery in, no USB) | off | off | ≈ 20 µA |
| On, battery only | 3.3 V from the cell | on | ≈ 0.48 A (≈ 6.7 h with the 300 MHz TCA, §4.8) |
| USB plugged, latch off or no battery | 3.3 V from VBUS | off | none |
| USB plugged, latch on | 3.3 V from VBUS, unless the cell is higher | on, from the cell | ±5 V only |

Never plug USB while the probe is connected to a live or floating DUT: USB ground is `GND`, so the probe is no longer isolated.

## 0.1 Change of 2026-12-28: new ±5 V post-regulator

The TPS7A3901 (U4) is out of stock at DigiKey, LCSC and TI, expected back about May 2027. The schematic sheets carry the parts below and they are **placed on the PCB but not routed**, so do not order boards yet. Still to do on the PCB: redraw the outlines of the +5V0AMP, −5V0AMP, VPOS_F, VNEG_F, VPOS_PRE, VNEG_PRE, SW_P and SW_N pours for the new positions, route the block, put the ground vias back, repour and run the DRC. Where a later section disagrees with this one, this one holds. The drawings in `schematic/` and the workbook in `calculations/` have not been redone.

| Part | Was | Is now | Why |
|---|---|---|---|
| +5 V regulator (U4) | TPS7A3901DSCR, both rails | TPS7A4901DGNR | in stock; leaded package |
| −5 V regulator (U8, new) | | TPS7A3001DGNR | in stock at LCSC; rated 200 mA |
| pre-regulator feedback (R9, R10) | 100k, 86.6k | 93.1k 1 %, 82.5k 0.1 % | pre-rails to +6.20 V and −6.20 V for the larger dropout |
| +5 V and −5 V feedback (R14, R16) | 32.4k, 42.2k | 33.2k, 33.2k | +5.12 V and −5.08 V, so that ±2.5 % accuracy still meets the minimums |
| −5 V feedback, lower resistor (R17) | to the reference output BUF | to GND | the TPS7A30 has no BUF pin |
| soft-start capacitors (C22, C34 new) | 100 nF, shared | 10 nF (+5 V), 15 nF (−5 V) | 14 ms and 13.5 ms |
| input filters (FB1, FB2) | 0 Ω links | BLM15PX471SN1D ferrites | less ripple rejection above 1 MHz |
| pre-regulator rectifiers (D1, D2) | PMEG2010AEBF, SOD-523 | PMEG4010CEH, SOD-123F | review finding PR-01: thermal runaway at 50 °C |
| 3.3 V converter inductor (L3) | NR4018T2R2M, obsolete | NRS4018T2R2MDGJ | same body and lands, 3 A saturation |

- **Outputs.** +5V0AMP = 1.185 × (1 + 33.2k/10k) = 5.12 V, 4.98 to 5.26 V. −5V0AMP = −1.176 × (1 + 33.2k/10k) = −5.08 V, 4.94 to 5.22 V in magnitude. Limits are ±2.5 % for the IC and 0.1 % resistors; the requirements are 4.96 V and 4.87 V minimum. TI specifies ±2.5 % with 1 V of headroom.
- **Pre-rails.** VPOS = 1.213 × (1 + 383k/93.1k) = 6.20 V, 6.00 to 6.41 V. VNEG = −1.213 × 422k/82.5k = −6.20 V, 5.95 to 6.45 V in magnitude.
- **Headroom.** Worst case 0.74 V on + and 0.73 V on −, less a few tens of millivolts in the ferrites. Maximum dropout is 0.60 V at 150 mA (TPS7A49) and 0.60 V at 200 mA (TPS7A30).
- **Load.** The TPS7A49 is rated 150 mA, like the part it replaces, so the 186 mA peak on +5V0AMP is still above the rating (accepted 2026-12-12). The −5V0AMP peak of 155 mA is now inside the rating.
- **Ripple rejection at 1.4 MHz**, read from TI's curves: about 32 dB (+) and 37 dB (−), against 55 dB and 45 dB before. Scope both rails at bring-up.
- **Runtime** falls from about 6.7 h to 6.4 h (estimate, same method as §4.8), against the 6 h requirement.
- **Lost with the TPS7A39:** each regulator now starts on its own input, so one rail can be up while the other pre-rail is missing. D5 and D6 still clamp a dead rail. There is no active output discharge.
- **Still to check:** the other boards' maximum supply against 5.26 V and −5.22 V.

## 1. What the probe repo requires

### 1.1 What is new in OpticallyIsolatedProbe (pulled 82e4585 → dafd460, 11 commits)

- `ProbeControl/` is new: STM32G473CBU6 control board, fully routed on 2026-11-14. This is the board the power board plugs into.
- `New Prototype/TCA/` (analog head): updated 2026-10-31, now uses the same stacking connectors.
- `ProbeAmp/` reworked (receiver side, not powered by this board), new `Simulations/`.

`ComponentLibrary` on this machine is 7 commits behind `origin/main` (fetched, not merged). This design references upstream parts, so pull it before starting.

### 1.2 The stacking bus ("CMN")

Both boards carry two 2×8, 1.27 mm connector pairs: an SMD header on top (HX PZ1.27-2x8P TP) and an SMD socket on the bottom (PM127-2-08-S-4.3) at the same XY with identical nets. The full pinout is drawn in §5.8. This board uses:

| Connector pair | Pin | Bus net | Power board |
|---|---|---|---|
| Digital (ProbeControl J1/J3, x = 46.5 mm) | 5 | CMN.AMP_EN | power button input, active-low → U1 |
| | 12, 14 | CMN.USB_DP, CMN.USB_DM | from USB-C |
| | 4 | CMN.GPIO1 (MCU PB3) | TCA probe-comp output (1 kHz); not used here (R5 Omit, §5.3) |
| | 7, 10, 16 | COM | ground, named `GND` on this board |
| Power/analog (ProbeControl J2/J4, x = 21.5 mm) | 1, 3, 5 | +5V0AMP | output |
| | 2, 4, 6 | −5V0AMP | output |
| | 10 | CMN.VBAT0 (MCU PA0, ADC) | VBAT/2 sense output |
| | 12 | CMN.VBAT1 (MCU PA1 today) | **+3V3 supply**, through 0 Ω R21 (§1.5 item 1) |
| | 7, 8, 16 | COM | ground, named `GND` on this board |

Every other pin is pass-through, which only matters if you fit both header and socket.

### 1.3 Mechanical (from the PcbDocs)

- ProbeControl main body is 75.0 × 25.0 mm with 2.5 mm corner radii (plus a break-off tab). Connector centres at (21.5, 12.5) and (46.5, 12.5) mm from the lower-left corner: 25.00 mm apart on the board centreline. Headers on top at 0°, sockets on bottom at 180°. TCA is 25 × 75 mm with the same 25.00 mm spacing.
- Mated board-to-board gap is about 6.1 mm (header 1.5 mm seating + socket 4.6 mm, from the LCSC drawings; measure a mated pair). Parts on the mating face must stay under about 5 mm; everything in this BOM except the two cell clips does, and they are on the other face.
- The cell is held by two Keystone 54 clips on the outer face (since 2026-11-22; the first choice was the Keystone 1043 holder, 77.1 mm long on a 75 mm board). Each clip has two front legs 5.08 mm apart and one rear leg 7.62 mm behind them, in 1.8 mm holes. For a 65.0 mm cell the two clips face each other with their front-leg rows 47.0 mm apart (Keystone catalogue M65, page 35), which puts the rear legs 62.2 mm apart and the ends of the clips 69.4 mm apart, inside the 75 mm board. A cell sits with its axis 10.3 mm above the board and its underside about 1.1 mm clear of it, so nothing else goes on that face.

### 1.4 Load budget

Updated 2026-12-12 for the 300 MHz TCA (1310 nm laser, OPA817/OPA695 front end). The TCA figures are the rail budget of the TCA schematic review (OpticallyIsolatedProbe `reviews/TCA/2026-12-11_bfa5fe6/00-top/3-comparison.md`), built from each sheet's black box. "Peak" takes every part at its maximum together, with the relay energised and REF at an input extreme. The earlier budget was for the AD8130-based TCA: 51 / 100 mA on `+5V0AMP` and 47 / 65 mA on `−5V0AMP`.

| Rail | Consumer | Typ (mA) | Peak (mA) | Basis |
|---|---|---|---|---|
| +5V0AMP | TCA front end: difference amp U6 (OPA695), followers U11, U12 (OPA817) | 61 | 75 | 95 with an input overloaded |
| | TCA laser driver U5 (LMH6703) and its output current | 16.5 | 34 | |
| | TCA bias DAC, REF amp and 3.0 V reference, with REF's load | 6.8 | 17.1 | |
| | other users of the TCA's 3.0 V reference (through U1) | 2.2 | 5.2 | |
| | TCA digital receiver | 3.2 | 6.9 | |
| | TCA calibration source, with its I2C pull-ups | 3.4 | 6.5 | |
| | TCA calibration relay K1 | 0 | 38.4 | 28.2 typ, only while calibrating |
| | ProbeControl +5V0 (level shifter) | 1 | 3 | |
| | **total** | **94** | **186** | 122 typ while calibrating |
| −5V0AMP | TCA front end (U6, U11, U12) | 61 | 75 | 95 with an input overloaded |
| | TCA laser driver U5 and the laser bias (≈ 32 mA) | 43 | 51.8 | 70 with an input overloaded |
| | TCA REF amp, with REF's load | 6.5 | 16.7 | |
| | TCA digital receiver | 3.0 | 5.7 | |
| | TCA calibration source | 3.5 | 5.5 | |
| | **total** | **117** | **155** | 193 with an input overloaded |
| +3V3 | STM32G473 at 170 MHz 28, OLED 15, oscillator 4, LEDs and pull-ups 3 | **50** | **100** | datasheet-typical figures |

Bus power is about 1.06 W typical (5.04 V × 94 mA + 5.02 V × 117 mA).

**Against U4's rating (TCA review finding F-002).** U4 (TPS7A3901) is rated 150 mA per rail, with a current limit of 200 mA minimum. Typical use is 63 % (+) and 78 % (−) of that. Every maximum together puts `−5V0AMP` at 155 mA, about 103 % of the rating, where TI does not specify dropout or accuracy. With an input overloaded it reaches 193 mA, close to the current limit. Decision (2026-12-12): keep the TPS7A3901 for the first build and measure both rail currents at bring-up. LT3045 + LT3094 (§2) is the fallback.

If ProbeControl keeps its own 3.3 V buck (R21 not fitted), that buck adds 3.3 V × 50 mA / (85 % × 5.03 V) = 39 mA typical and 77 mA peak to `+5V0AMP`: 90 mA typical, 177 mA peak.

### 1.5 Mismatches to settle with the control-board owner

1. **+3V3 reaches ProbeControl only after a change there.** There is no +3V3 on the bus today, and ProbeControl makes its own 3.3 V with a TPS62932 buck fed from `+5V0AMP` (through three ferrites; FB divider 30.9k/10k = 3.27 V). Needed on ProbeControl:
   - re-net bus pin J2/J4-12 from `VBat1`/PA1 to `+3V3`. On the routed board this is a rework: leave L25 off and wire its connector-side pad to `+3V3`;
   - do not populate its buck (U1, L3);
   - then fit R21 on the power board.

   With R21 left out the power board still works with an unmodified ProbeControl: ±5 V and USB data are fine, but USB cannot power the MCU, the buck's switching current stays on the amplifier rail, and `+5V0AMP` carries about 90 mA typical and 177 mA with every load peaking, above the TPS7A3901's 150 mA rating (its current limit is 200 mA minimum). Never fit R21 on an unmodified ProbeControl: it would put 3.3 V on MCU pin PA1, also while the MCU is unpowered.
2. **On USB alone the MCU runs while ±5 V is off.** Firmware can tell, because `CMN.VBAT0` reads 0 V while the latch is off, and should leave the analog-side pins idle in that state. Check that ProbeControl's 5 V level shifter tolerates one side unpowered.
3. **ProbeControl R12 (10 kΩ; it was R14 before ProbeControl's 22 Nov update) must not be populated.** The enable button SW4 shorts the node to COM, but that resistor already ties the node to COM, so `CMN.AMP_EN` sits at 11 kΩ to COM when released and 1 kΩ when pressed. A pull-up strong enough to tell those apart would draw about 0.3 mA from the cell all the time, and the latch's internal 63 kΩ pull-up reads 11 kΩ as "pressed". With it out the line is open/1 kΩ and the internal pull-up works. Since 2026-12-04 the 0 Ω link R23 on this board (§5.2) can be left out to cut the bus line off from the latch, so the board can be switched from SW1 against a ProbeControl that still has the resistor.
4. `CMN.AMP_EN` is the raw button; the MCU is not connected to it and has no power-hold output in the routed schematic (`MCUPinout.csv`/`.ioc` still show `PWR_5V_EN` on PA10 and `BTN_Enable` on PC13, the schematic has PA10 = SPI2.MISO and PC13 unconnected). The power board therefore owns on/off completely. CMN.GPIO1 cannot serve as a firmware power-off: it carries the TCA's 1 kHz probe-compensation output, so the kill input is not fitted (§5.3, TCA review finding F-004, 2026-12-12).
5. VBAT0 goes to an MCU ADC pin through a ferrite only, so the power board scales it: VBAT0 = VBAT/2. The second sense line, VBAT1 on J2/J4-12, is the pin this design takes for +3V3.
6. The 470 Ω ferrites L20/L21 in series with USB D+/D− on ProbeControl should be 0 Ω (the sheet already carries a note doubting them).
7. **+3V3 comes from a switching converter** (§4.9), as it does today from ProbeControl's own buck. It holds 3.3 V down to the cut-off, with a few millivolts of 1.25–1.5 MHz ripple. VREF+ is on this rail, so keep ProbeControl's ferrites and bypassing on it.
8. A TCA note budgets 110 mA for the AD8130 driving 50 Ω; in the current schematic its output only sees the E-O driver's input, so I used 11 mA. If a real 50 Ω load is planned, say so: the pre-regulator has the headroom (§4.3) but the LDO would have to change.

## 2. How it works

- **Protection.** PTC F1, then P-FET Q1 with its gate at GND: a reversed cell leaves Q1 off with its body diode blocking. The two clips are identical parts, so the board has to mark which end is +.
- **On/off.** U1 debounces the active-low button on `CMN.AMP_EN` and toggles its latched output `PWR_ON` on each press. It powers up OFF. U2 drives U1's CLEAR high whenever VBAT < 3.0 V (releases at 3.1 V), so a flat cell forces OFF and stays off until the button is pressed again. `PWR_ON` is the only enable in the system.
- **±5 V.** U3 boosts VBAT to +5.86 V and inverts it to −5.91 V at a fixed 1.38 MHz (power-save disabled). Each output goes through a ferrite/10 µF filter into U4, which regulates ±5.0 V with tracked soft-start. BSW is left open (the datasheet's no-disconnect option), so `VPOS_PRE` rests at about VBAT − 0.1 V through L1 and D1 while off and turn-on never has to charge it from zero. Nothing reaches the bus in that state: U4's enable is taken from `PWR_ON`, and U4 also holds both outputs off until both of its inputs are present.
- **3.3 V.** U7 is a fixed 3.3 V buck-boost converter: it steps down while its input is above 3.3 V and up while it is below, so `+3V3` holds 3.3 V over the whole cell range. U7's input is the higher of VBUS (through 2.2 Ω R20 and Schottky D7) and VBAT (through ideal diode U6, enabled by `PWR_ON`). U6 blocks in both directions when disabled and blocks reverse current when enabled, so VBUS can never reach the cell. This is the battery/wall-adapter circuit from the MAX40200 datasheet. `+3V3` leaves on bus pin J2/J4-12 through the 0 Ω link R21.
- **USB.** Type-C receptacle with 5.1 kΩ on CC1/CC2, ESD array on D+/D−/CC, D+/D− straight to the bus. VBUS goes to C27, a test point and the 3.3 V input.

## 3. IC choices

| Function | Part | Why this one | Rejected |
|---|---|---|---|
| ±5.9 V pre-regulator | **TPS65131RGER** | One IC makes both polarities from 2.7–5.5 V, so it runs from the bare cell. Fixed-frequency PWM option gives about 5 mVpp ripple at a known 1.38 MHz instead of 30–50 mVpp bursts at tens of kHz. 1 ms current-limit soft-start addresses the TPS61322 inrush problem in `OpticalProbeHead Mistakes.txt`. Chosen over the 0.8 A TPS65130 because TI's curves show it 2–5 points more efficient at 50–100 mA. | Boost + LM27761 charge pump (in the library): a charge pump cannot exceed its input and the part is limited to 5.5 V in, leaving no headroom for a −5.0 V LDO under load. SN6505/LT3999 transformer stages (previous head boards): two conversions, larger, lower efficiency. TPS65133: fixed ±5.0 V, no room for a post-regulator. Separate boost and inverter ICs: about 4 % more runtime for one more IC and footprint. |
| ±5.0 V post-regulator | **TPS7A3901DSCR** | Already in the library and used before. Both rails in one 3×3 mm part, outputs track each other at start-up (what the op-amps want), ≥ 50 dB PSRR out to 2 MHz, 27–29 µVrms. | LT3045 + LT3094: quieter and 500 mA, but two parts, new footprints, several times the cost. The fallback if the +5 V rail must exceed 150 mA (§1.5 items 1 and 8). |
| 3.3 V | **TPS63001DRCR** | The rail has to hold 3.3 V until the board switches off, and a single cell runs from 4.2 V through 3.3 V down to 3.0 V, so the regulator must step both down and up. This is the fixed 3.3 V version (no feedback divider). Its 1.8–5.5 V input covers the cell and USB, PS/SYNC high gives fixed-frequency operation like U3, the output disconnects in shutdown, and there is no upper limit on output capacitance (ProbeControl hangs about 80 µF on +3V3). The 3 × 3 mm 10-pin package fits the footprint already in the library for U4. | TPS7A2033 linear regulator (the first 2026-11-21 revision): quiet, but +3V3 sags once the cell is below 3.4 V and reaches 2.9 V at the cut-off. Raising the cut-off to 3.5 V to keep that regulator regulating: no new parts, but gives up roughly a fifth of the cell. A 3.6 V boost with pass-through ahead of the linear regulator: quieter, but two ICs and a part not yet checked; the fallback if U7's ripple on +3V3 is a problem. TPS63031: 2.4 MHz and smaller, but needs a new footprint. Keeping the ProbeControl buck: §1.5 item 1. |
| VBAT/VBUS OR-ing | **MAX40200AUK+T** + Schottky | Ideal diode with enable: it is the rail's on/off switch, drops 32 mV at 100 mA (a Schottky would cost 0.3 V, about 8 % of this rail's power), blocks both ways when disabled, 0.7 µA disabled. | TPS2121 (in the library): 2.8 V minimum, more pins to program, higher Iq. Two Schottkys: dropout. Back-to-back FETs: no reverse blocking, would charge the cell from VBUS. |
| Power latch | **MAX16054AZT+T** | Push-on/push-off with built-in debounce, 7 µA, 2.7–5.5 V, ±15 kV ESD on the button pin (it leaves the board), no MCU involvement, CLEAR input for the UVLO. | MCU-held latch as on the old head: needs an MCU pin the control board no longer has, and had the "D1 enables the unit unintentionally" bug. Slide switch: the button is already on ProbeControl. |
| Over-discharge lockout | **TPS3840PH30DBVR** | 0.3 µA, 3.0 V ±1.5 %, active-high push-pull output drives CLEAR directly, MR pin gives a free firmware kill input. Needed because the TPS65131's own UVLO is 2.35 V, below what an unprotected cell should see. | Relying on firmware: a hung MCU would flatten the cell. |
| USB ESD | **TPD4E1U06DBVR** | Four 0.8 pF channels cover D+, D−, CC1, CC2. SOT-23-6, chosen on 2026-12-04 over the 0.5 mm pitch leadless TPD4E05U06DQAR so it can be reworked by hand. | |

## 4. Design math

### 4.1 Pre-regulator set-points (TPS65131, VREF = VFBP = 1.213 V)

- VPOS = 1.213 × (1 + R8/R9) = 1.213 × (1 + 383k/100k) = **5.86 V**
- VNEG = −1.213 × R11/R10 = −1.213 × 422k/86.6k = **−5.91 V**
- Divider currents 12 µA and 14 µA (TI: ≥ 5 µA, lower resistor < 200 kΩ).
- Feed-forward: C11 = 6.8 µs / R8 = 17.8 pF → 18 pF; C13 = 7.5 µs / R11 = 17.8 pF → 18 pF.
- CP = 10 nF (C16), CN = 4.7 nF (C17), VREF = 220 nF (C12), VIN filter 100 Ω / 100 nF (R7, C6): datasheet values.

### 4.2 Why 5.86 V and not less: LDO headroom

TPS7A39 dropout, max: 300 mV at 50 mA and 500 mV at 150 mA (positive), 250 mV and 400 mV (negative). TI characterises PSRR and noise at 1 V headroom, and its PSRR-vs-input plot loses 10–15 dB when the input falls from 6.0 V to 5.5 V at full load.

| | + rail | − rail |
|---|---|---|
| Pre-regulator, worst-case low (IC 3 %, 0.1 % resistors) | 5.67 V | 5.72 V |
| FB1 / FB2 drop (0 Ω links for now; about 0.01 V each with 0.2 Ω ferrites) | 0 V | 0 V |
| LDO output, worst-case high (IC 1.5 % / 3 %, 0.1 % resistors) | 5.13 V | 5.18 V |
| **Worst-case headroom** | **0.54 V** | **0.54 V** |
| Typical headroom | 0.82 V | 0.89 V |

With 0.1 % feedback resistors (R8–R11, R14–R17, all in the library) both rails stay above maximum dropout with every tolerance stacked the wrong way: about 0.30 V is needed on the + rail at 51 mA and about 0.40 V at the 100 mA peak (a straight line between TI's 50 mA and 150 mA figures). At 150 mA the + rail has no margin left (0.51 V against 0.50 V), which is where it ends up if ProbeControl keeps its buck on this rail. With 1 % resistors the same stack leaves 0.33–0.39 V, which does not cover the 100 mA peak. Cost: LDO efficiency 5.04/5.86 = 86 %.

With the 300 MHz TCA (§1.4, 2026-12-12) the same straight line gives about 0.39 V on the + rail at 94 mA typical and about 0.35 V on the − rail at 117 mA, both inside the 0.54 V worst-case headroom. The − rail's 155 mA peak needs about 0.42 V, still inside, but it is past TI's 150 mA figure. The + rail's 186 mA peak, which includes the relay, is past it too.

### 4.3 LDO outputs (TPS7A39, VFBP = 1.188 V, VBUF = 1.19 V)

- +5V0AMP = 1.188 × (1 + R14/R15) = 1.188 × (1 + 32.4k/10k) = 5.04 V; −5V0AMP = −1.19 × R16/R17 = −1.19 × 42.2k/10k = −5.02 V. These are the resistor pairs in TI's Tables 7-1 and 7-2.
- Dissipation, with the 300 MHz TCA (§1.4): 0.82 V × 94 mA + 0.89 V × 117 mA = 181 mW typical, 0.29 W at the 186 / 155 mA peaks → 13 °C rise at 44 °C/W.
- Soft-start with C22 = 100 nF: t = 350 kΩ × 100 nF × ln((1.19 + 1.785)/1.785) = **18 ms**. The rails ramp at 0.28 V/ms, so charging the ≈ 90 µF on the + rail (this board, TCA, ProbeControl) takes 25 mA, far below the 200 mA limit, and both rails rise together. With the datasheet-minimum 10 nF the ramp would be 1.8 ms and the charging current about 220 mA, i.e. into current limit.
- Pre-regulator capability at VBAT = 3.0 V, from TI's peak-current equations with the 1.8 A minimum switch limit: 0.59 A on the boost and 0.39 A on the inverter. The 150 mA LDO is the limit, not the switcher.

### 4.4 Inductors (L1 = L2 = 3.3 µH, Isat 3.7 A, 70 mΩ, already in the library)

- Peak current, TI Eq. 3/4, at VBAT = 3.0 V and worst-case load: boost 5.86 × 0.10/(3.0 × 0.64) = 0.31 A; inverter (3.0 + 5.91) × 0.065/(3.0 × 0.64) = 0.30 A.
- Isat 3.7 A exceeds the 2.2 A maximum switch current limit, so the inductor cannot saturate even in a fault. That is the "inductor saturation current too small" item from the mistakes file.
- Ripple current at 3.7 V: boost 3.7 × (5.86 − 3.7)/(3.3 µH × 1.38 MHz × 5.86) = 0.30 A p-p; inverter 3.7 × 5.91/(3.3 µH × 1.38 MHz × 9.61) = 0.50 A p-p.
- 3.3 µH is the low end of the 3.3–6.8 µH range TI says the loop is optimised for; the reference design uses 4.7 µH. If load-step ringing shows up at bring-up, the library's 6.8 µH / 3.6 A SRN6045TA-6R8M (6 × 6 mm) is the alternative.

### 4.5 Ripple and what reaches the amplifiers

- Capacitive ripple on 2 × 10 µF (≈ 18 µF at 6 V bias), TI Eq. 7/8: boost 0.051 × 2.16/(1.38 MHz × 18 µF × 5.86) = 0.8 mV; inverter 0.047 × 5.91/(1.38 MHz × 18 µF × 9.61) = 1.2 mV. With ESR and ESL, TI's scope shots show about 5 mVpp (VPOS = 5.5 V) and 10 mVpp (VNEG = −8 V) in PWM mode.
- FB1 and FB2 are 0 Ω links for now (decided 2026-11-22), so the input filter adds nothing: the 10 µF at each LDO input simply sits in parallel with the pre-regulator's output capacitors. Each link is on a 0402 position. With ferrites there (BLM15PX471SN1D) the filter gives roughly 40 dB at 1.38 MHz (estimate from the bead's ≈ 1 µH low-frequency inductance; not a datasheet figure), and it is what stops the fast switching edges that no LDO rejects.
- TPS7A39 PSRR at 1.4 MHz, read from TI Fig. 5-2/5-3 (150 mA load): about 55 dB positive, about 45 dB negative.
- Net, as built with the 0 Ω links: 10 mV × 0.006 ≈ **60 µVpp** of 1.38 MHz ripple on the negative rail and 5 mV × 0.002 ≈ 10 µVpp on the positive one, against 27–29 µVrms (10 Hz–100 kHz) of LDO noise, plus whatever of the switching edges gets through unfiltered. With ferrites fitted: 10 mV × 0.01 × 0.006 ≈ 0.6 µVpp, and the LDO sets the noise floor. Scope the rails at bring-up and fit the ferrites if the ripple or the edges show. This holds only with ProbeControl's buck off the rail (§1.5 item 1); a buck drawing from `+5V0AMP` puts its switching current on the LDO's output side.
- Power-save mode would raise pre-regulator ripple to 30–50 mVpp at 25–35 kHz, near the filter's own resonance (estimated ≈ 40 kHz), and TI's curves show it gaining at most a couple of percent efficiency at these loads. PSP and PSN are tied low.

### 4.6 Sense, lockout, protection

- VBAT0 = PWR_ON × R3/(R2 + R3) = VBAT/2 (1.5–2.1 V). Fed from `PWR_ON`, so it draws nothing when off and reads 0 V when the latch is off. 50 kΩ source with 100 nF (C4) holds the ADC sample (5 pF/100 nF = 50 ppm).
- UVLO: 3.0 V falling (2.955–3.045 V), 100 mV hysteresis. R4/C5 = 10 kΩ × 1 µF = 10 ms keeps start-up dips from tripping it.
- U4 enable: PWR_ON × R13/(R12 + R13) = PWR_ON × 47k/57k = 2.47 V at VBAT = 3.0 V (threshold 2.2 V) and 3.46 V at 4.2 V, always below U4's INP as its datasheet requires.
- Worst-case battery current (100 mA / 65 mA / 100 mA on +5 V, −5 V and +3V3, cell at 3.0 V): 1.55 W → 0.52 A. F1 holds 1.5 A (1.04 A at 60 °C) with ≤ 0.11 Ω, against 0.15–1.0 Ω for the 0.5 A part in the library. F1 + Q1 drop about 30 mV typical.
- There is no cell-level over-voltage or over-current protection beyond F1. Protected cells are recommended. They are 2 to 5 mm longer than a bare cell, and the clip spacing has to grow by the same amount (§7.1).

### 4.7 Off-state drain

MAX16054 7 µA + boost feedback divider through L1/D1 ≈ 8 µA + TPS7A39 shutdown ≈ 4 µA + MAX40200 disabled 0.7 µA + TPS3840 0.3 µA + TPS65131 0.2 µA ≈ **20 µA**, about 0.18 Ah per year. Not included: reverse leakage of D3 (a few µA, more when warm) and the TPS65131's VPOS-pin current in shutdown, which is not specified. Measure it. Fitting the datasheet's optional P-FET on BSW would remove about half of this at the price of a turn-on inrush pulse; not worth it here.

### 4.8 Efficiency and runtime

Pre-regulator efficiency read from TI's TPS65131 curves at 50 mA: boost ≈ 87 % (Fig. 8-3, 5 V out), inverter ≈ 80 % (between Fig. 8-9 at −4 V and Fig. 8-11 at −10 V).

| | Power at battery |
|---|---|
| + rail: 5.86 V × 94 mA / 0.87 | 0.633 W |
| − rail: 5.91 V × 117 mA / 0.80 | 0.864 W |
| +3V3: 3.3 V × 50 mA / 0.85 (U7, assumed) plus U6 | 0.196 W |
| F1, Q1, contacts (≈ 1.3 %) | 0.022 W |
| **Total** | **1.72 W** (0.48 A at 3.6 V), **71 %** overall |

- 3350 mAh NCR18650GA (≈ 11.5 Wh above 3.0 V): **≈ 6.7 h**. 3000 mAh 30Q (≈ 10.35 Wh): ≈ 6.0 h, only just the TCA requirement R-10 (≥ 6 h); use the 3350 mAh class (TCA review, 2026-12-12). The inverter's efficiency is read at 50 mA; at 117 mA it may be a few points lower. Before the 300 MHz TCA (0.90 W) this was ≈ 13 h.
- Each extra 10 mA costs about 70 mW on a ±5 V rail and 39 mW on +3V3.
- U7's 85 % is an assumption: TI's Fig. 3 plots efficiency only with power-save enabled, and this design runs it at fixed frequency. Each 5 points on U7 is worth about 1 % of runtime.
- If ProbeControl keeps its own buck (R21 not fitted): 0.97 W, about 12 h, and the `+5V0AMP` figures of §1.4's last paragraph apply.

### 4.9 3.3 V path (U6, U7)

- **Regulation.** U7 (TPS63001, fixed 3.3 V) works from 1.8 V to 5.5 V in, so +3V3 holds 3.3 V over the whole cell range and on USB. At the 3.0 V cut-off its input is about 2.9 V (cell minus U6's 32 mV typical, 65 mV maximum at 100 mA). TI rates it for 800 mA at 3.3 V in boost mode above 2.4 V in; the load here peaks at 100 mA.
- **Currents.** Worst-case input current is 3.3 V × 100 mA / (0.85 × 2.9 V) = 0.13 A through U6. Peak inductor current from TI's Eq. 4 at 2.9 V in and 100 mA out, with D = (3.3 − 2.9)/3.3 = 0.12: 0.1/(0.9 × 0.88) + 2.9 × 0.12/(2 × 1.25 MHz × 2.2 µH) = 0.19 A, against L3's 2.7 A saturation and U7's 1.6 A minimum switch limit.
- **Ripple at fixed frequency** (PS/SYNC high, 1.25–1.5 MHz), on C30 + C32 ≈ 18 µF before ESR and ESL. Stepping down from 4.2 V: ΔIL = (4.2 − 3.3) × 0.79/(1.25 MHz × 2.2 µH) = 0.26 A p-p, so 0.26/(8 × 1.25 MHz × 18 µF) ≈ 1.4 mV. Stepping up from 3.0 V: 0.1 × 0.09/(1.25 MHz × 18 µF) = 0.4 mV. ProbeControl's ≈ 80 µF lowers both. While the cell is near 3.3 V the converter alternates between the two modes; TI gives no ripple figure there, so measure it.
- **Parts around U7**, from TI's parts list: L3 = 2.2 µH, C29 = 10 µF at VIN (TI: at least 4.7 µF), C30 + C32 = 2 × 10 µF at VOUT (TI: 15 µF nominal, no upper limit), R22/C31 = 100 Ω/100 nF feeding VINA. FB goes straight to VOUT on the fixed version. The start-up current limit ramps from 400 mA with the output voltage, so the ≈ 100 µF on the rail charges without a surge.
- **Optional output filter.** FB3 and C33 follow C30 and C32. As drawn FB3 is a 0 Ω link and C33 is not fitted, so `+3V3` is U7's output directly (net `V3V3_PRE` ahead of FB3). With a 0402 ferrite at FB3 and 10 µF at C33 the 1.25–1.5 MHz ripple and the switching edges are filtered further. U7 regulates at its own pin, ahead of FB3, so a ferrite's resistance then lowers `+3V3` by its drop: about 20 mV at 100 mA for a 0.2 Ω part. The rail no longer sits exactly at 3.3 V under load in that case.
- **Enable and mode.** EN and PS/SYNC are tied to `V3V3_IN`: U7 runs whenever it has an input, at fixed frequency. Tying PS/SYNC low instead would raise light-load efficiency at the price of burst ripple at tens of kHz. When `PWR_ON` drops, U6 blocks, U7 runs on until C29 falls to its 1.5–1.8 V lockout (well under a millisecond), then disconnects its output.
- **Two switchers close in frequency.** U7 free-runs at 1.25–1.5 MHz and U3 nominally at 1.38 MHz, so they can beat anywhere below about 250 kHz. Look for it at bring-up. U7's PS/SYNC accepts a 1.25–1.8 MHz clock if they ever need separating, and the 2.4 MHz TPS63031 is the alternative part.
- **On USB** at 100 mA out: U7 draws about 86 mA, so 5.0 − 0.19 (R20) − 0.30 (D7) = 4.5 V in and it steps down. With a 5.25 V VBUS and no load the input is about 5.05 V, inside U7's 5.5 V rating; at a 4.4 V VBUS it is 3.9 V. With the latch on, the cell supplies +3V3 instead whenever VBAT − 0.03 V is higher than that.
- **Hot-plug.** Cable inductance (≈ 1 µH) against C29 gives Z0 ≈ 0.32 Ω; with R20 the damping factor is about 3.5, so no overshoot. `V3V3_IN` stays under 5.3 V against absolute maxima of 6 V (U6) and 7 V (U7). C27 sits ahead of R20 and can ring toward twice VBUS for a moment; it is a 50 V part.
- **Reverse paths.** With USB higher than the cell, U6 takes at most 1.5 µA from VBAT and 3.5 µA from its output (datasheet, 0.1 V reverse). D7 keeps the cell off the USB connector.
- **U6's capacitors.** It wants at least 0.33 µF on each side and, with 10 µF on its output, about a tenth of that at its input pin: C28 = 1 µF, C29 = 10 µF. C29 carries U7's input pulses, so U6 sees nearly steady current.
- **U6's enable** has an internal pull-up and a 1.2 V high threshold, so `PWR_ON` must be driven low to hold it off. U1's output is push-pull and is low through power-up.

## 5. Schematic, sheet by sheet

One drawing per IC or block, then its pins and the parts around it. Net names are the labels to type; names in a flag continue on another sheet. The Library column gives the Part Name to search for in the Components panel. Every part is in the ComponentLibrary working copy (§7.1); The cell clips carry the tag **footprint drawn 22 Nov, check against a part** (§7.1).

In the drawings: red flag = supply rail, dark-red flag = net to another sheet, green = stacking-bus net, × = leave unconnected, dashed = optional, ground symbol = `GND` (ProbeControl calls the same net COM).

### 5.1 BT1 · BT2 · F1 · Q1 · Battery input

Two cell clips, resettable fuse and reverse-polarity FET. Output is VBAT.

![Battery input and reverse-polarity protection](schematic/battery.svg)

| Ref | Value | Library part | Connects |
|---|---|---|---|
| BT1 | 18650 clip, Keystone 54, + end | `Holder,Tab,Cell,18650,Thru,Keystone 54` (footprint drawn 22 Nov, check against a part) | all three legs `BAT_P` |
| BT2 | 18650 clip, Keystone 54, − end | `Holder,Tab,Cell,18650,Thru,Keystone 54` | all three legs `GND` |
| F1 | PTC, 1.5 A hold, 8 V | `PTC,8V,1.5A,1812` | `BAT_P` → `VBAT_F` |
| Q1 | P-FET DMG2305UX-7 | `MOSFET,P Ch,20V,4.2A,SOT23` | pin 3 D `VBAT_F` · pin 2 S `VBAT` · pin 1 G to R1 |
| R1 | 10 kΩ | `RES,10k,1%,0.063W,0402` | Q1 gate → `GND` |
| C1 | 10 µF 50 V 1206 | `CAP,Cer,10uF,50VDC,X5R,1206` | `VBAT` → `GND` |
| C2 | 100 nF | `CAP,Cer,100nF,10%,50V,X7R,0402` | `VBAT` → `GND` |
| TP1 | test point | `Testpoint,Pad,SMD` | on `VBAT` |

- Drain faces the cell. With the cell reversed the gate is never below the source, so Q1 stays off and its body diode blocks.
- The two clips face each other with their front-leg rows 47.0 mm apart (Keystone mounting detail for a 65 mm cell). They are identical parts, so the silkscreen has to mark + and −. The symbol is the library's existing single-contact symbol `Holder,Tab,Cell,21700,SMD`.
- F1 is not the 0.5 A PTC already in the library: that one is 0.15 to 1.0 Ω, this one is at most 0.11 Ω.

### 5.2 U1 · MAX16054AZT+T

Push-on / push-off latch. Turns the board on and off from the button on ProbeControl.

![U1 MAX16054 power latch](schematic/u1-max16054.svg)

| Pin | Name | Net | Connects to |
|---|---|---|---|
| 1 | IN | `BTN_N` | Button node: SW1, and the bus button line `CMN.AMP_EN` (J1 pin 5) through the 0 Ω link R23. Internal 63 kΩ pull-up, no external resistor. |
| 2 | GND | `GND` |  |
| 3 | CLEAR | `UVLO` | From U2 pin 1. High forces the latch off. |
| 4 | /OUT | n.c. | No ERC marker. |
| 5 | OUT | `PWR_ON` | To U3 pins 8 and 10, R12 (U4 enable) and R2 (battery sense). |
| 6 | VCC | `VBAT` | C3 right at the pin. |

| Ref | Value | Library part | Connects |
|---|---|---|---|
| U1 | MAX16054AZT+T | `MAX16054AZT+T` | see pins |
| C3 | 100 nF | `CAP,Cer,100nF,10%,50V,X7R,0402` | `VBAT` → `GND` |
| R2 | 100 kΩ | `RES,100k,1%,0.063W,0402` | `PWR_ON` → `CMN.VBAT0` |
| R3 | 100 kΩ | `RES,100k,1%,0.063W,0402` | `CMN.VBAT0` → `GND` |
| C4 | 100 nF | `CAP,Cer,100nF,10%,50V,X7R,0402` | `CMN.VBAT0` → `GND` |
| SW1 | tactile switch, optional | `Switch,Tactile,SPST-NO,SMD,H1.5` | pins 3, 4 `BTN_N` · pins 1, 2 `GND` |
| R23 | 0 Ω link | `RES,0R0,0402` | pin 1 `CMN.AMP_EN` · pin 2 `BTN_N` |
| TP2 | test point | `Testpoint,Pad,SMD` | on `PWR_ON` |

- Each button press toggles PWR_ON. The latch powers up off.
- CMN.VBAT0 reads VBAT/2 while the board is on and 0 V while it is off.
- ProbeControl's 10 kΩ from the button node to ground (R12 in its board file of 2026-11-23, R14 before that) must not be fitted, otherwise the bus line never rises: it rests at about 15 % of VBAT against U1's pull-up.
- R23 (added 2026-12-04) joins the bus button line to the latch. Fitted, ProbeControl's button and SW1 both work. Left out, the latch ignores the bus line and only SW1 switches the board, which is how to run it against a ProbeControl that still has that 10 kΩ.
- SW1 is on `BTN_N`, so it works with or without R23. In the stack it sits under ProbeControl; an edge-mounted switch is needed if it is to be the working button.

### 5.3 U2 · TPS3840PH30DBVR

Forces the latch off when the cell falls below 3.0 V. Releases at 3.1 V.

![U2 TPS3840PH30 under-voltage lockout](schematic/u2-tps3840.svg)

| Pin | Name | Net | Connects to |
|---|---|---|---|
| 1 | RESET | `UVLO` | To U1 pin 3. High when VBAT is under 3.0 V or MR is low. |
| 2 | VDD | `VBAT_SNS` | VBAT through R4, C5 to GND. |
| 3 | GND | `GND` |  |
| 4 | MR | `KILL_N` | Q2 drain (Q2 not fitted, see below), so open: the pin has its own 100 kΩ pull-up. |
| 5 | CT | n.c. | No ERC marker. |

| Ref | Value | Library part | Connects |
|---|---|---|---|
| U2 | TPS3840PH30DBVR | `TPS3840PH30DBVR` | see pins |
| R4 | 10 kΩ | `RES,10k,1%,0.063W,0402` | `VBAT` → `VBAT_SNS` |
| C5 | 1 µF | `CAP,Cer,1uF,10%,10V,X7R,0402` | `VBAT_SNS` → `GND` |
| Q2 | N-FET NTE4153NT1G, not fitted | `MOSFET,N Ch,20V,915mA` | pin 3 D `KILL_N` · pin 2 S `GND` · pin 1 G to R5 and R6 |
| R5 | Omit | `RES,Omit,0402` (was `RES,1k,1%,0.063W,0402`) | `CMN.GPIO1` → Q2 gate |
| R6 | 100 kΩ, not fitted | `RES,100k,1%,0.063W,0402` | Q2 gate → `GND` |

- R4 and C5 are a 10 ms filter so start-up dips do not trip the lockout.
- **The firmware power-off is not fitted (2026-12-12).** CMN.GPIO1 is the TCA's 1 kHz probe-compensation output (TCA R64 to J11), so with Q2 and R5 fitted the head would switch itself off as soon as the compensation signal runs. Found in the TCA schematic review (2026-12-11_bfa5fe6, finding F-004). R5 is Omit on the sheet; Q2 and R6 are left unfitted (the library has no Omit row for the FET). Without R5, Q2's gate sits on R6 to GND, so fitting Q2 by mistake does nothing. A firmware power-off would need another bus line.

### 5.4 U3 · TPS65131RGER

Makes +5.86 V and −5.91 V from the cell at a fixed 1.38 MHz.

![U3 TPS65131 +/-5.9 V pre-regulator](schematic/u3-tps65131.svg)

| Pin | Name | Net | Connects to |
|---|---|---|---|
| 1, 24 | INP | `SW_P` | Boost switch node: L1 and the anode of D1. |
| 2, 3 | PGND | `GND` |  |
| 4 | VIN | `VIN_F` | VBAT through R7, C6 to GND. |
| 5, 6 | INN | `VBAT` | Inverter input. C7 at the pins. |
| 7 | BSW | n.c. | No ERC marker. |
| 8 | ENP | `PWR_ON` |  |
| 9 | PSP | `GND` | Low = power-save off. |
| 10 | ENN | `PWR_ON` |  |
| 11 | PSN | `GND` | Low = power-save off. |
| 12, 20 | NC | n.c. | No ERC marker. |
| 13, 14 | OUTN | `SW_N` | Inverter switch node: L2 and the cathode of D2. |
| 15 | VNEG | `VNEG_PRE` |  |
| 16 | FBN | `PRE_FBN` | R11 from VNEG_PRE, R10 to VREF. |
| 17 | VREF | `VREF` | C12 to GND, R10 to PRE_FBN. |
| 18 | CN |  | C17 to GND. |
| 19 | AGND | `GND` |  |
| 21 | CP |  | C16 to GND. |
| 22 | FBP | `PRE_FBP` | R8 from VPOS_PRE, R9 to GND. |
| 23 | VPOS | `VPOS_PRE` |  |
| pad | thermal pad | `GND` |  |

| Ref | Value | Library part | Connects |
|---|---|---|---|
| U3 | TPS65131RGER | `TPS65131RGER` | see pins |
| R7 | 100 Ω | `RES,100R,1%,0.063W,0402` | `VBAT` → `VIN_F` |
| C6 | 100 nF | `CAP,Cer,100nF,10%,50V,X7R,0402` | `VIN_F` → `GND` |
| C7 | 10 µF 50 V 1206 | `CAP,Cer,10uF,50VDC,X5R,1206` | `VBAT` → `GND`, at pins 5 and 6 |
| C8 | 10 µF 50 V 1206 | `CAP,Cer,10uF,50VDC,X5R,1206` | `VBAT` → `GND`, at L1 |
| L1 | 3.3 µH, 3.7 A sat | `IND,3.3uH,2.5A,70mR,CKNR4018Z-3R3MC,4x4mm` | `VBAT` → `SW_P` |
| D1 | Schottky PMEG2010AEBF | `DIODE,Schottky,20V,1A,SOD523` | anode `SW_P` · cathode `VPOS_PRE` |
| C9 | 10 µF 50 V 1206 | `CAP,Cer,10uF,50VDC,X5R,1206` | `VPOS_PRE` → `GND` |
| C10 | 10 µF 50 V 1206 | `CAP,Cer,10uF,50VDC,X5R,1206` | `VPOS_PRE` → `GND` |
| R8 | 383 kΩ 0.1 % | `RES,383k,0.1%,0.063W,0402` | `VPOS_PRE` → `PRE_FBP` |
| R9 | 100 kΩ 0.1 % | `RES,100k,0.1%,0.063W,0402` | `PRE_FBP` → `GND` |
| C11 | 18 pF C0G | `CAP,Cer,18pF,5%,25VDC,C0G,0402` | across R8 |
| C12 | 220 nF | `CAP,Cer,220nF,10%,16V,X7R,0402` | `VREF` → `GND` |
| R10 | 86.6 kΩ 0.1 % | `RES,86k6,0.1%,0.063W,0402` | `VREF` → `PRE_FBN` |
| R11 | 422 kΩ 0.1 % | `RES,422k,0.1%,0.063W,0402` | `PRE_FBN` → `VNEG_PRE` |
| C13 | 18 pF C0G | `CAP,Cer,18pF,5%,25VDC,C0G,0402` | across R11 |
| C14 | 10 µF 50 V 1206 | `CAP,Cer,10uF,50VDC,X5R,1206` | `VNEG_PRE` → `GND` |
| C15 | 10 µF 50 V 1206 | `CAP,Cer,10uF,50VDC,X5R,1206` | `VNEG_PRE` → `GND` |
| L2 | 3.3 µH, 3.7 A sat | `IND,3.3uH,2.5A,70mR,CKNR4018Z-3R3MC,4x4mm` | `SW_N` → `GND` |
| D2 | Schottky PMEG2010AEBF | `DIODE,Schottky,20V,1A,SOD523` | anode `VNEG_PRE` · cathode `SW_N` |
| C16 | 10 nF | `CAP,Cer,10nF,10%,25V,X7R,0402` | pin 21 CP → `GND` |
| C17 | 4.7 nF C0G | `CAP,Cer,4.7nF,5%,50V,C0G,0402` | pin 18 CN → `GND` |
| TP3 | test point | `Testpoint,Pad,SMD` | on `VPOS_PRE` |
| TP4 | test point | `Testpoint,Pad,SMD` | on `VNEG_PRE` |

- VPOS_PRE = 1.213 V × (1 + R8/R9) = 5.86 V. VNEG_PRE = −1.213 V × R11/R10 = −5.91 V.
- The lower inverter resistor R10 returns to VREF, not to GND.
- D2 points "backwards": its cathode is on the switch node.
- Footprint is the library's existing SEMTECH_MLPQ24-4X4 (same 4 × 4 mm, 0.5 mm pitch, 2.45 mm thermal pad as TI RGE0024B). The thermal pad is pin 25.

### 5.5 U4 · TPS7A3901DSCR

Filters the pre-regulator outputs and regulates the two amplifier rails.

![U4 TPS7A3901 +/-5.0 V low-noise regulator](schematic/u4-tps7a39.svg)

| Pin | Name | Net | Connects to |
|---|---|---|---|
| 1 | INP | `VPOS_F` | VPOS_PRE through FB1 (a 0 Ω link for now). C18 and C19 at the pin. |
| 2 | EN | `LDO_EN` | PWR_ON through R12, R13 to GND. |
| 3 | NR/SS |  | C22 to GND. Sets an 18 ms soft-start. |
| 4 | GND | `GND` |  |
| 5 | INN | `VNEG_F` | VNEG_PRE through FB2 (a 0 Ω link for now). C20 and C21 at the pin. |
| 6 | OUTN | `-5V0AMP` |  |
| 7 | FBN | `LDO_FBN` | R16 from −5V0AMP, R17 to BUF. |
| 8 | BUF |  | R17 only. |
| 9 | FBP | `LDO_FBP` | R14 from +5V0AMP, R15 to GND. |
| 10 | OUTP | `+5V0AMP` |  |
| pad | thermal pad | `GND` |  |

| Ref | Value | Library part | Connects |
|---|---|---|---|
| U4 | TPS7A3901DSCR | `TPS7A3901DSCR` | see pins |
| FB1 | 0 Ω link in a 0402 ferrite position | `RES,0R0,0402` | `VPOS_PRE` → `VPOS_F` |
| C18 | 10 µF 50 V 1206 | `CAP,Cer,10uF,50VDC,X5R,1206` | `VPOS_F` → `GND` |
| C19 | 100 nF | `CAP,Cer,100nF,10%,50V,X7R,0402` | `VPOS_F` → `GND` |
| FB2 | 0 Ω link in a 0402 ferrite position | `RES,0R0,0402` | `VNEG_PRE` → `VNEG_F` |
| C20 | 10 µF 50 V 1206 | `CAP,Cer,10uF,50VDC,X5R,1206` | `VNEG_F` → `GND` |
| C21 | 100 nF | `CAP,Cer,100nF,10%,50V,X7R,0402` | `VNEG_F` → `GND` |
| R12 | 10 kΩ | `RES,10k,1%,0.063W,0402` | `PWR_ON` → `LDO_EN` |
| R13 | 47 kΩ | `RES,47k,1%,0.1W,0402` | `LDO_EN` → `GND` |
| C22 | 100 nF | `CAP,Cer,100nF,10%,50V,X7R,0402` | pin 3 NR/SS → `GND` |
| R14 | 32.4 kΩ 0.1 % | `RES,32k4,0.1%,0.063W,0402` | `+5V0AMP` → `LDO_FBP` |
| R15 | 10 kΩ 0.1 % | `RES,10k,0.1%,0.063W,0402` | `LDO_FBP` → `GND` |
| C23 | 10 nF | `CAP,Cer,10nF,10%,25V,X7R,0402` | across R14 |
| R16 | 42.2 kΩ 0.1 % | `RES,42k2,0.1%,0.063W,0402` | `-5V0AMP` → `LDO_FBN` |
| R17 | 10 kΩ 0.1 % | `RES,10k,0.1%,0.063W,0402` | `LDO_FBN` → pin 8 BUF |
| C24 | 10 nF | `CAP,Cer,10nF,10%,25V,X7R,0402` | across R16 |
| C25 | 10 µF 50 V 1206 | `CAP,Cer,10uF,50VDC,X5R,1206` | `+5V0AMP` → `GND` |
| C26 | 10 µF 50 V 1206 | `CAP,Cer,10uF,50VDC,X5R,1206` | `-5V0AMP` → `GND` |
| D3 | Schottky PMEG2010AEBF | `DIODE,Schottky,20V,1A,SOD523` | anode `+5V0AMP` · cathode `VPOS_F` |
| D4 | Schottky PMEG2010AEBF | `DIODE,Schottky,20V,1A,SOD523` | anode `VNEG_F` · cathode `-5V0AMP` |
| D5 | Schottky PMEG2010AEBF | `DIODE,Schottky,20V,1A,SOD523` | anode `GND` · cathode `+5V0AMP` |
| D6 | Schottky PMEG2010AEBF | `DIODE,Schottky,20V,1A,SOD523` | anode `-5V0AMP` · cathode `GND` |
| TP5 | test point | `Testpoint,Pad,SMD` | on `+5V0AMP` |
| TP6 | test point | `Testpoint,Pad,SMD` | on `-5V0AMP` |

- +5V0AMP = 1.188 V × (1 + R14/R15) = 5.04 V. −5V0AMP = −1.19 V × R16/R17 = −5.02 V.
- D3 and D4 are the reverse-current diodes from the TPS7A39 datasheet (Fig. 7-6), the "IMPORTANT" item in OpticalProbeHead Mistakes.txt.
- D5 and D6 stop a rail being dragged past GND through the loads if the other rail is missing.
- The negative feedback resistor R17 returns to BUF (pin 8), not to GND.
- FB1 and FB2 are 0 Ω links for now, so U3's ripple reaches U4's inputs unfiltered. Each sits on a 0402 position: fit a ferrite there (library part Ferrite,470R@100MHz,0402, BLM15PX471SN1D) if the rails need more filtering.

### 5.6 U6 · U7 · 3.3 V rail: MAX40200AUK+T and TPS63001DRCR

Makes +3V3 for ProbeControl and holds it at 3.3 V down to the cutoff, from the cell when the board is on or from USB when a cable is plugged in.

![U6 MAX40200 and U7 TPS63001 3.3 V rail](schematic/3v3-u6-u7.svg)

| Pin | Name | Net | Connects to |
|---|---|---|---|
| U6 1 | VDD | `VBAT` | C28 at the pin. |
| U6 2 | GND | `GND` |  |
| U6 3 | EN | `PWR_ON` | From U1 pin 5. Low blocks the cell in both directions. |
| U6 4 | N.C. | n.c. | No ERC marker. |
| U6 5 | OUT | `V3V3_IN` | Joins the D7 cathode. C29 here. |
| U7 1 | VOUT | `V3V3_PRE` | C30 and C32 at the pin, then FB3 to +3V3. |
| U7 2 | L2 | `L3_B` | One end of L3. |
| U7 3 | PGND | `GND` |  |
| U7 4 | L1 | `L3_A` | Other end of L3. |
| U7 5 | VIN | `V3V3_IN` | C29 at the pin. |
| U7 6 | EN | `V3V3_IN` | Tied to the input, so U7 runs whenever it has an input. |
| U7 7 | PS/SYNC | `V3V3_IN` | High = power-save off, fixed switching frequency. |
| U7 8 | VINA | `U7_VINA` | R22 from V3V3_IN, C31 to GND. |
| U7 9 | GND | `GND` |  |
| U7 10 | FB | `V3V3_PRE` | Straight to VOUT on this fixed 3.3 V version, ahead of FB3. |
| U7 pad | thermal pad | `GND` |  |

| Ref | Value | Library part | Connects |
|---|---|---|---|
| U6 | ideal diode MAX40200AUK+T | `MAX40200AUK+T` | see pins |
| U7 | 3.3 V buck-boost TPS63001DRCR | `TPS63001DRCR` | see pins |
| C28 | 1 µF | `CAP,Cer,1uF,10%,10V,X7R,0402` | `VBAT` → `GND`, at U6 pin 1 |
| R20 | 2.2 Ω | `RES,2R2,5%,0.063W,0402` | `VBUS` → `VBUS_R` |
| D7 | Schottky PMEG2010AEBF | `DIODE,Schottky,20V,1A,SOD523` | anode `VBUS_R` · cathode `V3V3_IN` |
| C29 | 10 µF 50 V 1206 | `CAP,Cer,10uF,50VDC,X5R,1206` | `V3V3_IN` → `GND`, at U7 pin 5 |
| R22 | 100 Ω | `RES,100R,1%,0.063W,0402` | `V3V3_IN` → `U7_VINA` |
| C31 | 100 nF | `CAP,Cer,100nF,10%,50V,X7R,0402` | `U7_VINA` → `GND` |
| L3 | 2.2 µH, 2.7 A sat | `IND,2.2uH,2.7A,60mR,NR4018T2R2M,4x4mm` | `L3_A` → `L3_B` |
| C30 | 10 µF 50 V 1206 | `CAP,Cer,10uF,50VDC,X5R,1206` | `V3V3_PRE` → `GND` |
| C32 | 10 µF 50 V 1206 | `CAP,Cer,10uF,50VDC,X5R,1206` | `V3V3_PRE` → `GND` |
| FB3 | 0 Ω link in a 0402 ferrite position | `RES,0R0,0402` | `V3V3_PRE` → `+3V3` |
| C33 | 10 µF 50 V 1206, not fitted | `CAP,Cer,10uF,50VDC,X5R,1206` | `+3V3` → `GND` |
| R21 | 0 Ω link | `RES,0R0,0402` | `+3V3` → `CMN.VBAT1` |
| TP9 | test point | `Testpoint,Pad,SMD` | on `V3V3_IN` |
| TP10 | test point | `Testpoint,Pad,SMD` | on `+3V3` |

- U7 is a buck-boost converter: it steps down when its input is above 3.3 V and steps up when it is below, so +3V3 stays at 3.3 V all the way to the 3.0 V cutoff.
- With USB plugged in, V3V3_IN sits near 4.5 V, above the cell, so U6 blocks. USB runs the MCU and never charges or drains the cell.
- Fit R21 only once ProbeControl takes 3.3 V from bus pin 12 and its own converter is left off. With R21 out, the board behaves as it did without this rail.
- U7 sits on the same footprint as U4 (TEXASINSTRUMENTS_PKG_DSC0010J): a 3 × 3 mm, 10-pin, 0.5 mm pitch body with the thermal pad as pin 11. Check it against TI's DRC package drawing.
- L3 uses the same 4 × 4 mm footprint as L1 and L2.
- FB3 and C33 are an optional output filter. As drawn FB3 is a 0 Ω link and C33 is not fitted, so +3V3 is U7's output directly. To filter further, fit a 0402 ferrite at FB3 and 10 µF at C33. U7 regulates ahead of FB3, so a ferrite's resistance then lowers +3V3 by its drop: about 20 mV at 100 mA for a 0.2 Ω part.

### 5.7 J5 · U5 · USB-C and TPD4E1U06DBVR

USB 2.0 data from the receptacle to the bus, with ESD clamps on D+, D− and CC. VBUS goes to the 3.3 V sheet. U5's four channels are identical, so the nets may be swapped between pins 1, 3, 4 and 6 to suit the routing.

![J5 USB-C receptacle and U5 TPD4E1U06 ESD array](schematic/usb-j5-u5.svg)

| Pin | Name | Net | Connects to |
|---|---|---|---|
| J5 A4, A9, B4, B9 | VBUS | `VBUS` | C27, TP7, and R20 on the 3.3 V sheet. |
| J5 A6, B6 | D+ | `CMN.USB_DP` | To U5 pin 1 and bus J1/J3 pin 12. |
| J5 A7, B7 | D− | `CMN.USB_DM` | To U5 pin 6 and bus J1/J3 pin 14. |
| J5 A5 | CC1 | `CC1` | R18 to GND, U5 pin 3. |
| J5 B5 | CC2 | `CC2` | R19 to GND, U5 pin 4. |
| J5 A8, B8 | SBU | n.c. | No ERC markers. |
| J5 A1, A12, B1, B12, shell | GND | `GND` |  |
| U5 1 | D1+ | `CMN.USB_DP` |  |
| U5 6 | D1− | `CMN.USB_DM` |  |
| U5 3 | D2+ | `CC1` |  |
| U5 4 | D2− | `CC2` |  |
| U5 2 | GND | `GND` |  |
| U5 5 | NC | n.c. | No ERC marker. |

| Ref | Value | Library part | Connects |
|---|---|---|---|
| J5 | USB-C receptacle USB4110-GF-A | `Conn,USB-C,SMD` | see pins |
| U5 | ESD array TPD4E1U06DBVR (SOT-23-6) | `TPD4E1U06DBVR` | see pins |
| R18 | 5.11 kΩ | `RES,5k11,1%,0.063W,0402` | `CC1` → `GND` |
| R19 | 5.11 kΩ | `RES,5k11,1%,0.063W,0402` | `CC2` → `GND` |
| C27 | 100 nF | `CAP,Cer,100nF,10%,50V,X7R,0402` | `VBUS` → `GND` |
| TP7 | test point | `Testpoint,Pad,SMD` | on `VBUS` |

- USB powers the 3.3 V rail only, so the MCU can be programmed with the board off. The ±5 V rails always come from the cell.
- Never plug USB in while the probe is on a live or floating DUT: USB ground is GND, so the probe is no longer isolated.
- On the library symbol VBUS is pins A4/B9 and A9/B4, GND is A1/B12 and A12/B1, the shell is pin 0, D+ is A6 and B6, D− is A7 and B7.

### 5.8 J1 to J4 · Stacking connectors

The two 2×8, 1.27 mm bus connector pairs shared with ProbeControl and TCA.

![J1-J4 stacking connectors](schematic/bus-j1-j4.svg)

| Pin | Name | Net | Connects to |
|---|---|---|---|
| J1/J3 pin 5 |  | `CMN.AMP_EN` | To R23, then `BTN_N` to U1 pin 1 and SW1. |
| J1/J3 pin 12 |  | `CMN.USB_DP` | From J5 D+. |
| J1/J3 pin 14 |  | `CMN.USB_DM` | From J5 D−. |
| J1/J3 pin 4 |  | `CMN.GPIO1` | To R5, which is Omit (§5.3): the TCA uses this line for its probe-comp output. |
| J1/J3 pins 7, 10, 16 |  | `GND` |  |
| J2/J4 pins 1, 3, 5 |  | `+5V0AMP` | From U4 pin 10. |
| J2/J4 pins 2, 4, 6 |  | `-5V0AMP` | From U4 pin 6. |
| J2/J4 pin 10 |  | `CMN.VBAT0` | From R2/R3. |
| J2/J4 pin 12 |  | `CMN.VBAT1` | +3V3 out, through R21. |
| J2/J4 pins 7, 8, 16 |  | `GND` |  |

| Ref | Value | Library part | Connects |
|---|---|---|---|
| J1, J2 | 2×8 header, 1.27 mm | `CONN,Hdr,2x8 Pin,1.27mm,SMD` | top side |
| J3, J4 | 2×8 socket, 1.27 mm | `CONN,Rcpt,2x8 Pin,1.27mm,SMD` | bottom side, same nets as J1, J2 |
| TP8 | test point | `Testpoint,Pad,SMD` | on `GND` |

- Copy J1 to J4 with their placement out of ProbeControl.PcbDoc so the 25.00 mm spacing, rotation and pin 1 match.
- At the end of the stack, fit only the side that mates.
- Bus pin J2/J4-12 keeps its bus name CMN.VBAT1 but carries +3V3 once R21 is fitted. ProbeControl has to connect that pin to its 3.3 V rail.

#### Test taps on the bus (added 2026-12-05)

Every non-ground net of J1 and J2 has an optional tap on the Connectors sheet: a 953 Ω resistor (`RES,953R,1%,0.063W,0402`) to a U.FL receptacle (`Conn,RF,U.FL,Rcpt,50R,SMD`, Hirose U.FL-R-SMT-1(80), LCSC C88374, shell on `GND`). Into a 50 Ω scope input that is a 20:1 divider (1003 Ω total). Intended layout: U.FL and resistor both on the battery side, the resistor directly behind its connector pin through a via, the U.FL on a long board edge. Leave a resistor out and its trace and U.FL are off the net.

| Pin | Net | Resistor | U.FL |
|---|---|---|---|
| J1-1 | `CMN.FIBER_RX` | R24 | J6 |
| J1-2 | `CMN.GPIO0` | R25 | J7 |
| J1-3 | `CMN.FIBER_TX` | R26 | J8 |
| J1-4 | `CMN.GPIO1` | R27 | J9 |
| J1-5 | `CMN.AMP_EN` | R28 | J10 |
| J1-6 | `CMN.I2C4_SCL` | R29 | J11 |
| J1-8 | `CMN.I2C4_SDA` | R30 | J12 |
| J1-9 | `CMN.SPI1_CS1` | R31 | J13 |
| J1-11 | `CMN.SPI1_MISO` | R32 | J14 |
| J1-12 | `CMN.USB_DP` | R33 | J15 |
| J1-13 | `CMN.SPI1_MOSI` | R34 | J16 |
| J1-14 | `CMN.USB_DM` | R35 | J17 |
| J1-15 | `CMN.SPI1_SCK` | R36 | J18 |
| J2-1, 3, 5 | `+5V0AMP` | R37 | J19 |
| J2-2, 4, 6 | `-5V0AMP` | R38 | J20 |
| J2-9 | `CMN.AN0` | R39 | J21 |
| J2-10 | `+3V3` | R40 | J22 |
| J2-11 | `CMN.AN1` | R41 | J23 |
| J2-12 | `CMN.VBAT1` | R42 | J24 |
| J2-13 | `CMN.AN2` | R43 | J25 |
| J2-14 | `CMN.ADC1_SPR` | R44 | J26 |
| J2-15 | `CMN.AN3` | R45 | J27 |

- With a 50 Ω input connected, a tap loads its net with 1 kΩ to ground. That is fine on the rails (5 mA) and on driven logic lines. It pulls down lines that are only pulled up (`CMN.I2C4_SCL`, `CMN.I2C4_SDA`, `CMN.AMP_EN` against U1's 63 kΩ, USB D+ at idle) and loads the analog lines. On those use a 1 MΩ input: the tap is then 953 Ω in series with the cable, about 1.7 MHz of bandwidth with 1 m of cable.
- Pin nets in this table are read from the sheet on 2026-12-05 (J2 pin 10 is `+3V3`, pin 12 is `CMN.VBAT1`; the pin table above predates that swap).
- On the PCB since 2026-12-05, all on the battery side: 19 taps are placed (resistor behind or right beside its pin with a via at the pad, U.FL on a long edge, signal pad inwards); the resistor-to-U.FL runs and the U.FL ground pads are not routed yet. Three taps are parked above the outline: R39/J21 (`CMN.AN0`) and R40/J22 (`+3V3`), because the bottom-layer VBUS pour covers the row behind J2 pins 9 and 10, and R44/J26 (`CMN.ADC1_SPR`), because the long edges hold 19 U.FLs with the VBAT and −5V0AMP pours where they are. R24, R25, R27, R41 and R42 sit up to 0.5 mm off their pin's row to clear the VBUS pour; R34 and R36 sit just outside J1 because the USB pair runs behind pins 13 and 15.

### 5.9 Nets that cross sheets

| Net | From | To |
|---|---|---|
| `VBAT` | Q1 pin 2 | U1 pin 6, R4, U3 pins 5 and 6, R7, L1 with C8, U6 pin 1 with C28 |
| `PWR_ON` | U1 pin 5 | U3 pins 8 and 10, R12, R2, U6 pin 3 |
| `VBUS` | J5 A4, A9, B4, B9 | C27, TP7, R20 |
| `CMN.VBAT1` | R21 (from +3V3) | J2/J4 pin 12 |
| `UVLO` | U2 pin 1 | U1 pin 3 |
| `VPOS_PRE` | D1 cathode, U3 pin 23 | FB1 |
| `VNEG_PRE` | D2 anode, U3 pin 15 | FB2 |
| `+5V0AMP` | U4 pin 10 | J2/J4 pins 1, 3, 5 |
| `-5V0AMP` | U4 pin 6 | J2/J4 pins 2, 4, 6 |
| `CMN.AMP_EN` | J1/J3 pin 5 | R23 pin 1 (R23 pin 2 is `BTN_N`: U1 pin 1, SW1) |
| `CMN.VBAT0` | R2 / R3 | J2/J4 pin 10 |
| `CMN.USB_DP` | J5 A6, B6 | U5 pin 1, J1/J3 pin 12 |
| `CMN.USB_DM` | J5 A7, B7 | U5 pin 6, J1/J3 pin 14 |
| `CMN.GPIO1` | J1/J3 pin 4 | R5 (Omit) |

Totals: 7 ICs, 2 FETs, 7 Schottkys, 3 inductors, 15 × 10 µF (C33 not fitted), about 50 small passives including the three 0 Ω links in the ferrite positions (FB1 to FB3). 97 parts including test points, with the link R23 added on 2026-12-04. The sheets in `Altium/` hold 95: J3 and J4 were deleted from the Connectors sheet by hand on 2026-11-22.

## 6. Layout notes

- Four layers with an unbroken `GND` plane on layer 2 is enough (JLC04161H-7628); the six-layer stack the other boards use also works.
- Put U3, L1, L2, D1, D2 and C7–C10, C14, C15 at the board end farthest from J2 and from the TCA's input end. Keep `SW_P` and `SW_N` copper as small as the pads allow, and the loops C8–L1–U3–D1–C9 and C7–U3–D2–C14 tight, all on one side. Feedback parts next to pins 16/17/22, away from the switch nodes. Via-stitch U3's pad to the plane.
- FB1/FB2 and U4 sit between the switcher and J2, so current flows switcher → filter → LDO → connector without doubling back. U4's capacitors on the same side as U4, no vias between capacitor and pin, pad stitched to the plane. Keep FB1, FB2 and FB3 as 0402 positions in series with the current path, so a ferrite can replace each link; FB3 and C33 go at U7's output, ahead of the trace to J2.
- C25/C26 close to J2 pins 1–6.
- USB D+/D− as a short pair J5 → U5 → J1. Put J5 with its mouth at a board edge: a USB-C overmould can be 6.5 mm thick. The clips do not overhang the board, so a short end is possible as well.
- U7 with L3 is a second switcher. Put it at the switcher end of the board beside U3, away from J2 pins 1–6 and U4's outputs. Keep C29 tight to pins 5 and 3, C30 and C32 tight to pins 1 and 3, L3 against pins 4 and 2, and R22/C31 at pin 8. Join GND (pin 9) and PGND (pin 3) at one point under the part, as TI asks. U6 and C28 sit beside it; only the quiet `+3V3` trace runs on to J2 pin 12.
- Cell clips on the outer face, nothing else there. Before layout, load the ProbeControl step model and check the 6.1 mm gap, especially under its bottom-side switches.

### 6.1 First placement (2026-11-22)

A placement of every part, with no tracks, was written into `Altium/PCB1.PcbDoc` on 2026-11-22 at 17:04, with the board closed in Altium; the file as it was before is `Altium/PCB1 before placement.PcbDoc`. [Altium/PlaceParts.pas](Altium/PlaceParts.pas) is an Altium script holding the same positions (File → Run Script, with `PCB1.PcbDoc` active); it is not needed unless the placement has to be applied again. [Altium/PlaceParts-preview.png](Altium/PlaceParts-preview.png) shows the result. Coordinates are from the lower-left corner of the 75 × 25 mm outline. J1, J2 and the two clips stay where they were placed by hand (board as saved at 16:40); J5, which may be anywhere on a board edge, goes on the top edge between the legs of BT2. Every part except the clips is on the top face, clear of the cell.

| Area | What is there | Why |
|---|---|---|
| Bottom face | BT1 (+) with its front legs at x = 14.0 and BT2 (−) at x = 61.0, both at y = 12.57, rear legs towards the board ends. Placed by hand, not moved by the script | Cell centred on the board, front-leg rows 47.0 mm apart |
| Left, x 0 to 24 | F1 between the legs of BT1, Q1, R1, C1, C2 below it; U1, U2 and their parts in the column beside J2; SW1 in the top corner | `BAT_P` is a few millimetres long; the battery-sense divider R2/R3/C4 is beside its pin on J2 |
| Middle, x 31 to 49, lower | U3 with L1, D1, C9, C10 (boost) on its upper left, C7, C8 at pins 5 and 6, L2, D2, C14, C15 (inverter) on its lower right, feedback parts on the right | The only area with no clip legs through it, so the switcher gets it |
| Middle, upper | U4 turned so its outputs face J2, C25 and C26 between U4 and the J2 pins, FB1, FB2, C18 to C21 on its input side | Switcher → filter → LDO → connector |
| Right, x 56 to 75 | U5, R18, R19, C27 under the pads of J5; U6, U7, L3 and their capacitors along the bottom edge; FB3, C33, R21 up the right edge | USB power and the 3.3 V converter are next to each other and far from U4 |

Checked against the footprints as they are on the board: no two part outlines overlap, every moved part is at least 0.55 mm inside the board edge, and no part is closer than 0.3 mm to a clip leg pad. The written file was compared with the original: each of the 90 moved parts is an exact copy of itself, turned in steps of 90° and shifted, with its pads, outline, texts and 3D body; the ratsnest joins the same pads; no other part of the file changed. Not checked: the file has not been opened in Altium since. The ground ratsnest keeps its old pairing of pads until Altium re-analyses the nets, and the design-rule markers stored in the file are from before the move. Known compromises: `VNEG_PRE` runs about 15 mm from C14/C15 past U3 to FB2; `VBAT` passes J2 to reach U3; `+3V3` and `CMN.AMP_EN` cross most of the board; the outline of J5 is 0.14 mm from the upper front leg pad of BT2 (both are `GND`; copper to copper is 0.39 mm). The board file still has Altium's default two-layer stack; the notes above assume a ground plane.

## 7. Altium implementation

### 7.1 Library state on Wesley's PC (2026-11-21)

Done:

- ComponentLibrary pulled to `origin/main` (ada0607).
- The DbLib connects through an ODBC data source, which this PC did not have. Installed Microsoft Access Database Engine 2016 x64 and created the user data source `Component Library` (Microsoft Access Text Driver, folder `C:\Users\wesley\Documents\GitHub\ComponentLibrary`). All rows read back through it.
- The ten rows in [library/Components_additions.csv](library/Components_additions.csv) are appended to `Components.csv`: seven on 2026-11-19, and the MAX40200, the TPS63001 and the 2.2 µH inductor on 2026-11-21.
- Symbols `MAX16054AZT+T`, `TPS3840PH30DBVR`, `TPS65131RGER`, `MAX40200AUK+T` and `TPS63001DRCR` are written to `Symbols/`, in the same record layout as the existing library symbols (389 existing symbols round-trip byte-identical through the same writer). Since 2026-11-22 their pins are spread out on a 100 mil grid the way the schematic needs them, so wires leave each pin straight. They have not been opened in Altium yet.
- The TPS63001 uses the library's existing `TEXASINSTRUMENTS_PKG_DSC0010J` footprint (U4's): 3 × 3 mm, ten 0.25 × 0.60 mm pads on 0.5 mm pitch at ±1.4 mm, and a 1.65 × 2.40 mm thermal pad as pad 11. TI's DRC package drawing was not readable as text, so compare the two before ordering boards. L3 (Taiyo Yuden NR4018T2R2M) uses the 4 × 4 mm footprint of L1 and L2, `CHK_PKG_CKNR4018Z`; compare it with the NR4018 land pattern as well.
- The TPS65131 uses the library's existing `SEMTECH_MLPQ24-4X4` footprint: pads 0.30 × 0.80 mm on ±2.0 mm centres against TI's RGE0024B example of 0.25 × 0.60 mm on ±1.9 mm, same 0.5 mm pitch, same 2.45 mm thermal pad (pad 25), same pin 1 corner and numbering.
- All 95 placements resolve to an existing row, symbol and footprint.

- `Altium/` holds a generated project: `ProbePower.PrjPcb` and seven sheets (Battery, Latch and Lockout, Pre-regulator, Post-regulator, USB, Connectors, 3V3) with all 95 parts. The sheets are drawn schematics, laid out by the same code as the drawings in §5: library symbols rotated as drawn, real wires and junctions. Since 2026-11-22 they follow the conventions of the earlier Scope_power_board project: Altium's built-in border and title block on a B-size sheet (1500 × 950), Times New Roman 10, `GND` power ports in the three-bar style, and no rail symbols. Every net that leaves its sheet, supply rails included, has a sheet port with a direction (output on the sheet that drives it, input elsewhere, bidirectional for USB D+ and D−) and a net label of the same name. The bus connector pins are labelled stubs. Passives show their Value; the longer library Comment is hidden on them. Reading the files back the way Altium resolves a flat design (labels join within a sheet, ports and power ports across sheets) gives the intended net on all 310 pins, with no loose wire ends. Altium opened the restyled sheets on 2026-11-22: Update PCB at 02:31 found a footprint for all 79 parts on the six sheets then in the project, including the new holder footprint, and renamed net COM to GND. Footprints are only found while `Component Library.DbLib` is installed in Altium (Components panel → ≡ → File-based Libraries Preferences → Installed → Install from file). `3V3.SchDoc` was added to the project file later that day, by editing the file while Altium had the project open; its 14 parts reach the board once the project is reloaded and Update PCB is run again. Altium links each board part to its schematic part by the part's UniqueID, so regenerated sheets must keep every designator's ID: the first restyle did not, and that update turned the board's C10 into R8 and added a new C10 (the board ended up consistent). The generator now keeps the IDs. The same day the net on every pad of `PCB1.PcbDoc` (93 parts, 326 pads, as Altium compiled it at 03:12, before FB3 and C33 existed) was compared with the net list: all 306 pins are on the intended net, each of the 58 nets is one board net, and the only differences are nine nets that carry Altium's automatic names because the sheets do not label them (VIN_F, U3_CP, U3_CN, U4_NR, U4_BUF, Q1_G, Q2_G and the two ends of L3). Leave Net Identifier Scope on Automatic; with ports on the sheets it resolves to flat. Port cross-references added in Altium are lost when the sheets are regenerated; add them again with Reports → Port Cross Reference.

The CSV change (eleven rows), the five symbols and the two battery footprints are uncommitted in the ComponentLibrary working copy. A teammate needs them (and the same ODBC setup) before this project opens cleanly on their PC.

To repeat the ODBC setup on another PC:

```powershell
winget install --id Microsoft.AccessDatabaseEngine.2016 --architecture x64
Add-OdbcDsn -Name "Component Library" -DriverName "Microsoft Access Text Driver (*.txt, *.csv)" -DsnType User -Platform 64-bit -SetPropertyValue @("DefaultDir=<path to ComponentLibrary>", "DBQ=<path to ComponentLibrary>")
```

Footprint `KEYSTONE_54` was drawn on 2026-11-22 as `Footprints/KEYSTONE_54.PcbLib` in the ComponentLibrary working copy, the same way as the holder footprint before it (pad and track records cloned from an existing team footprint). Dimensions are from Keystone catalogue M65 pages 11 and 35 and agree with Keystone's STEP model `54.STEP` within 0.02 mm. Origin midway between the two front legs; +X points away from the cell, towards the contact leaf:

| Feature | Size (mm) | Position (mm) |
|---|---|---|
| Two front legs, plated, pad 1 | 3.0 pad, 1.8 hole (Keystone: .072 in) | (0, +2.54) and (0, −2.54) |
| Rear leg, plated, pad 1 | 3.0 pad, 1.8 hole | (7.62, 0) |
| Base plate, silkscreen and Mechanical 13 | 13.0 × 8.9 | x −1.78 to 11.22 |
| Courtyard, Mechanical 15 | 13.5 × 18.6 | includes the spring arms, ±9.05 |
| Where the cell end touches, Mechanical 13 | line | x = 8.86 |
| Component height | 19.5 | top of an 18.4 mm cell |

All three legs are pad 1, because one clip is one piece of metal. The row in `Components.csv` is `Holder,Tab,Cell,18650,Thru,Keystone 54`, on the library's existing single-contact symbol.

Spacing: Keystone gives 47.0 mm between the front-leg rows of the two clips for a 65.0 mm cell. In the STEP model the contact dimple is 8.86 mm outside the front-leg row, so at 47.0 mm the two contacts are 64.7 mm apart and a 65.0 mm cell compresses each leaf by about 0.15 mm. For a longer cell add the extra length to 47.0.

To check on real parts:

- **Fit.** Print the footprint 1:1 and push a clip into it; the legs are 1.57 × 0.30 mm tabs.
- **Contact.** Measure the cells that will be used. With 65.0 mm flat-top cells the contact pressure at 47.0 mm is light; 46.5 mm gives about 0.4 mm per end.
- **Polarity marks.** The footprint has none. Add + by BT1 and − by BT2 on the bottom overlay.

Since 2026-12-04 the footprint carries Keystone's STEP model as its 3D body (`54.STEP` from Keystone, kept in the library as `3D Models/KEYSTONE_54.STEP`): turned 90° about X, with the model's origin (the middle of the clip on its mounting face) at (4.719, 0) and no height offset, so the base plate sits on the board and the three legs pass through the pads and end 3.05 mm below the mounting face. Keystone draws the clip with an 18 mm cell seated: it stands 18.3 mm off the board and the spring arms are 18.1 mm across. BT1 and BT2 in `PCB1.PcbDoc` have the same body. `KEYSTONE_1043` and its row are still in the working copy, unused.

### 7.2 Steps in Altium

1. Components panel → menu → File-based Libraries Preferences → Installed → Install → `ComponentLibrary\Component Library.DbLib`. The panel should list the parts from `Components.csv`.
2. Open the five new symbols once (`Symbols\MAX16054AZT+T.SchLib`, `TPS3840PH30DBVR`, `TPS65131RGER`, `MAX40200AUK+T`, `TPS63001DRCR`) and compare the pins with §5.2–5.4 and §5.6.
3. File → New → Project → PCB, saved in this repo. Add one schematic sheet per drawing in §5 (the generated sheets use Altium's default sheet with its built-in title block, B size; the team's `ComponentLibrary\Template.SchDot` is the alternative): Battery, Latch and Lockout (U1, U2), Pre-regulator (U3), Post-regulator (U4), 3V3 (U6, U7), USB, Connectors.
4. On each sheet, place the parts by searching the Library part name from the §5 table in the Components panel, then wire and label as drawn. Ground is a `GND` power port. A net that goes to another sheet, supply rails included, gets a sheet port and a net label of the same name; a net that stays on its sheet gets a net label only. Leave Net Identifier Scope on Automatic. The generated sheets in `Altium/` are already drawn this way.
5. Set the designators to match §5, then Project → Validate. Expect "no driving source" warnings on resistor-fed input pins; unconnected pins marked × in the drawings need a No ERC marker.
6. Open `Footprints\KEYSTONE_54.PcbLib`, print it 1:1 and push a clip into it (checks above).
7. PCB: 75 × 25 mm outline with 2.5 mm radii; copy J1–J4 with their placement straight out of `ProbeControl.PcbDoc` so position, rotation and pin 1 match by construction. Then Design → Update PCB, run `Altium\PlaceParts.pas` for the first placement (§6.1) and continue per §6.

## 8. Bring-up and open items

1. Bench supply at 3.7 V with a 0.5 A limit in place of the cell, nothing on the bus. Press SW1: check `PWR_ON`, `VPOS_PRE` ≈ 5.86 V, `VNEG_PRE` ≈ −5.91 V, ±5.0 V, and 3.3 V on TP10.
2. Scope both ±5 V rails at turn-on and turn-off with ≈ 50 µF and 50 mA on each: they should ramp together in about 18 ms, with no reverse polarity on either.
3. Load-step each rail 10 → 100 mA and look at `VPOS_PRE`/`VNEG_PRE` for ringing (3.3 µH check, §4.4).
4. Sweep the supply down: lockout at 3.0 V, no restart until the button is pressed above 3.1 V.
5. Reverse the supply: no current.
6. USB only, latch off: 3.3 V present on TP10, ±5 V absent, and `VBAT` not back-fed (< 5 µA into the supply terminals). Then USB with the latch on: ±5 V present and the supply current drops by the 3.3 V load.
7. Sweep the supply from 4.2 V down to 3.0 V with 60 mA and then 100 mA on +3V3: TP10 must stay at 3.3 V the whole way. Scope the ripple, especially between 3.2 V and 3.6 V in, where U7 changes between stepping down and stepping up (§4.9). Note the input current to get U7's real efficiency.
8. With U3 and U7 both running, look at the ±5 V rails below 250 kHz for a beat between the two converters (§4.9).
9. With the full stack and R21 fitted (§1.5 item 1): measure the `+5V0AMP` current, typical and with relay, LED and display all active, expect about 51 mA and 100 mA, then redo §4.8.
10. Measure off-state current (expect ≈ 20 µA).

Re-checked on 2026-11-21: the bus pinout against ProbeControl's routed nets, the U2/U3/U4 pinouts and limits against the TI datasheets, and the MAX16054 against a copy of its datasheet text (pinout, 32–100 kΩ pull-up, 50 ms typical debounce, off at power-up, CLEAR high forces off). That copy lost the overbar on the output names, so confirm on the PDF's pin drawing that pin 5 is the active-high output. Its output is specified as VCC − 1.0 V at 0.4 mA, so `PWR_ON` can sit up to about 0.17 V under VBAT at this board's 70 µA: check `LDO_EN` > 2.3 V at a 3.0 V supply. Also re-checked against datasheet text when the 3.3 V rail was restored: MAX40200 pinout, 1.5–5.5 V range, forward drop, blocking when disabled and enable thresholds; TPS63001 DRC pinout, 1.8–5.5 V input, 1.25–1.5 MHz oscillator, PS/SYNC high for fixed frequency, load disconnect in shutdown, and TI's parts list (2.2 µH, 10 µF in, 2 × 10 µF out, 100 Ω/100 nF on VINA).

Not verified: the impedance at 1.4 MHz of a ferrite fitted at FB1 to FB3, TPS65131 VPOS-pin shutdown current, STM32/OLED/op-amp currents, U7's efficiency at fixed frequency and 50 mA (85 % assumed), its ripple while the cell is near 3.3 V, the TPS63001 and NR4018 land patterns against the borrowed footprints (§7.1), the ProbeControl buck's efficiency (85 % assumed, only relevant if it stays), and the mated connector height. The 4.7 nF C0G part number in the additions file is a suggestion to check at order time.

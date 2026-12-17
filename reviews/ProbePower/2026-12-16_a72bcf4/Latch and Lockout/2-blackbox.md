# Latch and Lockout - black box (ProbePower, review 2026-12-16_a72bcf4, sheet as of 6701191)

Written in the first pass, before any fix, for the sheet as it stands (unchanged since the review commit a72bcf4). Numbers come from this sheet's parts and datasheets; the `required` column was filled afterwards. No pins were moved by a fix, so `pins_here` is as prep wrote it. The table is `2-blackbox.csv` (6 nets).

## What the sheet does, seen from outside

- **PWR_ON** is a logic output powered from VBAT. It is low when a cell is fitted. Each press of either button (a low on CMN.AMP_EN, or the board's own button) that lasts longer than the debounce time (50 ms typ, 99 ms worst) toggles it.
- **Cut-off:** PWR_ON is forced low when VBAT, seen through a 10 ms filter, falls below 2.956 to 3.054 V (3.003 V typ). It stays low after that. A press can switch on again once VBAT is above 3.031 to 3.179 V (3.103 V typ). No firmware is involved.
- **CMN.VBAT1 = +0.4995 × VBAT** (0.4877 to 0.5063) while PWR_ON is high, through 50 kΩ and 100 nF (32 Hz), and 0 V while PWR_ON is low. The divider hangs on PWR_ON, so the reading drops with every load on PWR_ON.
- **CMN.GPIO1** reaches nothing: the resistor that would connect it (R5) is not fitted.
- **Draw from VBAT:** 4 to 6 µA typ, 21 µA max with the head off; 19 to 27 µA typ, 42 µA max with the head on, plus whatever the other sheets take from PWR_ON; 30 to 131 µA more while a button is held.

## Nets

### CMN.AMP_EN (in, the bus button line)

Goes through the 0 Ω bus-button link (R23) to BTN_N: the power latch (U1) pin 1 and the board power button (SW1).

- Pull-up inside U1: 32/63/100 kΩ to VBAT (MAX16054 p.2). The line therefore idles at the cell voltage, 3.0 to 4.2 V, also while the head is off.
- Thresholds (p.2): VIL ≤ 0.65 V; VIH ≥ 2.0 V at VCC 2.7 V and ≥ 2.5 V at 5 V, which is 2.07 V at 3.0 V and 2.33 V at 4.2 V by straight-line interpolation; hysteresis 0.42 V typ.
- Pressed through 1 kΩ: VBAT × 1/(1 + 32) = 0.127 V at 4.2 V worst case. Guaranteed pressed for any load ≤ 32 kΩ × 0.65/(4.2 − 0.65) = 5.86 kΩ.
- Released: needs ≥ 100 kΩ × 2.07/(3.0 − 2.07) = 223 kΩ to ground at a 3.0 V cell (125 kΩ at 4.2 V). The CSV says 250 kΩ, or 9 µA of leakage.
- Current out of the pin while the line is low: VBAT/Rpu = 3.0 V/100 kΩ = 30 µA to 4.2 V/32 kΩ = 131 µA.
- Survives ±25 V (working range, p.2; abs max ±30 V), powered or not. ESD ±8 kV contact, ±15 kV air, ±15 kV HBM (p.2, p.5).
- Debounce 50 ms typ, 20 to 80 ms at 25 °C, 5 to 99 ms over −40 to 125 °C (p.2).

### CMN.GPIO1 (drawn as an input, not connected)

Only pad 1 of the kill series resistor (R5, Omit) is on the net. If R5 were fitted, the net would see R5 + 100 kΩ (R6) to ground in parallel with the kill transistor's gate (CISS 110 pF, NTE4153N p.2), and any level above the gate threshold (0.45 to 1.1 V) would pull the supervisor's MR low and switch the head off (TPS3840 p.4).

### CMN.VBAT1 (out, battery sense)

Battery-sense divider: R2 100 kΩ from PWR_ON, R3 100 kΩ to GND, C4 100 nF to GND.

- Ratio k = R3/(R2 + R3 + Ron), Ron = on-resistance of U1's output when high.
  - Ron: ≤ 1.0 V/0.4 mA = 2.5 kΩ (MAX16054 p.2, VOH ≥ VCC − 1.0 V at 0.4 mA). Typ from the p.3 curve: VOH 2.91 V at VCC 3.0 V and 3.94 V at 4.0 V, at 0.4 mA, so 0.15 to 0.25 kΩ (read from the curve to about ±0.03 V).
  - Typ: 100/(200 + 0.2) = 0.4995.
  - Min: 99/(99 + 101 + 2.5) = 0.4889; less 0.25 % for drift = 0.4877.
  - Max: 101/(101 + 99 + 0) = 0.5050; plus 0.25 % = 0.5063.
  - Drift: TCR ±100 ppm/°C each (assumed, no datasheet for the generic resistor), opposite signs, ±25 °C around 25 °C: 0.5 × 200 ppm/°C × 25 °C = 0.25 %. R2 and R3 are the same part number, so the real figure is smaller.
- Output values in the CSV: 0.4877 × 3.0 V = 1.463 V; 0.4995 × 3.6 V = 1.798 V; 0.5063 × 4.2 V = 2.126 V.
- Loads elsewhere on PWR_ON: each µA lowers PWR_ON by Ron × 1 µA = 0.25 mV typ, 2.5 mV max, and CMN.VBAT1 by half of that.
- Source resistance R2 ∥ R3 = 50 kΩ: 1 µA of load is 50 mV. For 1 % at a 3.0 V cell (15 mV): 0.3 µA, or a load of 5 MΩ.
- Corner 1/(2π × 50 kΩ × 100 nF) = 32 Hz; τ = 5 ms; 4.6 τ = 23 ms to 1 %, 6.9 τ = 35 ms to 0.1 %.
- Off: PWR_ON at 0 V, so 0 V.

### PWR_ON (out)

U1 pin 5, a CMOS output from VBAT (MAX16054 p.2, p.3).

- High: VBAT − Ron × I. Guaranteed VBAT − 1.0 V at 0.4 mA. Lowest value while still on: 2.956 − 1.0 = 1.96 V. Typical with 40 µA of load at 3.6 V: 3.6 − 0.25 kΩ × 40 µA = 3.59 V.
- Low: ≤ 0.4 V at 1.6 mA sink (p.2); about 0.1 V at 1.6 mA on the p.3 curve, so about 0.07 kΩ.
- On this sheet it carries the divider (200 kΩ to GND, 15 to 21 µA when high) and the test point TP2. Nothing else.
- Abs max −0.3 V to VCC + 0.3 V; a short to GND is allowed for any time (p.2).
- States: low at power-up ("OUT is in the off state upon power-up", p.1; low for 1.0 V ≤ VCC ≤ UVLO, p.2 note 3). With no cell it is not driven and R2 + R3 hold it at ground.

### VBAT (in)

Feeds U1 pin 6 directly (C3 100 nF) and the supervisor (U2) pin 2 through R4 10 kΩ with C5 1 µF.

- Operating range of the parts: U1 2.7 to 5.5 V (MAX16054 p.2), U2 1.5 to 10 V (TPS3840 p.5). Abs max: U1 −0.3 to 6 V, U2 −0.3 to 12 V.
- Cut-off at U2 pin 2: 3.0 V ± 1.5 % = 2.955 to 3.045 V (TPS3840 p.6, −40 to 125 °C). Hysteresis 75/100/125 mV (p.6): release at 3.030 to 3.170 V.
- Drop across R4: 10 kΩ × (IDD 0.3 µA typ, 0.7 µA max, p.6; plus Q2 leakage ≤ 0.1 µA through the MR pull-up, NTE4153N p.2; plus C5 leakage ≤ 0.08 µA, assumed) = 3 mV typ, 1 to 9 mV.
- At this pin: cut-off 2.956 to 3.054 V, 3.003 V typ; release 3.031 to 3.179 V, 3.103 V typ.
- Filter: τ = 10 kΩ × 1 µF = 10 ms, 16 Hz. A dip ΔV for a time t lowers the filtered value by ΔV × (1 − exp(−t/τ)): 0.5 V for 1 ms gives 48 mV. After the filter the supervisor reacts in 15 µs typ, 30 µs max (p.7).
- Latch drop-out: U1's own undervoltage lockout is 1.8 to 2.4 V on VCC falling (MAX16054 p.2). Its response time is not specified, so any dip below 2.4 V at U1 has to be taken as a switch-off.
- Current:
  - U1: 3.75 µA at 3 V, 6.95 µA at 5 V at 25 °C, about 0.1 µA more at 50 °C (p.3 curve); 5.7 µA at 4.2 V by interpolation. Max 20 µA (p.2, at 5 V, −40 to 125 °C).
  - U2: 0.3 µA typ, 0.7 µA max (TPS3840 p.6).
  - Off: 4.1 µA (3.0 V) to 6.0 µA (4.2 V) typ; 20 + 0.7 + leakages = 21 µA max.
  - On: add VBAT/200 kΩ = 15 to 21 µA: 19 to 27 µA typ, 42 µA max, plus the PWR_ON loads of the other sheets, which U1 sources from VBAT.
  - Button held: add VBAT/Rpu = 30 to 131 µA.
- After a cell is fitted, the supervisor releases the latch after τ × ln(VBAT/(VBAT − VIT+)): 13 ms at 4.2 V, 20 ms at 3.6 V, 28 ms at 3.3 V (32 ms with VIT+ at 3.17 V).

### GND

Return for the currents above. It is the reference of the cut-off threshold and of CMN.VBAT1.

## Assumptions about the neighbours

- **CMN.AMP_EN:** when no button is pressed the line is open on every other sheet and board: at least 250 kΩ to ground in total, and no path to a rail lower than VBAT (no 3.3 V input, no clamp diode to a 3.3 V rail), in every power state of those boards. A press is 5.8 kΩ or less to ground (the requirement says 1 kΩ) held for 99 ms. A 50 Ω instrument on the line's test tap counts as a press. Any DC path on the line draws from the cell while the head is off, up to 131 µA.
- **CMN.GPIO1:** nothing is assumed, because nothing is connected. R5 stays unfitted.
- **CMN.VBAT1:** the receiver is a high-impedance ADC input that never drives the net and takes 0.3 µA or less on average; firmware waits 35 ms after switch-on. A 50 Ω instrument on the net's test tap (about 1 kΩ) divides the reading by 51.
- **PWR_ON:** this sheet is its only driver. No load pulls it up to another rail: with no cell fitted that current would flow through U1's output into VBAT, and this sheet has no series resistor to limit it. The loads read 1.96 V as high and 0.4 V as low. Their total current is small and known, because it sets both the high level and the battery-sense error.
- **VBAT:** never negative (reverse-cell protection is upstream) and never above 5.5 V; VBUS never reaches it. It stays above 2.4 V at every instant while the head is on, including at switch-on, or the latch drops out. The cut-off is measured at this sheet's pin: the drop between the cell and VBAT at the load current adds to the cut-off seen at the cell.
- **GND:** one ground for the cell minus, this sheet and the bus.

## Against the requirements

| Requirement | What this sheet achieves | Margin |
|---|---|---|
| LL-01: each press of either button toggles PWR_ON; bus line 1 kΩ pressed, open released | pressed level ≤ 0.127 V against VIL 0.65 V; released needs ≥ 250 kΩ to ground on the line | 0.52 V pressed; released depends on the other boards (LK-03) |
| LL-02: PWR_ON off when a cell is fitted | low from U1's power-up reset, and held by the supervisor for the first 13 to 30 ms | met |
| LL-03: cut-off 2.955 / 3.0 / 3.045 V without firmware, off until a press above 3.1 V | 2.956 / 3.003 / 3.054 V at this sheet's VBAT pin; release 3.031 / 3.103 / 3.179 V; no firmware | max is 9 mV over (LK-01); the cell-to-VBAT drop is not included |
| LL-04: CMN.VBAT1 = cell / 2 while on, 0 V while off; accuracy open | 0.4995 typ, 0.4877 to 0.5063, before the PWR_ON loads of the other sheets; 0 V while off | accuracy not set (LK-02) |
| LL-05: CMN.GPIO1 neither loaded nor driven | only an empty pad on the net | met while R5 stays unfitted (LK-04, LK-05) |
| R-11: 50 µA for the whole board with the head off | this sheet: 4 to 6 µA typ, 21 µA max | uses 12 % typ, 42 % max of the budget |
| R-13: 0 to 50 °C | all parts rated wider; the switch −20 to 70 °C | met |

## Unknowns

No cell is marked `?`. These numbers rest on an assumption, and the cells say so:

- Capacitance of U1 pin 1 and of the switch on CMN.AMP_EN: not in the datasheets. It does not matter against the 20 ms or longer debounce.
- C5's capacitance at 3 to 4.2 V bias and its leakage, and the TCR of R2 and R3: generic parts, no datasheet in the pack. They affect the filter time (5 to 11 ms), 1 mV of the cut-off and ±0.25 % of the sense ratio.
- Edge rate of PWR_ON: not in the datasheet.
- U1's supply current between 3 and 4.2 V is interpolated between the two curves on p.3; the 20 µA maximum is specified at 5 V only.

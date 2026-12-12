# Switch - black box (TCA, review 2026-12-11_bfa5fe6, sheet as of a9eef03)

Written from the sheet's parts and datasheets only (see `1-internal.md` for the inputs and the arithmetic). The sheet as described here includes the fixes SW-03, SW-04 and SW-05 (commits dee3400, d2a0d08 and a9eef03), so it has six parts:
- calibration relay (K1);
- relay driver (Q1);
- gate resistor (R30, 1 kΩ 1 %);
- gate pull-down (R31, 10 kΩ 1 %);
- flyback diode (D3);
- decoupling capacitor (C49, 100 nF).

**Pins moved by a fix.** SW-03 added the decoupling capacitor (C49). `pins_here` therefore reads `C49.2 D3.1 K1.1` for +5V0AMP and `C49.1 Q1.2 R31.2` for COM, not the input pack's lists. No other net changed.

## What the sheet does, seen from outside

A two-position analog switch, gain +1, under control of COIL:

| COIL | OUT | When valid |
|---|---|---|
| low, open or TCA unpowered | = IN | from the start; ≤ 10 ms after COIL falls |
| high (≥ 2.04 V) | = CAL | ≤ 8 ms after COIL rises |
| changing | open (undriven) | up to 8–10 ms per change-over, including contact bounce |

**Series path.** Each position goes through one relay contact:
- ≤ 50 mΩ contact resistance (IM03GR p.1, initial) and about 3.6 nH;
- about 1.4 pF equivalent shunt (lumped model from VSWR 1.49 at 900 MHz, IM03GR p.2);
- ≤ 1 pF to the open contact (CAL at rest, IN when energised);
- ≤ 2 pF to the coil.

**Path bandwidth, in 50 Ω.** The datasheet gives −0.03 dB at 100 MHz and −0.33 dB at 900 MHz. Beyond that, extrapolation only: about −0.07 dB at 425 MHz, about −0.7 dB at 1.5 GHz, and the lumped model reaches −3 dB near 4.5 GHz. There is no data above 900 MHz. If the source is a series-terminated driver feeding a high-impedance load, the path is one pole at 1/(2π R_s C_total). It reaches 1.5 GHz only if R_s × C_total ≤ 106 ps.

**DC accuracy of the path.**
- Thermal EMF ≤ 10 µV (p.1).
- Gain difference between the CAL path and the IN path: ≤ 0.05 % into 50 Ω + 50 Ω, ≤ 0.005 % into ≥ 1 kΩ. Each path uses its own contact of < 50 mΩ.
- Leakage through the open contact (≥ 1 GΩ, p.2): negligible.

**Noise added.** None from the contacts. High-frequency noise on +5V0AMP reaches OUT through the coil (≤ 2 pF to the contacts). With the decoupling capacitor (C49) fitted, that is about −40 dB at 100 MHz and −27 dB at 425 MHz, from a 50 Ω source.

**Draw.**
- +5V0AMP: ≤ 0.1 µA with the relay off. With the relay on, 28.2 mA typical, 21.9–38.4 mA worst case over 0–50 °C, coil ±10 % and 4.75–5.25 V; this includes up to 2.5 mA of flyback-diode (D3) leakage at 50 °C.
- COIL: 0.30 mA when high.

## Nets

### CAL (port CAL, input; K1 pin 5, the operate contact)

- **At rest** (normal use): an open contact. ≥ 1 GΩ and ≤ 1 pF to OUT; no DC load.
- **Energised:** CAL drives the OUT load (the E-O input) through ≤ 50 mΩ + about 3.6 nH. OUT = CAL, gain +1.
- **Range:** any level up to the contact rating (220 VDC, 2 A, p.1). The sheet limits nothing.
- **Crosstalk at rest:** CAL reaches OUT through ≤ 1 pF (isolation 37.0 dB at 100 MHz, 18.8 dB at 900 MHz, p.2). A CAL step while the relay is at rest therefore shows on OUT. Assumed: CAL changes only while calibrating.
- **Power-up / unpowered:** open; no clamp, no path to a rail.

### COIL (port COIL, input; gate resistor R30 pin 1)

- **Input:** 10.9–11.1 kΩ to COM (R30 1 kΩ + R31 10 kΩ, both 1 %), with the 110 pF gate (CISS, NTE4153N p.2) behind 1 kΩ. Draws 0.30 mA at 3.3 V.
- **Levels:** the relay is guaranteed off at ≤ 0.43 V and on at ≥ 2.04 V.
  - Low: VGS(th) min 0.45 V − 2.15 mV/K × 25 K = 0.396 V at 50 °C, divided by the largest divider ratio 0.9107.
  - High: VGS ≥ 1.85 V for RDS(on) ≤ 0.7 Ω at 0 °C, divided by the smallest ratio 0.9074.
  - Active high.
- **Survives** ±6.5 V (VGS ±6 V, p.1, divided by 0.9107). The gate is ESD-protected and R30 limits the current.
- **At power-up and reset:** the line must be low or high-Z. R31 then keeps the relay at rest (IN selected; SW-02). A pull-up on the line during MCU reset must be ≥ 73 kΩ to 3.3 V (≥ 81 kΩ to 3.6 V), or the driver can start to conduct at 50 °C.
- **Unpowered TCA, COIL driven:** 0.30 mA into 11 kΩ to COM. No path to any rail.
- **Timing (IM03GR p.1).** Firmware must wait this long before trusting OUT:
  - to CAL: operate ≤ 3 ms + bounce ≤ 5 ms = 8 ms;
  - back to IN: release ≤ 5 ms (the flyback diode slows release) + bounce ≤ 5 ms = 10 ms.

### IN (port IN, input; PCB net NetK1_7; K1 pin 7, the rest contact)

- **At rest:** IN drives OUT through the closed contact: ≤ 50 mΩ + about 3.6 nH, with about 1.4 pF equivalent relay shunt and ≤ 1 pF to CAL. The load IN sees is the E-O input plus that.
- **Energised (calibrating):** IN is left open. Only its track and ≤ 1 pF to OUT load it.
- **Range:** as CAL.
- **Bandwidth:** see "What the sheet does". In 50 Ω the relay costs about 0.07 dB at 425 MHz (R-13) and about 0.7 dB at 1.5 GHz by extrapolation (SW-01).
- **Power-up / unpowered:** connected to OUT from the start. No clamp.

### OUT (port OUT, output; PCB net NetK1_6; K1 pin 6, the common)

- **Gives:** IN or CAL, as in the table above, with the source's own impedance plus ≤ 50 mΩ + about 3.6 nH.
- **Capacitance hung on the net:** about 1.4 pF equivalent + ≤ 1 pF to the open contact + ≤ 2 pF to the coil, plus pads and tracks.
- **Open for up to 8–10 ms at every change-over** (break-before-make, then contact bounce). Nothing on this sheet holds OUT during that time.
- **Power-up / unpowered:** = IN.

### +5V0AMP (power port; K1 pin 1, D3 cathode, C49)

- **Works with:** 4.5–10 V.
  - The relay must pull in at 50 °C: it needs 4.17 V with a cold coil and 4.50 V with a coil just released after a long energised spell. The coil heats 23 K: 156 mW × 150 K/W (IM03GR p.2).
  - Small extra drop in the driver: ≤ 38 mA × 0.36 Ω = 14 mV.
  - Upper limit: Umax at 0 A contact current is about 2 × Unom = 10 V at 50 °C (p.1 graph). The diode and FET are rated 20 V, the capacitor 50 V.
- **Assumed rail:** 5.0 V ±5 %, from the net name. Margin: 0.25 V (hot coil) to 0.58 V (cold) at 4.75 V.
- **Draw:** see "What the sheet does". Only while calibrating.
- **Capacitance:** 100 nF (C49) to COM.
- **Transients:** at turn-off the coil current moves into the flyback diode (D3), so the rail sees a step down of ≤ 36 mA. At turn-on the current ramps with the coil's L/R (L not given).
- **Below about −0.5 V**, the driver's body diode and D3 conduct from COM.
- **Noise:** the rail's HF noise is what couples into OUT through the coil (OUT section).

### COM (power port; Q1 source, R31, C49)

- Returns the coil current (21.9–38.4 mA while energised) and the COIL current (0.30 mA).
- Reference for COIL and for the signal path.
- 100 nF (C49) to +5V0AMP.

## Assumptions about the neighbours

| Neighbour (from ports.csv) | Net | What this sheet assumes |
|---|---|---|
| E-O Converter | OUT | Its input has its own DC path (resistor to COM or a termination), so it and the laser stay defined while OUT is open for up to 8–10 ms at each change-over (finding SW-01, R-08). Its input capacitance plus this sheet's, times the source impedance, stays ≤ 106 ps for SW-01. |
| Front End | IN | Its output drives the E-O input through this path with output impedance R_s, where R_s × C_total ≤ 106 ps for SW-01. It stays stable with no load (open track + ≤ 1 pF) while calibrating. |
| Calibration | CAL | It holds a steady DC level while the relay is at rest. It is stable unloaded, and with the E-O input as its load while calibrating. It is low impedance at HF at the relay pin. |
| Connectors (head MCU GPIO0) | COIL | 3.3 V CMOS push-pull referred to COM: VOL ≤ 0.43 V, VOH ≥ 2.04 V. Low or high-Z at reset, with no pull-up below 73 kΩ. Firmware waits 8 ms (to CAL) and 10 ms (to IN) before using OUT. |
| power (bus) | +5V0AMP | 4.75–5.25 V; ≥ 4.5 V at every moment the relay must pull in. |
| power (bus) | COM | Common ground of the MCU's GPIO and the signal path. |

## Against the requirements

| Requirement | What this sheet achieves | Margin |
|---|---|---|
| SW-01 relay path ≥ 1500 MHz | About −0.7 dB at 1.5 GHz in 50 Ω, but only by extrapolation: the datasheet stops at 900 MHz (SW-02). In other environments it depends on R_s × C_total ≤ 106 ps. | unproven; watch-list row for the first board |
| SW-02 unpowered relay selects the probe input | At rest OUT = IN (IM03GR p.2 drawing, rest condition). R31 holds the driver off when COIL is low, open or unpowered. | met |
| R-13 TCA share ≥ 425 MHz | Relay about 0.07 dB at 425 MHz in 50 Ω. With a 50 Ω source into a high-Z load: 0.15 dB (1.4 pF) to 0.81 dB (3.4 pF total). | small part of the budget |
| R-06 ±1 % gain after calibration | Path difference CAL vs IN ≤ 0.05 % (50 Ω load), ≤ 0.005 % (≥ 1 kΩ) | ≥ 20× |
| R-07 ±1 % FS offset | ≤ 10 µV thermal EMF; that is 0.002 % of 0.5 V | large |
| R-08 laser within limits | Depends on the E-O input while OUT is open at each change-over (SW-01) | comparison stage |
| R-10 runtime | 21.9–38.4 mA on +5V0AMP, only while calibrating; ≤ 0.1 µA otherwise | depends on the calibration duty |
| R-11 0–50 °C | Relay pulls in down to 4.50 V (hot coil, 50 °C). Driver off below 0.43 V on COIL at 50 °C. | 0.25 V on the rail at 4.75 V |
| R-14 noise share | No noise from the path. Rail HF couples at about −40 dB (100 MHz) and −27 dB (425 MHz) with C49. | depends on the rail's HF noise |
| R-16 JLC build | All six parts carry LCSC numbers: C2153100, C383275, C71623, C71617, C282563, C77020 | met (LCSC numbers from the library rows, not re-checked at LCSC) |
| States: relay at rest at power-up | Yes, if COIL is low or high-Z with no pull-up below 73 kΩ | assumption on ProbeControl |

## Unknowns

- **RF above 900 MHz.** IM03GR p.2 has no data above 900 MHz. The 1.5 GHz figures are extrapolated from a lumped model, and package resonances are not known.
- **Source impedance and load capacitance on the path.** They belong to the Front End and the E-O Converter. The bandwidth for any environment other than 50 Ω follows from R_s × C_total.
- **+5V0AMP tolerance.** Assumed ±5 % from the net name. The numbers above hold for ≥ 4.5 V.
- **Coil inductance.** Not given; it sets the current ramp at turn-on only.
- **Full scale at OUT.** Not visible from this sheet. The offset and noise margins use 0.5 V as an example.
- **Flyback-diode (D3) leakage at 50 °C.** Estimated from the typical curve (Fig. 2) scaled by the table's max/typ ratio; not guaranteed by the datasheet.

# Post-regulator - black box (ProbePower, review 2026-12-16_a72bcf4, sheet as of 6701191)

Written in the first pass, for the sheet as it stands (no fixes made). The numbers are in `2-blackbox.csv`, one row per net of `ports.csv`; this file shows where they come from. Every number was worked out from this sheet's parts and datasheets first; the `required` column was filled afterwards. Nothing here comes from another sheet: what the pre-regulated rails and PWR_ON actually do is not known to this document.

Datasheets: TPS7A39 (U4), PMEG2010AEB (D3 to D6), ERJ-2GE0R00X (FB1, FB2). Pages are those of the text extracts. PMEG6002EB is used only in the section on the fix part of PO-01.

## What the sheet does, seen from outside

- **Transfer.** While PWR_ON is high and both pre-rails are far enough from ground:
  - +5V0AMP = 1.188 V × (1 + 32.4/10) = **+5.037 V**, guaranteed 4.954 to 5.124 V;
  - −5V0AMP = −1.19 V × 42.2/10 = **−5.022 V**, guaranteed −4.861 to −5.187 V.
  - Neither output follows its input (line regulation 0.035 % and 0.125 % typical).
- **Off.** With PWR_ON low or open, or either pre-rail below its undervoltage lockout, both outputs are off and are discharged toward 0 V.
- **Rated current.** 150 mA per rail. The current limit is 200 mA at least, 330 mA (positive) and 300 mA (negative) typical, 500 mA at most, flat down to 0 V.
- **Start.** Both rails rise together on one ramp: 90 % after 18 ms (13 to 29 ms), inside 1.5 % of the final value after about 85 ms.
- **Noise.** About 22 µV rms in 100 kHz and at most 0.35 mV p-p in 20 MHz (estimate), plus the ripple of the pre-rails divided by the PSRR: at least 50 dB up to 2 MHz, about 30 dB at 10 MHz, typical at 150 mA with 1 V of headroom.
- **Draw.** From VPOS_PRE: the +5V0AMP load plus about 1.5 mA, 95 mA typical and 188 mA at the peak of R-04. From VNEG_PRE: the −5V0AMP load plus about 1.5 mA, 118 mA typical and 157 mA at the peak of R-05. From PWR_ON: 58 to 74 µA while high.
- **Draw while off.** Nothing, if both pre-rails are at 0 V while PWR_ON is low. If VPOS_PRE is not at 0 V: 3.75 µA typical for the regulator plus the leakage of the positive reverse-current diode (D3), 0.11 to 0.17 mA typical at 25 °C (PO-01).

## Nets

### PWR_ON (control in, to the enable divider R12, R13)

- **Level at the pin.** EN = PWR_ON × 47/(10 + 47) = 0.825 × PWR_ON; 0.822 to 0.827 with the 1 % tolerances.
- **On.** The pin needs ≥ 2.2 V (p.8). Its leakage of ≤ 1 µA across 10 kΩ ∥ 47 kΩ = 8.25 kΩ costs 8 mV. PWR_ON ≥ (2.2 + 0.008)/0.822 = **2.69 V**.
- **Off.** The pin needs ≤ 0.4 V (p.8): PWR_ON ≤ 0.4/0.827 = **0.48 V**. An open line is also off: R13 holds the pin at ≤ 1 µA × 47 kΩ = 47 mV.
- **Between.** The typical threshold at the pin is 1.80 V at 0 °C, 1.72 V at 25 °C and 1.63 V at 50 °C, with the rising and falling curves about 10 mV apart (Fig. 5-52): 2.18 to 1.98 V at PWR_ON. There is no useful hysteresis, so a slow or noisy edge can switch the rails more than once.
- **Load on the driver.** 57 kΩ to ground: 58 µA at 3.3 V, 74 µA at 4.2 V.
- **Upper limit.** The pin must not exceed VINP + 0.3 V (p.4, p.5), so PWR_ON must stay below (VPOS_F + 0.3 V)/0.825: 7.3 V with VPOS_PRE at 5.75 V. If PWR_ON is high while VPOS_F is low, R12 limits the current into the pin to (PWR_ON − VPOS_F − 0.6 V)/10 kΩ: 0.36 mA at 4.2 V and 0 V. The datasheet gives no figure for the current the pin tolerates, so that cell is `?` (PO-05). This current also charges the positive input capacitor (C18) through the pin.

### VPOS_PRE (power in, through the positive input link FB1)

- **Least input for regulation.** Highest output plus dropout: 5.124 V + 0.500 V (maximum at 150 mA, p.7) = 5.62 V. At the 186 mA peak the dropout is outside the datasheet; scaled by 186/150 it is 0.62 V, which gives 5.74 V. FB1 adds ≤ 50 mΩ × 0.19 A = 9 mV (ERJ p.3). **VPOS_PRE ≥ 5.75 V.**
- **Input for the stated ripple rejection.** The PSRR curves are for 1 V above the output: 6.04 to 6.12 V. The typical value 6.1 V in the CSV is this.
- **Most input in use.** Set by heat: 125 °C at 50 °C ambient allows (125 − 50)/44.4 = 1.69 W (p.6). At the peak loads of both rails with equal headroom h: h × (0.186 + 0.155) A = 1.69 W, h = 4.95 V. **VPOS_PRE ≤ 10 V** (and VNEG_PRE ≥ −10 V). The 44.4 °C/W is the datasheet's test-board figure; the real board is not reviewed here.
- **Survives.** −0.3 V (U4, p.5) to 20 V: D3 sees the whole input voltage in reverse while the output is at 0 V (PMEG2010AEB p.2). U4 alone would take 36 V.
- **Current.** Load + ground current (0.8 mA at 94 mA, about 1.4 mA at 186 mA, Fig. 5-56) + 0.12 mA into R14 and R15 + 0.12 mA from BUF into R17 + the leakage of D5 (0.13 to 0.18 mA typical at 25 °C): 95 mA typical, 188 mA at the peak. With no load about 0.5 mA. Into a shorted output: the current limit, 330 mA typical, 500 mA maximum (p.7).
- **Capacitance.** C18 (10 µF, X5R, 50 V, 1206) and C19 (100 nF) sit directly on the net through the 0 Ω link: 10.1 µF nominal. About 6 to 9 µF effective at 6 V is assumed (tolerance −20 %, some loss with bias); the capacitor's own curve is not in the datasheet store.
- **Ripple it tolerates.** With 0.35 mV p-p taken by the regulator's own noise, about 0.6 mV p-p of the 1 mV of POST-03 is left for ripple. PSRR of the positive regulator at 150 mA with the input at 6.0 V, typical (Figs. 5-2, 5-4): at least 50 dB from 10 Hz to 2 MHz (lowest near 100 kHz), 30 dB at 10 MHz. 0.6 mV × 10^(50/20) = 190 mV p-p; 0.6 mV × 10^(30/20) = 19 mV p-p. With the input at 5.5 V the PSRR falls to about 42 dB near 100 kHz: 75 mV p-p. The plots stop at 10 MHz and at 150 mA; above either the cell is `?`.
- **Line steps.** Edges faster than 0.5 V/µs can switch the outputs off for a moment (p.29).
- **Start.** Undervoltage lockout at 1.4 to 3.1 V rising, 120 mV hysteresis (p.7). The outputs start when PWR_ON is high and both inputs are past their lockout. For the two rails to rise in step, the inputs must be up before PWR_ON goes high or rise in less than about 10 ms (p.9, p.24).
- **While PWR_ON is low.** The regulator takes 3.75 µA typical, 6.5 µA maximum (p.7, at 33 V). D3 is reverse biased by whatever voltage the net has and leaks into +5V0AMP: 0.11 mA at 1 V and 0.17 mA at 4 V, typical at 25 °C (PMEG2010AEB Fig. 2; the table gives 0.17 mA typical and 0.6 mA maximum at 10 V), and about 4 times that at 50 °C (the 85 °C curve is 32 times the 25 °C curve). So this sheet draws nothing in the off state only if VPOS_PRE is at 0 V then.
- **This sheet unpowered.** If +5V0AMP is held up while VPOS_PRE is at 0 V, D3 conducts (0.23 V typical at 100 mA) and the output capacitance empties into the pre-rail.

### VNEG_PRE (power in, through the negative input link FB2)

The mirror of VPOS_PRE, with these numbers:

- **Least input for regulation.** 5.187 V + 0.400 V × 155/150 (maximum dropout, p.7) + 8 mV in FB2: **VNEG_PRE ≤ −5.61 V**. At the 193 mA overload the rail need not regulate.
- **For the stated ripple rejection.** −6.02 to −6.19 V.
- **Survives.** −20 V (D4) to +0.3 V (U4, p.5).
- **Current.** 118 mA typical, 157 mA at the peak, 195 mA in the overload; about 0.36 mA with no load; 300 mA typical and 500 mA maximum into a short. While PWR_ON is low: 2.25 µA typical, 4.5 µA maximum, plus the leakage of D4 if the net is not at 0 V.
- **Capacitance.** C20 (10 µF) and C21 (100 nF): 10.1 µF nominal.
- **Ripple it tolerates.** PSRR of the negative regulator at 150 mA with the input at −6.0 V, typical (Figs. 5-3, 5-5): at least 50 dB from 10 Hz to 2 MHz (lowest near 300 kHz), 32 dB at 10 MHz: 190 mV p-p and 24 mV p-p. At −5.5 V about 43 dB near 1 MHz: 85 mV p-p.
- **Start.** Lockout at −1.4 to −3.1 V, 70 mV hysteresis (p.7).

### +5V0AMP (power out)

- **Value.** VFBP × (1 + R14/R15) = 1.188 × 4.24 = 5.0371 V.
  - Regulator: ±1.5 % over line, 1 to 150 mA and −40 to 125 °C (p.7): 4.9616 to 5.1127 V.
  - Resistors, 0.1 % each: the gain lies between 1 + 3.24 × 0.999/1.001 = 4.2335 and 1 + 3.24 × 1.001/0.999 = 4.2465, that is ±0.153 %: 4.9540 to 5.1205 V.
  - Feedback bias current, ≤ 100 nA × 32.4 kΩ (p.8): up to +3.2 mV. **4.954 to 5.124 V.**
  - Not included: R14 (0603) and R15 (0402) need not track with temperature. At 25 ppm/°C each (assumed) and 25 K that is up to ±4.8 mV more.
- **Conditions.** The range holds for 1 to 150 mA, with VPOS_PRE ≥ 5.75 V. Between 150 mA and the 186 mA peak of POST-01 nothing is guaranteed (PO-06); the typical part holds its output flat up to its limit near 330 mA (Fig. 5-46).
- **Least load.** The regulator cannot sink. With 1 V across it D3 leaks up to about 0.11 mA × 4.2 (50 °C) × 3.5 (maximum over typical) = 1.6 mA into the output, against 0.12 mA taken by R14 and R15. A load of 2 mA keeps the rail at its set point; the other boards take far more whenever they are on.
- **Output impedance at DC.** −0.09 % typical from 1 to 150 mA (p.7): −4.5 mV, about 30 mΩ.
- **Capacitance.** C25 (10 µF, about 6 to 9 µF effective, assumed) and 10 nF through C23 to the feedback pin. The regulator needs 2.2 µF effective at the pin and states no maximum (p.4, p.29).
- **Noise.** 21.7 µV rms from 10 Hz to 100 kHz with 100 nF on NR/SS (Fig. 5-16). The density is about 0.03 µV/√Hz at 100 kHz and 0.01 µV/√Hz from 1 MHz: 19 µV (0.1 to 1 MHz), 30 µV (1 to 10 MHz), 32 µV (10 to 20 MHz, extrapolated flat). Root of the sum of squares: 53 µV rms, × 6.6 = 0.35 mV p-p. An upper estimate.
- **Start.** After a delay (0.3 ms with 4.7 nF on NR/SS, p.8; under 1 ms with 100 nF) the output follows NR/SS. Equation 5 (p.30) with 350 kΩ, 100 nF and 5.1 µA gives 17.9 ms; 12.9 to 29.2 ms over the charging current (3 to 6.7 µA) and ±10 % on C22. The charging current stops near 1.07 V of 1.19 V (Fig. 5-53); the last 10 % follows 350 kΩ × 100 nF = 35 ms. Inside 1.5 % (the bottom of the guaranteed range) after 18 + 35 × ln(10.1/1.5) = 85 ms; inside 0.1 % after about 180 ms. The initial slope is 7.5 µA/100 nF × 4.24 = 318 V/s: 3.2 mA of charging current per 10 µF on the net, 32 mA for 100 µF.
- **Turn-off.** The regulator sinks 2.1 mA typical (1.9 mA at 0 °C, 3.0 mA at 85 °C, Fig. 5-54) until the output is below about 0.6 V (p.23); after that only R14 + R15 = 42.4 kΩ. With no other load, 10 µF falls from 5 V to 0.6 V in 21 ms and 100 µF in 210 ms.
- **Wrong polarity.** D5 conducts when the net goes below ground: 0.23 V typical and 0.29 V maximum at 100 mA, 0.30 V typical at 300 mA (PMEG2010AEB p.3, Fig. 1, 25 °C), about 0.02 V more at 0 °C; estimated maximum 0.42 V at 300 mA.
- **Shorted.** The pre-rail must supply the current limit. The regulator dissipates VPOS_F × limit and ends in thermal shutdown for a high-limit part (PO-04). It restarts by itself when the short is removed.
- **While PWR_ON is low.** 0 V if VPOS_PRE is at 0 V. If VPOS_PRE is live, D3's leakage lifts the net to about 0.6 V, where the active discharge takes the current, or less if the other boards load it (PO-01). The regulator's own off-state leakage needs a 5 µA load (p.8 note 2): across 42.4 kΩ that is at most 0.21 V.

### −5V0AMP (power out)

- **Value.** −VBUF × R16/R17 = −1.19 × 4.22 = −5.0218 V.
  - Regulator: ±3 % (p.7): magnitude 4.8711 to 5.1725 V.
  - Resistors, 0.1 % each: ratio ±0.2 %: 4.8614 to 5.1828 V.
  - Feedback bias current, ≤ 100 nA × 42.2 kΩ: up to 4.2 mV more magnitude. **−4.861 to −5.187 V.**
  - Not included: tracking of R16 (0603) against R17 (0402), up to ±6.3 mV more.
- **Conditions.** 1 to 150 mA, VNEG_PRE ≤ −5.61 V. The 155 mA peak and the 193 mA overload are above the rating (PO-06); 193 mA is below the least current limit (200 mA).
- **Load regulation.** 0.715 % typical from 1 to 150 mA (p.7): 36 mV. Figs. 5-37 to 5-39 show the accuracy figure rising with load, which reads as the magnitude growing with load.
- **Least load.** As +5V0AMP: 2 mA, because of the leakage of D4.
- **Capacitance.** C26 (10 µF) and 10 nF through C24.
- **Noise.** 23.2 µV rms from 10 Hz to 100 kHz (Fig. 5-17); 53 µV rms and 0.35 mV p-p to 20 MHz by the same estimate.
- **Start.** The same ramp as +5V0AMP, in the ratio of the set points. The negative output leaves zero within ±40 µs of the positive, and the two differ by at most 300 mV in that time (p.8).
- **Turn-off.** Sinks 3.0 mA typical (3.3 mA at 0 °C, 2.5 mA at 85 °C, Fig. 5-55) down to about 0.6 V of magnitude, then R16 + R17 = 52.2 kΩ into the BUF pin (taken as 0 V when off). 10 µF falls in 15 ms.
- **Wrong polarity.** D6 conducts when the net goes above ground, with the same figures as D5.

### GND

The return of both rails and of every capacitor on the sheet. The regulator's ground pin carries about 0.1 mA unloaded and 1.2 mA (positive) and 1.4 mA (negative) at 150 mA (Figs. 5-56, 5-57). The thermal pad is ground and is the heat path (p.4, p.35).

## Assumptions about the neighbours

- **Whoever drives PWR_ON:**
  - gives at least 2.69 V into 57 kΩ for on, and at most 0.48 V or an open line for off;
  - makes fast, monotonic edges;
  - never holds PWR_ON above (VPOS_F + 0.3 V)/0.825. In particular PWR_ON is not high while VPOS_PRE is near 0 V, or the 0.36 mA through R12 is acceptable (PO-05).
- **Whoever makes VPOS_PRE and VNEG_PRE:**
  - gives 5.75 to 10 V and −5.61 to −10 V at the currents above; 6.1 V of magnitude or more for the ripple rejection stated;
  - keeps ripple below 190 mV p-p up to 2 MHz and below about 19 mV p-p at 10 MHz, and has no significant content above 10 MHz, where this sheet rejects little and its input links are 0 Ω;
  - is up before PWR_ON goes high, or rises in under 10 ms;
  - survives, or limits, the 330 mA typical and 500 mA maximum that a shorted output draws;
  - is stable with 10.1 µF of ceramic added on each rail;
  - is at 0 V while PWR_ON is low. If not, D3 or D4 leaks: off-state drain and a voltage on the dead rail (PO-01).
- **Whoever loads +5V0AMP and −5V0AMP:**
  - draws between 2 mA and 150 mA for the stated accuracy; more than 150 mA is outside the regulator's rating;
  - adds capacitance freely (about 90 µF on +5V0AMP per the requirements): the start-up charging current is 3.2 mA per 10 µF;
  - waits about 85 ms after PWR_ON before relying on the rails being inside their range, 180 ms for the last 0.1 %;
  - does not drive either rail from outside;
  - accounts for its own drop in the connector and wiring: the regulator senses at its own pins.

## Against the requirements

| Requirement | What this sheet achieves | Margin |
|---|---|---|
| POST-01: +5V0AMP ≥ 4.96 V, typ 5.04 V, 0 to 186 mA | 5.037 V nominal; 4.954 to 5.124 V guaranteed for 1 to 150 mA with VPOS_PRE ≥ 5.75 V; not guaranteed from 150 to 186 mA | typ met; minimum short by 6 mV (PO-02); above 150 mA bench only (PO-06) |
| POST-02: −5V0AMP magnitude ≥ 4.87 V, typ 5.02 V, 0 to 155 mA; survives 193 mA | 5.022 V nominal; 4.861 to 5.187 V guaranteed for 1 to 150 mA with VNEG_PRE ≤ −5.61 V; 193 mA is below the least current limit | typ met; minimum short by 9 mV (PO-03); above 150 mA bench only (PO-06) |
| POST-03: ≤ 1 mV p-p in 20 MHz | own noise ≤ 0.35 mV p-p (estimate); the rest depends on the pre-rails' ripple, of which it passes 1/316 up to 2 MHz and 1/32 at 10 MHz | about 0.6 mV p-p left for ripple; settled at the comparison |
| POST-04: ≤ 0.5 V of wrong polarity | clamp diodes: ≤ 0.29 V at 100 mA, about 0.42 V at most at 300 mA; both rails off when one input is missing | ≥ 0.08 V at 300 mA |
| POST-05: rise and fall together | rise: one ramp for both. Fall: released together, then each by its own load (PO-07) | no number set |
| POST-06: survives shorts for any time | current limit and thermal shutdown; links and diodes inside their ratings; restarts by itself. The junction runs above its limits meanwhile (PO-04) | not shown from the datasheet |
| POST-07: nothing on the outputs while PWR_ON is low | 0 V with both pre-rails at 0 V; up to about 0.6 V on +5V0AMP if VPOS_PRE is live (PO-01) | depends on the pre-rails |
| R-11: off-state drain (this sheet's part) | 0 with both pre-rails at 0 V; otherwise about 0.15 mA typical at 25 °C through D3 (PO-01) | depends on the pre-rails |

## What the fix part of PO-01 would change (not fitted)

Added 2026-12-17, after the PMEG6002EB datasheet came into the store. The CSV and everything above describe the sheet as it stands, with PMEG2010AEB as D3 and D4. If D3 and D4 became PMEG6002EB, these entries would change (pages of the PMEG6002EB extract; the arithmetic is in `1-internal.md`):

| Net | Entry | Now | With PMEG6002EB |
|---|---|---|---|
| VPOS_PRE | draw while PWR_ON is low, net at 4 V | 3.75 µA + 0.17 mA typ at 25 °C; about 4 times the diode's part at 50 °C | 5 µA typ at 25 °C, 12 µA typ at 50 °C; worst case 13 µA at 25 °C and about 47 µA at 50 °C (p.3, Fig. 2) |
| VNEG_PRE | draw while PWR_ON is low, net not at 0 V | 2.25 µA + the same diode leakage | 2.25 µA typ + the same new diode leakage |
| +5V0AMP | level while PWR_ON is low and VPOS_PRE is live | up to about 0.6 V | 1.3 µA × 42.4 kΩ = 55 mV typ at 25 °C or less |
| +5V0AMP, −5V0AMP | least load to stay at the set point | 2 mA | none: at most 27 µA of leakage at 50 °C against 119 µA in the feedback resistors |
| +5V0AMP, −5V0AMP | survives: how far past its input before the regulator's 0.3 V limit is passed | to about 100 mA of reverse current (0.29 V max, 25 °C) | to about 10 mA (0.30 V max at 10 mA; 0.47 V max at 100 mA, p.3) |
| VPOS_PRE, VNEG_PRE | survives | ±20 V (diode) | ±36 V (U4; the diode is rated 60 V, p.2) |
| +5V0AMP, −5V0AMP | pulse the diode carries when an input collapses | 1 A, 6 A for 8 ms | 0.2 A, 2.5 A for 8 ms (p.2) |

Nothing else in the black box depends on D3 and D4.

## Unknowns

- **Cells marked `?`:**
  - PWR_ON, survives_max: the current the enable pin tolerates when it is above the regulator's input. The datasheet gives a voltage limit only.
  - VPOS_PRE and VNEG_PRE, noise: the ripple tolerated above 10 MHz. The PSRR plots stop at 10 MHz.
- **Assumed, not from a datasheet:**
  - the effective capacitance of the 10 µF parts at 5 to 6 V (6 to 9 µF);
  - 25 ppm/°C for the feedback resistors;
  - the factor 6.6 from rms to peak-to-peak noise;
  - the BUF pin at 0 V while the regulator is off.
- **Outside the datasheet:** regulation, dropout and PSRR between 150 mA and the peak loads. The dropout at 186 mA is scaled from the 150 mA figure.
- **Typical only:** the soft-start resistor (350 kΩ), the active-discharge currents, the PSRR and noise curves, and the diode leakage against temperature.

# TCA - comparison of the black boxes (review 2026-12-11_bfa5fe6)

| | |
|---|---|
| Review prepared at | bfa5fe6 |
| Design compared | 836b184 (HEAD 3022d2a) |
| Review skills version | bd32bca477 (design-check.md; skills repo b309a61) |
| Black boxes | Amp Bias eeac924 · E-O Converter 91f4b86 · Front End b286f3f · Connectors 79a6d5d · Digital Receiver 35cfd59 · Calibration 3022d2a · Switch ea976d9 |
| Started / last updated | 2026-12-12 / 2026-12-12 (Gate B decided; fixes d10cb00, 88b5d1d, dc5d239) |

Notes about this design from memory or earlier conversations: **seen and not used.** This window was started from the Probe_Power_Board folder, so the session loaded memory notes that summarise earlier TCA work and the sheet reviews. They were ignored. The answer-key topic file was not opened. Every number below comes from the black boxes, the requirements, datasheets, or the sibling boards' design files cited.

Sibling-board sources used for the board edge (read-only):
- **ProbeControl** (team repo, last change 8e585fc): `MCU.SchDoc`, `Connectors.SchDoc`, `I2C Level Shifter.SchDoc`, `ProbeControl/ProbeControl.ioc`. MCU STM32G473CBU6: datasheet DS12712 Rev 5, fetched to the session scratch, not stored in `reviews/datasheets/`.
- **Power board** (Probe_Power_Board repo, 4e5508a plus uncommitted sheet edits): `Post-regulator.SchDoc`, `Connectors.SchDoc`, `Latch and Lockout.SchDoc`, `DESIGN.md` §1.4, §1.5, §4.3, §4.8, §5.3. Regulator TPS7A3901: datasheet SBVS263B, fetched to scratch.
- **ProbeControl level shifter** TCA9406: datasheet SCPS221G, fetched to scratch.

## Design check

`compare/design-check.md`: 0 issues, 0 checks, 17 info rows. Every black box is newer than its sheet's last change.

The 17 `interface-pins-changed` rows are the sheet windows' fixes. In each case the black box's `pins_here` already matches the sheet:
- Amp Bias: U3.6 moved from COM to +2V50REF.
- E-O Converter: D1.4 replaced by R71.1 on +2V50REF; C70 added on COM.
- Front End: R66 added and R13.2 removed on COM.
- Connectors: L2/L5/L7–L10 replaced by R80–R85; C80–C84 added on COM.
- Digital Receiver: R22.2 removed from +5V0AMP.
- Calibration: R90.2 added on +2V50REF; U10.6 removed from +5V0AMP.
- Switch: C49 added.

No interface was added or removed, no designator is repeated, and the design files are clean. 50 part changes since prep are listed for the PCB hand-off.

## Per net

Units: full scale (FS) is ±5 V differential at J1 = ±1.0 V at OUT (U6 side of R16) = ±0.997 V at the E-O input (IN). So 1 % FS = 10 mV at OUT.

### +2V50REF (Amp Bias -> E-O Converter, Front End, Calibration)

| Check | Provider: Amp Bias | E-O Converter | Front End | Calibration | Margin | Result |
|---|---|---|---|---|---|---|
| level (works) | 2.981–3.017 V | 2.5–3.3 V | 3.000 V (formulas) | 0.04 V to +5V0AMP − 0.04 V | +0.48 / +0.28 V (E-O) | ok; name says 2.50 V: F-012 |
| level (survives) | ≤ +5V0AMP (series reference) | 15 V | – | +5V0AMP + 0.7 V | > 1.9 V | ok |
| load: current | sources ≤ 25 mA, own load 3.0 mA | 0.47 / 0.9 / 2.5 mA | −0.35 / 1.0 / 2.35 mA | 0.30 mA | total 3.42 / 5.2 / 8.15 mA (min / typ / max) against 25 mA: 3.1× | ok |
| load: sink | cannot sink | – | sinks up to 0.35 mA | – | the net always sources ≥ 3.42 mA | ok (settles Front End's "must sink 0.35 mA") |
| load regulation | 100 µV/mA | – | – | ≤ 1 Ω wanted | 0.47 mV over the whole 3.42–8.15 mA span | ok |
| capacitance | C2 10 µF; keep low-ESR total ≲ 10 µF | 0 direct (C70 1 µF behind 100 Ω, C46–C48 behind ≥ 4.2 kΩ) | 0 direct (C20 behind 1 kΩ) | 0 | 10 µF low-ESR in total | ok (watch-list row met) |
| noise | 94 µVrms 10 Hz–10 kHz | only the ≤ 541 Hz monitors | ×2/3 into a 2.4 kHz monitor | ≤ 3 mV for 1 mV at CAL FS | > 30× | ok |
| states | follows +5V0AMP | negative monitors if absent while −5V0AMP is up | – | must stay ≤ +5V0AMP + 0.3 V | see below | ok |

- **Sum, not the part.** The Front End's R17 path sinks up to 0.35 mA when U6_OUT > 3 V. Amp Bias's own 3.0 mA (R2) always outweighs it, so U1 never has to sink.
- **Signal-dependent load.** The load moves with the signal's slow content: the Front End by ±0.33 mA per volt of U6_OUT, the E-O photocurrent by ±0.05–0.47 mA. Into ≈ 0.02 Ω (DC) to 0.5 Ω (1 kHz) that is ≤ 0.4 mV. It reaches REF only × REF/V_REF (≤ 0.3 at the operating REF), so ≤ 0.12 mV at OUT (0.012 % FS). It reaches CAL × 1/3 at full scale, and only while calibrating.
- **Value.** Every consumer is designed for 3.000 V. The provider gives 2.981–3.017 V. The name says 2.50 V (F-012).
- **States.**
  - U1 is fed from +5V0AMP and is a series reference, so V_REF ≤ +5V0AMP always. Calibration's "R90 into U10's VREF clamp" case cannot occur.
  - E-O's state "+2V50REF absent while −5V0AMP up" needs the rails out of step. The power board's regulator (U4, TPS7A3901) ramps both rails together (see ±5V0AMP), and V_REF follows +5V0AMP within its dropout. So that state does not occur at power-up. See LD_K_MON / LD_BIAS_MON.

### +5V0AMP and −5V0AMP (no provider on the TCA: power board U4 via J2/J5 -> every sheet)

Source (power board, DESIGN.md §4.3; TPS7A39 SBVS263B p.7):
- +5V0AMP = 5.04 V, ±1.5 % plus 0.1 % resistors: 4.96–5.12 V.
- −5V0AMP = −5.02 V, ±3 %: −4.87 to −5.17 V.
- Rated 150 mA per channel; current limit 200 mA min, 330 mA typ.
- Load regulation 0.09 % (+) and 0.715 % (−) over 1–150 mA.
- Tracked soft-start: 18 ms, 0.28 V/ms. U4 holds both outputs off until both inputs are present.
- Contacts: 3 per rail per connector, ≤ 6.7 mΩ, so ≤ 1.4 mV drop at 0.2 A.

| Sheet | +5V0AMP typ / max (mA) | −5V0AMP typ / max (mA) | Notes |
|---|---|---|---|
| Amp Bias | 6.3 / 8.5 | 6.0 / 8.1 | |
| REF's load (Front End through U2B) | 0.5 / 8.6 | 0.5 / 8.6 | typ at \|REF\| ≲ 0.9 V; max at the input extremes |
| +2V50REF users other than Amp Bias (through U1) | 2.2 / 5.15 | – | E-O, Front End, Calibration |
| E-O Converter | 16.5 / 34 | 43 / 51.8 (70 in overload) | |
| Front End | 61 / 75 (95 in overload) | 61 / 75 (95 in overload) | |
| Digital Receiver | 3.2 / 6.9 | 3.0 / 5.7 | |
| Calibration | 3.35 / 5.5 (+1 while I2C is low) | 3.5 / 5.5 | |
| Switch (relay K1) | 0 / 38.4 (28.2 typ while calibrating) | – | |
| Connectors | 0 | 0 | pass-through |
| ProbeControl +5V0 (through its L3) | 1 / 3 | – | power board §1.4 figure |
| **Total, normal use** | **94** typ (122 calibrating) / **186** max | **117** typ / **155** max | |
| **Total, input overload** | 206 max | 193 max | |

| Check | Source | Consumers | Margin | Result |
|---|---|---|---|---|
| draw against rating | 150 mA per rail, ILIM ≥ 200 mA | 94 / 117 mA typ (63 % / 78 %); maxima 186 / 155 mA, 206 / 193 mA with input overload | typical ok; every maximum together exceeds the rating | F-002 |
| +5V0AMP voltage | 4.96–5.12 V | Front End needs ≥ 5.00 V for R-04's +20 V; Switch ≥ 4.50 V (hot coil); Digital Receiver ≥ 4.43 V; Calibration and Amp Bias 3.4–5.5 V; E-O 4.0–6.0 V | −0.04 V (Front End); +0.46 V (Switch) | F-003 (R-04) |
| −5V0AMP voltage | −4.87 to −5.17 V | Front End −IN/+IN negative common-mode limit (V− + 1.6 V) × 10 = −32.6 V at −4.87 V; E-O laser peak needs no more negative than −5.25 V; U5 −4 to −6 V | +0.08 V (E-O) | F-003 (R-04) |
| −5V0AMP stability for R-07 | ±3 % accuracy, no separate drift spec; 0.24 mV/mA load regulation | E-O needs ±11 mV (8.3 mA/V into the laser bias) | not guaranteed | F-001 |
| ripple / noise | LDO 27–29 µVrms; 1.38 MHz ≈ 60 µVpp (−) / 10 µVpp (+) (DESIGN.md §4.6) | Front End tolerates 30–50 mV near 1 MHz and 0.4–1 mV near 100 MHz; E-O 1.1 mV in-band | > 300× at 1.4 MHz; the 100 MHz content is not specified | ok at the switching frequency; HF content is a bring-up check (power board already asks for it) |
| order and ramp | tracked, 0.28 V/ms on the way up | OPA817 ≤ 1 V/µs; E-O prefers +5 V no later than −5 V | 3600× | ok; E-O's "−5 V first" state does not occur at power-up |
| inrush | 0.28 V/ms × ≈ 50 µF on each rail from the TCA | | 14 mA | ok |

- **Capacitance.** About 50 µF nominal on each rail from the TCA:
  - +5V0AMP: Amp Bias 11.2, E-O 8.1, Front End 0.3, Digital Receiver 20.2, Calibration 10.2, Switch 0.1 µF.
  - −5V0AMP: Amp Bias 10.1, E-O 20.2, Front End 0.3, Digital Receiver 10.1, Calibration 10.1 µF.

  The TPS7A39 wants ≥ 10 µF and has no upper limit given. ok.
- **Front End bulk.** The Front End's own decoupling is 3 × 100 nF per rail with no bulk (FE-F11). Bulk exists elsewhere on the board, so whether "nearby" is met is a layout question (PCB hand-off).
- **Power-down.** There is no ramp spec. From the loads and the capacitance above, −5V0AMP falls at about 1.9 V/ms (117 mA / ≈ 61 µF with the power board's C26) and +5V0AMP at about 1.3 V/ms. So the − rail goes first, which is E-O's benign order (laser off, reverse ≤ 0.83 V). It is an estimate: check on the first board (States).

### COM (no provider on the TCA: bus, the head ground and the probe reference)

- **One ground everywhere.** All seven sheets reference COM. J1 pin 2 is on COM (Front End `pins_here` J1.2), not on the REF net, which answers Amp Bias's assumption. The MCU's ground is COM over the bus (ProbeControl `Connectors.SchDoc`: J1/J3 pins 7, 10, 16; J2/J4 pins 7, 8, 16).
- **Large or fast return currents:**
  - laser anode, 21–47 mA DC plus ±9.3 mA at signal frequencies, D1 case to U5's decoupling (E-O);
  - relay coil, 22–38 mA, switched only while calibrating (Switch);
  - comparator output, 2 mA steps at up to 1 Mbit/s (Digital Receiver).
- **Sensitive points on COM:** U1/U2/U3 and C8 (Amp Bias); the divider bottoms R48, R66, C39, C41 and C18 (Front End); U9/U10 (Calibration). These set layout constraints (PCB hand-off).
- **DC error.** The relay step is 28 mA × a few mΩ ≈ 0.1 mV, only while calibrating. ok.

### REF (Amp Bias -> Front End)

| Check | Provider: Amp Bias | Front End | Margin | Result |
|---|---|---|---|---|
| level (works) | adjustable −2.81 to +2.88 V guaranteed | −2.55 to +2.55 V for full scale both ways | operating REF is about the E-O idle trim, ±0.87 V ± 70 mV (see NetK1_6): 1.6 V of room | ok; firmware keeps REF within ±2.55 V |
| level (survives) | ±5.5 V | ±7.3 V | 1.8 V | ok |
| load: current | ±20 mA linear, ≥ 50 mA short | (REF − U11_OUT)/748 Ω: up to ±8.6 mA | 2.3× | ok |
| load: impedance | 1.5 Ω typ, ≤ 4.8 Ω at DC; 2 Ω at 10 kHz; 0.2 Ω at 100 kHz; 0.02 Ω at 1 MHz | needs ≤ 0.5 Ω from DC to 1 MHz | 3–10× over at DC | F-007 |
| capacitance | C8 10 µF; LM7332 drives any capacitance (p.14) | C18 100 nF | +1 % on C8 | ok |
| noise | 9 µVrms at the zero, 120 µVrms at ±3 V (16 kHz band) | ≤ 2.9 mV rms DC–700 MHz | > 24× | ok |
| drift | 3 mV typ, 25 mV worst over 0–50 °C at REF ≈ 0 | 1:1 at OUT | 0.3 % / 2.5 % FS | F-001 (R-07) |
| states | fresh DAC: +3.0 V; programmed: stored code; one rail: ≈ 0 V | OUT = REF ± 70 mV once U6 is enabled | – | ok: +3.0 V puts OUT at +3.0 V (inside U6's ±3.55 V) and turns the laser off (NetK1_6) |

- **Amp Bias assumed a constant, high-impedance load.** The Front End hangs 748 Ω to U11_OUT = V(−IN)/10, so REF's current moves −0.13 mA per volt at −IN. With 1.5–4.8 Ω at DC, REF moves 0.2–0.65 mV per volt at −IN. That is the Front End's own Zs/1494 term: a 0.1–0.32 % change of the −IN path gain.
- **The DC trim (R66) nulls it at DC.** From the loop crossover (≈ 8 kHz) up, C8 takes over and Zs falls to 0.2 Ω at 100 kHz. So between about 10 kHz and 1 MHz the −IN/+IN balance is off by 0.1–0.32 %: about 50–60 dB of common-mode rejection there, and a 0.05–0.16 % step in differential gain between DC and 100 kHz.
- **R-15's points are still met.** At DC the trim holds; at 100/300 MHz the OPA695 terms of FE-F04 dominate. The gap is a band that R-15 does not name (F-007).

### CAL (Calibration -> Switch)

| Check | Provider: Calibration | Switch | Margin | Result |
|---|---|---|---|---|
| level | −1.09 to +1.03 V at any code (worst case, both rails up) | contacts 220 V, 2 A | – | ok |
| load | 100 Ω (R45) + 0.8–2.5 Ω; designed load ≥ 10 kΩ, fixed | at rest: open (≥ 1 GΩ, ≤ 1 pF); energised: the E-O input, R38 10 kΩ | load factor 0.990, inside the per-board TP8 measurement | ok |
| capacitance | 1–2 pF + relay + U5 | – | LM7332 drives any capacitance; R45 isolates | ok |
| states | fresh U10: +1.0 V; configured: +0.002 V; a rail missing: anywhere between the rails | relay at rest from power-up (COIL floats, R31) | CAL never reaches U5 at rest | ok; firmware order (below) |

- **Calibration's assumptions hold.** The load is fixed (R38, 0.1 %) and the relay isolates CAL at rest.
- **Switch's assumptions hold.**
  - "CAL steady while at rest": CAL changes only when firmware calibrates.
  - "CAL driver stable unloaded": R45 isolates U9B.
  - "CAL low impedance at HF": not needed, CAL is a DC source.
- **Firmware order.** A fresh calibration DAC (U10) uses VDD as its reference. If firmware writes codes before configuring it, CAL = 1.0 V − 0.665 × V_DAC, with V_DAC up to 5 V, which is down to −2.3 V. Switched to U5 with K1, that drives U5 to its negative limit and the laser to its 44–47 mA peak (EO-01). Rule: configure U10 and read it back (watch-list row) before K1 is ever energised.

### NetK1_7 (Front End OUT -> Switch IN) and NetK1_6 (Switch OUT -> E-O IN)

One signal path. The Front End drives through R16 (49.9 Ω) and the relay's rest contact into U5's input, which is held by R38 (10 kΩ to COM).

| Check | Front End | Switch | E-O Converter | Margin | Result |
|---|---|---|---|---|---|
| level (works) | OUT = REF − 0.2004·V_d, ±3.55 V linear | passes | IN within ±1.6 V (U5 swing) | full scale ±0.997 V plus the DC trim: 0.60 V of DC room | ok with the E-O bring-up trim (below) |
| level (survives) | saturates at ±3.85–4.05 V | 220 V | ±5 V powered | ≥ 0.95 V | ok |
| load | R16 49.9 Ω source; needs ≥ 10 kΩ ∥ ≤ 2 pF at the line end | ≤ 50 mΩ, 3.6 nH, ≈ 1.4 pF equivalent (up to 3.4 pF with coil and open contact) | R38 10.0 kΩ ∥ ≈ 1.3 pF | line-end C 1.3–4.7 pF against ≤ 2 pF | F-006 |
| gain | ×10 k/(10 k + 49.9) = 0.99503 | ≤ 0.0005 % | – | the −0.50 % is fixed and known | F-010 (firmware gain constant) |
| change-over | – | open for ≤ 8–10 ms | R38 holds IN at +70 mV typ, +230 mV max | see below | ok |
| states | U6 disabled (high-Z) below +5V0AMP ≈ 3.5 V; then OUT = REF | at rest from power-up | IN held by R38 | – | ok |

**DC room at IN.**
- E-O: I = I0 − 9.3 mA/V × V(IN), I0 = 21–27 mA, and the idle must be Ith + 14 mA. So the DC needed at IN is (I0 − Ith − 14 mA)/9.3 mA/V.
- With full scale ±0.997 V inside E-O's ±1.6 V, that DC must stay within ±0.60 V, i.e. Ith within I0 − 19.6 … I0 − 8.4 mA.
- The laser threshold is not in its datasheet (E-O unknowns), so whether REF alone can set the idle without clipping depends on the part. E-O's bring-up trim (R10/R53) is the remedy. This is E-O's EO-02 and stays with it; the comparison adds only the arithmetic above.

**Change-over (Switch's SW-01 sheet finding).**
- With OUT open, IN goes from its operating DC (≤ ±0.87 V) to +0.07–0.23 V.
- The laser therefore steps by at most 9.3 × (0.87 + 0.23) = 10.2 mA from the idle: within the ±10 mA signal swing (+0.2 mA at the extreme), for 8–10 ms.
- That stays inside R-08 (≤ 47 mA, ≥ 0 V reverse). Settled as safe.

**Overload.**
- +IN overload → OUT −3.85 to −4.05 V → IN −3.83 to −4.03 V → U5 at its negative limit → laser at 44–47 mA. Under the 100 mA limit; the 5 mW limit depends on the laser's slope (EO-01).
- −IN overload → U5 at its positive limit → laser off, reverse ≤ 0.83 V (D7 + R70).
- Both are inside E-O's survival range (±5 V powered).

**Stability.** While calibrating, OUT is an open line behind R16. U6 sees R16 plus an open stub, which is stable.

### OFFSET (Front End -> Connectors -> ProbeControl PB12)

At ProbeControl, CMN.AN0 → bead L13 → Analog0 → U1 pin 25 = PB12. That pin is TT_a and ADC4_IN3, ADC4's only channel (DS12712 p.62).

| Check | Front End | Connectors + MCU | Margin | Result |
|---|---|---|---|---|
| level (works) | 0.82–3.18 V linear; 2.000 V + REF/3 at zero input | ADC 0 to VREF+; VREF+ is tied to +3V3 on ProbeControl (MCU.SchDoc: U1.20 on +3V3) | 0.12 V at the top (less if +3V3 is low) | ok; reads full scale only with U6 saturated (3.35 V) |
| level (survives) | 0.65–3.35 V | TT pins ≤ 4.0 V; no positive injection (DS12712 p.80–81) | 0.65 V | ok |
| load | 667 Ω ∥ 100 nF; needs ≤ 1 µA (0.67 mV) | 1 kΩ + 10 nF, then TT leakage ≤ ±150 nA (p.126); dedicated ADC, so the sampling cap sees the same channel every time | 0.25 mV error | ok (Connectors' 4.3 mV assumed a muxed 100 kS/s ADC with 1 µA leakage: the real MCU is better) |
| reference | 2/3 × V(+2V50REF) offset term | ADC measures against +3V3 | V_REF and +3V3 errors enter the reading | F-008 |
| states | – | MCU powered whenever ±5V0AMP is up (power board) | – | ok |

### LD_MON, LD_TEMP, LD_K_MON, LD_BIAS_MON (E-O Converter -> Connectors -> ProbeControl)

| Net | MCU pin (ProbeControl) | Pin type | E-O range | Leakage error (source + 1 kΩ) | Result |
|---|---|---|---|---|---|
| LD_MON → CMN.AN1 | U1.31 PA9, ADC5_IN2 | FT_fda (USB-C dead-battery pin) | 0–2.7 V linear, ≈ 3.4 V saturated | ±4.5 µA × 4.16 kΩ = ±19 mV (±1.2 % at 1.6 V) | F-009 |
| LD_TEMP → CMN.AN2 | U1.26 PB13, ADC3_IN5 | TT_a | 0.81–2.12 V | ±150 nA × 3.9–8.3 kΩ = ±1.2 mV (0.04 K) | ok |
| LD_K_MON → CMN.AN3 | U1.16 PC4, ADC2_IN5 | FT_fa | 0.75–1.05 V (1.65 V clamped) | ±100 nA × 6 kΩ = ±0.6 mV | ok |
| LD_BIAS_MON → CMN.ADC1_SPR | U1.27 PB14, ADC1_IN5 | TT_a | 1.21–1.24 V | ±150 nA × 8.7 kΩ = ±1.3 mV | ok |

Pin types: DS12712 p.59, p.62, p.64. Leakage: p.126.

- **Capacitance.** E-O's 100 nF at each node sets the 207–541 Hz corners. The Connectors' 1 kΩ/10 nF adds a pole at 15.9 kHz and supplies the sampling charge. ok.
- **Negative states (EO-11).** LD_K_MON −0.55 V and LD_BIAS_MON −1.08 V need +2V50REF absent while −5V0AMP is up. With the power board's tracked rails, and V_REF following +5V0AMP, LD_BIAS_MON = 0.7685·V_REF + 0.2315·LD_BIAS stays ≥ 0 during the ramp. If it ever happened, ≤ 0.13 mA of negative injection is far inside the −5 mA per pin allowed (p.81). Settled.
- **Ratiometric assumption.** E-O assumes the ADC reference is +2V50REF or a known ratio of it. It is +3V3 (F-008).
- **MCU unpowered.** On this head +3V3 is on whenever ±5V0AMP is on (power board state table, DESIGN.md §1.1). If it did happen, these pins take no positive injection (p.81), and every level is below the 4.0 V absolute maximum. Settled.

### COIL (ProbeControl PB9 -> Connectors L6 -> Switch)

| Check | Provider: MCU via Connectors | Switch | Margin | Result |
|---|---|---|---|---|
| levels | STM32 push-pull 3.3 V: VOH ≥ VDD − 0.4 V at 8 mA; at 0.3 mA load near the rails | VIL ≤ 0.43 V, VIH ≥ 2.04 V | > 0.4 V high; low ≈ 0.4 V at the 8 mA spec, ≈ 0 at 0.3 mA | ok |
| reset | all I/Os floating inputs during and after reset (DS12712 p.55) | R31 holds the relay at rest; no pull-up below 73 kΩ | – | ok: K1 at rest (SW-02, States) |
| timing | firmware | 8 ms to CAL, 10 ms back to IN | – | firmware list |
| name / intent | ProbeControl names this line SPI1_CS2 (MCU.SchDoc U1.47 → L11 → CMN.GPIO0; .ioc PB9 "SPI1_CS2") | TCA Interfaces: GPIO0 = relay coil | – | F-005 |

### FIBER_RX (Digital Receiver -> Connectors R80 -> ProbeControl PC11)

| Check | Provider: Digital Receiver | MCU (PC11, FT_f, UART4_RX) | Margin | Result |
|---|---|---|---|---|
| levels | VOH 2.64–3.23 V, VOL ≈ 0.01 V | VIH ≥ 0.7 × VDD = 2.31 V; VIL ≤ 0.3 × VDD = 0.99 V (p.126) | 0.33 V high; 0.98 V low | ok (settles the requirements' open question) |
| survives | – | FT: ≤ min(VDD, VDDA) + 4 V; no positive injection | > 0.7 V even unpowered | ok (DR-04: no clamp current; that state does not occur either) |
| load | needs ≥ 20 kΩ ∥ ≤ 50 pF | input + bead + ≈ 1 pF tap on the power board: ≤ 20 pF | τ ≤ 32 ns against a 1 µs bit | ok |
| polarity | idles low (light on) | UART4 needs RXINV (DR-08); not yet set in the .ioc | – | firmware list |

### I2C4_SCL, I2C4_SDA (Calibration and Amp Bias <-> Connectors <-> ProbeControl TCA9406 <-> MCU PC6/PB7)

| Check | Value | Result |
|---|---|---|
| pull-ups | Calibration R26/R28 10 kΩ ±5 % to +5V0AMP, in parallel with the TCA9406's internal 10 kΩ to its VCCB = ProbeControl +5V0 = +5V0AMP through L3 (SCPS221G p.1; ProbeControl Connectors and I2C Level Shifter sheets); ProbeControl R19–R22 and Amp Bias R4/R6 Omit. Two sets: ≈ 4.9 kΩ to the same rail | works; F-011 (note) |
| levels | high = the pull-up rail = the DACs' own VDD, so VIH 0.7 × VDD is always met; low ≤ 0.4 V at 3 mA | ok |
| sink current | (5.12 − 0.4) V / 4.87 kΩ ≈ 1.0 mA ≤ 3 mA | ok |
| rise time | bus ≈ 30 pF (2 × 3 pF DACs, TCA9406 B port, two connector pairs, tracks): 0.8473 × 4.87 kΩ × 30 pF ≈ 0.12 µs; the .ioc's I2C4 timing 0x40B285C2 is ≈ 100 kHz (1 µs allowed) | ok |
| MCU 5 V tolerance | the MCU pins sit on the TCA9406's 3.3 V side and are FT_f anyway (DS12712 p.63, p.69) | ok (settles the requirements' open question) |
| addresses | 0x60 (U3), 0x61 (U10); ProbeControl's I2C4 goes only to the shifter | ok |
| unpowered | TCA9406: both ports high-Z when VCCA or VCCB is at 0 V (SCPS221G p.1); TCA off with the MCU on gives no back-feed | ok (watch-list back-feed row) |
| general call | both DACs reload their EEPROM on a General Call Reset | firmware list |

### +3V3 (pass-through only)

J2/J5 pin 10. The power board's TPS63001 feeds ProbeControl (+3V3.CMN through L2), and that rail is also the MCU's VREF+. Nothing on the TCA uses it. ok.

## Board

### Rail budget

| Rail | Source and rating | TCA typ | TCA max (normal / overload) | Other loads | Total typ | Margin typ |
|---|---|---|---|---|---|---|
| +5V0AMP | power board U4 TPS7A3901, 150 mA (ILIM ≥ 200 mA); contacts 3 A | 93 (121 calibrating) | 183 / 203 | ProbeControl +5V0 1 / 3 | 94 (122) | 56 mA (37 %) |
| −5V0AMP | U4, 150 mA (ILIM ≥ 200 mA) | 117 | 155 / 193 | none | 117 | 33 mA (22 %) |
| +2V50REF | Amp Bias U1 REF3030, 25 mA | 5.2 | 8.15 | – | 5.2 | 3.1× at max |
| +3V3 | power board U7 | 0 | 0 | ProbeControl | – | – |

- **States combined.** The maximum column takes every sheet's maximum at once: relay energised, all parts at their temperature maximum, and REF at an input extreme. Overload adds the Front End's and E-O's overload currents.
- **Stale budget.** The power board's own budget (DESIGN.md §1.4: +5V0AMP 51 typ / 100 peak, −5V0AMP 47 / 65 mA) predates the 300 MHz TCA. The TCA now draws 2.5× that on −5V0AMP (F-002).
- **Runtime (R-10)**, recomputed with the power board's own method (DESIGN.md §4.8):
  - + rail: 5.86 V × 94 mA / 0.87 = 0.633 W.
  - − rail: 5.91 V × 117 mA / 0.80 = 0.864 W.
  - +3V3: 0.196 W. Contacts and fuse: 0.022 W.
  - Total 1.72 W.
  - 11.5 Wh (NCR18650GA, 3350 mAh) gives **6.7 h**; 10.35 Wh (3000 mAh) gives **6.0 h**. R-10 asks ≥ 6 h. The requirement's own estimate (112 / 79 mA → 7.4 h) is out of date.
  - Inverter efficiency at 117 mA is read from TI's 50 mA curve; the real figure may be a few points lower.

### Signal chain end to end

Composed from the black boxes' `transfer` cells, with signs, J1 to laser current:

- U6_OUT = REF − 0.2004 × V_d, with V_d = V(+IN) − V(−IN) (Front End).
- IN = 0.99503 × U6_OUT (R16 into R38; relay ≤ 50 mΩ).
- I_laser = I0 − 9.3 mA/V × IN, range 8.9–9.95 mA/V (E-O).
- **ΔI_laser = +1.854 mA/V × V_d** (1.74–2.00 mA/V with the Front End's uncalibrated −1.8 to +0.8 % and E-O's range).
- **Sign:** more volts at +IN give more light, as the E-O sheet note states. The requirements do not state the sign the receiver expects (F-014).

| Quantity | Value | Requirement | Result |
|---|---|---|---|
| Full scale at J1 | ±5 V → OUT ∓1.002 V → IN ∓0.997 V → laser ±9.27 mA (±8.7 to ±10.0) | R-02 ±5 V; Fibre out ±10 mA around threshold + 14 mA | swing 7 % below the interface figure (F-010); the scope-end calibration absorbs it |
| Headroom | U6: 2.55 V each way at REF = 0; IN: 0.60 V of DC room after full scale; U5_OUT ±2.0 V inside ±3.2 V | – | ok with E-O's bring-up trim (EO-02) |
| Gain error, before scope-end calibration | Front End −1.8 to +0.8 %; R38 load −0.50 % (fixed, known); E-O slope 8.9–9.95 mA/V (calibrated) | R-06 ±1 % after calibration | the scope end calibrates U5 onwards with CAL; the Front End is outside the loop (accepted compromise). R-06 then rests on FE-05 (±0.5 %) + CAL-01 (±0.3 %) + the rest. FE-F02 decides it |
| Offset / drift | see R-07 below | R-07 ±1 % FS | F-001 |
| Bandwidth (small signal) | Front End +IN 680, −IN 380–446, symmetric 470–514 MHz; E-O 700–890 MHz (typical laser), 610–720 MHz (slowest); line-end pole 1/(2π·49.9 Ω·C_end) = 0.68–2.45 GHz | R-13 ≥ 425 MHz | see cascade |
| Noise | Front End 0.07–0.08 % FS; REF ≤ 0.012 %; relay 0; E-O 0.19–0.30 % (its 0.18–0.28 % rescaled to the real ±9.27 mA full scale) → RSS 0.31 % FS, excluding rail HF noise | R-14 ≤ 0.7 % | ok, 2.2× |
| Overload | see NetK1_6: laser 44–47 mA or off; U6 −input 10–13 mA beyond ±34 V (FE-F07) | R-05, R-08 | EO-01, FE-F07 (sheet findings) |

**Bandwidth cascade** (1/BW² = Σ 1/BWᵢ², well-damped stages).

The line-end pole, 1/(2π × 49.9 Ω × C_end) with C_end = 1.3–4.7 pF (680 MHz to 2.45 GHz), is a separate term. Step 3 confirmed that neither the Front End's model (U6 only, 1-internal "Bandwidth") nor E-O's (U5 driven by an ideal source, "EO-01 on paper") includes it.

| Drive | Front End | E-O | Line end | TCA | R-13 425 MHz |
|---|---|---|---|---|---|
| symmetric | 470–514 | 610–890 | 680–2450 | 327–438 MHz | met only at the good end |
| +IN only | 680 | 610–890 | 680–2450 | 378–528 MHz | met except at the worst end |
| −IN only | 380–446 | 610–890 | 680–2450 | 291–394 MHz | not met |
| after FE-F05's lead capacitor (symmetric 660–690, −IN 635–700) | 635–690 | 610–890 | 680–2450 | 369–532 MHz | met unless the slowest laser and 4.7 pF coincide |
| full-scale swing | ≈ 540 (slew) | ≈ 500 (4 Vpp at U5_OUT) | 680–2450 | ≈ 323–367 MHz | R-13 is a small-signal figure (EO-07) |

The Front End's −IN pole (FE-F05) is the main shortfall. Once it is fixed, the unbudgeted line-end capacitance (F-006) and the slowest laser decide R-13. The first-board measurement in F-006 settles the line end.

### R-07: offset after auto-zero (F-001)

R-07 (±1 % FS = ±10 mV at OUT over 0–50 °C) cannot be checked, because the requirements do not say what the auto-zero measures or how often it runs. Two readings give different budgets.

**(a) Auto-zero closes over the whole link** (the scope end measures the received zero and sets the bias DAC over the fibre downlink), repeated as the temperature changes. Then every static term cancels, and R-07 is left with:
- the DAC step, 1.47 mV at OUT = 0.15 % FS;
- the drift since the last auto-zero.

Met if the auto-zero runs often enough.

**(b) Head-side, open loop** (OFFSET read by the MCU's ADC, laser drift from the LD_TEMP table). Drift terms over 0–50 °C at OUT:

| Term | Typical | Worst | Source |
|---|---|---|---|
| REF drift at its zero (resistor TCR assumed ±25 ppm/°C) | 3 mV | 25 mV | Amp Bias black box |
| U6 offset drift | part of FE-F18's ±67 mV static | – | Front End |
| E-O bias-resistor drift | – | ±9 mV (±0.9 % FS) | E-O black box |
| −5V0AMP drift into the laser bias (0.089 % FS per mV) | ≈ 12 mV of rail (50 ppm/°C bandgap, assumed) → ≈ 1.1 % FS | ±3 % accuracy, no drift spec | TPS7A39 p.7; E-O |
| U5 offset drift | 0.1 % FS | – | E-O |
| laser threshold drift | LD_TEMP table, accuracy not stated | – | E-O |
| OFFSET reading against +3V3 (2/3·V_REF term ×3 at U6_OUT) | ≈ 6 mV | 21 mV | F-008 |

In case (b) the typical terms alone are about 1.5 % FS, so R-07 is not met. In case (a) it can be. That is a design decision for the user, plus a per-sheet split of R-07 that the requirements do not have yet.

### Requirement allocation

| Requirement | Board value | Sheet shares | Combined | Holds? |
|---|---|---|---|---|
| R-01 link 300 MHz | 300 MHz | TCA 425, ProbeAmp 425 | 1/√(2/425²) = 300.5 MHz | yes |
| R-13 TCA 425 MHz | 425 MHz | Front End 700, Switch 1500, E-O 700 | 1/√(1/700² + 1/1500² + 1/700²) = 470 MHz | yes (the split works; the achieved figures do not, see cascade) |
| R-12 noise 1 % FS | 1 % | TCA 0.7, ProbeAmp 0.7 | RSS 0.99 % | yes |
| R-14 TCA noise 0.7 % | 0.7 % | Front End 0.3, E-O 0.6 | RSS 0.67 %, leaving 0.2 % for REF, relay and rails | yes |
| R-06 gain ±1 % | ±1 % | CAL-01 0.3 %, Front End FE-05 0.5 % (not calibratable) | 0.8 % linear, leaving 0.2 % for the scope end and drift between calibrations | tight but adds up |
| R-15 CMR 60/30/20 dB | – | Front End FE-06 = R-15 (the only stage that sees common mode) | – | yes |
| R-07 offset ±1 % FS | ±1 % | no per-sheet shares | – | split missing (F-001) |
| R-10 runtime 6 h | 6 h | no per-sheet shares | 6.7 h / 6.0 h (cell dependent) | see rail budget |

### Alternate paths (CAL against the probe input)

- **Gain.** CAL reaches U5 through R45 (100 Ω) into R38: × 0.990. The probe path reaches U5 through R16 (49.9 Ω) into R38: × 0.995. They need not match: CAL is measured per board at TP8 with K1 in CAL position (CAL-01, watch list). The probe path's 0.995 is a fixed constant for the scope-end gain arithmetic (F-010).
- **Offset.** CAL has its own offset, measured per board. ok.
- **Bandwidth.** CAL is DC only. ok.
- **Coverage.** The Front End (J1 to OUT) is not inside the calibration loop. This is an accepted compromise, and FE-05 carries it.
- **Default and timing.** K1 at rest selects the probe input from power-up (COIL floats, R31 pulls it low). Change-over takes 8 ms to CAL and 10 ms back; the line is open for that time, which is safe (NetK1_6).

### Loops across sheets

- **Hardware.** The only cross-sheet loop is U2B (Amp Bias) driving the Front End's R51/C18. LM7332 into 10 µF + 100 nF is stable (p.14, Fig. 6-1). ok.
- **Firmware: auto-zero** (OFFSET → bias DAC). Sign: a higher code gives a lower REF, so a lower OFFSET, −0.49 mV per code. One ADC LSB (0.81 mV at 3.3 V) is 1.65 DAC codes, 2.4 mV at OUT (0.24 % FS); average several readings. Settling after a write: REF 0.1–0.5 ms, OFFSET filter 67 µs + 10 µs, so wait about 1 ms. Never write the DAC's EEPROM in the loop (Amp Bias). Accuracy: F-001, F-008.
- **Firmware: laser temperature table** (LD_TEMP → bias DAC). Ratiometric to +2V50REF but read against +3V3 (F-008).
- **Firmware: calibration** (CAL DAC, relay, scope end). CAL settles in 10 µs; relay 8 / 10 ms.
- **Downlink.** FIBER_RX → UART4 with RXINV (DR-08) → DAC commands. With the fibre unplugged FIBER_RX sits high (dark), which the UART sees as a break; firmware must ignore it.

### States

| State | Amp Bias | Front End | Switch | Calibration | E-O / laser | Digital Receiver | Safe? |
|---|---|---|---|---|---|---|---|
| Power-up, tracked ±5 V ramp (18 ms), MCU already up from +3V3 | REF: fresh DAC +3.0 V; programmed: stored code | U6 disabled below ≈ 3.5 V, then OUT = REF | at rest (GPIO0 floating input at reset, R31) | fresh U10 +1.0 V; configured ≈ 0 V; isolated by K1 | fresh REF: laser off (U5 positive limit, reverse ≤ 0.83 V); programmed: idle | FIBER_RX valid once +5V0AMP ≥ 2.7 V | yes (EO-01 applies only at U5's negative limit, not reached here) |
| Power-down | – | rails fall at ≈ 1–2 V/ms, under 1 V/µs | stays at rest | – | − rail falls first (estimate): +5 V alone, laser off | – | yes, if the estimate holds; check on the first board (scope ±5V0AMP and LD_MON at switch-off) |
| MCU in reset, TCA powered | DACs keep their stored values | – | at rest | – | idle | – | yes |
| MCU on, TCA off (USB plugged, latch off) | I2C isolated by the TCA9406 (Ioff) | – | GPIO0 into 11 kΩ to COM, no rail path | – | – | FIBER_RX: MCU input; R33 to COM | yes: no back-feed (watch-list row 1) |
| TCA on, MCU unpowered | – | – | – | – | – | – | does not occur (+3V3 on whenever ±5 V is on); pins would take no current anyway (FT/TT, p.81) |
| Input overload | REF current ±8.6 mA | saturates ±3.85–4.05 V; U6 −input 10–13 mA beyond ±34 V | – | – | 44–47 mA or off | – | EO-01 (5 mW), FE-F07 |
| Calibrating | – | OUT drives an open stub | CAL selected after 8 ms | CAL on U5 × 0.990 | follows CAL (±1 V = full scale) | – | yes, if U10 was configured first |
| Output fibre unplugged | – | – | – | – | up to ≈ 5 mW from the ST port | – | accepted (out of scope) |
| Downlink fibre unplugged | – | – | – | – | – | FIBER_RX high (dark): UART break | firmware must ignore it |

### Board edge

| Net | Leaves through | This board gives / needs | Other side (source) | Result |
|---|---|---|---|---|
| +5V0AMP | J2/J5 1, 3, 5 | needs ≥ 5.00 V (R-04), 94 mA typ, up to 186 mA | power board U4: 4.96–5.12 V, 150 mA (Post-regulator.SchDoc; DESIGN.md §4.3; SBVS263B p.7) | F-002, F-003 |
| −5V0AMP | J2/J5 2, 4, 6 | needs ±11 mV stability (R-07), magnitude ≤ 5.25 V (laser peak), 117 mA typ, up to 155 mA | U4: −4.87 to −5.17 V, 150 mA | F-001, F-002, F-003 |
| +3V3 | J2/J5 10 | pass-through | power board U7 → ProbeControl VDD and VREF+ | ok |
| CMN.VBAT | J2/J5 12 | pass-through | named CMN.VBAT1 on ProbeControl and on the power board | name only, no effect |
| CMN.AN0–AN3, CMN.ADC1_SPR | J2/J5 9, 11, 13, 15, 14 | five monitors, 0.65–3.4 V | ProbeControl STM32G473: dedicated ADCs, range 0–+3V3 (VREF+ = +3V3); power board: a 953 Ω + U.FL tap on each | ADC full scale settled (0–3.3 V); F-008, F-009 |
| CMN.FIBER_RX | J3/J4 1 | 3.3 V CMOS, idles low | PC11 FT_f UART4_RX, VIH 2.31 V | logic level settled (3.3 V CMOS); RXINV in firmware |
| CMN.GPIO0 | J3/J4 2 | relay coil, active high, low at reset | PB9, named SPI1_CS2 on ProbeControl | F-005 |
| CMN.GPIO1 | J3/J4 4 | 1 kHz probe-comp source for J11 | ProbeControl PB3 (U1.41); **power board: R5 1 kΩ → Q2 → KILL_N, the optional power-off** | F-004 |
| CMN.I2C4_SCL/SDA | J3/J4 6, 8 | open-drain, pulled up to +5V0AMP here | ProbeControl TCA9406 (internal 10 kΩ to +5V0), MCU on its 3.3 V side | 5 V tolerance settled (not exposed); F-011 |
| CMN.AMP_EN, FIBER_TX, SPI1_*, USB_DP/DM | J3/J4 | pass-through | – | ok |
| Fibre out (D1) | ST, 1310 nm | idle threshold + 14 mA (bring-up trim), ±9.27 mA at full scale, more +IN → more light | ProbeAmp (not re-checked) | F-010, F-014 |
| Fibre in (D2) | 1 mm POF | 57 µA on / 33 µA off thresholds, ≤ 1 Mbit/s | scope-end transmitter 0.4–2 mW (Digital Receiver black box) | ok |
| J1 | probe input | pin 3 +IN, pin 2 COM, pin 1 −IN | – | ok; the requirements call pin 2 "REF" (F-013) |
| J11 | probe comp | 3.19 V square, 316–369 Ω | – | ok, except F-004 |

### Open questions from the requirements

| Question | Answer | Source |
|---|---|---|
| Full scale of the head MCU's ADC inputs | 0 V to VREF+, and VREF+ is tied to +3V3 (3.3 V) on ProbeControl. Each monitor has its own ADC (ADC1–5). | ProbeControl MCU.SchDoc (U1.20 on +3V3), .ioc; DS12712 |
| Logic level the MCU needs on FIBER_RX | 3.3 V CMOS on PC11 (FT_f): VIH ≥ 2.31 V, VIL ≤ 0.99 V. The receiver gives 2.64–3.23 V / 0.01 V. | DS12712 p.66, p.126 |
| Are the head MCU's I2C4 pins 5 V tolerant? | They are not exposed to 5 V: ProbeControl translates I2C4 with a TCA9406 (A side +3V3, B side +5V0). The pins (PC6, PB7) are FT_f in any case. | ProbeControl I2C Level Shifter.SchDoc; SCPS221G; DS12712 p.63, p.69 |

### Test access

| Requirement | How to measure it on the bench | Gap |
|---|---|---|
| R-13, FE-03, EO-01 | J1 driven, light at the receiver; taps J6–J8 (Front End), J9 (U5_OUT/20) | the U5 input end has no tap; the U5_OUT tap gives IN ×2 (enough for F-006) |
| R-06, CAL-01 | TP8 with K1 in CAL | ok |
| R-07 | OFFSET at TP9; REF at TP6; the receiver output | ok |
| R-10 | the power board's TP5/TP6 and a current meter in the cell lead | ok |
| Bus monitor lines | the power board's 953 Ω + U.FL taps | a 50 Ω instrument on a tap loads the line through 1 kΩ. On an I2C tap it pulls the line to ≈ 0.85 V and the bus stops. Use 1 MΩ inputs on bus taps |

### Watch list

| Row | Result here |
|---|---|
| Back-feeding on every net to the MCU | Settled. I2C: TCA9406 Ioff. ADC and FIBER_RX pins: FT/TT, no positive injection (DS12712 p.81), levels ≤ 3.4 V < 4.0 V. COIL and GPIO1: resistive to COM. Neither unpowered state occurs on this head except "MCU on, TCA off", which is safe. |
| +2V50REF low-ESR capacitance ≤ 10 µF | Met: only C2 (10 µF) is direct. |
| Bias DAC (U3) / calibration DAC (U10) EEPROM configuration | Firmware list, plus the CAL ordering rule above. |
| Relay path first-board measurement (SW-02) | Extend it to the line end (F-006): measure J1 → J9 with K1 at rest. |
| CAL measured in CAL position | Consistent with the 0.990 factor here. |
| Digital Receiver first-board check | Unchanged; RXINV is not yet in ProbeControl's .ioc. |

### For the firmware (from the black boxes and the board edge)

1. Configure U3 and U10 (VREF buffered, G = 0, PD = 00, stored code) once per board. Read U10 back before energising K1.
2. Keep REF within ±2.55 V in use. Never write the DAC EEPROM in the auto-zero loop.
3. Relay: wait 8 ms after COIL rises and 10 ms after it falls.
4. UART4: RXINV on. Treat a break (dark fibre) as no data.
5. Set UCPD1_DBDIS at boot, because LD_MON on PA9 would otherwise switch a 5.1 kΩ pull-down onto PB6 (F-009).
6. A General Call Reset reloads both DACs.
7. Use VREFINT to measure +3V3 if the monitors are used as absolute voltages (F-008).
8. Never drive CMN.GPIO1 high if the power board's power-off is fitted (F-004).

## Sheet findings

All 64 sheet findings are copied into `findings.md` as F-016 to F-079, with the sheet's ID in brackets.
- `compare_pack.py --findings` re-aligned the Digital Receiver rows. DR-03 to DR-08 have no "Proposed fix" cell in the source table. They were checked against `Digital Receiver/1-internal.md` lines 165–172 and the re-alignment is right.
- No ID is repeated.

| Sheet | Copied | Open before | Settled here | Merged | Left for Gate B |
|---|---|---|---|---|---|
| Amp Bias | 7 | AB-04, AB-05, AB-07 | AB-05 confirmed (fresh DAC turns the laser off; firmware stores only the zero code); AB-06's conditional 10 Ω not needed | AB-04 → F-001; AB-07 → F-055 (CN-04) | AB-05 |
| E-O Converter | 11 | EO-01, -02, -04, -07, -08, -11 | EO-01 confirmed (reached by overload, an unconfigured CAL DAC or a low stored REF code; not by rail order); EO-02 confirmed with the DC-room arithmetic; EO-11 withdrawn (within −5 mA, and the state does not occur) | EO-04 → F-001; EO-08 → F-012 | EO-01, EO-02, EO-07 |
| Front End | 18 | FE-F02, -04 to -08, -11 to -18 | FE-F02 confirmed (R38 to COM: −0.50 % real); FE-F04 and FE-F05 confirmed (plus F-006 and F-007); FE-F07 confirmed and narrowed (only with REF ≈ +3 V); FE-F08 withdrawn (0.28 V/ms ramp); FE-F18 range settled | FE-F06 → F-003; FE-F14 → F-013; FE-F16 → F-012; FE-F17 (LCSC part) → F-015; FE-F18 (drift) → F-001 | FE-F02, -04, -05, -07, -11, -12, -13, -15, -17 (manufacturer) |
| Connectors | 5 | CN-04, CN-05 | – | CN-05 → F-015; AB-07, CA-09 and DR-07's DIG rename → CN-04 | CN-04 |
| Digital Receiver | 8 | DR-04 (DR-03, DR-06, DR-08 confirmed) | DR-04 withdrawn (PC11 FT_f: no clamp current; the state does not occur); DR-08: RXINV not yet in ProbeControl's .ioc (firmware list) | – | none |
| Calibration | 10 | CA-08, CA-09, CA-10 | – | CA-08 → F-012; CA-09 → CN-04; CA-10 → F-015 | none |
| Switch | 5 | SW-01, SW-02 | SW-01 withdrawn (R38 holds IN; laser ≤ 10.2 mA from idle for ≤ 10 ms) | SW-02 → F-006 | none |

**Contradictions.**
- Connectors' black box estimated 4.3 mV of DC error on each ADC line, assuming a muxed 100 kS/s ADC with 1 µA leakage. The real MCU has a dedicated ADC per line and ±100–150 nA leakage, so the error is ≤ 1.3 mV, except LD_MON on PA9 (F-009). The black box is conservative; no change.
- Front End black box: "+2V50REF source must sink 0.35 mA". Not needed: the net always sources ≥ 3.42 mA.
- E-O black box: full scale ±1.08 V at IN. The chain delivers ±0.997 V (F-010).

## Findings from this stage

Sorted by severity. Full rows in `findings.md`.

| ID | Sev | Type | Sheets | Claim |
|---|---|---|---|---|
| F-001 | B | question | board | R-07 cannot be checked: the auto-zero is undefined, and open-loop drift is about 1.5 % FS typical (merges AB-04, EO-04, FE-F18 drift) |
| F-003 | B | risk | Front End, power board | With the real rails, R-04 is guaranteed only to +19.6 / −32.6 V (merges FE-F06) |
| F-004 | B | bug | power board | CMN.GPIO1 is both the TCA's 1 kHz probe-comp source and the power board's optional power-off input |
| F-006 | B | risk | Switch, E-O, Front End | The line-end pole (R16 × 1.3–4.7 pF) is in no sheet's bandwidth; TCA 327–438 MHz symmetric (merges SW-02) |
| F-002 | C | risk | power board | ±5V0AMP draw 94 / 117 mA typ against 150 mA; maxima over the rating; runtime 6.0–6.7 h |
| F-005 | C | question | ProbeControl | CMN.GPIO0 (the relay) is ProbeControl's "SPI1_CS2" |
| F-007 | C | risk | Amp Bias, Front End | REF is 1.5–4.8 Ω at DC against ≤ 0.5 Ω needed; CMR 50–60 dB from 10 kHz to 1 MHz |
| F-008 | C | risk | board | The MCU's ADC reference is +3V3, not +2V50REF |
| F-009 | C | risk | ProbeControl | LD_MON lands on PA9 (FT_d leakage ±4.5 µA; dead-battery pull-down on PB6) |
| F-010 | D | note | E-O, board | Light swing at full scale is ±9.27 mA, not ±10 mA; × 0.99503 belongs in the scope-end gain |
| F-011 | D | note | Calibration | Two I2C pull-up sets in parallel (≈ 4.9 kΩ) |
| F-012 | D | note | four sheets | +2V50REF carries 3.000 V (merges EO-08, CA-08, FE-F16) |
| F-013 | D | note | requirements, Front End | J1 pin 2 is called "REF" but is COM (merges FE-F14) |
| F-014 | D | question | board | The sign at the fibre is not stated; ProbeAmp not checked |
| F-015 | D | question | board | R-16 BOM: LCSC numbers missing (merges CA-10, CN-05, FE-F17 LCSC part) |

**Lessons proposed** (the user approves skill edits):
1. **Sheet stage** (`schematic-review-sheet`, black-box template). A bandwidth or settling figure at an interface must state the source and load impedance it assumes. A driving sheet states the largest load capacitance its figure allows; a receiving sheet states its input capacitance and the source impedance its figure assumes. F-006 fell between two sheets that each assumed the other's side ideal.
2. **This stage** (`schematic-review-compare/references/checks.md`, Board edge). On a shared bus, check every line against every board on the bus, including optional parts, not only the board the requirements name. Here the power board also uses CMN.GPIO1 (F-004).
3. **This stage** (same file, Board edge). For every net that lands on an MCU pin, read the pin's I/O type and special functions in the pin table: 5 V or 3.6 V tolerance, injection, leakage class, dead-battery, BOOT or analog-switch functions. Here PA9 is FT_d (F-009).
4. **Watch list** (TCA, board). When the TCA's rail draw changes, update the power board's load budget and the R-10 estimate (F-002).

## Gate B

### Decisions and fixes (user, 2026-12-12: "go ahead with your recommendations")

Every finding in `findings.md` now has a decision. The proposals below were taken as recommended.

| Commit | What | Findings | Re-check |
|---|---|---|---|
| d10cb00 | +2V50REF → +3V00REF: 11 power ports and 3 notes on Amp Bias, E-O Converter, Front End, Calibration | F-012 (EO-08, CA-08, FE-F16) | Netlists equal apart from the name; only FileHeader changed. Design check: the expected interface-gone / interface-added pair on each of the four sheets, nothing else. Per-net results for the net unchanged. **Verified.** |
| 88b5d1d | Front End: C85, C86 10 µF X7R 0603 (+5V0AMP / −5V0AMP to COM), C87 10 nF (+5V0AMP to −5V0AMP), placement note | F-044 (FE-F11) | Netlist gains exactly C85.1, C87.1 (+5V0AMP), C86.1, C87.2 (−5V0AMP), C85.2, C86.2 (COM). ±5V0AMP: draw unchanged; ≈ 60 µF per rail from the TCA, 17 mA inrush at 0.28 V/ms; the TPS7A39 gives no upper capacitance limit. Black-box rail rows updated. **Verified.** |
| dc5d239 | Requirements amended (R-04, R-07 zero and split, R-10, FE-05, Amp Bias job, Interfaces, States, open questions, accepted compromises); 6 watch-list rows; black-box rows for the two fixes above | F-001, F-003, F-010, F-011, F-013, F-014, AB-05, EO-07, FE-F02, FE-F07, FE-F13 and the accepted items | text only |
| Probe_Power_Board, not committed | Latch and Lockout: R5 → Omit (RES,Omit,0402), text-only row swap, netlist unchanged, only FileHeader changed (previous file kept in the session scratch). DESIGN.md: power-off not fitted (§1.2, §1.5, §5.3, connector tables); §1.4 load budget, §4.2 headroom, §4.3 dissipation, §4.8 runtime for the 300 MHz TCA | F-004, F-002 | that repo holds other uncommitted work, so the commit is left to the user |

The design check after the fixes: `compare/design-check.md` (8 issues, all the F-012 rename; 53 parts changed since prep, now including C85–C87). The net pack was rebuilt; only the Front End's rail capacitance cells changed.

**Still to do before the review closes** (Status `confirmed`, decided but not yet done):
- BOM pass: done ([bom-pass.md](bom-pass.md); library 104e21a, cc1c97b, 11e28b9; C1 3933470). Both blockers are fixed: F-080 (U2, U7, U9 → OPA2994IDR SOIC-8, 8bd2100) and F-081 (R12, R47, R48 → 0805 parts from DigiKey, 6f466cf). At Update PCB, U2, U7 and U9 grow from VSSOP-8 to SOIC-8 and R12, R47 and R48 from 0603 to 0805. FE-F12 is closed (leads stay fitted).
- Notes rewrite: FE-F15, with F-010's and F-013's text and the FE-F02 procedure.
- FE-F04: the fully-differential-amp design study, then FE-F05 (lead capacitor), unless the study replaces U6.
- CN-04: the user, in Altium, with a compile.
- F-005: ProbeControl's owner renames the relay line.
- F-004 and F-002: commit in Probe_Power_Board.
- First-board items on the watch list (F-002, F-006, EO-01/02, SW-01, power-down order).

### Proposed fixes (2026-12-12; decided as above)

Asked for by the user after the findings were presented. Nothing is changed yet. Each row says what the change removes and what it adds. Library rows named as existing were checked in ComponentLibrary (experimental/300mhz-probe).

Two results found while writing these up:
- **F-014: the sign is right.** ProbeAmp's Gain Scaling note (team repo, 3022d2a) says the receiver keeps "the probe output the same polarity as the probe input". Given the TCA gives more light for more volts at +IN, the sign is consistent. Only the requirements text is missing.
- **CN-04: not safe to edit from outside Altium.** The project's net scope is automatic (`TCA.PrjPcb`: HierarchyMode=0), and the I2C labels differ between sheets (SDA on Amp Bias and Calibration, I2C4_SDA on Connectors). It is not certain from outside Altium what joins them. So that clean-up should be done in Altium, with a compile and a net check.

**A. Schematic changes on the TCA (one commit each, after a yes)**

| Finding | Change | Sheets | Removes | Adds | Recommendation |
|---|---|---|---|---|---|
| F-012 (EO-08, CA-08, FE-F16) | Rename power port +2V50REF → +3V00REF | Amp Bias, E-O, Front End, Calibration | a net name that says 2.50 V for a 3.000 V reference | a split net if one port is missed: checked by a netlist compare (only the name may change); black-box rows get "renamed at Gate B"; the PCB net renames at Update PCB | do it |
| FE-F11 | Two 10 µF X7R 0603 (GRM188Z71A106KA73D, existing row), +5V0AMP–COM and −5V0AMP–COM near U6/U11/U12, plus 10 nF (GCM155R71E103KA37D, existing row) from +5V0AMP to −5V0AMP at U6 | Front End | dependence on where other sheets' bulk lands in layout; the OPA817/OPA695 datasheet layouts | 3 parts; +10 µF per rail of inrush (≈ 3 mA at 0.28 V/ms) | do it |
| F-001 (REF part) | Bias network resistors (R1, R2, R3, R5, R7) → ≤ 10 ppm/°C thin film, or a matched array with ≤ 5 ppm/°C tracking; parts chosen in the BOM pass (F-015) | Amp Bias | REF drift at its zero: worst 25 mV (assumed ±25 ppm/°C) → about 9 mV (10 ppm) or 2–3 mV (array) | part-number changes; a matched array may need a new footprint | do it if R-07 stays ±1 % FS worst case after the auto-zero decision |
| FE-F05 | 4.7 pF C0G 0402 across R50 (GRM1555C1H4R7BA01D, existing row) | Front End | the −IN pole: −IN path 380–446 → 635–700 MHz | ≈ 1.6 pF on U11's output through the capacitor (check U11's step at J7 on the first board; 3.9 pF is the fallback) | do it, unless the FE-F04 study replaces U6 |
| CN-04 (AB-07, CA-09, DR-07) | Delete the unused I2C harness ports and their top-sheet entries, or wire them with harness connectors; rename port DIG → FIBER_RX on Connectors and Digital Receiver and on the top-sheet entries | Connectors, Amp Bias, Calibration, Digital Receiver, Top | ports that carry nothing; a net with two names | the risk of cutting I2C if the harness is what joins the labels | the user, in Altium, with a compile and a check that U3/U10 pins 4/5 stay on I2C4_SDA/SCL |
| FE-F15, F-013, EO-01 / F-010 notes | Rewrite the Front End notes (J1 pin 2 = "COM (probe reference)", today's values, the trim and gain-calibration procedures); E-O's full-scale note → ±1.0 V at IN = ±9.3 mA | Front End, E-O | out-of-date notes | none (text only) | do it last, after the other decisions |

**B. Changes on the other boards (not this review's commits)**

| Finding | Change | Board | Removes | Adds | Recommendation |
|---|---|---|---|---|---|
| F-004 | Power-off FET (Q2) and its gate resistor (R5) → Omit; note "CMN.GPIO1 is the TCA's 1 kHz probe-comp output, do not fit"; DESIGN.md §1.2/§5.3 updated | power board (Probe_Power_Board, Latch and Lockout) | the head switching off when the probe-comp signal runs | no firmware power-off; the button still switches the head on and off | do it |
| F-002 | Update DESIGN.md §1.4 and §4.8 to the TCA's 94 / 117 mA typ; keep the TPS7A3901 for the first build; measure both rail currents at bring-up; keep LT3045 + LT3094 as the prepared fallback | power board | a stale budget | an accepted risk: a worst-case part mix puts −5V0AMP at about 103 % of the rating (155 / 150 mA), where dropout and accuracy are not specified | do it |
| F-003 (alternative) | R14 32.4 k → 33.2 k 0.1 % 0603 (RNCF0603BTE33K2, existing row): +5V0AMP 5.05–5.22 V, +20.5 V guaranteed at J1 | power board | the +20 V shortfall | uses most of the LDO's headroom (0.45 V against 0.50 V needed at 150 mA); does nothing for −38 V | not recommended; relax R-04 instead (C) |
| F-005 | Rename net SPI1_CS2 → RELAY_CAL (MCU and Connectors sheets, port SPI_CS2) and the PB9 label in the .ioc; PB9 a push-pull output, low by default | ProbeControl | firmware driving the relay line as a chip select (idle high = relay in CAL) | a rename on another team's board | ask ProbeControl's owner |
| F-009 | Optional: move Analog1 from PA9 to an FT_a/TT_a ADC pin | ProbeControl | ±4.5 µA leakage on LD_MON | a reroute on a routed board | not needed (the firmware rule in D covers the pull-down) |

**C. Requirement changes (text in `requirements.md`, the user's words)**

| Finding | Change |
|---|---|
| F-001 (AB-04, EO-04, FE-F18) | Define the zero in two parts. **Auto-zero** (automatic): K1 → CAL at the per-board zero code (CAL known from TP8); the scope end reads the link's zero and sends a corrected bias DAC code down the fibre; K1 back. It runs at power-up and whenever LD_TEMP moves by more than 2 K, takes about 20 ms plus the link's turnaround, and covers U5, the laser, its bias, −5V0AMP and ProbeAmp. **User zero** (BTN_CAL, probe tips shorted): also removes U6's offset and REF's error. Add an R-07 split: Front End + REF drift between user zeros ≤ 0.6 % FS; link after auto-zero ≤ 0.3 %; DAC step ±0.07 %. Removes the open-loop terms (≈ 1.5 % FS typical). Adds firmware, a ≈ 20 ms gap in the output at each auto-zero, and a dependence on the downlink and the CAL table. |
| F-003 (FE-F06) | R-04 → "+19.5 / −32 V guaranteed (+27 / −39 V typical) at the power board's rails". |
| F-002 | R-10: name the cell, ≥ 3350 mAh (NCR18650GA class): 6.7 h. Update the estimate to 94 / 117 mA. |
| F-010 | Fibre out: "swing ±9.3 mA (±8.7 to ±10.0 mA) at J1 full scale around threshold + 14 mA"; the scope-end gain constant includes × 0.99503 (R16 into R38). |
| F-011 | Interfaces, I2C4: "10 kΩ on the TCA (R26/R28) in parallel with the TCA9406's internal 10 kΩ on ProbeControl, ≈ 4.9 kΩ to +5V0AMP". |
| F-013 | Interfaces: J1 pin 2 = "COM (probe reference)". Amp Bias job: "REF = 3.0 V × (1 − 2·D/4096), −3.0 to +3.0 V". |
| F-014 | Fibre out: "more volts at J1 +IN give more light; ProbeAmp gives more output for more light (Gain Scaling note)". |
| EO-07 | R-01, R-13, FE-03, EO-01 are small-signal −3 dB figures. Accepted compromise: at full scale the TCA is about 323–367 MHz (slew-limited steps, ≈ 0.8 ns). |
| FE-F02 | FE-05 → "±0.5 % after the per-board front-end gain calibration (procedure in the Front End notes), 0–50 °C". The head stores G_FE × 0.99503; the scope end applies it. |
| FE-F07, FE-F13 | Accepted compromises: U6's inverting input carries up to 12.8 mA during an overload beyond ±34 V while REF > 1.2 V (only with an unconfigured bias DAC); the gain above 200 kHz moves ≤ 0.6 % against DC over 0–50 °C after a 25 °C trim. |
| AB-05, EO-01 (firmware states) | States: "firmware stores only the calibrated zero code in the bias DAC's EEPROM; it configures the calibration DAC and reads it back before K1 is first energised". |

**D. Firmware list** (no hardware; goes with the requirements): the eight items under "For the firmware" above, plus the auto-zero of F-001 and the gain constant of F-010 and FE-F02.

**E. First-board checks** (add to the watch list)

| Finding | Check |
|---|---|
| F-006 (SW-02) | Small-signal sweep J1 → J9 (U5_OUT/20) to 1.5 GHz with K1 at rest and in CAL position. If the line-end pole is below about 1 GHz, fit an RF-specified relay (new part and footprint). Layout now: K1 pin 6 → U5 pin 3 short; R38 at U5 pin 3; no plane under those pads (PCB hand-off). |
| EO-01, EO-02 | First laser: threshold and slope at 0 / 25 / 50 °C. Peak-light ramp test as in the E-O note (stop at 4.5 mW). If slope × 31 mA > 5 mW, or the idle needs more than ±0.60 V at IN: P1 (active bias sink) or re-fit R10/R53 per laser. |
| SW-01 | Toggle COIL about 10 times and watch LD_MON or the receiver output: no excursion past full scale. |
| States | Scope ±5V0AMP and LD_MON at switch-off: −5V0AMP should fall first. |
| F-002 | Measure both rail currents at idle and while calibrating. |

**F. BOM pass** (one task, the library on its experimental branch): F-015 (CA-10, CN-05, FE-F17's LCSC part), the low-TCR parts for F-001, FE-F12 (J1 header ≥ 100 mating cycles if probe leads are plugged in use; no change if they stay fitted), FE-F17 (the trimmer's maker: Sprague-Goodman in the datasheet, "EW Electronics" in the library).

**G. Proposed as accepted or not a problem** (no change)

| Finding | Reason |
|---|---|
| F-007 | R-15's points (DC, 100 MHz, 300 MHz) are met; the 50–60 dB is in a band R-15 does not name. |
| F-008 | Firmware corrects +3V3 with VREFINT and stores per-board readings; head-side readings are not in the zero loop if C/F-001 is chosen. |
| EO-11 | ≤ 0.13 mA against −5 mA per pin, and the state does not occur. |
| FE-F08 | The rails ramp at 0.28 V/ms; the boards are stacked, not hot-plugged. |
| DR-04 | PC11 takes no positive injection; the state does not occur. |
| SW-01 | R38 holds U5's input; the laser stays within ±10.2 mA of its idle for ≤ 10 ms. The bench check in E stays. |

**H. Deferred:** FE-F04 (common-mode rejection at 100 / 300 MHz). As the Front End window decided, a separate design study of a fully differential amplifier in U6's place, before Update PCB. It would supersede FE-F05's capacitor.

## PCB hand-off

(at close)

## Lessons

(at close)

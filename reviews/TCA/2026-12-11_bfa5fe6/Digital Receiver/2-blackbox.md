# Digital Receiver - black box (TCA, review 2026-12-11_bfa5fe6, sheet as of f9c7154: circuit from f001cd8, plus a note in f9c7154)

**Updated at Gate B (F-080, 8bd2100):** The receiver TIA (U7) is now the OPA2994IDR (SOIC-8), TI's replacement for the out-of-stock LM7332, with the same pin-out. The LM7332 figures used below (SNOSAV4C) are equal to the OPA2994's (SBOSAF2D) or more conservative: offset 2.3 mV max (4 mV used), bias current 1.5 µA max (2 µA used), 1.35 / 1.93 mA per amplifier, 24 MHz, gain ≥ 75 dB, unlimited capacitive load, continuous output short. Nothing in this black box changes.

Written from this sheet's parts and datasheets (IF-D91B, LM7332 rev C, LMV7239 rev O) and from the user's description of the downlink transmitter (2026-12-12), without reading the other sheets. Numbers are worked in `1-internal.md`, section "The sheet after the fix". Assumed throughout: +5V0AMP 4.75–5.25 V (the requirements give no tolerance), 0–50 °C (R-11).

**Pins moved by the fix (f001cd8).** `new_blackbox.py` copied `pins_here` from the input pack, which shows the sheet before the fix. The +5V0AMP row no longer lists R22.2: the series resistor (R22) now sits between the TIA output and the comparator input. COM still lists R21.1, but the former bias resistor (R21) is now Omit. FIBER_RX and −5V0AMP are unchanged.

## What the sheet does, seen from outside
- **Fibre in → FIBER_RX, inverting.** FIBER_RX is low while light reaches the photodiode (D2) and high while it is dark.
  - **Thresholds, worst case:** the output switches low above 57 µA of photocurrent and back high below 33 µA, with about 20 mV of hysteresis at the TIA output. Both thresholds are ratiometric to +5V0AMP.
  - **Light range handled:** the scope end's light-on level, 160 µA–1.2 mA (0.4–2 mW at 0.4–0.6 µA/µW), gives a 2.8× margin at the weakest light. The TIA does not saturate at the strongest.
- **Polarity at the MCU.** The scope end's UART idles with light on, so FIBER_RX idles low and carries the inverse of the transmitted UART. The head MCU must set RXINV on that UART (user, 2026-12-12; DR-08).
- **Timing.** Delay from light to FIBER_RX is 80–106 ns on the light-on edge and 110–200 ns on the light-off edge. FIBER_RX low pulses come out 18–107 ns longer than the light pulses, at most 11 % of a 1 µs bit at 1 Mbit/s.
- **Draw per rail.**

| Rail | Idle (light on) | Max | Note |
|---|---|---|---|
| +5V0AMP | 3.2 mA | 6.9 mA | max is light off, FIBER_RX high |
| −5V0AMP | 3.0 mA | 5.7 mA | |
| COM | 0.2 mA return | 2.3 mA return | |

## Fibre in (photodiode D2), an interface but not a net
| Item | This sheet needs or gives | Source |
|---|---|---|
| Wavelength | 450–1050 nm (R ≥ 10 % of peak); the 650 nm downlink is inside | IF-D91B p.1 |
| Fibre and termination | 1000 µm core plastic fibre, 2.2 mm jacket, connector-less, cut square, nut ≤ 0.4 N·m; glass 200/230 or 400/430 only through adapter 51 0537 / 0538 | p.1, p.2 |
| Light on | ≥ 57 µA photocurrent for a guaranteed low: ≥ 95 µW at 0.6 µA/µW, ≥ 143 µW at 0.4. Linear up to 1.31 mA (TIA at its swing limit with +5V0AMP 4.75 V); above that the TIA saturates, with recovery not specified. Survives far more: D2 is rated 100 mW dissipation, and 1.2 mA × 5 V = 6 mW | calc; p.1 |
| Light off | ≤ 33 µA photocurrent for a guaranteed high (≤ 55 µW at 0.6 µA/µW); D2's dark current is ≤ 60 nA at 25 °C | calc; p.1 |
| Rate | NRZ at up to 1 Mbit/s, any pattern and any idle length (DC-coupled) | calc |
| Fitting | hand-fitted after JLC assembly (user, 2026-12-12; DR-06) | |

## Nets

### FIBER_RX (port DIG, output)
| Item | Value | Source |
|---|---|---|
| Levels | VOL ≤ 0.01 V with no pull-up at the MCU. VOH 2.64–3.23 V: (V+ − 0…0.25 V) × R33/(R32 + R33), with R32 1 kΩ ±5 % and R33 1.5 kΩ ±1 %, V+ 4.75–5.25 V. With a pull-up Rpu to VDD at the MCU, VOL = VDD × 600 Ω / (Rpu + 600 Ω), e.g. 49 mV for 40 kΩ to 3.3 V | LMV7239 p.6; calc |
| Source | push-pull comparator (U8) behind the divider: Thevenin 584–615 Ω. Short to COM: ≤ 5.5 mA (R32 limits). Needs ≥ 20 kΩ ∥ ≤ 50 pF for VOH ≥ 2.56 V and τ ≤ 31 ns | calc |
| Capacitance hung on the net | none fitted (speed-up capacitor C9 is Omit) | |
| Transfer | FIBER_RX = NOT light. Low at ≥ 57 µA, high at ≤ 33 µA, worst case | calc |
| Polarity and idle | UART idle (scope end idle, light on): **low**. Scope end in reset or unpowered (light off): **high** | user's transmitter description; calc |
| At power-up | undefined until +5V0AMP ≥ 2.7 V (U8 minimum supply), then set by the light. Rails may come up in any order. | LMV7239 p.4 |
| TCA unpowered, MCU powered | FIBER_RX sees R33 (1.5 kΩ) to COM, and R32 (1 kΩ) into U8's output clamp to +5V0AMP. An MCU pull-up only gives a tiny current. An MCU pin driven to 3.3 V sources 2.2 mA + 2.8 mA, of which 2.8 mA back-feeds +5V0AMP | calc |
| MCU unpowered, TCA powered | while FIBER_RX is high (light off), 3.5–4.7 mA flows through R32 into the MCU pin's clamp diode. Under the chosen polarity this happens while the scope end is in reset or unpowered, or during data; not in idle. DR-04 is open for the comparison stage | calc |
| Survives | an external −0.5…+5.5 V on FIBER_RX (≤ 6 mA through R32 into U8's output). Assumed: the current rating of U8's output clamp is not given | assumed |

### +5V0AMP (power in)
| Item | Value | Source |
|---|---|---|
| Works | 4.43–5.5 V for the full light range. Down to 2.7 V it still works, but the strongest light clips the TIA. The comparator's (U8) operating range is 2.7–5.5 V | LMV7239 p.4; LM7332 p.6 swing; calc |
| Survives | 6.0 V (U8 absolute maximum); not rated for reverse (−0.3 V assumed) | LMV7239 p.4 |
| Draw | idle 3.2 mA: U7 2.7 mA + U8 0.065 mA + threshold divider 0.14 mA + TIA output current = photocurrent (about 0.32 mA). Max 6.9 mA: U7 4.46 + U8 0.11 + divider 0.15 + R32/R33 2.14 mA + R14 0.02 | LM7332 p.6; LMV7239 p.6; calc |
| Capacitance hung on the net | 20.2 µF nominal: 2 × 10 µF X5R 50 V 1206 (C24, C28), 2 × 100 nF X7R (C23, C27) | parts.csv |
| Ripple tolerated | ≥ 0.5 V: the threshold is 3.17 % of +5V0AMP, so it moves 16 mV against 340 mV of margin at the weakest light; LM7332 PSRR ≥ 78 dB | calc; LM7332 p.6 |
| Puts on the rail | load steps at every light transition, at up to 1 Mbit/s, with edges of 1–100 ns: 2.0 mA from R32/R33 as FIBER_RX switches, plus the photocurrent (0.16–1.2 mA) sourced through U7's output | calc |
| Unpowered | at 0 V with −5V0AMP up, U7's output stays near 0 V. Current enters +5V0AMP only if FIBER_RX is driven from outside (≤ 2.8 mA) | calc |

### −5V0AMP (power in)
| Item | Value | Source |
|---|---|---|
| Works | −27…0 V. U7's total supply must stay ≤ 32 V with +5V0AMP. At 0 V the receiver still works: D2 at zero bias, U7 on a single supply, TIA stable with CT about 17 pF and Cf 10 pF | LM7332 p.5; calc |
| Survives | −27.7 V (U7's 33 V total with +5.25 V; D2 V(BR) ≥ 40 V). Must not rise above COM by more than about 0.3 V (assumed), or D2 conducts forward | LM7332 p.4; IF-D91B p.1 |
| Draw | 3.0 mA idle, 5.7 mA max (U7 2.7 / 4.46 mA + photocurrent) | LM7332 p.6 |
| Capacitance hung on the net | 10.1 µF nominal: 10 µF X5R 50 V 1206 (C26), 100 nF X7R (C25) | parts.csv |
| Ripple tolerated | ≥ 0.5 V (it only sets D2's bias; U7 PSRR ≥ 78 dB) | LM7332 p.6 |
| Puts on the rail | photocurrent steps of 0.16–1.2 mA at every light transition | calc |

### COM (ground and reference)
| Item | Value | Source |
|---|---|---|
| Role | reference of the TIA (U7.3), of the light threshold (R23.1) and of FIBER_RX (R33.1) | |
| Return current | 0.2 mA idle, 2.3 mA max (U8, threshold divider, and R33 while FIBER_RX is high). U7's and D2's currents flow from rail to rail, not through COM | calc |
| Capacitance | every decoupling capacitor returns here: 30.3 µF nominal | |
| Tolerates | ≤ 20 mV between U7.3 and R23.1 (same local ground). Any offset between this COM and the MCU's ground adds to the FIBER_RX levels | calc |

## Assumptions about the neighbours
- **Head MCU (FIBER_RX):**
  - its RX pin is a high-impedance input, with a pull-up of 20 kΩ or more if any;
  - the fibre UART is set to RXINV, since FIBER_RX idles low (user 2026-12-12);
  - VIH ≤ 2.5 V and it tolerates 3.23 V (the logic level is an open question in the requirements);
  - it shares COM, and its load is ≤ 50 pF;
  - its injection-current limit decides DR-04.
- **Scope-end transmitter (fibre in):**
  - 640–660 nm, NRZ UART at up to 1 Mbit/s;
  - light on gives ≥ 57 µA of photocurrent (≥ 143 µW at 0.4 µA/µW), so the stated 0.4–2 mW leaves a 2.8× margin;
  - light off gives ≤ 33 µA (the LED dark, as stated);
  - light off while the scope end is in reset or unpowered.
- **Rails:**
  - +5V0AMP is 4.75–5.25 V; −5V0AMP is near −5 V;
  - an unpowered rail sits near 0 V rather than floating;
  - no sequencing is needed.

## Against the requirements
| Requirement | What this sheet achieves | Margin |
|---|---|---|
| Interfaces, Fibre in: up to 1 Mbit/s | DC-coupled: any pattern, any idle length, 4.8 MHz TIA bandwidth; pulse stretch ≤ 107 ns (11 % of a bit) | 2.8× on light level at the weakest specified light, 108 mV in the dark |
| Interfaces, Bus digital: FIBER_RX to the MCU | inverted UART, idling low; VOH 2.64–3.23 V, VOL ≈ 0 V | logic level: open question; RXINV: user decision (DR-08) |
| States: rails in any order | no part is overstressed in any order; FIBER_RX is undefined until +5V0AMP ≥ 2.7 V | — |
| R-10 runtime | 3.2 mA idle on +5V0AMP and 3.0 mA on −5V0AMP (was 5.5–9.6 mA on +5V0AMP before the fix) | small share of the TCA's estimated 112 mA |
| R-11 0–50 °C | thresholds use U8's offset over temperature and U7's bias current over −40…125 °C | included in the worst cases |
| R-16 JLC-buildable | the photodiode (D2) is the exception: hand-fitted (user, 2026-12-12) | accepted |

## Unknowns
- U7's input capacitance: not in the LM7332 datasheet. The TIA stays stable for any CT up to 23 pF (Cf 10 pF), and D2 is at most 11 pF.
- +5V0AMP tolerance: assumed 4.75–5.25 V. Below 4.43 V the strongest light (1.2 mA) clips the TIA. Clipping is not damage, but the LM7332's recovery time is not specified.
- U8's output-clamp current rating: not given. The FIBER_RX survival range is assumed.
- The MCU side of DR-04 (injection limit, pull-up, VIH): for the comparison stage.
- Fibre length and baud rate: left open by the user ("a few metres", "≤ 1 Mbit/s").

# Digital Receiver - internal review (TCA, review 2026-12-11_bfa5fe6)

Reviewed: 2026-12-12 | Sheet as of commit bfa5fe6 (unchanged at f491712, the HEAD when the review started); after fixes: f001cd8 (DR-01, DR-02, DR-05) and f9c7154 (DR-07 note)
Inputs used: input pack (sheet pictures, parts, pins, nets, ports), datasheets IF-D91B (D2), LM7332 rev C Aug 2026 (U7), LMV7235/LMV7239 rev O (U8); requirements sections Board, Interfaces, States, Digital Receiver, Accepted compromises, plus the one Open-questions row that names FIBER_RX; watch-list rows (1); the SchDoc's text records (no notes beyond the title); the user's description of the downlink transmitter (2026-12-12, answer to DR-03, quoted under DR-03 below); the team library's Components.csv, to see which values exist.
Not used: other sheets, findings.md, black boxes of other sheets, Gate A notes, mechanical-checks. This window ran from the Probe_Power_Board folder, so that project's memory index was loaded; it holds notes on other TCA sheets (front end, laser, bias DAC, the Amp Bias review) and none about this sheet's circuit. None of it was used.

## Job
Receive the serial control data that the scope end sends down the plastic fibre and hand it to the head MCU as a logic signal on FIBER_RX. The data rate is up to 1 Mbit/s (Interfaces, "Fibre in"). The sheet has to work for whatever pattern the data contains, including idle stretches, and give a defined level at power-up.

Requirements that apply: Interfaces "Fibre in (D2)" (up to 1 Mbit/s) and "Bus digital" (FIBER_RX); States (rails in any order); R-10 (battery runtime, through the current drawn); R-11 (0–50 °C); R-16 (JLC-buildable); open question "logic level the MCU needs on FIBER_RX" (comparison stage). R-12/R-14 (link noise) only through what this sheet's switching puts on the shared rails; that is described in the black box.

My reading of the job agrees with the requirement's one line. The requirement does not give the optical input (wavelength, received power, line code, idle state). The sheet cannot be checked fully without these; see DR-03. The user has since answered (2026-12-12). The scope end sends UART, NRZ, 8N1, at up to 1 Mbit/s, with idle = light on, from a 650 nm LED over 1 mm PMMA fibre. Light on is 0.4–2 mW at D2; light off is dark; the scope end in reset or unpowered gives light off.

## Signal path
1. **Photodiode (D2, IF-D91B)**: plastic-fibre PIN photodiode, cathode on the summing node of the TIA, anode on −5V0AMP, so 5 V reverse bias. Light gives a photocurrent Iph flowing into the cathode. This is the datasheet's non-inverting connection (IF-D91B p.4).
2. **Transimpedance amplifier (U7 channel A, LM7332)**: IN+ on COM, feedback resistor (R20) 1 kΩ with feedback capacitor (C21) 100 nF across it. Output = +Iph × 1 kΩ, low-passed at 1.6 kHz.
3. **AC coupling (C22) and bias (R21 to COM, R22 to +5V0AMP)**: 100 nF into 1 kΩ ∥ 1 kΩ = 500 Ω, biased at 2.50 V, high-pass at 3.2 kHz.
4. **Comparator (U8, LMV7239, push-pull, +5V0AMP/COM)**: IN− gets the coupled signal; IN+ gets 2.50 V from the threshold divider (R11/R23, 10 kΩ/10 kΩ). Hysteresis resistor (R14, output to IN+) is fitted as Omit. Light → IN− rises → output low.
5. **Output divider (R32 1 kΩ, R33 1.5 kΩ to COM)** to the port DIG / net FIBER_RX: VOH × 0.6, about 2.9 V. Speed-up capacitor (C9) across R32 is Omit.
6. **Unused amplifier (U7 channel B)**: follower with IN+ on COM.
7. **Decoupling**: U7 V+ 100 nF (C23) + 10 µF (C24), V− 100 nF (C25) + 10 µF (C26); U8 V+ 100 nF (C27) + 10 µF (C28).

## Pin table
| Part | Pin | Name | Net | Datasheet requires | OK | Ref |
|---|---|---|---|---|---|---|
| photodiode (D2) | 1 | A | −5V0AMP | anode to a negative supply for a non-inverted TIA output (IF-D91B p.4); reverse bias 5 V < V(BR)R 40 V min (p.1) | ✓ | |
| photodiode (D2) | 2 | K | TIA summing node (U7.2) | cathode to the op-amp's inverting input (p.4); pin 2 = cathode (p.2) | ✓ | |
| TIA (U7A) | 1 | OUT A | TIA out: R20, C21, C22 | drives feedback and C22 into 500 Ω; unlimited capacitive load (LM7332 p.14); ±50 mA min short-circuit at VS 5 V (p.6) | ✓ | |
| TIA (U7A) | 2 | IN− A | summing node | within (V−)−0.1 to (V+)+0.1 (p.6); at 0 V | ✓ | |
| TIA (U7A) | 3 | IN+ A | COM | 0 V: inside the main-pair range V− < VCM < V+ − 2 V (p.6) | ✓ | |
| dual op-amp (U7) | 4 | V− | −5V0AMP | VS = V+ − V− = 10 V within 2.7–32 V (p.5), abs max 33 V (p.4); ~0.01 µF close plus >4.7 µF (p.20): C25 100 nF + C26 10 µF | ✓ | |
| unused amp (U7B) | 5 | IN+ B | COM | unused channel as a grounded follower | ✓ | |
| unused amp (U7B) | 6 | IN− B | OUT B | follower feedback | ✓ | |
| unused amp (U7B) | 7 | OUT B | IN− B | output at 0 V, no load | ✓ | |
| dual op-amp (U7) | 8 | V+ | +5V0AMP | as pin 4: C23 100 nF + C24 10 µF | ✓ | |
| comparator (U8) | 1 | VOUT | R32 (and R14, C9, both Omit) | push-pull; VOH ≥ V+ − 0.25 V at 4 mA (LMV7239 p.6); load R32 + R33 = 2.5 kΩ, 2 mA | ✓ | |
| comparator (U8) | 2 | V− | COM | ground of the single supply | ✓ | |
| comparator (U8) | 3 | IN+ | threshold divider R11/R23, 2.50 V, 5 kΩ | within V− to V+ over temperature (p.6) | ✓ | |
| comparator (U8) | 4 | IN− | AC-coupled TIA output, 2.50 V rest | range ✓; the rest point equals the threshold | ✗ | DR-02 |
| comparator (U8) | 5 | V+ | +5V0AMP | 2.7–5.5 V (p.4), abs max 6 V; C27 100 nF + C28 10 µF | ✓ | |

Symbols against the parts: LM7332MMX/NOPB is the 8-pin VSSOP; its pinout (OUT A 1, IN− A 2, IN+ A 3, V− 4, IN+ B 5, IN− B 6, OUT B 7, V+ 8, LM7332 p.3) matches `pins.csv`. LMV7239M7X is the 5-pin SC70; its pinout (VOUT 1, V− 2, IN+ 3, IN− 4, V+ 5, LMV7239 p.3) matches. IF-D91B pin 1 anode, pin 2 cathode (p.2) matches.

## Values worked out again
Supply +5V0AMP taken as 4.75–5.25 V (assumed: the requirements give no tolerance). Temperature 0–50 °C (R-11).

| Quantity | Formula and numbers | Result | Worst case (tolerance, 0–50 °C) | Requirement | OK |
|---|---|---|---|---|---|
| TIA gain | Vout = +Iph × R20 | 1 kΩ (1 mV per µA) | ±0.1 % | — | ✓ |
| TIA −3 dB | 1 / (2π × 1 kΩ × 100 nF) | 1.59 kHz | 1.27–2.12 kHz (C21 ±10 %, X7R ±15 %) | ≥ about 0.7 MHz for 1 Mbit/s NRZ (0.7 × bit rate) | ✗ DR-01 |
| AC-coupling high-pass | 1 / (2π × (1 k ∥ 1 k) × 100 nF) | 3.18 kHz | ±25 % | — | |
| Path transimpedance, D2 to U8 IN− | R20 / (1 + sτ1) × sτ2 / (1 + sτ2), τ1 = 100 µs, τ2 = 50 µs | 333 Ω peak at 2.25 kHz; 150 Ω at 10 kHz; **3.2 Ω at 500 kHz** (the fundamental of 1 Mbit/s 1010) | | | ✗ DR-01 |
| One 1 µs bit at U8 IN− | ΔV = Iph × 1 µs / C21 | Iph × 10 Ω: 1 mV at 100 µA | | must exceed the static offset below | ✗ DR-01 |
| Long light step at U8 IN− | step response of the band-pass: R20 × τ2/(τ1 − τ2) × (e^(−t/τ1) − e^(−t/τ2)) | peak 0.25 × Iph × 1 kΩ at 69 µs, then back to the rest point | | | ✗ DR-02 |
| Rest point of IN− | 5 V × R21 / (R21 + R22) | 2.500 V | ±2.5 mV (ratio ±0.1 %) | — | |
| Threshold at IN+ | 5 V × R23 / (R11 + R23) | 2.500 V | ±2.5 mV | — | |
| Static offset, IN− rest against threshold | U8 VOS ±8 mV over temperature (LMV7239 p.6) + two dividers ±2.5 mV each + IB 600 nA × 5 kΩ on IN+ (p.6) | | **±16 mV** | the signal must beat this | DR-02 |
| Photocurrent for a 1 µs bit to beat 16 mV | 16 mV / 10 Ω | 1.6 mA, i.e. 4 mW at 650 nm | | far above any POF link (IF-D91B app note: 12–48 µA, p.3) | ✗ DR-01 |
| FIBER_RX high | VOH × R33 / (R32 + R33); VOH = V+ − (0…0.25 V) at ≤ 4 mA (p.6); R32 ±5 %, R33 ±1 % | 2.91 V | 2.64–3.23 V | MCU level: open question | for comparison |
| FIBER_RX low | VOL ≤ 10 mV at 0.4 mA (p.6) × 0.6 | ≈ 0 V | ≤ 0.01 V with no pull-up at the MCU | | for comparison |
| FIBER_RX source impedance | R32 ∥ R33 | 600 Ω | 584–615 Ω | | |
| FIBER_RX edge | 600 Ω × (MCU pin + trace ≈ 15 pF, assumed) | τ ≈ 9 ns | | ≪ 1 µs bit | ✓ (C9 not needed) |
| Draw on +5V0AMP | U7 2.7 mA typ, 4.46 max (p.6) + U8 0.065 / 0.11 mA (p.6) + R11/R23 0.25 mA + R21/R22 2.5 mA + R32/R33 0 or 2.0 mA (FIBER_RX low/high) | 5.5–7.5 mA | 9.6 mA | R-10 | DR-05 |
| Draw on −5V0AMP | U7 supply current + Iph | 2.7 mA | 4.5 mA | R-10 | ✓ |

## Ratings and states
| Part | State | Sees | Limit (page) | OK |
|---|---|---|---|---|
| photodiode (D2) | normal | VR 5 V; dark current ≤ 60 nA at 30 V, 25 °C, perhaps 6× at 50 °C, × 1 kΩ ≈ 0.4 mV | V(BR)R ≥ 40 V (p.1); TOP −30…80 °C (p.1) | ✓ |
| TIA (U7) | normal | VS 10 V; inputs at 0 V; output 0 to +0.1 V | 33 V abs max; inputs within the rails ±0.5 V (p.4) | ✓ |
| TIA (U7) | +5V0AMP up, −5V0AMP at 0 V | single 5 V supply; IN+ at its V− rail (inside the CMVR); D2 at zero bias, output ≥ 0 V | p.4, p.6 | ✓ |
| TIA (U7) | −5V0AMP up, +5V0AMP at 0 V | output tries to go to +Iph × R20 and stops at its V+ rail, ≈ 0 V; nothing is driven beyond a rail | p.4 | ✓ (assumes an unpowered rail sits near 0 V, not floating) |
| comparator (U8) | normal and overload | IN− = 2.5 V ± the band-pass response; even with the TIA at its +4.9 V rail the peak is 0.25 × 4.9 V, so 1.3–3.7 V | (V−) − 0.3 to (V+) + 0.3 V; ±10 mA (p.4) | ✓ |
| comparator (U8) | power-up, either rail first | IN+ and IN− both ramp at V+/2; output undefined until V+ ≥ 2.7 V and then set by the offset | p.4 | ✓ no damage; FIBER_RX state at power-up is undefined (black box) |
| comparator (U8) | FIBER_RX shorted to COM | ≤ 5.5 mA through R32 (29 mW in R32) | ISC 25–55 mA (p.6); R32 0.063 W | ✓ |
| output divider (R32) | MCU unpowered, +5V0AMP up, U8 high | 3.5–4.7 mA pushed into the MCU pin's clamp diode (pin clamped at about 0.5 V) | the MCU's injection limit (other sheet) | DR-04 |
| output divider (R32) | +5V0AMP at 0 V, MCU driving FIBER_RX high (abnormal) | up to (3.3 − 0.5 V) / 1 kΩ = 2.8 mA into U8's output clamp, back-feeding +5V0AMP; with only a pull-up at the MCU, < 0.2 mA | | ✓ normal; noted in the black box |
| bias divider (R21, R22) | normal | 6.25 mW each | 0.063 W | ✓ |
| capacitors | normal | C21 ≤ 5 V, C22 ≤ 7.5 V, decoupling 5 V on 25 V and 50 V parts | | ✓ |

## Dynamics
- **TIA (U7A) stability, as built.** With 100 nF across 1 kΩ the noise gain is about 1 at high frequency, and the LM7332 is unity-gain stable (fu 11 MHz, p.7). Its load is C22 into 500 Ω, resistive at high frequency. Stable. The bandwidth is the problem (DR-01).
- **Comparator (U8).** Propagation delay 75–89 ns at 100–20 mV overdrive (p.6), fine for 1 Mbit/s. The datasheet warns that less than 1 µV moves the output from rail to rail and that a noisy input needs hysteresis (p.11). With R14 omitted there is none, and the rest point of IN− equals the threshold (DR-02).
- **Noise.** The noise at IN− is in the µV range. The limit is the ±16 mV static offset, not noise.
- **Effect on the analog path.** Each FIBER_RX transition switches about 2 mA (R32 + R33) on +5V0AMP and COM, at the data rate. Whether that matters to the analog chain (R-14) depends on the other sheets. It is stated in the black box.

## Notes and names checked
| Text on the sheet | What the parts give | OK |
|---|---|---|
| title "Digital Receiver" | a fibre receiver | ✓ |
| power ports +5V0AMP, −5V0AMP | U7 needs 2.7–32 V total, U8 2.7–5.5 V | ✓ |
| port "DIG", net label "FIBER_RX" on the same net | the PCB net is FIBER_RX; the port has another name | DR-07 |
| no note gives the data rate, the received optical power or the output polarity | | DR-07 |
| (after f9c7154) six-line note: source, data rate, light range, TIA levels, threshold and hysteresis, inverted output with RXINV, FIBER_RX high level, D2 hand-fitted | matches the values in "The sheet after the fix" | ✓ |

## Omit/DNP parts
| Part | Effect of leaving it out | OK |
|---|---|---|
| hysteresis resistor (R14) | no hysteresis, so with the threshold at the AC-coupled rest point the output in idle is set by offsets and noise | ✗ DR-02 |
| speed-up capacitor (C9) across R32 | not needed: FIBER_RX edge τ ≈ 9 ns | ✓ |

## Watch-list items
| Item | Result |
|---|---|
| Back-feeding on FIBER_RX (2026-12-12 row) | MCU unpowered, +5V0AMP up, U8 output high: 3.5–4.7 mA through R32 into the MCU pin's clamp diode, enough to partly power the MCU rail. +5V0AMP down, MCU up: only the MCU's pull-up current (< 0.2 mA) flows unless the MCU drives the pin; if it does, up to 2.8 mA flows into U8's output clamp and +5V0AMP. Finding DR-04. |

## Test access
FIBER_RX leaves to the Connectors sheet and the bus, where it can be probed. The TIA output and the comparator inputs have no test point; they can be probed on the 0402 pads of R20/C22 and R21/R22. That is enough for a bench check. No finding.

## The sheet after the fix (commit f001cd8)
The sections above (signal path, pin table, values, ratings, dynamics) describe the sheet as reviewed at bfa5fe6, and they are the evidence for the findings. This section describes the sheet as it is now. Design input: the user's answer to DR-03. The photocurrent with light on is 160 µA–1.2 mA: 0.4–2 mW at 0.4–0.6 µA/µW, the user's reading of D2 p.1, which treats 0.4 as a minimum. The margins are also checked at 120 µA.

### Signal path now
1. **Photodiode (D2) and TIA (U7A)**, unchanged in wiring. TIA feedback resistor (R20) 3k32 1 % with TIA feedback capacitor (C21) 10 pF C0G 50 V. Output = +Iph × 3.32 kΩ: 0.53–3.98 V with light on, ≤ 11 mV dark.
2. **Series resistor (R22), 1 kΩ 0.1 %**, in the old place of the coupling capacitor (C22, removed). It feeds the TIA output to comparator (U8) IN− (pin 4) and limits that input's clamp current. The former bias resistor (R21, IN− to COM) is Omit. R22 no longer goes to +5V0AMP.
3. **Comparator (U8)**, inverting with hysteresis (LMV7239 p.12, Fig. 19). IN+ (pin 3) comes from the threshold divider: R11 34k8 1 % to +5V0AMP, R23 1 k 1 % to COM, and the hysteresis resistor (R14) 249k 1 % from the output.
4. **Output divider (R32/R33)** to FIBER_RX, unchanged. Light on gives FIBER_RX low. The UART idles low on FIBER_RX, and ProbeControl sets RXINV (DR-08, option B).

### Pins whose net changed
| Part | Pin | Net before | Net now | Datasheet requires | OK |
|---|---|---|---|---|---|
| comparator (U8) | 4 IN− | AC-coupled node, 2.50 V rest | TIA output through 1 kΩ (R22): −0.01…4.03 V | (V−) to (V+) over temperature, abs max (V+) + 0.3 V, ±10 mA (LMV7239 p.4, p.6) | ✓ |
| comparator (U8) | 3 IN+ | 2.50 V | 139 mV (output low) / 159 mV (output high) at 5.0 V, source 970 Ω | inside (V−) to (V+) (p.6) | ✓ |
| series resistor (R22) | 2 | +5V0AMP | TIA output (U7.1) | | ✓ |
| coupling capacitor (C22) | — | | removed | | ✓ |

### Values now
| Quantity | Formula and numbers | Result | Worst case (tolerance, 0–50 °C, +5V0AMP 4.75–5.25 V assumed) | OK |
|---|---|---|---|---|
| TIA gain | Iph × R20 | 3.32 mV/µA | ±1 % | ✓ |
| TIA phase margin | Cf ≥ √(CT / (2π Rf fu)), fu 11 MHz (LM7332 p.7) | 7.2 pF at CT 12 pF; 10 pF covers CT ≤ 23 pF (D2 3–11 pF, p.1; U7 input C not given) | stable at zero D2 bias too (CT ≈ 17 pF) | ✓ |
| TIA −3 dB | 1 / (2π × 3.32 kΩ × 10 pF); op-amp limit √(fu / (2π Rf CT)) = 6.6 MHz | 4.8 MHz | ≥ 4 MHz | ✓ for 1 Mbit/s |
| Light threshold at the TIA output (output goes low) | V+ × R23 / ((R11 ∥ R14) + R23) | 158.6 mV at 5.0 V | ≤ 179 mV (V+ 5.25, 1 % ratios, U8 VOS 8 mV p.6, IB 600 nA × 1 kΩ) | |
| Release threshold (output goes high) | V+ × (R23 ∥ R14) / (R11 + (R23 ∥ R14)) | 139.1 mV | ≥ 120 mV | |
| Hysteresis | difference | 19.5 mV | | ✓ |
| Dark level at the TIA output | U7 VOS 4 mV + IB 2 µA × 3.32 kΩ (p.6) + D2 dark ≤ 0.4 µA × 3.32 kΩ | ≤ 12 mV | | 108 mV below the release threshold ✓ |
| Weakest light | 160 µA × 3.32 kΩ × 0.99 | 0.53 V | 2.8× the worst light threshold + TIA offset (189 mV); 2.1× at 120 µA | ✓ |
| Strongest light | 1.2 mA × 3.32 kΩ × 1.01 + 4 mV | 4.03 V | U7 swing limit V+ − 0.40 V (2 kΩ, over temperature, p.6) = 4.35 V at 4.75 V; saturates only below 4.43 V | ✓ (0.32 V headroom) |
| Photocurrent the thresholds correspond to | 189 mV / 3.32 kΩ, 110 mV / 3.32 kΩ | FIBER_RX low above 57 µA, high below 33 µA (worst case) | | |
| Edge delay, light to FIBER_RX | TIA crossing (τ 33 ns, slew 35 V/µs p.6, whichever is slower) + U8 75–89 ns (p.6) | light on: 5–17 ns + 75–89 ns; light off: 35–111 ns + 75–89 ns | FIBER_RX low pulses 18–107 ns longer than the light pulses, ≤ 11 % of a 1 µs bit | ✓ |
| Draw on +5V0AMP | U7 2.7 / 4.46 mA (p.6) + U8 0.065 / 0.11 mA + divider 0.14 mA + TIA output current = Iph (light on) + R32/R33 2.0 mA (FIBER_RX high = light off) | idle (light on, about 0.32 mA): 3.2 mA | 6.9 mA (light off, all max) | ✓ (was 5.5–9.6 mA) |
| Draw on −5V0AMP | U7 + Iph | idle 3.0 mA | 5.7 mA | ✓ |

### Ratings and states now
| Part | State | Sees | Limit (page) | OK |
|---|---|---|---|---|
| TIA (U7) | strongest light | output 4.03 V sourcing 1.2 mA | swing V+ − 0.40 V (p.6) | ✓ |
| photodiode (D2) | strongest light | 1.2 mA × 5 V = 6 mW | 100 mW, −1.8 mW/°C above 25 °C: 55 mW at 50 °C (p.1) | ✓ |
| comparator (U8) | normal | IN− −0.01…4.03 V, IN+ 0.13–0.17 V | (V−) to (V+), ±10 mA (p.4, p.6) | ✓ |
| comparator (U8) | U7 driven negative (a rail fault) | IN− clamp current ≤ (5 − 0.3 V) / 1 kΩ = 4.7 mA | ±10 mA (p.4) | ✓ |
| TIA (U7) | −5V0AMP at 0 V | single 5 V supply; D2 at zero bias still gives photocurrent; output 0–4 V | p.4, p.6 | ✓ works |
| comparator (U8) | power-up, either rail first | output undefined until +5V0AMP ≥ 2.7 V, then set by the light | p.4 | ✓ |
| threshold and series resistors | normal | < 1 mW each | 0.063 W | ✓ |
| feedback capacitor (C21) | normal | ≤ 4 V | 50 V C0G | ✓ |

### Omit parts now
| Part | Effect of leaving it out | OK |
|---|---|---|
| former bias resistor (R21), IN− to COM | none: IN− is driven through R22. It is a spare footprint; fitting it would divide the signal | ✓ |
| speed-up capacitor (C9) | not needed (τ ≈ 9 ns) | ✓ |

## Findings
| ID | Stage | Sheet | Part(s) | Type | Sev | Finding | Evidence | Proposed fix | Status | Decision | Commit |
|---|---|---|---|---|---|---|---|---|---|---|---|
| DR-01 | internal | Digital Receiver | TIA feedback capacitor (C21), TIA feedback resistor (R20), coupling capacitor (C22) | bug | B | The receiver cannot pass 1 Mbit/s. C21 (100 nF) across R20 (1 kΩ) puts the TIA's −3 dB point at 1.6 kHz, and C22 into 500 Ω adds a 3.2 kHz high-pass. The path has 3.2 Ω of transimpedance at 500 kHz. A 1 µs bit moves the comparator input by Iph × 10 Ω (1 mV at 100 µA), against a ±16 mV static offset. To beat it would take 1.6 mA of photocurrent, which is 4 mW at 650 nm. | calc in Values; LMV7239 p.6 (VOS); IF-D91B p.3 (12–48 µA in its own link example); requirement "up to 1 Mbit/s" | fixed | fix (user 2026-12-12): DC-coupled receiver, option B wiring | f001cd8 |
| DR-02 | internal | Digital Receiver | comparator (U8), hysteresis resistor (R14, Omit), bias and threshold dividers (R21/R22, R11/R23) | bug | B | The comparator's threshold (2.50 V from R11/R23) is the same as the rest point of its AC-coupled input (2.50 V from R21/R22), and R14 is Omit, so there is no hysteresis. After any run of one level longer than about 3 × 50 µs, and in idle, FIBER_RX is set by the ±16 mV offset and noise, not by the light. A UART stream (idle line, runs of up to 9 equal bits) cannot be sliced. Fitting R14 alone does not cure it: with symmetric hysteresis about the rest point, a short pulse after a long idle returns IN− to the rest point and does not cross back. | LMV7239 p.11 (a 1 µV change switches the output; noise needs hysteresis), p.12 Fig. 19; calc in Values | fixed | fix (user 2026-12-12), same change as DR-01 | f001cd8 |
| DR-03 | internal | Digital Receiver | photodiode (D2) and the scope-end transmitter | question | B | The optical input is not specified: wavelength, received power range at D2, fibre type, line code and idle state (light on or off). D2 responds at 450–1050 nm only (p.1), so a 1310 nm source would not be seen. D2 mates with 1000 µm plastic fibre, or 200/230 and 400/430 glass fibre through an adapter (p.1). The receiver's gain and threshold cannot be set without the minimum and maximum photocurrent. The polarity is: light on gives FIBER_RX low (TIA non-inverting, p.4; comparator inverting). | IF-D91B p.1, p.4; requirements Interfaces | designer to state the transmitter and line code; the comparison stage checks the polarity against the MCU's UART setting | confirmed | Answered by the user 2026-12-12 (see "DR-03 answer"), with D2 responsivity read as 0.4–0.6 µA/µW: 160 µA–1.2 mA. Fibre length and baud rate left open ("a few metres", "≤ 1 Mbit/s, set in firmware"). |  |
| DR-08 | internal | Digital Receiver | comparator (U8) | question | B | With the scope end's polarity (UART idle high = light on), FIBER_RX is the inverse of the transmitted UART. Idle gives FIBER_RX low, which a UART receiver reads as a continuous break unless the head MCU inverts its RX input. When the scope end is in reset or unpowered (light off), FIBER_RX is high. | TIA non-inverting (IF-D91B p.4); U8 signal on IN− (pins.csv); transmitter polarity from the user | confirmed | accept (user 2026-12-12): option B. The receiver stays inverting; the head MCU (STM32G473 on ProbeControl) sets RXINV in USART_CR2 on the fibre UART, and FIBER_RX idles low. Interface requirement for the comparison stage. |  |
| DR-04 | internal | Digital Receiver | output divider (R32, R33) | risk | C | With +5V0AMP up and the head MCU unpowered, U8 high pushes 3.5–4.7 mA through R32 (1 kΩ) into the MCU pin's clamp diode. That can partly power the MCU's rail (watch-list row). The same divider puts a 2 mA load step on +5V0AMP at every FIBER_RX transition. With the DR-08 option A polarity, FIBER_RX is high whenever the line is idle, so both the 2 mA and the back-feed apply for the whole idle time; with option B they apply only while data or a scope-end reset keeps FIBER_RX high. | calc: (VOH − 0.5 V)/R32 − 0.5 V/R33 with VOH 4.5–5.25 V, R32 ±5 % | open | defer to the comparison stage (user 2026-12-12): the logic level on FIBER_RX is already an open question in the requirements. Under option B FIBER_RX is low in idle, so the 2 mA and the back-feed apply only while the light is off (data, or the scope end in reset or unpowered). |  |
| DR-05 | internal | Digital Receiver | bias divider (R21, R22) | note | C | The IN− bias divider draws 2.5 mA from +5V0AMP all the time (5 V / 2 kΩ). With the R32/R33 load (up to 2 mA) the sheet draws up to 9.6 mA, about 8 % of the TCA's estimated 112 mA on +5V0AMP (R-10). | calc in Values | fixed | fixed by the DR-01 change: R21 Omit and R22 no longer to +5V0AMP; idle draw now 3.2 mA on +5V0AMP | f001cd8 |
| DR-06 | internal | Digital Receiver | photodiode (D2) | question | C | D2 is through-hole in a PBT plastic housing, rated for soldering at 260 °C for at most 5 s, 2 mm from the case (p.1). That means hand or selective soldering, not reflow, and `parts.csv` has no LCSC number for it. R-16 asks for parts JLC can place: will JLC fit it (consigned through-hole), or is it hand-fitted? | IF-D91B p.1; parts.csv | confirmed | accept (user 2026-12-12): hand-fitted after JLC assembly, like the laser (D1); not stocked at LCSC; an exception to R-16. |  |
| DR-07 | internal | Digital Receiver | sheet port DIG, sheet notes | note | D | The sheet port is named DIG while the net label on it is FIBER_RX. No note on the sheet states the data rate, the expected optical power or the polarity (light → FIBER_RX low). | sheet.png; ports.csv; SchDoc text records | fixed | fix (user 2026-12-12): note added. The port name DIG is unchanged: renaming a port is an interface change, left to the comparison stage | f9c7154 |

### DR-03 answer (user, 2026-12-12)
- **Transmitter:** on ProbeAmp, an IF-E99B 650 nm red LED (640–660 nm). It is driven from the scope-end MCU's UART TX through an SN74LVC1G57 non-inverting buffer and fed through 100 Ω ∥ 18 pF, with a 750 Ω pull-up on the anode, from +5 V.
- **Fibre:** 1 mm core PMMA (SH4001 type, 2.2 mm jacket), connector-less IF-series housings at both ends, a few metres long (the length was left open).
- **Received light:** light on is 0.4–2 mW (−4 to +3 dBm) over 0–50 °C. This is estimated from the IF-E99B's 449/796/1415 µW min/typ/max into 1 m at 20 mA, with about 30 mA of drive, minus fibre loss. Light off is dark (LED node near 0.6 V).
- **Line code:** UART, NRZ, 8N1, at no more than 1 Mbit/s (the exact baud rate is set in firmware). Idle is high, which means light on; a start bit or a 0 is light off.
- **Scope end in reset or unpowered:** light off.

At 650 nm D2 gives 0.4 µA/µW (p.1, printed in the Typ column, with no guaranteed minimum). This review uses 0.3–0.5 µA/µW; 0.52 is the physical limit at 650 nm. **Photocurrent with light on: 120 µA to 1.0 mA.** Light off leaves only D2's dark current, ≤ 60 nA at 25 °C (p.1).

### Proposed fix for DR-01, DR-02 and DR-08 (applied as option B in f001cd8; the user chose option B on 2026-12-12)
For UART with idle stretches, a **DC-coupled receiver with a fixed threshold and a little hysteresis** works for any bit pattern and gives a defined state at power-up and in idle. Commercial DC-to-1 MBd fibre receivers work this way. It reuses the existing footprints, except that the coupling capacitor (C22) becomes a resistor. Every value below is a row that already exists in the team library.

| Part | Now | Proposed | Why |
|---|---|---|---|
| TIA feedback resistor (R20) | 1k 0.1 % | 3k32 1 % (RMCF0402FT3K32) | 3.32 mV per µA: 0.40–3.32 V for 120 µA–1 mA. Stays below U7's swing limit (about 4.4 V at V+ = 4.75 V, p.6): no saturation |
| TIA feedback capacitor (C21) | 100 nF X7R | 10 pF C0G 50 V (TCC0402C0G100J500AT, LCSC C466222) | Cf ≥ √(CT / (2π × Rf × fu)): 7.2 pF at CT 12 pF, 10 pF at CT 23 pF (D2 3–11 pF, p.1; U7 input C not given), fu 11 MHz (p.7). BW 4.8 MHz, τ 33 ns |
| coupling capacitor (C22) | 100 nF | replaced by a 1 kΩ resistor (RT0402BRE071KL, the row R20–R22 use now) | DC path. Limits U8 input clamp current to ≤ 4.7 mA if U7 ever swings negative (±10 mA limit, p.4). In option A it also sets the hysteresis together with R14 |
| threshold divider | 10k / 10k (R11/R23) | 34k8 / 1k, 1 % | threshold 139.7 mV at 5.0 V; 133–147 mV over 4.75–5.25 V; draws 0.14 mA |
| hysteresis (R14) | Omit | 249k 1 % | about 20 mV of hysteresis (5 V × 1k / 249k, p.13 eq. 7) |
| bias parts no longer needed | | Omit | saves 2.5 mA (DR-05) |

What it gives (both options):
- **Light on (120 µA–1 mA):** 0.40–3.32 V at the TIA output. Against a worst-case rising trip of 159 mV (supply, 1 % ratios, U8 VOS 8 mV, IB) and a TIA offset of up to 11 mV, that is a 2.4× margin at the weakest light.
- **Dark:** TIA output ≤ 11 mV (U7 VOS 4 mV + IB 2 µA × 3.32 kΩ, p.6), 90 mV below the worst-case falling trip of 101 mV.
- **Timing:** the light-on crossing comes 4–14 ns after the edge, the light-off crossing 40–110 ns after it (exponential with τ = 33 ns, or slew at 35 V/µs, p.6, whichever is slower). Light-on periods are stretched by at most 0.11 µs, 11 % of a 1 µs bit; U8's own delay, 75–89 ns (p.6), is the same on both edges. A UART sampling mid-bit tolerates this.
- **Noise:** well under 1 mV rms at the TIA output, negligible against 20 mV of hysteresis.

Two ways to wire it, depending on DR-08:
- **Option A, non-inverting (recommended): FIBER_RX follows the transmitted UART; idle is high.** The signal goes to U8 IN+ (pin 3) through the 1 kΩ series resistor, with R14 from the output to IN+; the threshold goes to IN− (pin 4). This is the datasheet's non-inverting comparator with hysteresis (p.13, Fig. 20). On the sheet: keep U8 and its two input lines and swap their roles.
  - **Top line (IN−) becomes the threshold:** R22 (to +5V0AMP) becomes 34k8 and R21 (to COM) becomes 1k. C22 comes off this line.
  - **Bottom line (IN+) becomes the signal:** R14 is already on it. R11 and R23 become Omit. The 1 kΩ series resistor runs from the TIA output to this line, in place of C22.
  - **Trip points:** 140 mV rising and 120 mV falling at 5.0 V; worst case 159 mV and 101 mV.
- **Option B, keep the inverting comparator: FIBER_RX is low in idle, and the head MCU must invert RX.** The only wiring change is that C22 becomes the 1 kΩ series resistor. R21 and R22 become Omit, R11/R23 become 34k8/1k, and R14 becomes 249k (p.12, Fig. 19). Trip points are 159 mV and 139 mV at 5.0 V. Its advantage: in idle, FIBER_RX is low, so R32/R33 draw nothing and push nothing into an unpowered MCU (DR-04).

Not chosen: keep the AC coupling and fit R14 alone. With UART's idle and long runs, a short pulse after a long idle does not switch back (DR-02); it would need a DC-balanced code that an MCU UART cannot decode by itself.

These are part-number changes, and C22 becomes a resistor, so the fix waits for the user's explicit OK.

## Fixes made
| Finding | Change | Commit | Verified (netlist before/after) |
|---|---|---|---|
| DR-01, DR-02, DR-05 | R20 1k 0.1 % → 3k32 1 %; C21 100 nF X7R → 10 pF C0G 50 V; C22 removed; R22 (1k 0.1 %, same UniqueID) moved from +5V0AMP-to-IN− into C22's series place, its +5V0AMP power port and two wires removed and the TIA-output wire shortened by 10 units; R21 → Omit; R11/R23 10k/10k → 34k8/1k 1 %; R14 Omit → 249k 1 %; graphic colour of R14 and R21 matched to fitted/Omit. Edited from outside Altium (linktest-gen ESheet + sch-rowswap). | f001cd8 | Netlist (Get-SchNetlist) before/after: only three nets changed, as intended. TIA out: C22.1 → R22.2. U8 IN−: C22.2 gone, R22.1 kept. +5V0AMP: R22.2 gone. All other nets identical. Additional and Storage streams byte-identical; load/save round trip identical; every component keeps its UniqueID except the removed C22; 622 UniqueIDs, no duplicates. |
| DR-07 | Six RECORD=4 text lines at x = 120, y = 940–1040 (above the circuit): source, data rate, light range, TIA levels, threshold and hysteresis, inverted output (RXINV), FIBER_RX high level, D2 hand-fitted | f9c7154 | Netlist and part list identical before and after; Additional and Storage byte-identical; round trip identical; 6 records and 6 UniqueIDs added, no duplicates, all old IDs kept |

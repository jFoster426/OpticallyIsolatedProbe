# Post-regulator - internal review (ProbePower, review 2026-12-16_a72bcf4)

Reviewed: 2026-12-17 | Sheet as of commit 6701191 (the SchDoc is unchanged since a72bcf4); after fixes: no fixes
Inputs used: input pack; datasheets TPS7A39 (text and the graph pages 10 to 19 of the PDF), PMEG2010AEB (text and page 3 of the PDF), ERJ-2GE0R00X (text), and PMEG6002EB (text and page 3 of the PDF; added to the store by the coordinator after the first pass, used only for the fix part of PO-01); requirements: Board (R-01 to R-19), Interfaces, States, Post-regulator (POST-01 to POST-07), Open questions, Accepted compromises; watch-list rows for this sheet: 0 (the list is empty); the component library table (Components.csv of Component Library.DbLib) to name fix parts.
Not used: other sheets, findings.md, black boxes of other sheets, the Gate A notes, mechanical-checks.md, DESIGN.md. No notes from memory or earlier conversations appeared. While locating the datasheets and the library I saw file names and one library row that name parts of other sheets (among them a boost and inverting converter). None of those files was opened for content and nothing from them is used here: the two pre-regulated rails are treated as unknown.

## Job

The sheet takes the two pre-regulated rails VPOS_PRE and VNEG_PRE and makes the two amplifier rails from them with one dual linear regulator, the ±5 V regulator (U4, TPS7A3901): +5V0AMP at 5.037 V and −5V0AMP at −5.022 V nominal. Both rails are switched together by PWR_ON, start together on a common soft-start ramp, and are protected by four Schottky diodes against reverse current and against being pulled to the wrong polarity.

This matches the job in the requirements ("regulate +5V0AMP and −5V0AMP from the pre-regulated rails while PWR_ON is high").

Requirements that apply: POST-01 to POST-07; from the board R-02 to R-06, R-11 (off-state drain), R-13, R-15, R-16, R-17, R-18; the States table; the accepted compromise on the regulator's 150 mA rating.

## Signal path

1. **Inputs.** VPOS_PRE passes the positive input link (FB1, a 0 Ω 0402 jumper) to VPOS_F, which carries the positive input capacitors (C18 10 µF, C19 100 nF) and the regulator's INP pin. VNEG_PRE passes the negative input link (FB2) to VNEG_F with the negative input capacitors (C20 10 µF, C21 100 nF) and the INN pin.
2. **Enable.** PWR_ON goes through the enable divider (R12 10 kΩ in series, R13 47 kΩ to ground) to the regulator's EN pin: EN = 0.825 × PWR_ON, and R13 holds EN low when PWR_ON is open.
3. **Reference and soft start.** The soft-start capacitor (C22, 100 nF) on NR/SS filters the 1.19 V reference and sets the start-up ramp that both outputs follow.
4. **Positive regulator.** The positive feedback divider (R14 32.4 kΩ, R15 10 kΩ) sets +5V0AMP = 1.188 V × 4.24. The positive feed-forward capacitor (C23, 10 nF) is across R14. The positive output capacitor (C25, 10 µF) is on the output.
5. **Negative regulator.** The buffered reference (BUF) drives the negative feedback resistors (R17 10 kΩ from BUF to FBN, R16 42.2 kΩ from FBN to the output): −5V0AMP = −1.19 V × 4.22. The negative feed-forward capacitor (C24, 10 nF) is across R16. The negative output capacitor (C26, 10 µF) is on the output.
6. **Protection.** The reverse-current diodes (D3 from +5V0AMP to VPOS_F, D4 from VNEG_F to −5V0AMP) conduct when an output is further from ground than its input. The clamp diodes (D5 from ground to +5V0AMP, D6 from −5V0AMP to ground) conduct when a rail crosses ground.
7. **Test access.** The +5 V test point (TP5) and the −5 V test point (TP6).

## Pin table

| Part | Pin | Name | Net | Datasheet requires | OK | Ref |
|---|---|---|---|---|---|---|
| ±5 V regulator (U4) | 1 | INP | VPOS_F | 3.3 to 33 V and at least the output plus dropout; 10 µF or more to ground close to the pin (TPS7A39 p.4, p.6) | ✓ C18 10 µF and C19 100 nF; the level comes from VPOS_PRE, see the black box | |
| ±5 V regulator (U4) | 2 | EN | LDO_EN | ≥ 2.2 V enables, ≤ 0.4 V disables; must not exceed VINP (p.4, p.8) | ✓ for the levels; the state "EN above VINP" exists | PO-05 |
| ±5 V regulator (U4) | 3 | NR/SS | NetC22_1 | capacitor to ground, ≥ 4.7 nF for start-up tracking, up to 1 µF (p.4, p.6) | ✓ C22 100 nF | |
| ±5 V regulator (U4) | 4 | GND | GND | ground, joined to the thermal pad (p.4) | ✓ | |
| ±5 V regulator (U4) | 5 | INN | VNEG_F | −3.3 to −33 V; 10 µF or more to ground (p.4, p.6) | ✓ C20 10 µF and C21 100 nF | |
| ±5 V regulator (U4) | 6 | OUTN | −5V0AMP | 10 µF or more to ground, at least 2.2 µF effective (p.4) | ✓ C26 10 µF | |
| ±5 V regulator (U4) | 7 | FBN | LDO_FBN | R1N to OUTN, R2N of 10 to 240 kΩ to BUF, 10 nF feed-forward recommended, never to ground (p.4, p.6) | ✓ R16 42.2 kΩ, R17 10 kΩ, C24 10 nF | |
| ±5 V regulator (U4) | 8 | BUF | NetR17_1 | feeds R2N; load ≤ 1 mA (p.4, p.6) | ✓ 1.19 V / 10 kΩ = 119 µA | |
| ±5 V regulator (U4) | 9 | FBP | LDO_FBP | R1P to OUTP, R2P of 10 to 240 kΩ to ground, 10 nF feed-forward recommended (p.4, p.6) | ✓ R14 32.4 kΩ, R15 10 kΩ, C23 10 nF | |
| ±5 V regulator (U4) | 10 | OUTP | +5V0AMP | 10 µF or more to ground, at least 2.2 µF effective (p.4) | ✓ C25 10 µF | |
| ±5 V regulator (U4) | 11 | thermal pad | GND | large ground plane; the pad is ground inside the part (p.4) | ✓ | |
| positive reverse-current diode (D3) | 1 (K), 2 (A) | cathode, anode | VPOS_F, +5V0AMP | Schottky from output to input (TPS7A39 p.35, Fig. 7-6); pin 1 is the cathode (PMEG2010AEB p.1) | ✓ direction; its leakage is a finding | PO-01 |
| negative reverse-current diode (D4) | 2 (A), 1 (K) | anode, cathode | VNEG_F, −5V0AMP | mirror of D3 for the negative rail | ✓ direction; leakage as D3 | PO-01 |
| positive clamp diode (D5) | 1 (K), 2 (A) | cathode, anode | +5V0AMP, GND | conducts when +5V0AMP is below ground | ✓ | |
| negative clamp diode (D6) | 2 (A), 1 (K) | anode, cathode | −5V0AMP, GND | conducts when −5V0AMP is above ground | ✓ | |
| positive input link (FB1) | 1, 2 | | VPOS_PRE, VPOS_F | 0 Ω jumper, 1 A rated, ≤ 50 mΩ (ERJ p.3) | ✓ 0.19 A normal, ≤ 0.5 A into a short | |
| negative input link (FB2) | 1, 2 | | VNEG_PRE, VNEG_F | as FB1 | ✓ | |
| +5 V test point (TP5) | 1 | | +5V0AMP | | ✓ | |
| −5 V test point (TP6) | 1 | | −5V0AMP | | ✓ | |

Symbol against the part: the pin numbers of U4 in pins.csv match the DSC (10-pin WSON) pinout on TPS7A39 p.4, with the pad as pin 11. TPS7A3901DSCR is the adjustable part in that package (p.45). The diode pins match PMEG2010AEB p.1.

## Values worked out again

| Quantity | Formula and numbers | Result | Worst case (tolerance, 0–50 °C) | Requirement | OK |
|---|---|---|---|---|---|
| +5V0AMP | VFBP × (1 + R14/R15) = 1.188 V × (1 + 32.4/10) | 5.037 V | 4.954 to 5.124 V. U4: ±1.5 % over line, 1 to 150 mA and −40 to 125 °C (p.7): 4.962 to 5.113 V. R14 and R15 at ±0.1 % each move the gain 4.24 by ±0.153 %. FBP bias current ≤ 100 nA × 32.4 kΩ adds up to 3.2 mV (p.8). Not included: R14 is an 0603 and R15 an 0402, so they need not track; at 25 ppm/°C each (assumed, no datasheet in the store) and 25 K that is up to ±4.8 mV more | POST-01: ≥ 4.96 V, typ 5.04 V | typ ✓; min short by 6 mV: PO-02 |
| −5V0AMP | −VBUF × R16/R17 = −1.19 V × 42.2/10 | −5.022 V | magnitude 4.861 to 5.187 V. U4: ±3 % (p.7): 4.871 to 5.172 V. R16/R17 at ±0.1 % each: ±0.2 %. FBN bias current ≤ 100 nA × 42.2 kΩ adds up to 4.2 mV of magnitude (p.8). Not included: tracking of an 0603 against an 0402 part, up to ±6.3 mV more | POST-02: magnitude ≥ 4.87 V, typ 5.02 V | typ ✓; min short by 9 mV: PO-03 |
| Load regulation | positive −0.09 % typ, negative 0.715 % typ, 1 to 150 mA (p.7) | −4.5 mV; 36 mV | inside the accuracy figures above | | ✓ to 150 mA; above it: PO-06 |
| Feedback currents | 5.037 V / 42.4 kΩ; 1.19 V / 10 kΩ from BUF | 119 µA; 119 µA | | ≥ 5 µA in each network (p.28); BUF ≤ 1 mA (p.4) | ✓ |
| Input needed, positive | highest output + dropout: 5.124 V + 0.500 V (max at 150 mA, p.7); at 186 mA the dropout is scaled 186/150 = 0.62 V (beyond the datasheet); FB1 adds ≤ 50 mΩ × 0.19 A = 9 mV | VPOS_PRE ≥ 5.62 V at 150 mA, ≥ 5.75 V at 186 mA | typical dropout is 0.30 V at 150 mA (p.7). For the PSRR of the datasheet curves the input must be 1 V above the output: 6.04 to 6.12 V | POST-01, POST-03 | depends on VPOS_PRE: black box |
| Input needed, negative | 5.187 V + 0.400 V × 155/150 (max, p.7) + 8 mV in FB2 | VNEG_PRE ≤ −5.61 V | typical dropout 0.275 V at 150 mA (p.7). For the PSRR curves: −6.02 to −6.19 V | POST-02, POST-03 | depends on VNEG_PRE: black box |
| Enable levels at PWR_ON | EN = PWR_ON × 47/(10 + 47) = 0.825 (0.822 to 0.827 with 1 % parts). On: (2.2 V + 1 µA × 8.25 kΩ)/0.822. Off: 0.4 V/0.827 (p.8) | on ≥ 2.69 V; off ≤ 0.48 V | typical threshold at the pin 1.80 V at 0 °C, 1.63 V at 50 °C, rising and falling about 10 mV apart (Fig. 5-52): 1.98 to 2.18 V at PWR_ON. With PWR_ON open R13 holds EN at ≤ 1 µA × 47 kΩ = 47 mV | POST-07 | ✓ |
| Soft start | tSS = RNR/SS × C22 × ln[(VNR/SS + INR/SS × RNR/SS)/(INR/SS × RNR/SS)] = 350 kΩ × 100 nF × ln[(1.19 + 1.785)/1.785] (p.30) | 17.9 ms | 12.9 to 29.2 ms over INR/SS 3 to 6.7 µA (p.8) and C22 ±10 %. The charging current stops near 1.07 V (Fig. 5-53), so the last 10 % follows 350 kΩ × 100 nF = 35 ms: inside 1.5 % of final about 85 ms after PWR_ON, inside 0.1 % after about 180 ms. RNR/SS is given as a typical only | POST-05 | ✓ both rails share this ramp |
| Conditions for tracking | C22 = 100 nF against the 4.7 nF minimum (p.6 note 3, p.24). Feed-forward time constants R14 × C23 = 0.32 ms and R16 × C24 = 0.42 ms against the 18 ms ramp (p.29) | met | | POST-05 | ✓ |
| Charging current at start | initial NR/SS slope 7.5 µA / 100 nF = 75 V/s (Fig. 5-53), times the gain 4.24 = 318 V/s at the output | 3.2 mA into C25 alone; 32 mA into 100 µF | | current limit ≥ 200 mA (p.7) | ✓ |
| Own noise | 21.7 µV rms (positive) and 23.2 µV rms (negative), 10 Hz to 100 kHz with 100 nF on NR/SS (Figs. 5-16, 5-17). Above 100 kHz the density falls from 0.03 to 0.01 µV/√Hz: 19 µV (0.1 to 1 MHz) + 30 µV (1 to 10 MHz) + 32 µV (10 to 20 MHz, extrapolated flat), summed as squares | ≤ 53 µV rms, ≤ 0.35 mV p-p (× 6.6) | an upper estimate: the 0.01 µV/√Hz floor may be the instrument's | POST-03: 1 mV p-p in 20 MHz | ✓ leaves about 0.6 mV p-p for ripple |
| Ripple the inputs may carry | 0.6 mV × 10^(PSRR/20). PSRR at 150 mA with 1 V headroom, typical: ≥ 50 dB from 10 Hz to 2 MHz, 30 dB (positive) and 32 dB (negative) at 10 MHz (Figs. 5-2 to 5-5) | 190 mV p-p to 2 MHz; 19 mV p-p at 10 MHz | with 0.5 V headroom the PSRR falls to about 42 dB: 75 mV p-p. No data above 10 MHz or above 150 mA | POST-03 | depends on the pre-rails: black box |
| Dissipation, normal | (VPOS_F − 5.04 V) × 0.186 A + (magnitude of VNEG_F − 5.02 V) × 0.155 A; with 1 V of headroom on each | 0.34 W, +15 K (44.4 °C/W, p.6) | 125 °C at 50 °C ambient allows 1.69 W: 4.95 V of headroom on both rails at the peak loads, so inputs up to ±10 V | R-13 | ✓ |
| Dissipation, output shorted | VPOS_F × current limit. With VPOS_F = 5.75 V: 1.9 W at 330 mA typ, 2.9 W at 500 mA max (p.7); the limit is flat down to 0 V (Fig. 5-46) | 138 °C typ; thermal shutdown for a high-limit part | both rails shorted: 3.6 W typ | POST-06 | PO-04 |
| Off-state draw | PWR_ON low: shutdown current 3.75 µA typ, 6.5 µA max (positive), 2.25 µA typ, 4.5 µA max (negative), at ±33 V (p.7). Plus the reverse current of D3 or D4 if its input rail is not at 0 V: 0.11 mA at 1 V, 0.17 mA at 4 V, typical at 25 °C (PMEG2010AEB p.3, Fig. 2) | 0 with both pre-rails at 0 V; about 0.15 mA with VPOS_PRE at 3 to 4 V | × 4 at 50 °C; the table's maximum is 3.5 × its typical | R-11: 50 µA for the whole board | PO-01 |
| Off-state draw with the fix part of PO-01 (not fitted) | PMEG6002EB as D3, reverse current: 2 µA typ, 10 µA max at 10 V, 25 °C (PMEG6002EB p.3); Fig. 2 (typical): 0.9 µA at 1 V and 1.3 µA at 4 V at 25 °C, 70 µA and 90 µA at 85 °C, which is × 69 over 60 K, so × 6 at 50 °C. With VPOS_PRE at 4 V: 1.3 µA + 3.75 µA for U4 | 5 µA typ at 25 °C | 50 °C: 1.3 µA × 6 = 8 µA typ, 12 µA with U4. Worst case with the table's maximum over typical (10/2 = 5): 6.5 µA at 25 °C, 40 µA at 50 °C; with U4's 6.5 µA maximum: 13 µA and 47 µA | R-11: 50 µA for the whole board | typ ✓; the worst case at 50 °C takes nearly all of it |
| Reverse protection with the fix part of PO-01 (not fitted) | forward voltage of the diode across the regulator at 25 °C. Now (PMEG2010AEB p.3): 0.14 V typ, 0.19 V max at 10 mA; 0.23 V typ, 0.29 V max at 100 mA. PMEG6002EB (p.3): 0.26 V typ, 0.30 V max at 10 mA; 0.42 V typ, 0.47 V max at 100 mA | the 0.3 V limit holds to about 100 mA now, to about 10 mA with the fix part | about 0.04 V more at 0 °C (PMEG6002EB Fig. 1: 0.36 V at −40 °C against 0.26 V at 25 °C, at 10 mA) | U4: output at most 0.3 V beyond its input (TPS7A39 p.5) | weaker with the fix part |
| Clamp voltage | D5, D6 forward voltage: 0.23 V typ, 0.29 V max at 100 mA, 25 °C (p.3); 0.30 V typ at 300 mA at 25 °C and about 0.32 V at 0 °C (Fig. 1) | ≤ 0.42 V at 300 mA, estimated maximum | 300 mA is the largest difference of the two current limits (500 − 200 mA) | POST-04: 0.5 V | ✓ |
| Fall at turn-off, no load | C × (5 V − 0.6 V)/I with the active discharge at 2.1 mA (positive) and 3.0 mA (negative), typical at 25 °C (Figs. 5-54, 5-55) | 10 µF: 21 ms and 15 ms; 100 µF on +5V0AMP: 210 ms | the discharge stops near 0.6 V (p.23); below that only 42.4 kΩ and 52.2 kΩ | POST-05 | PO-07 |

## Ratings and states

| Part | State (normal, power-up, unpowered + input driven, overload...) | Sees | Limit (page) | OK |
|---|---|---|---|---|
| ±5 V regulator (U4), INP and INN | normal | the pre-rails, 5.75 to 10 V in magnitude needed | ±36 V absolute, 3.3 to 33 V operating (p.5, p.6) | ✓ if the pre-rails are in that range (black box) |
| ±5 V regulator (U4), EN | normal, PWR_ON at 3.3 to 4.2 V | 2.7 to 3.5 V | ≤ VINP + 0.3 V (p.5) | ✓ with VPOS_F ≥ 5.75 V |
| ±5 V regulator (U4), EN | PWR_ON high while VPOS_F is low (before the pre-rail is up, or pre-rail collapsed) | up to 3.5 V open-circuit above an input near 0 V; R12 limits the current to 0.36 mA | ≤ VINP + 0.3 V (p.5); no current figure given | ? PO-05 |
| ±5 V regulator (U4), OUTP and OUTN | input collapses under a charged output | output up to one diode drop beyond its input: 0.23 V typ at 100 mA through D3 or D4 | VINP + 0.3 V, VINN − 0.3 V (p.5, p.35) | ✓ this is the datasheet's own protection |
| ±5 V regulator (U4), OUTP and OUTN | the two rails shorted to each other | the weaker side is held across ground by D5 or D6 at up to 300 mA: 0.30 V typ, about 0.42 V at most | −0.3 V on OUTP, +0.3 V on OUTN (p.5) | ✗ by up to about 0.1 V: PO-04 |
| ±5 V regulator (U4), FBP | output shorted from 5 V | C23 holds 3.85 V and pushes 38 nC into the pin's clamp | −0.3 V (p.5) | accepted: the datasheet's recommended capacitor, charge below a human-body-model pulse (100 nC) |
| ±5 V regulator (U4), FBN | OUTN shorted to ground or in current limit | R17 pulls FBN toward BUF: 1.19 V × 42.2/52.2 = 0.96 V open-circuit, current ≤ 89 µA; C24 pushes 50 nC | +0.3 V (p.5) | accepted: it follows from the datasheet's own circuit; recorded with PO-04 |
| ±5 V regulator (U4), BUF | normal | 119 µA | 1 mA operating, 2 mA absolute (p.5, p.6) | ✓ |
| ±5 V regulator (U4), junction | normal, peak loads, 1 V headroom, 50 °C | 65 °C | 125 °C (p.6) | ✓ |
| ±5 V regulator (U4), junction | one output shorted, 50 °C | 138 °C typ, into thermal shutdown (175 °C) for a high-limit part | 125 °C operating, 150 °C absolute (p.5, p.6) | ✗ PO-04 |
| ±5 V regulator (U4) | one pre-rail missing | both outputs off: the two undervoltage lockouts are ANDed (p.30) | | ✓ |
| ±5 V regulator (U4), negative rail | 193 mA overload (R-05) | below the 200 mA minimum limit; 0.19 W at 1 V headroom | survive only (POST-02) | ✓ |
| reverse-current diodes (D3, D4) | normal; off with a live input | 1 V reverse; the full input voltage reverse | 20 V (PMEG2010AEB p.2) | ✓ voltage; leakage PO-01 |
| reverse-current diodes (D3, D4) | input collapses | the discharge of the output capacitance, pulsed | 1 A, 6 A for 8 ms (p.2) | ✓ |
| clamp diodes (D5, D6) | normal | 5.0 to 5.2 V reverse; leakage 0.13 to 0.18 mA typ at 25 °C, up to about 2.6 mA at 50 °C (typ × 4.2 × 3.5): 13 mW, +5 K | 20 V; 400 K/W (p.2) | ✓ a small load on each rail |
| clamp diodes (D5, D6) | rails shorted to each other | up to 300 mA forward, 0.1 W, +40 K | 1 A (p.2) | ✓ |
| input links (FB1, FB2) | normal; output shorted | 0.19 A; ≤ 0.5 A | 1 A rated, 2 A overload (ERJ p.3) | ✓ |
| input and output capacitors (C18, C20, C25, C26) | normal | 5 to 6 V on 50 V X5R parts | 50 V; U4 needs ≥ 2.2 µF effective (p.4) | ✓ about 6 to 9 µF effective (assumed: the part's bias curve is not in the store; a 50 V 1206 part loses little at 6 V) |
| C19, C21, C22 (50 V), C23, C24 (25 V) | normal | ≤ 6 V; 1.2 V; 3.9 V and 5.0 V | rated voltage | ✓ |
| feedback resistors (R14 to R17), enable divider (R12, R13) | normal | ≤ 0.6 mW each | 63 to 100 mW | ✓ |

## Dynamics

- **Stability.** Each output has a 10 µF ceramic at the pin, which is what the datasheet asks for (p.4, p.29); it gives no maximum, and its PSRR plots go to 47 µF. The other boards add about 90 µF to +5V0AMP (requirements, Interfaces). The feed-forward capacitors are the recommended 10 nF.
- **Start-up.** Both outputs follow the NR/SS ramp in the ratio of their set points, so they rise together: 90 % after about 18 ms, then a 35 ms tail. The two outputs leave zero within ±40 µs of each other and differ by at most 300 mV in that time (p.8). This holds when the regulator is started by EN with both inputs present, or when the inputs rise in less than about 10 ms (p.9, p.24).
- **Turn-off.** PWR_ON low (or either input below its lockout) switches both regulators off at the same instant. After that each rail falls by its own load plus the active discharge (2.1 mA positive, 3.0 mA negative, typical); nothing makes them fall together (PO-07). D5 and D6 catch a rail that the load pulls across ground.
- **Noise.** About 22 µV rms in 100 kHz, at most 0.35 mV p-p in 20 MHz by the estimate above.
- **Ripple rejection.** At least 50 dB to 2 MHz and about 30 dB at 10 MHz with 1 V of headroom, typical, at 150 mA. With the input links at 0 Ω the sheet adds nothing above that; the note on the sheet says a ferrite can be fitted there.
- **Load steps.** 1 to 150 mA at 1 A/µs on 10 µF alone: −45 mV and +30 mV on the positive rail, +45 mV and −35 mV on the negative, settled within 100 µs (Figs. 5-30, 5-31).

## Notes and names checked

| Text on the sheet | What the parts give | OK |
|---|---|---|
| Net name +5V0AMP | 5.037 V nominal | ✓ |
| Net name −5V0AMP | −5.022 V nominal | ✓ |
| "FB1 and FB2 are 0R links for now. Each is a 0402 position that takes a ferrite if the rails need more filtering." | FB1 and FB2 are ERJ-2GE0R00X, 0 Ω 0402 jumpers | ✓ A ferrite fitted there later must carry the 0.5 A short-circuit current and will resonate with the 10 µF input capacitors: check it then |
| Comment TPS7A3901DSCR on U4 | adjustable TPS7A39 in the DSC package (p.45) | ✓ |
| Comment PMEG2010AEBF on D3 to D6 | the datasheet and the library row are for PMEG2010AEB (SOD523), the same part | ✓ |
| R14, value 32k4 0.1 % 0603 | no LCSC number on the sheet or in the library (parts.csv) | PO-08 |

## Omit/DNP parts

| Part | Effect of leaving it out | OK |
|---|---|---|
| none on this sheet | | ✓ |

## Test access

- Both outputs can be measured at TP5 and TP6. Measure them with a load: with the board alone, the leakage of D3 and D4 can lift an unloaded rail above its set point (PO-01).
- The rail currents, which the accepted compromise asks to be measured at bring-up, can be taken by fitting a small shunt in place of FB1 and FB2: the input current is the load plus about 1.5 mA.
- The pre-rails and the enable level have no test point on this sheet; they can be reached on C18, C20 and R13.

## Watch-list items

| Item | Result |
|---|---|
| no rows for this sheet (the list is empty) | |

## Findings

| ID | Stage | Sheet | Part(s) | Type | Sev | Finding | Evidence | Proposed fix | Status | Decision | Commit |
|---|---|---|---|---|---|---|---|---|---|---|---|
| PO-01 | internal | Post-regulator | reverse-current diodes (D3, D4) | risk | B | D3 leaks about 0.15 mA backwards from VPOS_F into +5V0AMP whenever VPOS_F is the higher of the two. If VPOS_PRE is not at 0 V while PWR_ON is low, this alone is three times the 50 µA of R-11 at 25 °C (more when warm) and it leaves about 0.6 V on +5V0AMP, against POST-07. D4 does the same for any voltage on VNEG_PRE. Left for the comparison: what the two pre-rails are while PWR_ON is low. | PMEG2010AEB p.3: reverse current 0.17 mA typ, 0.6 mA max at 10 V, 25 °C; Fig. 2 (typical): 0.11 mA at 1 V and 0.17 mA at 4 V at 25 °C, 3.5 mA and 5.5 mA at 85 °C, so about 4 times more at 50 °C. pins.csv: D3 pin 1 (cathode) on VPOS_F, pin 2 (anode) on +5V0AMP. Off state: the current goes on through R14 + R15 (42.4 kΩ), D5 and, above about 0.6 V, U4's active discharge (TPS7A39 p.23). On state with 1 V across D3: up to 0.11 mA × 4.2 × 3.5 = 1.6 mA at 50 °C passes round the regulator, which cannot sink; the sheet's own load is 0.12 mA plus D5's leakage, so the board alone can read high | Only if the comparison finds VPOS_PRE or VNEG_PRE above 0 V while PWR_ON is low: replace D3 and D4 with PMEG6002EB,115 (library row "DIODE,Schottky,60V,200mA,SOD523", LCSC C426869, same SOD523 footprint and pinning, pin 1 cathode). What it gives, PMEG6002EB p.3: reverse current 2 µA typ, 10 µA max at 10 V, 25 °C; Fig. 2 (typical): 1.3 µA at 4 V at 25 °C and 90 µA at 85 °C, so about 8 µA at 50 °C. With VPOS_PRE at 4 V the sheet then draws 5 µA typ at 25 °C and 12 µA typ at 50 °C (U4's 3.75 µA included), against about 0.17 mA at 25 °C now. Scaled by the table's maximum over typical (5) and with U4's 6.5 µA maximum it is 13 µA at 25 °C and about 47 µA at 50 °C: the part does not guarantee R-11 on its own in that corner. The dead rail falls to 1.3 µA × 42.4 kΩ = 55 mV typ or less, and the 2 mA minimum load goes away (0.9 µA × 6 × 5 = 27 µA at 1 V, 50 °C, against 119 µA in R14 + R15). What it costs, p.3: forward voltage 0.26 V typ, 0.30 V max at 10 mA and 0.42 V typ, 0.47 V max at 100 mA, against 0.19 V and 0.29 V max now, so U4's limit of 0.3 V beyond its input (TPS7A39 p.5) is kept only up to about 10 mA of reverse current instead of about 100 mA; p.2: 0.2 A continuous, 2.5 A for 8 ms, against 1 A and 6 A now. D5 and D6 stay as they are: they need the low forward voltage. Otherwise no change. A pre-rail that is at 0 V when off cures it without either cost | open | | |
| PO-02 | internal | Post-regulator | positive feedback divider (R14, R15), ±5 V regulator (U4) | risk | C | The guaranteed minimum of +5V0AMP is 4.954 V, 6 mV below the 4.96 V of POST-01, once the tolerance of R14 and R15 is added to the regulator's own. Nominal is 5.037 V. | TPS7A39 p.7: VOUTP accuracy ±1.5 % over line, 1 to 150 mA, −40 to 125 °C. 1.188 V × (1 + 32.4/10) = 5.0371 V; × 0.985 = 4.9616 V. R14 −0.1 % and R15 +0.1 %: gain 4.2335 instead of 4.24 (−0.153 %): 4.9540 V. Tracking of an 0603 against an 0402 resistor is not included | R14 32.4 kΩ → 33.2 kΩ 0.1 % 0603 (RNCF0603BTE33K2, library row "RES,33k2,0.1%,0.1W,0603"): 5.132 V nominal, 5.047 to 5.220 V guaranteed. This lifts the top of the rail by 0.1 V, so the other boards' maximum supply must be checked first, and the new part needs an LCSC number (PO-08). Or accept: the shortfall is 0.12 % | open | | |
| PO-03 | internal | Post-regulator | negative feedback resistors (R16, R17), ±5 V regulator (U4) | risk | C | The guaranteed minimum magnitude of −5V0AMP is 4.861 V, 9 mV below the 4.87 V of POST-02, once the tolerance of R16 and R17 is added to the regulator's own. Nominal is −5.022 V. | TPS7A39 p.7: VOUTN accuracy ±3 % over line, 1 to 150 mA, −40 to 125 °C. 1.19 V × 42.2/10 = 5.0218 V; × 0.97 = 4.8711 V. R16 −0.1 % and R17 +0.1 %: ratio −0.2 %: 4.8614 V. Tracking of an 0603 against an 0402 resistor is not included | R16 42.2 kΩ → 43.2 kΩ 0.1 % 0603 (RNCF0603BTE43K2, library row "RES,43k2,0.1%,0.1W,0603"): 5.141 V nominal, 4.977 to 5.310 V guaranteed. This lifts the top of the rail by 0.12 V, so the other boards' maximum supply must be checked first. Or accept: the shortfall is 0.18 % | open | | |
| PO-04 | internal | Post-regulator | ±5 V regulator (U4), clamp diodes (D5, D6) | risk | C | A short held on an output keeps U4's junction above its 125 °C operating limit, and above its 150 °C absolute maximum for a part with a high current limit or when both rails are shorted. Survival "for any length of time" (POST-06) then rests on the thermal shutdown at 175 °C, which the datasheet does not rate for continuous use. With the rails shorted to each other one output is also held up to about 0.1 V past its ±0.3 V limit. | TPS7A39 p.7: current limit 200 / 330 / 500 mA positive, 200 / 300 / 500 mA negative; Fig. 5-46: flat down to 0 V, no foldback. p.5, p.6: junction 125 °C operating, 150 °C absolute; p.6: 44.4 °C/W; p.8: shutdown 175 °C, reset 160 °C. With VPOS_F = 5.75 V (the least the sheet needs) and 50 °C: 5.75 V × 0.33 A + 0.09 W = 1.98 W: 138 °C; × 0.5 A: 2.96 W: 181 °C, so it cycles in shutdown; both rails: 5.75 V × 0.63 A = 3.6 W. p.5: OUTP ≥ −0.3 V, OUTN ≤ +0.3 V; PMEG2010AEB p.3 and Fig. 1: 0.30 V typ at 300 mA, 25 °C, table maximum 0.29 V at 100 mA | No part change on this sheet. Comparison: check what VPOS_PRE and VNEG_PRE deliver into 0.5 A; a pre-regulator that limits or shuts down first takes the stress off U4. Bring-up: hold each short for 10 minutes at room temperature, log the case temperature and confirm that both rails return | open | | |
| PO-05 | internal | Post-regulator | enable divider (R12, R13), ±5 V regulator (U4) pin 2 | question | C | The enable pin is driven from PWR_ON and can sit above the regulator's input: with PWR_ON high and VPOS_F below 0.825 × PWR_ON − 0.3 V the pin is past its absolute maximum. That is the case if PWR_ON rises before the pre-rail, or the pre-rail collapses while PWR_ON stays high. R12 limits the current to 0.36 mA at 4.2 V. Was R12 meant as that limit, and what are the level and timing of PWR_ON against VPOS_PRE? | TPS7A39 p.4: "The enable voltage cannot exceed the input voltage (VEN ≤ VINP)"; p.5: EN maximum VINP + 0.3 V; the datasheet gives no current the pin may take beyond that. Open-circuit EN = PWR_ON × 47/57: 2.72 V at 3.3 V, 3.46 V at 4.2 V. Current (4.2 V − 0.6 V)/10 kΩ = 0.36 mA | None until the comparison shows whether the state exists. If it does and margin is wanted: R12 10 kΩ → 100 kΩ (library row "RES,100k,1%,0.063W,0402", RC0402FR-07100KL) and R13 47 kΩ → 475 kΩ (library row "RES,475k,1%,0.063W,0402", RMCF0402FT475K): same ratio 0.826, pin current at most 36 µA, on-level at PWR_ON 2.78 V instead of 2.69 V, off-level 0.38 V instead of 0.48 V | open | | |
| PO-06 | internal | Post-regulator | ±5 V regulator (U4) | note | D | The peak loads of POST-01 (186 mA) and POST-02 (155 mA) are above the regulator's 150 mA rating. This is the accepted compromise in the requirements. For the record: accuracy, load regulation, dropout and PSRR are specified or plotted only to 150 mA, so POST-01 from 150 to 186 mA and POST-02 from 150 to 155 mA can be shown only on the bench. | TPS7A39 p.6: output current 150 mA maximum; p.7: accuracy for 1 to 150 mA, current limit ≥ 200 mA at 90 % of the output voltage; Figs. 5-46, 5-47: typical limit 330 mA and 300 mA with a flat output before it; Figs. 5-50, 5-51: dropout plotted to 150 mA | None (accepted). Bring-up: measure +5V0AMP at 186 mA and −5V0AMP at 155 mA with the pre-rails at their lowest, and the rail currents with a shunt in place of FB1 and FB2 | open | | |
| PO-07 | internal | Post-regulator | ±5 V regulator (U4), soft-start capacitor (C22) | note | D | POST-05: the rails rise together but nothing makes them fall together. Rise: one reference ramp for both, 90 % after 18 ms (13 to 29 ms), inside 1.5 % after about 85 ms. Fall: both are released at the same instant, then each falls by its own load and capacitance plus an active discharge of 2.1 mA (positive) and 3.0 mA (negative) that stops near 0.6 V. | TPS7A39 p.24: common reference; p.6 note 3: tracking needs ≥ 4.7 nF, C22 is 100 nF; p.30 equation 5: 350 kΩ × 100 nF × ln(2.975/1.785) = 17.9 ms; Fig. 5-53: charging stops near 1.07 V, then 35 ms time constant; p.8: outputs start within ±40 µs, ≤ 300 mV apart; Figs. 5-54, 5-55: discharge current; p.23: discharge needs 0.6 V | None. Bring-up: record both rails at turn-on and turn-off with the other boards fitted. R-17 has no number yet (open question) | open | | |
| PO-08 | internal | Post-regulator | positive feedback resistor (R14) | note | D | R14 (32.4 kΩ 0.1 % 0603, RNCF0603BTE32K4) carries no LCSC number, on the sheet or in the library, so JLCPCB cannot assemble it from its own stock (R-18). | parts.csv, row R14: lcsc and lcsc_source empty; every other part of the sheet except the two test points has one | Give R14 an LCSC number, or the number of the 33.2 kΩ part if PO-02 is fixed, checked for stock first; else consign the part | open | | |

## Fixes made

| Finding | Change | Commit | Verified (netlist before/after) |
|---|---|---|---|
| none in the first pass | | | |

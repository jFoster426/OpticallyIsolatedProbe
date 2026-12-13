# TCA - BOM pass for JLC (review 2026-12-11_bfa5fe6, Gate B item F-015)

Done 2026-12-12 on the design at 88b5d1d: 181 placed parts, 70 library rows. Covers F-015 and the BOM parts of CA-10, CN-05, FE-F17, FE-F12 and the low-TCR question from F-001.

**How the numbers were found.** Every LCSC number here was read on its own lcsc.com or jlcpcb.com part page, which names the exact manufacturer part number (MPN). Stock is LCSC's figure on 2026-12-12. Every part checked is JLC "Extended" except C25105 (Basic).

LCSC's search pages build their results in the browser, so parts were found by web search, LCSC's alternatives lists and neighbouring part pages. "Not found" therefore means not found by those routes; it does not prove LCSC lacks the part. Check those in JLC's BOM tool.

**Done (ComponentLibrary 104e21a, experimental/300mhz-probe; no part number changed):**
- Filled the empty LCSC cell of 23 rows whose exact MPN LCSC lists. The commit message has the list.
- Corrected the NTE4153NT1G row: C383275 is LRC LSI1012XT1G; the onsemi part is C79836 (155 in stock). This row is shared with the power board's Q2, which is not fitted now.
- **Altium step for you:** the placed parts keep the parameters they were placed with, so the LCSC numbers reach the sheets only after **Tools » Update Parameters From Database** on the TCA project.

## Outcome (user decisions 2026-12-12)

The user decided:
- Substitutes: edit the shared library rows in place.
- LM7332: supply it to JLC.
- Parts with no LCSC source: supply them to JLC, and give R48 and the 953 Ω row real part numbers.
- J1: leads stay fitted, so no change (FE-F12 closed).

| Commit | What |
|---|---|
| ComponentLibrary 104e21a | 23 LCSC numbers filled; NTE4153NT1G row's LCSC corrected to C79836 |
| ComponentLibrary cc1c97b | 22 shared rows → in-stock like-for-like parts (sections A and B, all except C1) |
| ComponentLibrary 11e28b9 | 953 Ω → Panasonic ERJ-2RKF9530X (C2076894); 249 k → Yageo RC0402FR-07249KL (C163476); 3k32 → UniOhm 0402WGF3321TCE (C60075); 0.9 pF → Murata GJM0335C2AR90WB01D (same spec, DigiKey stock) |
| OpticallyIsolatedProbe 3933470 | C1 (Amp Bias) pointed at the existing 1 µF X5R 25 V row (CL05A105KA5NQNC, C52923). The shared X7R row is left alone so its name stays true |

**Altium step:** run **Tools » Update Parameters From Database** on the TCA project, so the placed parts carry the new part numbers and LCSC numbers. The netlist does not change.

**To supply to JLC** (DigiKey stock 2026-12-12; Mouser could not be read):

| Part | Per board | DigiKey |
|---|---|---|
| OPA817DTKR (U11, U12) | 2 | 330 |
| MCP4726A0T-E/CH (U3) | 1 | 22,506 |
| GJM0335C2AR90WB01D 0.9 pF (C38, C40) | 2 | 12,766 |
| SGC3S060NM trimmer (C39, C41) | 2 | 117 |
| Yageo RT0805BRD07909KL 909 k 0805 (R12, R47) | 2 | 1,925 (F-081, user's choice) |
| Yageo RT0805BRD07101KL 101 k 0805 (R48) | 1 | 2,467 (F-081, user's choice) |
| laser T13DA-RST2-A-I (D1), receiver IF D91B (D2) | 1 + 1 | hand-fitted (accepted) |

**Blocked: needs a design decision** (findings F-080, F-081):
- **LM7332MMX/NOPB (U2, U7, U9):** TI lists it as active, but it is out of stock. DigiKey is on backorder, with 3,500 expected 10 May 2027; LCSC has 0. So "supply it" is not possible now. The choices are:
  - TI's named replacement OPA2994IDGKR (stock to check);
  - OPA2197IDGKR (LCSC C2867268, 828 in stock), which is weaker: 10 MHz, 65 mA, and a capacitive-load limit that matters because U2B drives C8 (10 µF).

  Either way the Amp Bias, Digital Receiver and Calibration sheets need a re-check (sheet windows).
- **909 kΩ 0.1 % 0603 (R12, R47) and 101 kΩ 0.1 % 0603 (R48):** nothing is in stock at DigiKey or LCSC at any TCR.
  - Exact parts exist only at long lead times and high minimums: Yageo RT0603BRD07909KL 23 weeks, MOQ 5,000; KOA RN73R1JTTD1013B25 8 weeks, MOQ 5,000; TE CPF0603B909KE1 28 weeks.
  - Ways out, all Front End changes:
    - 0805 parts if stocked there (footprint change only);
    - series pairs of stocked 0.1 % values, e.g. 887 k + 22.1 k for 909 k, or 100 k + 1 k for 101 k;
    - 0.5 % parts. These are not recommended: the worst-case mismatch (about 1.4 %) exceeds R66's ±0.89 % trim range.

  R48 = 100 k + 1 k uses two rows that are already in stock (C122538, C852624).

## Status by row

OK = exact part, LCSC number in the library, in stock. The other statuses are explained in the sections below.

| Part (designators) | Library MPN | LCSC | Stock | Status |
|---|---|---|---|---|
| 0.9 pF top divider caps (C38, C40) | GRM0335C2AR90WA01J | C1517582 | 0 | consign |
| 100 nF decoupling (24 parts) | GRM155R71E104KE14J | C2168305 | 1,750 | OK (filled) |
| 100 nF relay decoupling (C49) | GRM155R71H104KE14D | C77020 | yes | OK |
| 100 pF compensation (C50, C51) | GCM1555C1H101JA16D | C126492 | 74,300 | OK (filled) |
| 10 nF (C80–C84, C87) | GCM155R71E103KA37D | C126526 | 37,100 | OK |
| 10 pF TIA feedback (C21) | TCC0402C0G100J500AT | C466222 | 1.06 M | OK (filled) |
| 10 µF 0603 bulk (C85, C86) | GRM188Z71A106KA73D | C2959727 | 86,295 | OK (filled) |
| 10 µF 1206 bulk (12 parts) | CL31A106MBHNNNE | C96600 | 10,175 | OK |
| 1 µF reference input bypass (C1) | GRM155Z71A105KE01D | C528974 | 0 | substitute (B) |
| 1 µF photodiode feed (C70) | CL05A105KA5NQNC | C52923 | 3.18 M | OK |
| 2–6 pF trimmers (C39, C41) | SGC3S060NM (EW Electronics) | none | – | consign (C) |
| bus headers (J2, J3) | HX PZ1.27-2x8P TP | C41376040 | 4,720 | OK |
| bus sockets (J4, J5) | PM127-2-08-S-4.3 | C3975134 | 1,630 | OK (filled) |
| U.FL taps (J6–J10) | U.FL-R-SMT-1(80) | C88374 | 360,615 | OK |
| input clamps (D4, D5) | BAV99LT1G | C82480 | 877,500 | OK (filled) |
| relay flyback (D3) | PMEG2010AEBF | C282563 | 6,185 | the number is PMEG2010AEB,115, the standard ordering code of the same part; exact PMEG2010AEBF is C552817 with 0 stock (B) |
| laser reverse clamp (D7) | PMEG6002EB-QX | none | – | substitute (B) |
| beads (L1, L3, L4, L6) | BLM15PX471SN1D | C333978 | 50,000 | OK (filled) |
| laser driver amp (U5) | LMH6703MF/NOPB | C2057299 | **5** | reel variant (B) |
| REF, TIA and calibration amps (U2, U7, U9) | LM7332MMX/NOPB | C1848183 | **0** | consign or replace (C) |
| comparator (U8) | LMV7239M7X/NOPB | C94766 | 3,616 | OK (filled) |
| bias DAC (U3) | MCP4726A0T-E/CH | C191581 | **0** | consign (C); the A1 version has a different address |
| calibration DAC (U10) | MCP4726A1T-E/CH | C623442 | 85 | OK (thin) |
| relay driver (Q1) | NTE4153NT1G | C79836 | 155 | OK (corrected) |
| difference amp (U6) | OPA695IDBVR | C138301 | 5,673 | OK (filled) |
| head followers (U11, U12) | OPA817DTKR | none | – | consign (C); no drop-in at LCSC |
| 3.0 V reference (U1) | REF3030AIDBZR | C38423 | 127,645 | OK (filled) |
| calibration relay (K1) | IM03GR | C2153100 | 782 | OK |
| laser NTC (RT1) | NCP18XH103F03RB | C13564 | 292,860 | OK (filled) |
| comp header (J11) | Würth 61300211121 | C2915055 | not shown | filled; check stock in JLC's tool |
| input header (J1) | Würth 61300311121 | C2915006 | not shown | filled; 25 mating cycles (FE-F12, D) |
| DC trimmer (R66) | Bourns TC33X-2-202E | C720647 | 3,185 | OK |
| laser (D1), receiver (D2) | T13DA-RST2-A-I, IF D91B | – | – | hand-fitted (accepted) |

**Resistors**

| Part (designators) | Library MPN | LCSC | Stock | Status |
|---|---|---|---|---|
| 10 Ω (R41) | ERJ-2RKF10R0X | C413044 | 155,300 | OK (filled) |
| 33 Ω (R70) | 0402WGF330JTCE | C25105 | 1.91 M | OK, Basic |
| 1 k 0.1 % (R1, R2, R17, R18, R19, R22) | RT0402BRE071KL | C513664 | 3,260 | filled; **±50 ppm/°C**, worse than assumed (A) |
| 1 k 1 % (R23, R30, R80–R85) | CRCW04021K00FKED | C71623 | 342,200 | OK |
| 1k5 1 % (R33) | RC0402FR-071K5L | C114759 | 2.77 M | OK (filled) |
| 3k16 0.1 % (R39) | RT0402BRD073K16L | C852759 | 17,650 | OK (filled) |
| 499 Ω 0.1 % (R15, R51) | RT0402BRD07499RL | C852807 | 41,250 | OK (filled) |
| 562 Ω 1 % (R35, R36) | RMCF0402FT562R | C4089908 | 8,100 | OK (filled) |
| 330 Ω 1 % (R64) | RC0402FR-07330RL | C105875 | 4.28 M | OK (filled) |
| 10 k 1 % (R31, R65) | CRCW040210K0FKED | C71617 | 1.22 M | OK |
| 953 Ω 1 % (R55–R58) | RC0402FR-07953RL | C327322 | **0** (JLC 7) | substitute to find, or consign (C) |
| 22R1 0.1 % 0603 (R46, R49) | RNCF0603BTE22R1 | C2492347 | **0** | substitute (A), Yageo has 80 |
| 100 Ω 1 % (R71) | RMCF0402FT100R | C106232 | 14.76 M | the number is Yageo RC0402FR-07100RL (exact RMCF part C237740 has 0 stock) (B) |
| 10 k 0.1 % (nine parts) | RNCF0402BTE10K0 | C190095 | 1.86 M | the number is Yageo RT0402BRD0710KL (exact RNCF part C346559 has 0 stock) (A) |
| other RNCF 0.1 % rows | see A | none | – | substitute (A) |
| 1 % / 5 % Stackpole rows | see B | none | – | substitute (B) |
| 909 k 0.1 % 0603 (R12, R47) | RNCF0603BTE909K | none | – | consign (C) |
| 101 k 0.1 % 0603 (R48) | ERA-3AEB1013V | **MPN does not exist** | – | new part needed (C) |
| 249 k 1 % (R14), 3k32 1 % (R20) | RMCF0402FT249K, RMCF0402FT3K32 | not found | – | check JLC's tool for Yageo RC0402FR-07249KL / -073K32L, else consign (C) |

## A. 0.1 % resistors: like-for-like Yageo RT, ±25 ppm/°C (needs your OK: part numbers)

The library's Stackpole RNCF 0.1 % parts are ±25 ppm/°C: the "E" in RNCF0402BT**E**… is the TCR code (RNCF datasheet, How to Order, p.10). LCSC stocks almost none of them. Yageo RT…B**R**D… is the same tolerance and TCR: the D after the packing letter R means ±25 ppm (Yageo RT datasheet v16, p.2).

| Row | Designators | Proposed MPN | LCSC | Stock |
|---|---|---|---|---|
| RES,100R,0.1%,0.063W,0402 | R45 | RT0402BRD07100RL | C705627 | 165,850 |
| RES,100k,0.1%,0.1W,0603 | R13 | RT0603BRD07100KL | C122538 | 728,260 |
| RES,10k,0.1%,0.1W,0603 | R38 | RT0603BRD0710KL | C95204 | 396,740 |
| RES,10k,0.1%,0.063W,0402 | R3 R5 R8 R24 R52 R60 R61 R63 R90 | RT0402BRD0710KL (the row's C190095 already is this part) | C190095 | 1.86 M |
| RES,10k2,0.1%,0.063W,0402 | R25 | RT0402BRD0710K2L | C852479 | 12,120 |
| RES,22R1,0.1%,0.1W,0603 | R46 R49 | RT0603BRD0722R1L | C861237 | 80 |
| RES,249R,0.1%,0.063W,0402 | R34 R50 | RT0402BRD07249RL | C852662 | 13,050 |
| RES,33k2,0.1%,0.063W,0402 | R62 | RT0402BRD0733K2L | C852727 | 39,250 |
| RES,3k4,0.1%,0.063W,0402 | R27 | RT0402BRD073K4L | C852765 | 800 |
| RES,49R9,0.1%,0.1W,0603 | R16 | RT0603BRD0749R9L | C861434 | 11,900 |
| RES,4k99,0.1%,0.063W,0402 | R7 | RT0402BRD074K99L | C852823 | 39,400 |
| RES,5k11,0.1%,0.063W,0402 | R29 | RT0402BRD075K11L | C852855 | 3,650 |
| RES,1k,0.1%,0.063W,0402 | R1 R2 R17 R18 R19 R22 | **RT0402BRD071KL** (±25 ppm, from RT0402BRE071KL ±50 ppm) | C852624 | 534,050 |

**The 1 k row matters for drift.** The REF inverter's resistors (R1, R2) are on that row; so are the OFFSET divider (R17–R19) and R22. The Amp Bias black box assumed ±25 ppm/°C. At ±50 ppm, REF's worst-case drift at its zero rises from 22.5 to 30 mV.

**Low-TCR question (F-001, R-07a).** R-07a allows ±6 mV at OUT for Front End plus REF drift, between user zeros. U6's own worst-case drift is 5.7 mV, so no resistor choice meets R-07a worst case.
- REF at ±25 ppm: 22.5 mV worst. At ±10 ppm: 9 mV worst. A matched array: 2–3 mV.
- The typical figure is met at ±25 ppm: REF about 1–3 mV, U6 about 1 mV.

Recommendation: ±25 ppm everywhere (this table) and no low-TCR parts. Read R-07a as a typical figure, or repeat the user zero when the temperature moves.

## B. Other substitutes (needs your OK: part numbers)

| Row | Designators | Now | Proposed | LCSC | Stock | Difference |
|---|---|---|---|---|---|---|
| RES,10k,5%,0.063W,0402 | R26 R28 | RMCF0402JT10K0 | RC0402JR-0710KL | C60489 | 20.4 M | none (5 %, ±100 ppm) |
| RES,1k,5%,0.063W,0402 | R32 | RMCF0402JT1K00 | RC0402JR-071KL | C105637 | 16.6 M | none |
| RES,221R,1%,0.1W,0603 | R10 R53 | RMCF0603FT221R | RC0603FR-07221RL | C163427 | 2,500 | none (1 %, ±100 ppm) |
| RES,34k8,1%,0.063W,0402 | R11 | RMCF0402FT34K8 | CRCW040234K8FKED | C2076772 | 27,600 | none |
| RES,402R,1%,0.1W,0603 | R9 R54 | RMCF0603FT402R | RC0603FR-07402RL | C185331 | 14,900 | none |
| RES,100R,1%,0.063W,0402 | R71 | RMCF0402FT100R | RC0402FR-07100RL (= the row's C106232) | C106232 | 14.76 M | none |
| CAP,Cer,1uF,10%,10V,X7R,0402 | C1 | GRM155Z71A105KE01D | CL05A105KA5NQNC (the C70 row) | C52923 | 3.18 M | X5R 25 V instead of X7R 10 V; fine as REF3030 input bypass |
| LMH6703MF | U5 | LMH6703MF/NOPB | LMH6703MFX/NOPB | C2877604 | 3,521 | same part, 3,000-piece reel |
| DIODE,Schottky,60V,200mA,SOD523 | D7 | PMEG6002EB-QX | PMEG6002EB,115 | C426869 | 5,883 | same Nexperia part without the AEC-Q101 grade |
| DIODE,Schottky,20V,1A,SOD523 | D3 | PMEG2010AEBF | PMEG2010AEB,115 (= the row's C282563) | C282563 | 6,185 | ordering code only |

## C. No LCSC source: supply them to JLC, or redesign

| Part (designators, qty per board) | MPN | Notes |
|---|---|---|
| head followers (U11, U12; 2) | OPA817DTKR | no drop-in at LCSC; distributors stock it (Mouser ≈ 2,700) |
| REF, TIA and calibration amps (U2, U7, U9; 3) | LM7332MMX/NOPB | 0 at LCSC; TI names OPA2994IDGKR as the replacement (0 at LCSC today). OPA2197IDGKR (C2867268, 828) is in stock but weaker (10 MHz, 65 mA, no unlimited capacitive-load claim; U2B drives 10 µF), so it would need the Amp Bias, Digital Receiver and Calibration sheets re-checked |
| bias DAC (U3; 1) | MCP4726A0T-E/CH | 0 at LCSC |
| 0.9 pF caps (C38, C40; 2) | GRM0335C2AR90WA01J | 0 at LCSC |
| trimmers (C39, C41; 2) | SGC3S060NM | EW Electronics, so FE-F17's maker question is settled: the library is right. Not at LCSC. SEHWA STC3MA06-T1 (C22468120, 7,398) has the same listed specs, but its land pattern is not yet compared with EWELECTRONICS_SGC3S |
| 909 k 0.1 % 0603 (R12, R47; 2) | RNCF0603BTE909K | not found at LCSC at any TCR |
| 101 k 0.1 % 0603 (R48; 1) | ERA-3AEB1013V | **no such MPN** (101 k is E192; Panasonic does not list it). Real parts, all 0 at LCSC: KOA RN73R1JTTD1013B25 (C2508137, ±25 ppm), KOA RN73H1JTTD1013B25 (C4027009), Vishay M55342E12B101BRT0. The library row needs a real MPN |
| 953 Ω 1 % (R55–R58; 4) | RC0402FR-07953RL | 0 at LCSC (JLC 7); another 953 Ω 1 % 0402 to find |
| 249 k 1 % (R14), 3k32 1 % (R20) | RMCF0402FT… | check JLC's tool for the Yageo RC0402FR-07… parts first |

JLC can place these from parts you send ("consigned") or buy through its global sourcing.

## D. J1 mating cycles (FE-F12)

Both Würth headers are rated 25 mating cycles. If probe leads are plugged and unplugged at J1 in use, Samtec TSW-103-07-G-S (C3335811, 3,300 in stock) is rated 1,000 cycles with Samtec's SSW socket (TSW/SSW product spec Rev B, EIA-364-09C). It is the same 0.1" single-row footprint; check the pin length against the mating lead. If the leads stay fitted, no change.

## E. Alternates for the divider resistors (F-081), 2026-12-12

From public LCSC and DigiKey product pages, read 2026-12-12. Each part was seen on its own page.

**Single parts.** LCSC has no 909 kΩ or 101 kΩ 0.1 % part in stock in any size (0603, 0805, 1206; about 40 part numbers checked). DigiKey has these 0805 and 1206 parts:

| Value | Part | Size | TCR | Rating | DigiKey | Stock |
|---|---|---|---|---|---|---|
| 909 k | Yageo RT0805BRD07909KL | 0805 | ±25 ppm/°C | 150 V | YAG1992CT-ND | 1,925 |
| 909 k | Cal-Chip RN10B9093CT5-25 | 0805 | ±25 | – | 4713-RN10B9093CT5-25CT-ND | 4,833 |
| 909 k | TE RQ73C2B909KBTD | 1206 | ±10 | – | A140836CT-ND | 1,682 |
| 909 k | Panasonic ERA-8AEB9093V | 1206 | ±25 | 150 V | P909KBCCT-ND | 950 |
| 101 k | Yageo RT0805BRD07101KL | 0805 | ±25 | – | 13-RT0805BRD07101KLCT-ND | 2,467 |

**Series pairs from LCSC stock (0603, 0.1 %, ±25 ppm/°C).**
- **909 k = 887 k + 22.1 k** (909.1 k, +0.011 %): RESI PTFR0603B887KP9 (C2849090, 2,790, 100 V) plus Yageo RT0603BRD0722K1L (C723484, 4,260). The 887 k drops about 40 V of the 45 V at most, inside its rating.
- **101 k = 100 k + 1 k**: the existing rows RT0603BRD07100KL (C122538) and RT0402BRD071KL (C852624).
- Put the small part at the divider-node end, so the extra node's pad capacitance adds to the bottom leg, where the trimmer absorbs it, and not to the input. C38/C40 then span both parts.

**The two routes:**

| | 0805 singles from DigiKey | 0603 pairs from LCSC |
|---|---|---|
| Parts | R12, R47, R48 change footprint 0603 → 0805 | 3 more parts (one per resistor) |
| Sourcing | 3 more parts sent to JLC, with the OPA817, DAC, 0.9 pF and trimmers | JLC buys everything for these |
| HF | 0805 adds ≈ 0.05–0.1 pF across the top resistor; the bottom trim covers it (2.3–4.7 pF needed against 2.2–6.0 pF) | a mid-node with ≈ 0.1–0.2 pF of pad, at the divider end; absorbed by the trim |
| Drawing | value and footprint change, netlist the same | new parts and nets on the Front End (a sheet window should check) |

**Decision (user, 2026-12-12): 0805 parts from DigiKey.** Library rows RES,909k,0.1%,0.125W,0805 and RES,101k,0.1%,0.125W,0805 are in ComponentLibrary e930e1e. R12, R47 and R48 are re-pointed in 6f466cf: same values, footprint RESC2012X07N, netlist unchanged.

## F. Replacement options for the LM7332 (F-080), 2026-12-12: options only, nothing changed

Needs, from the black boxes. All non-inverting inputs sit at COM (mid-supply), so rail-to-rail input is not needed.
- **U2B** drives REF straight into C8 (10 µF), ±3 V at up to ±9 mA. This relies on the LM7332's "unlimited capacitive load".
- **U7A** is a 4.8 MHz TIA (3k32 ∥ 10 pF, photodiode ≤ 11 pF). Its output must reach about 4.0 V on a 4.75 V rail.
- **U9** has two DC stages, the output through 100 Ω (short-circuit capable).
- All: ±5 V supplies, offset ≤ about 4 mV.

Datasheet pages and stock read 2026-12-12; the datasheets are in the session scratch.

| Part | Package | GBW | Vos max | IB max | Capacitive load | Supply / amp | LCSC | DigiKey |
|---|---|---|---|---|---|---|---|---|
| OPA2994IDGKR (TI's named LM7332 replacement) | VSSOP-8, same pinout | 24 MHz | 2.3 mV | 1.5 µA | unlimited; 50° phase margin at 10 µF (p1, p8, p15) | ≈ LM7332 | C22399234: 0 | 0, 2,500 due 13 May 2027 |
| **OPA2994IDR** | **SOIC-8**, same pinout | 24 MHz | 2.3 mV | 1.5 µA | unlimited | ≈ LM7332 | **C22453788: 2,617** | **1,705** |
| OPA2156IDGKR | VSSOP-8 | 20 MHz | 0.2 mV | 80 pA | plotted to 1 nF only | **4.4 mA** (LM7332 1.35) | C2867809: 2,329 | 2,343 |
| LM8272MMX/NOPB | VSSOP-8 | 11 MHz (table) | 5 mV | 2 µA | unlimited | – | C133246: 96 | 0 (MM obsolete) |
| OPA2197IDGKR | VSSOP-8 | 10 MHz | 0.1 mV | 20 pA | 1 nF | – | C2867268: 828 | 3,724 |
| LM7322MM/NOPB | VSSOP-8 | 24 MHz | 5 mV | 2 µA | unlimited | – | C181483: 0 | 0 (obsolete) |

Others checked and set aside:
- OPA2992: 10.6 MHz, 220 pF.
- OPA2810: 35 pF, no DigiKey stock.
- TLV9152: 4.5 MHz, not at LCSC.
- ADA4084-2: −24/+17 mA, no stock.
- LT1498: SOIC only, 10 nF, no stock.
- TSB712: 100 pF, not stocked.

**Options:**
1. **OPA2994IDR (SOIC-8) for U2, U7 and U9.** Electrically the same as today's LM7332 (TI's current LM7332 datasheet carries the same figures), and in stock at LCSC, so JLC buys it with nothing to supply. The cost is a footprint change VSSOP-8 → SOIC-8 on three parts (about 6 × 4.9 mm instead of 3 × 4.9 mm) and re-placing them at Update PCB. No circuit change, so no sheet re-check beyond the footprint.
2. **OPA2156IDGKR (VSSOP-8) for all three.** In stock, same footprint. Better for the TIA (pA bias current) and the calibration source (0.2 mV).
   - U2B would need a circuit change: an isolation resistor, with feedback taken from the C8 side and a small capacitor from the output to −IN.
   - It draws +6 mA per package, about +18 mA on each ±5 V rail. That would take −5V0AMP from 117 to about 135 mA against the regulator's 150 mA (F-002).
3. **OPA2156 for U7 and U9, LM8272MMX for U2 unchanged** (unlimited capacitive load). LM8272 has 5 mV offset, only 96 at LCSC, and is rated −40 to 85 °C. About +12 mA per rail.
4. **Wait for OPA2994IDGKR** (13 May 2027): the true drop-in, with no change at all.

**Decision (user, 2026-12-12): option 1.** U2, U7 and U9 are now OPA2994IDR (ComponentLibrary dc07977, TCA 8bd2100). JLC buys them from LCSC (C22453788), so they are not on the supply list. The datasheet is filed as reviews/datasheets OPA2994IDR (SBOSAF2D). At Update PCB the three footprints change from VSSOP-8 to SOIC-8, so U2, U7 and U9 need re-placing.

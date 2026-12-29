# ProbePower review: record of the sheet gate

> **Who may read this.** The user and the coordinator window of this review. **A sheet agent and the comparison agent do not open this file.** It holds every sheet's findings side by side and the coordinator's remarks across sheets, which the method keeps from them until the comparison's own step 3.

Written on 2026-12-28. Until then the state of the sheet gate existed only in the conversation log of the coordinator window, which is not in git. This file puts it on record: what was presented to the user on 2026-12-17, what was asked, what has been decided, what the sheet agents reported beyond their documents, and what has changed in the repo since.

**What stays the record.** Each finding's full row (evidence, arithmetic, the exact fix) is in its sheet's `1-internal.md`, and that table is where a decision is written. This file is a snapshot of the gate. It is not updated when decisions are made.

**Sources.** The coordinator window's conversation of 2026-12-17, the seven sheet agents' reports in it, the documents in this folder, and git. Nothing here comes from notes about the design.

## 1. Where the review stands (2026-12-28)

| Stage | State |
|---|---|
| Prep, Gate A, requirements | Done. Commit 6701191. |
| Sheet reviews, first pass | Done for all seven sheets on 2026-12-17. Commits e5c0c54 and 4aa0b91. |
| **Sheet gate** | **Open.** The 44 findings were presented to the user on 2026-12-17. No finding has a decision. Eight questions to the user are unanswered (section 3). |
| Sheet fixes | Not started. No design file has been changed by this review. |
| Comparison, Gate B, close | Not started. |

The findings: no A, 6 B, 24 C, 14 D. Every Status is `open` and every Decision cell is empty.

All of this is committed on `experimental/300mhz-probe` and pushed.

## 2. What the user has decided so far

None of these is a decision on a finding.

| Date | Decision |
|---|---|
| 2026-12-16 | The sheet agents and everything after them are started from a clean window opened on an empty folder, so that no agent sees saved notes about this board. |
| 2026-12-17 | The board and this review move from the private repo into this repo (see "Move into the team repo" in [review.md](review.md)). Pushed the same evening. |
| 2026-12-17 | The board folder `ProbePower/` is also on `main`. The review stays on `experimental/300mhz-probe`. |
| 2026-12-17 | Every fix this review makes to the board is applied to `main` too, so that the two copies of `ProbePower/` stay identical. |

The coordinator's working rule from that evening: review work and fixes are committed locally and pushed only when the user says so.

## 3. Questions waiting for the user

The coordinator asked these with the findings on 2026-12-17. None has been answered.

1. **BA-03: is the cell cut-off (R-12) meant at the cell or at VBAT?**
   VBAT sits 33 to 124 mV below the cell at typical load, because the PTC fuse (F1) and the reverse-protection FET (Q1) add 0.080 to 0.225 Ω. The R-12 window is ±45 mV.
   - (a) Define R-12 and the CMN.VBAT1 reading at VBAT: wording only, no design change. The agent recommends this. The coordinator would reword R-12 before the comparison.
   - (b) A sense net from the cell: a new port, so it waits for Gate B.
   - (c) A lower-resistance fuse (0ZCG0200FF2C): helps in part.
   - LK-01 (the supervisor's cut-off window at VBAT) is decided with it.
2. **BA-04: does "safe for a bare cell" (BAT-03) include a tripped fuse draining the cell?**
   A tripped PTC fuse (F1) still draws 0.22 to 0.33 A until a bare cell is empty, about 12 h. Accept, or add a cell-protection stage (new parts, none in the library).
3. **US-03: is the VBUS design limit 5.25 V or 5.5 V?**
   The requirements say 4.4 to 5.25 V; a Type-C host may hold 5.5 V. If 5.5 V: `requirements.md` (Interfaces) changes and the 3V3 sheet is checked at that level.
4. **CO-01: does the board sit at the end of the stack or in the middle?**
   The sheet has one connector per bus. End board: three notes on the Connectors sheet are corrected. Mid-stack: two sockets (J3, J4) are added, and the finding is then severity B.
5. **CO-06: are the 0402 tap resistors (R24 to R45) intended?**
   They are the parts fitted or left out by hand, against "hand-reworkable where a choice exists" (R-19). 0402 keeps the stub short. The alternative is the 0603 library row and 22 larger footprints.
6. **TV-06: is the output filter capacitor (C33) fitted or not?**
   It is marked "DNP" by free text only, so the BOM fits it. The agent recommends fitted.
7. **PR-01: which replacement for the rectifiers (D1, D2)?**
   - PMEG4010CEH,115 (SOD-123F, LCSC C193342): full leakage data, needs a new library row and a footprint change on the PCB.
   - TECH PUBLIC B5819WT (SOD-523, LCSC C5310950): keeps the footprint, leakage data at 25 °C only.
8. **Library branch: does this board follow the component library's `main` or `experimental/300mhz-probe`?**
   This is finding F-001. It decides which row a part swap takes: the 60 V diode row is PMEG6002EB,115 on the experimental branch and PMEG6002EB-Q on `main`.

Two offers are also open:

- **A verify pass.** One more agent run that recalculates the six B findings from the sources alone. The coordinator named PR-01 as the one it is most useful for, because a footprint change hangs on it. Not run.
- **How the sheets get edited.** The coordinator proposed editing from outside Altium with the toolkit, one sheet at a time, each fix in its own commit. The alternative is the user making each change in Altium.

The user can also answer "as suggested", with any changes: the coordinator's suggestion for each finding is in section 4.

## 4. The findings and the coordinator's suggestions

Each entry is the sheet agent's own one-line version of its finding, from its report of 2026-12-17. The full row is in the sheet's `1-internal.md`. Commit IDs are this repo's.

- **Suggested** is the coordinator's suggestion of 2026-12-17. It is not a decision: every decision is the user's.
- **fix now** means changed on the sheet before the comparison. **Gate B** means the finding stays open and the comparison sees the sheet as it is. A finding whose fix changes an interface always waits for Gate B.
- **Decision:** none yet, for all 44.

### Overview

| ID | Sev | Sheet | Type | Part(s) | Suggested |
|---|---|---|---|---|---|
| PR-01 | B | Pre-regulator | risk | inverter rectifier (D2), boost rectifier (D1) | fix now; the user chooses the part (question 7) |
| TV-01 | B | 3V3 | bug | USB blocking diode (D7) | fix now with PMEG6002EB, if a few microamps counts as "none" |
| US-01 | B | USB | bug | USB ESD clamp array (U5) pins 3 and 4; CC pull-downs (R18, R19); USB-C receptacle (J5) pins A5, B5 | fix now |
| PO-01 | B | Post-regulator | risk | reverse-current diodes (D3, D4) | Gate B |
| BA-03 | B | Battery | question | PTC fuse (F1), reverse-protection FET (Q1) | the user's answer (question 1); if (a), R-12 is reworded before the comparison |
| CO-02 | B | Connectors | question | digital bus header (J1) pin 4, port CMN.GPIO1 | Gate B: removing the port is an interface change |
| BA-01 | C | Battery | risk | PTC fuse (F1) | Gate B |
| BA-02 | C | Battery | risk | reverse-protection FET (Q1), PTC fuse (F1) | accept, with the bring-up check |
| BA-04 | C | Battery | question | PTC fuse (F1) | the user's answer (question 2) |
| BA-05 | C | Battery | note | positive cell clip (BT1) | accept: mechanics are out of scope |
| LK-01 | C | Latch and Lockout | risk | supervisor supply filter (R4, C5), 3.0 V cell supervisor (U2) | Gate B, with BA-03 |
| LK-02 | C | Latch and Lockout | question | battery-sense divider (R2, R3), power latch (U1) pin 5 | Gate B |
| LK-03 | C | Latch and Lockout | risk | power latch (U1) pin 1, bus-button link (R23) | fix now (text only) |
| LK-05 | C | Latch and Lockout | risk | kill series resistor (R5), kill transistor (Q2) | fix now, by the coordinator (the file is outside the sheet) |
| PR-02 | C | Pre-regulator | note | dual converter (U3) pin 7 (BSW), boost inductor (L1), boost rectifier (D1), positive feedback divider (R8, R9) | Gate B |
| PR-03 | C | Pre-regulator | risk | control-supply filter resistor (R7), filter capacitor (C6), dual converter (U3) pins 4 to 6 | Gate B |
| PR-04 | C | Pre-regulator | question | boost inductor (L1), inverter inductor (L2) | accept for the first build |
| PR-05 | C | Pre-regulator | question | negative feedback divider (R10, R11) | Gate B |
| PO-02 | C | Post-regulator | risk | positive feedback divider (R14, R15), ±5 V regulator (U4) | Gate B: the other boards' maximum supply decides |
| PO-03 | C | Post-regulator | risk | negative feedback resistors (R16, R17), ±5 V regulator (U4) | Gate B |
| PO-04 | C | Post-regulator | risk | ±5 V regulator (U4), clamp diodes (D5, D6) | Gate B |
| PO-05 | C | Post-regulator | question | enable divider (R12, R13), ±5 V regulator (U4) pin 2 | Gate B |
| US-02 | C | USB | risk | VBUS bypass capacitor (C27); USB-C receptacle (J5) VBUS pins | Gate B |
| US-03 | C | USB | question | USB-C receptacle (J5) VBUS pins | the user's answer (question 3) |
| TV-02 | C | 3V3 | risk | USB input resistor (R20) | Gate B, with US-02 |
| TV-03 | C | 3V3 | risk | cell ideal diode (U6), converter input capacitor (C29) | Gate B, with TV-02 |
| TV-04 | C | 3V3 | risk | 3.3 V buck-boost converter (U7), output filter link (FB3) | accept, with the bench check |
| CO-01 | C | Connectors | question | digital bus header (J1), power and analog bus header (J2) | the user's answer (question 4) |
| CO-03 | C | Connectors | risk | taps on CMN.AMP_EN (R28/J10), I2C (R29/J11, R30/J12), USB (R33/J15, R35/J17), CMN.VBAT1 (R42/J24), CMN.GPIO1 (R27/J9), analog pins (R39/J21, R41/J23, R43/J25, R44/J26, R45/J27) | fix now (text only) |
| CO-04 | C | Connectors | note | rail taps (R37/J19, R38/J20, R40/J22) | fix now (text only) |
| LK-04 | D | Latch and Lockout | bug | firmware power-off option: kill series resistor (R5, not fitted), gate pull-down (R6), kill transistor (Q2) | Gate B, with CO-02 |
| PR-06 | D | Pre-regulator | bug | positive feedback divider lower resistor (R9), inverter compensation capacitor (C17) | Gate B, with F-003 |
| PO-06 | D | Post-regulator | note | ±5 V regulator (U4) | accept |
| PO-07 | D | Post-regulator | note | ±5 V regulator (U4), soft-start capacitor (C22) | Gate B: R-17 has no number yet |
| PO-08 | D | Post-regulator | note | positive feedback resistor (R14) | Gate B, with PO-02 |
| US-04 | D | USB | bug | CC2 pull-down (R19); USB-C receptacle (J5) pin B5 | fix now; it comes with US-01 |
| US-05 | D | USB | note | USB-C receptacle (J5); CC pull-downs (R18, R19) | Gate B, with F-001 |
| US-06 | D | USB | note | USB-C receptacle (J5) | accept; check stock before ordering |
| TV-05 | D | 3V3 | bug | bus link (R21) | fix now (text only) |
| TV-06 | D | 3V3 | question | output filter capacitor (C33) | the user's answer (question 6); the agent recommends fitted |
| TV-07 | D | 3V3 | note | cell ideal diode (U6) | accept |
| TV-08 | D | 3V3 | note | converter inductor (L3) | Gate B, with the library items |
| CO-05 | D | Connectors | bug | tap resistors (R24 to R45) | Gate B: it is F-001 again |
| CO-06 | D | Connectors | question | tap resistors (R24 to R45) | the user's answer (question 5) |

### Severity B: misses a requirement (6)

#### PR-01 · Pre-regulator · risk

- **Part(s):** inverter rectifier (D2), boost rectifier (D1)
- **Finding:** The PMEG2010AEB rectifiers leak so much when warm (0.17 mA typ / 0.6 mA max at 10 V and 25 °C, 17 mA typ at 85 °C) that D2 has no thermally stable point at 50 °C on a standard footprint (400 K/W), and none at any load with a part at the leakage limit; D1 is at the edge. Runaway destroys the diode and loses VNEG_PRE.
- **Proposed fix:** Replace D1 and D2 with a low-leakage 40 V Schottky. Preferred: Nexperia PMEG4010CEH,115 (SOD-123F, LCSC C193342, 1.1 µA typ at 10 V); needs a library row and a footprint change. Same footprint: TECH PUBLIC B5819WT (SOD-523, LCSC C5310950, 40 µA max at 40 V), no leakage-vs-temperature curve in its datasheet.
- **Changes an interface:** no
- **Coordinator's check of the evidence:** Holds. PMEG2010AEB leaks 0.17 mA typical and 0.6 mA maximum at 10 V and 25 °C, and about 17 mA at 85 °C (datasheet p.3). At 50 °C ambient on a standard footprint (400 K/W) the inverter rectifier (D2) has no stable temperature. On better copper (200 K/W) a typical part holds, but one at the leakage limit does not. The coordinator re-derived the stability limits and got the same numbers.
- **Suggested:** fix now; the user chooses the part (question 7)
- **Full row:** [Pre-regulator/1-internal.md](Pre-regulator/1-internal.md)

#### TV-01 · 3V3 · bug

- **Part(s):** USB blocking diode (D7)
- **Finding:** With the head on from the cell and VBUS not driven, D7 leaks about 0.14 mA (25 °C) to 0.7 mA typ, about 2.4 mA worst (50 °C) from the cell into VBUS, and an unloaded VBUS pin sits near the cell voltage; V33-03 asks for none (PMEG2010AEB p.3 table and Fig. 2).
- **Proposed fix:** Replace D7 by PMEG6002EB,115 (library row "DIODE,Schottky,60V,200mA,SOD523", LCSC C426869, same footprint): about 100 times less leakage, 0.2 V more drop, 0.2 A rating against 0.12 A. Alternative for a guaranteed 5.5 µA: a second MAX40200AUK+T with 1 µF in place of D7 (new part and placement).
- **Changes an interface:** no (the VBUS black-box row changes)
- **Coordinator's check of the evidence:** Holds. The same diode type; the figures are from the PMEG2010AEB p.3 table and Fig. 2.
- **Suggested:** fix now with PMEG6002EB, if a few microamps counts as "none"
- **Full row:** [3V3/1-internal.md](3V3/1-internal.md)

#### US-01 · USB · bug

- **Part(s):** USB ESD clamp array (U5) pins 3 and 4; CC pull-downs (R18, R19); USB-C receptacle (J5) pins A5, B5
- **Finding:** CC1 and CC2 have no ESD protection although USB-02 requires it: each goes only to its 5.11 kΩ pull-down, while two channels of the clamp array are unconnected.
- **Proposed fix:** Wire U5 pin 3 to CC1 and U5 pin 4 to the CC2 wire, delete the two no-ERC markers. No new part.
- **Changes an interface:** no
- **Coordinator's check of the evidence:** Holds. In the pin table each CC line goes only to its pull-down (R18, R19), and the ESD clamp array (U5) pins 3 and 4 are unconnected.
- **Suggested:** fix now
- **Full row:** [USB/1-internal.md](USB/1-internal.md)

#### PO-01 · Post-regulator · risk

- **Part(s):** reverse-current diodes (D3, D4)
- **Finding:** D3 (PMEG2010AEB) leaks about 0.15 mA typ at 25 °C, about 4 times more at 50 °C, from VPOS_F into +5V0AMP. If VPOS_PRE is not at 0 V while PWR_ON is low, that alone is 3 times R-11's 50 µA and leaves about 0.6 V on +5V0AMP (POST-07). D4 does the same for VNEG_PRE. Left for the comparison: what the pre-rails are while PWR_ON is low.
- **Proposed fix:** Only if a pre-rail is live when off: D3 and D4 to PMEG6002EB,115 (library row "DIODE,Schottky,60V,200mA,SOD523", LCSC C426869, same footprint), after its leakage and forward voltage are read from its datasheet (see Blocked). D5 and D6 stay.
- **Proposed fix, completed:** Filled in later the same day from the PMEG6002EB datasheet (p.2, p.3, Fig. 1, Fig. 2). Leakage: 2 µA typical, 10 µA maximum at 10 V and 25 °C. With a live 4 V pre-rail the sheet's off-state draw becomes 5 µA typical at 25 °C and 12 µA typical at 50 °C (worst case about 47 µA at 50 °C, nearly all of R-11's 50 µA), against about 0.17 mA now. The dead rail sits at 55 mV typical or less, against about 0.6 V now, and the 2 mA minimum load goes away. The cost: forward voltage 0.30 V maximum at 10 mA and 0.47 V at 100 mA, against 0.19 V and 0.29 V, so the ±5 V regulator's (U4) limit of 0.3 V beyond its input is kept only to about 10 mA of reverse current instead of about 100 mA; rated 0.2 A against 1 A. A pre-rail at 0 V when off cures the finding without either cost.
- **Changes an interface:** no
- **Coordinator's check of the evidence:** Holds. The same diode type again. It matters only if a pre-regulated rail is live while the head is off.
- **Suggested:** Gate B
- **Full row:** [Post-regulator/1-internal.md](Post-regulator/1-internal.md)

#### BA-03 · Battery · question

- **Part(s):** PTC fuse (F1), reverse-protection FET (Q1)
- **Finding:** VBAT is the only net carrying the cell voltage off the sheet and sits 33 to 124 mV below the cell at typical load (0.080 to 0.225 Ω in series), so a cut-off sensing VBAT misses R-12's ±45 mV window if R-12 is meant at the cell, and CMN.VBAT1 reads low by the same.
- **Proposed fix:** Gate B: (a) define R-12 and the CMN.VBAT1 reading at VBAT, wording only (recommended); (b) a sense net from BAT_P; (c) partly, F1 to 0ZCG0200FF2C.
- **Changes an interface:** (a) and (c) no; (b) yes, a new port from BAT_P
- **Coordinator's check of the evidence:** Holds. VBAT is the only net that carries the cell voltage off the sheet; the series resistance of the PTC fuse (F1) and the reverse-protection FET (Q1) is 0.080 to 0.225 Ω.
- **Suggested:** the user's answer (question 1); if (a), R-12 is reworded before the comparison
- **Full row:** [Battery/1-internal.md](Battery/1-internal.md)

#### CO-02 · Connectors · question

- **Part(s):** digital bus header (J1) pin 4, port CMN.GPIO1
- **Finding:** CMN.GPIO1 leaves the sheet through an output port to Latch and Lockout, while the requirements say this board does not use the net and no board but the TCA may load or drive it.
- **Proposed fix:** Comparison stage reads what Latch and Lockout connects there. If nothing may be there: remove the port on Connectors and its counterpart, leaving J1 pin 4 on its tap resistor (R27) only; if wanted: correct the J1 table under Interfaces.
- **Changes an interface:** yes (removes a port)
- **Coordinator's check of the evidence:** Holds. The requirements say this board does not use the net and no board but the TCA may load it. On Latch and Lockout the net ends at the unfitted kill resistor (R5).
- **Suggested:** Gate B: removing the port is an interface change
- **Full row:** [Connectors/1-internal.md](Connectors/1-internal.md)

### Severity C: works only nominally, or hard to test or rework (24)

#### BA-01 · Battery · risk

- **Part(s):** PTC fuse (F1)
- **Finding:** F1 holds only 1.155 A at 50 °C at the part (1.035 A at 60 °C); with a 3.0 V cell and all rails at peak (2.046 W out) that needs at least 65 % converter efficiency (72 % at 60 °C), so BAT-02 has no margin shown.
- **Proposed fix:** Only if the comparison's sum of VBAT loads at a 3.0 V cell exceeds about 0.92 A: F1 to 0ZCG0200FF2C (same series and pads, 2.0 A hold, 0.020 to 0.070 Ω). Needs a new library row; LCSC stock not checked; makes BA-02 worse.
- **Changes an interface:** no
- **Suggested:** Gate B
- **Full row:** [Battery/1-internal.md](Battery/1-internal.md)

#### BA-02 · Battery · risk

- **Part(s):** reverse-protection FET (Q1), PTC fuse (F1)
- **Finding:** A short on VBAT removes Q1's gate drive, so 15 to 28 A flows in its body diode at 3 to 4 times its single-pulse limit until F1 trips; Q1 is likely destroyed, and if it fails shorted a reversed cell is no longer blocked. Q1 is also over its limit from about 3 A up with gate drive intact.
- **Proposed fix:** No fitting part in the library. Keep Q1, accept, and add a bring-up step: after any VBAT short, fit a cell reversed and check the VBAT test point (TP1) stays within 0.1 V of GND. A surviving FET would be a new power-package part chosen with the user.
- **Changes an interface:** no
- **Suggested:** accept, with the bring-up check
- **Full row:** [Battery/1-internal.md](Battery/1-internal.md)

#### BA-04 · Battery · question

- **Part(s):** PTC fuse (F1)
- **Finding:** F1 limits a VBAT short but never disconnects: tripped it draws 0.22 to 0.33 A until a bare cell is empty (about 12 h), and overloads below 3.0 to 3.5 A are not interrupted. Does "safe for a bare cell" (BAT-03) include deep discharge?
- **Proposed fix:** User decides: accept (a VBAT short is a board fault; R-12 guards normal use), or add a cell-protection stage on this sheet (new parts, none in the library).
- **Changes an interface:** no
- **Suggested:** the user's answer (question 2)
- **Full row:** [Battery/1-internal.md](Battery/1-internal.md)

#### BA-05 · Battery · note

- **Part(s):** positive cell clip (BT1)
- **Finding:** The positive clip grips the cell's body, which is the negative terminal under the sleeve; a worn sleeve shorts the cell ahead of F1. Mechanics are out of scope; recorded because bare cells are the normal case.
- **Proposed fix:** Nothing on the schematic; a mechanical check of the clip on the sleeve, or an insulating ring at that end.
- **Changes an interface:** no
- **Suggested:** accept: mechanics are out of scope
- **Full row:** [Battery/1-internal.md](Battery/1-internal.md)

#### LK-01 · Latch and Lockout · risk

- **Part(s):** supervisor supply filter (R4, C5), 3.0 V cell supervisor (U2)
- **Finding:** Cut-off at this sheet's VBAT pin is 2.956 to 3.054 V (3.003 typ), 9 mV above LL-03's 3.045 V maximum, because the supervisor's supply current and leakages drop 1 to 9 mV across R4 (10 kΩ); release is 3.031 to 3.179 V against "3.1 V"; the cell-to-VBAT drop adds to both.
- **Proposed fix:** No part change: accept, and read LL-03 at VBAT as 2.956 to 3.054 V. If 3.045 V must hold: R4 10 kΩ to 1 kΩ (library row "RES,1k,1%,0.063W,0402", Vishay CRCW04021K00FKED, C71623), which shortens the filter from 10 ms to 1 ms.
- **Changes an interface:** no
- **Suggested:** Gate B, with BA-03
- **Full row:** [Latch and Lockout/1-internal.md](Latch%20and%20Lockout/1-internal.md)

#### LK-02 · Latch and Lockout · question

- **Part(s):** battery-sense divider (R2, R3), power latch (U1) pin 5
- **Finding:** The divider is fed from the latch output PWR_ON, not from VBAT: ratio 0.4995 typ, 0.4877 to 0.5063 guaranteed (latch output resistance up to 2.5 kΩ), and every µA other sheets draw from PWR_ON lowers CMN.VBAT1 by 0.1 mV typ, 1.25 mV max; source resistance 50 kΩ. LL-04's accuracy is still open, so it cannot be passed or failed.
- **Proposed fix:** None until the accuracy is set at Gate B. Then (a) one gain calibration point in firmware, or (b) R2 and R3 to 100 kΩ 0.1 % (library row "RES,100k,0.1%,0.063W,0402", YAGEO RT0402BRD07100KL, C852472); the output-resistance term stays.
- **Changes an interface:** no (values only; black-box row CMN.VBAT1 would follow)
- **Suggested:** Gate B
- **Full row:** [Latch and Lockout/1-internal.md](Latch%20and%20Lockout/1-internal.md)

#### LK-03 · Latch and Lockout · risk

- **Part(s):** power latch (U1) pin 1, bus-button link (R23)
- **Finding:** CMN.AMP_EN idles at the cell voltage (up to 4.2 V, above the 3.3 V logic rail) through the latch's 32 to 100 kΩ pull-up, also with the head off. Both buttons work only if the rest of the line, on all boards, is at least 250 kΩ to ground with no path to a 3.3 V pin. 5.8 kΩ or less reads as a held press, which includes a 50 Ω scope on the line's test tap. A DC path drains up to 131 µA with the head off (R-11 is 50 µA).
- **Proposed fix:** No part change. Add to the note under the power latch (U1): "The bus line idles at the cell voltage (up to 4.2 V) through 32 to 100 k. Only the button may be on it: less than 250 k to ground, or any 3.3 V pin, stops both buttons." Comparison checks the Connectors tap and the sibling boards against the black-box limits.
- **Changes an interface:** no
- **Suggested:** fix now (text only)
- **Full row:** [Latch and Lockout/1-internal.md](Latch%20and%20Lockout/1-internal.md)

#### LK-05 · Latch and Lockout · risk

- **Part(s):** kill series resistor (R5), kill transistor (Q2)
- **Finding:** library/LCSC_parts.csv disagrees with the sheet: it lists R5 as a fitted 1 kΩ (its state in the sheet's earlier commit d225bc6) while the sheet has R5 as Omit, and it gives Q2 as LRC LSI1012XT1G (C383275, "check the datasheet") while the library row gives the onsemi part (C79836). An order made from that table fits R5 and arms the kill circuit of LK-04.
- **Proposed fix:** Before any order, correct library/LCSC_parts.csv: take R5 out of the 1 kΩ row; for Q2 enter C79836 (onsemi NTE4153NT1G, 120 at LCSC on 2026-12-17), or keep C383275 only after the LRC datasheet is fetched and its pinout and leakage checked. No sheet change.
- **Changes an interface:** no (the file is outside this sheet's folder, so it is the coordinator's to change)
- **Suggested:** fix now, by the coordinator (the file is outside the sheet)
- **Full row:** [Latch and Lockout/1-internal.md](Latch%20and%20Lockout/1-internal.md)

#### PR-02 · Pre-regulator · note

- **Part(s):** dual converter (U3) pin 7 (BSW), boost inductor (L1), boost rectifier (D1), positive feedback divider (R8, R9)
- **Finding:** VPOS_PRE is never off: with PWR_ON low it sits at VBAT minus a diode drop (2.9 to 4.2 V), because BSW is left open. The sheet then draws up to 10 µA from the cell (20 % of R-11) and keeps the Post-regulator's positive input powered. At cell insertion VPOS_PRE can ring up to 8.1 V and hold.
- **Proposed fix:** For the comparison to settle against R-11 and the Post-regulator. If not acceptable: add P-FET DMG2305UX-7 (library row "MOSFET,P Ch,20V,4.2A,SOT23", LCSC C150470) between VBAT and L1, gate to BSW.
- **Changes an interface:** no (the VPOS_PRE and VBAT black-box rows would change)
- **Suggested:** Gate B
- **Full row:** [Pre-regulator/1-internal.md](Pre-regulator/1-internal.md)

#### PR-03 · Pre-regulator · risk

- **Part(s):** control-supply filter resistor (R7), filter capacitor (C6), dual converter (U3) pins 4 to 6
- **Finding:** The datasheet (p.16) asks for a ferrite bead instead of the 100 Ω filter resistor when the input edge is 275 mV/µs or faster; a bare cell pressed into its clips is such an edge unless the supply path is above about 0.76 Ω. The drop across R7 with power-save off is also not specified, and it comes off the margin to the 2.7 V minimum.
- **Proposed fix:** Replace R7 with Murata BLM18KG101TN1 (0603; library row and footprint change). Or keep R7 if the comparison shows the VBAT edge is slower, and measure the drop across R7 at bring-up.
- **Changes an interface:** no
- **Suggested:** Gate B
- **Full row:** [Pre-regulator/1-internal.md](Pre-regulator/1-internal.md)

#### PR-04 · Pre-regulator · question

- **Part(s):** boost inductor (L1), inverter inductor (L2)
- **Finding:** 3.3 µH is the lowest value the IC is optimized for and is 2.64 µH at tolerance. Ripple current is 85 to 290 % of the average (20 % advised), and the inverter sits on the continuous/discontinuous boundary at the typical load. The 4.7 µH part of the same series would saturate (1.9 A) below the 2.2 A switch current limit.
- **Proposed fix:** No change before the first build; measure ripple at the test points (TP3, TP4) and on the ±5 V rails. If too high, fit CKNR4018Z-4R7MC (same footprint, new library row).
- **Changes an interface:** no
- **Suggested:** accept for the first build
- **Full row:** [Pre-regulator/1-internal.md](Pre-regulator/1-internal.md)

#### PR-05 · Pre-regulator · question

- **Part(s):** negative feedback divider (R10, R11)
- **Finding:** Neither resistor has an LCSC source on the sheet or in the library (R-18). Their 0.1 % tolerance buys little against the IC's own ±3.4 % on VNEG_PRE.
- **Proposed fix:** Designer's choice: (a) consign or source globally; (b) stocked 1 % parts, R10 = CRCW040286K6FKED (C843908), R11 = RC0402FR-07422KL (C477738), which lowers the smallest VNEG_PRE magnitude from 5.67 V to 5.54 V.
- **Changes an interface:** no
- **Suggested:** Gate B
- **Full row:** [Pre-regulator/1-internal.md](Pre-regulator/1-internal.md)

#### PO-02 · Post-regulator · risk

- **Part(s):** positive feedback divider (R14, R15), ±5 V regulator (U4)
- **Finding:** Guaranteed minimum of +5V0AMP is 4.954 V, 6 mV below POST-01's 4.96 V, once the 0.1 % resistor tolerance is added to U4's ±1.5 %. Nominal is 5.037 V.
- **Proposed fix:** R14 32.4 kΩ to 33.2 kΩ 0.1 % 0603 (RNCF0603BTE33K2, library row exists): 5.132 V nominal, 5.047 to 5.220 V. Check the other boards' maximum supply first. Or accept (0.12 % short).
- **Changes an interface:** no (the rail's value rises about 0.1 V)
- **Suggested:** Gate B: the other boards' maximum supply decides
- **Full row:** [Post-regulator/1-internal.md](Post-regulator/1-internal.md)

#### PO-03 · Post-regulator · risk

- **Part(s):** negative feedback resistors (R16, R17), ±5 V regulator (U4)
- **Finding:** Guaranteed minimum magnitude of −5V0AMP is 4.861 V, 9 mV below POST-02's 4.87 V, once the resistor tolerance is added to U4's ±3 %. Nominal is −5.022 V.
- **Proposed fix:** R16 42.2 kΩ to 43.2 kΩ 0.1 % 0603 (RNCF0603BTE43K2, library row exists): 5.141 V nominal, 4.977 to 5.310 V. Check the other boards' maximum supply first. Or accept (0.18 % short).
- **Changes an interface:** no (the rail's value rises about 0.12 V)
- **Suggested:** Gate B
- **Full row:** [Post-regulator/1-internal.md](Post-regulator/1-internal.md)

#### PO-04 · Post-regulator · risk

- **Part(s):** ±5 V regulator (U4), clamp diodes (D5, D6)
- **Finding:** A held output short keeps U4's junction above its 125 °C operating limit: 138 °C typ at 50 °C ambient with a 5.75 V input, and into the 175 °C thermal shutdown for a high-limit part or with both rails shorted. POST-06 "any length of time" then rests on thermal shutdown above the 150 °C absolute maximum. With the rails shorted to each other, one output is also held up to about 0.1 V past its ±0.3 V limit.
- **Proposed fix:** No part change here. Comparison: what the pre-rails deliver into 0.5 A. Bring-up: hold each short 10 minutes and confirm recovery.
- **Changes an interface:** no
- **Suggested:** Gate B
- **Full row:** [Post-regulator/1-internal.md](Post-regulator/1-internal.md)

#### PO-05 · Post-regulator · question

- **Part(s):** enable divider (R12, R13), ±5 V regulator (U4) pin 2
- **Finding:** The enable pin can sit above the regulator's input (limit VINP + 0.3 V) when PWR_ON is high and VPOS_F is low: PWR_ON up before the pre-rail, or pre-rail collapsed. R12 limits the current to 0.36 mA; the datasheet gives no allowed current. Was R12 meant as that limit, and what are PWR_ON's level and timing against VPOS_PRE?
- **Proposed fix:** None until the comparison shows the state exists. If margin is wanted: R12 to 100 kΩ (RC0402FR-07100KL) and R13 to 475 kΩ (RMCF0402FT475K), both library rows: same ratio, at most 36 µA.
- **Changes an interface:** no (PWR_ON's load would go from 57 kΩ to 575 kΩ)
- **Suggested:** Gate B
- **Full row:** [Post-regulator/1-internal.md](Post-regulator/1-internal.md)

#### US-02 · USB · risk

- **Part(s):** VBUS bypass capacitor (C27); USB-C receptacle (J5) VBUS pins
- **Finding:** VBUS leaves the sheet with only 100 nF: no clamp, damping or bulk. Hot-plug can ring it toward 2 × V (bound 10.5 V at 5.25 V; estimate 8.8 to 9.6 V on C27 alone), ESD lifts it 12 V per 8 kV, and 100 nF is a tenth of USB 2.0's 1 µF minimum. All left to the VBUS consumer.
- **Proposed fix:** No change now; settle at the comparison from the 3V3 sheet's VBUS capacitance and absolute maximum. If a clamp at J5 is wanted: Littelfuse SMF6.0A, VBUS to GND (not in the library, datasheet not in the store).
- **Changes an interface:** no (the remedy may lie on the 3V3 sheet)
- **Suggested:** Gate B
- **Full row:** [USB/1-internal.md](USB/1-internal.md)

#### US-03 · USB · question

- **Part(s):** USB-C receptacle (J5) VBUS pins
- **Finding:** Requirements give VBUS as 4.4 to 5.25 V; the sheet passes it on unchanged and a Type-C host may hold 5.5 V. Is 5.25 V the intended design limit?
- **Proposed fix:** No sheet change. User confirms 5.25 V, or requirements.md (Interfaces) becomes 5.5 V and the 3V3 sheet is checked there.
- **Changes an interface:** no
- **Suggested:** the user's answer (question 3)
- **Full row:** [USB/1-internal.md](USB/1-internal.md)

#### TV-02 · 3V3 · risk

- **Part(s):** USB input resistor (R20)
- **Finding:** R20 is a 63 mW 0402: 30 mW in normal use, but 9.8 W for 21 µs at every plug-in, up to 1.1 W for about 1 ms when plugged in with the head on from a low cell, and 2.3 to 3.4 W for as long as a +3V3 overload (not a dead short) lasts on USB. Its pulse rating is not in the pack.
- **Proposed fix:** Replace R20 by 2.2 Ω 5 % 1206 anti-surge, 0.5 W or more, e.g. Panasonic ERJ-P08J2R2V (new library row; stock not checked). Covers the pulses and loads to about 0.4 A; a sustained larger overload on USB stays uncovered (a short is safe as it is).
- **Changes an interface:** no (R20 is this sheet's own part on VBUS)
- **Suggested:** Gate B, with US-02
- **Full row:** [3V3/1-internal.md](3V3/1-internal.md)

#### TV-03 · 3V3 · risk

- **Part(s):** cell ideal diode (U6), converter input capacitor (C29)
- **Finding:** When USB is pulled with the head on, C29 alone holds U7's input above its 1.8 V lockout for 53 to 70 µs at a 3.0 V cell and 100 mA; U6's turn-on is about 65 µs typ with no maximum, so +3V3 can drop out briefly near the end of the cell's charge.
- **Proposed fix:** Add a second 10 µF 50 V X5R 1206 (library row "CAP,Cer,10uF,50VDC,X5R,1206") on V3V3_IN beside C29 (hold-up 106 to 140 µs); do it together with TV-02, since it doubles R20's plug-in pulse. Bench check either way.
- **Changes an interface:** no
- **Suggested:** Gate B, with TV-02
- **Full row:** [3V3/1-internal.md](3V3/1-internal.md)

#### TV-04 · 3V3 · risk

- **Part(s):** 3.3 V buck-boost converter (U7), output filter link (FB3)
- **Finding:** +3V3 accuracy and ripple rest on data the datasheet does not guarantee: no tolerance row for the fixed 3.3 V version (with ±1 % assumed: 3.224 to 3.366 V, 24 mV inside V33-01), and ripple 0.7 to 4.6 mV calculated, 5 to 8 mV in the datasheet pictures, against 10 mV.
- **Proposed fix:** No sheet change. Measure at TP10 at bring-up (cell 3.0, 3.3, 3.5, 4.2 V; USB 4.4, 5.25 V; 0 and 100 mA). Any ferrite later fitted at FB3 must be at most 0.2 Ω, because U7 senses before it.
- **Changes an interface:** no
- **Suggested:** accept, with the bench check
- **Full row:** [3V3/1-internal.md](3V3/1-internal.md)

#### CO-01 · Connectors · question

- **Part(s):** digital bus header (J1), power and analog bus header (J2)
- **Finding:** The sheet's notes describe a header plus a socket per bus (J3, J4) that pass the unused pins through, but the sheet has one connector per bus and no other sheet is on the 14 unused bus nets; as drawn the board can only sit at an end of the stack (severity B if it is meant to sit mid-stack).
- **Proposed fix:** End board: text only, change the three notes to "J1 header: digital bus.", "J2 header: power and analog bus.", "Pins with a name but no port are not used on this board; they end at their test tap." Mid-stack: add two sockets, library row "CONN,Rcpt,2x8 Pin,1.27mm,SMD" (HCTL PM127-2-08-S-4.3, LCSC C3975134), as J3 and J4.
- **Changes an interface:** no
- **Suggested:** the user's answer (question 4)
- **Full row:** [Connectors/1-internal.md](Connectors/1-internal.md)

#### CO-03 · Connectors · risk

- **Part(s):** taps on CMN.AMP_EN (R28/J10), I2C (R29/J11, R30/J12), USB (R33/J15, R35/J17), CMN.VBAT1 (R42/J24), CMN.GPIO1 (R27/J9), analog pins (R39/J21, R41/J23, R43/J25, R44/J26, R45/J27)
- **Finding:** A tap with a 50 Ω input loads its net with 1003 Ω: on CMN.AMP_EN that equals the button press (1 kΩ to ground), on I2C no legal pull-up holds a high (1.68 V at best against 2.31 V), on USB D+ idle falls to about 1.3 V, and VBAT1, GPIO1 and the analog pins are loaded.
- **Proposed fix:** Text only: add under the tap note that a 50 ohm input is for rails and push-pull outputs, and that AMP_EN, I2C4, USB, VBAT1, AN0-AN3, ADC1_SPR and GPIO1 need a 1 Mohm input (1:1, about 1.4 MHz with 1 m of cable). Exact wording is in the row.
- **Changes an interface:** no
- **Suggested:** fix now (text only)
- **Full row:** [Connectors/1-internal.md](Connectors/1-internal.md)

#### CO-04 · Connectors · note

- **Part(s):** rail taps (R37/J19, R38/J20, R40/J22)
- **Finding:** The rail taps cannot show the ripple limits: 1 mV p-p (R-06) is 50 µV p-p at the scope and 10 mV p-p (R-09) is 0.5 mV p-p, on 0.25 V DC; a smaller resistor is ruled out by 0402 power (R ≥ 403 Ω with the tap shorted).
- **Proposed fix:** Text only: add to the tap note "Rail taps show level and sequencing, not ripple: 1 mV on the rail is 50 uV at the scope. Measure ripple at the bus pins, 1:1 and AC-coupled."
- **Changes an interface:** no
- **Suggested:** fix now (text only)
- **Full row:** [Connectors/1-internal.md](Connectors/1-internal.md)

### Severity D: documentation or naming (14)

#### LK-04 · Latch and Lockout · bug

- **Part(s):** firmware power-off option: kill series resistor (R5, not fitted), gate pull-down (R6), kill transistor (Q2)
- **Finding:** The note "Dashed = optional firmware power-off. Without it, leave MR (pin 4) open" matches nothing: no line on the sheet is dashed, R5 alone is Omit, R6 and Q2 are fitted. The option cannot be used anyway: CMN.GPIO1 is the TCA's 1 kHz output (LL-05), so fitting R5 would switch the head off as soon as that line goes high.
- **Proposed fix:** Replace the note by: "Firmware power-off is not used: CMN.GPIO1 carries the TCA's 1 kHz compensation output (LL-05). Never fit R5. Q2 is held off by R6, and MR (U2 pin 4) is pulled up inside U2."
- **Changes an interface:** no for the note; yes if R5, R6, Q2 and the CMN.GPIO1 port are removed instead (Gate B)
- **Suggested:** Gate B, with CO-02
- **Full row:** [Latch and Lockout/1-internal.md](Latch%20and%20Lockout/1-internal.md)

#### PR-06 · Pre-regulator · bug

- **Part(s):** positive feedback divider lower resistor (R9), inverter compensation capacitor (C17)
- **Finding:** Two LCSC numbers point to a different part than the part number beside them: R9 is named as the 25 ppm/K RT0402BRD07100KL but carries C136979, which is the 50 ppm/K RT0402BRE07100KL; C17 is named as a TDK part but C1518204 is Murata GRM1555C1H472JE01D. Electrically harmless.
- **Proposed fix:** Library, not the sheet: R9's row to C852472; C17's row to the Murata part number.
- **Changes an interface:** no
- **Suggested:** Gate B, with F-003
- **Full row:** [Pre-regulator/1-internal.md](Pre-regulator/1-internal.md)

#### PO-06 · Post-regulator · note

- **Part(s):** ±5 V regulator (U4)
- **Finding:** Peak loads (186 mA, 155 mA) are above the 150 mA rating: the accepted compromise. Recorded: accuracy, dropout and PSRR are specified only to 150 mA, so POST-01 and POST-02 above that can be shown only on the bench.
- **Proposed fix:** None. Bring-up: measure the rails at peak load with the pre-rails at their lowest; a shunt in place of FB1 and FB2 gives the rail currents.
- **Changes an interface:** no
- **Suggested:** accept
- **Full row:** [Post-regulator/1-internal.md](Post-regulator/1-internal.md)

#### PO-07 · Post-regulator · note

- **Part(s):** ±5 V regulator (U4), soft-start capacitor (C22)
- **Finding:** POST-05: the rails rise together (one ramp: 90 % at 18 ms, inside 1.5 % at about 85 ms), but nothing makes them fall together. They are released at the same instant, then each falls by its own load plus 2.1 mA (positive) or 3.0 mA (negative) of active discharge that stops near 0.6 V.
- **Proposed fix:** None. Bring-up capture at turn-on and turn-off. R-17 has no number yet.
- **Changes an interface:** no
- **Suggested:** Gate B: R-17 has no number yet
- **Full row:** [Post-regulator/1-internal.md](Post-regulator/1-internal.md)

#### PO-08 · Post-regulator · note

- **Part(s):** positive feedback resistor (R14)
- **Finding:** R14 (32.4 kΩ 0.1 % 0603) has no LCSC number on the sheet or in the library (R-18).
- **Proposed fix:** Give it an LCSC number, or that of the 33.2 kΩ part if PO-02 is fixed; else consign.
- **Changes an interface:** no
- **Suggested:** Gate B, with PO-02
- **Full row:** [Post-regulator/1-internal.md](Post-regulator/1-internal.md)

#### US-04 · USB · bug

- **Part(s):** CC2 pull-down (R19); USB-C receptacle (J5) pin B5
- **Finding:** Net label CC2 sits 20 units past the end of its wire, so the net is unnamed (NetJ5_B5 on the PCB). Electrically fine.
- **Proposed fix:** Move the label to (240, 490); fixed for free if US-01 extends that wire to U5 pin 4.
- **Changes an interface:** no (local net renamed)
- **Suggested:** fix now; it comes with US-01
- **Full row:** [USB/1-internal.md](USB/1-internal.md)

#### US-05 · USB · note

- **Part(s):** USB-C receptacle (J5); CC pull-downs (R18, R19)
- **Finding:** The placed parts carry no LCSC number; only the library rows do (C5143397, C274895).
- **Proposed fix:** Update From Libraries, parameters only, for J5, R18, R19.
- **Changes an interface:** no
- **Suggested:** Gate B, with F-001
- **Full row:** [USB/1-internal.md](USB/1-internal.md)

#### US-06 · USB · note

- **Part(s):** USB-C receptacle (J5)
- **Finding:** library/LCSC_parts.csv notes C5143397 as out of stock when checked; not rechecked here.
- **Proposed fix:** No sheet change. Check stock before ordering; else global sourcing or consign (DigiKey 2073-USB4110-GF-A-1-ND).
- **Changes an interface:** no
- **Suggested:** accept; check stock before ordering
- **Full row:** [USB/1-internal.md](USB/1-internal.md)

#### TV-05 · 3V3 · bug

- **Part(s):** bus link (R21)
- **Finding:** The note "Fit R21 only once ProbeControl takes 3.3 V from bus pin 12" is out of date: +3V3 is on J2 pin 10 and ProbeControl has no 3.3 V supply of its own, so R21 must be fitted.
- **Proposed fix:** Reword the note (text given in the row).
- **Changes an interface:** no
- **Suggested:** fix now (text only)
- **Full row:** [3V3/1-internal.md](3V3/1-internal.md)

#### TV-06 · 3V3 · question

- **Part(s):** output filter capacitor (C33)
- **Finding:** C33 is marked "DNP" only by a free text and the note; it is an ordinary placed part with no Omit value and no variant, so the BOM fits it. Both ways work electrically.
- **Proposed fix:** Recommended: keep it fitted, delete the "DNP" text, reword the note. To leave it out it needs a new library row "CAP,Omit,1206".
- **Changes an interface:** no
- **Suggested:** the user's answer (question 6); the agent recommends fitted
- **Full row:** [3V3/1-internal.md](3V3/1-internal.md)

#### TV-07 · 3V3 · note

- **Part(s):** cell ideal diode (U6)
- **Finding:** VBUS into the cell is not an absolute block either: up to 1.5 µA steady (5.5 µA onto the VBAT net with no cell), and up to 0.72 A for 0.1 to 1.6 ms when USB is plugged in while the head is on.
- **Proposed fix:** None; recorded so V33-03 is decided knowingly.
- **Changes an interface:** no
- **Suggested:** accept
- **Full row:** [3V3/1-internal.md](3V3/1-internal.md)

#### TV-08 · 3V3 · note

- **Part(s):** converter inductor (L3)
- **Finding:** L3's comment says "2.7A" and "60mOhm max"; 2.7 A is saturation, the rated current is 1.44 A, and 60 mΩ is ±20 %. Nothing wrong on this sheet (0.38 A peak).
- **Proposed fix:** Correct the library description when the library is next edited.
- **Changes an interface:** no
- **Suggested:** Gate B, with the library items
- **Full row:** [3V3/1-internal.md](3V3/1-internal.md)

#### CO-05 · Connectors · bug

- **Part(s):** tap resistors (R24 to R45)
- **Finding:** The 22 placed resistors name YAGEO RC0402FR-07953RL with no LCSC number, while their library row and C2076894 are Panasonic ERJ-2RKF9530X (LCSC page read 2026-12-17: ERJ2RKF9530X, 30,700 in stock).
- **Proposed fix:** Update R24 to R45 from library row "RES,953R,1%,0.063W,0402": Panasonic Electronic Components, ERJ-2RKF9530X, Vendor 1 = LCSC, C2076894. Same value and footprint; changes the part number on the sheet, so it needs the user's explicit yes.
- **Changes an interface:** no
- **Suggested:** Gate B: it is F-001 again
- **Full row:** [Connectors/1-internal.md](Connectors/1-internal.md)

#### CO-06 · Connectors · question

- **Part(s):** tap resistors (R24 to R45)
- **Finding:** The tap resistors are 0402, the parts the note expects to be fitted or left out by hand, against R-19 (hand-reworkable where a choice exists); 0402 keeps the stub at the 1.27 mm pin short. Is 0402 intended?
- **Proposed fix:** None if intended. Otherwise library row "RES,953R,1%,0.1W,0603" (Stackpole RMCF0603FT953R), which has no LCSC number yet, plus 22 larger footprints on the PCB.
- **Changes an interface:** no
- **Suggested:** the user's answer (question 5)
- **Full row:** [Connectors/1-internal.md](Connectors/1-internal.md)

## 5. What the coordinator pointed out with the findings

- **One diode type on three sheets.** PR-01, PO-01 and TV-01 came from three agents that did not see each other, and all three concern the reverse leakage of PMEG2010AEB. The Post-regulator's clamp diodes (D5, D6) need its low forward voltage and stay.
- **PO-01 is expected to become real.** It matters only if a pre-regulated rail is live while the head is off. The Pre-regulator's own review says its positive rail is not at 0 V when off (PR-02). This is the coordinator's remark across two sheets; the comparison settles it.
- **Part swaps depend on the library branch** (question 8). Neither PR-01 replacement has a library row on either branch, so PR-01 needs a new row whichever part is chosen.
- **TV-01 and TV-02 together.** If both are approved, the 0.2 A diode becomes the weakest part of the USB path in a +3V3 overload above about 0.2 A. The TV-01 row says so.
- **US-04 comes free with US-01:** extending the CC2 wire to the ESD clamp array (U5) pin 4 puts the label back on its net.
- **LK-05 is not a sheet change.** It corrects `ProbePower/library/LCSC_parts.csv`, which is outside every sheet's folder, so the coordinator makes it, not a sheet agent.
- **The plan on a yes.** The sheet agents edit the USB, Latch and Lockout, 3V3 and Connectors sheets from outside Altium for the fix-now items, one sheet at a time, one finding per commit, on both branches. The coordinator corrects the LCSC table for LK-05.

## 6. How the sheet stage was run

**The window.** The coordinator ran in a clean window opened on an empty folder. All seven agents reported that no saved notes about the design were in their context.

**The agents.** Seven fresh general-purpose agents, started in one message on 2026-12-17 with the skill's fixed launch prompt and nothing added.

| Sheet | Finding prefix | Findings (A / B / C / D) |
|---|---|---|
| Battery | BA | 0 / 1 / 4 / 0 |
| Latch and Lockout | LK | 0 / 0 / 4 / 1 |
| Pre-regulator | PR | 0 / 1 / 4 / 1 |
| Post-regulator | PO | 0 / 1 / 4 / 3 |
| USB | US | 0 / 1 / 2 / 3 |
| 3V3 | TV | 0 / 1 / 3 / 4 |
| Connectors | CO | 0 / 1 / 3 / 2 |

The agents were started with the private repo's paths. An agent continued or started now needs this repo's: review folder `reviews/ProbePower/2026-12-16_a72bcf4`, sheets at `ProbePower/Altium/<Sheet>.SchDoc`. The prefixes stay as they are.

**What happened, in order (all on 2026-12-17).**

1. Connectors, USB, Latch and Lockout and Battery reported.
2. A usage limit cut off the Pre-regulator, Post-regulator and 3V3 agents. They were continued with a message a few hours later and finished with their earlier work intact.
3. The Post-regulator agent reported that the datasheet of its proposed fix part (PMEG6002EB) was not in the store. The coordinator fetched it from LCSC, and the agent filled in the PO-01 row from it.
4. The coordinator collected the findings tables (44 rows, none to repair by hand) and committed the sheet documents (e5c0c54).
5. The coordinator added the datasheets of the three proposed replacement diodes to the store and checked each against the figures the findings quote (4aa0b91):

   | Datasheet | For | Check |
   |---|---|---|
   | PMEG6002EB | Post-regulator reverse-current diodes (D3, D4) and 3V3 USB blocking diode (D7) | leakage and forward-voltage figures match |
   | PMEG4010CEH | Pre-regulator rectifiers (D1, D2), preferred replacement | leakage, forward-voltage and thermal figures match |
   | B5819WT | Pre-regulator rectifiers (D1, D2), same-footprint alternative | scanned; read from the page picture; figures match |

6. The coordinator opened the evidence of the six B findings itself, against the datasheets and pin tables. All six hold. For PR-01 it re-derived the thermal stability limits and got the same numbers.
7. The findings were presented to the user (sections 3 to 5).
8. The user asked for the move into this repo instead of deciding. The move, the push and the copy on `main` followed (section 2). The gate has been open since.

**What each agent saw beyond its own sheet.** The coordinator's view: no finding leans on any of it, so it would not re-run a sheet. The user has not answered this.

| Sheet | Seen, as the agent declared it |
|---|---|
| USB | A search for the component library's path printed ten lines of `DESIGN.md` that name parts on other sheets, among them the 3.3 V regulator and the cell/VBUS OR-ing parts. The agent says US-02 and US-03 were worked out before that search. It also read `requirements.md` whole, and the first two rows of `library/LCSC_parts.csv`. |
| Battery | Read `requirements.md` whole, so it saw the other sheets' requirement rows. A directory listing and the first lines of the repo's `library/*.csv` showed the part numbers of four ICs on other sheets. |
| Latch and Lockout | The supervisor's row in `library/LCSC_parts.csv` carries a remark about a part on another sheet. Not used. |
| Pre-regulator | Read `requirements.md` whole. The library's LCSC table carries remarks on other sheets' parts. Not used. |
| Post-regulator | File names and one library row naming other sheets' parts, among them a boost and inverting converter. It opened none and treated the pre-rails as unknown. |
| 3V3 | Nothing. |
| Connectors | Nothing. |

**Limits on the evidence, as the agents reported them.** These matter for a verify pass.

- **USB:** the USB 2.0, Type-C and Power Delivery specifications are not in the datasheet store. The Rd window, the host CC currents, vSafe5V 5.5 V, the 1 to 10 µF device capacitance and the "VBUS Max Limit" are quoted from memory and marked "assumed". US-03 rests entirely on them. There is no datasheet for the CC pull-downs (R18, R19) or for SMF6.0A. The hot-plug estimates use assumed cable values (0.6 µH, 0.3 to 0.6 Ω); only the 2 × V bound is independent of them.
- **Connectors:** the bus header datasheet is one scanned drawing with no pin numbers, so pin 1 and the row order against the mating parts rest on the footprints. The tap resistor has no datasheet in the pack (±100 ppm/°C and 50 V assumed). The tap stub capacitance (≤ 5 pF) is assumed.
- **Battery:** BAT-02 cannot be closed from this sheet alone, because the demand is the other sheets' sum. The PTC trip times were read off a bundle of curves and are approximate. The clip contact resistance is not given by the catalogue page.
- **Latch and Lockout:** resting on stated assumptions: the supervisor filter capacitor's (C5) capacitance at bias and its leakage, the temperature coefficient of the battery-sense divider (R2, R3), the pin capacitance on CMN.AMP_EN, the edge rate of PWR_ON, and the latch's supply current between 3 and 4.2 V (interpolated from the p.3 curves).
- **Pre-regulator:** the thermal resistance of the rectifiers on this board decides how close PR-01 is; layout is out of scope, so the finding gives the result for 200, 300 and 400 K/W. Stock figures are LCSC only.
- **Post-regulator:** the datasheet gives no current the enable pin tolerates above the regulator's input, and its PSRR plots stop at 10 MHz. No stock or LCSC check was run for the 33.2 kΩ and 43.2 kΩ parts.
- **3V3:** the pulse rating of the fitted USB input resistor (R20, CRGCQ0402J2R2) and the capacitors' DC-bias curves could not be obtained. No stock figure for ERJ-P08J2R2V. Assumed: the +3V3 set-point tolerance (±1 %, taken from the adjustable version), the converter efficiency at fixed frequency (0.75 to 0.90) and the start-up time.

The black-box cells each agent left as `?` are in that sheet's `2-blackbox.md`.

## 7. Lessons collected so far (for the close)

These join the four lessons under "Lessons noted during prep" in [review.md](review.md). They are shown to the user at the close. A skill edit and a watch-list row both need the user's approval; none has been made.

### About running the review

- **Datasheet of a fix part.** The prep skill's fetcher only accepts parts that are on the board, so there is no route for the datasheet of a part a finding proposes. The coordinator fetched the three replacement diodes with a one-off script.
- **Running the fetcher again** on a prepared review duplicated three "accepted" notes in `00-top/datasheets.csv`. The file was restored from git.
- **Sheet-agent brief, library path.** The brief allows reading the component library but does not say where it is. The USB agent's search for it printed lines of `DESIGN.md` about other sheets. Give the path in the launch prompt.
- **`requirements.md` is read whole.** Three agents declared that they saw the other sheets' "Per sheet" rows that way.
- **Usage limit.** Three agents were cut off mid-run and finished after being continued with a message. Their work was intact.
- **Tools.** The Read tool could not render PDF pages on this PC (pdftoppm missing); agents rendered figure pages with the review environment's pymupdf. No DigiKey or Mouser keys are set up, so stock figures are LCSC only.

### General rules proposed for the sheet skill's checks

Battery agent:

- **Reverse-polarity FET whose gate is referenced to the output.** With the output shorted it has no gate drive: check the body-diode dissipation over the fuse's trip time against the FET's single-pulse SOA. It blocks a reversed battery only while the output is near 0 V: list every other source that can hold the output up. When on it conducts both ways, so it is not a back-feed block.
- **A fuse or PTC protects the source, not the series semiconductor.** Compare its time-current curve with the FET's SOA at trip current, at a few times trip, and at short circuit. Derate the PTC's hold current at the temperature at the part. A tripped PTC keeps drawing its holding power, which drains a battery.
- **A threshold or measurement specified at a source** when the only net available is behind series protection parts: add I × R of those parts to its error budget.

Latch and Lockout agent:

- **Sense tap on a logic output.** A divider fed from a latch or enable output (so that it draws nothing when off) inherits that output's on-resistance and every other load on it. Work the level out from the guaranteed VOH at the total load, and give the error per µA in the black box.
- **Pull-up to another rail.** For an input with a built-in pull-up to a rail other than the bus's logic rail, give the idle level, the smallest load that still reads released and the largest that reads pressed. Check test taps and other boards' pins against both.
- **Resistor before a supervisor.** A resistor in series with a supervisor's supply and sense pin shifts the threshold by R times the supply current plus every leakage on that node, a manual-reset pull-up's included.

Pre-regulator agent (the checks have no section for switching regulators):

- **A boost converter has a DC path** from input to output through its inductor and rectifier when disabled: state the output voltage and the drain in the off state.
- **Inductor.** Compare its guaranteed saturation current, hot, with the maximum switch current limit. Check the ripple current and the inductance at tolerance against the range the IC names.
- **Duty cycle and lockout.** Check the operating duty cycle against the IC's minimum and maximum, and the under-voltage lockout margin at the lowest input including the drop of the supply path.
- **Quiescent current.** Check which mode a figure is given for (power-save or forced PWM) before using it for a filter resistor's drop.
- **Schottky rectifier.** Work out the reverse loss (reverse voltage × duty × leakage at the junction temperature, doubling about every 10 K) and check that a stable temperature exists at the top of the range with a part at the leakage limit. Low-VF 20 V types leak milliamps when hot.

Post-regulator agent:

- **Schottky diodes.** Read the reverse current at the working temperature, not only the forward voltage. A low-VF part leaks 0.1 mA and more at 25 °C and doubles about every 12 °C. Between a live node and a switched-off rail that is off-state drain and a voltage on the dead rail. Across a regulator that cannot sink, it sets a minimum load.
- **Regulator enable limited to its input voltage.** Check the state where the enable source is up before, or stays up after, the regulator's input.
- **Soft start through a reference filter.** Give the time to be inside the tolerance band, not the formula's ramp time. The last part follows the filter's RC.
- **Short-circuit survival of a linear regulator.** Work out VIN × maximum current limit and compare the junction with the absolute maximum, not with the mere presence of thermal shutdown.

USB agent:

- **Supply entering through a cable** (USB VBUS, DC jack). Plugging a live cable into ceramic-only capacitance rings toward twice the supply. State the capacitance, any clamp or damping and the 2 × Vmax bound in the black box, plus the ESD rise V × 150 pF / C where no clamp is fitted.
- **ESD.** Lay the lines the requirement wants protected against the clamp channels actually wired. A spare channel beside an unprotected line is a finding.

3V3 agent:

- **Blocking and OR-ing diodes.** Take the Schottky's reverse leakage at the real reverse voltage and the top temperature, and say where it goes. A low-VF type leaks hundreds of microamps and lifts an unloaded node to the source voltage.
- **Supply hand-over.** When the higher source is removed, the input capacitor alone feeds a constant-power converter for the ideal diode's turn-on time. Check t = C·(V0² − Vuvlo²)/(2·P) at the lowest battery voltage against that time.
- **Series resistor in a supply input.** Check the hot-plug pulse (½·C·V²) and the dissipation when the regulator behind it is in current limit, (V − VF)²/(4·R), not only the normal load.
- **"DNP" or "not fitted" written as free text.** Confirm it matches an Omit part or a variant in `parts.csv`. A text does not reach the BOM.
- **Fixed-output regulators.** Confirm the datasheet states the output tolerance for the fixed version in the mode used.

Connectors agent:

- **Resistive test tap.** Work out the load it puts on its net with the instrument plugged in and compare it with every resistor that holds that net's state (pull-ups, a button's resistance, dividers, the USB pull-up). Divide each limit the tap is meant to verify (ripple) by the tap ratio and compare it with the instrument's noise.
- **Notes.** Every designator a note names must exist on the sheet.

### Proposed for the prep stage

- **LCSC number taken from the library row** (`lcsc_source = library`): compare the manufacturer part number on the sheet with the library row's as well. The pair shown can be two different parts. (Connectors agent)
- **Each LCSC C-number** should resolve to the part number beside it, not only be present. (Pre-regulator agent)
- **Parts and ordering tables in the repo:** compare each with `parts.csv` at the review commit. A designator that is Omit on the sheet but listed as fitted, or the reverse, is a finding. (Latch and Lockout agent)
- **Standard interfaces:** when a sheet implements one, put the standard's electrical limits in the datasheet store or the requirements, and take an external supply's range from the standard. (USB agent)
- **Mechanical check:** a net label whose net has `pin_count` 0 in `nets.csv` is a label off its wire. (USB agent)
- **Sheet pictures** do not draw visible Value parameters (on Battery: R1 10k, C1 10u, C2 100n, F1 1.5A); the agent read them from the SchDoc. (Battery agent)

### Proposed watch-list rows for this board

Not added to `watch-list.md`. The watch list is read by the agents, so a row goes in only with the user's approval, and after the stage it could steer.

| Sheet | Item | From |
|---|---|---|
| Connectors | The tap connector on CMN.AMP_EN (J10) with a 50 Ω input is electrically a button press. | CO-03 |
| USB | Bench: measure the VBUS peak at the VBUS test point (TP7) when hot-plugging an A-to-C cable. | US-02 |
| Latch and Lockout | The kill series resistor (R5) must stay unfitted, because CMN.GPIO1 is the TCA's 1 kHz output. `library/LCSC_parts.csv` listed it as a fitted 1 kΩ at the reviewed commit. | LK-04, LK-05 |
| Post-regulator | If the feedback resistors R14 or R16 are raised, check the other boards' maximum supply. If the reverse-current diodes (D3, D4) are changed, the clamp diodes (D5, D6) must stay the low-VF type. | PO-01, PO-02, PO-03 |

## 8. What has changed in the repo since the gate opened

Read from git on 2026-12-28.

- **All seven sheets were rewritten once after their black boxes were committed.** Commit 2096794 (2026-12-18, "pin names visible on generated parts") changed how the parts are drawn. It is not a review fix.
  - **Checked on 2026-12-28:** the nets and the parts of every sheet at HEAD were compared with the reviewed commit a72bcf4 (netlist and parts list of each SchDoc, read with the altium-files toolkit). All seven are identical, line for line.
  - **What follows:** the design check will report `sheet-changed-after-blackbox` for all seven sheets. It is a change to the drawing only. The black boxes still say "sheet as of 6701191".
- **The PCB changed.** Commit 8aad964 (2026-12-28, "signal names on test connector silk") changed `PCB1.PcbDoc` only. The review does not read the PCB's copper or silk.
- **`main` has both changes.** Commit b818867 on `main` (2026-12-28) carries the redrawn sheets and the silk change in one commit, which touches only `ProbePower/`. The folder is identical on `main` and on `experimental/300mhz-probe`: the same tree, checked on 2026-12-28. (Corrected the same evening: this file first said `main` was behind. That was read from git a few minutes before b818867 was pushed.)
- **Nothing is uncommitted** in this repo, and the branch is level with GitHub.
- **The private repo's copy of this review** (`reviews/ProbePower/2026-12-16_7bea902/` there) is the state of 2026-12-17 before the move. It is not carried on.

## 9. How to carry on

1. **Where.** In the clean window on the empty folder, not in a window opened on a folder that has notes about this board. Resume that window's session, or start a new one there with the `schematic-review-onewindow` skill and "carry on the ProbePower review in" this repo's path. `review.md` puts a new session at the sheet gate (step 3 of the skill), and this file gives it what was presented.
2. **The user answers** the eight questions and decides the 44 findings, or says "as suggested" with changes. Each decision goes into the Decision cell of the sheet's own findings table as soon as it is given.
3. **Before any fix:** Altium closed; `ProbePower/` still identical on `main` and on this branch (it was on 2026-12-28, section 8); the library branch (question 8) settled for any part swap.
4. **Fixes, one sheet at a time.** The agents of 2026-12-17 belong to that window's session. If they cannot be reached, a fresh agent per sheet is started with the launch prompt and the decisions block, as the skill's step 4 says, with this repo's paths. It reads its sheet's documents and carries on from them.
5. **Then** the ticks in `review.md`, the commit of the sheet documents after the fix commits, the design check, and the comparison agent. The comparison agent is given nothing from this file.

# TCA schematic review - 2026-12-11

| | |
|---|---|
| Project | New Prototype/TCA/TCA.PrjPcb |
| Branch / commit reviewed | experimental/300mhz-probe / bfa5fe6 |
| Previous review | 2026-12-11_9c84297 |
| Review skills version | 02317f8bb9 |
| Prepared | 2026-12-11 23:51 |

## Sheets

| Sheet | Parts | Changed since previous review | 1-internal | 2-blackbox |
|---|---|---|---|---|
| [Amp Bias](Amp%20Bias/) | 22 | yes | [x] | [x] |
| [E-O Converter](E-O%20Converter/) | 34 | no | [x] | [x] |
| [Front End](Front%20End/) | 39 | no | [x] | [x] |
| [Connectors](Connectors/) | 17 | no | [x] | [x] |
| [Digital Receiver](Digital%20Receiver/) | 20 | yes | [x] | [x] |
| [Calibration](Calibration/) | 18 | yes | [x] | [x] |
| [Switch](Switch/) | 5 | no | [x] | [x] |

## Stages

- [x] Prep (automatic): [00-top/prep-report.md](00-top/prep-report.md)
- [x] Gate A: mechanical checks gone through with the user, all 22 datasheets in hand (2026-12-12; the library-link fixes stay open with the user, see notes)
- [x] Requirements confirmed by the user on 2026-12-12: [00-top/requirements.md](00-top/requirements.md)
- [x] Sheet reviews: 1-internal and 2-blackbox for every sheet (one window per sheet)
- [x] Comparison of the black boxes: [00-top/3-comparison.md](00-top/3-comparison.md) (2026-12-12)
- [x] Gate B: every finding in [findings.md](findings.md) decided by the user (2026-12-12)
- [ ] Fixes committed and re-checked; review closed

## Gate A notes

Decided with the user on 2026-12-11 (the first prep run was on 9c84297; these decisions led to commit bfa5fe6):

- **Library datasheet links** (13 part numbers, `datasheet-link-failed`): the user finds the right links and fixes the library, using the table and links in [00-top/prep-report.md](00-top/prep-report.md). **Open.** Prep found working PDFs for 11 of them, so the sheet reviews are not blocked.
- **Library parameter mismatch** on the dual op-amps, bias amp (U2), calibration amp (U9) and receiver amp (U7): the library's TI datasheet link was 281 characters and Altium had cut it at 255 on the sheets. **Fixed:** short link `https://www.ti.com/lit/ds/symlink/lm7332.pdf` in the library (ComponentLibrary 8e3dc00) and on the three sheets (bfa5fe6, parameter only, netlists unchanged).
- **Calibration relay (K1)**, unused second pole (pins 2, 3, 4 open): **fine**, intentional. Goes into the requirements as an accepted compromise, so the Switch sheet review knows it is deliberate.
- **Würth pin headers**, input header (J1, 61300311121) and 2-pin header (J11, 61300211121): the user downloads the datasheets (Würth refuses scripts) to `reviews/datasheets/pdf/`. **Done** 2026-12-11: both supplied by the user and checked (they name their part numbers). Their old family link `katalog.we-online.de/em/datasheet/6130xx11121.pdf` no longer resolves.
- Info items (NC pins on the front-end followers U11/U12, Omit parts R4, R6, R59, C9, R14) need no decision; they are for the sheet reviews.
- Altium had TCA.PrjPcb open during prep: close it before any sheet window edits a SchDoc.

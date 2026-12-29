# ProbePower schematic review - 2026-12-16

| | |
|---|---|
| Project | ProbePower/Altium/ProbePower.PrjPcb |
| Branch / commit reviewed | experimental/300mhz-probe / a72bcf4 |
| Previous review | none |
| Review skills version | 5fabbc89cd |
| Prepared | 2026-12-16 22:57 |
| Review mode | one window with subagents (schematic-review-onewindow) |
| Moved | 2026-12-17, from a private repo of the board into this repo: see "Move into the team repo" below |

## Sheets

| Sheet | Parts | Changed since previous review | 1-internal | 2-blackbox |
|---|---|---|---|---|
| [Battery](Battery/) | 8 | first review | [ ] | [ ] |
| [Latch and Lockout](Latch%20and%20Lockout/) | 14 | first review | [ ] | [ ] |
| [Pre-regulator](Pre-regulator/) | 24 | first review | [ ] | [ ] |
| [Post-regulator](Post-regulator/) | 24 | first review | [ ] | [ ] |
| [USB](USB/) | 6 | first review | [ ] | [ ] |
| [3V3](3V3/) | 16 | first review | [ ] | [ ] |
| [Connectors](Connectors/) | 47 | first review | [ ] | [ ] |

## Stages

- [x] Prep (automatic): [00-top/prep-report.md](00-top/prep-report.md)
- [x] Gate A: mechanical checks gone through with the user, missing datasheets supplied
- [x] Requirements confirmed by the user: [00-top/requirements.md](00-top/requirements.md)
- [ ] Sheet reviews: 1-internal and 2-blackbox for every sheet (one window per sheet)
- [ ] Comparison of the black boxes: 00-top/3-comparison.md
- [ ] Gate B: every finding in [findings.md](findings.md) decided by the user
- [ ] Fixes committed and re-checked; review closed

## Gate A notes

Gone through with the user on 2026-12-16. 0 issue, 129 check, 26 info.

**How this review is run.** One window with subagents. This window (prep, Gate A, requirements) was opened on the repo folder, whose saved notes hold design history of this board. The user's decision: the sheet agents and everything after them are started from a clean window opened on an empty folder, so that no agent sees those notes.

**Design state.** The seven sheets and PCB1.PcbDoc match commit a72bcf4. The fifteen untracked "before X" backup copies in Altium/ are not part of the project; they are listed in `.git/info/exclude` so that the prep script and the design check see a clean design. Altium was running during prep; it must be closed before any sheet is edited from outside.

**Datasheets: 19 of 19.**

| Part | What happened |
|---|---|
| On/off latch (U1), MAX16054AZT+T | Analog Devices' site refuses scripted downloads. Supplied by the user (19-4128, 9 pages). |
| Ideal diode (U6), MAX40200AUK+T | Analog Devices' site refuses scripted downloads. The first copy fetched (Farnell 2189938.pdf) was the evaluation-kit document, not the datasheet: it names the part, so the script's check passed it. Replaced by the device datasheet from a mirror (static.chipdip.ru): 19-8728 Rev 1, 4/17, 14 pages. **This may not be the current revision**; the user can replace `reviews/datasheets/pdf/MAX40200AUK_T.pdf` with the copy from analog.com and re-run prep. |
| Cell clips (BT1, BT2), Keystone 54 | Accepted: Keystone catalogue page M65p11 lists cat. no. 54 for 17–19 mm cells, 18650 named. |
| 0 Ω links (FB1, FB2, FB3), ERJ-2GE0R00X | Accepted: Panasonic ERJ family datasheet (Chinese edition) covers ERJ2GE, jumper code R00. |
| Bus headers (J1, J2), HX PZ1.27-2x8P TP | Accepted: scanned drawing, title block names the part; read it from the page picture. |
| All others | Opening lines of every text extract read on 2026-12-16: each is the device's own datasheet or its family catalogue. |

**Mechanical checks.**

| Check | Count | Decision |
|---|---|---|
| library-mismatch, lcsc-not-on-sheet | 34, 88 | Finding F-001. Not a fault of the sheets: all 139 placed parts match the library's `main` branch on part number. The checks fire because the ComponentLibrary working copy is on `experimental/300mhz-probe`, where four rows name other in-stock parts and the LCSC column exists. Sheets left as committed; decided at Gate B. |
| datasheet-link-failed | 7 | Finding F-002. Two links are wrong (web pages), five refuse scripts and are probably right. The user fixes the library when it suits; the review is not held up. |
| duplicate library rows (seen while checking the mismatches; not a script check) | 3 part names | Finding F-003. |
| datasheet-part-not-found, datasheet-scanned | 2, 1 | Checked and accepted, see the datasheet table. |
| marked-no-connect, no-lcsc, omit-part (info) | 11, 14, 1 | For the sheet reviews; no decision. |

## Move into the team repo (2026-12-17)

This review was started in a private repo of the board (Probe_Power_Board, branch `main`). On 2026-12-17, with the sheet reviews written and their findings not yet decided, the board and this review were moved into this repo so that the team can see them. The review carries on here.

**Where things went.** The private repo's content is under `ProbePower/`, with its folders as they were: `Altium/`, `calculations/`, `library/`, `schematic/` and `DESIGN.md`. The review is under `reviews/ProbePower/`, and its datasheet index rows were added to `reviews/datasheets/index.csv`. A path such as `Altium/Battery.SchDoc` or `library/LCSC_parts.csv` in a document written before the move is relative to `ProbePower/`.

**Commit IDs.** The six commits were replayed here one by one, so each has a new ID. The IDs written in the review documents were translated to the new ones, and this folder was renamed with them. Nothing else in the documents was changed.

| Commit | Private repo | This repo |
|---|---|---|
| Added Altium project for probe power board | 01986af | d225bc6 |
| prelim layout | 4e5508a | 3ea237c |
| Power board: test taps, reworkable USB ESD, routing and release fixes (the commit reviewed) | 7bea902 | a72bcf4 |
| Review: prep, Gate A, requirements | db7d5ae | 6701191 |
| Review: sheet reviews, first pass | 675c4c2 | e5c0c54 |
| Review: sheet reviews, replacement-part datasheets | a43ff9d | 4aa0b91 |

**Datasheet store.** Four of the board's parts were already in this repo's store. For the kill transistor (Q2), NTE4153NT1G, this repo's copy was kept: it is the same onsemi datasheet as the private repo's copy apart from one status line.

**Not moved.** The fifteen untracked "before X" backup copies named under "Design state" above, and Altium's own History, Project Logs and Project Outputs folders, stayed in the private repo's folder.

**Also on `main`.** On 2026-12-17 the board folder `ProbePower/` was put on `main` as well, as three commits (9605101, 3e3eb93, 27cbefc), without this review and without anything else from this branch. The user's decision of the same day: every fix this review makes to the board is applied to `main` too, so that the two copies of `ProbePower/` stay identical. The review itself stays on this branch.

## Sheet gate (open since 2026-12-17)

All seven sheets have their internal check and their black box (first pass). The findings were presented to the user on 2026-12-17, and none has a decision yet. The coordinator's record of the gate, with the questions waiting for the user, is [sheet-gate.md](sheet-gate.md). **It is for the user and the coordinator only: a sheet agent or the comparison agent does not open it.**

**Sheets redrawn since the black boxes.** Commit 2096794 (2026-12-18) rewrote all seven sheets so that pin names are drawn on the parts. It is not a review fix. On 2026-12-28 the nets and the parts of every sheet were compared with the reviewed commit a72bcf4 and are identical, so a `sheet-changed-after-blackbox` that names this commit is a change to the drawing only.

## Lessons noted during prep (for the close)

About the review tooling, not about the design. To be shown to the user with the other lessons when the review closes; skill edits need the user's approval.

- **Prep, datasheet check.** The fetcher passes any PDF whose text names the part number. For the ideal diode (U6) it passed the MAX40200 evaluation-kit document, which lists the part in its bill of materials. A check of the document's title or first page (evaluation kit, application note, certificate) would have caught it.
- **Prep, dirty check.** Untracked copies of design files in the project folder (here fifteen "before X" backups) stop the script as "uncommitted design changes" although the project's own files are clean. They were listed in `.git/info/exclude`.
- **Prep, library checks.** `library-mismatch` and `lcsc-not-on-sheet` compare against whatever branch the library working copy is on and do not say which. Here that was a branch the board does not follow, which produced 122 checks for sheets that match the library's `main` exactly.
- **One window, where to start it.** The advice to open the window on the board's repo folder does not help when that folder is where the notes about the board were written. The agents were started from a window on an empty folder instead.

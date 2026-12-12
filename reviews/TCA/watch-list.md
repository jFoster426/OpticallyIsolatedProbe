# TCA watch list

Board-specific things every review of this board must re-check (for example a part whose name and value disagree, or a fix that could come undone). Each sheet window reads only the rows for its own sheet. Generic lessons go into the review skills instead.

| Added | Sheet | Item | Why | From finding |
|---|---|---|---|---|
| 2026-12-12 | Connectors, Amp Bias, Calibration, Digital Receiver | Check every TCA net that reaches the head MCU (I2C pulled up to +5V0AMP, AN0–AN3, ADC1_SPR, FIBER_RX, GPIO0, GPIO1) for current flowing into whichever side is unpowered (back-feeding). | The previous head, ProbeHead (A), back-fed its analog supplies through the MCU's inputs: "PIC inputs need to be isolated somehow from analog supplies to prevent back-feeding the analog supplies" (ProbeHead/OpticalProbeHead Mistakes.txt). | (previous version) |
| 2026-12-12 | Amp Bias | The bias DAC (U3, MCP4726A0T-E/CH) must hold VREF1:VREF0 = 11 (VREF buffered) and G = 0 in its EEPROM, written once by firmware. At bring-up check that REF (TP6) is +3.0 V on an unprogrammed part and, once programmed, follows 3.0 V × (1 − 2·D/4096) against TP5. | An unprogrammed DAC uses its own supply as reference (DS22272C p.42), and REF's scale is then wrong. The fix that made REF independent of +5V0AMP depends on this setting. | AB-03, AB-05 |
| 2026-12-12 | Amp Bias, Calibration, E-O Converter, Front End | The total low-ESR (MLCC) capacitance on +2V50REF stays about ≤ 10 µF, including C2 (10 µF) on Amp Bias. | The 3.0 V reference (U1, REF3030) cautions against large low-ESR capacitance on its output (REF30xx p.8: ≤ 10 µF on the most sensitive variant). Every sheet that decouples +2V50REF adds to it. | Amp Bias black box |

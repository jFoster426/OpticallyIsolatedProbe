# TCA watch list

Board-specific things every review of this board must re-check (for example a part whose name and value disagree, or a fix that could come undone). Each sheet window reads only the rows for its own sheet. Generic lessons go into the review skills instead.

| Added | Sheet | Item | Why | From finding |
|---|---|---|---|---|
| 2026-12-12 | Connectors, Amp Bias, Calibration, Digital Receiver | Check every TCA net that reaches the head MCU (I2C pulled up to +5V0AMP, AN0–AN3, ADC1_SPR, FIBER_RX, GPIO0, GPIO1) for current flowing into whichever side is unpowered (back-feeding). | The previous head, ProbeHead (A), back-fed its analog supplies through the MCU's inputs: "PIC inputs need to be isolated somehow from analog supplies to prevent back-feeding the analog supplies" (ProbeHead/OpticalProbeHead Mistakes.txt). | (previous version) |

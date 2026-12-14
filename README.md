# EA
indicator EA XAUUSD

## ZReversion (regression Z-score)

- `MQL5/Include/ZReversion.mqh`: function `ZRegCompute()`
- `MQL5/Experts/ZReversionDemo.mq5`: demo EA that shows the value on the chart (does not trade)

Installation: copy the `Include` and `Experts` folders into the terminal's `MQL5` folder (File → Open Data Folder), then compile `ZReversionDemo.mq5` in MetaEditor.

```
Z = (Bid − ŷ) / √( sdRes² + (c·σ)² + f·σ² )
```
- The line is fitted on the last 19 closed bars, and ŷ extends it to "now" at x = 18 + f
- f = fraction of the current bar elapsed, σ = SD of per-bar change over the long run (all SDs divide by N)
- T = slope / σ separates the cases: FLAT / COUNTER (against the trend) / WITH (in the trend direction), each with its own threshold

## Seven_Lines_Counter_EA

`MQL5/Experts/Seven_Lines_Counter_EA.mq5` (UTF-8 with BOM, so MetaEditor reads the Thai text correctly)

### v18.70: new Z_reg equation
```
Z_reg = (Bid − ŷ) / √( sd_res² + (c·σ_long)² + f·σ_long² )
```
- The regression line is fitted on 19 closed bars (Bid no longer included), and ŷ extends it to x = 18 + f
- σ_long = SD of the per-bar price change over `InpZ_VolBars` (200) closed bars; c = `InpZ_VolMult` (1.0)
- f = fraction of the current bar elapsed (`InpZ_BarTimeAdj` = false → always f = 1)
- Removed `InpSigmaFloorMult` (0.5 × SD floor) because σ_long in the denominator already covers its job
- Z_SMA unchanged | historical bar labels use f = 1 | H1 bands use f at the end of each M15 bar within the hour
- Z_reg is now in "normal bars" units, so thresholds 2.5 / 2.0 / step 0.1 need re-tuning with Tick Replay

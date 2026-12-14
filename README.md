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

## EA Counter New Z (formerly Seven_Lines_Counter_EA)

`MQL5/Experts/EA Counter New Z.mq5` (UTF-8 with BOM, so MetaEditor reads the Thai text correctly)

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

### v18.80: renamed to EA Counter New Z + REG thresholds by direction
- T = regression-line slope ÷ σ_long (how many normal bars the line moves per bar)
- FLAT (|T| < `InpRegTrendFlat` 0.10) → start at `InpRegStartZ_Flat` (2.5)
- COUNTER (price leaves the line against the trend = pullback) → `InpRegStartZ_Counter` (2.5)
- WITH (price leaves the line with the trend = acceleration / breakout) → `InpRegStartZ_With` (3.5), or no hunt if `InpRegAllowWith` = false
- Direction and threshold are locked when the hunt starts; rungs = threshold + k × 0.1; the hunt ends at `InpHuntEndZ` as before
- `InpRegDirMode` = false → old behavior (2.5 in every case) | the SMA system is unchanged
- Tick Replay shows REG results split by direction + CSV gets `regime`, `trend_t` columns
- Object prefix / CSV / order comment changed to `CNZ` | Magic changed to 880200 (REG) / 880201 (SMA), so it does not clash with the old EA (880100 / 880101)

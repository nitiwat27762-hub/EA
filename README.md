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

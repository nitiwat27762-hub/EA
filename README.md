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
- WITH (price leaves the line with the trend = acceleration / breakout) → `InpRegStartZ_With` (3.5; 2.5 from v18.81), or no hunt if `InpRegAllowWith` = false
- Direction and threshold are locked when the hunt starts; rungs = threshold + k × 0.1; the hunt ends at `InpHuntEndZ` as before
- `InpRegDirMode` = false → old behavior (2.5 in every case) | the SMA system is unchanged
- Tick Replay shows REG results split by direction + CSV gets `regime`, `trend_t` columns
- Object prefix / CSV / order comment changed to `CNZ` | Magic changed to 880200 (REG) / 880201 (SMA), so it does not clash with the old EA (880100 / 880101)

### v18.81: REG defaults from CNZ_ZStats (XAUUSD M15, Oct–Dec 2026, 392 episodes)
| Input | Old | New | Reason (1-hour hold, one count per episode) |
|---|---|---|---|
| `InpRegAllowFlat` (new) | – | false | FLAT loses at every Z level: 42% win vs 64% for COUNTER+WITH (permutation p ≈ 0.005, holds in both halves of the period) |
| `InpRegStartZ_Flat` | 2.5 | 3.5 | used only when FLAT is turned back on |
| `InpRegStartZ_Counter` | 2.5 | 2.0 | COUNTER at Z 2.0: 66% win, +$3.1 (n = 67) |
| `InpRegStartZ_With` | 3.5 | 2.5 | WITH at Z ≥ 2.5 has a 56–75% win rate |
| `InpRegHuntEndZ` (new) | (2.0 shared) | 1.5 | the REG end must be below the 2.0 start; SMA still uses `InpHuntEndZ` 2.0 |

- When `InpRegDirMode` = false, REG returns to `InpHuntStartZ` / `InpHuntEndZ`, as before
- SMA is unchanged. In the statistics it is roughly breakeven, and FLAT at Z ≥ 3 loses heavily; compare by turning `InpUseSma` off in Tick Replay
- Caveats: no spread in the statistics, only 2 months of data, and a 1-hour hold, which differs from this EA's real exit (trailing stop 500 / SL at the next rung)

## CNZ_ZStats (Script): Z statistics + price outcome afterward

`MQL5/Scripts/CNZ_ZStats.mq5`: drag onto an XAUUSD chart (any TF) and it runs once
- Event = Z_reg / Z_SMA first touches each level in `InpLevels` (2.0, 2.5, 3.0, 3.5, 4.0) within each M15 bar; touch time found from M1 bars, same equation as EA Counter New Z
- Entry price = the price where Z equals that level exactly | expected direction = reversal (Z+ → SELL / Z− → BUY)
- Look ahead `InpHorizonMin` (60) minutes: `result` + / −, `pnl_pts`, `mfe_pts` (max profit + minute), `mae_pts`, `touch_center`
- Output: `MQL5\Files\CNZ_ZStats_<symbol>.csv` (every event) and `CNZ_ZStats_Summary_<symbol>.csv` (system × level × FLAT/COUNTER/WITH)
- Bid prices from M1, excluding spread

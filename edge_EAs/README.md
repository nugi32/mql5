# GBPUSD / AUDUSD edge EAs (8 files)

**STATUS: NOT COMPILED, NOT TESTED.** Compile each file in MetaEditor and fix anything it reports.

Each file is one EA that runs several strategies from the Python edge-search pipeline (one position per strategy, no SL/TP, fixed lot, signals read at shift 1, entry at market on a new bar, time exit counted in bars).

## Files and magic bases

| File | Symbol / TF | Strategies | InpMagic |
|---|---|---|---|
| EA_GU_H1.mq5 | GBPUSD H1 | 3 | 710100 |
| EA_GU_M30.mq5 | GBPUSD M30 | 6 | 710200 |
| EA_GU_M15.mq5 | GBPUSD M15 | 16 | 710300 |
| EA_GU_M5.mq5 | GBPUSD M5 | 11 | 710400 |
| EA_AD_H1.mq5 | AUDUSD H1 | 6 | 720100 |
| EA_AD_M30.mq5 | AUDUSD M30 | 16 | 720200 |
| EA_AD_M15.mq5 | AUDUSD M15 | 12 | 720300 |
| EA_AD_M5.mq5 | AUDUSD M5 | 13 | 720400 |

Strategy magic = `InpMagic` + report number. Per strategy inputs: `InpEnable_NN`, `InpHoldBars_NN`. To compare one strategy with its pipeline report, disable the others.

## Requirements and notes

- HEDGING account required (several strategies share one symbol; netting would merge their positions). Override: `InpRequireHedging = false`.
- `VolRegime_ATR.ex5` and `PriceStructure.ex5` must be installed; they are loaded with `iCustom()` and default inputs, exactly like `DataExporter.mq5`. If one fails to load, the EA stops (INIT_FAILED).
- Values are read at shift 1 and rounded to 6 decimals (like the CSV). `volregime_regime == N` is evaluated as `MathRound(value) == N`.
- `CTrade::SetTypeFillingBySymbol()` takes a symbol string, so `_Symbol` is passed.
- The EAs warn (but do not stop) if the chart symbol or timeframe differs from the one the conditions were researched on.
- Running all strategies together gives a different combined equity curve / drawdown than the single-strategy pipeline reports.
- EA_AD_M30.mq5 contains one long strategy (#3); all others are short.
- Exporter note (not used by these conditions): `iEnvelopes` has only buffers 0 (upper) and 1 (lower), but `DataExporter.mq5` reads buffer 2.


## Batch 1: GBPUSD H1 / M30 / M15

### Strategies

#### EA_GU_H1.mq5 (GBPUSD H1, InpMagic = 710100)

| Report # | Magic | Dir | Hold | Condition |
|---|---|---|---|---|
| 1 | 710101 | short | 12 | `ps_dist_sess_h_atr < -0.5 AND stoch_5_3_3_k > 80.0 AND volregime_atr_ratio < 0.8 AND ma_5_lwma < close` |
| 8 | 710108 | short | 12 | `ps_dist_pdh_atr < 0.5 AND stoch_14_3_3_k > 80.0 AND cci_14 > 100.0 AND volregime_atr_ratio < 0.8` |
| 10 | 710110 | short | 2 | `volregime_atr_pctl < 30.0 AND cci_14 < -50.0 AND stoch_14_3_3_k < 20.0 AND ma_5_lwma < close` |

#### EA_GU_M30.mq5 (GBPUSD M30, InpMagic = 710200)

| Report # | Magic | Dir | Hold | Condition |
|---|---|---|---|---|
| 5 | 710205 | short | 22 | `ps_gap_atr < -1.0 AND ma_5_ema < close` |
| 8 | 710208 | short | 15 | `stoch_14_3_3_k > 80.0 AND cci_20 > 100.0 AND ps_dist_sess_h_atr < -1.0 AND volregime_atr_ratio < 0.8` |
| 12 | 710212 | short | 22 | `stoch_14_3_3_k > 80.0 AND cci_20 > 50.0 AND ma_10_lwma > close AND volregime_atr_pctl < 20.0 AND mom_10 > -5.0` |
| 14 | 710214 | short | 22 | `ma_10_lwma < close AND ps_gap_atr < -1.0` |
| 17 | 710217 | short | 23 | `ps_dist_sess_h_atr < -0.5 AND cci_14 > 50.0 AND ma_5_sma < close` |
| 18 | 710218 | short | 17 | `stoch_14_3_3_k > 80.0 AND cci_20 > 100.0 AND ma_5_ema < close AND volregime_atr_pctl < 20.0` |

#### EA_GU_M15.mq5 (GBPUSD M15, InpMagic = 710300)

| Report # | Magic | Dir | Hold | Condition |
|---|---|---|---|---|
| 1 | 710301 | short | 44 | `stoch_14_3_3_k > 70.0 AND cci_20 > 100.0 AND ps_dist_sess_h_atr < -2.0 AND ma_5_ema < close AND volregime_atr_pctl < 30.0` |
| 2 | 710302 | short | 44 | `stoch_14_3_3_k > 70.0 AND cci_14 > 100.0 AND ps_dist_sess_h_atr < -2.0 AND ma_5_ema < close AND volregime_regime == 0.0` |
| 3 | 710303 | short | 48 | `stoch_14_3_3_k > 80.0 AND cci_14 > 50.0 AND ps_dist_sess_h_atr < -2.0 AND volregime_atr_pctl < 30.0` |
| 4 | 710304 | short | 44 | `stoch_5_3_3_k > 70.0 AND cci_14 > 50.0 AND ps_dist_sess_h_atr < -2.0 AND volregime_atr_pctl < 30.0` |
| 5 | 710305 | short | 48 | `rsi_7 > 80.0 AND stoch_5_3_3_k > 70.0 AND ps_dist_pdh_atr < -2.0 AND volregime_atr_ratio < 1.0` |
| 6 | 710306 | short | 48 | `rsi_7 > 80.0 AND stoch_14_3_3_k > 80.0 AND ps_dist_pdh_atr < -2.0 AND volregime_atr_ratio < 1.0` |
| 7 | 710307 | short | 47 | `rsi_7 > 70.0 AND ma_5_ema < close AND ps_dist_pdh_atr < -0.5 AND volregime_atr_pctl < 30.0` |
| 8 | 710308 | short | 47 | `stoch_5_3_3_k > 80.0 AND cci_14 > 50.0 AND ma_5_ema < close AND ps_dist_sess_h_atr < -0.5 AND volregime_atr_pctl < 30.0` |
| 9 | 710309 | short | 47 | `stoch_14_3_3_k > 80.0 AND cci_14 > 50.0 AND ma_5_ema < close AND ps_dist_sess_h_atr < -0.5 AND volregime_atr_pctl < 30.0` |
| 10 | 710310 | short | 47 | `stoch_14_3_3_k > 80.0 AND ma_5_ema < close AND ps_dist_sess_h_atr < -0.5 AND volregime_atr_pctl < 30.0` |
| 11 | 710311 | short | 47 | `stoch_14_3_3_k > 80.0 AND cci_20 > 100.0 AND ma_5_ema < close AND ps_dist_sess_h_atr < -0.5 AND volregime_atr_pctl < 30.0` |
| 13 | 710313 | short | 47 | `rsi_7 > 70.0 AND ma_5_ema < close AND ps_dist_sess_h_atr < -0.5 AND volregime_atr_pctl < 30.0` |
| 15 | 710315 | short | 44 | `stoch_5_3_3_k > 80.0 AND cci_20 > 100.0 AND ps_dist_sess_h_atr < -2.0 AND volregime_regime == 1.0` |
| 16 | 710316 | short | 46 | `stoch_5_3_3_k > 80.0 AND cci_20 > 100.0 AND ps_dist_sess_h_atr < -2.0 AND ma_5_lwma < close AND volregime_regime == 1.0` |
| 17 | 710317 | short | 44 | `stoch_5_3_3_k > 80.0 AND cci_14 > 100.0 AND ps_dist_sess_h_atr < -2.0 AND volregime_regime == 1.0` |
| 18 | 710318 | short | 44 | `stoch_5_3_3_k > 80.0 AND cci_14 > 100.0 AND ps_dist_sess_h_atr < -2.0 AND ma_5_lwma < close AND volregime_regime == 1.0` |

### Condition atom -> MQL5 call -> buffer

| Atom | MQL5 call | Buffer |
|---|---|---|
| `rsi_7` | `iRSI(_Symbol, _Period, 7, PRICE_CLOSE)` | 0 |
| `stoch_5_3_3_k` | `iStochastic(_Symbol, _Period, 5, 3, 3, MODE_SMA, STO_LOWHIGH)` | 0 |
| `stoch_14_3_3_k` | `iStochastic(_Symbol, _Period, 14, 3, 3, MODE_SMA, STO_LOWHIGH)` | 0 |
| `cci_14` | `iCCI(_Symbol, _Period, 14, PRICE_TYPICAL)` | 0 |
| `cci_20` | `iCCI(_Symbol, _Period, 20, PRICE_TYPICAL)` | 0 |
| `ma_5_ema` | `iMA(_Symbol, _Period, 5, 0, MODE_EMA, PRICE_CLOSE)` | 0 |
| `ma_5_sma` | `iMA(_Symbol, _Period, 5, 0, MODE_SMA, PRICE_CLOSE)` | 0 |
| `ma_5_lwma` | `iMA(_Symbol, _Period, 5, 0, MODE_LWMA, PRICE_CLOSE)` | 0 |
| `ma_10_lwma` | `iMA(_Symbol, _Period, 10, 0, MODE_LWMA, PRICE_CLOSE)` | 0 |
| `mom_10` | `iMomentum(_Symbol, _Period, 10, PRICE_CLOSE)` | 0 |
| `volregime_atr_pctl` | `iCustom(_Symbol, _Period, "VolRegime_ATR")` | 0 |
| `volregime_atr_ratio` | `iCustom(_Symbol, _Period, "VolRegime_ATR")` | 5 |
| `volregime_regime` | `iCustom(_Symbol, _Period, "VolRegime_ATR")` | 6 |
| `ps_dist_pdh_atr` | `iCustom(_Symbol, _Period, "PriceStructure")` | 0 |
| `ps_dist_sess_h_atr` | `iCustom(_Symbol, _Period, "PriceStructure")` | 2 |
| `ps_gap_atr` | `iCustom(_Symbol, _Period, "PriceStructure")` | 6 |

`close` = `iClose(_Symbol, _Period, 1)`. All values are read at shift 1 and rounded to 6 decimals (like the CSV).
`volregime_regime == N` is evaluated as `MathRound(value) == N`.

## Batch 2: GBPUSD M5, AUDUSD H1 / M30

### Strategies

#### EA_GU_M5.mq5 (GBPUSD M5, InpMagic = 710400)

| Report # | Magic | Dir | Hold | Condition |
|---|---|---|---|---|
| 3 | 710403 | short | 116 | `rsi_21 > 70.0 AND ps_dist_sess_h_atr < 1.0 AND volregime_atr_pctl < 30.0` |
| 4 | 710404 | short | 116 | `rsi_21 > 70.0 AND cci_14 > 100.0 AND stoch_14_3_3_k > 80.0 AND ps_dist_sess_h_atr < 1.0 AND volregime_atr_pctl < 30.0` |
| 5 | 710405 | short | 144 | `rsi_7 > 80.0 AND stoch_5_3_3_k > 80.0 AND ps_dist_sess_h_atr < 0.5` |
| 6 | 710406 | short | 120 | `rsi_14 > 80.0 AND stoch_5_3_3_k > 70.0 AND ps_dist_sess_h_atr < -1.0 AND volregime_atr_pctl < 70.0` |
| 7 | 710407 | short | 144 | `rsi_7 > 80.0 AND stoch_14_3_3_k > 80.0 AND ps_dist_sess_h_atr < 0.5` |
| 8 | 710408 | short | 96 | `rsi_7 > 75.0 AND stoch_5_3_3_k > 80.0 AND ps_dist_sess_h_atr < -1.0 AND volregime_regime == 1.0` |
| 9 | 710409 | short | 139 | `cci_20 > 100.0 AND ps_dist_sess_h_atr < 0.5 AND volregime_regime == 1.0` |
| 11 | 710411 | short | 83 | `rsi_14 > 80.0 AND cci_14 > 100.0 AND ps_dist_sess_h_atr < 0.5 AND volregime_regime == 1.0` |
| 16 | 710416 | short | 112 | `rsi_14 > 80.0 AND ps_dist_sess_h_atr < -1.0 AND volregime_atr_pctl < 70.0` |
| 18 | 710418 | short | 83 | `rsi_14 > 80.0 AND cci_14 > 100.0 AND ps_dist_sess_h_atr < 1.0 AND volregime_regime == 1.0` |
| 19 | 710419 | short | 134 | `rsi_14 > 75.0 AND stoch_14_3_3_k > 80.0 AND volregime_regime == 1.0` |

#### EA_AD_H1.mq5 (AUDUSD H1, InpMagic = 720100)

| Report # | Magic | Dir | Hold | Condition |
|---|---|---|---|---|
| 5 | 720105 | short | 12 | `ps_dist_pdh_atr < 0.5 AND cci_14 > 100.0 AND volregime_regime == 1.0` |
| 7 | 720107 | short | 10 | `ps_dist_pdh_atr < -1.0 AND rsi_7 > 75.0` |
| 8 | 720108 | short | 12 | `stoch_5_3_3_k > 80.0 AND ma_5_lwma < close AND cci_14 > 100.0 AND volregime_regime == 1.0` |
| 9 | 720109 | short | 12 | `ps_dist_pdh_atr < 0.5 AND cci_14 > 100.0 AND ma_10_lwma < close AND volregime_regime == 1.0` |
| 13 | 720113 | short | 6 | `rsi_7 > 80.0 AND ps_dist_pdh_atr < -1.0 AND volregime_atr_pctl > 20.0` |
| 19 | 720119 | short | 8 | `stoch_5_3_3_k > 70.0 AND cci_14 > 100.0 AND ma_5_lwma < close AND volregime_atr_pctl > 70.0` |

#### EA_AD_M30.mq5 (AUDUSD M30, InpMagic = 720200)

| Report # | Magic | Dir | Hold | Condition |
|---|---|---|---|---|
| 1 | 720201 | short | 24 | `rsi_14 > 70.0 AND ps_dist_pdh_atr < -1.0 AND stoch_14_3_3_k > 80.0 AND volregime_atr_ratio < 1.0` |
| 2 | 720202 | short | 24 | `rsi_14 > 70.0 AND ps_dist_pdh_atr < -1.0 AND stoch_14_3_3_k > 80.0 AND ma_5_ema < close AND volregime_atr_ratio < 1.0` |
| 3 | 720203 | long | 24 | `ps_dist_sess_h_atr < -1.0 AND ma_5_smma > close AND volregime_atr_pctl < 30.0` |
| 4 | 720204 | short | 22 | `rsi_14 > 70.0 AND ps_dist_pdh_atr < -0.5 AND stoch_14_3_3_k > 70.0 AND ma_5_ema < close AND volregime_atr_ratio < 1.0` |
| 5 | 720205 | short | 21 | `rsi_21 > 70.0 AND volregime_atr_pctl < 30.0` |
| 6 | 720206 | short | 22 | `rsi_14 > 70.0 AND ps_dist_pdh_atr < 0.5 AND volregime_atr_ratio < 0.8 AND mom_10 > -5.0` |
| 7 | 720207 | short | 21 | `rsi_21 > 70.0 AND stoch_14_3_3_k > 80.0 AND volregime_atr_pctl < 30.0` |
| 8 | 720208 | short | 23 | `rsi_7 > 75.0 AND volregime_atr_ratio < 0.8 AND mom_10 > -5.0` |
| 9 | 720209 | short | 23 | `rsi_14 > 70.0 AND ps_dist_pdh_atr < -0.5 AND stoch_14_3_3_k > 70.0 AND cci_14 > 50.0 AND volregime_atr_ratio < 1.0` |
| 10 | 720210 | short | 22 | `rsi_14 > 70.0 AND ps_dist_pdh_atr < -0.5 AND stoch_14_3_3_k > 70.0 AND cci_14 > 100.0 AND volregime_atr_ratio < 1.0` |
| 11 | 720211 | short | 23 | `rsi_7 > 75.0 AND ps_dist_pdh_atr < -0.5 AND stoch_5_3_3_k > 70.0 AND ma_5_sma < close` |
| 12 | 720212 | short | 23 | `ps_dist_pdh_atr < -2.0 AND ma_5_sma < close` |
| 13 | 720213 | short | 23 | `rsi_14 > 70.0 AND ps_dist_pdh_atr < -0.5 AND cci_14 > 100.0 AND volregime_atr_ratio < 1.0` |
| 17 | 720217 | short | 21 | `stoch_5_3_3_k > 70.0 AND ps_dist_pdh_atr < -2.0 AND cci_20 > 100.0 AND volregime_atr_ratio < 1.0` |
| 19 | 720219 | short | 24 | `rsi_7 > 80.0 AND ps_dist_sess_h_atr < 0.5 AND stoch_5_3_3_k > 70.0` |
| 20 | 720220 | short | 24 | `rsi_7 > 80.0 AND ps_dist_sess_h_atr < 0.5` |

### Condition atom -> MQL5 call -> buffer (atoms used in this batch)

| Atom | MQL5 call | Buffer |
|---|---|---|
| `rsi_7` | `iRSI(_Symbol, _Period, 7, PRICE_CLOSE)` | 0 |
| `stoch_5_3_3_k` | `iStochastic(_Symbol, _Period, 5, 3, 3, MODE_SMA, STO_LOWHIGH)` | 0 |
| `stoch_14_3_3_k` | `iStochastic(_Symbol, _Period, 14, 3, 3, MODE_SMA, STO_LOWHIGH)` | 0 |
| `cci_14` | `iCCI(_Symbol, _Period, 14, PRICE_TYPICAL)` | 0 |
| `cci_20` | `iCCI(_Symbol, _Period, 20, PRICE_TYPICAL)` | 0 |
| `ma_5_ema` | `iMA(_Symbol, _Period, 5, 0, MODE_EMA, PRICE_CLOSE)` | 0 |
| `ma_5_sma` | `iMA(_Symbol, _Period, 5, 0, MODE_SMA, PRICE_CLOSE)` | 0 |
| `ma_5_lwma` | `iMA(_Symbol, _Period, 5, 0, MODE_LWMA, PRICE_CLOSE)` | 0 |
| `ma_10_lwma` | `iMA(_Symbol, _Period, 10, 0, MODE_LWMA, PRICE_CLOSE)` | 0 |
| `mom_10` | `iMomentum(_Symbol, _Period, 10, PRICE_CLOSE)` | 0 |
| `volregime_atr_pctl` | `iCustom(_Symbol, _Period, "VolRegime_ATR")` | 0 |
| `volregime_atr_ratio` | `iCustom(_Symbol, _Period, "VolRegime_ATR")` | 5 |
| `volregime_regime` | `iCustom(_Symbol, _Period, "VolRegime_ATR")` | 6 |
| `ps_dist_pdh_atr` | `iCustom(_Symbol, _Period, "PriceStructure")` | 0 |
| `ps_dist_sess_h_atr` | `iCustom(_Symbol, _Period, "PriceStructure")` | 2 |
| `rsi_14` | `iRSI(_Symbol, _Period, 14, PRICE_CLOSE)` | 0 |
| `rsi_21` | `iRSI(_Symbol, _Period, 21, PRICE_CLOSE)` | 0 |
| `ma_5_smma` | `iMA(_Symbol, _Period, 5, 0, MODE_SMMA, PRICE_CLOSE)` | 0 |

`close` = `iClose(_Symbol, _Period, 1)`. Values read at shift 1, rounded to 6 decimals (like the CSV). `volregime_regime == N` is `MathRound(value) == N`.

## Batch 3: AUDUSD M15 / M5

### Strategies

#### EA_AD_M15.mq5 (AUDUSD M15, InpMagic = 720300)

| Report # | Magic | Dir | Hold | Condition |
|---|---|---|---|---|
| 4 | 720304 | short | 37 | `rsi_14 > 70.0 AND ps_dist_pdh_atr < -0.5 AND cci_20 > 100.0 AND ma_5_lwma < close AND volregime_atr_pctl > 80.0` |
| 5 | 720305 | short | 12 | `ps_dist_sess_h_atr < -2.0 AND ma_5_ema < close AND volregime_atr_pctl < 30.0` |
| 9 | 720309 | short | 47 | `stoch_14_3_3_k > 80.0 AND ps_dist_pdh_atr < -0.5 AND cci_14 > 100.0 AND volregime_regime == 1.0` |
| 10 | 720310 | short | 16 | `ps_dist_sess_h_atr < 0.5 AND stoch_14_3_3_k > 80.0 AND ma_5_lwma < close AND volregime_atr_ratio < 0.8` |
| 11 | 720311 | short | 7 | `ps_dist_sess_h_atr < -2.0 AND cci_20 > 100.0 AND ma_5_ema < close AND volregime_atr_pctl < 20.0` |
| 12 | 720312 | short | 16 | `ps_dist_sess_h_atr < 0.5 AND stoch_14_3_3_k > 80.0 AND cci_14 > 50.0 AND ma_5_lwma < close AND volregime_atr_ratio < 0.8` |
| 14 | 720314 | short | 16 | `ps_dist_sess_h_atr < 0.5 AND stoch_14_3_3_k > 80.0 AND ma_5_ema < close AND volregime_atr_ratio < 0.8` |
| 15 | 720315 | short | 16 | `ps_dist_sess_h_atr < 0.5 AND cci_20 > 100.0 AND volregime_atr_ratio < 0.8` |
| 16 | 720316 | short | 37 | `stoch_14_3_3_k > 80.0 AND ps_dist_sess_h_atr < -1.0 AND ma_5_ema < close AND volregime_atr_ratio < 0.8` |
| 17 | 720317 | short | 7 | `ps_dist_sess_h_atr < -2.0 AND cci_20 > 100.0 AND volregime_atr_pctl < 20.0` |
| 19 | 720319 | short | 17 | `stoch_14_3_3_k > 80.0 AND ps_dist_sess_h_atr < -1.0 AND ma_5_lwma < close AND volregime_atr_ratio < 0.8` |
| 20 | 720320 | short | 48 | `ps_dist_pdh_atr < -2.0 AND cci_20 > 100.0 AND stoch_5_3_3_k > 70.0 AND ma_5_lwma < close` |

#### EA_AD_M5.mq5 (AUDUSD M5, InpMagic = 720400)

| Report # | Magic | Dir | Hold | Condition |
|---|---|---|---|---|
| 3 | 720403 | short | 74 | `rsi_7 > 80.0 AND stoch_14_3_3_k > 80.0 AND ps_dist_sess_h_atr < -2.0 AND volregime_atr_pctl < 30.0` |
| 4 | 720404 | short | 78 | `stoch_5_3_3_k > 80.0 AND ps_dist_pdh_atr < -1.0 AND volregime_atr_ratio > 1.0` |
| 5 | 720405 | short | 96 | `rsi_14 > 75.0 AND cci_14 > 100.0 AND stoch_5_3_3_k > 80.0 AND ps_dist_sess_h_atr < -1.0 AND volregime_atr_pctl < 30.0` |
| 6 | 720406 | short | 141 | `rsi_21 > 75.0 AND ps_dist_sess_h_atr < -2.0` |
| 7 | 720407 | short | 74 | `rsi_7 > 80.0 AND stoch_5_3_3_k > 80.0 AND ps_dist_sess_h_atr < -2.0 AND volregime_atr_pctl < 30.0` |
| 8 | 720408 | short | 104 | `rsi_14 > 75.0 AND stoch_14_3_3_k > 80.0 AND ps_dist_sess_h_atr < -2.0 AND volregime_atr_pctl < 30.0` |
| 9 | 720409 | short | 96 | `rsi_14 > 75.0 AND cci_14 > 100.0 AND ps_dist_sess_h_atr < -1.0 AND volregime_atr_pctl < 30.0` |
| 10 | 720410 | short | 140 | `rsi_7 > 80.0 AND stoch_14_3_3_k > 80.0 AND ps_dist_sess_h_atr < -0.5 AND volregime_atr_pctl < 20.0` |
| 14 | 720414 | short | 141 | `rsi_21 > 75.0 AND stoch_14_3_3_k > 80.0 AND ps_dist_sess_h_atr < -2.0` |
| 16 | 720416 | short | 104 | `rsi_14 > 75.0 AND stoch_5_3_3_k > 80.0 AND ps_dist_sess_h_atr < -2.0 AND volregime_atr_ratio > 1.2` |
| 17 | 720417 | short | 78 | `cci_20 > 100.0 AND stoch_5_3_3_k > 80.0 AND ps_dist_pdh_atr < -1.0 AND volregime_atr_ratio > 1.0` |
| 18 | 720418 | short | 109 | `stoch_5_3_3_k > 80.0 AND ps_dist_pdh_atr < -2.0 AND volregime_regime == 1.0` |
| 19 | 720419 | short | 144 | `stoch_5_3_3_k > 80.0 AND ma_5_smma < close AND ps_dist_pdh_atr < -2.0 AND volregime_regime == 1.0` |

### Condition atom -> MQL5 call -> buffer (atoms used in this batch)

| Atom | MQL5 call | Buffer |
|---|---|---|
| `rsi_7` | `iRSI(_Symbol, _Period, 7, PRICE_CLOSE)` | 0 |
| `stoch_5_3_3_k` | `iStochastic(_Symbol, _Period, 5, 3, 3, MODE_SMA, STO_LOWHIGH)` | 0 |
| `stoch_14_3_3_k` | `iStochastic(_Symbol, _Period, 14, 3, 3, MODE_SMA, STO_LOWHIGH)` | 0 |
| `cci_14` | `iCCI(_Symbol, _Period, 14, PRICE_TYPICAL)` | 0 |
| `cci_20` | `iCCI(_Symbol, _Period, 20, PRICE_TYPICAL)` | 0 |
| `ma_5_ema` | `iMA(_Symbol, _Period, 5, 0, MODE_EMA, PRICE_CLOSE)` | 0 |
| `ma_5_lwma` | `iMA(_Symbol, _Period, 5, 0, MODE_LWMA, PRICE_CLOSE)` | 0 |
| `volregime_atr_pctl` | `iCustom(_Symbol, _Period, "VolRegime_ATR")` | 0 |
| `volregime_atr_ratio` | `iCustom(_Symbol, _Period, "VolRegime_ATR")` | 5 |
| `volregime_regime` | `iCustom(_Symbol, _Period, "VolRegime_ATR")` | 6 |
| `ps_dist_pdh_atr` | `iCustom(_Symbol, _Period, "PriceStructure")` | 0 |
| `ps_dist_sess_h_atr` | `iCustom(_Symbol, _Period, "PriceStructure")` | 2 |
| `rsi_14` | `iRSI(_Symbol, _Period, 14, PRICE_CLOSE)` | 0 |
| `rsi_21` | `iRSI(_Symbol, _Period, 21, PRICE_CLOSE)` | 0 |
| `ma_5_smma` | `iMA(_Symbol, _Period, 5, 0, MODE_SMMA, PRICE_CLOSE)` | 0 |

`close` = `iClose(_Symbol, _Period, 1)`. Values read at shift 1, rounded to 6 decimals (like the CSV). `volregime_regime == N` is `MathRound(value) == N`.

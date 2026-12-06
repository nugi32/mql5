//+------------------------------------------------------------------+
//| EA_GU_M15.mq5
//| GBPUSD M15: 16 rule-based strategies in one EA.
//| Generated from the Python edge-search pipeline conditions.
//| Indicator calls/buffers are copied from DataExporter.mq5.
//| STATUS: NOT COMPILED, NOT TESTED.
//+------------------------------------------------------------------+
#property copyright   "Edge EAs"
#property version     "1.00"
#property description "GBPUSD M15 - 16 strategies, one position per strategy (magic = InpMagic + report number)"
#property description "Needs a HEDGING account. Signals read at shift 1, entry at market on new bar."
#property tester_indicator "VolRegime_ATR.ex5"
#property tester_indicator "PriceStructure.ex5"

#include <Trade\Trade.mqh>

#define CUSTOM_IND_VOLREGIME    "VolRegime_ATR"
#define CUSTOM_IND_PRICESTRUCT  "PriceStructure"
#define EXPECTED_SYMBOL         "GBPUSD"
#define EXPECTED_TF             PERIOD_M15
#define STRAT_COUNT             16

//--- General inputs
input group "=== General ==="
input double InpLots           = 0.1;       // Lot size (fixed)
input long   InpMagic          = 710300;     // Magic base (strategy magic = base + report number)
input int    InpDeviation      = 20;        // Max deviation (points)
input string InpComment        = "GU_M15"; // Order comment prefix
input bool   InpRequireHedging = true;      // Refuse to run on a netting account

//--- Per-strategy inputs
input group "=== Strategy 01 - short - default hold 44 bars ==="
input bool InpEnable_01   = true;
input int  InpHoldBars_01 = 44;

input group "=== Strategy 02 - short - default hold 44 bars ==="
input bool InpEnable_02   = true;
input int  InpHoldBars_02 = 44;

input group "=== Strategy 03 - short - default hold 48 bars ==="
input bool InpEnable_03   = true;
input int  InpHoldBars_03 = 48;

input group "=== Strategy 04 - short - default hold 44 bars ==="
input bool InpEnable_04   = true;
input int  InpHoldBars_04 = 44;

input group "=== Strategy 05 - short - default hold 48 bars ==="
input bool InpEnable_05   = true;
input int  InpHoldBars_05 = 48;

input group "=== Strategy 06 - short - default hold 48 bars ==="
input bool InpEnable_06   = true;
input int  InpHoldBars_06 = 48;

input group "=== Strategy 07 - short - default hold 47 bars ==="
input bool InpEnable_07   = true;
input int  InpHoldBars_07 = 47;

input group "=== Strategy 08 - short - default hold 47 bars ==="
input bool InpEnable_08   = true;
input int  InpHoldBars_08 = 47;

input group "=== Strategy 09 - short - default hold 47 bars ==="
input bool InpEnable_09   = true;
input int  InpHoldBars_09 = 47;

input group "=== Strategy 10 - short - default hold 47 bars ==="
input bool InpEnable_10   = true;
input int  InpHoldBars_10 = 47;

input group "=== Strategy 11 - short - default hold 47 bars ==="
input bool InpEnable_11   = true;
input int  InpHoldBars_11 = 47;

input group "=== Strategy 13 - short - default hold 47 bars ==="
input bool InpEnable_13   = true;
input int  InpHoldBars_13 = 47;

input group "=== Strategy 15 - short - default hold 44 bars ==="
input bool InpEnable_15   = true;
input int  InpHoldBars_15 = 44;

input group "=== Strategy 16 - short - default hold 46 bars ==="
input bool InpEnable_16   = true;
input int  InpHoldBars_16 = 46;

input group "=== Strategy 17 - short - default hold 44 bars ==="
input bool InpEnable_17   = true;
input int  InpHoldBars_17 = 44;

input group "=== Strategy 18 - short - default hold 44 bars ==="
input bool InpEnable_18   = true;
input int  InpHoldBars_18 = 44;

//--- Atoms (one per exported CSV column used by the conditions)
enum ENUM_ATOM
  {
   A_STOCH14_K,
   A_CCI20,
   A_PS_SESS_H,
   A_MA5_EMA,
   A_VR_PCTL,
   A_CCI14,
   A_VR_REGIME,
   A_STOCH5_K,
   A_RSI7,
   A_PS_PDH,
   A_VR_RATIO,
   A_MA5_LWMA,
   ATOM_COUNT
  };

struct AtomInfo
  {
   string name;
   int    handle;
   int    buffer;
  };

struct StrategyInfo
  {
   int    num;       // report number
   bool   is_long;
   bool   enabled;
   int    hold;      // hold in bars
   long   magic;
  };

CTrade       trade;
AtomInfo     g_atoms[];
double       g_val[];
bool         g_ok[];
StrategyInfo g_s[];
double       g_close    = 0.0;
datetime     g_last_bar = 0;

//--- Indicator handles
int h_stoch14 = INVALID_HANDLE;
int h_cci20 = INVALID_HANDLE;
int h_pricestruct = INVALID_HANDLE;
int h_ma5ema = INVALID_HANDLE;
int h_volregime = INVALID_HANDLE;
int h_cci14 = INVALID_HANDLE;
int h_stoch5 = INVALID_HANDLE;
int h_rsi7 = INVALID_HANDLE;
int h_ma5lwma = INVALID_HANDLE;

//+------------------------------------------------------------------+
void SetAtom(const int id, const string name, const int handle, const int buffer)
  {
   g_atoms[id].name   = name;
   g_atoms[id].handle = handle;
   g_atoms[id].buffer = buffer;
  }

//+------------------------------------------------------------------+
void ReleaseHandles()
  {
   if(h_stoch14 != INVALID_HANDLE) { IndicatorRelease(h_stoch14); h_stoch14 = INVALID_HANDLE; }
   if(h_cci20 != INVALID_HANDLE) { IndicatorRelease(h_cci20); h_cci20 = INVALID_HANDLE; }
   if(h_pricestruct != INVALID_HANDLE) { IndicatorRelease(h_pricestruct); h_pricestruct = INVALID_HANDLE; }
   if(h_ma5ema != INVALID_HANDLE) { IndicatorRelease(h_ma5ema); h_ma5ema = INVALID_HANDLE; }
   if(h_volregime != INVALID_HANDLE) { IndicatorRelease(h_volregime); h_volregime = INVALID_HANDLE; }
   if(h_cci14 != INVALID_HANDLE) { IndicatorRelease(h_cci14); h_cci14 = INVALID_HANDLE; }
   if(h_stoch5 != INVALID_HANDLE) { IndicatorRelease(h_stoch5); h_stoch5 = INVALID_HANDLE; }
   if(h_rsi7 != INVALID_HANDLE) { IndicatorRelease(h_rsi7); h_rsi7 = INVALID_HANDLE; }
   if(h_ma5lwma != INVALID_HANDLE) { IndicatorRelease(h_ma5lwma); h_ma5lwma = INVALID_HANDLE; }
  }

//+------------------------------------------------------------------+
int OnInit()
  {
   if(InpRequireHedging &&
      (ENUM_ACCOUNT_MARGIN_MODE)AccountInfoInteger(ACCOUNT_MARGIN_MODE) != ACCOUNT_MARGIN_MODE_RETAIL_HEDGING)
     {
      Print("ERROR: this EA runs several strategies on one symbol and needs a HEDGING account.");
      return(INIT_FAILED);
     }
   if(StringFind(_Symbol, EXPECTED_SYMBOL) != 0)
      Print("WARNING: conditions were researched on ", EXPECTED_SYMBOL, ", chart symbol is ", _Symbol);
   if(_Period != EXPECTED_TF)
      Print("WARNING: conditions were researched on ", EnumToString(EXPECTED_TF), ", chart timeframe is ", EnumToString(_Period));

   //--- strategies
   ArrayResize(g_s, STRAT_COUNT);
   g_s[0].num = 1; g_s[0].is_long = false; g_s[0].enabled = InpEnable_01; g_s[0].hold = InpHoldBars_01; g_s[0].magic = InpMagic + 1;
   g_s[1].num = 2; g_s[1].is_long = false; g_s[1].enabled = InpEnable_02; g_s[1].hold = InpHoldBars_02; g_s[1].magic = InpMagic + 2;
   g_s[2].num = 3; g_s[2].is_long = false; g_s[2].enabled = InpEnable_03; g_s[2].hold = InpHoldBars_03; g_s[2].magic = InpMagic + 3;
   g_s[3].num = 4; g_s[3].is_long = false; g_s[3].enabled = InpEnable_04; g_s[3].hold = InpHoldBars_04; g_s[3].magic = InpMagic + 4;
   g_s[4].num = 5; g_s[4].is_long = false; g_s[4].enabled = InpEnable_05; g_s[4].hold = InpHoldBars_05; g_s[4].magic = InpMagic + 5;
   g_s[5].num = 6; g_s[5].is_long = false; g_s[5].enabled = InpEnable_06; g_s[5].hold = InpHoldBars_06; g_s[5].magic = InpMagic + 6;
   g_s[6].num = 7; g_s[6].is_long = false; g_s[6].enabled = InpEnable_07; g_s[6].hold = InpHoldBars_07; g_s[6].magic = InpMagic + 7;
   g_s[7].num = 8; g_s[7].is_long = false; g_s[7].enabled = InpEnable_08; g_s[7].hold = InpHoldBars_08; g_s[7].magic = InpMagic + 8;
   g_s[8].num = 9; g_s[8].is_long = false; g_s[8].enabled = InpEnable_09; g_s[8].hold = InpHoldBars_09; g_s[8].magic = InpMagic + 9;
   g_s[9].num = 10; g_s[9].is_long = false; g_s[9].enabled = InpEnable_10; g_s[9].hold = InpHoldBars_10; g_s[9].magic = InpMagic + 10;
   g_s[10].num = 11; g_s[10].is_long = false; g_s[10].enabled = InpEnable_11; g_s[10].hold = InpHoldBars_11; g_s[10].magic = InpMagic + 11;
   g_s[11].num = 13; g_s[11].is_long = false; g_s[11].enabled = InpEnable_13; g_s[11].hold = InpHoldBars_13; g_s[11].magic = InpMagic + 13;
   g_s[12].num = 15; g_s[12].is_long = false; g_s[12].enabled = InpEnable_15; g_s[12].hold = InpHoldBars_15; g_s[12].magic = InpMagic + 15;
   g_s[13].num = 16; g_s[13].is_long = false; g_s[13].enabled = InpEnable_16; g_s[13].hold = InpHoldBars_16; g_s[13].magic = InpMagic + 16;
   g_s[14].num = 17; g_s[14].is_long = false; g_s[14].enabled = InpEnable_17; g_s[14].hold = InpHoldBars_17; g_s[14].magic = InpMagic + 17;
   g_s[15].num = 18; g_s[15].is_long = false; g_s[15].enabled = InpEnable_18; g_s[15].hold = InpHoldBars_18; g_s[15].magic = InpMagic + 18;
   for(int i = 0; i < STRAT_COUNT; i++)
     {
      if(g_s[i].hold < 1)
        {
         Print("ERROR: hold bars must be >= 1 (strategy ", g_s[i].num, ")");
         return(INIT_PARAMETERS_INCORRECT);
        }
     }

   //--- indicator handles (same calls as DataExporter.mq5)
   h_stoch14 = iStochastic(_Symbol, _Period, 14, 3, 3, MODE_SMA, STO_LOWHIGH);
   if(h_stoch14 == INVALID_HANDLE)
     {
      Print("ERROR: cannot create indicator 'stoch14', error ", GetLastError());
      return(INIT_FAILED);
     }
   h_cci20 = iCCI(_Symbol, _Period, 20, PRICE_TYPICAL);
   if(h_cci20 == INVALID_HANDLE)
     {
      Print("ERROR: cannot create indicator 'cci20', error ", GetLastError());
      return(INIT_FAILED);
     }
   h_pricestruct = iCustom(_Symbol, _Period, CUSTOM_IND_PRICESTRUCT);
   if(h_pricestruct == INVALID_HANDLE)
     {
      Print("ERROR: cannot create indicator 'pricestruct', error ", GetLastError());
      return(INIT_FAILED);
     }
   h_ma5ema = iMA(_Symbol, _Period, 5, 0, MODE_EMA, PRICE_CLOSE);
   if(h_ma5ema == INVALID_HANDLE)
     {
      Print("ERROR: cannot create indicator 'ma5ema', error ", GetLastError());
      return(INIT_FAILED);
     }
   h_volregime = iCustom(_Symbol, _Period, CUSTOM_IND_VOLREGIME);
   if(h_volregime == INVALID_HANDLE)
     {
      Print("ERROR: cannot create indicator 'volregime', error ", GetLastError());
      return(INIT_FAILED);
     }
   h_cci14 = iCCI(_Symbol, _Period, 14, PRICE_TYPICAL);
   if(h_cci14 == INVALID_HANDLE)
     {
      Print("ERROR: cannot create indicator 'cci14', error ", GetLastError());
      return(INIT_FAILED);
     }
   h_stoch5 = iStochastic(_Symbol, _Period, 5, 3, 3, MODE_SMA, STO_LOWHIGH);
   if(h_stoch5 == INVALID_HANDLE)
     {
      Print("ERROR: cannot create indicator 'stoch5', error ", GetLastError());
      return(INIT_FAILED);
     }
   h_rsi7 = iRSI(_Symbol, _Period, 7, PRICE_CLOSE);
   if(h_rsi7 == INVALID_HANDLE)
     {
      Print("ERROR: cannot create indicator 'rsi7', error ", GetLastError());
      return(INIT_FAILED);
     }
   h_ma5lwma = iMA(_Symbol, _Period, 5, 0, MODE_LWMA, PRICE_CLOSE);
   if(h_ma5lwma == INVALID_HANDLE)
     {
      Print("ERROR: cannot create indicator 'ma5lwma', error ", GetLastError());
      return(INIT_FAILED);
     }

   //--- atoms: column name, handle, buffer
   ArrayResize(g_atoms, ATOM_COUNT);
   ArrayResize(g_val,   ATOM_COUNT);
   ArrayResize(g_ok,    ATOM_COUNT);
   SetAtom(A_STOCH14_K, "stoch_14_3_3_k", h_stoch14, 0);
   SetAtom(A_CCI20, "cci_20", h_cci20, 0);
   SetAtom(A_PS_SESS_H, "ps_dist_sess_h_atr", h_pricestruct, 2);
   SetAtom(A_MA5_EMA, "ma_5_ema", h_ma5ema, 0);
   SetAtom(A_VR_PCTL, "volregime_atr_pctl", h_volregime, 0);
   SetAtom(A_CCI14, "cci_14", h_cci14, 0);
   SetAtom(A_VR_REGIME, "volregime_regime", h_volregime, 6);
   SetAtom(A_STOCH5_K, "stoch_5_3_3_k", h_stoch5, 0);
   SetAtom(A_RSI7, "rsi_7", h_rsi7, 0);
   SetAtom(A_PS_PDH, "ps_dist_pdh_atr", h_pricestruct, 0);
   SetAtom(A_VR_RATIO, "volregime_atr_ratio", h_volregime, 5);
   SetAtom(A_MA5_LWMA, "ma_5_lwma", h_ma5lwma, 0);

   trade.SetDeviationInPoints(InpDeviation);
   trade.SetTypeFillingBySymbol(_Symbol);

   for(int i = 0; i < STRAT_COUNT; i++)
      PrintFormat("Strategy %02d | %s | hold %d bars | magic %I64d | %s",
                  g_s[i].num, (g_s[i].is_long ? "long" : "short"), g_s[i].hold,
                  g_s[i].magic, (g_s[i].enabled ? "ENABLED" : "disabled"));
   return(INIT_SUCCEEDED);
  }

//+------------------------------------------------------------------+
void OnDeinit(const int reason)
  {
   ReleaseHandles();
  }

//+------------------------------------------------------------------+
//| Read every atom at shift 1 (same validity rules and 6-decimal    |
//| rounding as the CSV written by DataExporter.mq5)                 |
//+------------------------------------------------------------------+
void ReadAtoms()
  {
   double b[1];
   for(int a = 0; a < ATOM_COUNT; a++)
     {
      g_ok[a]  = false;
      g_val[a] = 0.0;
      if(g_atoms[a].handle == INVALID_HANDLE)
         continue;
      if(CopyBuffer(g_atoms[a].handle, g_atoms[a].buffer, 1, 1, b) != 1)
         continue;
      double v = b[0];
      if(!MathIsValidNumber(v) || v == EMPTY_VALUE || MathAbs(v) >= 1.0e300)
         continue;
      g_val[a] = NormalizeDouble(v, 6);
      g_ok[a]  = true;
     }
  }

//--- Comparison helpers: a missing value makes the condition false (CSV "NaN")
bool Gt(const int a, const double x)    { return(g_ok[a] && g_val[a] > x); }
bool Lt(const int a, const double x)    { return(g_ok[a] && g_val[a] < x); }
bool IsInt(const int a, const double x) { return(g_ok[a] && MathRound(g_val[a]) == x); }

//+------------------------------------------------------------------+
//| Entry conditions (verbatim from the pipeline reports)            |
//+------------------------------------------------------------------+
// #1: stoch_14_3_3_k > 70.0 AND cci_20 > 100.0 AND ps_dist_sess_h_atr < -2.0 AND ma_5_ema < close AND volregime_atr_pctl < 30.0 (short, hold 44)
bool Sig_01()
  {
   return(Gt(A_STOCH14_K, 70.0)
          && Gt(A_CCI20, 100.0)
          && Lt(A_PS_SESS_H, -2.0)
          && Lt(A_MA5_EMA, g_close)
          && Lt(A_VR_PCTL, 30.0));
  }

// #2: stoch_14_3_3_k > 70.0 AND cci_14 > 100.0 AND ps_dist_sess_h_atr < -2.0 AND ma_5_ema < close AND volregime_regime == 0.0 (short, hold 44)
bool Sig_02()
  {
   return(Gt(A_STOCH14_K, 70.0)
          && Gt(A_CCI14, 100.0)
          && Lt(A_PS_SESS_H, -2.0)
          && Lt(A_MA5_EMA, g_close)
          && IsInt(A_VR_REGIME, 0.0));
  }

// #3: stoch_14_3_3_k > 80.0 AND cci_14 > 50.0 AND ps_dist_sess_h_atr < -2.0 AND volregime_atr_pctl < 30.0 (short, hold 48)
bool Sig_03()
  {
   return(Gt(A_STOCH14_K, 80.0)
          && Gt(A_CCI14, 50.0)
          && Lt(A_PS_SESS_H, -2.0)
          && Lt(A_VR_PCTL, 30.0));
  }

// #4: stoch_5_3_3_k > 70.0 AND cci_14 > 50.0 AND ps_dist_sess_h_atr < -2.0 AND volregime_atr_pctl < 30.0 (short, hold 44)
bool Sig_04()
  {
   return(Gt(A_STOCH5_K, 70.0)
          && Gt(A_CCI14, 50.0)
          && Lt(A_PS_SESS_H, -2.0)
          && Lt(A_VR_PCTL, 30.0));
  }

// #5: rsi_7 > 80.0 AND stoch_5_3_3_k > 70.0 AND ps_dist_pdh_atr < -2.0 AND volregime_atr_ratio < 1.0 (short, hold 48)
bool Sig_05()
  {
   return(Gt(A_RSI7, 80.0)
          && Gt(A_STOCH5_K, 70.0)
          && Lt(A_PS_PDH, -2.0)
          && Lt(A_VR_RATIO, 1.0));
  }

// #6: rsi_7 > 80.0 AND stoch_14_3_3_k > 80.0 AND ps_dist_pdh_atr < -2.0 AND volregime_atr_ratio < 1.0 (short, hold 48)
bool Sig_06()
  {
   return(Gt(A_RSI7, 80.0)
          && Gt(A_STOCH14_K, 80.0)
          && Lt(A_PS_PDH, -2.0)
          && Lt(A_VR_RATIO, 1.0));
  }

// #7: rsi_7 > 70.0 AND ma_5_ema < close AND ps_dist_pdh_atr < -0.5 AND volregime_atr_pctl < 30.0 (short, hold 47)
bool Sig_07()
  {
   return(Gt(A_RSI7, 70.0)
          && Lt(A_MA5_EMA, g_close)
          && Lt(A_PS_PDH, -0.5)
          && Lt(A_VR_PCTL, 30.0));
  }

// #8: stoch_5_3_3_k > 80.0 AND cci_14 > 50.0 AND ma_5_ema < close AND ps_dist_sess_h_atr < -0.5 AND volregime_atr_pctl < 30.0 (short, hold 47)
bool Sig_08()
  {
   return(Gt(A_STOCH5_K, 80.0)
          && Gt(A_CCI14, 50.0)
          && Lt(A_MA5_EMA, g_close)
          && Lt(A_PS_SESS_H, -0.5)
          && Lt(A_VR_PCTL, 30.0));
  }

// #9: stoch_14_3_3_k > 80.0 AND cci_14 > 50.0 AND ma_5_ema < close AND ps_dist_sess_h_atr < -0.5 AND volregime_atr_pctl < 30.0 (short, hold 47)
bool Sig_09()
  {
   return(Gt(A_STOCH14_K, 80.0)
          && Gt(A_CCI14, 50.0)
          && Lt(A_MA5_EMA, g_close)
          && Lt(A_PS_SESS_H, -0.5)
          && Lt(A_VR_PCTL, 30.0));
  }

// #10: stoch_14_3_3_k > 80.0 AND ma_5_ema < close AND ps_dist_sess_h_atr < -0.5 AND volregime_atr_pctl < 30.0 (short, hold 47)
bool Sig_10()
  {
   return(Gt(A_STOCH14_K, 80.0)
          && Lt(A_MA5_EMA, g_close)
          && Lt(A_PS_SESS_H, -0.5)
          && Lt(A_VR_PCTL, 30.0));
  }

// #11: stoch_14_3_3_k > 80.0 AND cci_20 > 100.0 AND ma_5_ema < close AND ps_dist_sess_h_atr < -0.5 AND volregime_atr_pctl < 30.0 (short, hold 47)
bool Sig_11()
  {
   return(Gt(A_STOCH14_K, 80.0)
          && Gt(A_CCI20, 100.0)
          && Lt(A_MA5_EMA, g_close)
          && Lt(A_PS_SESS_H, -0.5)
          && Lt(A_VR_PCTL, 30.0));
  }

// #13: rsi_7 > 70.0 AND ma_5_ema < close AND ps_dist_sess_h_atr < -0.5 AND volregime_atr_pctl < 30.0 (short, hold 47)
bool Sig_13()
  {
   return(Gt(A_RSI7, 70.0)
          && Lt(A_MA5_EMA, g_close)
          && Lt(A_PS_SESS_H, -0.5)
          && Lt(A_VR_PCTL, 30.0));
  }

// #15: stoch_5_3_3_k > 80.0 AND cci_20 > 100.0 AND ps_dist_sess_h_atr < -2.0 AND volregime_regime == 1.0 (short, hold 44)
bool Sig_15()
  {
   return(Gt(A_STOCH5_K, 80.0)
          && Gt(A_CCI20, 100.0)
          && Lt(A_PS_SESS_H, -2.0)
          && IsInt(A_VR_REGIME, 1.0));
  }

// #16: stoch_5_3_3_k > 80.0 AND cci_20 > 100.0 AND ps_dist_sess_h_atr < -2.0 AND ma_5_lwma < close AND volregime_regime == 1.0 (short, hold 46)
bool Sig_16()
  {
   return(Gt(A_STOCH5_K, 80.0)
          && Gt(A_CCI20, 100.0)
          && Lt(A_PS_SESS_H, -2.0)
          && Lt(A_MA5_LWMA, g_close)
          && IsInt(A_VR_REGIME, 1.0));
  }

// #17: stoch_5_3_3_k > 80.0 AND cci_14 > 100.0 AND ps_dist_sess_h_atr < -2.0 AND volregime_regime == 1.0 (short, hold 44)
bool Sig_17()
  {
   return(Gt(A_STOCH5_K, 80.0)
          && Gt(A_CCI14, 100.0)
          && Lt(A_PS_SESS_H, -2.0)
          && IsInt(A_VR_REGIME, 1.0));
  }

// #18: stoch_5_3_3_k > 80.0 AND cci_14 > 100.0 AND ps_dist_sess_h_atr < -2.0 AND ma_5_lwma < close AND volregime_regime == 1.0 (short, hold 44)
bool Sig_18()
  {
   return(Gt(A_STOCH5_K, 80.0)
          && Gt(A_CCI14, 100.0)
          && Lt(A_PS_SESS_H, -2.0)
          && Lt(A_MA5_LWMA, g_close)
          && IsInt(A_VR_REGIME, 1.0));
  }


bool Signal(const int num)
  {
   switch(num)
     {
      case 1: return(Sig_01());
      case 2: return(Sig_02());
      case 3: return(Sig_03());
      case 4: return(Sig_04());
      case 5: return(Sig_05());
      case 6: return(Sig_06());
      case 7: return(Sig_07());
      case 8: return(Sig_08());
      case 9: return(Sig_09());
      case 10: return(Sig_10());
      case 11: return(Sig_11());
      case 13: return(Sig_13());
      case 15: return(Sig_15());
      case 16: return(Sig_16());
      case 17: return(Sig_17());
      case 18: return(Sig_18());
     }
   return(false);
  }

//+------------------------------------------------------------------+
bool FindPosition(const long magic, ulong &ticket, datetime &open_time)
  {
   for(int k = PositionsTotal() - 1; k >= 0; k--)
     {
      ulong t = PositionGetTicket(k);
      if(t == 0)
         continue;
      if(PositionGetString(POSITION_SYMBOL) != _Symbol)
         continue;
      if(PositionGetInteger(POSITION_MAGIC) != magic)
         continue;
      ticket    = t;
      open_time = (datetime)PositionGetInteger(POSITION_TIME);
      return(true);
     }
   return(false);
  }

//+------------------------------------------------------------------+
void ProcessStrategy(const int i, const bool data_ok)
  {
   ulong    ticket    = 0;
   datetime open_time = 0;
   bool     has_pos   = FindPosition(g_s[i].magic, ticket, open_time);

   //--- 1) time exit: counted in bars, not in elapsed time
   if(has_pos)
     {
      int held = iBarShift(_Symbol, _Period, open_time);
      if(held >= g_s[i].hold)
        {
         if(trade.PositionClose(ticket))
            has_pos = false;
         else
            PrintFormat("Strategy %02d: close failed, retcode %u (%s)", g_s[i].num,
                        trade.ResultRetcode(), trade.ResultRetcodeDescription());
        }
     }
   if(has_pos)
      return;

   //--- 2) entry (also right after an exit on this same bar)
   if(!data_ok)
      return;
   if(!Signal(g_s[i].num))
      return;

   trade.SetExpertMagicNumber((ulong)g_s[i].magic);
   string cmt = InpComment + "_" + StringFormat("%02d", g_s[i].num);
   bool sent = g_s[i].is_long ? trade.Buy(InpLots, _Symbol, 0.0, 0.0, 0.0, cmt)
                              : trade.Sell(InpLots, _Symbol, 0.0, 0.0, 0.0, cmt);
   if(!sent)
      PrintFormat("Strategy %02d: open failed, retcode %u (%s)", g_s[i].num,
                  trade.ResultRetcode(), trade.ResultRetcodeDescription());
  }

//+------------------------------------------------------------------+
void OnTick()
  {
   datetime bar0 = iTime(_Symbol, _Period, 0);
   if(bar0 == 0 || bar0 == g_last_bar)
      return;
   g_last_bar = bar0;

   g_close = NormalizeDouble(iClose(_Symbol, _Period, 1), 6);
   bool data_ok = (g_close > 0.0);
   ReadAtoms();

   for(int i = 0; i < STRAT_COUNT; i++)
     {
      if(!g_s[i].enabled)
         continue;
      ProcessStrategy(i, data_ok);
     }
  }
//+------------------------------------------------------------------+

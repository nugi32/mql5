//+------------------------------------------------------------------+
//| EA_GU_H1.mq5
//| GBPUSD H1: 3 rule-based strategies in one EA.
//| Generated from the Python edge-search pipeline conditions.
//| Indicator calls/buffers are copied from DataExporter.mq5.
//| STATUS: NOT COMPILED, NOT TESTED.
//+------------------------------------------------------------------+
#property copyright   "Edge EAs"
#property version     "1.00"
#property description "GBPUSD H1 - 3 strategies, one position per strategy (magic = InpMagic + report number)"
#property description "Needs a HEDGING account. Signals read at shift 1, entry at market on new bar."
#property tester_indicator "VolRegime_ATR.ex5"
#property tester_indicator "PriceStructure.ex5"

#include <Trade\Trade.mqh>

#define CUSTOM_IND_VOLREGIME    "VolRegime_ATR"
#define CUSTOM_IND_PRICESTRUCT  "PriceStructure"
#define EXPECTED_SYMBOL         "GBPUSD"
#define EXPECTED_TF             PERIOD_H1
#define STRAT_COUNT             3

//--- General inputs
input group "=== General ==="
input double InpLots           = 0.1;       // Lot size (fixed)
input long   InpMagic          = 710100;     // Magic base (strategy magic = base + report number)
input int    InpDeviation      = 20;        // Max deviation (points)
input string InpComment        = "GU_H1"; // Order comment prefix
input bool   InpRequireHedging = true;      // Refuse to run on a netting account

//--- Per-strategy inputs
input group "=== Strategy 01 - short - default hold 12 bars ==="
input bool InpEnable_01   = true;
input int  InpHoldBars_01 = 12;

input group "=== Strategy 08 - short - default hold 12 bars ==="
input bool InpEnable_08   = true;
input int  InpHoldBars_08 = 12;

input group "=== Strategy 10 - short - default hold 2 bars ==="
input bool InpEnable_10   = true;
input int  InpHoldBars_10 = 2;

//--- Atoms (one per exported CSV column used by the conditions)
enum ENUM_ATOM
  {
   A_PS_SESS_H,
   A_STOCH5_K,
   A_VR_RATIO,
   A_MA5_LWMA,
   A_PS_PDH,
   A_STOCH14_K,
   A_CCI14,
   A_VR_PCTL,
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
int h_pricestruct = INVALID_HANDLE;
int h_stoch5 = INVALID_HANDLE;
int h_volregime = INVALID_HANDLE;
int h_ma5lwma = INVALID_HANDLE;
int h_stoch14 = INVALID_HANDLE;
int h_cci14 = INVALID_HANDLE;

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
   if(h_pricestruct != INVALID_HANDLE) { IndicatorRelease(h_pricestruct); h_pricestruct = INVALID_HANDLE; }
   if(h_stoch5 != INVALID_HANDLE) { IndicatorRelease(h_stoch5); h_stoch5 = INVALID_HANDLE; }
   if(h_volregime != INVALID_HANDLE) { IndicatorRelease(h_volregime); h_volregime = INVALID_HANDLE; }
   if(h_ma5lwma != INVALID_HANDLE) { IndicatorRelease(h_ma5lwma); h_ma5lwma = INVALID_HANDLE; }
   if(h_stoch14 != INVALID_HANDLE) { IndicatorRelease(h_stoch14); h_stoch14 = INVALID_HANDLE; }
   if(h_cci14 != INVALID_HANDLE) { IndicatorRelease(h_cci14); h_cci14 = INVALID_HANDLE; }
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
   g_s[1].num = 8; g_s[1].is_long = false; g_s[1].enabled = InpEnable_08; g_s[1].hold = InpHoldBars_08; g_s[1].magic = InpMagic + 8;
   g_s[2].num = 10; g_s[2].is_long = false; g_s[2].enabled = InpEnable_10; g_s[2].hold = InpHoldBars_10; g_s[2].magic = InpMagic + 10;
   for(int i = 0; i < STRAT_COUNT; i++)
     {
      if(g_s[i].hold < 1)
        {
         Print("ERROR: hold bars must be >= 1 (strategy ", g_s[i].num, ")");
         return(INIT_PARAMETERS_INCORRECT);
        }
     }

   //--- indicator handles (same calls as DataExporter.mq5)
   h_pricestruct = iCustom(_Symbol, _Period, CUSTOM_IND_PRICESTRUCT);
   if(h_pricestruct == INVALID_HANDLE)
     {
      Print("ERROR: cannot create indicator 'pricestruct', error ", GetLastError());
      return(INIT_FAILED);
     }
   h_stoch5 = iStochastic(_Symbol, _Period, 5, 3, 3, MODE_SMA, STO_LOWHIGH);
   if(h_stoch5 == INVALID_HANDLE)
     {
      Print("ERROR: cannot create indicator 'stoch5', error ", GetLastError());
      return(INIT_FAILED);
     }
   h_volregime = iCustom(_Symbol, _Period, CUSTOM_IND_VOLREGIME);
   if(h_volregime == INVALID_HANDLE)
     {
      Print("ERROR: cannot create indicator 'volregime', error ", GetLastError());
      return(INIT_FAILED);
     }
   h_ma5lwma = iMA(_Symbol, _Period, 5, 0, MODE_LWMA, PRICE_CLOSE);
   if(h_ma5lwma == INVALID_HANDLE)
     {
      Print("ERROR: cannot create indicator 'ma5lwma', error ", GetLastError());
      return(INIT_FAILED);
     }
   h_stoch14 = iStochastic(_Symbol, _Period, 14, 3, 3, MODE_SMA, STO_LOWHIGH);
   if(h_stoch14 == INVALID_HANDLE)
     {
      Print("ERROR: cannot create indicator 'stoch14', error ", GetLastError());
      return(INIT_FAILED);
     }
   h_cci14 = iCCI(_Symbol, _Period, 14, PRICE_TYPICAL);
   if(h_cci14 == INVALID_HANDLE)
     {
      Print("ERROR: cannot create indicator 'cci14', error ", GetLastError());
      return(INIT_FAILED);
     }

   //--- atoms: column name, handle, buffer
   ArrayResize(g_atoms, ATOM_COUNT);
   ArrayResize(g_val,   ATOM_COUNT);
   ArrayResize(g_ok,    ATOM_COUNT);
   SetAtom(A_PS_SESS_H, "ps_dist_sess_h_atr", h_pricestruct, 2);
   SetAtom(A_STOCH5_K, "stoch_5_3_3_k", h_stoch5, 0);
   SetAtom(A_VR_RATIO, "volregime_atr_ratio", h_volregime, 5);
   SetAtom(A_MA5_LWMA, "ma_5_lwma", h_ma5lwma, 0);
   SetAtom(A_PS_PDH, "ps_dist_pdh_atr", h_pricestruct, 0);
   SetAtom(A_STOCH14_K, "stoch_14_3_3_k", h_stoch14, 0);
   SetAtom(A_CCI14, "cci_14", h_cci14, 0);
   SetAtom(A_VR_PCTL, "volregime_atr_pctl", h_volregime, 0);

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
// #1: ps_dist_sess_h_atr < -0.5 AND stoch_5_3_3_k > 80.0 AND volregime_atr_ratio < 0.8 AND ma_5_lwma < close (short, hold 12)
bool Sig_01()
  {
   return(Lt(A_PS_SESS_H, -0.5)
          && Gt(A_STOCH5_K, 80.0)
          && Lt(A_VR_RATIO, 0.8)
          && Lt(A_MA5_LWMA, g_close));
  }

// #8: ps_dist_pdh_atr < 0.5 AND stoch_14_3_3_k > 80.0 AND cci_14 > 100.0 AND volregime_atr_ratio < 0.8 (short, hold 12)
bool Sig_08()
  {
   return(Lt(A_PS_PDH, 0.5)
          && Gt(A_STOCH14_K, 80.0)
          && Gt(A_CCI14, 100.0)
          && Lt(A_VR_RATIO, 0.8));
  }

// #10: volregime_atr_pctl < 30.0 AND cci_14 < -50.0 AND stoch_14_3_3_k < 20.0 AND ma_5_lwma < close (short, hold 2)
bool Sig_10()
  {
   return(Lt(A_VR_PCTL, 30.0)
          && Lt(A_CCI14, -50.0)
          && Lt(A_STOCH14_K, 20.0)
          && Lt(A_MA5_LWMA, g_close));
  }


bool Signal(const int num)
  {
   switch(num)
     {
      case 1: return(Sig_01());
      case 8: return(Sig_08());
      case 10: return(Sig_10());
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

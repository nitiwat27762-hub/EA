//+------------------------------------------------------------------+
//|                                               ZReversionDemo.mq5 |
//|  Shows the regression Z-score on the chart and prints signals.   |
//|  Does not trade.                                                 |
//+------------------------------------------------------------------+
#property version   "1.00"

#include <ZReversion.mqh>

input ENUM_TIMEFRAMES    InpTF         = PERIOD_M15;      // Timeframe
input int                InpNClosed    = 19;              // Closed bars for the line
input ENUM_ZREG_VOL_MODE InpVolMode    = ZREG_VOL_RECENT; // Sigma mode
input int                InpVolBars    = 200;             // RECENT: bar changes
input int                InpVolDays    = 20;              // SAMEHOUR: days back
input int                InpVolMinSmp  = 30;              // SAMEHOUR: min samples
input double             InpC          = 1.0;             // Weight of sigma in denominator
input double             InpTrendFlat  = 0.1;             // |T| below this = no trend
input double             InpKFlat      = 3.0;             // Threshold: no trend
input double             InpKCounter   = 2.5;             // Threshold: against trend
input double             InpKWith      = 4.0;             // Threshold: with trend
input bool               InpAllowWith  = true;            // Allow signals with trend

ZRegParams g_p;
int        g_lastSignal = 0;

//+------------------------------------------------------------------+
int OnInit()
  {
   g_p.tf            = InpTF;
   g_p.nClosed       = InpNClosed;
   g_p.volMode       = InpVolMode;
   g_p.volBars       = InpVolBars;
   g_p.volDays       = InpVolDays;
   g_p.volMinSamples = InpVolMinSmp;
   g_p.c             = InpC;
   g_p.trendFlat     = InpTrendFlat;
   g_p.kFlat         = InpKFlat;
   g_p.kCounter      = InpKCounter;
   g_p.kWith         = InpKWith;
   g_p.allowWith     = InpAllowWith;
   return INIT_SUCCEEDED;
  }

//+------------------------------------------------------------------+
void OnDeinit(const int reason)
  {
   Comment("");
  }

//+------------------------------------------------------------------+
void OnTick()
  {
   ZRegResult r;
   if(!ZRegCompute(_Symbol, g_p, r))
     {
      Comment("ZReg error: ", r.error);
      return;
     }
   Comment(ZRegToString(r, _Digits));

   if(r.signal != 0 && r.signal != g_lastSignal)
      PrintFormat("ZReg signal %s  Z=%+.2f  regime=%s  T=%+.2f  Bid=%s",
                  r.signal > 0 ? "BUY" : "SELL", r.z, ZRegRegimeName(r.regime),
                  r.trendT, DoubleToString(r.bid, _Digits));
   g_lastSignal = r.signal;
  }
//+------------------------------------------------------------------+

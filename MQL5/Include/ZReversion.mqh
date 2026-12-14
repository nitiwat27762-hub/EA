//+------------------------------------------------------------------+
//|                                                   ZReversion.mqh |
//|  Regression Z-score: "how many normal bars is price stretched    |
//|  away from its recent trend line", plus a direction-aware        |
//|  threshold for mean-reversion signals.                           |
//|                                                                  |
//|  Z = (Bid - yhat) / sqrt(sdRes^2 + (c*sigma)^2 + f*sigma^2)      |
//|                                                                  |
//|   - line fitted on the last nClosed CLOSED bars (x = 0..n-1)     |
//|   - yhat = line extended to "now": x = (n-1) + f                 |
//|   - f     = elapsed fraction of the current bar (0..1)           |
//|   - sdRes = SD of residuals around the line (divide by N)        |
//|   - sigma = long-run SD of bar-to-bar change (divide by N)       |
//|                                                                  |
//|  Trend strength T = slope / sigma (slope in "normal bars").      |
//|   |T| < trendFlat           -> FLAT    : threshold kFlat         |
//|   Z against slope direction -> COUNTER : threshold kCounter      |
//|   Z with slope direction    -> WITH    : threshold kWith         |
//+------------------------------------------------------------------+
#ifndef ZREVERSION_MQH
#define ZREVERSION_MQH

enum ENUM_ZREG_REGIME
  {
   ZREG_FLAT    = 0,   // trend too weak: symmetric threshold
   ZREG_COUNTER = 1,   // stretched against the trend (pullback)
   ZREG_WITH    = 2    // stretched in the trend direction (acceleration / breakout)
  };

enum ENUM_ZREG_VOL_MODE
  {
   ZREG_VOL_RECENT   = 0, // last volBars closed bars
   ZREG_VOL_SAMEHOUR = 1  // only bars in the current hour of day, last volDays days
  };

//--- parameters ---------------------------------------------------
struct ZRegParams
  {
   ENUM_TIMEFRAMES    tf;            // timeframe of the bars
   int                nClosed;       // closed bars for the regression line
   ENUM_ZREG_VOL_MODE volMode;       // how sigma is measured
   int                volBars;       // ZREG_VOL_RECENT: number of bar changes
   int                volDays;       // ZREG_VOL_SAMEHOUR: days to look back
   int                volMinSamples; // ZREG_VOL_SAMEHOUR: min samples, else fall back to RECENT
   double             c;             // weight of sigma in the denominator
   double             trendFlat;     // |T| below this = no trend
   double             kFlat;         // |Z| threshold, no trend
   double             kCounter;      // |Z| threshold, stretched against the trend
   double             kWith;         // |Z| threshold, stretched with the trend
   bool               allowWith;     // false: never signal when stretched with the trend

                     ZRegParams(void)
     {
      tf            = PERIOD_M15;
      nClosed       = 19;
      volMode       = ZREG_VOL_RECENT;
      volBars       = 200;
      volDays       = 20;
      volMinSamples = 30;
      c             = 1.0;
      trendFlat     = 0.1;
      kFlat         = 3.0;
      kCounter      = 2.5;
      kWith         = 4.0;
      allowWith     = true;
     }
  };

//--- result -------------------------------------------------------
struct ZRegResult
  {
   bool              ok;
   string            error;
   double            z;          // regression Z-score
   double            bid;
   double            yhat;       // line extended to now
   double            slope;      // price per bar
   double            sdRes;      // SD of residuals (19 closed bars)
   double            sigmaLong;  // SD of bar-to-bar change (long run)
   bool              volFallback;// SAMEHOUR requested but RECENT used
   double            f;          // elapsed fraction of the current bar
   double            denom;
   double            trendT;     // slope / sigmaLong
   ENUM_ZREG_REGIME  regime;
   double            threshold;  // |Z| needed for a signal (DBL_MAX = disabled)
   int               signal;     // +1 expect bounce up (buy), -1 expect bounce down (sell), 0 none
  };

void ZRegReset(ZRegResult &r)
  {
   r.ok          = false;
   r.error       = "";
   r.z           = 0.0;
   r.bid         = 0.0;
   r.yhat        = 0.0;
   r.slope       = 0.0;
   r.sdRes       = 0.0;
   r.sigmaLong   = 0.0;
   r.volFallback = false;
   r.f           = 0.0;
   r.denom       = 0.0;
   r.trendT      = 0.0;
   r.regime      = ZREG_FLAT;
   r.threshold   = DBL_MAX;
   r.signal      = 0;
  }

//--- population SD (divide by N) ----------------------------------
double ZRegPopSD(const double &v[], const int n)
  {
   if(n <= 0)
      return 0.0;
   double m = 0.0;
   for(int i = 0; i < n; i++)
      m += v[i];
   m /= n;
   double s = 0.0;
   for(int i = 0; i < n; i++)
     {
      double d = v[i] - m;
      s += d * d;
     }
   return MathSqrt(s / n);
  }

//--- sigma from the last volBars closed bars ----------------------
bool ZRegSigmaRecent(const string sym, const ZRegParams &p, double &sigma, string &err)
  {
   if(p.volBars < 2)
     {
      err = "volBars must be >= 2";
      return false;
     }
   int need = p.volBars + 1;
   double c[];
   int got = CopyClose(sym, p.tf, 1, need, c);   // c[0] = oldest
   if(got < need)
     {
      err = StringFormat("CopyClose (vol): got %d of %d bars", got, need);
      return false;
     }
   double d[];
   ArrayResize(d, p.volBars);
   for(int i = 1; i < need; i++)
      d[i - 1] = c[i] - c[i - 1];
   sigma = ZRegPopSD(d, p.volBars);
   return true;
  }

//--- sigma from bars in the same hour of day (server time) --------
//    Bar changes across a gap (weekend, session break, missing bar)
//    are skipped, so overnight gaps do not inflate sigma.
bool ZRegSigmaSameHour(const string sym, const ZRegParams &p, const datetime barTime,
                       double &sigma, string &err)
  {
   int tfSec = PeriodSeconds(p.tf);
   if(tfSec <= 0 || tfSec >= 86400)
     {
      err = "SAMEHOUR needs an intraday timeframe";
      return false;
     }
   int perDay = 86400 / tfSec;
   int need   = (p.volDays + 1) * perDay + 1;
   MqlRates r[];
   int got = CopyRates(sym, p.tf, 1, need, r);   // r[0] = oldest
   if(got < 2)
     {
      err = StringFormat("CopyRates (vol): got %d bars", got);
      return false;
     }
   int hour = (int)(((long)barTime % 86400) / 3600);
   double d[];
   ArrayResize(d, got);
   int n = 0;
   for(int i = 1; i < got; i++)
     {
      if((int)(((long)r[i].time % 86400) / 3600) != hour)
         continue;
      if((long)r[i].time - (long)r[i - 1].time > tfSec)
         continue;
      d[n++] = r[i].close - r[i - 1].close;
     }
   if(n < p.volMinSamples)
     {
      err = StringFormat("SAMEHOUR: only %d samples (min %d)", n, p.volMinSamples);
      return false;
     }
   sigma = ZRegPopSD(d, n);
   return true;
  }

//--- main ----------------------------------------------------------
bool ZRegCompute(const string sym, const ZRegParams &p, ZRegResult &res)
  {
   ZRegReset(res);
   int n = p.nClosed;
   if(n < 3)
     {
      res.error = "nClosed must be >= 3";
      return false;
     }

//--- 1) regression line on the last n CLOSED bars, x = 0..n-1
   double y[];
   int got = CopyClose(sym, p.tf, 1, n, y);       // y[0] = oldest, y[n-1] = last closed
   if(got < n)
     {
      res.error = StringFormat("CopyClose (line): got %d of %d bars", got, n);
      return false;
     }
   double xm = (n - 1) / 2.0;
   double ym = 0.0;
   for(int i = 0; i < n; i++)
      ym += y[i];
   ym /= n;
   double sxx = 0.0, sxy = 0.0;
   for(int i = 0; i < n; i++)
     {
      double dx = i - xm;
      sxx += dx * dx;
      sxy += dx * (y[i] - ym);
     }
   double slope = sxy / sxx;
   double icpt  = ym - slope * xm;
   double ss = 0.0;
   for(int i = 0; i < n; i++)
     {
      double e = y[i] - (icpt + slope * i);
      ss += e * e;
     }
   double sdRes = MathSqrt(ss / n);

//--- 2) elapsed fraction of the current bar
   datetime t0 = iTime(sym, p.tf, 0);
   if(t0 == 0)
     {
      res.error = "iTime failed for the current bar";
      return false;
     }
   double f = (double)((long)TimeCurrent() - (long)t0) / PeriodSeconds(p.tf);
   f = MathMax(0.0, MathMin(1.0, f));

//--- 3) long-run sigma of bar-to-bar change
   double sigma = 0.0;
   string err   = "";
   bool   fallback = false;
   bool   okVol;
   if(p.volMode == ZREG_VOL_SAMEHOUR)
     {
      okVol = ZRegSigmaSameHour(sym, p, t0, sigma, err);
      if(!okVol)
        {
         fallback = true;
         okVol = ZRegSigmaRecent(sym, p, sigma, err);
        }
     }
   else
      okVol = ZRegSigmaRecent(sym, p, sigma, err);
   if(!okVol)
     {
      res.error = err;
      return false;
     }
   if(sigma <= 0.0)
     {
      res.error = "sigmaLong is zero";
      return false;
     }

//--- 4) Z
   double bid = SymbolInfoDouble(sym, SYMBOL_BID);
   if(bid <= 0.0)
     {
      res.error = "no Bid price";
      return false;
     }
   double yhat  = icpt + slope * ((n - 1) + f);
   double cs    = p.c * sigma;
   double denom = MathSqrt(sdRes * sdRes + cs * cs + f * sigma * sigma);
   double z     = (bid - yhat) / denom;

//--- 5) direction-aware threshold
   double T = slope / sigma;
   ENUM_ZREG_REGIME regime;
   double thr;
   if(MathAbs(T) < p.trendFlat)
     {
      regime = ZREG_FLAT;
      thr    = p.kFlat;
     }
   else
      if((z > 0.0) != (slope > 0.0))
        {
         regime = ZREG_COUNTER;
         thr    = p.kCounter;
        }
      else
        {
         regime = ZREG_WITH;
         thr    = p.allowWith ? p.kWith : DBL_MAX;
        }
   int signal = 0;
   if(MathAbs(z) >= thr)
      signal = (z > 0.0) ? -1 : 1;                // expect a move back toward the line

//--- fill result
   res.ok          = true;
   res.z           = z;
   res.bid         = bid;
   res.yhat        = yhat;
   res.slope       = slope;
   res.sdRes       = sdRes;
   res.sigmaLong   = sigma;
   res.volFallback = fallback;
   res.f           = f;
   res.denom       = denom;
   res.trendT      = T;
   res.regime      = regime;
   res.threshold   = thr;
   res.signal      = signal;
   return true;
  }

//--- helpers for display -------------------------------------------
string ZRegRegimeName(const ENUM_ZREG_REGIME r)
  {
   switch(r)
     {
      case ZREG_COUNTER:
         return "COUNTER (against trend)";
      case ZREG_WITH:
         return "WITH (in trend direction)";
     }
   return "FLAT (no trend)";
  }

string ZRegToString(const ZRegResult &r, const int digits)
  {
   if(!r.ok)
      return "ZReg error: " + r.error;
   string thr = (r.threshold == DBL_MAX) ? "disabled" : DoubleToString(r.threshold, 2);
   string sig = (r.signal > 0) ? "BUY (bounce up)" : (r.signal < 0) ? "SELL (bounce down)" : "none";
   return StringFormat(
             "Z_reg      %+.2f\n"
             "Bid        %s   line %s\n"
             "sdRes      %s   sigma %s%s\n"
             "bar done   %.0f%%\n"
             "trend T    %+.2f  -> %s\n"
             "threshold  %s\n"
             "signal     %s",
             r.z,
             DoubleToString(r.bid, digits), DoubleToString(r.yhat, digits),
             DoubleToString(r.sdRes, digits), DoubleToString(r.sigmaLong, digits),
             r.volFallback ? " (fallback RECENT)" : "",
             r.f * 100.0,
             r.trendT, ZRegRegimeName(r.regime),
             thr, sig);
  }

#endif // ZREVERSION_MQH
//+------------------------------------------------------------------+

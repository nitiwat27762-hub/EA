//+------------------------------------------------------------------+
//|                                                   CNZ_ZStats.mq5 |
//|  Z event statistics for EA Counter New Z (Z engine v18.80)       |
//+------------------------------------------------------------------+
//
// 📊 เก็บสถิติ Z ลง CSV + ผลราคาหลังจากนั้น
//  • เหตุการณ์ = Z ของระบบ (REG = Z_reg / SMA = Z_SMA) แตะระดับใน InpLevels ครั้งแรกของแต่ละแท่ง (ต่อระบบ / ฝั่ง / ระดับ)
//    - ไล่ดูทีละแท่ง M1 ภายในแท่ง M15 → รู้ว่าแตะตอนไหน (f = ปลายนาทีนั้น) ไม่ใช้ High / Low ของแท่งที่รู้ล่วงหน้า
//    - ราคาเข้า = ราคาที่ทำให้ Z = ระดับนั้นพอดี (แบ่งครึ่งหาในแท่ง M1) | เปิดนาทีมาเลยระดับแล้ว (gap) = ราคาเปิดนาทีนั้น
//  • ทิศที่คาด = ดีดกลับ: Z+ (ยอดเขา) = SELL / Z− (ก้นเหว) = BUY
//  • ดูไปข้างหน้า InpHorizonMin นาที (เริ่มนาทีถัดจากนาทีที่เข้า):
//    - pnl_pts = ราคาปิดปลายช่วง เทียบราคาเข้า ตามทิศที่คาด → result + (ถูกทิศ) / − (ผิดทาง) / 0
//    - mfe_pts = กำไรสูงสุดที่เคยมีในช่วงนั้น (+ นาทีที่ทำได้) | mae_pts = ขาดทุนสูงสุด
//    - touch_center = ราคากลับไปแตะเส้นกลาง (REG = เส้นถดถอย / SMA = SMA20 ณ ตอนเข้า) ภายในช่วงไหม
//  • ราคา Bid จากแท่ง M1 (ไม่รวมสเปรด / slippage) | หน่วย "จุด" เหมือน EA (ทศนิยม 3 ตำแหน่ง, 1,000 จุด = 1 $)
//  • ไฟล์: MQL5\Files\CNZ_ZStats_<symbol>.csv (ทุกเหตุการณ์) + CNZ_ZStats_Summary_<symbol>.csv (สรุป ระบบ × ระดับ × ทิศเทรนด์)
//
#property copyright   "Commander's Quant System"
#property version     "1.00"
#property script_show_inputs
#property description "เก็บสถิติ Z (REG / SMA) ลง CSV + ราคาหลังจากนั้น InpHorizonMin นาที: ถูกทิศ (+) / ผิดทาง (−), กำไรสูงสุด, ขาดทุนสูงสุด"

input group "=== ช่วงข้อมูล / เหตุการณ์ ==="
input int             InpDays          = 60;                    // ย้อนหลังกี่วัน
input string          InpLevels        = "2.0,2.5,3.0,3.5,4.0"; // ระดับ |Z| ที่บันทึก (คั่นด้วย ,) — แต่ละระดับบันทึกครั้งแรกที่แตะในแต่ละแท่ง
input int             InpHorizonMin    = 60;                    // ดูผลไปข้างหน้ากี่นาที
input bool            InpDoReg         = true;                  // บันทึก Z_reg (ระบบ REG)
input bool            InpDoSma         = true;                  // บันทึก Z_SMA (ระบบ SMA)

input group "=== สมการ Z (ตั้งให้ตรงกับ EA Counter New Z) ==="
input ENUM_TIMEFRAMES InpZ_Timeframe   = PERIOD_M15;            // Timeframe ที่ใช้คำนวณ Z (ต้องใหญ่กว่า M1)
input int             InpZ_Period      = 20;                    // จำนวนแท่งของ SMA / StdDev (เส้นถดถอยใช้ n-1 แท่งปิด)
input int             InpZ_VolBars     = 200;                   // σ_long: ย้อนหลังกี่แท่งปิด
input double          InpZ_VolMult     = 1.0;                   // c: น้ำหนักของ σ_long ในตัวหาร
input bool            InpZ_BarTimeAdj  = true;                  // ชดเชยเวลาในแท่ง (f) | false = f = 1
input double          InpRegTrendFlat  = 0.10;                  // |T| ต่ำกว่านี้ = FLAT

//====================================================================
// 🧮 Z ENGINE (เหมือน EA Counter New Z v18.80)
//====================================================================
struct ZCache {
   bool   ok;
   double ref;          // ราคาปิดแท่งล่าสุด (y เทียบราคานี้)
   double sY, sYY;      // ผลรวมของแท่งปิด n-1 แท่ง
   double ra, rb;       // เส้นถดถอย y = ra + rb·x (x = 0..n-2)
   double sd_res;       // SD รอบเส้นถดถอย
   double sig;          // σ_long
};

double g_pmult = 1.0;
double PriceToPts(double px) { return px / (g_pmult * _Point); }

double BarFrac(double sec_in_bar, long per) {
   if(!InpZ_BarTimeAdj || per <= 0) return 1.0;
   return MathMax(0.0, MathMin(1.0, sec_in_bar / (double)per));
}

bool SigmaBefore(const double &c[], int j, double &sig) {
   sig = 0.0;
   if(j < 1 || j > ArraySize(c)) return false;
   int k0 = MathMax(1, j - InpZ_VolBars);
   int m  = j - k0;
   if(m < InpZ_Period - 1) return false;
   double s = 0.0, ss = 0.0;
   for(int k = k0; k < j; k++) { double d = c[k] - c[k - 1]; s += d; ss += d * d; }
   double md = s / m, v = ss / m - md * md;
   if(v <= 0.0) return false;
   sig = MathSqrt(v);
   return true;
}

bool ZCacheFrom(const double &c[], int last, double sig, ZCache &zc) {
   int m = InpZ_Period - 1;
   zc.ok = false;
   if(last - m + 1 < 0 || last >= ArraySize(c) || sig <= 0.0) return false;
   zc.ref = c[last];
   double sy = 0.0, sxy = 0.0, syy = 0.0;
   for(int x = 0; x < m; x++) {
      double y = c[last - m + 1 + x] - zc.ref;
      sy += y; sxy += x * y; syy += y * y;
   }
   double dm  = (double)m;
   double sx  = dm * (dm - 1.0) / 2.0;
   double sxx = (dm - 1.0) * dm * (2.0 * dm - 1.0) / 6.0;
   double den = dm * sxx - sx * sx;
   if(den <= 0.0) return false;
   zc.rb     = (dm * sxy - sx * sy) / den;
   zc.ra     = (sy - zc.rb * sx) / dm;
   double ssr = syy - zc.ra * sy - zc.rb * sxy;
   zc.sd_res = (ssr > 0.0) ? MathSqrt(ssr / dm) : 0.0;
   zc.sY     = sy;
   zc.sYY    = syy;
   zc.sig    = sig;
   zc.ok     = true;
   return true;
}

double RegDen(const ZCache &zc, double f) {
   double cs = InpZ_VolMult * zc.sig;
   return MathSqrt(zc.sd_res * zc.sd_res + cs * cs + f * zc.sig * zc.sig);
}
double RegFit(const ZCache &zc, double f) { return zc.ra + zc.rb * (InpZ_Period - 2.0 + f); }

// Z ของระบบ sys (0 = Z_reg / 1 = Z_SMA) ที่ราคา price, เวลาในแท่ง f
bool ZAt(const ZCache &zc, int sys, double price, double f, double &z) {
   if(!zc.ok) return false;
   double y = price - zc.ref;
   if(sys == 0) {
      double den = RegDen(zc, f);
      if(den <= 0.0) return false;
      z = (y - RegFit(zc, f)) / den;
      return true;
   }
   double n  = (double)InpZ_Period;
   double mn = (zc.sY + y) / n;
   double v  = (zc.sYY + y * y) / n - mn * mn;
   if(v <= 0.0) return false;
   z = (y - mn) / MathSqrt(v);
   return true;
}

// ราคาเส้นกลาง ณ ตอนเข้า (REG = เส้นถดถอยที่เวลา f / SMA = SMA ที่รวมราคาเข้า)
double CenterPx(const ZCache &zc, int sys, double price, double f) {
   if(sys == 0) return zc.ref + RegFit(zc, f);
   return zc.ref + (zc.sY + (price - zc.ref)) / (double)InpZ_Period;
}

// ราคาที่ Z (ทิศ g) = level พอดี ระหว่าง a (ยังไม่ถึง) กับ b (ถึงแล้ว)
double SolveLevel(const ZCache &zc, int sys, int g, double level, double f, double a, double b) {
   for(int it = 0; it < 50; it++) {
      double mid = (a + b) / 2.0, z;
      if(!ZAt(zc, sys, mid, f, z)) break;
      if(g * z >= level) b = mid; else a = mid;
   }
   return b;
}

// ทิศของราคาที่หลุดเส้น (ฝั่ง side) เทียบเทรนด์ T → 0 FLAT / 1 COUNTER / 2 WITH (เหมือน EA)
int Regime(int side, double T) {
   if(MathAbs(T) < InpRegTrendFlat) return 0;
   return (((side == 0) ? 1.0 : -1.0) * T < 0.0) ? 1 : 2;
}
string RegimeTxt(int rg) { return (rg == 0) ? "FLAT" : (rg == 1) ? "COUNTER" : "WITH"; }

//====================================================================
// 🧰 HELPERS
//====================================================================
int ParseLevels(string txt, double &lv[]) {
   string parts[];
   int n = StringSplit(txt, ',', parts);
   ArrayResize(lv, 0);
   for(int i = 0; i < n; i++) {
      string t = parts[i];
      StringTrimLeft(t);
      StringTrimRight(t);
      double v = StringToDouble(t);
      if(v <= 0.0) continue;
      int k = ArraySize(lv);
      ArrayResize(lv, k + 1);
      lv[k] = v;
   }
   if(ArraySize(lv) > 1) ArraySort(lv);
   return ArraySize(lv);
}

// ดึงแท่ง (รอโหลดประวัติจากโบรกไม่เกิน ~10 วินาที)
int LoadRatesCount(ENUM_TIMEFRAMES tf, int start, int count, MqlRates &r[]) {
   int got = -1;
   for(int t = 0; t < 20 && !IsStopped(); t++) {
      got = CopyRates(_Symbol, tf, start, count, r);
      if(got >= count) break;
      Sleep(500);
   }
   return got;
}

int LoadRatesRange(ENUM_TIMEFRAMES tf, datetime from, datetime to, MqlRates &r[]) {
   int got = -1;
   for(int t = 0; t < 20 && !IsStopped(); t++) {
      got = CopyRates(_Symbol, tf, from, to, r);
      if(got > 0 && r[0].time <= from + 7 * 86400) break;   // ได้ข้อมูลครอบคลุมต้นช่วงแล้ว
      Sleep(500);
   }
   return got;
}

string TS(datetime t) { return TimeToString(t, TIME_DATE | TIME_MINUTES); }

//====================================================================
// 🚀 MAIN
//====================================================================
void OnStart() {
   g_pmult = (_Digits == 2 || _Digits == 4) ? 0.1 : 1.0;
   double lv[];
   int    nl  = ParseLevels(InpLevels, lv);
   long   per = PeriodSeconds(InpZ_Timeframe);
   if(nl == 0 || InpDays < 1 || InpHorizonMin < 1 || InpZ_Period < 3 || InpZ_VolBars < InpZ_Period || InpZ_VolMult < 0.0 || per <= 60 || (!InpDoReg && !InpDoSma)) {
      Print("❌ ตั้งค่าไม่ถูกต้อง: ต้องมีระดับ Z อย่างน้อย 1 ค่า, วัน ≥ 1, นาที ≥ 1, Period ≥ 3, VolBars ≥ Period, VolMult ≥ 0, TF ใหญ่กว่า M1, เปิดอย่างน้อย 1 ระบบ");
      return;
   }

   // 1) แท่งปิดของ TF ของ Z (ช่วงที่ต้องการ + ประวัติสำหรับเส้นถดถอย / σ_long)
   int      need = (int)((long)InpDays * 86400 / per) + InpZ_VolBars + InpZ_Period + 5;
   MqlRates r[];
   int      nr = LoadRatesCount(InpZ_Timeframe, 1, need, r);
   if(nr < InpZ_VolBars + InpZ_Period + 2) { PrintFormat("❌ แท่ง %s ไม่พอ (ได้ %d / ต้องการ %d) — เลื่อนกราฟย้อนหลังให้โหลดประวัติแล้วลองใหม่", EnumToString(InpZ_Timeframe), nr, need); return; }
   double c[];
   ArrayResize(c, nr);
   for(int i = 0; i < nr; i++) c[i] = r[i].close;
   datetime t_from = (datetime)((long)r[nr - 1].time + per - (long)InpDays * 86400);

   // 2) แท่ง M1 ตั้งแต่ต้นช่วงถึงตอนนี้ (ใช้หาเวลาแตะ + ดูผลข้างหน้า)
   MqlRates m[];
   int      nm = LoadRatesRange(PERIOD_M1, t_from, TimeCurrent(), m);
   if(nm <= 0) { PrintFormat("❌ ดึงแท่ง M1 ไม่ได้ (error %d) — เปิดกราฟ M1 ของ %s แล้วเลื่อนย้อนหลังให้โหลดประวัติ แล้วลองใหม่", GetLastError(), _Symbol); return; }
   if(m[0].time > t_from + 86400) PrintFormat("⚠️ ประวัติ M1 เริ่มที่ %s (ขอไว้ %s) — สถิติจะครอบคลุมเท่าที่มี", TS(m[0].time), TS(t_from));
   datetime m_end = (datetime)((long)m[nm - 1].time + 60);

   // 3) ไฟล์
   string fn = "CNZ_ZStats_" + _Symbol + ".csv";
   int    fh = FileOpen(fn, FILE_WRITE | FILE_TXT | FILE_ANSI);
   if(fh == INVALID_HANDLE) { PrintFormat("❌ เปิดไฟล์ %s ไม่ได้ (error %d)", fn, GetLastError()); return; }
   FileWriteString(fh, "bar_time,event_time,system,trade_side,level,z_entry,z_other,regime,trend_t,f,entry,center,dist_center_pts,sigma_long_pts,streak," +
                       "exit_price,pnl_pts,result,mfe_pts,mfe_min,mae_pts,touch_center,incomplete\r\n");

   // สรุป: [ระบบ][ระดับ][ทิศ 0 FLAT / 1 COUNTER / 2 WITH / 3 ALL]
   int    ns = 2 * nl * 4;
   int    s_n[], s_plus[], s_touch[];
   double s_pnl[], s_mfe[], s_mae[];
   ArrayResize(s_n, ns); ArrayResize(s_plus, ns); ArrayResize(s_touch, ns);
   ArrayResize(s_pnl, ns); ArrayResize(s_mfe, ns); ArrayResize(s_mae, ns);
   ArrayInitialize(s_n, 0); ArrayInitialize(s_plus, 0); ArrayInitialize(s_touch, 0);
   ArrayInitialize(s_pnl, 0.0); ArrayInitialize(s_mfe, 0.0); ArrayInitialize(s_mae, 0.0);

   // streak: แท่งติดกันที่เกิดเหตุการณ์เดียวกัน [ระบบ][ฝั่ง][ระดับ]
   int nk = 2 * 2 * nl;
   int last_ev[], streak[];
   int  done[];
   ArrayResize(last_ev, nk); ArrayResize(streak, nk); ArrayResize(done, nk);
   ArrayInitialize(last_ev, -10); ArrayInitialize(streak, 0);

   int  rows = 0, skipped = 0, incompl = 0;
   int  k    = 0;
   uint t0   = GetTickCount();
   for(int j = 1; j < nr && !IsStopped(); j++) {
      if(r[j].time < t_from) continue;
      double  sg = 0.0;
      ZCache  zc;
      if(!SigmaBefore(c, j, sg) || !ZCacheFrom(c, j - 1, sg, zc)) continue;
      double   T  = zc.rb / zc.sig;
      datetime b0 = r[j].time, b1 = (datetime)((long)b0 + per);
      while(k < nm && m[k].time < b0) k++;
      ArrayInitialize(done, 0);
      for(int q = k; q < nm && m[q].time < b1; q++) {
         double f = BarFrac((double)((long)m[q].time + 60 - (long)b0), per);   // ปลายนาทีนี้ในแท่ง
         for(int sys = 0; sys < 2; sys++) {
            if(sys == 0 ? !InpDoReg : !InpDoSma) continue;
            for(int side = 0; side < 2; side++) {
               int    g   = (side == 0) ? 1 : -1;
               double ext = (side == 0) ? m[q].high : m[q].low;
               double zx;
               if(!ZAt(zc, sys, ext, f, zx)) continue;
               for(int L = 0; L < nl; L++) {
                  int key = (sys * 2 + side) * nl + L;
                  if(done[key] != 0 || g * zx < lv[L]) continue;
                  done[key] = 1;
                  // ราคาเข้า
                  double zo, entry;
                  if(ZAt(zc, sys, m[q].open, f, zo) && g * zo >= lv[L]) entry = m[q].open;
                  else entry = SolveLevel(zc, sys, g, lv[L], f, m[q].open, ext);
                  // streak
                  streak[key]  = (last_ev[key] == j - 1) ? streak[key] + 1 : 1;
                  last_ev[key] = j;
                  // ดูผลข้างหน้า
                  datetime te   = (datetime)((long)m[q].time + 60);
                  datetime tend = (datetime)((long)te + (long)InpHorizonMin * 60);
                  if(tend > m_end) { skipped++; continue; }   // ข้อมูลข้างหน้ายังไม่ครบ
                  int    dir    = (side == 0) ? -1 : 1;     // Z+ → SELL / Z− → BUY
                  double center = CenterPx(zc, sys, entry, f);
                  double mfe = 0.0, mae = 0.0, exitp = m[q].close;
                  int    mfe_min = 0, bars = 0;
                  bool   touch = false;
                  for(int u = q + 1; u < nm && m[u].time < tend; u++) {
                     double fav = (dir == -1) ? entry - m[u].low  : m[u].high - entry;
                     double adv = (dir == -1) ? entry - m[u].high : m[u].low  - entry;
                     if(fav > mfe) { mfe = fav; mfe_min = (int)(((long)m[u].time + 60 - (long)te) / 60); }
                     if(adv < mae) mae = adv;
                     if(dir == -1 ? (m[u].low <= center) : (m[u].high >= center)) touch = true;
                     exitp = m[u].close;
                     bars++;
                  }
                  double pnl  = dir * (exitp - entry);
                  bool   inc  = (bars < InpHorizonMin / 2);   // ข้อมูลในช่วงน้อยเกินครึ่ง (ตลาดพัก / ข้ามสุดสัปดาห์)
                  string res  = (pnl > 0.0) ? "+" : (pnl < 0.0) ? "-" : "0";
                  int    rg   = Regime(side, T);
                  double ze = 0.0, zoth = 0.0;
                  ZAt(zc, sys, entry, f, ze);
                  ZAt(zc, 1 - sys, entry, f, zoth);
                  string ln = StringFormat("%s,%s,%s,%s,%.2f,%.3f,%.3f,%s,%.3f,%.3f,%s,%s,%.0f,%.0f,%d,",
                                           TS(b0), TS(m[q].time), (sys == 0 ? "REG" : "SMA"), (dir == -1 ? "SELL" : "BUY"), lv[L], ze, zoth,
                                           RegimeTxt(rg), T, f, DoubleToString(entry, _Digits), DoubleToString(center, _Digits),
                                           PriceToPts(dir * (center - entry)), PriceToPts(zc.sig), streak[key]);
                  ln += StringFormat("%s,%.0f,%s,%.0f,%d,%.0f,%d,%d\r\n",
                                     DoubleToString(exitp, _Digits), PriceToPts(pnl), res, PriceToPts(mfe), mfe_min, PriceToPts(mae), (touch ? 1 : 0), (inc ? 1 : 0));
                  FileWriteString(fh, ln);
                  rows++;
                  if(inc) { incompl++; continue; }   // ไม่นับเข้าสรุป
                  for(int a = 0; a < 2; a++) {
                     int si = ((sys * nl) + L) * 4 + (a == 0 ? rg : 3);
                     s_n[si]++;
                     if(pnl > 0.0) s_plus[si]++;
                     if(touch) s_touch[si]++;
                     s_pnl[si] += PriceToPts(pnl);
                     s_mfe[si] += PriceToPts(mfe);
                     s_mae[si] += PriceToPts(mae);
                  }
               }
            }
         }
      }
   }
   FileClose(fh);

   // 4) สรุป
   string sn = "CNZ_ZStats_Summary_" + _Symbol + ".csv";
   int    sh = FileOpen(sn, FILE_WRITE | FILE_TXT | FILE_ANSI);
   if(sh != INVALID_HANDLE)
      FileWriteString(sh, "system,level,regime,n,plus_pct,avg_pnl_pts,avg_mfe_pts,avg_mae_pts,touch_center_pct\r\n");
   PrintFormat("📊 CNZ_ZStats: %s %s, %d วัน, ดูผล %d นาที | %d เหตุการณ์ (ไม่ครบช่วง %d, ข้อมูลข้างหน้ายังไม่มา %d) | %.1f วิ",
               _Symbol, EnumToString(InpZ_Timeframe), InpDays, InpHorizonMin, rows, incompl, skipped, (GetTickCount() - t0) / 1000.0);
   for(int sys = 0; sys < 2; sys++) {
      if(sys == 0 ? !InpDoReg : !InpDoSma) continue;
      for(int L = 0; L < nl; L++) {
         for(int rg = 3; rg >= 0; rg--) {
            int si = ((sys * nl) + L) * 4 + rg;
            int n  = s_n[si];
            string rgt = (rg == 3) ? "ALL" : RegimeTxt(rg);
            double pp = (n > 0) ? 100.0 * s_plus[si] / n : 0.0, ap = (n > 0) ? s_pnl[si] / n : 0.0;
            double af = (n > 0) ? s_mfe[si] / n : 0.0, aa = (n > 0) ? s_mae[si] / n : 0.0, tp = (n > 0) ? 100.0 * s_touch[si] / n : 0.0;
            if(sh != INVALID_HANDLE)
               FileWriteString(sh, StringFormat("%s,%.2f,%s,%d,%.1f,%.0f,%.0f,%.0f,%.1f\r\n", (sys == 0 ? "REG" : "SMA"), lv[L], rgt, n, pp, ap, af, aa, tp));
            if(rg == 3 || n > 0)
               PrintFormat("   %s |Z| ≥ %.1f %-7s: %4d ครั้ง | ถูกทิศ (+) %.0f%% | เฉลี่ย %+.0f จุด | กำไรสูงสุดเฉลี่ย %.0f | ขาดทุนสูงสุดเฉลี่ย %.0f | กลับถึงเส้นกลาง %.0f%%",
                           (sys == 0 ? "REG" : "SMA"), lv[L], rgt, n, pp, ap, af, aa, tp);
         }
      }
   }
   if(sh != INVALID_HANDLE) FileClose(sh);
   PrintFormat("📄 บันทึกแล้ว: MQL5\\Files\\%s และ MQL5\\Files\\%s", fn, sn);
}
//+------------------------------------------------------------------+

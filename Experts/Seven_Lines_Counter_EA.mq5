//+------------------------------------------------------------------+
//|                                       Seven_Lines_Counter_EA.mq5 |
//|      Z Ladder Limit EA for XAUUSD (v16)                          |
//+------------------------------------------------------------------+
//
// 🎯 นิยามระบบ (v16.00 — รื้อใหม่) ประวัติทุกเวอร์ชันอยู่ใน README.md
//  ดักล่วงหน้าด้วย Limit Order ที่ราคาซึ่งทำให้ Z ถึงระดับ 2.5 / 3.0 / 3.5 / 4.0 (บันไดราคา Z) — สวนกลับเมื่อ Z สุดขั้ว
//
// 📐 Z-Score (TF ของ Z, 20 แท่ง, รวมแท่งปัจจุบันที่ราคา Bid)
//  • Z_reg = (ราคา − เส้นถดถอยเชิงเส้น) / max(StdDev รอบเส้นถดถอย, 0.5 × StdDev ของส่วนต่างราคาต่อแท่ง)
//  • Z_SMA = (ราคา − SMA20) / StdDev20
//  • F (Z_float) = (ราคาเปิดแท่ง − SMA ตอนเปิดแท่ง) ÷ SD20 — แท่งลอยตัว
//
// 🪜 บันไดราคา Z (คำนวณครั้งเดียวตอนเปิดแท่ง — Z ของแท่งปัจจุบันขึ้นกับ 19 แท่งที่ปิดแล้ว + ราคาเท่านั้น)
//  • หาราคาที่ทำให้ Z = ระดับ ด้วยการค้นแบบแบ่งครึ่ง (bisection) แยก REG (Z_reg) / SMA (Z_SMA) และฝั่งบน (Z+) / ล่าง (Z−)
//  • Z_SMA มีค่าสูงสุดตามสูตร √(n−1) ≈ 4.36 (n = 20) → ระดับที่ไปไม่ถึง = ไม่วาง
//
// 📋 ออเดอร์ (ต่อระบบ × ฝั่ง × ระดับ = สูงสุด 16 ออเดอร์ต่อแท่ง)
//  • ฝั่งบน = Sell Limit / ฝั่งล่าง = Buy Limit ที่ราคาระดับ | Lot 2.5 = 0.01 / 3.0 = 0.02 / 3.5 = 0.03 / 4.0 = 0.04
//  • ระดับ 2.5 ต้องเป็นแท่งลอย (F ทิศเดียวกัน > 1.8)
//  • SL = ราคาระดับ ± 10,000 จุด (v16.01) | TP = ราคาระดับ ± 10,000
//  • จบแท่ง (M15) → ไม้ที่ขาดทุนอยู่ ณ ราคาปิดแท่ง ตัดทิ้งทันที (v16.01)
//  • 3 นาทีสุดท้ายของแท่ง → ลบ Limit ที่รอ + ไม่วางใหม่ (v16.01)
//  • แต่ละระดับถูกเกี่ยวได้ 1 ครั้งต่อแท่ง | จบแท่ง = ลบที่ยังไม่ถูกเกี่ยว แล้ววางชุดใหม่ตามราคาของแท่งใหม่
//  • ไม้ที่ถือข้ามแท่งไม่บล็อกการวางชุดใหม่ | ราคาเลยระดับไปแล้ว = ยังไม่วาง (วางเมื่อราคากลับเข้ามา)
//  • สเปรดเกิน 400 → ลบ Limit ชั่วคราว (วางคืนเมื่อสเปรด ≤ 80% ของเพดาน) | ช่วงห้ามเข้าตลาดเปิด / ปิดสัปดาห์ → ไม่มี Limit
//
// 🛡️ โล่ไล่จี้ (ทุกไม้): กำไรสูงสุด 1,500 → SL ห่าง 1,000 (ล็อก +500) → ขยับทุกกำไรสูงสุดเพิ่ม 500 → ล็อกได้สูงสุด +3,000
//  • ปิดทุกไม้ + ลบออเดอร์ 30 นาทีก่อนตลาดปิดสัปดาห์
//
// 👻 ระบบเงา (แสดงผลอย่างเดียว): Tick Replay จำลองทุกระดับของทั้ง 2 ระบบเสมอ (รวมระดับที่ปิดไว้)
//    → ตารางสถิติต่อระบบ / ระดับ บน Dashboard + CSV ใช้คัดว่าระดับไหนควรเปิดใช้
//
// ⏱️ ความถี่: ทุก tick = Z สด / โล่ / ซิงก์ Limit | ทุก 200 ms (Timer) = โล่ / ซิงก์ Limit / ปิดสัปดาห์ | ทุก 1 วินาที = แสดงผล + Tick Replay
//
#property copyright   "Commander's Quant System"
#property version     "16.01"
#property description "บันไดราคา Z: Limit สวนกลับที่ Z_reg / Z_SMA = 2.5 / 3.0 / 3.5 / 4.0 + โล่ไล่จี้ สำหรับ XAUUSD (บัญชี Hedging)"

#include <Trade\Trade.mqh>

//====================================================================
// 🎛️ INPUT PARAMETERS
//====================================================================
input group "=== 1. Z-Score ==="
input ENUM_TIMEFRAMES InpZ_Timeframe       = PERIOD_M15; // Timeframe ที่ใช้คำนวณ Z
input int             InpZ_Period          = 20;         // จำนวนแท่งของ SMA / StdDev
input double          InpSigmaFloorMult    = 0.50;       // ตัวหาร Z_reg ต้องไม่น้อยกว่า ค่านี้ × StdDev ของการเปลี่ยนแปลงราคาต่อแท่ง
input bool            InpFloatFilter       = true;       // ระดับ 2.5 ต้องเป็นแท่งลอยตัว (F ทิศเดียวกัน > InpFloatMin)
input double          InpFloatMin          = 1.80;       // แท่งลอย: F > ค่านี้ (หน่วย SD20)

input group "=== 2. บันไดราคา Z (Limit สวนกลับ) ==="
input bool            InpEnableREG         = true;       // ชุด REG (ราคาจาก Z_reg)
input bool            InpEnableSMA         = true;       // ชุด SMA (ราคาจาก Z_SMA)
input bool            InpL1_On             = true;       // ระดับ 1 เปิดใช้
input double          InpL1_Z              = 2.50;       // ระดับ 1: Z
input double          InpL1_Lot            = 0.01;       // ระดับ 1: Lot
input bool            InpL2_On             = true;       // ระดับ 2 เปิดใช้
input double          InpL2_Z              = 3.00;       // ระดับ 2: Z
input double          InpL2_Lot            = 0.02;       // ระดับ 2: Lot
input bool            InpL3_On             = true;       // ระดับ 3 เปิดใช้
input double          InpL3_Z              = 3.50;       // ระดับ 3: Z
input double          InpL3_Lot            = 0.03;       // ระดับ 3: Lot
input bool            InpL4_On             = true;       // ระดับ 4 เปิดใช้
input double          InpL4_Z              = 4.00;       // ระดับ 4: Z
input double          InpL4_Lot            = 0.04;       // ระดับ 4: Lot
input double          InpSL_Pts            = 10000.0;    // SL ห่างจากราคาระดับ (จุด)
input bool            InpCutLossAtBarEnd   = true;       // จบแท่ง (TF ของ Z) → ตัดทุกไม้ที่ขาดทุนอยู่
input int             InpNoLimitLast_Min   = 3;          // ลบ Limit + ไม่วางใหม่ในกี่นาทีสุดท้ายของแท่ง (0 = ปิด)
input double          InpTP_Pts            = 10000.0;    // TP ห่างจากราคาเข้า (จุด, 0 = ไม่มี)
input double          InpSlippage_Pts      = 300.0;      // Slippage สูงสุดตอนส่งคำสั่ง (จุด)
input long            InpMagic             = 880100;     // Magic Number
input string          InpOrderComment      = "7L-CNT";   // คอมเมนต์ออเดอร์ (ต่อท้ายด้วย R / S + L1-L4 + S / B)

input group "=== 3. โล่ไล่จี้ (ทุกไม้, วัดจากกำไรสูงสุด, SL ขยับทางเดียว) ==="
input double          InpTrailStart_Pts    = 1500.0;     // กำไรสูงสุดถึงกี่จุด → เริ่มไล่จี้
input double          InpTrailDist_Pts     = 1000.0;     // โล่ห่างจากกำไรสูงสุด (ขั้น) กี่จุด
input double          InpTrailStep_Pts     = 500.0;      // ขยับโล่ทุกกำไรสูงสุดเพิ่มกี่จุด
input double          InpTrailMaxLock_Pts  = 3000.0;     // ล็อกกำไรได้สูงสุดกี่จุด (0 = ไม่จำกัด)

input group "=== 4. ตัวกรองทั่วไป ==="
input double          InpMaxSpread_Pts     = 400.0;      // สเปรดเกินนี้ → ลบ Limit ชั่วคราว (จุด)
input int             InpNoTradeAfterOpen_Min = 60;      // ไม่มี Limit หลังตลาดเปิดสัปดาห์ (นาที)
input int             InpNoTradeBeforeClose_Min = 60;    // ไม่มี Limit ก่อนตลาดปิดสัปดาห์ (นาที)
input int             InpCloseBeforeClose_Min = 30;      // ปิดทุกไม้ + ลบออเดอร์ก่อนตลาดปิดสัปดาห์ (นาที)

input group "=== 5. การแสดงผล ==="
input bool            InpShowDashboard     = true;       // แสดง Dashboard
input bool            InpShowLiveZ         = true;       // แสดงป้ายค่า Z สด ณ ราคาปัจจุบัน
input int             InpLiveZFontSize     = 11;         // ขนาดตัวอักษรป้าย Z สด
input int             InpLiveZOffsetPx     = 10;         // ระยะห่างป้าย Z สดจากขอบขวาของกราฟ (พิกเซล)
input bool            InpShowLevels        = true;       // แสดงเส้นราคาระดับ Z ของแท่งปัจจุบัน
input bool            InpShowBarZ          = true;       // แสดงป้ายค่า Z (R / S / F) บนแท่งที่ Z ถึงระดับ 1
input int             InpBarZBars          = 2000;       // จำนวนแท่งย้อนหลัง (TF ของ Z) ที่แสดงป้าย (สูงสุด 20,000)
input int             InpBarZFontSize      = 8;          // ขนาดตัวอักษรป้าย Z บนแท่ง
input double          InpBarZOffset_Pts    = 300.0;      // ระยะห่างป้ายจากไส้เทียน (จุด)
input bool            InpShowReplay        = true;       // Tick Replay: จำลองไม้ย้อนหลังจาก tick จริง (+ ระบบเงาทุกระดับ)
input int             InpReplayDays        = 10;         // Tick Replay: ย้อนหลังกี่วัน (1-60)
input bool            InpReplayCSV         = true;       // Tick Replay: บันทึกไม้ (ทุกระดับ) ลง CSV (MQL5/Files)

input group "=== 6. สี ==="
input color           InpClrLiveSell       = clrOrangeRed;      // ป้าย Z สด: ถึงระดับ 1 ฝั่งบน
input color           InpClrLiveBuy        = clrDeepSkyBlue;    // ป้าย Z สด: ถึงระดับ 1 ฝั่งล่าง
input color           InpClrLiveNear       = clrGold;           // ป้าย Z สด: ใกล้ระดับ 1
input color           InpClrLiveNormal     = clrSilver;         // ป้าย Z สด: ปกติ
input color           InpClrBarZSell       = clrOrangeRed;      // ป้าย Z บนแท่ง: ฝั่งบน
input color           InpClrBarZBuy        = clrDeepSkyBlue;    // ป้าย Z บนแท่ง: ฝั่งล่าง
input color           InpClrBarZOther      = clrGray;           // ป้าย Z บนแท่ง: ถึงเกณฑ์แต่ไม่มีระบบที่เปิดอยู่ถึงระดับ
input color           InpClrLevelSell      = clrTomato;         // เส้นระดับฝั่งบน (Sell Limit)
input color           InpClrLevelBuy       = clrDodgerBlue;     // เส้นระดับฝั่งล่าง (Buy Limit)
input color           InpClrSimSell        = clrViolet;         // มาร์กจำลอง: SELL
input color           InpClrSimBuy         = clrPaleGreen;      // มาร์กจำลอง: BUY
input color           InpClrSimWin         = clrLimeGreen;      // มาร์กจำลอง: เส้นเข้า→ออก ไม้กำไร
input color           InpClrSimLoss        = clrTomato;         // มาร์กจำลอง: เส้นเข้า→ออก ไม้ขาดทุน

//====================================================================
// 🔒 INTERNAL
//====================================================================
#define TS_OPEN       0
#define TS_WAIT_OPEN  1
#define TS_CLOSING    2
#define TS_CLOSED     3
#define TS_WAIT_CLOSE 4   // ใกล้ตลาดปิดสัปดาห์: ห้ามเข้าไม้ใหม่

#define NKEY 16           // ระบบ (2) × ฝั่ง (2) × ระดับ (4): key = (sys × 2 + side) × 4 + lvl

const string OBJ_PREFIX     = "7LCEA_";
const string LABEL_LIVE_Z   = "7LCEA_LIVE_Z";
const long   WEEK_SEC       = 604800;
const long   DAY_SEC        = 86400;
const long   MERGE_GAP_SEC  = 12 * 3600;   // ช่องว่าง session สั้นกว่านี้ (เช่นพักรายวัน) ถือว่าตลาดยังเปิด
const double NEAR_ZONE      = 0.5;         // ระยะ "ใกล้ระดับ 1" สำหรับสีป้าย Z สด
const int    RP_SKIP_SEC    = 30;          // ดึง tick ช่วงหนึ่งไม่สำเร็จนานเกินนี้ → ข้ามช่วงนั้น
const long   RP_BUDGET_US   = 150000;      // เล่นซ้ำได้ไม่เกินกี่ไมโครวินาทีต่อรอบ
const int    LAYOUT_MAX_SHIFT = 3;         // ป้ายบนแท่งเลื่อนออกจากแท่งได้ไม่เกินกี่แถว (เกิน = ซ่อน)

struct WeekBlock {
   long s;   // วินาทีนับจากวันอาทิตย์ 00:00 (เวลาเซิร์ฟเวอร์)
   long e;
};

struct BarView {
   datetime t;
   double   hi, lo, open;
   bool     ok[2];        // [0] = ที่ High (SELL), [1] = ที่ Low (BUY)
   double   zr[2];
   double   zs[2];
   double   fz;           // Z_float (+ = ราคาเปิดเหนือ SMA)
};
struct ZCache {
   bool   ok;
   double ref, sY, sXY, sYY, sD, sDD, last_close;
   double prev_zr, prev_zs;   // Z ตอนปิดแท่งล่าสุด
};

// บันไดราคา Z ของแท่งหนึ่ง (ใช้ร่วมกันทั้ง EA จริงและ Tick Replay)
struct Ladder {
   datetime bar;
   bool     ok[NKEY];     // ระดับนี้ไปถึงได้ (และผ่านตัวกรองแท่งลอยถ้าเป็นระดับ 1)
   double   px[NKEY];     // ราคาของระดับ
   double   fz;           // F ของแท่ง (+ = ราคาเปิดเหนือ SMA)
};

CTrade    trade;
double    g_pmult        = 1.0;
bool      g_draw         = true;

// --- Z engine (แคชผลรวมของแท่งที่ปิดแล้ว) ---
ZCache    g_zc;
datetime  g_zbar_time    = 0;
bool      g_z_ready      = false;
double    g_ref          = 0.0;
bool      g_z_valid      = false;
double    g_z            = 0.0;   // Z สำหรับสีป้าย (ตัวที่ห่าง 0 มากกว่า)
double    g_z_reg        = 0.0;
double    g_z_sma        = 0.0;
double    g_center       = 0.0;   // ราคาเส้นกลาง Regression
double    g_sigma        = 0.0;   // ตัวหาร Regression ที่ใช้จริง
double    g_sma_mean     = 0.0;   // ราคา SMA20 (รวมแท่งปัจจุบัน)
double    g_sma_sd       = 0.0;
bool      g_sigma_floor  = false;
double    g_bar0_hi      = 0.0;
double    g_bar0_lo      = 0.0;
double    g_bar0_open    = 0.0;
double    g_bar0_fz      = 0.0;
double    g_bar0_fsma    = 0.0;
double    g_bar0_fsd     = 0.0;

// --- บันได + ออเดอร์ (EA จริง) ---
Ladder    g_lad;
datetime  g_fill[NKEY];           // แท่งที่ระดับนี้ถูกเกี่ยวแล้ว (เกี่ยวได้ 1 ครั้งต่อแท่ง)
long      g_key_try[NKEY];        // วางไม่สำเร็จ → ลองใหม่หลังเวลานี้ (msc)
bool      g_spread_blk   = false; // สเปรดกว้าง → ลบ Limit ชั่วคราว
datetime  g_del_retry    = 0;
datetime  g_cut_retry    = 0;       // ตัดจบแท่งไม่สำเร็จ → รอลองใหม่
datetime  g_cut_bar      = 0;       // จบแท่ง: ตัดไม้ที่ขาดทุนที่เปิดก่อนแท่งนี้ (0 = ไม่มีงานค้าง)
long      g_last_tick_msc = 0;
uint      g_tick_local   = 0;
uint      g_heavy_ms     = 0;
string    g_last_status  = "เริ่มทำงาน";

// สถานะต่อไม้จริง (โล่ไล่จี้) — สร้างเมื่อเห็นไม้ครั้งแรก, ลบเมื่อไม้ปิด
struct PosMon {
   ulong  tk;
   long   open_msc;
   double mfe;            // กำไรสูงสุด (ราคา)
   long   mfe_msc;
   double lock;           // ระยะล็อกของโล่ที่ตั้งแล้ว (ราคา, 0 = ยัง)
   long   lock_on;
   long   next_try;
};
PosMon    g_pm[];

// --- Session ---
WeekBlock g_blocks[];
int       g_block_count  = 0;
bool      g_always_open  = false;
bool      g_session_ok   = false;
datetime  g_blk_open     = 0;
datetime  g_blk_close    = 0;
bool      g_blk_valid    = false;

// --- UI ---
string    g_last_comment = "";
string    g_live_z_text  = "";
int       g_live_z_y     = -1;
string    g_zl_names[];
datetime  g_zl_times[];
datetime  g_barz_bar     = 0;
int       g_lbl_ver      = 0;
string    g_lay_sig      = "";

//====================================================================
// 🧰 HELPERS
//====================================================================
double PtsToPrice(double pts) { return pts * g_pmult * _Point; }
double PriceToPts(double px)  { return px / (g_pmult * _Point); }
double ND(double price)       { return NormalizeDouble(price, _Digits); }

datetime ServerNow() {
   datetime t = TimeTradeServer();
   if(t <= 0) t = TimeCurrent();
   return t;
}

datetime CurrentZBarTime() {
   return iTime(_Symbol, InpZ_Timeframe, 0);
}

double NormalizeLot(double lot) {
   double step = SymbolInfoDouble(_Symbol, SYMBOL_VOLUME_STEP);
   double vmin = SymbolInfoDouble(_Symbol, SYMBOL_VOLUME_MIN);
   double vmax = SymbolInfoDouble(_Symbol, SYMBOL_VOLUME_MAX);
   if(step <= 0.0) step = 0.01;
   lot = MathFloor(lot / step + 1e-9) * step;
   lot = MathMax(vmin, MathMin(vmax, lot));
   int digits = (int)MathMax(0, MathCeil(-MathLog10(step) - 1e-9));
   return NormalizeDouble(lot, digits);
}

string FormatDuration(long sec) {
   if(sec < 0) sec = 0;
   int d = (int)(sec / DAY_SEC);
   int h = (int)((sec % DAY_SEC) / 3600);
   int m = (int)((sec % 3600) / 60);
   int s = (int)(sec % 60);
   if(d > 0) return StringFormat("%dวัน %dชม. %02dน.", d, h, m);
   if(h > 0) return StringFormat("%dชม. %02dน.", h, m);
   return StringFormat("%dน. %02dว.", m, s);
}

bool IsOurPosition() {
   return (PositionGetInteger(POSITION_MAGIC) == InpMagic &&
           PositionGetString(POSITION_SYMBOL) == _Symbol);
}

void CountPositions(int &buys, int &sells) {
   buys = 0; sells = 0;
   for(int i = PositionsTotal() - 1; i >= 0; i--) {
      ulong ticket = PositionGetTicket(i);
      if(ticket == 0 || !IsOurPosition()) continue;
      if(PositionGetInteger(POSITION_TYPE) == POSITION_TYPE_BUY) buys++;
      else sells++;
   }
}

datetime BarStartOf(datetime t) {
   long per = PeriodSeconds(InpZ_Timeframe);
   return (per > 0) ? (datetime)((long)t - (long)t % per) : t;
}

string ShortSec(long sec) {
   if(sec < 0)    sec = 0;
   if(sec < 60)   return StringFormat("%dวิ", (int)sec);
   if(sec < 3600) return StringFormat("%dน.%02d", (int)(sec / 60), (int)(sec % 60));
   return StringFormat("%dชม.%02d", (int)(sec / 3600), (int)((sec % 3600) / 60));
}

string BarMinText(datetime t) {
   long sec = (long)t - (long)BarStartOf(t);
   return StringFormat("น.%02d:%02d", (int)(sec / 60), (int)(sec % 60));
}


string SysTag(int sys)  { return (sys == 0) ? "REG" : "SMA"; }
string SysChar(int sys) { return (sys == 0) ? "R" : "S"; }

// ระดับ lvl (0-3) → เปิดใช้ / Z / Lot
bool   LvlOn(int lvl)  { return (lvl == 0) ? InpL1_On : ((lvl == 1) ? InpL2_On : ((lvl == 2) ? InpL3_On : InpL4_On)); }
double LvlZ(int lvl)   { return (lvl == 0) ? InpL1_Z  : ((lvl == 1) ? InpL2_Z  : ((lvl == 2) ? InpL3_Z  : InpL4_Z)); }
double LvlLot(int lvl) { return NormalizeLot((lvl == 0) ? InpL1_Lot : ((lvl == 1) ? InpL2_Lot : ((lvl == 2) ? InpL3_Lot : InpL4_Lot))); }
bool   SysOn(int sys)  { return (sys == 0) ? InpEnableREG : InpEnableSMA; }

int    KeyOf(int sys, int side, int lvl) { return (sys * 2 + side) * 4 + lvl; }
int    KeySys(int key)  { return key / 8; }
int    KeySide(int key) { return (key / 4) % 2; }       // 0 = ฝั่งบน (Sell Limit) / 1 = ฝั่งล่าง (Buy Limit)
int    KeyLvl(int key)  { return key % 4; }
int    SideDir(int side) { return (side == 0) ? -1 : 1; } // ทิศของไม้: ฝั่งบน = SELL
string KeyTag(int key)  { return StringFormat("%s-%.1f %s", SysChar(KeySys(key)), LvlZ(KeyLvl(key)), (KeySide(key) == 0 ? "S" : "B")); }
string KeyComment(int key) { return StringFormat("%s %s L%d %s", InpOrderComment, SysChar(KeySys(key)), KeyLvl(key) + 1, (KeySide(key) == 0 ? "S" : "B")); }
bool   KeyEnabled(int key) { return SysOn(KeySys(key)) && LvlOn(KeyLvl(key)); }

// key จากคอมเมนต์ "<InpOrderComment> R L2 S" (−1 = อ่านไม่ได้)
int KeyFromComment(string c) {
   for(int k = 0; k < NKEY; k++) if(StringFind(c, KeyComment(k)) >= 0) return k;
   return -1;
}

//====================================================================
// 🧮 Z-SCORE ENGINE
//====================================================================
bool ComputeZ(double sy, double sxy, double syy, double y_last, double sd, double sdd,
              double &z_reg, double &z_sma, double &fit, double &sigma, bool &floored,
              double &mean, double &sd_sma) {
   double n   = (double)InpZ_Period;
   double sx  = n * (n - 1.0) / 2.0;
   double sxx = (n - 1.0) * n * (2.0 * n - 1.0) / 6.0;

   mean          = sy / n;
   double var_sm = syy / n - mean * mean;
   if(var_sm <= 0.0) return false;
   sd_sma        = MathSqrt(var_sm);

   double denom = n * sxx - sx * sx;
   double b     = (n * sxy - sx * sy) / denom;
   double a     = (sy - b * sx) / n;
   fit          = a + b * (n - 1.0);

   double ssr = syy - a * sy - b * sxy;
   if(ssr < 0.0) ssr = 0.0;
   double sd_res = MathSqrt(ssr / n);

   // StdDev ของส่วนต่างราคาต่อแท่ง (n-1 ค่า) — สเกลความผันผวนที่ไม่พองตามความชันเทรนด์
   double m      = n - 1.0;
   double md     = sd / m;
   double var_d  = sdd / m - md * md;
   double sd_min = (var_d > 0.0) ? MathSqrt(var_d) * InpSigmaFloorMult : 0.0;

   floored = (sd_res < sd_min);
   sigma   = floored ? sd_min : sd_res;
   if(sigma <= 0.0) return false;

   z_reg = (y_last - fit)  / sigma;
   z_sma = (y_last - mean) / sd_sma;
   return true;
}

bool BuildZCache(const double &c[], ZCache &zc) {
   int n = InpZ_Period;
   zc.ok  = false;
   zc.ref = c[n - 1];

   // 1. Z ตอนปิดแท่งล่าสุด (n แท่งปิด, แท่งล่าสุดอยู่ x = n-1)
   double sy = 0.0, sxy = 0.0, syy = 0.0, sd = 0.0, sdd = 0.0;
   for(int k = 0; k < n; k++) {
      double y = c[k] - zc.ref;
      sy += y; sxy += k * y; syy += y * y;
      if(k > 0) { double d = c[k] - c[k - 1]; sd += d; sdd += d * d; }
   }
   double zr, zs, fit, sig, mn, ssd;
   bool   fl;
   if(ComputeZ(sy, sxy, syy, 0.0, sd, sdd, zr, zs, fit, sig, fl, mn, ssd)) { zc.prev_zr = zr; zc.prev_zs = zs; }
   else                                                                     { zc.prev_zr = 0.0; zc.prev_zs = 0.0; }

   // 2. แคชแท่งปิด n-1 แท่งล่าสุดสำหรับคำนวณสด (x = 0..n-2) + ส่วนต่างระหว่างแท่งปิด (n-2 ค่า)
   zc.sY = 0.0; zc.sXY = 0.0; zc.sYY = 0.0; zc.sD = 0.0; zc.sDD = 0.0;
   for(int k = 1; k < n; k++) {
      double y = c[k] - zc.ref;
      int    x = k - 1;
      zc.sY += y; zc.sXY += x * y; zc.sYY += y * y;
      if(k > 1) { double d = c[k] - c[k - 1]; zc.sD += d; zc.sDD += d * d; }
   }
   zc.last_close = c[n - 1];
   zc.ok = true;
   return true;
}

bool ZAtPrice(const ZCache &zc, double price, double &zr, double &zs,
              double &fit, double &sig, bool &fl, double &mn, double &ssd) {
   if(!zc.ok) return false;
   double n  = (double)InpZ_Period;
   double y  = price - zc.ref;
   double d0 = price - zc.last_close;
   return ComputeZ(zc.sY + y, zc.sXY + (n - 1.0) * y, zc.sYY + y * y, y,
                   zc.sD + d0, zc.sDD + d0 * d0, zr, zs, fit, sig, fl, mn, ssd);
}

bool ZForBarPrice(const double &c[], int j, double price, double &z_reg, double &z_sma) {
   int n = InpZ_Period;
   if(j < n - 1) return false;
   double ref = c[j - 1];
   double sy = 0.0, sxy = 0.0, syy = 0.0, sd = 0.0, sdd = 0.0;
   for(int k = 0; k < n - 1; k++) {
      int    idx = j - (n - 1) + k;
      double y   = c[idx] - ref;
      sy += y; sxy += k * y; syy += y * y;
      if(k > 0) { double d = c[idx] - c[idx - 1]; sd += d; sdd += d * d; }
   }
   double y = price - ref;
   sy += y; sxy += (n - 1) * y; syy += y * y;
   double d0 = price - c[j - 1];
   sd += d0; sdd += d0 * d0;
   double fit, sig, mn, ssd;
   bool   fl;
   return ComputeZ(sy, sxy, syy, y, sd, sdd, z_reg, z_sma, fit, sig, fl, mn, ssd);
}

double FloatAtOpen(const ZCache &zc, double open, double &sma, double &sd) {
   double zr, zs, fit, sig, mn, ssd;
   bool   fl;
   sma = 0.0; sd = 0.0;
   if(open <= 0.0 || !ZAtPrice(zc, open, zr, zs, fit, sig, fl, mn, ssd) || ssd <= 0.0) return 0.0;
   sma = zc.ref + mn;
   sd  = ssd;
   return (open - sma) / sd;
}

bool SmaSdAt(const double &c[], int j, double px, double &sma, double &sd) {
   int n = InpZ_Period;
   if(j < n - 1) return false;
   double s = px - c[j - 1], ss = s * s, ref = c[j - 1];
   for(int k = j - n + 1; k <= j - 1; k++) { double d = c[k] - ref; s += d; ss += d * d; }
   double m = s / n, v = ss / n - m * m;
   if(v <= 0.0) return false;
   sma = ref + m;
   sd  = MathSqrt(v);
   return true;
}


// Z ของระบบ sys (0 = Z_reg / 1 = Z_SMA) ที่ราคา px ด้วยแคชแท่งปิด
bool ZSysAt(const ZCache &zc, int sys, double px, double &z) {
   double zr, zs, fit, sig, mn, ssd;
   bool   fl;
   if(!ZAtPrice(zc, px, zr, zs, fit, sig, fl, mn, ssd)) return false;
   z = (sys == 0) ? zr : zs;
   return true;
}

// ราคาที่ทำให้ Z ของระบบ sys = target (side 0 = ฝั่งบน Z+ / 1 = ฝั่งล่าง Z−) — ค้นแบบแบ่งครึ่ง
//   เริ่มจากค่าเฉลี่ยของ n−1 แท่งปิด → ขยายออกทีละ 2 เท่าจน Z ถึง target (ไม่ถึงภายใน 400 SD = ไปไม่ถึง) → แบ่งครึ่ง 60 รอบ
bool LevelPrice(const ZCache &zc, int sys, int side, double target, double &price) {
   if(!zc.ok) return false;
   double m1   = InpZ_Period - 1.0;
   double mean = zc.ref + zc.sY / m1;
   double var  = zc.sYY / m1 - (zc.sY / m1) * (zc.sY / m1);
   double step = (var > 0.0) ? MathSqrt(var) : PtsToPrice(1000.0);
   double g    = (side == 0) ? 1.0 : -1.0;
   double lo = mean, hi = mean, z;
   bool   found = false;
   for(int k = 0; k < 12; k++) {   // 1, 2, 4 … 2048 SD — หยุดเมื่อเกิน 400 SD
      double d = step * MathPow(2.0, k);
      if(d > step * 400.0) break;
      hi = mean + g * d;
      if(!ZSysAt(zc, sys, hi, z)) return false;
      if(g * z >= target) { found = true; break; }
      lo = hi;
   }
   if(!found) return false;
   for(int it = 0; it < 60; it++) {
      double mid = (lo + hi) / 2.0;
      if(!ZSysAt(zc, sys, mid, z)) return false;
      if(g * z >= target) hi = mid; else lo = mid;
   }
   price = hi;
   return true;
}

// สร้างบันไดของแท่ง: ราคาทุกระดับ + ตัวกรองแท่งลอยของระดับ 1
void BuildLadder(Ladder &L, const ZCache &zc, datetime bar, double fz) {
   L.bar = bar;
   L.fz  = fz;
   for(int k = 0; k < NKEY; k++) { L.ok[k] = false; L.px[k] = 0.0; }
   if(!zc.ok) return;
   for(int sys = 0; sys < 2; sys++) {
      for(int side = 0; side < 2; side++) {
         double p;
         for(int lvl = 0; lvl < 4; lvl++) {
            int k = KeyOf(sys, side, lvl);
            if(LevelPrice(zc, sys, side, LvlZ(lvl), p)) { L.ok[k] = true; L.px[k] = p; }
         }
         // ระดับ 1 ต้องเป็นแท่งลอย (F ทิศเดียวกับฝั่ง)
         double fside = (side == 0) ? fz : -fz;
         if(InpFloatFilter && fside <= InpFloatMin) L.ok[KeyOf(sys, side, 0)] = false;
      }
   }
}

// SL ของออเดอร์ระดับ key: ราคาระดับ ± InpSL_Pts (ฝั่งขาดทุน)
double SLFor(const Ladder &L, int key) { return L.px[key] - SideDir(KeySide(key)) * PtsToPrice(InpSL_Pts); }

// 3 นาทีสุดท้ายของแท่ง (InpNoLimitLast_Min) → ไม่มี Limit
bool LateInBar(datetime bar, datetime t) {
   return InpNoLimitLast_Min > 0 && bar > 0 && t >= bar + (datetime)PeriodSeconds(InpZ_Timeframe) - (datetime)(InpNoLimitLast_Min * 60);
}

// TP ของไม้ (dir = ทิศของไม้)
double TPOf(int dir, double entry) { return (InpTP_Pts > 0.0) ? entry + dir * PtsToPrice(InpTP_Pts) : 0.0; }

// เพดานสเปรดแบบมีช่วงกันสั่น: เกิน InpMaxSpread_Pts = บล็อก / กลับมา ≤ 80% = ปลดบล็อก
bool SpreadBlocked(bool &blk, double bid, double ask) {
   double sp = PriceToPts(ask - bid);
   if(!blk && sp > InpMaxSpread_Pts) blk = true;
   else if(blk && sp <= InpMaxSpread_Pts * 0.8) blk = false;
   return blk;
}

double TrailLock(double mfe) {
   if(InpTrailStart_Pts <= 0.0 || mfe < PtsToPrice(InpTrailStart_Pts)) return 0.0;
   double start = PtsToPrice(InpTrailStart_Pts), step = PtsToPrice(InpTrailStep_Pts);
   double peak  = (step > 0.0) ? start + MathFloor((mfe - start) / step + 1e-9) * step : mfe;
   double lock  = peak - PtsToPrice(InpTrailDist_Pts);
   if(InpTrailMaxLock_Pts > 0.0) lock = MathMin(lock, PtsToPrice(InpTrailMaxLock_Pts));
   return lock;
}

bool SLBetter(int dir, double a, double b) { return (b <= 0.0) || ((dir == 1) ? (a > b + _Point * 0.5) : (a < b - _Point * 0.5)); }



//====================================================================
// 🕒 SESSION (เวลาเปิด/ปิดตลาดรายสัปดาห์)
//====================================================================
bool BuildWeekBlocks() {
   WeekBlock raw[];
   int n = 0;
   for(int d = 0; d < 7; d++) {
      for(uint idx = 0; idx < 16; idx++) {
         datetime from = 0, to = 0;
         if(!SymbolInfoSessionTrade(_Symbol, (ENUM_DAY_OF_WEEK)d, idx, from, to)) break;
         long s = (long)d * DAY_SEC + (long)from;
         long e = (long)d * DAY_SEC + (long)to;
         if(e <= s) e += DAY_SEC;   // session ข้ามเที่ยงคืน
         ArrayResize(raw, n + 1);
         raw[n].s = s;
         raw[n].e = e;
         n++;
      }
   }
   g_block_count = 0;
   g_always_open = false;
   if(n == 0) return false;

   // เรียงตามเวลาเริ่ม
   for(int i = 1; i < n; i++) {
      WeekBlock key = raw[i];
      int j = i - 1;
      while(j >= 0 && raw[j].s > key.s) { raw[j + 1] = raw[j]; j--; }
      raw[j + 1] = key;
   }

   // รวม session ที่ต่อกัน / มีช่องว่างสั้น (พักรายวัน) ให้เป็นช่วงเดียว
   ArrayResize(g_blocks, n);
   for(int i = 0; i < n; i++) {
      if(g_block_count > 0 && raw[i].s - g_blocks[g_block_count - 1].e <= MERGE_GAP_SEC) {
         g_blocks[g_block_count - 1].e = MathMax(g_blocks[g_block_count - 1].e, raw[i].e);
      } else {
         g_blocks[g_block_count] = raw[i];
         g_block_count++;
      }
   }

   // รวมช่วงท้ายสัปดาห์กับช่วงต้นสัปดาห์ หากต่อกันข้ามคืนวันเสาร์→อาทิตย์
   if(g_block_count > 1 &&
      (g_blocks[0].s + WEEK_SEC) - g_blocks[g_block_count - 1].e <= MERGE_GAP_SEC) {
      g_blocks[g_block_count - 1].e = g_blocks[0].e + WEEK_SEC;
      for(int i = 1; i < g_block_count; i++) g_blocks[i - 1] = g_blocks[i];
      g_block_count--;
   }
   else if(g_block_count == 1 &&
           (g_blocks[0].s + WEEK_SEC) - g_blocks[0].e <= MERGE_GAP_SEC) {
      g_always_open = true;   // ตลาดเปิดตลอดสัปดาห์
   }
   ArrayResize(g_blocks, g_block_count);
   return (g_block_count > 0);
}

bool LocateBlockAt(datetime t_now, datetime &open_t, datetime &close_t) {
   MqlDateTime dt;
   TimeToStruct(t_now, dt);
   datetime week_start = t_now - (datetime)(dt.day_of_week * DAY_SEC + dt.hour * 3600 + dt.min * 60 + dt.sec);
   long t = (long)(t_now - week_start);

   for(int i = 0; i < g_block_count; i++) {
      long s = g_blocks[i].s, e = g_blocks[i].e;
      if(t >= s && t < e) {
         open_t  = week_start + (datetime)s;
         close_t = week_start + (datetime)e;
         return true;
      }
      if(t + WEEK_SEC >= s && t + WEEK_SEC < e) {   // ช่วงที่เริ่มสัปดาห์ก่อนแล้วลากข้ามมา
         open_t  = week_start + (datetime)(s - WEEK_SEC);
         close_t = week_start + (datetime)(e - WEEK_SEC);
         return true;
      }
   }
   return false;
}

bool LocateBlock(datetime now) {
   if(g_blk_valid && now >= g_blk_open && now < g_blk_close) return true;
   g_blk_valid = LocateBlockAt(now, g_blk_open, g_blk_close);
   return g_blk_valid;
}

int GetTimeStateAt(datetime t) {
   if(!g_session_ok || g_always_open) return TS_OPEN;
   datetime o, c;
   if(!LocateBlockAt(t, o, c)) return TS_CLOSED;
   if(t >= c - (datetime)(InpCloseBeforeClose_Min * 60)) return TS_CLOSING;
   if(t >= c - (datetime)(InpNoTradeBeforeClose_Min * 60)) return TS_WAIT_CLOSE;
   if(t <  o + (datetime)(InpNoTradeAfterOpen_Min * 60)) return TS_WAIT_OPEN;
   return TS_OPEN;
}

datetime ForceCloseTimeAt(datetime t) {
   if(!g_session_ok || g_always_open) return 0;
   datetime o, c;
   if(!LocateBlockAt(t, o, c)) return 0;
   return c - (datetime)(InpCloseBeforeClose_Min * 60);
}

int GetTimeState(datetime now) {
   if(!g_session_ok || g_always_open) return TS_OPEN;
   if(!LocateBlock(now)) return TS_CLOSED;
   if(now >= g_blk_close - (datetime)(InpCloseBeforeClose_Min * 60)) return TS_CLOSING;
   if(now >= g_blk_close - (datetime)(InpNoTradeBeforeClose_Min * 60)) return TS_WAIT_CLOSE;
   if(now <  g_blk_open  + (datetime)(InpNoTradeAfterOpen_Min * 60)) return TS_WAIT_OPEN;
   return TS_OPEN;
}

string TimeStateText(int ts, datetime now) {
   if(!g_session_ok)  return "⚠️ ไม่มีข้อมูล Session (ไม่กรองเวลา)";
   if(g_always_open)  return "ตลาดเปิดตลอด (ไม่กรองเวลา)";
   switch(ts) {
      case TS_OPEN:
         return "✅ เทรดได้ | อีก " + FormatDuration((long)(g_blk_close - (datetime)(MathMax(InpNoTradeBeforeClose_Min, InpCloseBeforeClose_Min) * 60) - now)) + " จะห้ามเข้าไม้ก่อนปิดสัปดาห์";
      case TS_WAIT_CLOSE:
         return "⏳ ห้ามเข้า (ใกล้ตลาดปิดสัปดาห์) | อีก " + FormatDuration((long)(g_blk_close - (datetime)(InpCloseBeforeClose_Min * 60) - now)) + " จะบังคับปิดทุกไม้";
      case TS_WAIT_OPEN:
         return "⏳ ห้ามเข้า (ชั่วโมงแรกหลังเปิดสัปดาห์) | อีก " + FormatDuration((long)(g_blk_open + (datetime)(InpNoTradeAfterOpen_Min * 60) - now));
      case TS_CLOSING:
         return "🛑 ช่วงบังคับปิดก่อนตลาดปิด | ตลาดปิดในอีก " + FormatDuration((long)(g_blk_close - now));
   }
   return "💤 ตลาดปิด";
}


bool TradeAllowed() {
   return TerminalInfoInteger(TERMINAL_TRADE_ALLOWED) && MQLInfoInteger(MQL_TRADE_ALLOWED);
}

//====================================================================
// 📈 Z สด + แท่งใหม่ (EA จริง)
//====================================================================
bool RefreshClosedBars() {
   datetime t0 = CurrentZBarTime();
   if(t0 == 0) return false;
   if(g_z_ready && t0 == g_zbar_time) return true;
   int    n = InpZ_Period;
   double c[];
   if(CopyClose(_Symbol, InpZ_Timeframe, 1, n, c) != n) { g_z_ready = false; return false; }
   BuildZCache(c, g_zc);
   g_ref       = g_zc.ref;
   g_bar0_hi   = iHigh(_Symbol, InpZ_Timeframe, 0);
   g_bar0_lo   = iLow (_Symbol, InpZ_Timeframe, 0);
   g_bar0_open = iOpen(_Symbol, InpZ_Timeframe, 0);
   g_bar0_fz   = FloatAtOpen(g_zc, g_bar0_open, g_bar0_fsma, g_bar0_fsd);
   if(t0 != g_zbar_time) {   // แท่งใหม่: บันไดใหม่ + ระดับที่ถูกเกี่ยวไปแล้วในแท่งนี้ (เริ่ม EA กลางแท่ง) + ตัดไม้ขาดทุนของแท่งก่อน
      BuildLadder(g_lad, g_zc, t0, g_bar0_fz);
      FillRestore(t0);
      if(g_zbar_time != 0 && InpCutLossAtBarEnd) g_cut_bar = t0;
   }
   g_zbar_time = t0;
   g_z_ready   = true;
   return true;
}

bool UpdateZ(double bid) {
   g_z_valid = false;
   if(!RefreshClosedBars()) return false;
   if(bid > g_bar0_hi) g_bar0_hi = bid;
   if(g_bar0_lo <= 0.0 || bid < g_bar0_lo) g_bar0_lo = bid;
   double zr, zs, fit, sig, mn, ssd;
   bool   fl;
   if(!ZAtPrice(g_zc, bid, zr, zs, fit, sig, fl, mn, ssd)) return false;
   g_z_reg = zr; g_z_sma = zs;
   g_z     = (MathAbs(zr) >= MathAbs(zs)) ? zr : zs;
   g_sma_mean = g_ref + mn; g_sma_sd = ssd; g_center = g_ref + fit; g_sigma = sig; g_sigma_floor = fl;
   g_z_valid = true;
   return true;
}

// ระดับที่ถูกเกี่ยวแล้วในแท่ง bar (จากดีลเปิดในประวัติ — ทนการรีสตาร์ท)
void FillRestore(datetime bar) {
   for(int k = 0; k < NKEY; k++) if(g_fill[k] != bar) g_fill[k] = 0;
   if(!HistorySelect(bar, ServerNow() + 60)) return;
   for(int i = 0; i < HistoryDealsTotal(); i++) {
      ulong d = HistoryDealGetTicket(i);
      if(d == 0 || HistoryDealGetInteger(d, DEAL_MAGIC) != InpMagic || HistoryDealGetString(d, DEAL_SYMBOL) != _Symbol) continue;
      if(HistoryDealGetInteger(d, DEAL_ENTRY) != DEAL_ENTRY_IN || (datetime)HistoryDealGetInteger(d, DEAL_TIME) < bar) continue;
      int k = KeyFromComment(HistoryDealGetString(d, DEAL_COMMENT));
      if(k >= 0) g_fill[k] = bar;
   }
}

//====================================================================
// 💼 ORDER MANAGEMENT (EA จริง)
//====================================================================
bool IsOurOrder() { return (OrderGetInteger(ORDER_MAGIC) == InpMagic && OrderGetString(ORDER_SYMBOL) == _Symbol); }

// วาง Limit ของระดับ key ที่ราคาบันได (SL / TP ตามบันได)
bool PlaceLimit(int key, double bid, double ask) {
   int    side = KeySide(key), dir = SideDir(side);
   double px   = ND(g_lad.px[key]), sl = ND(SLFor(g_lad, key)), tp = ND(TPOf(dir, g_lad.px[key]));
   double lot  = LvlLot(KeyLvl(key));
   datetime exp_bar = g_lad.bar + (datetime)PeriodSeconds(InpZ_Timeframe);
   ENUM_ORDER_TYPE_TIME tt    = ORDER_TIME_GTC;
   datetime             exp_t = 0;
   if((SymbolInfoInteger(_Symbol, SYMBOL_EXPIRATION_MODE) & SYMBOL_EXPIRATION_SPECIFIED) != 0) { tt = ORDER_TIME_SPECIFIED; exp_t = exp_bar + 60; }   // EA ลบเองตอนจบแท่ง, โบรกเป็นตัวสำรอง
   bool ok = (dir == -1) ? trade.SellLimit(lot, px, _Symbol, sl, tp, tt, exp_t, KeyComment(key))
                         : trade.BuyLimit (lot, px, _Symbol, sl, tp, tt, exp_t, KeyComment(key));
   uint rc = trade.ResultRetcode();
   if(ok && (rc == TRADE_RETCODE_DONE || rc == TRADE_RETCODE_PLACED)) return true;
   g_last_status = StringFormat("❌ วาง %s %s ไม่สำเร็จ: %u %s", KeyTag(key), (dir == -1 ? "SELL LIMIT" : "BUY LIMIT"), rc, trade.ResultRetcodeDescription());
   Print(g_last_status);
   return false;
}

// ซิงก์ Limit กับบันไดของแท่งนี้ (ทุก tick + 200 ms):
//   ลบ = แท่งเก่า / ระดับปิด / ถูกเกี่ยวแล้วแท่งนี้ / ช่วงห้ามเข้า / สเปรดกว้าง / 3 นาทีสุดท้ายของแท่ง | วาง = ระดับที่ขาด (ราคายังไม่เลยระดับ)
void LiveLadderSync(datetime now, int ts, long now_msc, double bid, double ask) {
   if(g_lad.bar == 0) return;
   bool allowed = (ts == TS_OPEN) && TradeAllowed() && !SpreadBlocked(g_spread_blk, bid, ask) && !LateInBar(g_lad.bar, now);
   bool present[NKEY];
   ArrayInitialize(present, false);
   for(int i = OrdersTotal() - 1; i >= 0; i--) {
      ulong t = OrderGetTicket(i);
      if(t == 0 || !IsOurOrder()) continue;
      int  k   = KeyFromComment(OrderGetString(ORDER_COMMENT));
      bool old = (BarStartOf((datetime)OrderGetInteger(ORDER_TIME_SETUP)) != g_lad.bar);
      bool keep = (k >= 0 && !old && allowed && KeyEnabled(k) && g_lad.ok[k] && g_fill[k] != g_lad.bar);
      if(k >= 0) present[k] = true;              // มีออเดอร์ของระดับนี้อยู่ (เก็บไว้ / รอลบ) → ไม่วางซ้ำรอบนี้
      if(keep || now < g_del_retry) continue;
      if(!trade.OrderDelete(t)) g_del_retry = now + 1;
   }
   if(!allowed) return;
   double stops = (double)SymbolInfoInteger(_Symbol, SYMBOL_TRADE_STOPS_LEVEL) * _Point;
   for(int k = 0; k < NKEY; k++) {
      if(present[k] || !KeyEnabled(k) || !g_lad.ok[k] || g_fill[k] == g_lad.bar || now_msc < g_key_try[k]) continue;
      int dir = SideDir(KeySide(k));
      if(dir == -1 ? (g_lad.px[k] - bid < stops + _Point) : (ask - g_lad.px[k] < stops + _Point)) continue;   // ราคาเลย / ชิดระดับ → รอราคากลับเข้ามา
      if(!PlaceLimit(k, bid, ask)) g_key_try[k] = now_msc + 1000;
   }
}

void DeletePendings(string why) {
   for(int i = OrdersTotal() - 1; i >= 0; i--) {
      ulong ticket = OrderGetTicket(i);
      if(ticket == 0 || !IsOurOrder()) continue;
      if(!trade.OrderDelete(ticket))
         PrintFormat("❌ ยกเลิกออเดอร์รอ #%I64u ไม่สำเร็จ: %u %s (จะลองใหม่) — %s", ticket, trade.ResultRetcode(), trade.ResultRetcodeDescription(), why);
   }
}

void CloseAllPositions() {
   DeletePendings("ก่อนตลาดปิดสัปดาห์");
   for(int i = PositionsTotal() - 1; i >= 0; i--) {
      ulong ticket = PositionGetTicket(i);
      if(ticket == 0 || !IsOurPosition()) continue;
      if(trade.PositionClose(ticket)) PrintFormat("🛑 ปิดไม้ #%I64u ก่อนตลาดปิดสัปดาห์", ticket);
      else PrintFormat("❌ ปิดไม้ #%I64u ไม่สำเร็จ: %u %s (จะลองใหม่)", ticket, trade.ResultRetcode(), trade.ResultRetcodeDescription());
   }
}

// สถานะไม้ (สร้างเมื่อเห็นไม้ครั้งแรก) — รีสตาร์ท: ประมาณกำไรสูงสุดจากแท่ง M1 ตั้งแต่เข้า
int PosMonGet(ulong tk, long open_msc, long now_msc, double prof, int dir, double open_px) {
   for(int i = ArraySize(g_pm) - 1; i >= 0; i--) if(g_pm[i].tk == tk) return i;
   int n = ArraySize(g_pm);
   ArrayResize(g_pm, n + 1);
   g_pm[n].tk       = tk;
   g_pm[n].open_msc = open_msc;
   g_pm[n].mfe      = MathMax(MathMax(0.0, prof), MfeSince(dir, open_px, (datetime)(open_msc / 1000)));
   g_pm[n].mfe_msc  = now_msc;
   g_pm[n].lock     = 0.0;
   g_pm[n].lock_on  = 0;
   g_pm[n].next_try = 0;
   return n;
}

double MfeSince(int dir, double open_px, datetime opened) {
   datetime now  = ServerNow();
   datetime from = (datetime)((long)opened - (long)opened % 60 + 60);
   if(now - opened < 120 || from >= now) return 0.0;
   double v[];
   if(dir == 1) { if(CopyHigh(_Symbol, PERIOD_M1, from, now, v) <= 0) return 0.0; return MathMax(0.0, v[ArrayMaximum(v)] - open_px); }
   if(CopyLow(_Symbol, PERIOD_M1, from, now, v) <= 0) return 0.0;
   return MathMax(0.0, open_px - v[ArrayMinimum(v)]);
}


void PosMonPrune() {
   int n = ArraySize(g_pm), w = 0;
   for(int i = 0; i < n; i++) if(PositionSelectByTicket(g_pm[i].tk)) g_pm[w++] = g_pm[i];
   if(w != n) ArrayResize(g_pm, w);
}

long NowMsc() {
   long srv = (long)ServerNow() * 1000;
   if(g_last_tick_msc <= 0) return srv;
   return MathMax(g_last_tick_msc + (long)(GetTickCount() - g_tick_local), srv);
}


// ทุกไม้ (ทุก tick + 200 ms): จบแท่ง = ตัดไม้ขาดทุน → โล่ไล่จี้
void ManagePositions(long now_msc) {
   double bid = SymbolInfoDouble(_Symbol, SYMBOL_BID), ask = SymbolInfoDouble(_Symbol, SYMBOL_ASK);
   if(bid <= 0.0 || ask <= 0.0) return;
   double stops  = (double)SymbolInfoInteger(_Symbol, SYMBOL_TRADE_STOPS_LEVEL)  * _Point;
   double freeze = (double)SymbolInfoInteger(_Symbol, SYMBOL_TRADE_FREEZE_LEVEL) * _Point;
   PosMonPrune();
   bool cut_left = false;
   for(int i = PositionsTotal() - 1; i >= 0; i--) {
      ulong ticket = PositionGetTicket(i);
      if(ticket == 0 || !IsOurPosition()) continue;
      int    dir  = (PositionGetInteger(POSITION_TYPE) == POSITION_TYPE_BUY) ? 1 : -1;
      double open = PositionGetDouble(POSITION_PRICE_OPEN);
      if(g_cut_bar > 0 && (datetime)PositionGetInteger(POSITION_TIME) < g_cut_bar) {   // จบแท่ง: ไม้ที่เปิดก่อนแท่งนี้และขาดทุน → ตัด
         double pr = (dir == 1) ? (bid - open) : (open - ask);
         if(pr < 0.0) {
            cut_left = true;
            if(TimeCurrent() < g_cut_retry) continue;
            string cm = PositionGetString(POSITION_COMMENT);
            if(trade.PositionClose(ticket)) PrintFormat("✂️ #%I64u (%s) จบแท่งขาดทุน %.0f จุด → ตัดทิ้ง", ticket, cm, PriceToPts(pr));
            else { g_cut_retry = TimeCurrent() + 2; PrintFormat("❌ ตัด #%I64u ไม่สำเร็จ: %u %s (ลองใหม่ใน 2 วินาที)", ticket, trade.ResultRetcode(), trade.ResultRetcodeDescription()); }
            continue;
         }
      }
      double sl   = PositionGetDouble(POSITION_SL);
      double tp   = PositionGetDouble(POSITION_TP);
      double prof = (dir == 1) ? (bid - open) : (open - ask);
      int    k    = PosMonGet(ticket, PositionGetInteger(POSITION_TIME_MSC), now_msc, prof, dir, open);
      if(prof > g_pm[k].mfe) { g_pm[k].mfe = prof; g_pm[k].mfe_msc = now_msc; }
      if(now_msc < g_pm[k].next_try || !PositionSelectByTicket(ticket)) continue;
      double lock = TrailLock(g_pm[k].mfe);
      if(lock == 0.0) continue;
      double target = ND(open + dir * lock);
      if(!SLBetter(dir, target, sl)) continue;
      if(dir == 1 ? (bid - target < stops) : (target - ask < stops)) continue;
      if(sl > 0.0 && (dir == 1 ? (bid - sl <= freeze) : (sl - ask <= freeze))) continue;
      if(trade.PositionModify(ticket, target, tp)) {
         if(g_pm[k].lock_on == 0) g_pm[k].lock_on = now_msc;
         g_pm[k].lock = lock;
         PrintFormat("🛡️ #%I64u (%s) โล่: กำไรสูงสุด %.0f → SL %s (ล็อก %+.0f จุด)", ticket, PositionGetString(POSITION_COMMENT),
                     PriceToPts(g_pm[k].mfe), DoubleToString(target, _Digits), PriceToPts(lock));
      } else {
         g_pm[k].next_try = now_msc + 500;
         PrintFormat("⚠️ ขยับโล่ #%I64u ไม่สำเร็จ: %u %s (จะลองใหม่)", ticket, trade.ResultRetcode(), trade.ResultRetcodeDescription());
      }
   }
   if(!cut_left) g_cut_bar = 0;   // ตัดครบแล้ว (ไม้ที่กลับมากำไรก่อนสั่งสำเร็จ = ถือต่อ)
}

//====================================================================
// 🏷️ ป้าย Z บนแท่ง (R / S / F)
//====================================================================
void RememberBarZLabel(string name, datetime t) {
   for(int i = ArraySize(g_zl_names) - 1; i >= 0; i--)
      if(g_zl_names[i] == name) return;
   int n = ArraySize(g_zl_names);
   ArrayResize(g_zl_names, n + 1);
   ArrayResize(g_zl_times, n + 1);
   g_zl_names[n] = name;
   g_zl_times[n] = t;
}

void SetLabelText(string name, string text) {
   if(ObjectGetString(0, name, OBJPROP_TEXT) == text) return;
   ObjectSetString(0, name, OBJPROP_TEXT, text);
   g_lbl_ver++;
}

void DeleteLabel(string name) {
   if(ObjectFind(0, name) < 0) return;
   ObjectDelete(0, name);
   g_lbl_ver++;
}

void EnsureBarText(string name, datetime t, double price, bool up, color clr, bool bold) {
   if(ObjectFind(0, name) < 0) {
      ObjectCreate(0, name, OBJ_TEXT, 0, t, ND(price));
      ObjectSetString(0,  name, OBJPROP_FONT, bold ? "Arial Bold" : "Arial");
      ObjectSetInteger(0, name, OBJPROP_FONTSIZE, InpBarZFontSize);
      ObjectSetInteger(0, name, OBJPROP_ANCHOR, up ? ANCHOR_LOWER : ANCHOR_UPPER);
      ObjectSetInteger(0, name, OBJPROP_SELECTABLE, false);
      ObjectSetInteger(0, name, OBJPROP_HIDDEN, true);
      RememberBarZLabel(name, t);
      g_lbl_ver++;
   }
   if((color)ObjectGetInteger(0, name, OBJPROP_COLOR) != clr) ObjectSetInteger(0, name, OBJPROP_COLOR, clr);
}

void SetLabelVisible(string name, bool vis) {
   long tf = vis ? OBJ_ALL_PERIODS : OBJ_NO_PERIODS;
   if(ObjectGetInteger(0, name, OBJPROP_TIMEFRAMES) != tf) ObjectSetInteger(0, name, OBJPROP_TIMEFRAMES, tf);
}

void PruneBarZLabels() {
   datetime cutoff = iTime(_Symbol, InpZ_Timeframe, InpBarZBars);
   if(cutoff == 0) return;
   int n = ArraySize(g_zl_names), w = 0;
   for(int i = 0; i < n; i++) {
      if(g_zl_times[i] < cutoff || ObjectFind(0, g_zl_names[i]) < 0) {
         ObjectDelete(0, g_zl_names[i]);
         g_lbl_ver++;
         continue;
      }
      g_zl_names[w] = g_zl_names[i];
      g_zl_times[w] = g_zl_times[i];
      w++;
   }
   if(w != n) { ArrayResize(g_zl_names, w); ArrayResize(g_zl_times, w); }
}


// ระดับลึกสุดที่ระบบที่เปิดอยู่ถึงที่ Z นี้ (zd = Z ทิศของฝั่ง, fside = F ทิศเดียวกัน) — 0 = ไม่ถึงระดับ 1
int ReachLevel(double zd, double fside) {
   for(int lvl = 3; lvl >= 0; lvl--) {
      if(!LvlOn(lvl) || zd <= LvlZ(lvl)) continue;
      if(lvl == 0 && InpFloatFilter && fside <= InpFloatMin) continue;
      return lvl + 1;
   }
   return 0;
}

void SetBarZLabels(const BarView &v) {
   double off = PtsToPrice(InpBarZOffset_Pts);
   string ts  = IntegerToString((long)v.t);
   for(int side = 0; side < 2; side++) {
      string name = OBJ_PREFIX + (side == 0 ? "ZL_S_" : "ZL_B_") + ts;
      double g    = (side == 0) ? 1.0 : -1.0;
      double ar = g * v.zr[side], az = g * v.zs[side], fs = g * v.fz;
      bool   show = v.ok[side] && (ar > InpL1_Z || az > InpL1_Z);
      if(!show) { DeleteLabel(name); continue; }
      int   lr  = InpEnableREG ? ReachLevel(ar, fs) : 0;
      int   ls  = InpEnableSMA ? ReachLevel(az, fs) : 0;
      color clr = (lr == 0 && ls == 0) ? InpClrBarZOther : (side == 0 ? InpClrBarZSell : InpClrBarZBuy);
      double price = (side == 0) ? (v.hi + off) : (v.lo - off);
      EnsureBarText(name, v.t, price, side == 0, clr, true);
      SetLabelText(name, StringFormat("R%+.2f  S%+.2f  F%+.1f", v.zr[side], v.zs[side], fs));
      ObjectSetString(0, name, OBJPROP_TOOLTIP,
                      StringFormat("%s | ที่ %s: Z_reg %+.2f (ถึงระดับ %s) / Z_SMA %+.2f (ถึงระดับ %s) | F %+.2f",
                                   TimeToString(v.t, TIME_DATE|TIME_MINUTES), (side == 0 ? "High" : "Low"),
                                   v.zr[side], (lr > 0 ? DoubleToString(LvlZ(lr - 1), 1) : "-"), v.zs[side], (ls > 0 ? DoubleToString(LvlZ(ls - 1), 1) : "-"), fs));
   }
}

void EvaluateClosedBars(int from_shift, int bars) {
   int n   = InpZ_Period;
   int cnt = bars + n - 1;
   MqlRates r[];
   double   c[];
   int got = CopyRates(_Symbol, InpZ_Timeframe, from_shift, cnt, r);
   if(got < n + 1) return;
   ArrayResize(c, got);
   for(int i = 0; i < got; i++) c[i] = r[i].close;
   for(int j = MathMax(n - 1, got - bars); j < got; j++) {
      BarView v;
      v.t = r[j].time; v.hi = r[j].high; v.lo = r[j].low; v.open = r[j].open;
      v.ok[0] = ZForBarPrice(c, j, r[j].high, v.zr[0], v.zs[0]);
      v.ok[1] = ZForBarPrice(c, j, r[j].low,  v.zr[1], v.zs[1]);
      double sma = 0.0, sd = 0.0;
      v.fz = SmaSdAt(c, j, r[j].open, sma, sd) ? (r[j].open - sma) / sd : 0.0;
      SetBarZLabels(v);
   }
}

void UpdateBarZLabels() {
   if(!g_draw || !InpShowBarZ || !g_z_ready) return;
   datetime t0 = CurrentZBarTime();
   if(t0 == 0) return;
   if(g_barz_bar == 0) { EvaluateClosedBars(1, InpBarZBars); g_barz_bar = t0; }
   else if(t0 != g_barz_bar) { EvaluateClosedBars(1, 1); PruneBarZLabels(); g_barz_bar = t0; }
   BarView v;
   v.t = t0; v.hi = g_bar0_hi; v.lo = g_bar0_lo; v.open = g_bar0_open; v.fz = g_bar0_fz;
   double px[2];
   px[0] = g_bar0_hi; px[1] = g_bar0_lo;
   for(int s = 0; s < 2; s++) {
      double fit, sig, mn, ssd;
      bool   fl;
      v.zr[s] = 0.0; v.zs[s] = 0.0;
      v.ok[s] = (px[s] > 0.0) && ZAtPrice(g_zc, px[s], v.zr[s], v.zs[s], fit, sig, fl, mn, ssd);
   }
   SetBarZLabels(v);
}

//====================================================================
// 🪜 เส้นราคาระดับ Z ของแท่งปัจจุบัน (SL ของแต่ละไม้ = ราคาระดับ ± InpSL_Pts)
//====================================================================
void SetLevelLine(string name, datetime t0, datetime t1, double px, color clr, ENUM_LINE_STYLE st, int width, string tip) {
   if(ObjectFind(0, name) < 0) {
      ObjectCreate(0, name, OBJ_TREND, 0, t0, px, t1, px);
      ObjectSetInteger(0, name, OBJPROP_RAY_RIGHT, false);
      ObjectSetInteger(0, name, OBJPROP_BACK, true);
      ObjectSetInteger(0, name, OBJPROP_SELECTABLE, false);
      ObjectSetInteger(0, name, OBJPROP_HIDDEN, true);
   }
   ObjectMove(0, name, 0, t0, px);
   ObjectMove(0, name, 1, t1, px);
   ObjectSetInteger(0, name, OBJPROP_COLOR, clr);
   ObjectSetInteger(0, name, OBJPROP_STYLE, st);
   ObjectSetInteger(0, name, OBJPROP_WIDTH, width);
   ObjectSetString(0, name, OBJPROP_TOOLTIP, tip);
}

void DrawLevels() {
   if(!g_draw || !InpShowLevels || g_lad.bar == 0) { ObjectsDeleteAll(0, OBJ_PREFIX + "LV_"); return; }
   datetime t0 = g_lad.bar, t1 = g_lad.bar + (datetime)PeriodSeconds(InpZ_Timeframe);
   for(int k = 0; k < NKEY; k++) {
      string nm = OBJ_PREFIX + "LV_" + IntegerToString(k);
      if(!KeyEnabled(k) || !g_lad.ok[k]) { ObjectDelete(0, nm); continue; }
      int side = KeySide(k);
      SetLevelLine(nm, t0, t1, g_lad.px[k], (side == 0) ? InpClrLevelSell : InpClrLevelBuy, (KeySys(k) == 0) ? STYLE_SOLID : STYLE_DASH, 1,
                   StringFormat("%s %s Z %.1f @ %s | Lot %.2f%s", SysTag(KeySys(k)), (side == 0 ? "SELL LIMIT" : "BUY LIMIT"), LvlZ(KeyLvl(k)),
                                DoubleToString(g_lad.px[k], _Digits), LvlLot(KeyLvl(k)), (g_fill[k] == g_lad.bar ? " | ถูกเกี่ยวแล้วแท่งนี้" : "")));
   }
}

//====================================================================
// 🧪 TICK REPLAY + 👻 ระบบเงา — จำลองทุกระดับของทั้ง 2 ระบบเสมอ (en = ระดับที่เปิดใช้จริง)
//====================================================================
#define RX_OPEN   0   // ถูกเกี่ยวแล้ว ถืออยู่
#define RX_SL     1   // ชน SL
#define RX_TRAIL  2   // ชน SL ที่โล่ขยับแล้ว
#define RX_TP     3   // ถึง TP
#define RX_WEEK   4   // บังคับปิดก่อนตลาดปิดสัปดาห์
#define RX_BAREND 5   // จบแท่งขาดทุน → ตัดทิ้ง

struct RTrade {
   int      key;
   bool     en;            // ระดับนี้เปิดใช้จริง (false = ไม้เงา)
   datetime bar;
   double   p_order;
   long     msc_in;
   int      dir;
   double   lot;
   double   p_in, sl, sl0, tp;
   double   zr_in, zs_in, fz;   // Z ตอนถูกเกี่ยว + F ของแท่ง
   double   mfe, mae;
   long     mfe_msc;
   double   lock;
   long     lock_on_msc;
   double   pa_sum, pa_ms, pa_fav;
   long     pa_msc;
   datetime force_close;
   long     msc_out;
   double   p_out;
   int      reason;
   double   pnl;
   double   usd;
   bool     drawn_final;
};

RTrade     g_rt[];
int        g_ropen[];                // index ของไม้จำลองที่ยังถืออยู่
MqlRates   g_rr[];
int        g_rp_b         = -1;
datetime   g_rp_bar_t     = 0;
ZCache     g_rp_zc;
Ladder     g_rp_lad;
bool       g_rp_armed[NKEY];         // แท่งนี้เคยวางได้แล้ว (ราคายังไม่เลยระดับ ตอนอนุญาต)
bool       g_rp_filled[NKEY];        // แท่งนี้ถูกเกี่ยวแล้ว
bool       g_rp_spread_blk = false;
int        g_rp_csv_rows  = -1;
double     g_rp_bid = 0.0, g_rp_ask = 0.0, g_rp_zr = 0.0, g_rp_zs = 0.0;
long       g_rp_msc       = 0;
bool       g_rp_have      = false;
bool       g_rp_init      = false;
bool       g_rp_caught    = false;
long       g_rp_cursor    = 0;
int        g_rp_retry     = 0;
MqlTick    g_rp_buf[];
int        g_rp_buf_i     = 0;
int        g_rp_buf_n     = 0;
long       g_rp_buf_to    = 0;
long       g_rp_fail_cur  = -1;
uint       g_rp_fail_ms   = 0;
int        g_rp_skip_n    = 0;
string     g_rp_skip_txt  = "";
long       g_rp_ticks     = 0;
string     g_rp_status    = "ยังไม่เริ่ม";
double     g_contract     = 100.0;

void ReplayReset() {
   ArrayResize(g_rt, 0);
   ArrayResize(g_ropen, 0);
   ArrayResize(g_rr, 0);
   g_rp_b = -1; g_rp_bar_t = 0; g_rp_zc.ok = false; g_rp_lad.bar = 0;
   ArrayInitialize(g_rp_armed, false); ArrayInitialize(g_rp_filled, false);
   g_rp_spread_blk = false;
   g_rp_csv_rows = -1;
   g_rp_bid = 0.0; g_rp_ask = 0.0; g_rp_zr = 0.0; g_rp_zs = 0.0;
   g_rp_msc = 0; g_rp_have = false; g_rp_init = false; g_rp_caught = false;
   g_rp_cursor = 0; g_rp_retry = 0; g_rp_ticks = 0;
   g_rp_fail_cur = -1; g_rp_fail_ms = 0; g_rp_skip_n = 0; g_rp_skip_txt = "";
   ArrayResize(g_rp_buf, 0); g_rp_buf_i = 0; g_rp_buf_n = 0; g_rp_buf_to = 0;
   g_rp_status = "ยังไม่เริ่ม";
}

bool ReplayLoadRates() {
   int per_day = (int)(DAY_SEC / MathMax(60, PeriodSeconds(InpZ_Timeframe)));
   int count   = (InpReplayDays + 4) * per_day + InpZ_Period + 10;
   int got = CopyRates(_Symbol, InpZ_Timeframe, 0, count, g_rr);
   return (got > InpZ_Period + 3);
}


// เข้าแท่งใหม่: แคช Z + บันไดของแท่ง (ออเดอร์จำลองที่ยังไม่ถูกเกี่ยวหมดอายุพร้อมแท่งเดิม)
void ReplayEnterBar(int b) {
   g_rp_b = b;
   if(g_rr[b].time == g_rp_bar_t) return;
   g_rp_bar_t = g_rr[b].time;
   g_rp_zc.ok = false;
   int n = InpZ_Period;
   if(b >= n) {
      double c[];
      ArrayResize(c, n);
      for(int i = 0; i < n; i++) c[i] = g_rr[b - n + i].close;
      BuildZCache(c, g_rp_zc);
   }
   double fsma, fsd;
   double fz = FloatAtOpen(g_rp_zc, g_rr[b].open, fsma, fsd);
   BuildLadder(g_rp_lad, g_rp_zc, g_rr[b].time, fz);
   ArrayInitialize(g_rp_armed, false);
   ArrayInitialize(g_rp_filled, false);
}

bool ReplayBarFor(datetime t) {
   int n = ArraySize(g_rr);
   if(n == 0) return false;
   if(t >= g_rr[n - 1].time + (datetime)PeriodSeconds(InpZ_Timeframe)) {
      if(!ReplayLoadRates()) return false;
      n = ArraySize(g_rr);
      g_rp_b = -1;
   }
   if(g_rp_b < 0 || g_rp_b >= n || g_rr[g_rp_b].time > t) {
      int b = -1;
      for(int i = n - 1; i >= 0; i--) if(g_rr[i].time <= t) { b = i; break; }
      if(b < 0) return false;
      ReplayEnterBar(b);
      return true;
   }
   int b = g_rp_b;
   while(b + 1 < n && g_rr[b + 1].time <= t) b++;
   ReplayEnterBar(b);
   return true;
}


void ProfitAvgAdd(int i, long msc, double fav) {
   if(msc > g_rt[i].pa_msc) {
      double dt = (double)(msc - g_rt[i].pa_msc);
      g_rt[i].pa_sum += g_rt[i].pa_fav * dt;
      g_rt[i].pa_ms  += dt;
   }
   g_rt[i].pa_msc = msc;
   g_rt[i].pa_fav = fav;
}

double ProfitAvgPts(int i) {
   return PriceToPts(g_rt[i].pa_ms > 0.0 ? g_rt[i].pa_sum / g_rt[i].pa_ms : g_rt[i].pa_fav);
}


bool RDone(int r) { return (r == RX_SL || r == RX_TRAIL || r == RX_TP || r == RX_WEEK || r == RX_BAREND); }

// ปิดไม้จำลอง (index ใน g_rt)
void ReplayClose(int i, long msc_out, double price, int reason) {
   if(i < 0 || g_rt[i].reason != RX_OPEN) return;
   g_rt[i].msc_out = msc_out;
   g_rt[i].p_out   = price;
   g_rt[i].reason  = reason;
   double diff     = (g_rt[i].dir == -1) ? (g_rt[i].p_in - price) : (price - g_rt[i].p_in);
   g_rt[i].pnl     = PriceToPts(diff);
   g_rt[i].usd     = diff * g_rt[i].lot * g_contract;
   ProfitAvgAdd(i, msc_out, diff);
}

// Limit จำลองถูกเกี่ยว (ได้ราคาของ tick: Sell Limit = Bid ≥ ระดับ / Buy Limit = Ask ≤ ระดับ)
void ReplayFill(int key, long msc, double price) {
   int i = ArraySize(g_rt);
   ArrayResize(g_rt, i + 1, 256);
   int side = KeySide(key), dir = SideDir(side);
   double sl = SLFor(g_rp_lad, key);
   g_rt[i].key = key; g_rt[i].en = KeyEnabled(key); g_rt[i].bar = g_rp_lad.bar;
   g_rt[i].p_order = g_rp_lad.px[key]; g_rt[i].msc_in = msc; g_rt[i].dir = dir; g_rt[i].lot = LvlLot(KeyLvl(key));
   g_rt[i].p_in = price; g_rt[i].sl = sl; g_rt[i].sl0 = sl; g_rt[i].tp = TPOf(dir, g_rp_lad.px[key]);
   g_rt[i].zr_in = g_rp_zr; g_rt[i].zs_in = g_rp_zs; g_rt[i].fz = g_rp_lad.fz;
   g_rt[i].mfe = 0.0; g_rt[i].mae = 0.0; g_rt[i].mfe_msc = msc; g_rt[i].lock = 0.0; g_rt[i].lock_on_msc = 0;
   g_rt[i].pa_sum = 0.0; g_rt[i].pa_ms = 0.0; g_rt[i].pa_fav = 0.0; g_rt[i].pa_msc = msc;
   g_rt[i].force_close = ForceCloseTimeAt((datetime)(msc / 1000));
   g_rt[i].msc_out = 0; g_rt[i].p_out = 0.0; g_rt[i].reason = RX_OPEN; g_rt[i].pnl = 0.0; g_rt[i].usd = 0.0; g_rt[i].drawn_final = false;
   int n = ArraySize(g_ropen);
   ArrayResize(g_ropen, n + 1, 64);
   g_ropen[n] = i;
   g_rp_filled[key] = true;
   g_lbl_ver++;
}

// ลบไม้ที่ปิดแล้วออกจากรายการที่ถือ
void ReplayPruneOpen() {
   int n = ArraySize(g_ropen), w = 0;
   for(int k = 0; k < n; k++) if(g_rt[g_ropen[k]].reason == RX_OPEN) g_ropen[w++] = g_ropen[k];
   if(w != n) ArrayResize(g_ropen, w);
}

// เหตุการณ์ตามเวลาระหว่าง tick ก่อนหน้า → tick นี้ (ราคาของ tick ก่อนหน้า): บังคับปิดสุดสัปดาห์
void ReplayTimeEvents(long msc) {
   if(!g_rp_have) return;
   for(int k = 0; k < ArraySize(g_ropen); k++) {
      int i = g_ropen[k];
      long wk = (g_rt[i].force_close > 0) ? (long)g_rt[i].force_close * 1000 : LONG_MAX;
      if(wk <= msc) ReplayClose(i, wk, (g_rt[i].dir == -1) ? g_rp_ask : g_rp_bid, RX_WEEK);
   }
   ReplayPruneOpen();
}

// ไม้ที่ถือด้วยราคา tick: SL / TP → กำไรสูงสุด → โล่ไล่จี้ (ฟังก์ชันเดียวกับไม้จริง)
void ReplayManageTick(long msc, double bid, double ask) {
   for(int k = 0; k < ArraySize(g_ropen); k++) {
      int    i   = g_ropen[k];
      int    d   = g_rt[i].dir;
      double fav = (d == -1) ? (g_rt[i].p_in - ask) : (bid - g_rt[i].p_in);
      double px  = (d == -1) ? ask : bid;
      if(d == -1 ? (ask >= g_rt[i].sl) : (bid <= g_rt[i].sl)) { ProfitAvgAdd(i, msc, fav); ReplayClose(i, msc, px, (g_rt[i].lock != 0.0) ? RX_TRAIL : RX_SL); continue; }
      if(g_rt[i].tp > 0.0 && (d == -1 ? (ask <= g_rt[i].tp) : (bid >= g_rt[i].tp))) { ProfitAvgAdd(i, msc, fav); ReplayClose(i, msc, g_rt[i].tp, RX_TP); continue; }
      if(fav > g_rt[i].mfe) { g_rt[i].mfe = fav; g_rt[i].mfe_msc = msc; }
      if(fav < g_rt[i].mae) g_rt[i].mae = fav;
      ProfitAvgAdd(i, msc, fav);
      double lock = TrailLock(g_rt[i].mfe);
      if(lock == 0.0) continue;
      double target = g_rt[i].p_in + d * lock;
      if(!SLBetter(d, target, g_rt[i].sl)) continue;
      g_rt[i].sl = target; g_rt[i].lock = lock;
      if(g_rt[i].lock_on_msc == 0) g_rt[i].lock_on_msc = msc;
   }
   ReplayPruneOpen();
}

void ReplayTick(const MqlTick &tk) {
   double bid = tk.bid, ask = tk.ask;
   if(bid <= 0.0 || ask <= 0.0) return;
   long     msc = (long)tk.time_msc;
   datetime t   = (datetime)(msc / 1000);
   ReplayTimeEvents(msc);                 // A) ปิดสุดสัปดาห์ (ราคาของ tick ก่อนหน้า)
   datetime bar_prev = g_rp_bar_t;
   if(!ReplayBarFor(t)) return;           // B) แท่ง + บันไดของ tick นี้
   if(InpCutLossAtBarEnd && g_rp_have && bar_prev != 0 && g_rp_bar_t != bar_prev) {   // จบแท่ง: ไม้ขาดทุน ณ ราคาปิดแท่ง (tick ก่อนหน้า) → ตัด
      for(int k = 0; k < ArraySize(g_ropen); k++) {
         int    i  = g_ropen[k];
         double cp = (g_rt[i].dir == -1) ? g_rp_ask : g_rp_bid;
         if(g_rt[i].dir * (cp - g_rt[i].p_in) < 0.0) ReplayClose(i, (long)g_rp_bar_t * 1000, cp, RX_BAREND);
      }
      ReplayPruneOpen();
   }
   double zr = 0.0, zs = 0.0, fit, sig, mn, ssd;
   bool   fl;
   if(ZAtPrice(g_rp_zc, bid, zr, zs, fit, sig, fl, mn, ssd)) { g_rp_zr = zr; g_rp_zs = zs; }
   if(ArraySize(g_ropen) > 0) ReplayManageTick(msc, bid, ask);   // C) ไม้ที่ถือ
   // D) Limit จำลองทุกระดับ (ระบบเงา): วางได้เมื่ออนุญาต + ราคายังไม่เลยระดับ → ถูกเกี่ยวเมื่อราคาแตะ (1 ครั้งต่อแท่ง)
   bool allowed = (GetTimeStateAt(t) == TS_OPEN) && !SpreadBlocked(g_rp_spread_blk, bid, ask) && !LateInBar(g_rp_lad.bar, t);
   if(allowed && g_rp_lad.bar > 0) {
      double stops = (double)SymbolInfoInteger(_Symbol, SYMBOL_TRADE_STOPS_LEVEL) * _Point;
      for(int k = 0; k < NKEY; k++) {
         if(!g_rp_lad.ok[k] || g_rp_filled[k]) continue;
         int    dir = SideDir(KeySide(k));
         double px  = g_rp_lad.px[k];
         if(g_rp_armed[k] && (dir == -1 ? bid >= px : ask <= px)) { ReplayFill(k, msc, (dir == -1) ? bid : ask); continue; }
         if(!g_rp_armed[k] && (dir == -1 ? (px - bid >= stops + _Point) : (ask - px >= stops + _Point))) g_rp_armed[k] = true;
      }
   }
   g_rp_bid = bid; g_rp_ask = ask; g_rp_msc = msc;
   g_rp_have = true;
   g_rp_ticks++;
}

string ReplayReasonName(int r) {
   switch(r) {
      case RX_SL:    return "SL";
      case RX_TRAIL: return "โล่";
      case RX_TP:    return "TP";
      case RX_WEEK:  return "ปิดสัปดาห์";
      case RX_BAREND: return "จบแท่งขาดทุน";
   }
   return "ถืออยู่";
}

string ReplayReasonCode(int r) {
   switch(r) {
      case RX_SL:    return "SL";
      case RX_TRAIL: return "TRAIL";
      case RX_TP:    return "TP";
      case RX_WEEK:  return "WEEKCLOSE";
      case RX_BAREND: return "BAREND_CUT";
   }
   return "OPEN";
}

// วาดเฉพาะไม้ของระดับที่เปิดใช้จริง (ไม้เงาแสดงในสถิติ / CSV)
void DrawReplayTrade(int i) {
   if(!g_rt[i].en) { g_rt[i].drawn_final = true; return; }
   bool     is_sell = (g_rt[i].dir == -1);
   string   tag     = KeyTag(g_rt[i].key);
   int      r       = g_rt[i].reason;
   datetime t_in    = (datetime)(g_rt[i].msc_in / 1000);
   string   id      = IntegerToString(g_rt[i].msc_in) + "_" + IntegerToString(i);
   int      shift   = iBarShift(_Symbol, InpZ_Timeframe, t_in, false);
   bool     open    = (r == RX_OPEN);
   color    clr     = is_sell ? InpClrSimSell : InpClrSimBuy;
   string   na = OBJ_PREFIX + "RP_A_" + id, nl = OBJ_PREFIX + "RP_L_" + id, nt = OBJ_PREFIX + "RP_T_" + id;
   if(ObjectFind(0, na) < 0) {
      ObjectCreate(0, na, is_sell ? OBJ_ARROW_SELL : OBJ_ARROW_BUY, 0, t_in, g_rt[i].p_in);
      ObjectSetInteger(0, na, OBJPROP_COLOR, clr);
      ObjectSetInteger(0, na, OBJPROP_SELECTABLE, false);
      ObjectSetInteger(0, na, OBJPROP_HIDDEN, true);
   }
   if(!open) {
      datetime t_out = (datetime)(g_rt[i].msc_out / 1000);
      if(ObjectFind(0, nl) < 0) {
         ObjectCreate(0, nl, OBJ_TREND, 0, t_in, g_rt[i].p_in, t_out, g_rt[i].p_out);
         ObjectSetInteger(0, nl, OBJPROP_STYLE, STYLE_DASH);
         ObjectSetInteger(0, nl, OBJPROP_RAY_RIGHT, false);
         ObjectSetInteger(0, nl, OBJPROP_SELECTABLE, false);
         ObjectSetInteger(0, nl, OBJPROP_HIDDEN, true);
      }
      ObjectSetInteger(0, nl, OBJPROP_COLOR, (g_rt[i].pnl > 0.0) ? InpClrSimWin : InpClrSimLoss);
   }
   if(ObjectFind(0, nt) < 0) {
      ObjectCreate(0, nt, OBJ_TEXT, 0, t_in, g_rt[i].p_in);
      ObjectSetString(0,  nt, OBJPROP_FONT, "Arial");
      ObjectSetInteger(0, nt, OBJPROP_FONTSIZE, 7);
      ObjectSetInteger(0, nt, OBJPROP_ANCHOR, ANCHOR_RIGHT);
      ObjectSetInteger(0, nt, OBJPROP_SELECTABLE, false);
      ObjectSetInteger(0, nt, OBJPROP_HIDDEN, true);
   }
   ObjectSetInteger(0, nt, OBJPROP_COLOR, open ? clr : ((g_rt[i].pnl > 0.0) ? InpClrSimWin : InpClrSimLoss));
   string mfe_s = StringFormat(" | สูงสุด %+.0f @%s", PriceToPts(g_rt[i].mfe), ShortSec((g_rt[i].mfe_msc - g_rt[i].msc_in) / 1000));
   ObjectSetString(0, nt, OBJPROP_TEXT,
                   open ? StringFormat("%s %.2f | %s | ถืออยู่%s   ", tag, g_rt[i].lot, BarMinText(t_in), mfe_s)
                        : StringFormat("%s %.2f | %s | %s %+.0f ($%+.2f)%s   ", tag, g_rt[i].lot, BarMinText(t_in), ReplayReasonName(r), g_rt[i].pnl, g_rt[i].usd, mfe_s));
   string tip = StringFormat("จำลอง %s %s LIMIT %.2f lot @ %s → ได้ %s (%s, %s ของแท่ง) | SL %s | TP %s | Z ตอนเกี่ยว R %+.2f / S %+.2f | F %+.2f",
                             tag, (is_sell ? "SELL" : "BUY"), g_rt[i].lot, DoubleToString(g_rt[i].p_order, _Digits), DoubleToString(g_rt[i].p_in, _Digits),
                             TimeToString(t_in, TIME_DATE|TIME_SECONDS), BarMinText(t_in), DoubleToString(g_rt[i].sl0, _Digits),
                             DoubleToString(g_rt[i].tp, _Digits), g_rt[i].zr_in, g_rt[i].zs_in, g_rt[i].fz);
   if(!open)
      tip += StringFormat("\nออก %s @ %s (%s) | %+.0f จุด | $%+.2f | ถือ %s | กำไรต่ำสุด %+.0f / สูงสุด %+.0f / เฉลี่ย %+.0f%s",
                          ReplayReasonName(r), DoubleToString(g_rt[i].p_out, _Digits), TimeToString((datetime)(g_rt[i].msc_out / 1000), TIME_DATE|TIME_SECONDS),
                          g_rt[i].pnl, g_rt[i].usd, ShortSec((g_rt[i].msc_out - g_rt[i].msc_in) / 1000), PriceToPts(g_rt[i].mae), PriceToPts(g_rt[i].mfe),
                          ProfitAvgPts(i), (g_rt[i].lock != 0.0 ? StringFormat(" | โล่ล็อก %+.0f", PriceToPts(g_rt[i].lock)) : ""));
   ObjectSetString(0, na, OBJPROP_TOOLTIP, tip);
   ObjectSetString(0, nt, OBJPROP_TOOLTIP, tip);
   if(!open) ObjectSetString(0, nl, OBJPROP_TOOLTIP, tip);
   g_rt[i].drawn_final = (!open && shift > 0);
}

void ReplayDraw() {
   for(int i = 0; i < ArraySize(g_rt); i++) if(!g_rt[i].drawn_final) DrawReplayTrade(i);
}

// สรุป: ไม้จริง (ระดับที่เปิดใช้) + ตารางระบบเงาทุกระบบ / ระดับ
string ReplayStatsText() {
   if(!InpShowReplay) return "";
   int    n = 0, w = 0, c_sl = 0, c_tr = 0, c_tp = 0, c_wk = 0, c_be = 0;
   double usd = 0.0, peak = 0.0, dd = 0.0;
   int    kn[NKEY];
   int    kw[NKEY];
   double ku[NKEY];
   double kmfe[NKEY];
   ArrayInitialize(kn, 0); ArrayInitialize(kw, 0); ArrayInitialize(ku, 0.0); ArrayInitialize(kmfe, 0.0);
   for(int i = 0; i < ArraySize(g_rt); i++) {
      if(!RDone(g_rt[i].reason)) continue;
      int k = g_rt[i].key;
      kn[k]++; ku[k] += g_rt[i].usd; kmfe[k] += PriceToPts(g_rt[i].mfe);
      if(g_rt[i].usd > 0.0) kw[k]++;
      if(!g_rt[i].en) continue;
      n++; usd += g_rt[i].usd;
      if(g_rt[i].usd > 0.0) w++;
      if(usd > peak) peak = usd;
      if(usd - peak < dd) dd = usd - peak;
      switch(g_rt[i].reason) {
         case RX_SL:    c_sl++; break;
         case RX_TRAIL: c_tr++; break;
         case RX_TP:    c_tp++; break;
         case RX_WEEK:  c_wk++; break;
         case RX_BAREND: c_be++; break;
      }
   }
   string s = StringFormat("🧪 Replay %d วัน: %s\n   ระดับที่เปิดใช้: %d ไม้ | ชนะ %.0f%% | กำไรสุทธิ $%+.2f | DD $%.2f | SL %d โล่ %d TP %d จบแท่งขาดทุน %d ปิดสัปดาห์ %d | ถืออยู่ %d",
                           InpReplayDays, g_rp_status, n, (n > 0 ? 100.0 * w / n : 0.0), usd, dd, c_sl, c_tr, c_tp, c_be, c_wk, ArraySize(g_ropen));
   s += "\n   👻 ระบบเงา (ทุกระดับ, ไม้ / ชนะ% / $ / กำไรสูงสุดเฉลี่ย):";
   for(int sys = 0; sys < 2; sys++) {
      s += StringFormat("\n   %s%s", SysTag(sys), (SysOn(sys) ? "" : " (ปิด)"));
      for(int lvl = 0; lvl < 4; lvl++) {
         int    a = KeyOf(sys, 0, lvl), b = KeyOf(sys, 1, lvl);
         int    nn = kn[a] + kn[b], ww = kw[a] + kw[b];
         double uu = ku[a] + ku[b], mm = kmfe[a] + kmfe[b];
         s += StringFormat(" | %.1f%s %d / %.0f%% / $%+.2f / %+.0f", LvlZ(lvl), (LvlOn(lvl) ? "" : "×"), nn, (nn > 0 ? 100.0 * ww / nn : 0.0), uu, (nn > 0 ? mm / nn : 0.0));
      }
   }
   if(g_rp_skip_n > 0) s += StringFormat("\n   ⚠️ ข้ามช่วงที่ดึง tick ไม่ได้ %d ช่วง (ล่าสุด %s)", g_rp_skip_n, g_rp_skip_txt);
   if(InpReplayCSV && g_rp_csv_rows >= 0) s += StringFormat("\n   📄 CSV: MQL5\\Files\\%s (%d ไม้ รวมไม้เงา)", ReplayCSVName(), g_rp_csv_rows);
   return s;
}

string ReplayCSVName() { return "7LCEA_Replay_" + _Symbol + ".csv"; }

// เขียนไม้จำลองที่ปิดแล้วทุกระดับ (enabled = 0 คือไม้เงา) — เขียนใหม่ทั้งไฟล์เมื่อมีไม้ปิดเพิ่ม
void ReplayWriteCSV(int done) {
   string fn = ReplayCSVName();
   int h = FileOpen(fn, FILE_WRITE | FILE_TXT | FILE_ANSI);
   if(h == INVALID_HANDLE) { PrintFormat("⚠️ เขียนไฟล์ %s ไม่สำเร็จ (error %d)", fn, GetLastError()); return; }
   FileWriteString(h, "system,level_z,side,enabled,bar_time,order_price,time_in,price_in,lot,sl_init,sl_init_pts,tp_price,zreg_in,zsma_in,f_bar," +
                      "time_out,exit,hold_sec,pnl_pts,usd,profit_min_pts,profit_max_pts,profit_avg_pts,profit_max_sec,trail_on_sec,trail_lock_pts\r\n");
   for(int i = 0; i < ArraySize(g_rt); i++) {
      if(!RDone(g_rt[i].reason)) continue;
      int k = g_rt[i].key;
      string ln = StringFormat("%s,%.1f,%s,%d,%s,%s,%s,%s,%.2f,%s,%.0f,%s,%.3f,%.3f,%.3f,",
                               SysTag(KeySys(k)), LvlZ(KeyLvl(k)), (g_rt[i].dir == -1 ? "SELL" : "BUY"), (g_rt[i].en ? 1 : 0),
                               TimeToString(g_rt[i].bar, TIME_DATE|TIME_MINUTES), DoubleToString(g_rt[i].p_order, _Digits),
                               TimeToString((datetime)(g_rt[i].msc_in / 1000), TIME_DATE|TIME_SECONDS), DoubleToString(g_rt[i].p_in, _Digits), g_rt[i].lot,
                               DoubleToString(g_rt[i].sl0, _Digits), PriceToPts(MathAbs(g_rt[i].sl0 - g_rt[i].p_in)),
                               (g_rt[i].tp > 0.0 ? DoubleToString(g_rt[i].tp, _Digits) : ""), g_rt[i].zr_in, g_rt[i].zs_in, g_rt[i].fz);
      ln += StringFormat("%s,%s,%d,%.0f,%.2f,%.0f,%.0f,%.0f,%d,%s,%s\r\n",
                         TimeToString((datetime)(g_rt[i].msc_out / 1000), TIME_DATE|TIME_SECONDS), ReplayReasonCode(g_rt[i].reason),
                         (int)((g_rt[i].msc_out - g_rt[i].msc_in) / 1000), g_rt[i].pnl, g_rt[i].usd,
                         PriceToPts(g_rt[i].mae), PriceToPts(g_rt[i].mfe), ProfitAvgPts(i), (int)((g_rt[i].mfe_msc - g_rt[i].msc_in) / 1000),
                         (g_rt[i].lock_on_msc > 0 ? IntegerToString((g_rt[i].lock_on_msc - g_rt[i].msc_in) / 1000) : ""),
                         (g_rt[i].lock != 0.0 ? DoubleToString(PriceToPts(g_rt[i].lock), 0) : ""));
      FileWriteString(h, ln);
   }
   FileClose(h);
   if(g_rp_csv_rows < 0) PrintFormat("📄 บันทึกไม้จำลอง %d ไม้ (รวมไม้เงา) ลง MQL5\\Files\\%s (อัปเดตเมื่อมีไม้ปิดเพิ่ม)", done, fn);
   g_rp_csv_rows = done;
}

void ReplayStep() {
   if(!g_draw || !InpShowReplay) return;
   if(!g_rp_init) {
      if(!ReplayLoadRates()) { g_rp_status = "⏳ รอประวัติแท่ง"; return; }
      g_contract  = SymbolInfoDouble(_Symbol, SYMBOL_TRADE_CONTRACT_SIZE);
      if(g_contract <= 0.0) g_contract = 100.0;
      g_rp_cursor = ((long)TimeCurrent() - (long)InpReplayDays * DAY_SEC) * 1000;
      g_rp_init   = true;
   }
   long now_msc = (long)TimeCurrent() * 1000 + 999;
   if(g_last_tick_msc > now_msc) now_msc = g_last_tick_msc;

   ulong t0 = GetMicrosecondCount();
   if(g_rp_buf_i >= g_rp_buf_n) {   // บัฟเฟอร์หมด → โหลดช่วงถัดไป (ครั้งแรกทีละ 12 ชม.)
      long chunk = g_rp_caught ? (now_msc - g_rp_cursor) : (long)DAY_SEC * 500;
      long to    = MathMin(g_rp_cursor + chunk, now_msc);
      if(to >= g_rp_cursor) {
         int got = CopyTicksRange(_Symbol, g_rp_buf, COPY_TICKS_INFO, (ulong)g_rp_cursor, (ulong)to);
         if(got < 0) {   // ดึงไม่สำเร็จ → รอ (MT5 กำลังโหลดจากโบรก) ไม่เกิน RP_SKIP_SEC แล้วข้ามช่วงนี้ไป
            int err = GetLastError();
            if(g_rp_fail_cur != g_rp_cursor) { g_rp_fail_cur = g_rp_cursor; g_rp_fail_ms = GetTickCount(); }
            uint waited = (GetTickCount() - g_rp_fail_ms) / 1000;
            string rng = TimeToString((datetime)(g_rp_cursor / 1000), TIME_DATE|TIME_MINUTES) + " – " + TimeToString((datetime)(to / 1000), TIME_DATE|TIME_MINUTES);
            if(g_rp_caught || waited < (uint)RP_SKIP_SEC) {
               g_rp_status = StringFormat("⏳ กำลังโหลด tick ช่วง %s (error %d, รอมา %d วิ%s)", rng, err, (int)waited,
                                          (g_rp_caught ? "" : StringFormat(", ครบ %d วิ = ข้ามช่วงนี้", RP_SKIP_SEC)));
               return;
            }
            g_rp_skip_n++;
            g_rp_skip_txt = rng + StringFormat(" (error %d)", err);
            PrintFormat("⚠️ Tick Replay: ดึง tick ช่วง %s ไม่สำเร็จเกิน %d วิ (error %d) → ข้ามช่วงนี้", rng, RP_SKIP_SEC, err);
            g_rp_cursor   = to + 1;
            g_rp_fail_cur = -1;
            return;
         }
         g_rp_fail_cur = -1;
         if(got == 0 && !g_rp_caught && g_rp_retry < 3 &&
            GetTimeStateAt((datetime)((g_rp_cursor + to) / 2000)) != TS_CLOSED) {
            g_rp_retry++;   // ตลาดน่าจะเปิดแต่ยังไม่ได้ tick → รอโหลดอีกนิด
            return;
         }
         g_rp_retry  = 0;
         g_rp_buf_n  = got;
         g_rp_buf_i  = 0;
         g_rp_buf_to = to;
         if(got > 0)            g_rp_cursor = (long)g_rp_buf[got - 1].time_msc + 1;
         else if(!g_rp_caught)  g_rp_cursor = to + 1;
      }
   }
   while(g_rp_buf_i < g_rp_buf_n) {   // เล่น tick ในบัฟเฟอร์ตามงบเวลา (ที่เหลือเล่นรอบถัดไป)
      ReplayTick(g_rp_buf[g_rp_buf_i++]);
      if((g_rp_buf_i & 255) == 0 && GetMicrosecondCount() - t0 > (ulong)RP_BUDGET_US) break;
   }
   if(!g_rp_caught && g_rp_buf_i >= g_rp_buf_n && g_rp_buf_to >= now_msc - 2000) {
      g_rp_caught = true;
   }
   if(g_rp_caught) ReplayTimeEvents(now_msc);   // เวลาผ่านไปโดยไม่มี tick (ปิดสัปดาห์)

   g_rp_status = g_rp_caught
                 ? StringFormat("✅ ครบแล้ว + เดินต่อแบบสด (%I64d ticks)", g_rp_ticks)
                 : StringFormat("⏳ กำลังเล่นซ้ำ ถึง %s (%I64d ticks)", TimeToString((datetime)(g_rp_msc / 1000), TIME_DATE|TIME_MINUTES), g_rp_ticks);
   ReplayDraw();
   if(InpReplayCSV && g_rp_caught) {
      int done = 0;
      for(int i = 0; i < ArraySize(g_rt); i++) if(RDone(g_rt[i].reason)) done++;
      if(done != g_rp_csv_rows) ReplayWriteCSV(done);
   }

}


//====================================================================
// 🎨 DISPLAY
//====================================================================
color LiveZColor(double z) {
   if(z > InpL1_Z)  return InpClrLiveSell;
   if(z < -InpL1_Z) return InpClrLiveBuy;
   if(z >= InpL1_Z - NEAR_ZONE || z <= -InpL1_Z + NEAR_ZONE) return InpClrLiveNear;
   return InpClrLiveNormal;
}

// ป้ายค่า Z สด: ติดขอบขวาของกราฟ ที่ความสูงเดียวกับราคา Bid
void UpdateLiveZLabel(double bid) {
   if(!g_draw || !InpShowLiveZ) return;
   if(!g_z_valid) {
      if(ObjectFind(0, LABEL_LIVE_Z) >= 0) ObjectDelete(0, LABEL_LIVE_Z);
      g_live_z_text = "";
      return;
   }
   string text = StringFormat("R %+.2f | S %+.2f | F %+.1f ▶", g_z_reg, g_z_sma, g_bar0_fz);
   int x = 0, y = 0;
   if(!ChartTimePriceToXY(0, 0, iTime(_Symbol, PERIOD_CURRENT, 0), bid, x, y)) return;
   int h = (int)ChartGetInteger(0, CHART_HEIGHT_IN_PIXELS, 0);
   if(y < 8)     y = 8;
   if(y > h - 8) y = h - 8;
   if(text == g_live_z_text && y == g_live_z_y && ObjectFind(0, LABEL_LIVE_Z) >= 0) return;
   if(ObjectFind(0, LABEL_LIVE_Z) < 0) {
      ObjectCreate(0, LABEL_LIVE_Z, OBJ_LABEL, 0, 0, 0);
      ObjectSetInteger(0, LABEL_LIVE_Z, OBJPROP_CORNER, CORNER_RIGHT_UPPER);
      ObjectSetInteger(0, LABEL_LIVE_Z, OBJPROP_ANCHOR, ANCHOR_RIGHT);
      ObjectSetString(0,  LABEL_LIVE_Z, OBJPROP_FONT, "Arial Bold");
      ObjectSetInteger(0, LABEL_LIVE_Z, OBJPROP_FONTSIZE, InpLiveZFontSize);
      ObjectSetInteger(0, LABEL_LIVE_Z, OBJPROP_SELECTABLE, false);
      ObjectSetInteger(0, LABEL_LIVE_Z, OBJPROP_HIDDEN, true);
      ObjectSetInteger(0, LABEL_LIVE_Z, OBJPROP_BACK, false);
   }
   ObjectSetInteger(0, LABEL_LIVE_Z, OBJPROP_XDISTANCE, MathMax(0, InpLiveZOffsetPx));
   ObjectSetInteger(0, LABEL_LIVE_Z, OBJPROP_YDISTANCE, y);
   ObjectSetString(0,  LABEL_LIVE_Z, OBJPROP_TEXT, text);
   ObjectSetInteger(0, LABEL_LIVE_Z, OBJPROP_COLOR, LiveZColor(g_z));
   ObjectSetString(0,  LABEL_LIVE_Z, OBJPROP_TOOLTIP,
                   StringFormat("Z_reg %+.3f (กลาง %s) | Z_SMA %+.3f (SMA20 %s) | F %+.2f", g_z_reg, DoubleToString(g_center, _Digits),
                                g_z_sma, DoubleToString(g_sma_mean, _Digits), g_bar0_fz));
   g_live_z_text = text;
   g_live_z_y    = y;
}

// จัดป้ายไม่ให้ซ้อน: 1) ป้ายไม้จำลอง (เลื่อนขึ้น-ลงทีละแถว) 2) ป้าย Z บนแท่ง (เลื่อนออกจากแท่งได้ไม่เกิน LAYOUT_MAX_SHIFT แถว)
void LayoutLabels() {
   if(!g_draw) return;
   long   first = ChartGetInteger(0, CHART_FIRST_VISIBLE_BAR);
   long   wb    = ChartGetInteger(0, CHART_WIDTH_IN_BARS);
   long   hpx   = ChartGetInteger(0, CHART_HEIGHT_IN_PIXELS);
   long   wpx   = ChartGetInteger(0, CHART_WIDTH_IN_PIXELS);
   double pmax  = ChartGetDouble(0, CHART_PRICE_MAX);
   double pmin  = ChartGetDouble(0, CHART_PRICE_MIN);
   string sig   = StringFormat("%I64d|%I64d|%I64d|%I64d|%.5f|%.5f|%d|%d|%d|%.5f|%.5f", first, wb, hpx, wpx, pmax, pmin,
                               ArraySize(g_rt), ArraySize(g_zl_names), g_lbl_ver, g_bar0_hi, g_bar0_lo);
   if(sig == g_lay_sig) return;
   g_lay_sig = sig;
   if(hpx <= 0 || pmax <= pmin) return;
   datetime t_vis  = iTime(_Symbol, PERIOD_CURRENT, (int)first);
   if(t_vis == 0) return;
   datetime t_from = t_vis - (datetime)(PeriodSeconds(PERIOD_CURRENT) * 60);
   double ppx = (pmax - pmin) / (double)hpx;
   double x0s[], x1s[], y0s[], y1s[];
   int    placed = 0;
   // 1) ป้ายไม้จำลองในช่วงมองเห็น (ข้อความอยู่ซ้ายของจุด) เรียงตามเวลา
   for(int i = 0; i < ArraySize(g_rt); i++) {
      if(!g_rt[i].en) continue;
      datetime t = (datetime)(g_rt[i].msc_in / 1000);
      if(t < t_from) continue;
      string nm = OBJ_PREFIX + "RP_T_" + IntegerToString(g_rt[i].msc_in) + "_" + IntegerToString(i);
      if(ObjectFind(0, nm) < 0) continue;
      int x = 0, y = 0;
      if(!ChartTimePriceToXY(0, 0, t, g_rt[i].p_in, x, y)) continue;
      uint tw = 0, th = 0;
      TextSetFont(ObjectGetString(0, nm, OBJPROP_FONT), -10 * (int)ObjectGetInteger(0, nm, OBJPROP_FONTSIZE));
      TextGetSize(ObjectGetString(0, nm, OBJPROP_TEXT), tw, th);
      double w = (double)tw + 4.0, h = (double)th + 2.0;
      double xa = x - w, xb = x;
      int    off = 0;
      for(int tryi = 0; tryi <= 16; tryi++) {
         int    o  = (tryi == 0) ? 0 : ((tryi % 2 == 1) ? (tryi + 1) / 2 : -(tryi / 2));
         double ya = y + o * h - h / 2.0, yb = ya + h;
         bool   hit = false;
         for(int q = 0; q < placed && !hit; q++) hit = (xa < x1s[q] && xb > x0s[q] && ya < y1s[q] && yb > y0s[q]);
         if(!hit) { off = o; break; }
      }
      double yy = y + off * h;
      double np = g_rt[i].p_in - (yy - y) * ppx;
      if(MathAbs(ObjectGetDouble(0, nm, OBJPROP_PRICE) - np) > _Point) ObjectSetDouble(0, nm, OBJPROP_PRICE, np);
      ArrayResize(x0s, placed + 1); ArrayResize(x1s, placed + 1); ArrayResize(y0s, placed + 1); ArrayResize(y1s, placed + 1);
      x0s[placed] = xa; x1s[placed] = xb; y0s[placed] = yy - h / 2.0; y1s[placed] = yy + h / 2.0;
      placed++;
   }
   // 2) ป้าย Z บนแท่ง (TF ของ Z) ในช่วงที่มองเห็น — แท่งใหม่ก่อน
   if(ArraySize(g_zl_names) == 0) return;
   MqlRates zb[];
   datetime t_l = t_vis - (datetime)PeriodSeconds(InpZ_Timeframe);
   datetime t_r = TimeCurrent() + (datetime)PeriodSeconds(InpZ_Timeframe);
   int got = CopyRates(_Symbol, InpZ_Timeframe, t_l, t_r, zb);
   if(got <= 0) return;
   double off2 = PtsToPrice(InpBarZOffset_Pts);
   for(int q2 = got - 1; q2 >= 0; q2--) {
      string ts   = IntegerToString((long)zb[q2].time);
      bool   live = (q2 == got - 1 && zb[q2].time == CurrentZBarTime());
      double hi = (live && g_bar0_hi > 0.0) ? g_bar0_hi : zb[q2].high;
      double lo = (live && g_bar0_lo > 0.0) ? g_bar0_lo : zb[q2].low;
      for(int u = 0; u < 2; u++) {
         string nm = OBJ_PREFIX + (u == 0 ? "ZL_S_" : "ZL_B_") + ts;
         if(ObjectFind(0, nm) < 0) continue;
         double base = (u == 0) ? hi + off2 : lo - off2;
         int x = 0, y = 0;
         if(!ChartTimePriceToXY(0, 0, zb[q2].time, base, x, y)) { SetLabelVisible(nm, false); continue; }
         uint tw = 0, th = 0;
         TextSetFont(ObjectGetString(0, nm, OBJPROP_FONT), -10 * (int)ObjectGetInteger(0, nm, OBJPROP_FONTSIZE));
         TextGetSize(ObjectGetString(0, nm, OBJPROP_TEXT), tw, th);
         double w = (double)tw + 6.0, h = (double)th + 1.0;
         double xa = x - w / 2.0, xb = x + w / 2.0;
         bool   ok = false;
         for(int sh = 0; sh <= LAYOUT_MAX_SHIFT; sh++) {
            double ya = (u == 0) ? y - (sh + 1) * h : y + sh * h;
            double yb = ya + h;
            bool   hit = false;
            for(int q = 0; q < placed && !hit; q++) hit = (xa < x1s[q] && xb > x0s[q] && ya < y1s[q] && yb > y0s[q]);
            if(hit) continue;
            double ay = (u == 0) ? yb : ya;
            double np = base - (ay - y) * ppx;
            if(MathAbs(ObjectGetDouble(0, nm, OBJPROP_PRICE) - np) > _Point) ObjectSetDouble(0, nm, OBJPROP_PRICE, np);
            SetLabelVisible(nm, true);
            ArrayResize(x0s, placed + 1); ArrayResize(x1s, placed + 1); ArrayResize(y0s, placed + 1); ArrayResize(y1s, placed + 1);
            x0s[placed] = xa; x1s[placed] = xb; y0s[placed] = ya; y1s[placed] = yb;
            placed++;
            ok = true;
            break;
         }
         if(!ok) SetLabelVisible(nm, false);
      }
   }
}

// บรรทัดบันไดของระบบ sys บน Dashboard
string LadderLine(int sys) {
   if(!SysOn(sys)) return SysTag(sys) + " : ปิด";
   string s = SysTag(sys) + " :";
   for(int side = 0; side < 2; side++) {
      s += (side == 0) ? " ↑ SELL" : "  |  ↓ BUY";
      for(int lvl = 0; lvl < 4; lvl++) {
         int k = KeyOf(sys, side, lvl);
         if(!LvlOn(lvl)) continue;
         string st = !g_lad.ok[k] ? "—" : DoubleToString(g_lad.px[k], _Digits) + (g_fill[k] == g_lad.bar ? "✓" : "");
         s += StringFormat(" %.1f@%s", LvlZ(lvl), st);
      }
   }
   return s;
}

string PositionLines(double bid, double ask, datetime now) {
   string out = "";
   int    np  = 0;
   for(int i = OrdersTotal() - 1; i >= 0; i--) { ulong t = OrderGetTicket(i); if(t != 0 && IsOurOrder()) np++; }
   if(np > 0) out += StringFormat("\n  ⏳ Limit รอ %d ออเดอร์ (เส้นบนกราฟ)", np);
   for(int i = PositionsTotal() - 1; i >= 0; i--) {
      ulong ticket = PositionGetTicket(i);
      if(ticket == 0 || !IsOurPosition()) continue;
      bool     is_buy = (PositionGetInteger(POSITION_TYPE) == POSITION_TYPE_BUY);
      double   open   = PositionGetDouble(POSITION_PRICE_OPEN);
      datetime opened = (datetime)PositionGetInteger(POSITION_TIME);
      double   prof   = is_buy ? PriceToPts(bid - open) : PriceToPts(open - ask);
      string   st     = "";
      for(int k = ArraySize(g_pm) - 1; k >= 0; k--) {
         if(g_pm[k].tk != ticket) continue;
         st = StringFormat(" | สูงสุด %+.0f", PriceToPts(g_pm[k].mfe)) + ((g_pm[k].lock != 0.0) ? StringFormat(" | 🛡️ โล่ล็อก %+.0f", PriceToPts(g_pm[k].lock)) : "");
         break;
      }
      out += StringFormat("\n  #%I64u %s %s %.2f @ %s | กำไร %+.0f จุด | SL %s | TP %s | ถือ %s%s", ticket, PositionGetString(POSITION_COMMENT),
                          (is_buy ? "BUY" : "SELL"), PositionGetDouble(POSITION_VOLUME), DoubleToString(open, _Digits), prof,
                          DoubleToString(PositionGetDouble(POSITION_SL), _Digits), DoubleToString(PositionGetDouble(POSITION_TP), _Digits),
                          FormatDuration((long)(now - opened)), st);
   }
   return out;
}

void UpdateDashboard(int ts, datetime now) {
   if(!g_draw || !InpShowDashboard) return;
   double bid = SymbolInfoDouble(_Symbol, SYMBOL_BID), ask = SymbolInfoDouble(_Symbol, SYMBOL_ASK);
   int buys, sells;
   CountPositions(buys, sells);
   string lv = "";
   for(int lvl = 0; lvl < 4; lvl++) lv += StringFormat("%s%.1f=%.2f%s", (lvl == 0 ? "" : " / "), LvlZ(lvl), LvlLot(lvl), (LvlOn(lvl) ? "" : "×"));
   string msg = StringFormat("=== 📊 7-Lines Counter EA v16.01 — บันไดราคา Z (%s REG | %s SMA | ระดับ: Lot %s | ระดับ 1 ต้องลอย F>%.1f | SL %.0f | TP %.0f | ตัดขาดทุนตอนจบแท่ง %s | ไม่วาง %d นาทีสุดท้าย | โล่ %.0f→ห่าง %.0f ทุก %.0f สูงสุด +%.0f) ===\n",
                             (InpEnableREG ? "✅" : "⛔"), (InpEnableSMA ? "✅" : "⛔"), lv, InpFloatMin, InpSL_Pts, InpTP_Pts, (InpCutLossAtBarEnd ? "เปิด" : "ปิด"), InpNoLimitLast_Min,
                             InpTrailStart_Pts, InpTrailDist_Pts, InpTrailStep_Pts, InpTrailMaxLock_Pts);
   msg += g_z_valid ? StringFormat("Z (%s, %d) : Z_reg %+.2f (กลาง %s, σ %.0f จุด%s) | Z_SMA %+.2f (SMA20 %s, σ %.0f จุด) | F %+.2f\n",
                                   EnumToString(InpZ_Timeframe), InpZ_Period, g_z_reg, DoubleToString(g_center, _Digits), PriceToPts(g_sigma),
                                   (g_sigma_floor ? " พื้น" : ""), g_z_sma, DoubleToString(g_sma_mean, _Digits), PriceToPts(g_sma_sd), g_bar0_fz)
                    : "Z : รอข้อมูลแท่งเทียน...\n";
   msg += LadderLine(0) + "\n" + LadderLine(1) + "\n";
   msg += "   (— = ไปไม่ถึง / ไม่ผ่านแท่งลอย, ✓ = ถูกเกี่ยวแล้วแท่งนี้)" + (LateInBar(g_lad.bar, now) ? StringFormat(" ⏸️ %d นาทีสุดท้ายของแท่ง: ไม่มี Limit", InpNoLimitLast_Min) : "") + "\n";
   msg += StringFormat("ออเดอร์ : BUY %d / SELL %d | สเปรด %.0f / %.0f จุด%s\n", buys, sells, PriceToPts(ask - bid), InpMaxSpread_Pts,
                       (g_spread_blk ? " ⛔ สเปรดกว้าง: ลบ Limit ชั่วคราว" : ""));
   msg += "เวลาตลาด : " + TimeStateText(ts, now) + "\n";
   msg += "สถานะล่าสุด : " + g_last_status;
   if(InpShowReplay) msg += "\n" + ReplayStatsText();
   msg += PositionLines(bid, ask, now);
   if(msg != g_last_comment) { g_last_comment = msg; Comment(msg); }
}

//====================================================================
// 🚀 EVENT HANDLERS
//====================================================================
int OnInit() {
   if(InpZ_Period < 3) { Print("❌ Period ต้องอย่างน้อย 3"); return(INIT_PARAMETERS_INCORRECT); }
   if(InpBarZBars < 1 || InpBarZBars > 20000) { Print("❌ InpBarZBars ต้องอยู่ระหว่าง 1-20000"); return(INIT_PARAMETERS_INCORRECT); }
   if(InpReplayDays < 1 || InpReplayDays > 60) { Print("❌ InpReplayDays ต้องอยู่ระหว่าง 1-60"); return(INIT_PARAMETERS_INCORRECT); }
   if(InpL1_Z <= 0.0 || InpL2_Z < InpL1_Z || InpL3_Z < InpL2_Z || InpL4_Z < InpL3_Z || InpSL_Pts <= 0.0 || InpNoLimitLast_Min < 0 ||
      InpL1_Lot <= 0.0 || InpL2_Lot <= 0.0 || InpL3_Lot <= 0.0 || InpL4_Lot <= 0.0) {
      Print("❌ ระดับ Z ต้องเรียง ระดับ 1 ≤ 2 ≤ 3 ≤ 4, SL > 0, นาทีสุดท้าย ≥ 0 และ Lot ทุกระดับ > 0");
      return(INIT_PARAMETERS_INCORRECT);
   }
   if(InpTP_Pts < 0.0 || InpTrailStart_Pts < 0.0 || InpTrailDist_Pts < 0.0 || InpTrailStep_Pts < 0.0 || InpTrailMaxLock_Pts < 0.0 ||
      InpMaxSpread_Pts <= 0.0 || InpSigmaFloorMult < 0.0 || InpNoTradeAfterOpen_Min < 0 || InpNoTradeBeforeClose_Min < 0 || InpCloseBeforeClose_Min < 0) {
      Print("❌ TP / โล่ / สเปรด / พื้นตัวหาร / เวลาห้ามเข้าก่อน-หลังตลาด ไม่ถูกต้อง");
      return(INIT_PARAMETERS_INCORRECT);
   }
   if(AccountInfoInteger(ACCOUNT_MARGIN_MODE) != ACCOUNT_MARGIN_MODE_RETAIL_HEDGING) {
      Print("❌ EA นี้ต้องใช้บัญชีแบบ Hedging (ไม้หลายระดับ / สองทิศต้องแยกโพซิชัน)");
      return(INIT_FAILED);
   }
   g_pmult = (_Digits == 2 || _Digits == 4) ? 0.1 : 1.0;
   g_draw  = !(MQLInfoInteger(MQL_TESTER) && !MQLInfoInteger(MQL_VISUAL_MODE));
   trade.SetExpertMagicNumber((ulong)InpMagic);
   trade.SetDeviationInPoints((ulong)MathMax(0.0, PtsToPrice(InpSlippage_Pts) / _Point));
   trade.SetTypeFillingBySymbol(_Symbol);
   trade.LogLevel(LOG_LEVEL_ERRORS);
   g_session_ok = BuildWeekBlocks();
   if(!g_session_ok) Print("⚠️ อ่านเวลา Session ของ Symbol ไม่ได้ — ปิดการกรองเวลาตลาด");
   if(StringFind(_Symbol, "XAU") < 0) PrintFormat("⚠️ EA ออกแบบสำหรับ XAUUSD แต่กำลังรันบน %s", _Symbol);
   g_zc.ok = false; g_zbar_time = 0; g_z_ready = false; g_z_valid = false; g_blk_valid = false;
   g_lad.bar = 0;
   for(int k = 0; k < NKEY; k++) { g_fill[k] = 0; g_key_try[k] = 0; }
   g_spread_blk = false; g_del_retry = 0; g_cut_bar = 0; g_cut_retry = 0; g_last_tick_msc = 0; g_tick_local = 0; g_heavy_ms = 0;
   ArrayResize(g_pm, 0);
   ArrayResize(g_zl_names, 0); ArrayResize(g_zl_times, 0); g_barz_bar = 0; g_lbl_ver = 0; g_lay_sig = "";
   g_last_comment = ""; g_live_z_text = ""; g_live_z_y = -1; g_last_status = "เริ่มทำงาน";
   ReplayReset();
   ObjectsDeleteAll(0, OBJ_PREFIX);
   EventSetMillisecondTimer(200);   // งานเทรดทุก 200 ms, งานแสดงผลทุก 1 วินาที
   return(INIT_SUCCEEDED);
}

void OnDeinit(const int reason) {
   EventKillTimer();
   ObjectsDeleteAll(0, OBJ_PREFIX);
   Comment("");
}

void OnTick() {
   MqlTick tk;
   if(!SymbolInfoTick(_Symbol, tk) || tk.bid <= 0.0 || tk.ask <= 0.0) return;
   g_last_tick_msc = (long)tk.time_msc;
   g_tick_local    = GetTickCount();
   if(!UpdateZ(tk.bid)) return;
   // งานเทรดก่อน → แสดงผลทีหลัง (OnTimer)
   datetime now = ServerNow();
   int      ts  = GetTimeState(now);
   if(ts == TS_CLOSING) { CloseAllPositions(); return; }
   if(ts != TS_CLOSED) ManagePositions(g_last_tick_msc);
   LiveLadderSync(now, ts, g_last_tick_msc, tk.bid, tk.ask);
   UpdateLiveZLabel(tk.bid);
}

void OnTimer() {
   datetime now     = ServerNow();
   long     now_msc = NowMsc();
   int      ts      = GetTimeState(now);
   double   bid     = SymbolInfoDouble(_Symbol, SYMBOL_BID), ask = SymbolInfoDouble(_Symbol, SYMBOL_ASK);
   // 1. งานเทรดทุก 200 ms (แม้ไม่มี Tick): ปิดก่อนตลาดปิดสัปดาห์ / โล่ / ซิงก์ Limit
   if(bid > 0.0 && ask > 0.0) UpdateZ(bid);
   if(ts == TS_CLOSING) CloseAllPositions();
   else if(bid > 0.0 && ask > 0.0) {
      if(ts != TS_CLOSED) ManagePositions(now_msc);
      LiveLadderSync(now, ts, now_msc, bid, ask);
   }
   // 2. แสดงผลทุก 1 วินาที
   if(!g_draw || GetTickCount() - g_heavy_ms < 1000) return;
   g_heavy_ms = GetTickCount();
   UpdateBarZLabels();
   ReplayStep();
   DrawLevels();
   LayoutLabels();
   if(bid > 0.0) UpdateLiveZLabel(bid);
   UpdateDashboard(ts, now);
   ChartRedraw(0);
}

void OnChartEvent(const int id, const long &lparam, const double &dparam, const string &sparam) {
   if(id != CHARTEVENT_CHART_CHANGE || !g_draw) return;
   LayoutLabels();
   double bid = SymbolInfoDouble(_Symbol, SYMBOL_BID);
   if(bid > 0.0) { g_live_z_y = -1; UpdateLiveZLabel(bid); ChartRedraw(0); }
}

// ดีลเปิดของ EA → ระดับนั้นถูกเกี่ยวแล้วในแท่งนี้ (ไม่วางซ้ำ)
void OnTradeTransaction(const MqlTradeTransaction &trans, const MqlTradeRequest &request, const MqlTradeResult &result) {
   if(trans.type != TRADE_TRANSACTION_DEAL_ADD || trans.deal == 0 || !HistoryDealSelect(trans.deal)) return;
   if(HistoryDealGetInteger(trans.deal, DEAL_MAGIC) != InpMagic || HistoryDealGetString(trans.deal, DEAL_SYMBOL) != _Symbol) return;
   if(HistoryDealGetInteger(trans.deal, DEAL_ENTRY) != DEAL_ENTRY_IN) return;
   int k = KeyFromComment(HistoryDealGetString(trans.deal, DEAL_COMMENT));
   if(k < 0) return;
   g_fill[k] = BarStartOf((datetime)HistoryDealGetInteger(trans.deal, DEAL_TIME));
   g_last_status = StringFormat("✅ %s ถูกเกี่ยว @ %s", KeyTag(k), DoubleToString(HistoryDealGetDouble(trans.deal, DEAL_PRICE), _Digits));
   Print(g_last_status);
}
//+------------------------------------------------------------------+

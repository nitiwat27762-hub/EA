//+------------------------------------------------------------------+
//|                                       Seven_Lines_Counter_EA.mq5 |
//|      Z Peak-Hunt Trailing Stop EA for XAUUSD (v17.40)            |
//+------------------------------------------------------------------+
//
// 🎯 นิยามระบบ (v17.40 — Stop ไล่หลังยอด 300 + ประตูความเร่ง Z + ราคาเลยแท่งก่อน 1000 + เป้าทุนคืน) ประวัติทุกเวอร์ชันอยู่ใน README.md
// 📏 หน่วย "จุด" ทุก input = จุดของราคาทศนิยม 3 ตำแหน่ง (0.001) → 1,000 จุด = 1.000 $ (โบรก 2 ตำแหน่ง แปลงให้อัตโนมัติ)
//  ล่ายอดเขา / ก้นเหวเมื่อ Z สุดขั้ว: วาง Stop สวนกลับไล่หลังยอด → เข้าเมื่อราคาหันกลับจริง
//  ยอดยังไปต่อ = โดน SL แล้ววาง Stop ใหม่ไล่หลังยอดใหม่ (รัวจนกว่าจะเจอยอดจริง, ไม่จำกัดจำนวนไม้)
//
// 📐 Z-Score (TF ของ Z, 20 แท่ง, รวมแท่งปัจจุบันที่ราคา Bid)
//  • Z_reg = (ราคา − เส้นถดถอยเชิงเส้น) / max(StdDev รอบเส้นถดถอย, 0.5 × StdDev ของส่วนต่างราคาต่อแท่ง)
//  • Z_SMA = (ราคา − SMA20) / StdDev20
//  • F (Z_float) = (ราคาเปิดแท่ง − SMA ตอนเปิดแท่ง) ÷ SD20 — แสดงผลอย่างเดียว
//
// 🎯 ชุดล่า (แยกฝั่ง: บน = SELL ที่ยอดเขา / ล่าง = BUY ที่ก้นเหว, ใช้ Z_reg หรือ Z_SMA ตัวใดตัวหนึ่ง)
//  • เริ่มล่า: Z ทิศของฝั่ง ≥ 2.5 → จดยอด (Sell: Bid สูงสุด + Ask สูงสุด / Buy: Ask ต่ำสุด + Bid ต่ำสุด)
//  • Sell Stop = Bid สูงสุด − 300 | SL = Ask สูงสุด + 100 | TP = ราคา Stop − (10,000 + L) (Buy กลับด้าน, L = เป้าทุนคืนด้านล่าง)
//    Stop + SL เลื่อนตามยอดใหม่เมื่อเลื่อน ≥ 50 จุด (SL ชิดยอดเกินกันชน = ขยับทันที) และไม่ถี่กว่า 1 ครั้ง / วินาที
//  • ถูกเกี่ยว → ยอดนั้น = ยอดอ้างอิง → ไม้ถัดไปต้องรอราคาทำยอดใหม่ที่เลยยอดอ้างอิงก่อน แล้ววาง Stop ใหม่
//  • ประตูความเร่ง (v17.10, ปิดได้): วาง Stop ใบใหม่ได้เมื่อความเร่งของ Z ตัดผ่าน 0 จาก "เร่งเข้ายอด" → "ชะลอ" เท่านั้น
//    - กันสั่น (v17.20): ต้องเร่งเกิน +0.002 Z/วิ² ก่อน แล้วชะลอถึง −0.002 จึงนับว่าตัดผ่าน
//    - พุ่งจริง (v17.20): ความเร็วสูงสุดช่วงเร่งต้องถึง 0.05 Z/วิ ไม่ถึง = จุดตัดนั้นไม่ให้สิทธิ์
//    - ใช้ Z ตัวที่สุดขั้วกว่าในทิศของฝั่ง | ให้สิทธิ์เฉพาะจุดตัดที่เกิดตอนพร้อมวาง (ในชุดล่า + ยอดเลยยอดอ้างอิงแล้ว) → ไม้ถัดไปต้องได้สิทธิ์ใหม่
//    - วางแล้ว Stop ไล่ตามยอดต่อจนถูกเกี่ยว / จบชุด | ได้สิทธิ์แต่ยังวางไม่ได้ → สิทธิ์คงอยู่ แต่ราคาทำยอดใหม่ระหว่างรอ = สิทธิ์หาย
//  • ราคาเลยแท่งก่อน (v17.40, 0 = ปิด): วาง Stop ใบใหม่ได้เมื่อ Bid > High แท่งก่อนหน้า (TF ของ Z) + 1,000 (Buy: Bid < Low − 1,000)
//    - ตรวจครั้งเดียวต่อสิทธิ์วาง: ผ่านแล้ว Stop ไล่ยอดต่อได้แม้ราคาถอยต่ำกว่าเกณฑ์ / วางคืนหลังลบชั่วคราวไม่ต้องตรวจใหม่
//    - ผ่านแล้วหายพร้อมสิทธิ์จากความเร่ง (ถูกเกี่ยว / ยอดใหม่ระหว่างยังไม่มี Stop / จบชุด) | ได้สิทธิ์ความเร่งแต่ราคายังไม่ถึง = เก็บสิทธิ์ไว้รอราคา
//  • จบชุดล่า: Z ทั้งสองกลับมา ≤ 1.0 → ลบ Stop ที่รอ + ล้างยอดอ้างอิง (ไม้ที่ถืออยู่ถือต่อ)
//  • Lot 0.01 ทุกไม้ | สเปรดเกิน 400 → ลบ Stop ชั่วคราว (ยอดยังจดต่อ, วางคืนเมื่อสเปรด ≤ 80%)
//  • ช่วงห้ามเข้าหลังตลาดเปิด / ก่อนตลาดปิดสัปดาห์ → ไม่มี Stop
//
// 🏎️ ความเร็ว / ความเร่งของ Z (สูตรจาก v15: ฟิตกำลังสองย้อนหลัง)
//  • เก็บ "ราคา Bid" เป็นตัวอย่างรายวินาที (ค่าล่าสุดของวินาที, วินาทีที่ไม่มี tick = ค่าเดิม, ขาดเกิน 60 วิ = เริ่มเก็บใหม่)
//  • ตอนคำนวณ แปลงทุกตัวอย่างเป็น Z_reg / Z_SMA ด้วยสูตรของแท่งปัจจุบัน (v17.20) → ไม่ต้องล้างตอนขึ้นแท่งใหม่ ข้อมูลต่อเนื่อง
//  • ฟิต Z(t) ≈ c0 + c1·t + c2·t² บน 8 วินาทีล่าสุด (t = 0 คือวินาทีปัจจุบัน, ต้องมีอย่างน้อย 3 วินาที) → ความเร็ว v = c1, ความเร่ง a = 2·c2
//
// 🛡️ โล่ไล่จี้ (ทุกไม้): กำไรสูงสุด 1,500 → SL ห่าง 1,000 (ล็อก +500) → ขยับทุกกำไรสูงสุดเพิ่ม 500 → ล็อกได้สูงสุด +3,000
//  • เป้าทุนคืน (v17.30, ปิดได้): L = ขาดทุนสุทธิของไม้ที่ปิดแล้วในชุดล่านี้ (ไม้กำไรหักออก, ไม่ติดลบ) ล็อกค่าไว้ตอนไม้ถูกเกี่ยว
//    → ไม้นั้น: โล่เริ่ม 1,500 + L | ล็อกแรก L + 500 | ล็อกสูงสุด 3,000 + L | TP 10,000 + L → ไม้ที่ถึงโล่ปิดแล้วชุดล่ายังได้สุทธิ ≥ +500
//    → L เริ่ม 0 ทุกชุดล่าใหม่ | ตั้ง "หยุดชุดเมื่อขาดทุนสะสม ≥ X" ได้ (0 = ไม่จำกัด) | Lot คงที่ ไม่ทบ
//  • ปิดทุกไม้ + ลบออเดอร์ 30 นาทีก่อนตลาดปิดสัปดาห์
//
// 🧪 Tick Replay: จำลองระบบเดียวกันจาก tick จริงย้อนหลัง → สถิติชุดล่า / ไม้ต่อชุด / เสียติดกันสูงสุด + CSV
//
// ⏱️ ความถี่: ทุก tick = Z สด / ยอด / โล่ / ซิงก์ Stop | ทุก 200 ms (Timer) = เหมือนกัน + ปิดสัปดาห์ | ทุก 1 วินาที = แสดงผล + Tick Replay
//
#property copyright   "Commander's Quant System"
#property version     "17.40"
#property description "Stop ไล่หลังยอด: Z_reg / Z_SMA ≥ 2.5 → Stop สวนกลับห่างยอด 300 จุด เมื่อราคาเลยแท่งก่อน 1000 จุด (SL ยอด + 100) รัวจนเจอยอดจริง + โล่ / TP เป้าทุนคืน สำหรับ XAUUSD (บัญชี Hedging)"

#include <Trade\Trade.mqh>

//====================================================================
// 🎛️ INPUT PARAMETERS
//====================================================================
input group "=== 1. Z-Score ==="
input ENUM_TIMEFRAMES InpZ_Timeframe       = PERIOD_M15; // Timeframe ที่ใช้คำนวณ Z
input int             InpZ_Period          = 20;         // จำนวนแท่งของ SMA / StdDev
input double          InpSigmaFloorMult    = 0.50;       // ตัวหาร Z_reg ต้องไม่น้อยกว่า ค่านี้ × StdDev ของการเปลี่ยนแปลงราคาต่อแท่ง

input group "=== 2. Stop ไล่หลังยอด (ล่ายอดเขา / ก้นเหว) ==="
input double          InpHuntStartZ        = 2.50;       // เริ่มล่าเมื่อ Z_reg หรือ Z_SMA (ทิศของฝั่ง) ถึงค่านี้
input double          InpHuntEndZ          = 1.00;       // จบชุดล่าเมื่อ Z ทั้งสองกลับมา ≤ ค่านี้ (ลบ Stop + ล้างยอดอ้างอิง)
input double          InpStopDist_Pts      = 300.0;      // Stop ห่างจากยอดกี่จุด (ราคาหันกลับเท่านี้ = เข้า)
input double          InpSLBuffer_Pts      = 100.0;      // SL = ยอด (Sell: Ask สูงสุด / Buy: Bid ต่ำสุด) + ค่านี้
input double          InpLot               = 0.01;       // Lot ทุกไม้
input double          InpTP_Pts            = 10000.0;    // TP ห่างจากราคา Stop (จุด, 0 = ไม่มี) — เป้าทุนคืนบวก L เพิ่ม
input double          InpStopModStep_Pts   = 50.0;       // ขยับ Stop บนโบรกเมื่อราคาที่ควรเป็นเลื่อน ≥ กี่จุด
input int             InpStopModSec        = 1;          // ขยับ Stop แต่ละใบไม่ถี่กว่าทุกกี่วินาที
input bool            InpAccGate           = true;       // วาง Stop ใบใหม่ได้เมื่อความเร่งของ Z ตัดผ่าน 0 (เร่งเข้ายอด → ชะลอ) เท่านั้น
input int             InpVelWin_Sec        = 8;          // ความเร็ว / ความเร่ง Z: ฟิตกำลังสองย้อนหลังกี่วินาที (3-60)
input int             InpVelMinSec         = 3;          // ต้องมีตัวอย่างราคาอย่างน้อยกี่วินาทีก่อนคำนวณ
input double          InpAccEps            = 0.002;      // กันสั่น: ต้องเร่งเกิน +ค่านี้ ก่อนชะลอถึง −ค่านี้ จึงนับว่าความเร่งตัดผ่าน 0 (Z/วิ², 0 = ตัดผ่าน 0 ตรง ๆ)
input double          InpAccVelMin         = 0.05;       // พุ่งจริง: ความเร็วสูงสุดช่วงเร่งต้องถึงกี่ Z/วิ (0 = ไม่กรอง)
input double          InpPrevBarGap_Pts    = 1000.0;     // วาง Stop ได้เมื่อ Bid เลย High (Sell) / Low (Buy) ของแท่งก่อนหน้า (TF ของ Z) เกินกี่จุด (1000 = 1 $, 0 = ปิด)
input double          InpSlippage_Pts      = 300.0;      // Slippage สูงสุดตอนส่งคำสั่ง (จุด)
input long            InpMagic             = 880100;     // Magic Number
input string          InpOrderComment      = "7L-CNT";   // คอมเมนต์ออเดอร์ (ต่อท้ายด้วย S / B + เลขชุดล่า-ไม้ที่)

input group "=== 3. โล่ไล่จี้ (ทุกไม้, วัดจากกำไรสูงสุด, SL ขยับทางเดียว) ==="
input double          InpTrailStart_Pts    = 1500.0;     // กำไรสูงสุดถึงกี่จุด → เริ่มไล่จี้
input double          InpTrailDist_Pts     = 1000.0;     // โล่ห่างจากกำไรสูงสุด (ขั้น) กี่จุด
input double          InpTrailStep_Pts     = 500.0;      // ขยับโล่ทุกกำไรสูงสุดเพิ่มกี่จุด
input double          InpTrailMaxLock_Pts  = 3000.0;     // ล็อกกำไรได้สูงสุดกี่จุด (0 = ไม่จำกัด)
input bool            InpRecovery          = true;       // เป้าทุนคืน: เลื่อนโล่ (เริ่ม / ล็อก / สูงสุด) + TP ของไม้ถัดไปออกไปเท่าขาดทุนสะสม L ของชุดล่า
input double          InpHuntMaxLoss_Pts   = 0.0;        // หยุดชุดล่า (ไม่วาง Stop ต่อจนจบชุด) เมื่อขาดทุนสะสมของชุด ≥ กี่จุด (0 = ไม่จำกัด)

input group "=== 4. ตัวกรองทั่วไป ==="
input double          InpMaxSpread_Pts     = 400.0;      // สเปรดเกินนี้ → ลบ Stop ชั่วคราว (จุด)
input int             InpNoTradeAfterOpen_Min = 60;      // ไม่มี Stop หลังตลาดเปิดสัปดาห์ (นาที)
input int             InpNoTradeBeforeClose_Min = 60;    // ไม่มี Stop ก่อนตลาดปิดสัปดาห์ (นาที)
input int             InpCloseBeforeClose_Min = 30;      // ปิดทุกไม้ + ลบออเดอร์ก่อนตลาดปิดสัปดาห์ (นาที)

input group "=== 5. การแสดงผล ==="
input bool            InpShowDashboard     = true;       // แสดง Dashboard
input bool            InpShowLiveZ         = true;       // แสดงป้ายค่า Z สด ณ ราคาปัจจุบัน
input int             InpLiveZFontSize     = 11;         // ขนาดตัวอักษรป้าย Z สด
input int             InpLiveZOffsetPx     = 10;         // ระยะห่างป้าย Z สดจากขอบขวาของกราฟ (พิกเซล)
input bool            InpShowLevels        = true;       // แสดงเส้นยอด / Stop / SL ของชุดล่า
input bool            InpShowBarZ          = true;       // แสดงป้ายค่า Z (R / S / F) บนแท่งที่ Z ถึงเกณฑ์เริ่มล่า
input int             InpBarZBars          = 2000;       // จำนวนแท่งย้อนหลัง (TF ของ Z) ที่แสดงป้าย (สูงสุด 20,000)
input int             InpBarZFontSize      = 8;          // ขนาดตัวอักษรป้าย Z บนแท่ง
input double          InpBarZOffset_Pts    = 300.0;      // ระยะห่างป้ายจากไส้เทียน (จุด)
input bool            InpShowReplay        = true;       // Tick Replay: จำลองไม้ย้อนหลังจาก tick จริง
input int             InpReplayDays        = 10;         // Tick Replay: ย้อนหลังกี่วัน (1-60)
input bool            InpReplayCSV         = true;       // Tick Replay: บันทึกไม้ลง CSV (MQL5/Files)

input group "=== 6. สี ==="
input color           InpClrLiveSell       = clrOrangeRed;      // ป้าย Z สด: ถึงเกณฑ์ล่าฝั่งบน
input color           InpClrLiveBuy        = clrDeepSkyBlue;    // ป้าย Z สด: ถึงเกณฑ์ล่าฝั่งล่าง
input color           InpClrLiveNear       = clrGold;           // ป้าย Z สด: ใกล้เกณฑ์ล่า
input color           InpClrLiveNormal     = clrSilver;         // ป้าย Z สด: ปกติ
input color           InpClrBarZSell       = clrOrangeRed;      // ป้าย Z บนแท่ง: ฝั่งบน
input color           InpClrBarZBuy        = clrDeepSkyBlue;    // ป้าย Z บนแท่ง: ฝั่งล่าง
input color           InpClrLevelSell      = clrTomato;         // เส้นยอดเขา / Sell Stop
input color           InpClrLevelBuy       = clrDodgerBlue;     // เส้นก้นเหว / Buy Stop
input color           InpClrHuntSL         = clrGold;           // เส้น SL ของ Stop ที่รอ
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

const string OBJ_PREFIX     = "7LCEA_";
const string LABEL_LIVE_Z   = "7LCEA_LIVE_Z";
const long   WEEK_SEC       = 604800;
const long   DAY_SEC        = 86400;
const long   MERGE_GAP_SEC  = 12 * 3600;   // ช่องว่าง session สั้นกว่านี้ (เช่นพักรายวัน) ถือว่าตลาดยังเปิด
const double NEAR_ZONE      = 0.5;         // ระยะ "ใกล้เกณฑ์ล่า" สำหรับสีป้าย Z สด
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

// สถานะชุดล่าของฝั่งหนึ่ง (0 = ฝั่งบน SELL / 1 = ฝั่งล่าง BUY) — ใช้ร่วมกันทั้ง EA จริงและ Tick Replay
struct Hunt {
   bool     active;       // อยู่ในชุดล่า
   bool     armed;        // ยอดเลยยอดอ้างอิงแล้ว → ต้องมี Stop ไล่หลัง
   int      id;           // เลขชุดล่า
   int      fills;        // ไม้ที่ถูกเกี่ยวในชุดนี้
   datetime start;
   double   e;            // ยอดฝั่งราคาเข้า (Sell: Bid สูงสุด / Buy: Ask ต่ำสุด)
   double   ex;           // ยอดฝั่งราคาออก (Sell: Ask สูงสุด / Buy: Bid ต่ำสุด) ตั้งแต่ไม้ล่าสุด
   double   ref;          // ยอดอ้างอิง = ยอดตอนไม้ล่าสุดถูกเกี่ยว (0 = ยังไม่มี)
   ulong    tk;           // Stop ที่วางอยู่ (EA จริง, 0 = ไม่มี)
   ulong    gone;         // Stop ที่หายไปโดยยังยืนยันไม่ได้ว่าถูกเกี่ยว (EA จริง)
   bool     on;           // มี Stop ที่วางอยู่ (Tick Replay)
   double   op, osl;      // ราคา / SL ของ Stop ที่วางอยู่
   long     next_mod;     // ขยับได้อีกหลังเวลานี้ (msc)
   long     next_try;     // วาง / ขยับไม่สำเร็จ → ลองใหม่หลังเวลานี้ (msc, EA จริง)
   bool     gate;         // ได้สิทธิ์วาง Stop ใบใหม่แล้ว (ความเร่งของ Z ตัดผ่าน 0 หลังเริ่มชุด / ยอดใหม่)
   int      g_sys;        // Z ที่ให้สิทธิ์ (0 = REG / 1 = SMA, −1 = ไม่มี)
   double   g_v, g_a;     // ความเร็ว / ความเร่งตอนได้สิทธิ์
   double   g_vmax;       // ความเร็วสูงสุดช่วงเร่งของจุดตัดที่ให้สิทธิ์
   bool     acc_up;       // เห็นช่วงเร่งเข้ายอด (ความเร่งทิศของฝั่ง > +InpAccEps) แล้ว รอชะลอถึง −InpAccEps
   double   vmax;         // ความเร็วสูงสุด (ทิศของฝั่ง) ตั้งแต่เห็นช่วงเร่ง
   double   otp;          // TP ของ Stop ที่วางอยู่
   double   net;          // กำไร / ขาดทุนสุทธิของไม้ที่ปิดแล้วในชุดล่านี้ (ราคา, ไม่รวมไม้ที่ยังถือ)
   bool     halt;         // ขาดทุนสะสมถึง InpHuntMaxLoss_Pts → หยุดวาง Stop จนจบชุด
   bool     pc;           // ผ่านเงื่อนไขราคาเลยแท่งก่อนแล้ว (ต่อสิทธิ์วางหนึ่งครั้ง)
   double   pc_hl;        // High (Sell) / Low (Buy) ของแท่งก่อนหน้าตอนผ่าน
   double   pc_gap;       // Bid ตอนผ่านเลยแท่งก่อนกี่จุด
};

// ตัวอย่างราคา Bid รายวินาที (วงแหวนตามเลขวินาที) — แปลงเป็น Z ตอนคำนวณความเร็ว / ความเร่ง
#define VEL_CAP 64
#define VEL_GAP_RESET 60   // ไม่มี tick นานเกินกี่วินาที (ตลาดปิด / ข้ามช่วง) → เริ่มเก็บใหม่
struct VelState {
   long   sec_last;   // วินาทีล่าสุดที่มีตัวอย่าง (0 = ยังไม่มี)
   int    n;          // จำนวนวินาทีต่อเนื่องที่มีตัวอย่าง (สูงสุด VEL_CAP)
   double z[VEL_CAP]; // ราคา Bid ของวินาที
};

// ความเร็ว / ความเร่งของ Z_reg / Z_SMA ณ tick ล่าสุด
struct ZAcc {
   VelState vs;       // ตัวอย่างราคา (ใช้ร่วมกันทั้งสองระบบ)
   bool     ok[2];
   double   v[2], a[2];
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
double    g_prev_hi      = 0.0;   // High / Low ของแท่งก่อนหน้า (TF ของ Z) — เงื่อนไขราคาเลยแท่งก่อน
double    g_prev_lo      = 0.0;
double    g_bar0_lo      = 0.0;
double    g_bar0_open    = 0.0;
double    g_bar0_fz      = 0.0;
double    g_bar0_fsma    = 0.0;
double    g_bar0_fsd     = 0.0;

// --- ชุดล่า + Stop (EA จริง) ---
Hunt      g_h[2];
int       g_hunt_seq     = 0;
ZAcc      g_acc;                  // ความเร็ว / ความเร่ง Z (EA จริง)
bool      g_spread_blk   = false; // สเปรดกว้าง → ลบ Stop ชั่วคราว
datetime  g_del_retry    = 0;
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
   long   pid;            // POSITION_IDENTIFIER (หาดีลปิดในประวัติ)
   int    side;           // 0 = SELL / 1 = BUY
   int    hunt;           // เลขชุดล่าที่ไม้นี้สังกัด (0 = ไม่รู้ เช่นไม้ที่ค้างจากก่อนรีสตาร์ท)
   double open;           // ราคาเข้า
   double extra;          // L ตอนถูกเกี่ยว (ราคา) → โล่ / TP เลื่อนออกไปเท่านี้
   long   gone_msc;       // เห็นว่าไม้ปิดแล้วตอนไหน (0 = ยังถือ) — รอดีลปิดในประวัติไม่เกิน 30 วิ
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


// เพดานสเปรดแบบมีช่วงกันสั่น: เกิน InpMaxSpread_Pts = บล็อก / กลับมา ≤ 80% = ปลดบล็อก
bool SpreadBlocked(bool &blk, double bid, double ask) {
   double sp = PriceToPts(ask - bid);
   if(!blk && sp > InpMaxSpread_Pts) blk = true;
   else if(blk && sp <= InpMaxSpread_Pts * 0.8) blk = false;
   return blk;
}

// ระยะล็อกของโล่ตามกำไรสูงสุด — extra = เป้าทุนคืน L ของไม้ (ราคา): จุดเริ่ม + ล็อกสูงสุดเลื่อนออกไปเท่า L (ล็อกแรก = L + 500)
double TrailLock(double mfe, double extra) {
   if(InpTrailStart_Pts <= 0.0) return 0.0;
   double start = PtsToPrice(InpTrailStart_Pts) + extra, step = PtsToPrice(InpTrailStep_Pts);
   if(mfe < start) return 0.0;
   double peak  = (step > 0.0) ? start + MathFloor((mfe - start) / step + 1e-9) * step : mfe;
   double lock  = peak - PtsToPrice(InpTrailDist_Pts);
   if(InpTrailMaxLock_Pts > 0.0) lock = MathMin(lock, PtsToPrice(InpTrailMaxLock_Pts) + extra);
   return lock;
}

bool SLBetter(int dir, double a, double b) { return (b <= 0.0) || ((dir == 1) ? (a > b + _Point * 0.5) : (a < b - _Point * 0.5)); }

double TPFor(int dir, double entry, double extra) { return (InpTP_Pts > 0.0) ? entry + dir * (PtsToPrice(InpTP_Pts) + extra) : 0.0; }

//====================================================================
// 🎯 ชุดล่า: Stop ไล่หลังยอด (ใช้ร่วมกันทั้ง EA จริงและ Tick Replay)
//====================================================================
int    SideG(int side)   { return (side == 0) ? 1 : -1; }    // ทิศของยอด: ฝั่งบน = ขึ้น
int    SideDir(int side) { return (side == 0) ? -1 : 1; }    // ทิศของไม้: ฝั่งบน = SELL
string SideTxt(int side) { return (side == 0) ? "SELL" : "BUY"; }

void HuntClear(Hunt &H) {
   H.active = false; H.armed = false; H.id = 0; H.fills = 0; H.start = 0;
   H.e = 0.0; H.ex = 0.0; H.ref = 0.0;
   H.tk = 0; H.gone = 0; H.on = false; H.op = 0.0; H.osl = 0.0; H.next_mod = 0; H.next_try = 0;
   H.gate = false; H.g_sys = -1; H.g_v = 0.0; H.g_a = 0.0; H.g_vmax = 0.0; H.acc_up = false; H.vmax = 0.0;
   H.otp = 0.0; H.net = 0.0; H.halt = false;
   H.pc = false; H.pc_hl = 0.0; H.pc_gap = 0.0;
}

// เป้าทุนคืน L ของชุดล่า (ราคา) = ขาดทุนสุทธิของไม้ที่ปิดแล้ว (ไม่ติดลบ, 0 เมื่อปิด InpRecovery)
double HuntL(const Hunt &H) { return InpRecovery ? MathMax(0.0, -H.net) : 0.0; }

// ไม้ของชุดล่านี้ปิด (diff = กำไรเป็นราคา) → สะสมสุทธิ → ขาดทุนสะสมถึงเกณฑ์ = หยุดชุด
void HuntAddPnl(Hunt &H, double diff) {
   H.net += diff;
   if(InpHuntMaxLoss_Pts > 0.0 && !H.halt && -H.net >= PtsToPrice(InpHuntMaxLoss_Pts) - _Point * 0.5) H.halt = true;
}

// ราคา Stop / SL ที่ควรเป็นตามยอดตอนนี้
double HuntStopPx(const Hunt &H, int side) { return H.e  - SideG(side) * PtsToPrice(InpStopDist_Pts); }
double HuntSLPx(const Hunt &H, int side)   { return H.ex + SideG(side) * PtsToPrice(InpSLBuffer_Pts); }

string HuntComment(const Hunt &H, int side) { return StringFormat("%s %s%d-%d", InpOrderComment, (side == 0 ? "S" : "B"), H.id, H.fills + 1); }

// อัปเดตชุดล่าด้วยราคา + Z ของ tick: เริ่ม / จบชุด → จดยอด → ยอดเลยยอดอ้างอิง = armed
void HuntUpdate(Hunt &H, int side, double zr, double zs, double bid, double ask, datetime t, int &seq) {
   int    g  = SideG(side);
   double zd = MathMax(g * zr, g * zs);
   double pe = (side == 0) ? bid : ask, px = (side == 0) ? ask : bid;
   if(!H.active) {
      if(zd < InpHuntStartZ) return;
      H.active = true; H.armed = true; H.id = ++seq; H.fills = 0; H.start = t;
      H.e = pe; H.ex = px; H.ref = 0.0; H.gate = false; H.net = 0.0; H.halt = false; H.pc = false;
      return;
   }
   if(zd <= InpHuntEndZ) { H.active = false; H.armed = false; H.ref = 0.0; H.gate = false; H.net = 0.0; H.halt = false; H.pc = false; return; }
   if(g * pe > g * H.e) {
      H.e = pe;
      if(H.tk == 0 && !H.on) { H.gate = false; H.pc = false; }   // ได้สิทธิ์แต่ยังไม่ได้วาง แล้วราคาทำยอดใหม่ → สิทธิ์หาย (ตรวจราคาเลยแท่งก่อนใหม่ด้วย)
   }
   if(g * px > g * H.ex) H.ex = px;
   if(!H.armed && g * H.e > g * H.ref + _Point * 0.5) H.armed = true;
}

// Stop ถูกเกี่ยว → ยอดตอนนี้ = ยอดอ้างอิง (ไม้ถัดไปต้องรอยอดใหม่ที่เลยไป) + เริ่มจดยอดฝั่งราคาออกใหม่
void HuntFilled(Hunt &H, int side, double bid, double ask) {
   H.ref = H.e; H.armed = false; H.fills++; H.gate = false; H.pc = false;
   H.ex  = (side == 0) ? ask : bid;
   H.tk  = 0; H.gone = 0; H.on = false;
}

// ---------- ความเร็ว / ความเร่งของ Z (สูตรจาก v15, ใช้ร่วมกันทั้ง EA จริงและ Tick Replay) ----------
void VelReset(VelState &v) { v.sec_last = 0; v.n = 0; }

// บันทึกราคาของวินาทีนี้ (ค่าล่าสุดของวินาที) — วินาทีที่ไม่มี tick เติมด้วยค่าก่อนหน้า, ขาดเกิน VEL_GAP_RESET วิ = เริ่มใหม่
void VelAdd(VelState &v, long msc, double z) {
   long s = msc / 1000;
   if(v.sec_last > 0 && s - v.sec_last > VEL_GAP_RESET) VelReset(v);
   if(v.sec_last <= 0) { v.sec_last = s; v.n = 1; v.z[(int)(s % VEL_CAP)] = z; return; }
   if(s < v.sec_last) return;
   if(s > v.sec_last) {
      double last = v.z[(int)(v.sec_last % VEL_CAP)];
      long   gap  = MathMin(s - v.sec_last - 1, (long)VEL_CAP);
      for(long k = 1; k <= gap; k++) v.z[(int)((v.sec_last + k) % VEL_CAP)] = last;
      v.n        = (int)MathMin((long)VEL_CAP, (long)v.n + (s - v.sec_last));
      v.sec_last = s;
   }
   v.z[(int)(s % VEL_CAP)] = z;
}

double Det3(double a11, double a12, double a13, double a21, double a22, double a23, double a31, double a32, double a33) {
   return a11 * (a22 * a33 - a23 * a32) - a12 * (a21 * a33 - a23 * a31) + a13 * (a21 * a32 - a22 * a31);
}

// ฟิต Z(t) ≈ c0 + c1·t + c2·t² ด้วย least squares บน InpVelWin_Sec วินาทีล่าสุด (t = 0, −1, −2, …) — Z ของระบบ sys จากราคาที่เก็บ
//   → ความเร็ว vel = c1 (Z / วินาที), ความเร่ง acc = 2·c2 (Z / วินาที²) | false = ตัวอย่างไม่พอ
bool VelCalc(const VelState &v, const ZCache &zc, int sys, double &vel, double &acc) {
   vel = 0.0; acc = 0.0;
   int m = MathMin(MathMax(3, InpVelWin_Sec), v.n);
   if(!zc.ok || v.sec_last <= 0 || m < MathMax(3, InpVelMinSec)) return false;
   double s0 = 0, s1 = 0, s2 = 0, s3 = 0, s4 = 0, y0 = 0, y1 = 0, y2 = 0;
   double zr, zs, fit, sig, mn, ssd;
   bool   fl;
   for(int k = 0; k < m; k++) {   // ราคาของวินาทีย้อนหลัง → Z ด้วยสูตรของแท่งปัจจุบัน
      if(!ZAtPrice(zc, v.z[(int)((v.sec_last - k) % VEL_CAP)], zr, zs, fit, sig, fl, mn, ssd)) return false;
      double t = -(double)k, t2 = t * t, y = (sys == 0) ? zr : zs;
      s0 += 1.0; s1 += t; s2 += t2; s3 += t2 * t; s4 += t2 * t2;
      y0 += y; y1 += t * y; y2 += t2 * y;
   }
   double d = Det3(s0, s1, s2, s1, s2, s3, s2, s3, s4);
   if(MathAbs(d) < 1e-12) return false;
   double c1 = Det3(s0, y0, s2, s1, y1, s3, s2, y2, s4) / d;
   double c2 = Det3(s0, s1, y0, s1, s2, y1, s2, s3, y2) / d;
   vel = c1;
   acc = 2.0 * c2;
   return true;
}

void ZAccReset(ZAcc &A) {
   VelReset(A.vs);
   for(int k = 0; k < 2; k++) { A.ok[k] = false; A.v[k] = 0.0; A.a[k] = 0.0; }
}

// tick ใหม่: บันทึกราคา → คำนวณความเร็ว / ความเร่งของ Z_reg / Z_SMA ด้วยสูตรของแท่งปัจจุบัน
void ZAccTick(ZAcc &A, const ZCache &zc, long msc, double bid) {
   VelAdd(A.vs, msc, bid);
   for(int k = 0; k < 2; k++) A.ok[k] = VelCalc(A.vs, zc, k, A.v[k], A.a[k]);
}

// ประตูความเร่ง (เรียกเฉพาะตอนมี tick ใหม่, ติดตามช่วงเร่งตลอดแม้ยังไม่อยู่ในชุดล่า):
//   ความเร่งของ Z ตัวที่สุดขั้วกว่าในทิศของฝั่ง เกิน +InpAccEps (เร่งเข้ายอด) แล้วลดถึง −InpAccEps (ชะลอ) = ตัดผ่าน 0
//   ให้สิทธิ์วาง Stop ใบใหม่เมื่อ ตอนตัดผ่านอยู่ในชุดล่า + ยอดเลยยอดอ้างอิงแล้ว + ความเร็วสูงสุดช่วงเร่ง ≥ InpAccVelMin
void HuntGate(Hunt &H, int side, double zr, double zs, const ZAcc &A) {
   if(!InpAccGate) return;
   int g   = SideG(side);
   int sys = (g * zr >= g * zs) ? 0 : 1;
   if(!A.ok[sys]) return;
   double ga = g * A.a[sys], gv = g * A.v[sys];
   if(ga > InpAccEps && !H.acc_up) { H.acc_up = true; H.vmax = gv; }   // A) เห็นช่วงเร่งเข้ายอด
   if(H.acc_up && gv > H.vmax) H.vmax = gv;
   if(!H.acc_up || ga > -InpAccEps) return;                            // B) ยังไม่ชะลอพ้น −InpAccEps
   H.acc_up = false;                                                    // ใช้จุดตัดนี้แล้ว (จุดถัดไปต้องเห็นช่วงเร่งใหม่)
   if(!H.active || !H.armed || H.gate || H.vmax < InpAccVelMin) return;  // C) ไม่พร้อมวาง / ไม่ได้พุ่งจริง → ไม่ให้สิทธิ์
   H.gate = true; H.g_sys = sys; H.g_v = A.v[sys]; H.g_a = A.a[sys]; H.g_vmax = H.vmax;
}

// ฝั่งนี้ต้องมี Stop ไหม (ไม่รวมตัวกรองเวลา / สเปรด)
bool HuntWant(const Hunt &H) { return H.active && H.armed && !H.halt && (!InpAccGate || H.gate); }

// เกณฑ์ราคาเลยแท่งก่อน: Sell = High แท่งก่อน + InpPrevBarGap_Pts / Buy = Low แท่งก่อน − InpPrevBarGap_Pts (0 = ไม่มีข้อมูลแท่ง)
double PrevBarLevel(int side, double hi, double lo) {
   double hl = (side == 0) ? hi : lo;
   return (hl > 0.0) ? hl + SideG(side) * PtsToPrice(InpPrevBarGap_Pts) : 0.0;
}

// เงื่อนไขราคาเลยแท่งก่อน (เรียกเมื่อพร้อมวางแล้วเท่านั้น): ผ่านครั้งเดียวต่อสิทธิ์วาง → จำไว้ (H.pc) จนสิทธิ์หาย
bool HuntPriceOK(Hunt &H, int side, double bid, double hi, double lo) {
   if(InpPrevBarGap_Pts <= 0.0 || H.pc) return true;
   double lv = PrevBarLevel(side, hi, lo);
   if(lv <= 0.0 || SideG(side) * (bid - lv) <= 0.0) return false;
   H.pc = true; H.pc_hl = (side == 0) ? hi : lo; H.pc_gap = PriceToPts(SideG(side) * (bid - H.pc_hl));
   return true;
}

// Stop ที่ราคา p / SL sl วางได้ไหม (ห่างราคาปัจจุบันเกิน stops level)
bool HuntStopValid(int side, double p, double sl, double bid, double ask, double stops) {
   if(side == 0) return (bid - p >= stops + _Point) && (sl - p >= stops + _Point);
   return (p - ask >= stops + _Point) && (p - sl >= stops + _Point);
}

// ต้องขยับ Stop ที่วางอยู่ไหม (พ้นช่วงพักขยับ InpStopModSec และ):
//   ราคา Stop ที่ควรเป็นเลื่อน ≥ InpStopModStep_Pts หรือ SL ชิดยอดเกินกันชน (ยอดฝั่งราคาออกเลยไป → ขยับ SL ทันที ไม่รอครบระยะ)
//   หรือ TP เปลี่ยน (เป้าทุนคืน L เปลี่ยนเพราะมีไม้ของชุดปิด)
bool HuntNeedMove(const Hunt &H, int side, double p, double sl, double tp, long msc) {
   if(msc < H.next_mod) return false;
   double step = MathMax(PtsToPrice(InpStopModStep_Pts), _Point) - _Point * 0.5;
   return MathAbs(p - H.op) >= step || SideG(side) * (sl - H.osl) >= _Point * 0.5 || MathAbs(tp - H.otp) >= _Point * 0.5;
}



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
   g_prev_hi   = iHigh(_Symbol, InpZ_Timeframe, 1);
   g_prev_lo   = iLow (_Symbol, InpZ_Timeframe, 1);
   g_bar0_lo   = iLow (_Symbol, InpZ_Timeframe, 0);
   g_bar0_open = iOpen(_Symbol, InpZ_Timeframe, 0);
   g_bar0_fz   = FloatAtOpen(g_zc, g_bar0_open, g_bar0_fsma, g_bar0_fsd);
   g_zbar_time = t0;
   g_z_ready   = true;
   return true;
}

bool UpdateZ(double bid) {
   g_z_valid = false;
   if(!RefreshClosedBars()) return false;
   if(g_prev_hi <= 0.0 || g_prev_lo <= 0.0) { g_prev_hi = iHigh(_Symbol, InpZ_Timeframe, 1); g_prev_lo = iLow(_Symbol, InpZ_Timeframe, 1); }   // ข้อมูลแท่งยังไม่มา → ลองใหม่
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

//====================================================================
// 💼 ORDER MANAGEMENT (EA จริง)
//====================================================================
bool IsOurOrder() { return (OrderGetInteger(ORDER_MAGIC) == InpMagic && OrderGetString(ORDER_SYMBOL) == _Symbol); }

// ออเดอร์ Stop ของชุดล่า → ฝั่ง (Sell Stop = ฝั่งบน / Buy Stop = ฝั่งล่าง)
bool HuntOrderType(long type, int &side) {
   if(type == ORDER_TYPE_SELL_STOP) { side = 0; return true; }
   if(type == ORDER_TYPE_BUY_STOP)  { side = 1; return true; }
   return false;
}

// Stop ใบนี้ถูกเกี่ยวแล้วไหม (เป็นโพซิชันอยู่ / ประวัติ = FILLED)
bool StopWasFilled(ulong tk) {
   if(PositionSelectByTicket(tk)) return true;
   return HistoryOrderSelect(tk) && HistoryOrderGetInteger(tk, ORDER_STATE) == ORDER_STATE_FILLED;
}

string FillMsg(const Hunt &H, int s) {
   return StringFormat("✅ %s STOP ถูกเกี่ยว (ชุด %d ไม้ที่ %d) → ไม้ถัดไปรอยอดใหม่ที่เลย %s", SideTxt(s), H.id, H.fills + 1, DoubleToString(H.e, _Digits));
}

// ซิงก์ Stop ของทั้งสองฝั่งกับชุดล่า (ทุก tick + 200 ms):
//   อัปเดตยอด → ลบ Stop ที่ไม่ควรมี (นอกชุดล่า / รอยอดใหม่ / ช่วงห้ามเข้า / สเปรดกว้าง / ใบซ้ำ / ออเดอร์ชนิดอื่น) → วางที่ขาด → ขยับตามยอด
//   fresh = เรียกจาก tick ใหม่ (ประตูความเร่งตรวจเฉพาะตอนนี้ เพราะความเร่งเปลี่ยนเฉพาะตอนมี tick)
void HuntLiveSync(datetime now, int ts, long now_msc, double bid, double ask, bool fresh) {
   if(!g_z_valid) return;
   for(int s = 0; s < 2; s++) {
      HuntUpdate(g_h[s], s, g_z_reg, g_z_sma, bid, ask, now, g_hunt_seq);
      if(fresh) HuntGate(g_h[s], s, g_z_reg, g_z_sma, g_acc);
   }
   bool allowed = (ts == TS_OPEN) && TradeAllowed() && !SpreadBlocked(g_spread_blk, bid, ask);
   bool want[2], seen[2];
   for(int s = 0; s < 2; s++) { want[s] = allowed && HuntWant(g_h[s]) && HuntPriceOK(g_h[s], s, bid, g_prev_hi, g_prev_lo); seen[s] = false; }
   for(int i = OrdersTotal() - 1; i >= 0; i--) {
      ulong t = OrderGetTicket(i);
      if(t == 0 || !IsOurOrder()) continue;
      int  s       = -1;
      bool is_stop = HuntOrderType(OrderGetInteger(ORDER_TYPE), s);
      if(is_stop && want[s] && !seen[s] && (g_h[s].tk == t || g_h[s].tk == 0)) {   // ใบของชุดล่า (หรือรับใบที่ค้างจากก่อนรีสตาร์ท)
         seen[s] = true;
         g_h[s].tk = t; g_h[s].op = OrderGetDouble(ORDER_PRICE_OPEN); g_h[s].osl = OrderGetDouble(ORDER_SL); g_h[s].otp = OrderGetDouble(ORDER_TP);
         continue;
      }
      if(is_stop && g_h[s].tk == t) { g_h[s].tk = 0; g_h[s].gone = t; }   // เลิกติดตามใบนี้ (ถ้าถูกเกี่ยวระหว่างลบ OnTradeTransaction ยังรู้)
      if(now < g_del_retry) continue;
      if(!trade.OrderDelete(t)) g_del_retry = now + 1;
   }
   for(int s = 0; s < 2; s++) HuntLiveSide(g_h[s], s, seen[s], want[s], now_msc, bid, ask);
}

// ฝั่ง s: ใบที่หายไป (ถูกเกี่ยว?) → วาง Stop ที่ขาด → ขยับตามยอด
void HuntLiveSide(Hunt &H, int s, bool seen, bool want, long now_msc, double bid, double ask) {
   if(H.tk != 0 && !seen) {
      ulong t = H.tk;
      if(StopWasFilled(t)) { g_last_status = FillMsg(H, s); Print(g_last_status); HuntFilled(H, s, bid, ask); }
      else { H.tk = 0; H.gone = t; H.next_try = now_msc + 3000; }   // ยังยืนยันไม่ได้ → รอดีลจาก OnTradeTransaction ก่อนวางใหม่
   }
   if(!want || now_msc < H.next_try) return;
   double stops  = (double)SymbolInfoInteger(_Symbol, SYMBOL_TRADE_STOPS_LEVEL)  * _Point;
   double freeze = (double)SymbolInfoInteger(_Symbol, SYMBOL_TRADE_FREEZE_LEVEL) * _Point;
   double p  = ND(HuntStopPx(H, s)), sl = ND(HuntSLPx(H, s));
   if(!HuntStopValid(s, p, sl, bid, ask, stops)) return;   // ราคาหันเลยจุด Stop ไปแล้ว / ชิดเกิน → รอ
   double tp = ND(TPFor(SideDir(s), p, HuntL(H)));
   if(H.tk == 0) {
      string cm = HuntComment(H, s);
      bool   ok = (s == 0) ? trade.SellStop(NormalizeLot(InpLot), p, _Symbol, sl, tp, ORDER_TIME_GTC, 0, cm)
                           : trade.BuyStop (NormalizeLot(InpLot), p, _Symbol, sl, tp, ORDER_TIME_GTC, 0, cm);
      uint   rc = trade.ResultRetcode();
      if(ok && (rc == TRADE_RETCODE_DONE || rc == TRADE_RETCODE_PLACED) && trade.ResultOrder() > 0) {
         H.tk = trade.ResultOrder(); H.op = p; H.osl = sl; H.otp = tp; H.next_mod = now_msc + (long)InpStopModSec * 1000;
         g_last_status = StringFormat("📌 วาง %s STOP #%I64u @ %s | SL %s | TP %s (ชุด %d ไม้ที่ %d, เป้าทุนคืน L %.0f)%s", SideTxt(s), H.tk, DoubleToString(p, _Digits), DoubleToString(sl, _Digits),
                                      (tp > 0.0 ? DoubleToString(tp, _Digits) : "-"), H.id, H.fills + 1, PriceToPts(HuntL(H)),
                                      (InpAccGate ? StringFormat(" | สิทธิ์จาก %s a %+.4f v %+.3f (พุ่งสูงสุด %.3f)", (H.g_sys == 0 ? "Z_reg" : "Z_SMA"), H.g_a, H.g_v, H.g_vmax) : "") +
                                      (InpPrevBarGap_Pts > 0.0 && H.pc_hl > 0.0 ? StringFormat(" | เลย%sแท่งก่อน %s ไป %.0f จุด", (s == 0 ? " High " : " Low "), DoubleToString(H.pc_hl, _Digits), H.pc_gap) : ""));
         Print(g_last_status);
      } else {
         H.next_try    = now_msc + 1000;
         g_last_status = StringFormat("❌ วาง %s STOP ไม่สำเร็จ: %u %s", SideTxt(s), rc, trade.ResultRetcodeDescription());
         Print(g_last_status);
      }
      return;
   }
   if(!HuntNeedMove(H, s, p, sl, tp, now_msc)) return;
   if(s == 0 ? (bid - H.op <= freeze) : (H.op - ask <= freeze)) return;   // ราคาชิด Stop เกิน freeze level → โบรกไม่ให้แก้
   if(trade.OrderModify(H.tk, p, sl, tp, ORDER_TIME_GTC, 0)) { H.op = p; H.osl = sl; H.otp = tp; H.next_mod = now_msc + (long)InpStopModSec * 1000; }
   else {
      H.next_try = now_msc + 1000;
      PrintFormat("⚠️ ขยับ %s STOP #%I64u ไม่สำเร็จ: %u %s (จะลองใหม่)", SideTxt(s), H.tk, trade.ResultRetcode(), trade.ResultRetcodeDescription());
   }
}

// เริ่ม EA ใหม่: กู้ชุดล่าจากไม้ที่ถือ (ยอดอ้างอิง ≈ ราคาเข้า ± ระยะ Stop) และ Stop ที่ค้าง (ยอด ≈ ราคา Stop ± ระยะ Stop)
void HuntRestore() {
   for(int s = 0; s < 2; s++) HuntClear(g_h[s]);
   double bid  = SymbolInfoDouble(_Symbol, SYMBOL_BID), ask = SymbolInfoDouble(_Symbol, SYMBOL_ASK);
   double dist = PtsToPrice(InpStopDist_Pts), buf = PtsToPrice(InpSLBuffer_Pts);
   for(int i = PositionsTotal() - 1; i >= 0; i--) {
      ulong t = PositionGetTicket(i);
      if(t == 0 || !IsOurPosition()) continue;
      int    s   = (PositionGetInteger(POSITION_TYPE) == POSITION_TYPE_SELL) ? 0 : 1;
      int    g   = SideG(s);
      double ref = PositionGetDouble(POSITION_PRICE_OPEN) + g * dist;
      if(!g_h[s].active || g * ref > g * g_h[s].ref) g_h[s].ref = ref;
      g_h[s].active = true;
   }
   for(int s = 0; s < 2; s++) if(g_h[s].active) { g_h[s].e = g_h[s].ref; g_h[s].ex = g_h[s].ref; }
   for(int i = OrdersTotal() - 1; i >= 0; i--) {
      ulong t = OrderGetTicket(i);
      int   s = -1;
      if(t == 0 || !IsOurOrder() || !HuntOrderType(OrderGetInteger(ORDER_TYPE), s)) continue;
      int    g  = SideG(s);
      double e  = OrderGetDouble(ORDER_PRICE_OPEN) + g * dist;
      double sl = OrderGetDouble(ORDER_SL);
      if(!g_h[s].active || g * e > g * g_h[s].e) { g_h[s].e = e; g_h[s].ex = (sl > 0.0) ? sl - g * buf : e; }
      g_h[s].active = true; g_h[s].armed = true; g_h[s].gate = true; g_h[s].pc = true;   // มี Stop อยู่แล้ว = ได้สิทธิ์ + ผ่านราคาเลยแท่งก่อนแล้ว
   }
   for(int s = 0; s < 2; s++) {
      if(!g_h[s].active) continue;
      int    g  = SideG(s);
      double pe = (s == 0) ? bid : ask, px = (s == 0) ? ask : bid;
      if(pe > 0.0 && g * pe > g * g_h[s].e)  g_h[s].e  = pe;
      if(px > 0.0 && g * px > g * g_h[s].ex) g_h[s].ex = px;
      if(!g_h[s].armed && g * g_h[s].e > g * g_h[s].ref + _Point * 0.5) g_h[s].armed = true;
      g_h[s].id    = ++g_hunt_seq;
      g_h[s].start = ServerNow();
      PrintFormat("♻️ กู้ชุดล่า %s: ยอด %s | ยอดอ้างอิง %s | %s", SideTxt(s), DoubleToString(g_h[s].e, _Digits),
                  (g_h[s].ref != 0.0 ? DoubleToString(g_h[s].ref, _Digits) : "-"), (g_h[s].armed ? "มี Stop ไล่หลัง" : "รอยอดใหม่"));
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
//   ไม้ที่เปิดหลังชุดล่าของฝั่งเริ่ม = ไม้ของชุดนั้น → เป้าทุนคืน = L ของชุดตอนนี้ (ไม้ที่ค้างจากก่อนรีสตาร์ท = ไม่สังกัดชุด, L = 0)
int PosMonGet(ulong tk, long pid, long open_msc, long now_msc, double prof, int dir, double open_px) {
   for(int i = ArraySize(g_pm) - 1; i >= 0; i--) if(g_pm[i].tk == tk) return i;
   int n    = ArraySize(g_pm);
   int side = (dir == -1) ? 0 : 1;
   bool own = g_h[side].active && open_msc >= (long)g_h[side].start * 1000;
   ArrayResize(g_pm, n + 1);
   g_pm[n].tk       = tk;
   g_pm[n].open_msc = open_msc;
   g_pm[n].mfe      = MathMax(MathMax(0.0, prof), MfeSince(dir, open_px, (datetime)(open_msc / 1000)));
   g_pm[n].mfe_msc  = now_msc;
   g_pm[n].lock     = 0.0;
   g_pm[n].lock_on  = 0;
   g_pm[n].next_try = 0;
   g_pm[n].pid      = pid;
   g_pm[n].side     = side;
   g_pm[n].hunt     = own ? g_h[side].id : 0;
   g_pm[n].open     = open_px;
   g_pm[n].extra    = own ? HuntL(g_h[side]) : 0.0;
   g_pm[n].gone_msc = 0;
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


// ราคาปิดเฉลี่ยของโพซิชัน (ดีล OUT / OUT_BY ในประวัติ) — false = ยังไม่มีในประวัติ
bool PosClosePrice(long pid, double &px) {
   px = 0.0;
   if(pid <= 0 || !HistorySelectByPosition(pid)) return false;
   double vol = 0.0, sum = 0.0;
   for(int i = HistoryDealsTotal() - 1; i >= 0; i--) {
      ulong d = HistoryDealGetTicket(i);
      if(d == 0) continue;
      long en = HistoryDealGetInteger(d, DEAL_ENTRY);
      if(en != DEAL_ENTRY_OUT && en != DEAL_ENTRY_OUT_BY) continue;
      double v = HistoryDealGetDouble(d, DEAL_VOLUME);
      vol += v; sum += v * HistoryDealGetDouble(d, DEAL_PRICE);
   }
   if(vol <= 0.0) return false;
   px = sum / vol;
   return true;
}

// ลบสถานะของไม้ที่ปิดแล้ว — ไม้ของชุดล่าที่ยังล่าอยู่: นำกำไร / ขาดทุนเข้าสุทธิของชุด (เป้าทุนคืน L ของไม้ถัดไป) ก่อนลบ
void PosMonPrune(long now_msc) {
   int n = ArraySize(g_pm), w = 0;
   for(int i = 0; i < n; i++) {
      if(PositionSelectByTicket(g_pm[i].tk)) { g_pm[w++] = g_pm[i]; continue; }
      if(g_pm[i].hunt > 0) {
         int s = g_pm[i].side;
         if(g_pm[i].gone_msc == 0) g_pm[i].gone_msc = now_msc;
         double px;
         if(PosClosePrice(g_pm[i].pid, px)) {
            if(g_h[s].active && g_h[s].id == g_pm[i].hunt) {
               double diff = SideDir(s) * (px - g_pm[i].open);
               bool   was  = g_h[s].halt;
               HuntAddPnl(g_h[s], diff);
               g_last_status = StringFormat("💰 ไม้ #%I64u ชุด %s %d ปิด %+.0f จุด → สุทธิชุด %+.0f | เป้าทุนคืน L ไม้ถัดไป %.0f%s", g_pm[i].tk, SideTxt(s), g_pm[i].hunt,
                                            PriceToPts(diff), PriceToPts(g_h[s].net), PriceToPts(HuntL(g_h[s])),
                                            (!was && g_h[s].halt ? StringFormat(" | ⛔ ขาดทุนสะสมถึง %.0f → หยุดชุดนี้", InpHuntMaxLoss_Pts) : ""));
               Print(g_last_status);
            }
         } else if(now_msc - g_pm[i].gone_msc < 30000) { g_pm[w++] = g_pm[i]; continue; }   // ประวัติยังไม่มา → รอ (ไม่เกิน 30 วิ)
         else PrintFormat("⚠️ ไม่พบดีลปิดของไม้ #%I64u ในประวัติ → ไม่นับเข้าเป้าทุนคืน", g_pm[i].tk);
      }
   }
   if(w != n) ArrayResize(g_pm, w);
}

long NowMsc() {
   long srv = (long)ServerNow() * 1000;
   if(g_last_tick_msc <= 0) return srv;
   return MathMax(g_last_tick_msc + (long)(GetTickCount() - g_tick_local), srv);
}


// ทุกไม้ (ทุก tick + 200 ms): โล่ไล่จี้
void ManagePositions(long now_msc) {
   double bid = SymbolInfoDouble(_Symbol, SYMBOL_BID), ask = SymbolInfoDouble(_Symbol, SYMBOL_ASK);
   if(bid <= 0.0 || ask <= 0.0) return;
   double stops  = (double)SymbolInfoInteger(_Symbol, SYMBOL_TRADE_STOPS_LEVEL)  * _Point;
   double freeze = (double)SymbolInfoInteger(_Symbol, SYMBOL_TRADE_FREEZE_LEVEL) * _Point;
   PosMonPrune(now_msc);
   for(int i = PositionsTotal() - 1; i >= 0; i--) {
      ulong ticket = PositionGetTicket(i);
      if(ticket == 0 || !IsOurPosition()) continue;
      int    dir  = (PositionGetInteger(POSITION_TYPE) == POSITION_TYPE_BUY) ? 1 : -1;
      double open = PositionGetDouble(POSITION_PRICE_OPEN);
      double sl   = PositionGetDouble(POSITION_SL);
      double tp   = PositionGetDouble(POSITION_TP);
      double prof = (dir == 1) ? (bid - open) : (open - ask);
      int    k    = PosMonGet(ticket, PositionGetInteger(POSITION_IDENTIFIER), PositionGetInteger(POSITION_TIME_MSC), now_msc, prof, dir, open);
      if(prof > g_pm[k].mfe) { g_pm[k].mfe = prof; g_pm[k].mfe_msc = now_msc; }
      if(now_msc < g_pm[k].next_try || !PositionSelectByTicket(ticket)) continue;
      double lock = TrailLock(g_pm[k].mfe, g_pm[k].extra);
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


void SetBarZLabels(const BarView &v) {
   double off = PtsToPrice(InpBarZOffset_Pts);
   string ts  = IntegerToString((long)v.t);
   for(int side = 0; side < 2; side++) {
      string name = OBJ_PREFIX + (side == 0 ? "ZL_S_" : "ZL_B_") + ts;
      double g    = (side == 0) ? 1.0 : -1.0;
      double ar = g * v.zr[side], az = g * v.zs[side], fs = g * v.fz;
      bool   show = v.ok[side] && (ar >= InpHuntStartZ || az >= InpHuntStartZ);
      if(!show) { DeleteLabel(name); continue; }
      double price = (side == 0) ? (v.hi + off) : (v.lo - off);
      EnsureBarText(name, v.t, price, side == 0, (side == 0 ? InpClrBarZSell : InpClrBarZBuy), true);
      SetLabelText(name, StringFormat("R%+.2f  S%+.2f  F%+.1f", v.zr[side], v.zs[side], fs));
      ObjectSetString(0, name, OBJPROP_TOOLTIP,
                      StringFormat("%s | ที่ %s: Z_reg %+.2f / Z_SMA %+.2f (เกณฑ์เริ่มล่า %.1f) | F %+.2f",
                                   TimeToString(v.t, TIME_DATE|TIME_MINUTES), (side == 0 ? "High" : "Low"), v.zr[side], v.zs[side], InpHuntStartZ, fs));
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
// 🎯 เส้นชุดล่า: ยอด (จุด) / Stop ที่รอ (ทึบ) / SL ของ Stop (ประ)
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

void DrawHunt() {
   if(!g_draw || !InpShowLevels) { ObjectsDeleteAll(0, OBJ_PREFIX + "HL_"); return; }
   datetime t1 = TimeCurrent() + (datetime)(2 * PeriodSeconds(InpZ_Timeframe));
   for(int s = 0; s < 2; s++) {
      string np  = OBJ_PREFIX + "HL_PK" + IntegerToString(s), ns = OBJ_PREFIX + "HL_ST" + IntegerToString(s), nl = OBJ_PREFIX + "HL_SL" + IntegerToString(s);
      string nb  = OBJ_PREFIX + "HL_PB" + IntegerToString(s);
      color  clr = (s == 0) ? InpClrLevelSell : InpClrLevelBuy;
      if(!g_h[s].active) { ObjectDelete(0, np); ObjectDelete(0, ns); ObjectDelete(0, nl); ObjectDelete(0, nb); continue; }
      datetime t0 = g_h[s].start;
      double   lv = PrevBarLevel(s, g_prev_hi, g_prev_lo);
      if(InpPrevBarGap_Pts > 0.0 && lv > 0.0)   // เส้นเกณฑ์ราคาเลยแท่งก่อน (ของแท่งปัจจุบัน)
         SetLevelLine(nb, CurrentZBarTime(), t1, lv, clr, STYLE_DASHDOTDOT, 1, StringFormat("เกณฑ์วาง %s STOP: Bid ต้อง%s %s (%s แท่งก่อน %s %s %.0f จุด)%s", SideTxt(s), (s == 0 ? ">" : "<"),
                      DoubleToString(lv, _Digits), (s == 0 ? "High" : "Low"), DoubleToString(s == 0 ? g_prev_hi : g_prev_lo, _Digits), (s == 0 ? "+" : "−"), InpPrevBarGap_Pts,
                      (g_h[s].pc ? " | ✅ ผ่านแล้วสำหรับสิทธิ์นี้" : "")));
      else ObjectDelete(0, nb);
      string   rf = (g_h[s].ref != 0.0) ? " | ยอดอ้างอิง " + DoubleToString(g_h[s].ref, _Digits) : "";
      SetLevelLine(np, t0, t1, g_h[s].e, clr, STYLE_DOT, 1, StringFormat("ชุดล่า %d %s | ยอด %s%s | ไม้ชุดนี้ %d", g_h[s].id, SideTxt(s), DoubleToString(g_h[s].e, _Digits), rf, g_h[s].fills));
      if(g_h[s].tk == 0) { ObjectDelete(0, ns); ObjectDelete(0, nl); continue; }
      SetLevelLine(ns, t0, t1, g_h[s].op, clr, STYLE_SOLID, 2, StringFormat("%s STOP @ %s (ห่างยอด %.0f จุด) | ไม้ที่ %d ของชุด %d", SideTxt(s), DoubleToString(g_h[s].op, _Digits),
                                                                     PriceToPts(MathAbs(g_h[s].e - g_h[s].op)), g_h[s].fills + 1, g_h[s].id));
      SetLevelLine(nl, t0, t1, g_h[s].osl, InpClrHuntSL, STYLE_DASH, 1, StringFormat("SL ของ %s STOP @ %s", SideTxt(s), DoubleToString(g_h[s].osl, _Digits)));
   }
}

//====================================================================
// 🧪 TICK REPLAY — จำลองระบบ Stop ไล่หลังยอดจาก tick จริง (กติกาเดียวกับ EA จริง)
//====================================================================
#define RX_OPEN   0   // ถูกเกี่ยวแล้ว ถืออยู่
#define RX_SL     1   // ชน SL
#define RX_TRAIL  2   // ชน SL ที่โล่ขยับแล้ว
#define RX_TP     3   // ถึง TP
#define RX_WEEK   4   // บังคับปิดก่อนตลาดปิดสัปดาห์

struct RTrade {
   int      side;          // 0 = SELL (ยอดเขา) / 1 = BUY (ก้นเหว)
   int      hunt;          // เลขชุดล่า
   int      seq;           // ไม้ที่เท่าไรของชุด
   double   p_order;       // ราคา Stop
   double   peak;          // ยอดตอนถูกเกี่ยว
   long     msc_in;
   int      dir;
   double   lot;
   double   p_in, sl, sl0, tp;
   double   zr_in, zs_in;   // Z ตอนถูกเกี่ยว
   int      g_sys;          // Z ที่ให้สิทธิ์วาง Stop (−1 = ปิดประตูความเร่ง)
   double   g_v, g_a;       // ความเร็ว / ความเร่งตอนได้สิทธิ์
   double   g_vmax;         // ความเร็วสูงสุดช่วงเร่ง
   double   extra;          // เป้าทุนคืน L ตอนถูกเกี่ยว (ราคา)
   double   pc_hl, pc_gap;  // High / Low แท่งก่อน + ราคาเลยไปกี่จุด ตอนผ่านเงื่อนไขราคาเลยแท่งก่อน (0 = ปิด)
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
Hunt       g_rh[2];                  // ชุดล่าจำลองของแต่ละฝั่ง
ZAcc       g_rp_acc;                 // ความเร็ว / ความเร่ง Z จำลอง
int        g_rp_hunt_seq  = 0;
double     g_rp_max_l     = 0.0;     // เป้าทุนคืน L สูงสุดที่เคยเห็น (ราคา)
int        g_rp_halts     = 0;       // ชุดล่าที่ถูกหยุดเพราะขาดทุนสะสมถึงเกณฑ์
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
   g_rp_b = -1; g_rp_bar_t = 0; g_rp_zc.ok = false;
   HuntClear(g_rh[0]); HuntClear(g_rh[1]); g_rp_hunt_seq = 0; g_rp_max_l = 0.0; g_rp_halts = 0; ZAccReset(g_rp_acc);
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


// เข้าแท่งใหม่: แคช Z ของแท่ง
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


bool RDone(int r) { return (r == RX_SL || r == RX_TRAIL || r == RX_TP || r == RX_WEEK); }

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
   int s = g_rt[i].side;   // ไม้ของชุดล่าที่ยังล่าอยู่ → สุทธิของชุด (เป้าทุนคืน L ของไม้ถัดไป)
   if(g_rh[s].active && g_rh[s].id == g_rt[i].hunt) {
      bool was = g_rh[s].halt;
      HuntAddPnl(g_rh[s], diff);
      if(HuntL(g_rh[s]) > g_rp_max_l) g_rp_max_l = HuntL(g_rh[s]);
      if(!was && g_rh[s].halt) g_rp_halts++;
   }
}

// Stop จำลองถูกเกี่ยว (Sell Stop = Bid ≤ ราคา Stop → ได้ Bid / Buy Stop = Ask ≥ ราคา Stop → ได้ Ask, ราคากระโดด = slippage ตามจริง)
void ReplayOpen(int side, long msc, double price) {
   int i = ArraySize(g_rt);
   ArrayResize(g_rt, i + 1, 256);
   int dir = SideDir(side);
   g_rt[i].side = side; g_rt[i].hunt = g_rh[side].id; g_rt[i].seq = g_rh[side].fills + 1;
   g_rt[i].p_order = g_rh[side].op; g_rt[i].peak = g_rh[side].e; g_rt[i].msc_in = msc; g_rt[i].dir = dir; g_rt[i].lot = NormalizeLot(InpLot);
   g_rt[i].p_in = price; g_rt[i].sl = g_rh[side].osl; g_rt[i].sl0 = g_rh[side].osl; g_rt[i].extra = HuntL(g_rh[side]);
   g_rt[i].pc_hl = (InpPrevBarGap_Pts > 0.0) ? g_rh[side].pc_hl : 0.0; g_rt[i].pc_gap = g_rh[side].pc_gap; g_rt[i].tp = TPFor(dir, g_rh[side].op, g_rt[i].extra);
   g_rt[i].zr_in = g_rp_zr; g_rt[i].zs_in = g_rp_zs;
   g_rt[i].g_sys = InpAccGate ? g_rh[side].g_sys : -1; g_rt[i].g_v = g_rh[side].g_v; g_rt[i].g_a = g_rh[side].g_a; g_rt[i].g_vmax = g_rh[side].g_vmax;
   g_rt[i].mfe = 0.0; g_rt[i].mae = 0.0; g_rt[i].mfe_msc = msc; g_rt[i].lock = 0.0; g_rt[i].lock_on_msc = 0;
   g_rt[i].pa_sum = 0.0; g_rt[i].pa_ms = 0.0; g_rt[i].pa_fav = 0.0; g_rt[i].pa_msc = msc;
   g_rt[i].force_close = ForceCloseTimeAt((datetime)(msc / 1000));
   g_rt[i].msc_out = 0; g_rt[i].p_out = 0.0; g_rt[i].reason = RX_OPEN; g_rt[i].pnl = 0.0; g_rt[i].usd = 0.0; g_rt[i].drawn_final = false;
   int n = ArraySize(g_ropen);
   ArrayResize(g_ropen, n + 1, 64);
   g_ropen[n] = i;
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
      double lock = TrailLock(g_rt[i].mfe, g_rt[i].extra);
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
   if(!ReplayBarFor(t)) return;           // B) แคช Z ของแท่งของ tick นี้
   double zr = 0.0, zs = 0.0, fit, sig, mn, ssd;
   bool   fl;
   bool   zok = ZAtPrice(g_rp_zc, bid, zr, zs, fit, sig, fl, mn, ssd);
   if(zok) { g_rp_zr = zr; g_rp_zs = zs; ZAccTick(g_rp_acc, g_rp_zc, msc, bid); }
   if(ArraySize(g_ropen) > 0) ReplayManageTick(msc, bid, ask);   // C) ไม้ที่ถือ
   // D) Stop จำลอง: ถูกเกี่ยวด้วยใบที่วางไว้ก่อน tick นี้ → อัปเดตชุดล่า → ลบ / วาง / ขยับ (กติกาเดียวกับ EA จริง)
   bool   allowed = (GetTimeStateAt(t) == TS_OPEN) && !SpreadBlocked(g_rp_spread_blk, bid, ask);
   double stops   = (double)SymbolInfoInteger(_Symbol, SYMBOL_TRADE_STOPS_LEVEL) * _Point;
   double pb_hi   = (g_rp_b >= 1) ? g_rr[g_rp_b - 1].high : 0.0, pb_lo = (g_rp_b >= 1) ? g_rr[g_rp_b - 1].low : 0.0;   // แท่งก่อนหน้า
   for(int s = 0; s < 2; s++) {
      if(g_rh[s].on && (s == 0 ? bid <= g_rh[s].op : ask >= g_rh[s].op)) {
         ReplayOpen(s, msc, (s == 0) ? bid : ask);
         HuntFilled(g_rh[s], s, bid, ask);
      }
      if(zok) {
         HuntUpdate(g_rh[s], s, g_rp_zr, g_rp_zs, bid, ask, t, g_rp_hunt_seq);
         HuntGate(g_rh[s], s, g_rp_zr, g_rp_zs, g_rp_acc);
      }
      if(!(allowed && HuntWant(g_rh[s]) && HuntPriceOK(g_rh[s], s, bid, pb_hi, pb_lo))) { g_rh[s].on = false; continue; }
      double p = ND(HuntStopPx(g_rh[s], s)), sl = ND(HuntSLPx(g_rh[s], s)), tp = ND(TPFor(SideDir(s), p, HuntL(g_rh[s])));
      if(!HuntStopValid(s, p, sl, bid, ask, stops)) continue;
      if(g_rh[s].on && !HuntNeedMove(g_rh[s], s, p, sl, tp, msc)) continue;
      g_rh[s].on = true; g_rh[s].op = p; g_rh[s].osl = sl; g_rh[s].otp = tp; g_rh[s].next_mod = msc + (long)InpStopModSec * 1000;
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
   }
   return "ถืออยู่";
}

string ReplayReasonCode(int r) {
   switch(r) {
      case RX_SL:    return "SL";
      case RX_TRAIL: return "TRAIL";
      case RX_TP:    return "TP";
      case RX_WEEK:  return "WEEKCLOSE";
   }
   return "OPEN";
}

// มาร์กไม้จำลอง: ลูกศรเข้า + เส้นเข้า→ออก + ป้าย (S/B#ชุด-ไม้ที่)
void DrawReplayTrade(int i) {
   bool     is_sell = (g_rt[i].dir == -1);
   string   tag     = StringFormat("%s#%d-%d", (is_sell ? "S" : "B"), g_rt[i].hunt, g_rt[i].seq);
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
   string tip = StringFormat("จำลอง %s %s STOP %.2f lot @ %s → ได้ %s (%s, %s ของแท่ง) | ยอด %s | SL %s | TP %s | Z ตอนเกี่ยว R %+.2f / S %+.2f",
                             tag, (is_sell ? "SELL" : "BUY"), g_rt[i].lot, DoubleToString(g_rt[i].p_order, _Digits), DoubleToString(g_rt[i].p_in, _Digits),
                             TimeToString(t_in, TIME_DATE|TIME_SECONDS), BarMinText(t_in), DoubleToString(g_rt[i].peak, _Digits), DoubleToString(g_rt[i].sl0, _Digits),
                             DoubleToString(g_rt[i].tp, _Digits), g_rt[i].zr_in, g_rt[i].zs_in);
   if(g_rt[i].pc_hl > 0.0) tip += StringFormat(" | วางเมื่อ Bid เลย %s แท่งก่อน %s ไป %.0f จุด", (is_sell ? "High" : "Low"), DoubleToString(g_rt[i].pc_hl, _Digits), g_rt[i].pc_gap);
   if(g_rt[i].extra > 0.0) tip += StringFormat(" | เป้าทุนคืน L %.0f → โล่เริ่ม %.0f ล็อกแรก %+.0f", PriceToPts(g_rt[i].extra),
                                               InpTrailStart_Pts + PriceToPts(g_rt[i].extra), InpTrailStart_Pts - InpTrailDist_Pts + PriceToPts(g_rt[i].extra));
   if(g_rt[i].g_sys >= 0) tip += StringFormat(" | สิทธิ์วางจาก %s: ความเร่ง %+.4f / ความเร็ว %+.3f / พุ่งสูงสุด %.3f", (g_rt[i].g_sys == 0 ? "Z_reg" : "Z_SMA"), g_rt[i].g_a, g_rt[i].g_v, g_rt[i].g_vmax);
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

// สรุป: ผลรวม + แยกฝั่ง + สถิติชุดล่า (ไม้ต่อชุด / เสียติดกันสูงสุด / ชุดที่แย่ที่สุด)
string ReplayStatsText() {
   if(!InpShowReplay) return "";
   int    n = 0, w = 0, c_sl = 0, c_tr = 0, c_tp = 0, c_wk = 0, streak = 0, max_streak = 0;
   int    sn[2] = {0, 0};
   double su[2] = {0.0, 0.0};
   double usd = 0.0, peak = 0.0, dd = 0.0;
   int    hn[];
   double hu[];
   ArrayResize(hn, g_rp_hunt_seq + 1); ArrayResize(hu, g_rp_hunt_seq + 1);
   ArrayInitialize(hn, 0); ArrayInitialize(hu, 0.0);
   for(int i = 0; i < ArraySize(g_rt); i++) {
      if(!RDone(g_rt[i].reason)) continue;
      n++; usd += g_rt[i].usd;
      if(g_rt[i].usd > 0.0) { w++; streak = 0; }
      else if(++streak > max_streak) max_streak = streak;
      if(usd > peak) peak = usd;
      if(usd - peak < dd) dd = usd - peak;
      sn[g_rt[i].side]++; su[g_rt[i].side] += g_rt[i].usd;
      int h = g_rt[i].hunt;
      if(h >= 0 && h < ArraySize(hn)) { hn[h]++; hu[h] += g_rt[i].usd; }
      switch(g_rt[i].reason) {
         case RX_SL:    c_sl++; break;
         case RX_TRAIL: c_tr++; break;
         case RX_TP:    c_tp++; break;
         case RX_WEEK:  c_wk++; break;
      }
   }
   int    hc = 0, hmax = 0, hrec = 0;
   double hworst = 0.0;
   for(int h = 1; h < ArraySize(hn); h++) {
      if(hn[h] == 0) continue;
      hc++;
      if(hu[h] >= 0.0) hrec++;
      if(hn[h] > hmax)   hmax   = hn[h];
      if(hu[h] < hworst) hworst = hu[h];
   }
   string s = StringFormat("🧪 Replay %d วัน: %s\n   %d ไม้ | ชนะ %.0f%% | กำไรสุทธิ $%+.2f | DD $%.2f | SL %d โล่ %d TP %d ปิดสัปดาห์ %d | ถืออยู่ %d",
                           InpReplayDays, g_rp_status, n, (n > 0 ? 100.0 * w / n : 0.0), usd, dd, c_sl, c_tr, c_tp, c_wk, ArraySize(g_ropen));
   s += StringFormat("\n   SELL %d ไม้ $%+.2f | BUY %d ไม้ $%+.2f | ชุดล่าที่มีไม้ %d ชุด | ไม้ต่อชุด เฉลี่ย %.1f สูงสุด %d | เสียติดกันสูงสุด %d ไม้ | ชุดที่แย่ที่สุด $%+.2f",
                     sn[0], su[0], sn[1], su[1], hc, (hc > 0 ? (double)n / hc : 0.0), hmax, max_streak, hworst);
   s += StringFormat("\n   เป้าทุนคืน %s: ชุดที่ได้ทุนคืน (สุทธิ ≥ 0) %d / %d ชุด (%.0f%%) | สุทธิเฉลี่ยต่อชุด $%+.2f | L สูงสุดที่เคยเห็น %.0f จุด%s",
                     (InpRecovery ? "เปิด" : "ปิด"), hrec, hc, (hc > 0 ? 100.0 * hrec / hc : 0.0), (hc > 0 ? usd / hc : 0.0), PriceToPts(g_rp_max_l),
                     (InpHuntMaxLoss_Pts > 0.0 ? StringFormat(" | หยุดชุด (ขาดทุนสะสม ≥ %.0f) %d ครั้ง", InpHuntMaxLoss_Pts, g_rp_halts) : ""));
   if(g_rp_skip_n > 0) s += StringFormat("\n   ⚠️ ข้ามช่วงที่ดึง tick ไม่ได้ %d ช่วง (ล่าสุด %s)", g_rp_skip_n, g_rp_skip_txt);
   if(InpReplayCSV && g_rp_csv_rows >= 0) s += StringFormat("\n   📄 CSV: MQL5\\Files\\%s (%d ไม้)", ReplayCSVName(), g_rp_csv_rows);
   return s;
}

string ReplayCSVName() { return "7LCEA_Replay_" + _Symbol + ".csv"; }

// เขียนไม้จำลองที่ปิดแล้ว — เขียนใหม่ทั้งไฟล์เมื่อมีไม้ปิดเพิ่ม
void ReplayWriteCSV(int done) {
   string fn = ReplayCSVName();
   int h = FileOpen(fn, FILE_WRITE | FILE_TXT | FILE_ANSI);
   if(h == INVALID_HANDLE) { PrintFormat("⚠️ เขียนไฟล์ %s ไม่สำเร็จ (error %d)", fn, GetLastError()); return; }
   FileWriteString(h, "hunt_id,seq,side,time_in,stop_price,peak,price_in,lot,sl_init,sl_init_pts,tp_price,zreg_in,zsma_in,gate_z,gate_vel,gate_acc,gate_vmax," +
                      "time_out,exit,hold_sec,pnl_pts,usd,profit_min_pts,profit_max_pts,profit_avg_pts,profit_max_sec,trail_on_sec,trail_lock_pts," +
                      "recovery_L_pts,shield_start_pts,shield_first_lock_pts,shield_max_lock_pts,tp_pts,prev_bar_hl,gap_pts\r\n");
   for(int i = 0; i < ArraySize(g_rt); i++) {
      if(!RDone(g_rt[i].reason)) continue;
      string ln = StringFormat("%d,%d,%s,%s,%s,%s,%s,%.2f,%s,%.0f,%s,%.3f,%.3f,",
                               g_rt[i].hunt, g_rt[i].seq, (g_rt[i].dir == -1 ? "SELL" : "BUY"),
                               TimeToString((datetime)(g_rt[i].msc_in / 1000), TIME_DATE|TIME_SECONDS), DoubleToString(g_rt[i].p_order, _Digits),
                               DoubleToString(g_rt[i].peak, _Digits), DoubleToString(g_rt[i].p_in, _Digits), g_rt[i].lot,
                               DoubleToString(g_rt[i].sl0, _Digits), PriceToPts(MathAbs(g_rt[i].sl0 - g_rt[i].p_in)),
                               (g_rt[i].tp > 0.0 ? DoubleToString(g_rt[i].tp, _Digits) : ""), g_rt[i].zr_in, g_rt[i].zs_in);
      ln += (g_rt[i].g_sys >= 0) ? StringFormat("%s,%.4f,%.5f,%.4f,", (g_rt[i].g_sys == 0 ? "REG" : "SMA"), g_rt[i].g_v, g_rt[i].g_a, g_rt[i].g_vmax) : ",,,,";
      ln += StringFormat("%s,%s,%d,%.0f,%.2f,%.0f,%.0f,%.0f,%d,%s,%s,",
                         TimeToString((datetime)(g_rt[i].msc_out / 1000), TIME_DATE|TIME_SECONDS), ReplayReasonCode(g_rt[i].reason),
                         (int)((g_rt[i].msc_out - g_rt[i].msc_in) / 1000), g_rt[i].pnl, g_rt[i].usd,
                         PriceToPts(g_rt[i].mae), PriceToPts(g_rt[i].mfe), ProfitAvgPts(i), (int)((g_rt[i].mfe_msc - g_rt[i].msc_in) / 1000),
                         (g_rt[i].lock_on_msc > 0 ? IntegerToString((g_rt[i].lock_on_msc - g_rt[i].msc_in) / 1000) : ""),
                         (g_rt[i].lock != 0.0 ? DoubleToString(PriceToPts(g_rt[i].lock), 0) : ""));
      double lp = PriceToPts(g_rt[i].extra);
      ln += StringFormat("%.0f,%.0f,%.0f,%s,%s,", lp, InpTrailStart_Pts + lp, InpTrailStart_Pts - InpTrailDist_Pts + lp,
                         (InpTrailMaxLock_Pts > 0.0 ? DoubleToString(InpTrailMaxLock_Pts + lp, 0) : ""), (InpTP_Pts > 0.0 ? DoubleToString(InpTP_Pts + lp, 0) : ""));
      ln += (g_rt[i].pc_hl > 0.0) ? StringFormat("%s,%.0f\r\n", DoubleToString(g_rt[i].pc_hl, _Digits), g_rt[i].pc_gap) : ",\r\n";
      FileWriteString(h, ln);
   }
   FileClose(h);
   if(g_rp_csv_rows < 0) PrintFormat("📄 บันทึกไม้จำลอง %d ไม้ ลง MQL5\\Files\\%s (อัปเดตเมื่อมีไม้ปิดเพิ่ม)", done, fn);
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
   if(z >= InpHuntStartZ)  return InpClrLiveSell;
   if(z <= -InpHuntStartZ) return InpClrLiveBuy;
   if(z >= InpHuntStartZ - NEAR_ZONE || z <= -InpHuntStartZ + NEAR_ZONE) return InpClrLiveNear;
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

string AccText(int sys) {
   if(!g_acc.ok[sys]) return "รอตัวอย่าง";
   return StringFormat("v %+.3f Z/วิ  a %+.4f Z/วิ²", g_acc.v[sys], g_acc.a[sys]);
}

// บรรทัดสถานะชุดล่าของฝั่ง s บน Dashboard
string HuntLine(int s) {
   string side = (s == 0) ? "↑ SELL (ยอดเขา)" : "↓ BUY (ก้นเหว)";
   if(!g_h[s].active) return StringFormat("%s : รอ Z %s%.1f", side, (s == 0 ? "≥ +" : "≤ −"), InpHuntStartZ);
   string st = StringFormat("%s : ล่าอยู่ ชุด %d (เริ่ม %s) | ยอด %s", side, g_h[s].id, TimeToString(g_h[s].start, TIME_MINUTES), DoubleToString(g_h[s].e, _Digits));
   if(g_h[s].ref != 0.0) st += " | ยอดอ้างอิง " + DoubleToString(g_h[s].ref, _Digits);
   st += StringFormat(" | ไม้ชุดนี้ %d", g_h[s].fills);
   double lp = PriceToPts(HuntL(g_h[s]));
   st += StringFormat(" | สุทธิชุด %+.0f", PriceToPts(g_h[s].net));
   if(InpRecovery) st += StringFormat(" | ขาดทุนสะสม L %.0f → ไม้ถัดไป โล่เริ่ม %.0f ล็อกแรก %+.0f สูงสุด %s TP %s", lp, InpTrailStart_Pts + lp, InpTrailStart_Pts - InpTrailDist_Pts + lp,
                                      (InpTrailMaxLock_Pts > 0.0 ? StringFormat("%+.0f", InpTrailMaxLock_Pts + lp) : "ไม่จำกัด"), (InpTP_Pts > 0.0 ? StringFormat("%.0f", InpTP_Pts + lp) : "-"));
   if(g_h[s].halt) return st + StringFormat(" | ⛔ หยุดชุด: ขาดทุนสะสมถึง %.0f จุด (รอจบชุด Z ≤ %.1f)", InpHuntMaxLoss_Pts, InpHuntEndZ);
   if(g_h[s].tk != 0)      st += StringFormat(" | 📌 Stop %s SL %s", DoubleToString(g_h[s].op, _Digits), DoubleToString(g_h[s].osl, _Digits));
   else if(!g_h[s].armed)  st += " | ⏳ รอยอดใหม่ที่เลยยอดอ้างอิง";
   else if(InpAccGate && !g_h[s].gate) st += " | 🔒 รอความเร่ง Z ตัดผ่าน 0" + (g_h[s].acc_up ? StringFormat(" (เห็นช่วงเร่งแล้ว พุ่งสูงสุด %.3f)", g_h[s].vmax) : " (รอช่วงเร่ง)") +
                                             " | Stop ที่จะวาง " + DoubleToString(HuntStopPx(g_h[s], s), _Digits);
   else if(InpPrevBarGap_Pts > 0.0 && !g_h[s].pc) {
      double lv = PrevBarLevel(s, g_prev_hi, g_prev_lo);
      st += StringFormat(" | 🚧 รอราคาเลย %s แท่งก่อน %s %.0f (ต้อง %s %s ตอนนี้ %s)", (s == 0 ? "High" : "Low"), (s == 0 ? "+" : "−"), InpPrevBarGap_Pts, (s == 0 ? ">" : "<"),
                         (lv > 0.0 ? DoubleToString(lv, _Digits) : "รอข้อมูลแท่ง"), DoubleToString(SymbolInfoDouble(_Symbol, SYMBOL_BID), _Digits));
   }
   else                    st += " | 🔓 ได้สิทธิ์แล้ว รอวาง Stop " + DoubleToString(HuntStopPx(g_h[s], s), _Digits) + " (ติดสเปรด / เวลา / ราคาเลยจุด Stop)";
   return st;
}

string PositionLines(double bid, double ask, datetime now) {
   string out = "";
   int    np  = 0;
   for(int i = OrdersTotal() - 1; i >= 0; i--) { ulong t = OrderGetTicket(i); if(t != 0 && IsOurOrder()) np++; }
   if(np > 0) out += StringFormat("\n  📌 Stop รอ %d ออเดอร์ (เส้นบนกราฟ)", np);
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
         st = StringFormat(" | สูงสุด %+.0f", PriceToPts(g_pm[k].mfe)) + ((g_pm[k].lock != 0.0) ? StringFormat(" | 🛡️ โล่ล็อก %+.0f", PriceToPts(g_pm[k].lock)) : "") +
              ((g_pm[k].extra > 0.0) ? StringFormat(" | เป้าทุนคืน L %.0f (โล่เริ่ม %.0f)", PriceToPts(g_pm[k].extra), InpTrailStart_Pts + PriceToPts(g_pm[k].extra)) : "");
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
   string msg = StringFormat("=== 📊 7-Lines Counter EA v17.40 — Stop ไล่หลังยอด (เริ่ม Z ≥ %.1f | จบ Z ≤ %.1f | Stop ห่างยอด %.0f | SL ยอด + %.0f | Lot %.2f | TP %.0f | ประตูความเร่ง Z = 0: %s (กันสั่น ±%.3f, พุ่ง ≥ %.2f) | ราคาเลยแท่งก่อน: %s | โล่ %.0f→ห่าง %.0f ทุก %.0f สูงสุด +%.0f | เป้าทุนคืน +L: %s | หยุดชุดเมื่อขาดทุนสะสม ≥ %s) ===\n",
                             InpHuntStartZ, InpHuntEndZ, InpStopDist_Pts, InpSLBuffer_Pts, NormalizeLot(InpLot), InpTP_Pts, (InpAccGate ? "เปิด" : "ปิด"), InpAccEps, InpAccVelMin,
                             (InpPrevBarGap_Pts > 0.0 ? StringFormat("%.0f จุด", InpPrevBarGap_Pts) : "ปิด"),
                             InpTrailStart_Pts, InpTrailDist_Pts, InpTrailStep_Pts, InpTrailMaxLock_Pts, (InpRecovery ? "เปิด" : "ปิด"),
                             (InpHuntMaxLoss_Pts > 0.0 ? DoubleToString(InpHuntMaxLoss_Pts, 0) : "ไม่จำกัด"));
   msg += g_z_valid ? StringFormat("Z (%s, %d) : Z_reg %+.2f (กลาง %s, σ %.0f จุด%s) | Z_SMA %+.2f (SMA20 %s, σ %.0f จุด) | F %+.2f\n",
                                   EnumToString(InpZ_Timeframe), InpZ_Period, g_z_reg, DoubleToString(g_center, _Digits), PriceToPts(g_sigma),
                                   (g_sigma_floor ? " พื้น" : ""), g_z_sma, DoubleToString(g_sma_mean, _Digits), PriceToPts(g_sma_sd), g_bar0_fz)
                    : "Z : รอข้อมูลแท่งเทียน...\n";
   msg += StringFormat("ความเร็ว / ความเร่ง Z (ฟิต %d วิ) : REG %s | SMA %s\n", InpVelWin_Sec, AccText(0), AccText(1));
   msg += HuntLine(0) + "\n" + HuntLine(1) + "\n";
   msg += StringFormat("ไม้ที่ถือ : BUY %d / SELL %d | สเปรด %.0f / %.0f จุด%s\n", buys, sells, PriceToPts(ask - bid), InpMaxSpread_Pts,
                       (g_spread_blk ? " ⛔ สเปรดกว้าง: ลบ Stop ชั่วคราว (ยอดยังจดต่อ)" : ""));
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
   if(InpHuntStartZ <= 0.0 || InpHuntEndZ >= InpHuntStartZ || InpStopDist_Pts <= 0.0 || InpSLBuffer_Pts < 0.0 || InpLot <= 0.0 ||
      InpStopModStep_Pts < 0.0 || InpStopModSec < 0 || InpVelWin_Sec < 3 || InpVelWin_Sec > VEL_CAP || InpVelMinSec < 1 || InpAccEps < 0.0 || InpAccVelMin < 0.0) {
      Print("❌ ต้องเป็น: เริ่มล่า Z > 0, จบชุด Z < เริ่มล่า Z, ระยะ Stop > 0, กันชน SL ≥ 0, Lot > 0, ระยะ / เวลาขยับ Stop ≥ 0, ฟิตความเร่ง 3-64 วิ, ตัวอย่างขั้นต่ำ ≥ 1, กันสั่น / พุ่งจริง ≥ 0");
      return(INIT_PARAMETERS_INCORRECT);
   }
   if(InpTP_Pts < 0.0 || InpHuntMaxLoss_Pts < 0.0 || InpPrevBarGap_Pts < 0.0 || InpTrailStart_Pts < 0.0 || InpTrailDist_Pts < 0.0 || InpTrailStep_Pts < 0.0 || InpTrailMaxLock_Pts < 0.0 ||
      InpMaxSpread_Pts <= 0.0 || InpSigmaFloorMult < 0.0 || InpNoTradeAfterOpen_Min < 0 || InpNoTradeBeforeClose_Min < 0 || InpCloseBeforeClose_Min < 0) {
      Print("❌ TP / หยุดชุดเมื่อขาดทุนสะสม / ราคาเลยแท่งก่อน / โล่ / สเปรด / พื้นตัวหาร / เวลาห้ามเข้าก่อน-หลังตลาด ไม่ถูกต้อง");
      return(INIT_PARAMETERS_INCORRECT);
   }
   if(AccountInfoInteger(ACCOUNT_MARGIN_MODE) != ACCOUNT_MARGIN_MODE_RETAIL_HEDGING) {
      Print("❌ EA นี้ต้องใช้บัญชีแบบ Hedging (ไม้หลายไม้ / สองทิศต้องแยกโพซิชัน)");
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
   g_prev_hi = 0.0; g_prev_lo = 0.0;
   g_spread_blk = false; g_del_retry = 0; g_last_tick_msc = 0; g_tick_local = 0; g_heavy_ms = 0;
   g_hunt_seq = 0;
   ZAccReset(g_acc);
   HuntRestore();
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
   ZAccTick(g_acc, g_zc, g_last_tick_msc, tk.bid);   // ตัวอย่างราคารายวินาที → ความเร็ว / ความเร่งของ Z
   HuntLiveSync(now, ts, g_last_tick_msc, tk.bid, tk.ask, true);
   UpdateLiveZLabel(tk.bid);
}

void OnTimer() {
   datetime now     = ServerNow();
   long     now_msc = NowMsc();
   int      ts      = GetTimeState(now);
   double   bid     = SymbolInfoDouble(_Symbol, SYMBOL_BID), ask = SymbolInfoDouble(_Symbol, SYMBOL_ASK);
   // 1. งานเทรดทุก 200 ms (แม้ไม่มี Tick): ปิดก่อนตลาดปิดสัปดาห์ / โล่ / ยอด + ซิงก์ Stop
   if(bid > 0.0 && ask > 0.0) UpdateZ(bid);
   if(ts == TS_CLOSING) CloseAllPositions();
   else if(bid > 0.0 && ask > 0.0) {
      if(ts != TS_CLOSED) ManagePositions(now_msc);
      HuntLiveSync(now, ts, now_msc, bid, ask, false);
   }
   // 2. แสดงผลทุก 1 วินาที
   if(!g_draw || GetTickCount() - g_heavy_ms < 1000) return;
   g_heavy_ms = GetTickCount();
   UpdateBarZLabels();
   ReplayStep();
   DrawHunt();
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

// ดีลเปิดของ EA → Stop ของชุดล่าถูกเกี่ยว (ยอดตอนนี้ = ยอดอ้างอิง)
void OnTradeTransaction(const MqlTradeTransaction &trans, const MqlTradeRequest &request, const MqlTradeResult &result) {
   if(trans.type != TRADE_TRANSACTION_DEAL_ADD || trans.deal == 0 || !HistoryDealSelect(trans.deal)) return;
   if(HistoryDealGetInteger(trans.deal, DEAL_MAGIC) != InpMagic || HistoryDealGetString(trans.deal, DEAL_SYMBOL) != _Symbol) return;
   if(HistoryDealGetInteger(trans.deal, DEAL_ENTRY) != DEAL_ENTRY_IN) return;
   int   s   = (HistoryDealGetInteger(trans.deal, DEAL_TYPE) == DEAL_TYPE_SELL) ? 0 : 1;
   ulong ord = (ulong)HistoryDealGetInteger(trans.deal, DEAL_ORDER);
   if(ord == 0 || (ord != g_h[s].tk && ord != g_h[s].gone)) return;
   g_last_status = FillMsg(g_h[s], s) + " @ " + DoubleToString(HistoryDealGetDouble(trans.deal, DEAL_PRICE), _Digits);
   Print(g_last_status);
   HuntFilled(g_h[s], s, SymbolInfoDouble(_Symbol, SYMBOL_BID), SymbolInfoDouble(_Symbol, SYMBOL_ASK));
}
//+------------------------------------------------------------------+

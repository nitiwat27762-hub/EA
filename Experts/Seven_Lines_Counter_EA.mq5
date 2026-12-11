//+------------------------------------------------------------------+
//|                                       Seven_Lines_Counter_EA.mq5 |
//|      Z Rung-Ladder Stop EA for XAUUSD (v18.40)                   |
//+------------------------------------------------------------------+
//
// 🎯 นิยามระบบ (v18.40 — ระบบสวน 2 ระบบ REG (Z_reg) / SMA (Z_SMA): Stop ขั้นบันไดทุก 0.1 Z + ขั้นย่อยเสมือน (SL ≤ 3,000) + กรองแท่ง ≥ 10,000 ไล่หลังยอด 500, SL = ขั้นถัดไป, ตัดจบตอนเปิดแท่งใหม่, Lot +0.01 ต่อไม้ที่โดน SL | ระบบตามน้ำ 2 ระบบ TR-REG / TR-SMA: Stop ที่ Z ±2.0 SL เปิดแท่ง ออกเมื่อแท่งสวนทิศ + โล่กำไร) ประวัติทุกเวอร์ชันอยู่ใน README.md
// 📏 หน่วย "จุด" ทุก input = จุดของราคาทศนิยม 3 ตำแหน่ง (0.001) → 1,000 จุด = 1.000 $ (โบรก 2 ตำแหน่ง แปลงให้อัตโนมัติ)
//  ล่ายอดเขา / ก้นเหวเมื่อ Z สุดขั้ว: ทุกขั้น Z วาง Stop สวนกลับ → ยอดยังไปต่อ = ชน SL ที่ขั้นถัดไป (นับไม้เสีย)
//  แล้วขั้นถัดไปวาง Stop ใหม่ วนจนกว่าจะเจอยอดจริง (Stop ถูกเกี่ยวแล้วราคาไม่กลับไปถึงขั้นถัดไป)
//
// 📐 Z-Score (TF ของ Z, 20 แท่ง, รวมแท่งปัจจุบันที่ราคา Bid)
//  • Z_reg = (ราคา − เส้นถดถอยเชิงเส้น) / max(StdDev รอบเส้นถดถอย, 0.5 × StdDev ของส่วนต่างราคาต่อแท่ง)
//  • Z_SMA = (ราคา − SMA20) / StdDev20
//  • F (Z_float) = (ราคาเปิดแท่ง − SMA ตอนเปิดแท่ง) ÷ SD20 — แสดงผลอย่างเดียว
//
// 🔀 2 ระบบเทรดทำงานพร้อมกันแบบอิสระ (v18.20) — กติกาเหมือนกันทุกอย่าง ต่างกันแค่ Z ที่ใช้
//  • ระบบ REG: เริ่ม / ขั้นบันได / จบชุด ดู Z_reg อย่างเดียว | Magic = InpMagic | คอมเมนต์ "R-"
//  • ระบบ SMA: เริ่ม / ขั้นบันได / จบชุด ดู Z_SMA อย่างเดียว | Magic = InpMagic + 1 | คอมเมนต์ "M-"
//  • แต่ละระบบมีชุดล่าฝั่งบน + ฝั่งล่างของตัวเอง (รวม 4 ชุด, Stop รอพร้อมกันได้สูงสุด 4 ใบ) | นับไม้เสีย / หยุดชุด / เลขชุด แยกต่อระบบ
//  • สีบนกราฟแยกตามระบบ + ฝั่ง (ลูกศร / ป้ายไม้ / เส้นยอด-Stop-SL) | เส้นเข้า→ออก: REG ประ (dash) / SMA จุด (dot)
//
// 🪜 ชุดล่าขั้นบันได (ต่อระบบ แยกฝั่ง: บน = SELL ที่ยอดเขา / ล่าง = BUY ที่ก้นเหว)
//  • เริ่มชุด: Z ของระบบ (ทิศของฝั่ง) ≥ 2.5 = ขั้นแรก (Z 2.5)
//  • ขั้นบันได: Z 2.5 / 2.6 / 2.7 / … (ทุก 0.1) — Bid แตะขั้นใหม่ (Z ของระบบ) = ขั้นทำงาน
//    - ขั้นต้องห่างกันอย่างน้อย 500 จุด (0.1 Z ได้น้อยกว่านี้ → ใช้ 500)
//    - ขั้นใหม่ (รวมขั้นย่อย) ต้องเป็นยอดใหม่ของชุด: Bid เลยยอดสูงสุด (ฝั่งล่าง = ต่ำสุด) ตั้งแต่เริ่มชุด ทุกแท่ง → Stop ใหม่สูงกว่า Stop เดิมเสมอ
//    - ขั้นย่อยเสมือน (v18.30, เปิด-ปิดได้): ความเสี่ยงตอนแตะขั้น (SL − Stop = ระยะขั้น + 600) เกิน 3,000 → แบ่งระยะไปขั้น Z ถัดไป
//      เป็นช่วงเท่าๆ กันช่วงละ ≤ 2,400 → จุดแบ่ง = ขั้นย่อย (Z 3.8·2, 3.8·3 …) ทำงานเหมือนขั้นจริง (Stop ใหม่ / SL ไม้ก่อน = ขั้นย่อย + 100)
//    - ราคาของขั้นถัดไปคำนวณตอนแตะขั้นแล้วล็อกไว้ (ขึ้นแท่งใหม่ไม่ขยับ) | ราคาเลยราคาที่ล็อกไว้ = นับเป็นขั้นถัดไปด้วย
//    - นับขั้นเป็นค่า Z: ขั้นที่ใช้แล้วไม่ใช้ซ้ำ ขั้นถัดไปต้องสูงกว่าขั้นสูงสุดที่เคยแตะในชุดเสมอ
//  • ในขั้น: Sell Stop = Bid สูงสุดตั้งแต่แตะขั้น − 500 (ไล่ตามยอดใหม่ภายในขั้น) | SL = ราคาขั้นถัดไป + 100 | ไม่มี TP
//    - Buy กลับด้าน: Buy Stop = Ask ต่ำสุดตั้งแต่แตะขั้น + 500 | SL = ราคาขั้นถัดไป − 100
//    - Stop เลื่อนเมื่อยอดเลื่อน ≥ 50 จุด ไม่ถี่กว่า 1 ครั้ง / วินาที
//  • ขั้นละไม่เกิน 1 ไม้: ถูกเกี่ยวแล้วรอขั้นถัดไป | ถึงขั้นถัดไปโดย Stop ยังไม่ถูกเกี่ยว = ย้าย Stop ขึ้นขั้นใหม่ (ไม่นับเป็นไม้เสีย)
//  • ไม้ปิดขาดทุน (ชน SL หรือตัดจบตามเวลาแล้วขาดทุน) = นับไม้เสียของชุด | หยุดชุดเมื่อเสียครบ N ไม้ / ขาดทุนสะสม ≥ X (0 = ไม่จำกัด)
//  • จบชุดล่า: Z ของระบบกลับมา ≤ 1.0 → ลบ Stop ที่รอ + ล้างขั้น / ไม้เสีย (ไม้ที่ถืออยู่ถือต่อจนชน SL / ครบเวลา)
//  • Lot 0.01 ทุกไม้ | สเปรดเกิน 400 → ลบ Stop ชั่วคราว (ยอดยังจดต่อ, วางคืนเมื่อสเปรด ≤ 80%)
//  • ช่วงห้ามเข้าหลังตลาดเปิด / ก่อนตลาดปิดสัปดาห์ / 60 วินาทีก่อนตลาดพัก (รายวัน) / ระหว่างตลาดพัก → ไม่มี Stop
//  • กรองแท่ง (v18.30): แท่ง M15 ที่กำลังวิ่งกว้าง (High − Low) < 10,000 จุด → งดวาง Stop (ขั้น / ยอดยังนับต่อ) ถึงเกณฑ์แล้วผ่านทั้งแท่ง
//  • งดวาง Stop 30 วินาทีสุดท้ายของแท่ง M15 (v18.40, ทุกระบบ)
//  • Lot เพิ่ม (v18.40): ไม้ขั้นปกติ (ไม่ใช่ขั้นย่อย) ที่ชน SL → ไม้ถัดไปของชุด +0.01 lot (สูงสุด 0.10) | ไม้ปิดกำไร / จบชุด → กลับ 0.01
//    - ไม้จากขั้นย่อยใช้ Lot สะสมเดิม แต่ชน SL ไม่นับเพิ่ม | ไม้ที่ตัดจบตามเวลาแล้วขาดทุนไม่นับเพิ่ม
//
// 🌊 ระบบตามน้ำ (v18.40, 2 ระบบอิสระ: TR-REG ใช้ Z_reg Magic +2 คอมเมนต์ "TR-" / TR-SMA ใช้ Z_SMA Magic +3 คอมเมนต์ "TS-")
//  • ทุกแท่ง M15: Buy Stop ที่ราคาที่ทำให้ Z = +2.0 / Sell Stop ที่ Z = −2.0 (ราคาคงที่ทั้งแท่ง) | SL = ราคาเปิดแท่งที่เข้า | Lot 0.01
//  • ฝั่งละ 1 ไม้ต่อแท่ง + ไม่วางขณะถือไม้ฝั่งเดียวกันของระบบ | ราคาเปิดแท่งเลยระดับแล้ว / ระยะ SL < 300 → งดแท่งนั้น
//  • ออก: แท่งถัดจากแท่งที่เข้า (แท่งไหนก็ได้) ปิดสวนทิศ (Buy: ปิด < เปิด / Sell: ปิด > เปิด) → ปิดตอนเปิดแท่งใหม่ | doji ถือต่อ
//  • โล่กำไร: กำไรสูงสุดถึง 5,000 → SL ล็อก +1,000 | ถึง 10,000 → SL ล็อก +3,000 (ไม่ถอยกลับ)
//  • ใช้ตัวกรองเวลา / สเปรด / ตลาดพัก / 30 วิท้ายแท่ง (ไม่ใช้กรองแท่ง 10,000) | ตัดก่อนตลาดพัก / ปิดสัปดาห์เหมือนระบบสวน
//
// ⏱️ ตัดจบไม้ระบบสวนตามเวลา (ทุกไม้ กำไรหรือขาดทุน, ไม่มีโล่ / TP / เป้าทุนคืน)
//  • v18.40: ปิดทันทีตอนเปิดแท่ง M15 ใหม่ถัดจากแท่งที่เข้า (InpExitBars = 0) เช่น เข้า 10:07 (แท่ง 10:00) → ปิด 10:15 | ตั้ง N = จบแท่งที่ N หลังแท่งเข้า
//  • ตลาดพัก (รายวัน, หาจาก Session ของโบรก) มาก่อนเวลานั้น → ปิด 60 วินาทีก่อนตลาดพัก
//  • ปิดทุกไม้ + ลบออเดอร์ 30 นาทีก่อนตลาดปิดสัปดาห์ (เหมือนเดิม)
//  • ป้ายไม้จำลองบนกราฟ: ข้อความเฉพาะไม้สุดท้ายของแท่ง M15 นั้น + สรุป (แท่งนี้ N ไม้ รวม $x) | ลูกศร / เส้นของทุกไม้ยังอยู่ (ชี้ดูรายละเอียด)
//
// 🧪 Tick Replay: จำลองระบบเดียวกันจาก tick จริงย้อนหลัง → สถิติชุดล่า / ไม้ต่อชุด / เสียติดกันสูงสุด + CSV
//
// ⏱️ ความถี่: ทุก tick = Z สด / ยอด / ตัดจบตามเวลา / ซิงก์ Stop | ทุก 200 ms (Timer) = เหมือนกัน + ปิดสัปดาห์ | ทุก 1 วินาที = แสดงผล + Tick Replay
//
#property copyright   "Commander's Quant System"
#property version     "18.40"
#property description "ระบบสวน 2 ระบบ (Z_reg / Z_SMA) Stop ขั้นบันได Z ทุก 0.1 (ขั้นย่อยเมื่อ SL > 3,000, แท่ง ≥ 10,000) ตัดจบตอนเปิดแท่งใหม่ + Lot เพิ่มเมื่อโดน SL | ระบบตามน้ำ 2 ระบบ Stop ที่ Z ±2.0 SL เปิดแท่ง ออกเมื่อแท่งสวนทิศ + โล่กำไร สำหรับ XAUUSD (บัญชี Hedging)"

#include <Trade\Trade.mqh>

//====================================================================
// 🎛️ INPUT PARAMETERS
//====================================================================
input group "=== 1. Z-Score ==="
input ENUM_TIMEFRAMES InpZ_Timeframe       = PERIOD_M15; // Timeframe ที่ใช้คำนวณ Z
input int             InpZ_Period          = 20;         // จำนวนแท่งของ SMA / StdDev
input double          InpSigmaFloorMult    = 0.50;       // ตัวหาร Z_reg ต้องไม่น้อยกว่า ค่านี้ × StdDev ของการเปลี่ยนแปลงราคาต่อแท่ง

input group "=== 2. Stop ขั้นบันได Z (ล่ายอดเขา / ก้นเหว) — 2 ระบบ ==="
input bool            InpUseReg            = true;       // ระบบ REG: Stop ขั้นบันไดตาม Z_reg (Magic = InpMagic)
input bool            InpUseSma            = true;       // ระบบ SMA: Stop ขั้นบันไดตาม Z_SMA (Magic = InpMagic + 1)
input double          InpHuntStartZ        = 2.50;       // เริ่มล่า + ขั้นแรก เมื่อ Z ของระบบ (ทิศของฝั่ง) ถึงค่านี้
input double          InpHuntEndZ          = 1.00;       // จบชุดล่าเมื่อ Z ของระบบกลับมา ≤ ค่านี้ (ลบ Stop + ล้างขั้น / ไม้เสีย)
input double          InpRungStep_Z        = 0.10;       // ขั้นบันไดห่างกันกี่ Z (ขั้นถัดไป = SL ของไม้ในขั้นนี้)
input double          InpRungMinGap_Pts    = 500.0;      // ขั้นต้องห่างกันอย่างน้อยกี่จุด (ขั้น Z ได้น้อยกว่านี้ → ใช้ค่านี้)
input bool            InpSubRung           = true;       // ขั้นย่อยเสมือน: เปิด / ปิด (ปิด = ขั้นบันได Z ปกติ)
input double          InpMaxRisk_Pts       = 3000.0;     // ขั้นย่อย: ความเสี่ยงต่อไม้ (SL − Stop ตอนแตะขั้น) เกินนี้ → แบ่งระยะไปขั้น Z ถัดไปเป็นขั้นย่อยเท่าๆ กัน (0 = ปิด)
input double          InpMinBarRange_Pts   = 10000.0;    // วาง Stop ได้เมื่อแท่ง (TF ของ Z) ที่กำลังวิ่งกว้าง High − Low ≥ กี่จุด (0 = ไม่กรอง)
input double          InpStopDist_Pts      = 500.0;      // Stop ห่างจากยอดในขั้นกี่จุด (ไล่ตามยอดใหม่ภายในขั้น, ราคาหันกลับเท่านี้ = เข้า)
input double          InpSLBuffer_Pts      = 100.0;      // SL = ราคาขั้นถัดไป + ค่านี้ (Sell, Buy กลับด้าน) — เผื่อสเปรด ให้ Bid แตะขั้นถัดไปก่อน SL ชน
input double          InpLot               = 0.01;       // Lot เริ่มต้นของชุดล่า (ระบบสวน)
input double          InpLotStep           = 0.01;       // Lot เพิ่มต่อไม้ขั้นปกติที่ชน SL (ไม้กำไร / จบชุด → กลับค่าเริ่มต้น, 0 = ไม่เพิ่ม)
input double          InpLotMax            = 0.10;       // Lot สูงสุดของระบบสวน (0 = ไม่จำกัด)
input double          InpStopModStep_Pts   = 50.0;       // ขยับ Stop บนโบรกเมื่อราคาที่ควรเป็นเลื่อน ≥ กี่จุด
input int             InpStopModSec        = 1;          // ขยับ Stop แต่ละใบไม่ถี่กว่าทุกกี่วินาที
input double          InpSlippage_Pts      = 300.0;      // Slippage สูงสุดตอนส่งคำสั่ง (จุด)
input long            InpMagic             = 880100;     // Magic Number ของระบบ REG (SMA = +1, TR-REG = +2, TR-SMA = +3)
input string          InpOrderComment      = "7L-CNT";   // คอมเมนต์ออเดอร์ (ต่อท้ายด้วย R- / M- / TR- / TS- + S / B + เลขชุดล่า-ไม้ที่)
input int             InpNoStopBarEnd_Sec  = 30;         // งดวาง Stop (ทุกระบบ) ช่วงกี่วินาทีสุดท้ายของแท่ง (TF ของ Z) (0 = ไม่งด)

input group "=== 2b. ระบบตามน้ำ (Stop ตาม Z ±2.0) ==="
input bool            InpUseTrReg          = true;       // ระบบ TR-REG: ตามน้ำด้วย Z_reg (Magic = InpMagic + 2)
input bool            InpUseTrSma          = true;       // ระบบ TR-SMA: ตามน้ำด้วย Z_SMA (Magic = InpMagic + 3)
input double          InpTrZ               = 2.0;        // Buy Stop ที่ราคาที่ Z = +ค่านี้ / Sell Stop ที่ Z = −ค่านี้ (ฝั่งละ 1 ไม้ต่อแท่ง)
input double          InpTrMinSL_Pts       = 300.0;      // ระยะ Stop → SL (ราคาเปิดแท่ง) น้อยกว่านี้ = งดแท่งนั้น (จุด)
input double          InpTrLot             = 0.01;       // Lot ระบบตามน้ำ (คงที่)
input double          InpTrShield1_Trig    = 5000.0;     // โล่ 1: กำไรสูงสุดถึงกี่จุด (0 = ปิด)
input double          InpTrShield1_Lock    = 1000.0;     // โล่ 1: เลื่อน SL ล็อกกำไรกี่จุด
input double          InpTrShield2_Trig    = 10000.0;    // โล่ 2: กำไรสูงสุดถึงกี่จุด (0 = ปิด)
input double          InpTrShield2_Lock    = 3000.0;     // โล่ 2: เลื่อน SL ล็อกกำไรกี่จุด

input group "=== 3. ระบบสวน: ตัดจบไม้ตามเวลา (ไม่มี TP / โล่) + หยุดชุด ==="
input ENUM_TIMEFRAMES InpExit_Timeframe    = PERIOD_M15; // TF ที่นับแท่งตัดจบ (+ จัดกลุ่มป้ายไม้บนกราฟ, ใช้ได้ถึง D1)
input int             InpExitBars          = 0;          // ตัดจบเมื่อจบแท่งที่ N หลังแท่งที่เข้า (0 = ตอนเปิดแท่งใหม่: เข้า 10:07 → ปิด 10:15 | 2 → 10:45)
input int             InpExitBeforeBreak_Sec = 60;       // ตลาดพักมาก่อนครบเวลา → ตัดจบก่อนพักกี่วินาที (ช่วงนี้ไม่มี Stop ด้วย)
input double          InpHuntMaxLoss_Pts   = 0.0;        // หยุดชุดล่า (ไม่วาง Stop ต่อจนจบชุด) เมื่อขาดทุนสะสมของชุด ≥ กี่จุด (0 = ไม่จำกัด)
input int             InpHuntMaxLosses     = 0;          // หยุดชุดล่า (ไม่วาง Stop ต่อจนจบชุด) เมื่อเสีย (ปิดขาดทุน) ครบกี่ไม้ (0 = ไม่จำกัด)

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
input bool            InpShowLevels        = true;       // แสดงเส้นยอด / ขั้นถัดไป / Stop / SL ของชุดล่า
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
input color           InpClrRegSell        = clrViolet;         // ระบบ REG: SELL (ลูกศร / ป้ายไม้ / เส้นยอด-Stop-SL)
input color           InpClrRegBuy         = clrPaleGreen;      // ระบบ REG: BUY
input color           InpClrSmaSell        = clrOrange;         // ระบบ SMA: SELL
input color           InpClrSmaBuy         = clrAqua;           // ระบบ SMA: BUY
input color           InpClrTrRegSell      = clrDeepPink;       // ระบบ TR-REG: SELL
input color           InpClrTrRegBuy       = clrGold;           // ระบบ TR-REG: BUY
input color           InpClrTrSmaSell      = clrRed;            // ระบบ TR-SMA: SELL
input color           InpClrTrSmaBuy       = clrDodgerBlue;     // ระบบ TR-SMA: BUY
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
const long   RUN_GAP_SEC    = 120;         // ช่องว่าง session ไม่เกินนี้ = ต่อกัน | เกิน = ตลาดพัก (ตัดจบไม้ก่อนพัก)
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
   bool     armed;        // ขั้นปัจจุบันยังไม่มีไม้ถูกเกี่ยว → ต้องมี Stop ไล่หลังยอดในขั้น
   int      id;           // เลขชุดล่า
   int      fills;        // ไม้ที่ถูกเกี่ยวในชุดนี้
   int      losses;       // ไม้ของชุดนี้ที่ปิดขาดทุน (ชน SL ที่ขั้นถัดไป)
   datetime start;
   int      sys;          // ระบบของชุด (0 = REG ใช้ Z_reg / 1 = SMA ใช้ Z_SMA)
   int      rung;         // ขั้นปัจจุบัน (0 = InpHuntStartZ, 1 = + InpRungStep_Z, … / −1 = ยังไม่แตะ)
   double   rpx;          // Bid ตอนแตะขั้นปัจจุบัน
   double   npx;          // ราคาขั้นถัดไป (ขั้นย่อยถัดไป หรือขั้น Z ถัดไปจริง, ล็อกไว้) → SL = ราคานี้ ± กันชน
   double   zpx;          // ราคาขั้น Z ถัดไปจริง (คำนวณตอนแตะขั้น Z แล้วล็อก, ห่างราคาแตะ ≥ InpRungMinGap_Pts)
   double   base;         // Bid ตอนแตะขั้น Z ปัจจุบัน (จุดเริ่มแบ่งขั้นย่อย)
   double   sstep;        // ระยะขั้นย่อย (0 = ขั้นนี้ไม่มีขั้นย่อย)
   int      sub;          // ขั้นย่อยปัจจุบัน (1 = ขั้น Z เอง, 2.. = ขั้นย่อย)
   int      subn;         // จำนวนช่วงที่แบ่งระยะไปขั้น Z ถัดไป (1 = ไม่มีขั้นย่อย)
   double   top;          // ยอดของชุด (Sell: Bid สูงสุด / Buy: Bid ต่ำสุด ตั้งแต่เริ่มชุด ทุกแท่ง) → ขั้นใหม่ต้องเลยยอดนี้
   double   e;            // ยอดในขั้น (Sell: Bid สูงสุด / Buy: Ask ต่ำสุด ตั้งแต่แตะขั้น)
   ulong    tk;           // Stop ที่วางอยู่ (EA จริง, 0 = ไม่มี)
   ulong    gone;         // Stop ที่หายไปโดยยังยืนยันไม่ได้ว่าถูกเกี่ยว (EA จริง)
   bool     on;           // มี Stop ที่วางอยู่ (Tick Replay)
   double   op, osl, otp; // ราคา / SL / TP ของ Stop ที่วางอยู่
   long     next_mod;     // ขยับได้อีกหลังเวลานี้ (msc)
   long     next_try;     // วาง / ขยับไม่สำเร็จ → ลองใหม่หลังเวลานี้ (msc, EA จริง)
   double   net;          // กำไร / ขาดทุนสุทธิของไม้ที่ปิดแล้วในชุดล่านี้ (ราคา, ไม่รวมไม้ที่ยังถือ)
   bool     halt;         // เสียครบ InpHuntMaxLosses ไม้ / ขาดทุนสะสมถึง InpHuntMaxLoss_Pts → หยุดวาง Stop จนจบชุด
   int      lotn;         // ไม้ขั้นปกติที่ชน SL นับตั้งแต่ไม้กำไรล่าสุด / เริ่มชุด → Lot = InpLot + lotn × InpLotStep
   double   olot;         // Lot ของ Stop ที่วางอยู่ (EA จริง) — Lot ที่ควรเป็นเปลี่ยน → ลบแล้ววางใหม่
};

// ระบบตามน้ำของฝั่งหนึ่ง (index = ระบบตามน้ำ × 2 + ฝั่ง: 0 TR-REG SELL / 1 TR-REG BUY / 2 TR-SMA SELL / 3 TR-SMA BUY) — ใช้ร่วมกันทั้ง EA จริงและ Tick Replay
struct Trend {
   datetime bar;          // แท่ง (TF ของ Z) ที่คำนวณระดับ
   double   lvl;          // ราคาที่ Z = ±InpTrZ ของแท่งนี้ (Stop) | 0 = หาไม่ได้
   double   bop;          // ราคาเปิดแท่ง (SL)
   bool     skip;         // งดแท่งนี้ (ราคาเปิดเลยระดับแล้ว / ระยะ SL < InpTrMinSL_Pts / หาระดับไม่ได้)
   bool     done;         // แท่งนี้เข้าไม้แล้ว
   int      seq;          // จำนวนไม้ที่เข้าแล้ว
   ulong    tk;           // Stop ที่วางอยู่ (EA จริง)
   ulong    gone;         // Stop ที่หายไปโดยยังยืนยันไม่ได้ว่าถูกเกี่ยว (EA จริง)
   bool     on;           // มี Stop ที่วางอยู่ (Tick Replay)
   double   op, osl;      // ราคา / SL ของ Stop ที่วางอยู่
   long     next_try;     // วาง / ขยับไม่สำเร็จ → ลองใหม่หลังเวลานี้ (msc, EA จริง)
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

// --- ชุดล่า + Stop (EA จริง) ---
Hunt      g_h[4];                   // ชุดล่า index = ระบบ × 2 + ฝั่ง (0 REG SELL / 1 REG BUY / 2 SMA SELL / 3 SMA BUY)
int       g_hunt_seq[2]  = {0, 0};  // เลขชุดล่าล่าสุดของแต่ละระบบ
Trend     g_t[4];                   // ระบบตามน้ำ (index = ระบบตามน้ำ × 2 + ฝั่ง)
bool      g_spread_blk   = false; // สเปรดกว้าง → ลบ Stop ชั่วคราว
datetime  g_del_retry    = 0;
long      g_last_tick_msc = 0;
uint      g_tick_local   = 0;
uint      g_heavy_ms     = 0;
string    g_last_status  = "เริ่มทำงาน";

// สถานะต่อไม้จริง (กำไรสูงสุด / เวลาตัดจบ) — สร้างเมื่อเห็นไม้ครั้งแรก, ลบเมื่อไม้ปิด
struct PosMon {
   ulong  tk;
   long   open_msc;
   double mfe;            // กำไรสูงสุด (ราคา)
   long   mfe_msc;
   datetime deadline;     // เวลาตัดจบ (จบแท่งที่ N หลังแท่งที่เข้า / ก่อนตลาดพัก)
   int    fails;          // ตัดจบไม่สำเร็จกี่ครั้ง (ลดข้อความซ้ำ)
   long   next_try;
   long   pid;            // POSITION_IDENTIFIER (หาดีลปิดในประวัติ)
   int    side;           // 0 = SELL / 1 = BUY
   int    sys;            // ระบบ (0 = REG / 1 = SMA, จาก Magic)
   int    hunt;           // เลขชุดล่า (ของระบบ) ที่ไม้นี้สังกัด (0 = ไม่รู้ เช่นไม้ที่ค้างจากก่อนรีสตาร์ท)
   double open;           // ราคาเข้า
   long   gone_msc;       // เห็นว่าไม้ปิดแล้วตอนไหน (0 = ยังถือ) — รอดีลปิดในประวัติไม่เกิน 30 วิ
   int    sub;            // ขั้นย่อยตอนเข้า (ระบบสวน, 1 = ขั้นปกติ) → ชน SL นับ Lot เพิ่มเฉพาะขั้นปกติ
   datetime tbar;         // ตามน้ำ: แท่ง (TF ของ Z) ที่เข้า
   datetime chk;          // ตามน้ำ: แท่งปิดล่าสุดที่ตรวจแท่งสวนแล้ว
   bool   xit;            // ตามน้ำ: เจอแท่งสวนทิศแล้ว → ปิด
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
WeekBlock g_runs[];                 // ช่วงเปิดต่อเนื่องจริง (ไม่รวมช่องว่าง > RUN_GAP_SEC) → เวลาตลาดพัก
int       g_run_count    = 0;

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

// ระบบ: 0 = REG (InpMagic) / 1 = SMA (+1) — สวน | 2 = TR-REG (+2) / 3 = TR-SMA (+3) — ตามน้ำ
string SysTxt(int sys)   { return (sys == 0) ? "REG" : (sys == 1) ? "SMA" : (sys == 2) ? "TR-REG" : "TR-SMA"; }
string SysZTxt(int sys)  { return (sys % 2 == 0) ? "Z_reg" : "Z_SMA"; }
bool   SysOn(int sys)    { return (sys == 0) ? InpUseReg : (sys == 1) ? InpUseSma : (sys == 2) ? InpUseTrReg : InpUseTrSma; }
long   SysMagic(int sys) { return InpMagic + sys; }
int    MagicSys(long m)  { long d = m - InpMagic; return (d >= 1 && d <= 3) ? (int)d : 0; }
bool   OurMagic(long m)  { return (m >= InpMagic && m <= InpMagic + 3); }
bool   IsTrend(int sys)  { return (sys >= 2); }
color  SysColor(int sys, int side) {
   if(sys == 0) return (side == 0) ? InpClrRegSell : InpClrRegBuy;
   if(sys == 1) return (side == 0) ? InpClrSmaSell : InpClrSmaBuy;
   if(sys == 2) return (side == 0) ? InpClrTrRegSell : InpClrTrRegBuy;
   return (side == 0) ? InpClrTrSmaSell : InpClrTrSmaBuy;
}

bool IsOurPosition() {
   return (OurMagic(PositionGetInteger(POSITION_MAGIC)) &&
           PositionGetString(POSITION_SYMBOL) == _Symbol);
}

// จำนวนไม้ที่ถือ แยกตามระบบ + ฝั่ง (index = ระบบ × 2 + ฝั่ง, 0-3 สวน / 4-7 ตามน้ำ)
void CountPositions(int &c[]) {
   ArrayResize(c, 8);
   ArrayInitialize(c, 0);
   for(int i = PositionsTotal() - 1; i >= 0; i--) {
      ulong ticket = PositionGetTicket(i);
      if(ticket == 0 || !IsOurPosition()) continue;
      c[MagicSys(PositionGetInteger(POSITION_MAGIC)) * 2 + ((PositionGetInteger(POSITION_TYPE) == POSITION_TYPE_BUY) ? 1 : 0)]++;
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

// Z ของระบบ sys (0 = Z_reg / 1 = Z_SMA) ที่ราคา price ของแท่งปัจจุบัน
bool ZSysAt(const ZCache &zc, int sys, double price, double &z) {
   double zr, zs, fit, sig, mn, ssd;
   bool   fl;
   if(!ZAtPrice(zc, price, zr, zs, fit, sig, fl, mn, ssd)) return false;
   z = (sys == 0) ? zr : zs;
   return true;
}

// ราคาที่ทำให้ Z ของระบบ sys (ทิศของฝั่ง) = target ในแท่งปัจจุบัน — ขยายช่วงจากค่าเฉลี่ยทีละเท่าตัว แล้วแบ่งครึ่ง (bisection, จาก v16)
bool LevelPrice(const ZCache &zc, int sys, int side, double target, double &price) {
   if(!zc.ok) return false;
   double m1   = InpZ_Period - 1.0;
   double mean = zc.ref + zc.sY / m1;
   double var  = zc.sYY / m1 - (zc.sY / m1) * (zc.sY / m1);
   double step = (var > 0.0) ? MathSqrt(var) : PtsToPrice(1000.0);
   double g    = (side == 0) ? 1.0 : -1.0;
   double lo = mean, hi = mean, z;
   bool   found = false;
   for(int k = 0; k < 12; k++) {   // 1, 2, 4 … SD — หยุดเมื่อเกิน 400 SD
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

//====================================================================
// 🎯 ชุดล่า: Stop ไล่หลังยอด (ใช้ร่วมกันทั้ง EA จริงและ Tick Replay)
//====================================================================
int    SideG(int side)   { return (side == 0) ? 1 : -1; }    // ทิศของยอด: ฝั่งบน = ขึ้น
int    SideDir(int side) { return (side == 0) ? -1 : 1; }    // ทิศของไม้: ฝั่งบน = SELL
string SideTxt(int side) { return (side == 0) ? "SELL" : "BUY"; }

void HuntClear(Hunt &H) {
   H.active = false; H.armed = false; H.id = 0; H.fills = 0; H.losses = 0; H.start = 0;
   H.sys = 0; H.rung = -1; H.rpx = 0.0; H.npx = 0.0; H.e = 0.0;
   H.zpx = 0.0; H.base = 0.0; H.sstep = 0.0; H.sub = 1; H.subn = 1; H.top = 0.0;
   H.tk = 0; H.gone = 0; H.on = false; H.op = 0.0; H.osl = 0.0; H.otp = 0.0; H.next_mod = 0; H.next_try = 0;
   H.net = 0.0; H.halt = false; H.lotn = 0; H.olot = 0.0;
}

// ค่า Z ของขั้น r
double RungZ(int r) { return InpHuntStartZ + r * InpRungStep_Z; }

// ชื่อขั้นปัจจุบัน / ขั้นถัดไป เช่น "3.8" / "3.8·2" (ขั้นย่อยที่ 2 ของขั้น Z 3.8)
string RungTxt(const Hunt &H) { return DoubleToString(RungZ(H.rung), 1) + ((H.sub > 1) ? "·" + IntegerToString(H.sub) : ""); }
string NextTxt(const Hunt &H) { return (H.sub < H.subn) ? DoubleToString(RungZ(H.rung), 1) + "·" + IntegerToString(H.sub + 1) : DoubleToString(RungZ(H.rung + 1), 1); }

// ระยะขั้นย่อยสูงสุด (ราคา) = ความเสี่ยงสูงสุด − ระยะ Stop − กันชน SL (ไม่ต่ำกว่าระยะขั้นขั้นต่ำ) | 0 = ปิดขั้นย่อย
double SubGap() {
   if(!InpSubRung || InpMaxRisk_Pts <= 0.0) return 0.0;
   return MathMax(PtsToPrice(InpMaxRisk_Pts - InpStopDist_Pts - InpSLBuffer_Pts), MathMax(PtsToPrice(InpRungMinGap_Pts), _Point));
}

// แท่ง (TF ของ Z) ที่กำลังวิ่งกว้างพอให้วาง Stop ไหม (High − Low ของ Bid ≥ InpMinBarRange_Pts)
bool BarRangeOK(double hi, double lo) {
   if(InpMinBarRange_Pts <= 0.0) return true;
   return (hi > 0.0 && lo > 0.0 && hi - lo >= PtsToPrice(InpMinBarRange_Pts) - _Point * 0.5);
}

// ไม้ของชุดล่านี้ปิด (diff = กำไรเป็นราคา) → สะสมสุทธิ + นับไม้เสีย + Lot เพิ่ม / กลับค่าเริ่มต้น → ถึงเกณฑ์ = หยุดชุด
void HuntAddPnl(Hunt &H, double diff, bool sl_hit, int sub) {
   H.net += diff;
   if(diff < 0.0) H.losses++;
   if(diff > 0.0) H.lotn = 0;                                    // ไม้กำไร → Lot กลับค่าเริ่มต้น
   else if(sl_hit && sub <= 1 && InpLotStep > 0.0) H.lotn++;      // ไม้ขั้นปกติชน SL → Lot ไม้ถัดไป + InpLotStep
   if(InpHuntMaxLoss_Pts > 0.0 && -H.net >= PtsToPrice(InpHuntMaxLoss_Pts) - _Point * 0.5) H.halt = true;
   if(InpHuntMaxLosses > 0 && H.losses >= InpHuntMaxLosses) H.halt = true;
}

// Lot ของไม้ถัดไปของชุด = InpLot + ไม้ขั้นปกติที่ชน SL × InpLotStep (ไม่เกิน InpLotMax)
double HuntLot(const Hunt &H) {
   double lot = InpLot + H.lotn * InpLotStep;
   if(InpLotMax > 0.0 && lot > InpLotMax) lot = MathMax(InpLotMax, InpLot);
   return NormalizeLot(lot);
}

// ราคา Stop / SL ที่ควรเป็นตอนนี้: Stop = ยอดในขั้น ∓ ระยะ Stop | SL = ราคาขั้นถัดไป ± กันชน
double HuntStopPx(const Hunt &H, int side) { return H.e   - SideG(side) * PtsToPrice(InpStopDist_Pts); }
double HuntSLPx(const Hunt &H, int side)   { return H.npx + SideG(side) * PtsToPrice(InpSLBuffer_Pts); }

string HuntComment(const Hunt &H, int side) { return StringFormat("%s %s-%s%d-%d", InpOrderComment, (H.sys == 0 ? "R" : "M"), (side == 0 ? "S" : "B"), H.id, H.fills + 1); }

// อัปเดตชุดล่าของระบบ sys (0 = Z_reg / 1 = Z_SMA) ด้วยราคา + Z ของ tick: เริ่ม / จบชุด → จดยอดในขั้น → แตะขั้นใหม่ = ขั้นทำงาน (armed, ยอดเริ่มใหม่, ล็อกราคาขั้นถัดไป)
//   ต้องเป็นยอดใหม่ของชุดก่อน → ขั้นใหม่ = Z ของระบบถึงขั้นที่สูงกว่า (และห่างขั้นเดิม ≥ InpRungMinGap_Pts) หรือ Bid เลยราคาขั้น Z ถัดไปที่ล็อกไว้ | ขั้นย่อย = Bid เลยจุดแบ่งถัดไป
void HuntUpdate(Hunt &H, int sys, int side, double zr, double zs, double bid, double ask, datetime t, int &seq, const ZCache &zc) {
   int    g  = SideG(side);
   double zd = g * ((sys == 0) ? zr : zs);
   double pe = (side == 0) ? bid : ask;
   if(!H.active) {
      if(zd < InpHuntStartZ) return;
      H.active = true; H.armed = false; H.id = ++seq; H.fills = 0; H.losses = 0; H.start = t;
      H.sys = sys; H.rung = -1; H.rpx = 0.0; H.npx = 0.0; H.e = pe; H.net = 0.0; H.halt = false;
      H.zpx = 0.0; H.base = 0.0; H.sstep = 0.0; H.sub = 1; H.subn = 1; H.top = bid; H.lotn = 0;
   }
   else if(zd <= InpHuntEndZ) { H.active = false; H.armed = false; H.rung = -1; H.losses = 0; H.net = 0.0; H.halt = false; H.lotn = 0; return; }
   if(g * pe > g * H.e) H.e = pe;
   bool fresh = (H.rung < 0) || g * (bid - H.top) > 0.0;   // ขั้นใหม่ต้องเป็นยอดใหม่ของชุด (ทุกแท่งตั้งแต่เริ่มชุด)
   if(g * bid > g * H.top) H.top = bid;
   if(!fresh) return;
   double gap = MathMax(PtsToPrice(InpRungMinGap_Pts), _Point);   // อย่างน้อย 1 จุด (กันขั้นถัดไปทับราคาปัจจุบัน)
   int    k   = (int)MathFloor((zd - InpHuntStartZ) / InpRungStep_Z + 1e-9);
   bool   up  = (H.rung < 0) ? (k >= 0)
                             : ((k > H.rung && g * (bid - H.rpx) >= gap - _Point * 0.5) || g * (bid - H.zpx) >= 0.0);
   if(!up) {
      // ขั้นย่อย: Bid เลยจุดแบ่งถัดไป (ข้ามได้หลายขั้นย่อยใน tick เดียว) → ขั้นย่อยทำงานเหมือนขั้นจริง
      if(H.rung < 0 || H.sub >= H.subn || g * (bid - H.npx) < 0.0) return;
      int j = H.sub;
      while(j < H.subn && g * (bid - (H.base + g * H.sstep * j)) >= 0.0) j++;
      H.sub   = j;
      H.rpx   = bid;
      H.e     = pe;
      H.armed = true;
      H.npx   = (j < H.subn) ? H.base + g * H.sstep * j : H.zpx;
      return;
   }
   H.rung  = (k > H.rung + 1) ? k : H.rung + 1;
   H.rpx   = bid;
   H.e     = pe;
   H.armed = true;
   double p;
   H.zpx  = (LevelPrice(zc, H.sys, side, RungZ(H.rung + 1), p) && g * (p - bid) >= gap) ? p : bid + g * gap;
   H.base = bid;
   H.sub  = 1;
   double dist = g * (H.zpx - bid), sg = SubGap();
   if(sg > 0.0 && dist > sg + _Point * 0.5) {   // ความเสี่ยงตอนแตะ (ระยะขั้น + Stop + กันชน) เกินเพดาน → แบ่งเป็นช่วงเท่าๆ กัน ช่วงละ ≤ sg
      H.subn  = (int)MathCeil(dist / sg - 1e-9);
      H.sstep = dist / H.subn;
      H.npx   = bid + g * H.sstep;
   } else {
      H.subn  = 1;
      H.sstep = 0.0;
      H.npx   = H.zpx;
   }
}

// Stop ถูกเกี่ยว → ขั้นนี้ใช้แล้ว (ไม้ถัดไปรอขั้นถัดไป)
void HuntFilled(Hunt &H) {
   H.armed = false; H.fills++;
   H.tk = 0; H.gone = 0; H.on = false;
}

// ฝั่งนี้ต้องมี Stop ไหม (ไม่รวมตัวกรองเวลา / สเปรด)
bool HuntWant(const Hunt &H) { return H.active && H.armed && !H.halt; }

// ช่วง InpNoStopBarEnd_Sec วินาทีสุดท้ายของแท่ง (TF ของ Z) → งดวาง Stop ทุกระบบ
bool NearBarEnd(datetime t) {
   if(InpNoStopBarEnd_Sec <= 0) return false;
   long tf = PeriodSeconds(InpZ_Timeframe);
   if(tf <= 0) return false;
   return ((long)t % tf) >= tf - (long)InpNoStopBarEnd_Sec;
}

//====================================================================
// 🌊 ระบบตามน้ำ: Stop ที่ Z ±InpTrZ, SL = ราคาเปิดแท่ง (ใช้ร่วมกันทั้ง EA จริงและ Tick Replay)
//====================================================================
void TrendClear(Trend &T) {
   T.bar = 0; T.lvl = 0.0; T.bop = 0.0; T.skip = true; T.done = false; T.seq = 0;
   T.tk = 0; T.gone = 0; T.on = false; T.op = 0.0; T.osl = 0.0; T.next_try = 0;
}

// แท่งใหม่ → คำนวณระดับ Stop (Z = ±InpTrZ ของระบบ zs: 0 = Z_reg / 1 = Z_SMA) + SL = ราคาเปิดแท่ง | ฝั่ง s: 0 = SELL (Z −) / 1 = BUY (Z +)
void TrendBar(Trend &T, int zs, int s, datetime bar_t, double bar_open, const ZCache &zc) {
   if(bar_t == T.bar) return;
   T.bar = bar_t; T.done = false; T.bop = bar_open; T.lvl = 0.0; T.skip = true;
   double p;
   if(bar_open <= 0.0 || !zc.ok || !LevelPrice(zc, zs, 1 - s, InpTrZ, p)) return;
   T.lvl  = p;
   T.skip = (SideDir(s) * (p - bar_open) < PtsToPrice(InpTrMinSL_Pts) - _Point * 0.5);   // ราคาเปิดเลยระดับแล้ว / SL ชิดเกิน → งดแท่งนี้
}

bool TrendWant(const Trend &T) { return (T.lvl > 0.0 && !T.skip && !T.done); }

void TrendFilled(Trend &T) { T.done = true; T.seq++; T.tk = 0; T.gone = 0; T.on = false; }

string TrendComment(const Trend &T, int sys, int s) { return StringFormat("%s %s-%s%d", InpOrderComment, (sys == 2 ? "TR" : "TS"), (s == 0 ? "S" : "B"), T.seq + 1); }

string TrendFillMsg(const Trend &T, int sys, int s) {
   return StringFormat("✅ [%s] %s STOP ตามน้ำถูกเกี่ยว (ไม้ที่ %d, %s %s%.1f @ %s) SL เปิดแท่ง %s", SysTxt(sys), SideTxt(s), T.seq + 1, SysZTxt(sys), (s == 1 ? "+" : "−"), InpTrZ,
                       DoubleToString(T.op, _Digits), DoubleToString(T.osl, _Digits));
}

// โล่กำไรตามกำไรสูงสุด (ราคา): 0 = ยังไม่ถึง / 1 / 2
int ShieldLevel(double mfe) {
   double pts = PriceToPts(mfe);
   if(InpTrShield2_Trig > 0.0 && pts >= InpTrShield2_Trig - 0.5) return 2;
   if(InpTrShield1_Trig > 0.0 && pts >= InpTrShield1_Trig - 0.5) return 1;
   return 0;
}
double ShieldLock(int lv) { return PtsToPrice(lv >= 2 ? InpTrShield2_Lock : InpTrShield1_Lock); }

// Stop ที่ราคา p / SL sl วางได้ไหม (ห่างราคาปัจจุบันเกิน stops level)
bool HuntStopValid(int side, double p, double sl, double bid, double ask, double stops) {
   if(side == 0) return (bid - p >= stops + _Point) && (sl - p >= stops + _Point);
   return (p - ask >= stops + _Point) && (p - sl >= stops + _Point);
}

// ต้องขยับ Stop ที่วางอยู่ไหม (พ้นช่วงพักขยับ InpStopModSec และ):
//   ราคา Stop ที่ควรเป็นเลื่อน ≥ InpStopModStep_Pts หรือ SL เปลี่ยน (ขึ้นขั้นใหม่) หรือ TP เปลี่ยน (ใบที่รับต่อจากเวอร์ชันเก่าที่มี TP → ล้างเป็น 0)
bool HuntNeedMove(const Hunt &H, int side, double p, double sl, double tp, long msc) {
   if(msc < H.next_mod) return false;
   double step = MathMax(PtsToPrice(InpStopModStep_Pts), _Point) - _Point * 0.5;
   return MathAbs(p - H.op) >= step || MathAbs(sl - H.osl) >= _Point * 0.5 || MathAbs(tp - H.otp) >= _Point * 0.5;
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
   g_run_count   = 0;
   g_always_open = false;
   if(n == 0) return false;

   // เรียงตามเวลาเริ่ม
   for(int i = 1; i < n; i++) {
      WeekBlock key = raw[i];
      int j = i - 1;
      while(j >= 0 && raw[j].s > key.s) { raw[j + 1] = raw[j]; j--; }
      raw[j + 1] = key;
   }

   // ช่วงเปิดต่อเนื่องจริง: รวมเฉพาะ session ที่ต่อกัน (ช่องว่าง ≤ RUN_GAP_SEC) → ปลายช่วง = ตลาดพัก (รายวัน / สัปดาห์)
   ArrayResize(g_runs, n);
   for(int i = 0; i < n; i++) {
      if(g_run_count > 0 && raw[i].s - g_runs[g_run_count - 1].e <= RUN_GAP_SEC) {
         if(raw[i].e > g_runs[g_run_count - 1].e) g_runs[g_run_count - 1].e = raw[i].e;
      } else {
         g_runs[g_run_count] = raw[i];
         g_run_count++;
      }
   }
   if(g_run_count > 1 && (g_runs[0].s + WEEK_SEC) - g_runs[g_run_count - 1].e <= RUN_GAP_SEC) {
      g_runs[g_run_count - 1].e = g_runs[0].e + WEEK_SEC;   // ต่อกันข้ามคืนวันเสาร์→อาทิตย์
      for(int i = 1; i < g_run_count; i++) g_runs[i - 1] = g_runs[i];
      g_run_count--;
   }
   else if(g_run_count == 1 && (g_runs[0].s + WEEK_SEC) - g_runs[0].e <= RUN_GAP_SEC) g_run_count = 0;   // ไม่มีช่วงพักเลย
   ArrayResize(g_runs, g_run_count);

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

// หาช่วง (วินาทีในสัปดาห์) ที่มีเวลา t_now อยู่ → เวลาเปิด / ปิดจริงของช่วงนั้น
bool LocateSpanAt(const WeekBlock &arr[], int cnt, datetime t_now, datetime &open_t, datetime &close_t) {
   MqlDateTime dt;
   TimeToStruct(t_now, dt);
   datetime week_start = t_now - (datetime)(dt.day_of_week * DAY_SEC + dt.hour * 3600 + dt.min * 60 + dt.sec);
   long t = (long)(t_now - week_start);

   for(int i = 0; i < cnt; i++) {
      long s = arr[i].s, e = arr[i].e;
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

bool LocateBlockAt(datetime t_now, datetime &open_t, datetime &close_t) { return LocateSpanAt(g_blocks, g_block_count, t_now, open_t, close_t); }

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

// เวลาตลาดพักถัดไป (ปลายช่วงเปิดต่อเนื่องที่มีเวลา t) — 0 = ไม่รู้ / ไม่มีพัก / t อยู่ในช่วงพัก
datetime BreakCloseAt(datetime t) {
   if(!g_session_ok || g_run_count == 0) return 0;
   datetime o, c;
   if(!LocateSpanAt(g_runs, g_run_count, t, o, c)) return 0;
   return c;
}

// ห้ามวาง Stop: ระหว่างตลาดพัก หรือ ≤ InpExitBeforeBreak_Sec ก่อนตลาดพัก (ไม้ที่เข้าตอนนี้จะถูกตัดจบทันที)
bool NearBreak(datetime t) {
   if(!g_session_ok || g_run_count == 0) return false;
   datetime o, c;
   if(!LocateSpanAt(g_runs, g_run_count, t, o, c)) return true;
   return t >= c - (datetime)InpExitBeforeBreak_Sec;
}

// ตามน้ำ: ตัดจบก่อนตลาดพักถัดไป InpExitBeforeBreak_Sec (0 = ไม่มีพัก / ไม่รู้) — ไม่มีตัดจบตามจำนวนแท่ง
datetime TrendDeadlineAt(datetime t_in) {
   datetime be = BreakCloseAt(t_in);
   return (be > 0) ? be - (datetime)InpExitBeforeBreak_Sec : 0;
}

// เวลาตัดจบของไม้ที่เข้าตอน t_in: เปิดแท่งที่ (N + 1) หลังแท่งที่เข้า (TF ตัดจบ) หรือ InpExitBeforeBreak_Sec ก่อนตลาดพัก ถ้ามาก่อน
datetime ExitDeadlineAt(datetime t_in) {
   long     tf = PeriodSeconds(InpExit_Timeframe);
   if(tf <= 0) tf = 900;
   datetime d  = (datetime)((long)t_in - (long)t_in % tf + (long)(InpExitBars + 1) * tf);
   datetime be = BreakCloseAt(t_in);
   if(be > 0 && be - (datetime)InpExitBeforeBreak_Sec < d) d = be - (datetime)InpExitBeforeBreak_Sec;
   return d;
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

//====================================================================
// 💼 ORDER MANAGEMENT (EA จริง)
//====================================================================
bool IsOurOrder() { return (OurMagic(OrderGetInteger(ORDER_MAGIC)) && OrderGetString(ORDER_SYMBOL) == _Symbol); }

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
   return StringFormat("✅ [%s] %s STOP ถูกเกี่ยว (ชุด %d ไม้ที่ %d, ขั้น %s %s) → ไม้ถัดไปรอขั้น %s (%s)", SysTxt(H.sys), SideTxt(s), H.id, H.fills + 1, SysZTxt(H.sys),
                       RungTxt(H), NextTxt(H), DoubleToString(H.npx, _Digits));
}

// ซิงก์ Stop ของทั้ง 4 ชุดล่า (2 ระบบ × 2 ฝั่ง) + ตามน้ำ 4 ฝั่ง (ทุก tick + 200 ms):
//   อัปเดตขั้น / ยอด → ลบ Stop ที่ไม่ควรมี (นอกชุดล่า / ขั้นนี้เข้าแล้ว / หยุดชุด / ช่วงห้ามเข้า / ใกล้ตลาดพัก / สเปรดกว้าง / แท่งเล็ก / 30 วิท้ายแท่ง / ใบซ้ำ / ออเดอร์ชนิดอื่น) → วางที่ขาด → ขยับตามยอด / ขั้น
void HuntLiveSync(datetime now, int ts, long now_msc, double bid, double ask) {
   if(!g_z_valid) return;
   for(int h = 0; h < 4; h++) if(SysOn(h / 2)) HuntUpdate(g_h[h], h / 2, h % 2, g_z_reg, g_z_sma, bid, ask, now, g_hunt_seq[h / 2], g_zc);
   for(int k = 0; k < 4; k++) TrendBar(g_t[k], k / 2, k % 2, g_zbar_time, g_bar0_open, g_zc);
   bool base    = (ts == TS_OPEN) && !NearBreak(now) && TradeAllowed() && !SpreadBlocked(g_spread_blk, bid, ask) && !NearBarEnd(now);
   bool allowed = base && BarRangeOK(g_bar0_hi, g_bar0_lo);   // ระบบสวนใช้กรองแท่งด้วย / ตามน้ำไม่ใช้
   int  pc[];
   CountPositions(pc);
   bool want[8], seen[8];   // index = ระบบ × 2 + ฝั่ง (0-3 ชุดล่า / 4-7 ตามน้ำ)
   for(int h = 0; h < 8; h++) {
      seen[h] = false;
      if(h < 4) want[h] = allowed && SysOn(h / 2) && HuntWant(g_h[h]);
      else      want[h] = base && SysOn(h / 2) && TrendWant(g_t[h - 4]) && pc[h] == 0;   // ตามน้ำ: ไม่วางขณะถือไม้ฝั่งเดียวกัน
   }
   for(int i = OrdersTotal() - 1; i >= 0; i--) {
      ulong t = OrderGetTicket(i);
      if(t == 0 || !IsOurOrder()) continue;
      int   s       = -1;
      bool  is_stop = HuntOrderType(OrderGetInteger(ORDER_TYPE), s);
      int   h       = is_stop ? MagicSys(OrderGetInteger(ORDER_MAGIC)) * 2 + s : -1;   // ระบบจาก Magic + ฝั่งจากชนิด Stop
      ulong cur     = 0;
      if(h >= 0) cur = (h < 4) ? g_h[h].tk : g_t[h - 4].tk;
      if(is_stop && want[h] && !seen[h] && (cur == t || cur == 0)) {   // ใบของระบบ (หรือรับใบที่ค้างจากก่อนรีสตาร์ท)
         seen[h] = true;
         if(h < 4) { g_h[h].tk = t; g_h[h].op = OrderGetDouble(ORDER_PRICE_OPEN); g_h[h].osl = OrderGetDouble(ORDER_SL); g_h[h].otp = OrderGetDouble(ORDER_TP); g_h[h].olot = OrderGetDouble(ORDER_VOLUME_CURRENT); }
         else      { g_t[h - 4].tk = t; g_t[h - 4].op = OrderGetDouble(ORDER_PRICE_OPEN); g_t[h - 4].osl = OrderGetDouble(ORDER_SL); }
         continue;
      }
      if(is_stop && cur == t) {   // เลิกติดตามใบนี้ (ถ้าถูกเกี่ยวระหว่างลบ OnTradeTransaction ยังรู้)
         if(h < 4) { g_h[h].tk = 0; g_h[h].gone = t; } else { g_t[h - 4].tk = 0; g_t[h - 4].gone = t; }
      }
      if(now < g_del_retry) continue;
      if(!trade.OrderDelete(t)) g_del_retry = now + 1;
   }
   for(int h = 0; h < 4; h++) HuntLiveSide(g_h[h], h % 2, seen[h], want[h], now_msc, bid, ask);
   for(int k = 0; k < 4; k++) TrendLiveSide(g_t[k], k, seen[k + 4], want[k + 4], now_msc, bid, ask);
}

// ตามน้ำ k (ระบบตามน้ำ × 2 + ฝั่ง): ใบที่หายไป (ถูกเกี่ยว?) → วาง Stop ที่ระดับ Z ของแท่ง → ขยับเมื่อขึ้นแท่งใหม่
void TrendLiveSide(Trend &T, int k, bool seen, bool want, long now_msc, double bid, double ask) {
   int s = k % 2, sys = 2 + k / 2;
   if(T.tk != 0 && !seen) {
      ulong t = T.tk;
      if(StopWasFilled(t)) { g_last_status = TrendFillMsg(T, sys, s); Print(g_last_status); TrendFilled(T); }
      else { T.tk = 0; T.gone = t; T.next_try = now_msc + 3000; }
   }
   if(!want || now_msc < T.next_try) return;
   double stops  = (double)SymbolInfoInteger(_Symbol, SYMBOL_TRADE_STOPS_LEVEL)  * _Point;
   double freeze = (double)SymbolInfoInteger(_Symbol, SYMBOL_TRADE_FREEZE_LEVEL) * _Point;
   double p = ND(T.lvl), sl = ND(T.bop);
   if(!HuntStopValid(s, p, sl, bid, ask, stops)) return;   // ราคาเลยระดับไปแล้ว / ชิดเกิน → ไม่ไล่ราคา
   if(T.tk == 0) {
      string cm = TrendComment(T, sys, s);
      trade.SetExpertMagicNumber((ulong)SysMagic(sys));
      double lot = NormalizeLot(InpTrLot);
      bool   ok  = (s == 0) ? trade.SellStop(lot, p, _Symbol, sl, 0.0, ORDER_TIME_GTC, 0, cm)
                            : trade.BuyStop (lot, p, _Symbol, sl, 0.0, ORDER_TIME_GTC, 0, cm);
      uint   rc  = trade.ResultRetcode();
      if(ok && (rc == TRADE_RETCODE_DONE || rc == TRADE_RETCODE_PLACED) && trade.ResultOrder() > 0) {
         T.tk = trade.ResultOrder(); T.op = p; T.osl = sl;
         g_last_status = StringFormat("📌 [%s] วาง %s STOP ตามน้ำ #%I64u @ %s (%s %s%.1f) | SL เปิดแท่ง %s (ห่าง %.0f) | %.2f lot | ไม้ที่ %d", SysTxt(sys), SideTxt(s), T.tk,
                                      DoubleToString(p, _Digits), SysZTxt(sys), (s == 1 ? "+" : "−"), InpTrZ, DoubleToString(sl, _Digits), PriceToPts(MathAbs(p - sl)), lot, T.seq + 1);
         Print(g_last_status);
      } else {
         T.next_try    = now_msc + 1000;
         g_last_status = StringFormat("❌ [%s] วาง %s STOP ตามน้ำไม่สำเร็จ: %u %s", SysTxt(sys), SideTxt(s), rc, trade.ResultRetcodeDescription());
         Print(g_last_status);
      }
      return;
   }
   if(MathAbs(p - T.op) < _Point * 0.5 && MathAbs(sl - T.osl) < _Point * 0.5) return;   // ระดับเปลี่ยนเฉพาะตอนขึ้นแท่งใหม่
   if(s == 0 ? (bid - T.op <= freeze) : (T.op - ask <= freeze)) return;
   if(trade.OrderModify(T.tk, p, sl, 0.0, ORDER_TIME_GTC, 0)) { T.op = p; T.osl = sl; }
   else {
      T.next_try = now_msc + 1000;
      PrintFormat("⚠️ [%s] ขยับ %s STOP ตามน้ำ #%I64u ไม่สำเร็จ: %u %s (จะลองใหม่)", SysTxt(sys), SideTxt(s), T.tk, trade.ResultRetcode(), trade.ResultRetcodeDescription());
   }
}

// ฝั่ง s: ใบที่หายไป (ถูกเกี่ยว?) → วาง Stop ที่ขาด → ขยับตามยอด
void HuntLiveSide(Hunt &H, int s, bool seen, bool want, long now_msc, double bid, double ask) {
   if(H.tk != 0 && !seen) {
      ulong t = H.tk;
      if(StopWasFilled(t)) { g_last_status = FillMsg(H, s); Print(g_last_status); HuntFilled(H); }
      else { H.tk = 0; H.gone = t; H.next_try = now_msc + 3000; }   // ยังยืนยันไม่ได้ → รอดีลจาก OnTradeTransaction ก่อนวางใหม่
   }
   if(!want || now_msc < H.next_try) return;
   double stops  = (double)SymbolInfoInteger(_Symbol, SYMBOL_TRADE_STOPS_LEVEL)  * _Point;
   double freeze = (double)SymbolInfoInteger(_Symbol, SYMBOL_TRADE_FREEZE_LEVEL) * _Point;
   double p  = ND(HuntStopPx(H, s)), sl = ND(HuntSLPx(H, s));
   if(!HuntStopValid(s, p, sl, bid, ask, stops)) return;   // ราคาหันเลยจุด Stop ไปแล้ว / ชิดเกิน → รอ
   double tp  = 0.0;   // ไม่มี TP (ออกด้วย SL หรือตัดจบตามเวลา)
   double lot = HuntLot(H);
   if(H.tk != 0 && MathAbs(lot - H.olot) > 1e-8) {   // Lot ที่ควรเป็นเปลี่ยน (ไม้ก่อนชน SL / กำไร) → ลบแล้ววางใหม่ (แก้ Lot ของออเดอร์ไม่ได้)
      if(!trade.OrderDelete(H.tk)) { H.next_try = now_msc + 1000; return; }
      PrintFormat("🔁 [%s] ลบ %s STOP #%I64u %.2f lot → วางใหม่ %.2f lot", SysTxt(H.sys), SideTxt(s), H.tk, H.olot, lot);
      H.tk = 0;
   }
   if(H.tk == 0) {
      string cm = HuntComment(H, s);
      trade.SetExpertMagicNumber((ulong)SysMagic(H.sys));   // Magic ของระบบ
      bool   ok = (s == 0) ? trade.SellStop(lot, p, _Symbol, sl, tp, ORDER_TIME_GTC, 0, cm)
                           : trade.BuyStop (lot, p, _Symbol, sl, tp, ORDER_TIME_GTC, 0, cm);
      uint   rc = trade.ResultRetcode();
      if(ok && (rc == TRADE_RETCODE_DONE || rc == TRADE_RETCODE_PLACED) && trade.ResultOrder() > 0) {
         H.tk = trade.ResultOrder(); H.op = p; H.osl = sl; H.otp = tp; H.olot = lot; H.next_mod = now_msc + (long)InpStopModSec * 1000;
         g_last_status = StringFormat("📌 [%s] วาง %s STOP #%I64u %.2f lot @ %s | SL %s (ขั้นถัดไป Z %s) | ชุด %d ไม้ที่ %d, ขั้น Z %s %s, เสียแล้ว %d ไม้",
                                      SysTxt(H.sys), SideTxt(s), H.tk, lot, DoubleToString(p, _Digits), DoubleToString(sl, _Digits), NextTxt(H),
                                      H.id, H.fills + 1, RungTxt(H), (H.sys == 0 ? "Z_reg" : "Z_SMA"), H.losses);
         Print(g_last_status);
      } else {
         H.next_try    = now_msc + 1000;
         g_last_status = StringFormat("❌ [%s] วาง %s STOP ไม่สำเร็จ: %u %s", SysTxt(H.sys), SideTxt(s), rc, trade.ResultRetcodeDescription());
         Print(g_last_status);
      }
      return;
   }
   if(!HuntNeedMove(H, s, p, sl, tp, now_msc)) return;
   if(s == 0 ? (bid - H.op <= freeze) : (H.op - ask <= freeze)) return;   // ราคาชิด Stop เกิน freeze level → โบรกไม่ให้แก้
   if(trade.OrderModify(H.tk, p, sl, tp, ORDER_TIME_GTC, 0)) { H.op = p; H.osl = sl; H.otp = tp; H.next_mod = now_msc + (long)InpStopModSec * 1000; }
   else {
      H.next_try = now_msc + 1000;
      PrintFormat("⚠️ [%s] ขยับ %s STOP #%I64u ไม่สำเร็จ: %u %s (จะลองใหม่)", SysTxt(H.sys), SideTxt(s), H.tk, trade.ResultRetcode(), trade.ResultRetcodeDescription());
   }
}

// เริ่ม EA ใหม่: ชุดล่าเริ่มใหม่ (ขั้น / ไม้เสีย = 0) — ไม้ที่ถือ ถือต่อด้วย SL เดิม + ตัดจบตามเวลาเข้า (ไม่สังกัดชุด)
void HuntRestore() {
   for(int h = 0; h < 4; h++) { HuntClear(g_h[h]); TrendClear(g_t[h]); }
   int np = 0;
   for(int i = OrdersTotal() - 1; i >= 0; i--) {
      ulong t = OrderGetTicket(i);
      int   s = -1;
      if(t != 0 && IsOurOrder() && HuntOrderType(OrderGetInteger(ORDER_TYPE), s)) np++;
   }
   if(np > 0) PrintFormat("♻️ เริ่มใหม่: ขั้น / ไม้เสียของชุดเดิมไม่ได้เก็บไว้ → Stop ที่ค้าง %d ใบ ถูกรับต่อเมื่อ Z ของระบบตาม Magic ถึง %.1f (เริ่มชุดใหม่ที่ขั้นปัจจุบัน) ไม่งั้นถูกลบ", np, InpHuntStartZ);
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
      trade.SetExpertMagicNumber((ulong)PositionGetInteger(POSITION_MAGIC));   // ดีลปิดใช้ Magic ของระบบเดียวกับไม้
      if(trade.PositionClose(ticket)) PrintFormat("🛑 ปิดไม้ #%I64u ก่อนตลาดปิดสัปดาห์", ticket);
      else PrintFormat("❌ ปิดไม้ #%I64u ไม่สำเร็จ: %u %s (จะลองใหม่)", ticket, trade.ResultRetcode(), trade.ResultRetcodeDescription());
   }
}

// สถานะไม้ (สร้างเมื่อเห็นไม้ครั้งแรก) — รีสตาร์ท: ประมาณกำไรสูงสุดจากแท่ง M1 ตั้งแต่เข้า
//   ไม้ที่เปิดหลังชุดล่าของฝั่งเริ่ม = ไม้ของชุดนั้น (ไม้ที่ค้างจากก่อนรีสตาร์ท = ไม่สังกัดชุด) | เวลาตัดจบคิดจากเวลาเข้า → ไม้ที่ค้างก็ตัดจบได้
int PosMonGet(ulong tk, long pid, long open_msc, long now_msc, double prof, int dir, double open_px, int sys) {
   for(int i = ArraySize(g_pm) - 1; i >= 0; i--) if(g_pm[i].tk == tk) return i;
   int n    = ArraySize(g_pm);
   int side = (dir == -1) ? 0 : 1;
   int  h    = sys * 2 + side;
   bool own  = false;
   if(!IsTrend(sys)) own = g_h[h].active && open_msc >= (long)g_h[h].start * 1000;
   datetime t_in = (datetime)(open_msc / 1000);
   long     ztf  = PeriodSeconds(InpZ_Timeframe);
   if(ztf <= 0) ztf = 900;
   ArrayResize(g_pm, n + 1);
   g_pm[n].tk       = tk;
   g_pm[n].open_msc = open_msc;
   g_pm[n].mfe      = MathMax(MathMax(0.0, prof), MfeSince(dir, open_px, (datetime)(open_msc / 1000)));
   g_pm[n].mfe_msc  = now_msc;
   g_pm[n].deadline = IsTrend(sys) ? TrendDeadlineAt(t_in) : ExitDeadlineAt(t_in);
   g_pm[n].fails    = 0;
   g_pm[n].next_try = 0;
   g_pm[n].pid      = pid;
   g_pm[n].side     = side;
   g_pm[n].sys      = sys;
   g_pm[n].hunt     = own ? g_h[h].id : 0;
   g_pm[n].open     = open_px;
   g_pm[n].gone_msc = 0;
   g_pm[n].sub      = own ? g_h[h].sub : 1;
   g_pm[n].tbar     = (datetime)((long)t_in - (long)t_in % ztf);
   g_pm[n].chk      = g_pm[n].tbar;
   g_pm[n].xit      = false;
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


// ราคาปิดเฉลี่ยของโพซิชัน (ดีล OUT / OUT_BY ในประวัติ) + ปิดด้วย SL ไหม — false = ยังไม่มีในประวัติ
bool PosCloseInfo(long pid, double &px, bool &sl_hit) {
   px = 0.0; sl_hit = false;
   if(pid <= 0 || !HistorySelectByPosition(pid)) return false;
   double vol = 0.0, sum = 0.0;
   for(int i = HistoryDealsTotal() - 1; i >= 0; i--) {
      ulong d = HistoryDealGetTicket(i);
      if(d == 0) continue;
      long en = HistoryDealGetInteger(d, DEAL_ENTRY);
      if(en != DEAL_ENTRY_OUT && en != DEAL_ENTRY_OUT_BY) continue;
      if(HistoryDealGetInteger(d, DEAL_REASON) == DEAL_REASON_SL) sl_hit = true;
      double v = HistoryDealGetDouble(d, DEAL_VOLUME);
      vol += v; sum += v * HistoryDealGetDouble(d, DEAL_PRICE);
   }
   if(vol <= 0.0) return false;
   px = sum / vol;
   return true;
}

// ลบสถานะของไม้ที่ปิดแล้ว — ไม้ของชุดล่าที่ยังล่าอยู่: นำกำไร / ขาดทุนเข้าสุทธิของชุด + นับไม้เสีย (ขาดทุน = เสีย ทั้ง SL และตัดจบ) + Lot ก่อนลบ | ตามน้ำ: แจ้งผล
void PosMonPrune(long now_msc) {
   int n = ArraySize(g_pm), w = 0;
   for(int i = 0; i < n; i++) {
      if(PositionSelectByTicket(g_pm[i].tk)) { g_pm[w++] = g_pm[i]; continue; }
      bool trend = IsTrend(g_pm[i].sys);
      if(g_pm[i].hunt <= 0 && !trend) continue;
      int s = g_pm[i].side, h = g_pm[i].sys * 2 + s;
      if(g_pm[i].gone_msc == 0) g_pm[i].gone_msc = now_msc;
      double px;
      bool   slh;
      if(PosCloseInfo(g_pm[i].pid, px, slh)) {
         double diff = SideDir(s) * (px - g_pm[i].open);
         if(trend) {
            int lv = ShieldLevel(g_pm[i].mfe);
            g_last_status = StringFormat("💰 ไม้ #%I64u [%s] %s ปิด %+.0f จุด%s (กำไรสูงสุด %+.0f)", g_pm[i].tk, SysTxt(g_pm[i].sys), SideTxt(s), PriceToPts(diff),
                                         (slh ? (lv > 0 ? StringFormat(" ชนโล่ +%.0f", PriceToPts(ShieldLock(lv))) : " ชน SL") : ""), PriceToPts(g_pm[i].mfe));
            Print(g_last_status);
         }
         else if(g_h[h].active && g_h[h].id == g_pm[i].hunt) {
            bool was = g_h[h].halt;
            HuntAddPnl(g_h[h], diff, slh, g_pm[i].sub);
            g_last_status = StringFormat("💰 ไม้ #%I64u [%s] ชุด %s %d ปิด %+.0f จุด%s → สุทธิชุด %+.0f | เสียแล้ว %d ไม้ | Lot ไม้ถัดไป %.2f%s", g_pm[i].tk, SysTxt(g_pm[i].sys), SideTxt(s), g_pm[i].hunt,
                                         PriceToPts(diff), (slh ? (g_pm[i].sub > 1 ? " (SL ขั้นย่อย)" : " (SL)") : ""), PriceToPts(g_h[h].net), g_h[h].losses, HuntLot(g_h[h]),
                                         (!was && g_h[h].halt ? StringFormat(" | ⛔ ถึงเกณฑ์หยุดชุด (เสีย %d ไม้ / ขาดทุนสะสม %.0f จุด) → หยุดชุดนี้", g_h[h].losses, PriceToPts(MathMax(0.0, -g_h[h].net))) : ""));
            Print(g_last_status);
         }
      } else if(now_msc - g_pm[i].gone_msc < 30000) { g_pm[w++] = g_pm[i]; continue; }   // ประวัติยังไม่มา → รอ (ไม่เกิน 30 วิ)
      else if(!trend) PrintFormat("⚠️ ไม่พบดีลปิดของไม้ #%I64u ในประวัติ → ไม่นับเข้าสุทธิ / ไม้เสีย / Lot ของชุด", g_pm[i].tk);
   }
   if(w != n) ArrayResize(g_pm, w);
}

long NowMsc() {
   long srv = (long)ServerNow() * 1000;
   if(g_last_tick_msc <= 0) return srv;
   return MathMax(g_last_tick_msc + (long)(GetTickCount() - g_tick_local), srv);
}


// ทุกไม้ (ทุก tick + 200 ms): จดกำไรสูงสุด + ระบบสวน: ตัดจบเมื่อถึงเวลา (เปิดแท่งใหม่ / ก่อนตลาดพัก) | ตามน้ำ: TrendManage
void ManagePositions(long now_msc) {
   double bid = SymbolInfoDouble(_Symbol, SYMBOL_BID), ask = SymbolInfoDouble(_Symbol, SYMBOL_ASK);
   if(bid <= 0.0 || ask <= 0.0) return;
   PosMonPrune(now_msc);
   for(int i = PositionsTotal() - 1; i >= 0; i--) {
      ulong ticket = PositionGetTicket(i);
      if(ticket == 0 || !IsOurPosition()) continue;
      int    dir  = (PositionGetInteger(POSITION_TYPE) == POSITION_TYPE_BUY) ? 1 : -1;
      double open = PositionGetDouble(POSITION_PRICE_OPEN);
      double prof = (dir == 1) ? (bid - open) : (open - ask);
      int    sys  = MagicSys(PositionGetInteger(POSITION_MAGIC));
      int    k    = PosMonGet(ticket, PositionGetInteger(POSITION_IDENTIFIER), PositionGetInteger(POSITION_TIME_MSC), now_msc, prof, dir, open, sys);
      if(prof > g_pm[k].mfe) { g_pm[k].mfe = prof; g_pm[k].mfe_msc = now_msc; }
      if(now_msc < g_pm[k].next_try || !PositionSelectByTicket(ticket)) continue;
      if(IsTrend(sys)) { TrendManage(k, ticket, dir, open, prof, bid, ask, now_msc); continue; }
      if(now_msc < (long)g_pm[k].deadline * 1000) continue;
      string cm = PositionGetString(POSITION_COMMENT);
      trade.SetExpertMagicNumber((ulong)PositionGetInteger(POSITION_MAGIC));   // ดีลปิดใช้ Magic ของระบบเดียวกับไม้
      if(trade.PositionClose(ticket)) {
         g_last_status = StringFormat("⏱️ [%s] ตัดจบแท่ง #%I64u (%s) เข้า %s → ครบเวลา %s | กำไร %+.0f จุด (สูงสุด %+.0f)", SysTxt(g_pm[k].sys), ticket, cm,
                                      TimeToString((datetime)(g_pm[k].open_msc / 1000), TIME_MINUTES|TIME_SECONDS), TimeToString(g_pm[k].deadline, TIME_MINUTES|TIME_SECONDS),
                                      PriceToPts(prof), PriceToPts(g_pm[k].mfe));
         Print(g_last_status);
         g_pm[k].next_try = now_msc + 1000;
      } else {
         g_pm[k].fails++;
         g_pm[k].next_try = now_msc + 1000;
         if(g_pm[k].fails % 30 == 1)
            PrintFormat("⚠️ ตัดจบแท่ง #%I64u ไม่สำเร็จ: %u %s (ลองใหม่ทุก 1 วิ, ครั้งที่ %d)", ticket, trade.ResultRetcode(), trade.ResultRetcodeDescription(), g_pm[k].fails);
      }
   }
}

// ตามน้ำ: เจอแท่งปิดสวนทิศหลังแท่งที่เข้าไหม (ตรวจแท่งปิดที่ยังไม่เคยตรวจ, จำผลไว้)
bool TrendOppSince(int k, int dir) {
   if(g_pm[k].xit) return true;
   datetime newest = 0;
   for(int sh = 1; sh <= 500; sh++) {
      datetime bt = iTime(_Symbol, InpZ_Timeframe, sh);
      if(bt <= 0 || bt <= g_pm[k].chk) break;
      if(newest == 0) newest = bt;
      double o = iOpen(_Symbol, InpZ_Timeframe, sh), c = iClose(_Symbol, InpZ_Timeframe, sh);
      if(o > 0.0 && c > 0.0 && (dir == 1 ? (c < o) : (c > o))) g_pm[k].xit = true;
   }
   if(newest > 0) g_pm[k].chk = newest;
   return g_pm[k].xit;
}

// ตามน้ำ (ทุก tick + 200 ms): ก่อนตลาดพัก / แท่งสวนทิศ → ปิด | กำไรสูงสุดถึงโล่ → เลื่อน SL ล็อกกำไร (ราคาย้อนเลยจุดล็อกแล้ว → ปิดทันที)
void TrendManage(int k, ulong ticket, int dir, double open, double prof, double bid, double ask, long now_msc) {
   string why = "";
   if(g_pm[k].deadline > 0 && now_msc >= (long)g_pm[k].deadline * 1000) why = "ก่อนตลาดพัก";
   else if(TrendOppSince(k, dir)) why = "แท่งสวนทิศ";
   else {
      int lv = ShieldLevel(g_pm[k].mfe);
      if(lv == 0) return;
      double nsl = ND(open + dir * ShieldLock(lv));
      double cur = PositionGetDouble(POSITION_SL);
      if(cur > 0.0 && dir * (nsl - cur) <= _Point * 0.5) return;   // SL ดีกว่าหรือเท่าจุดล็อกแล้ว
      double stops = (double)SymbolInfoInteger(_Symbol, SYMBOL_TRADE_STOPS_LEVEL) * _Point;
      if(dir == 1 ? (bid - nsl >= stops + _Point) : (nsl - ask >= stops + _Point)) {
         if(trade.PositionModify(ticket, nsl, PositionGetDouble(POSITION_TP))) {
            g_last_status = StringFormat("🛡️ [%s] โล่ %d #%I64u: กำไรสูงสุด %+.0f → SL %s (ล็อก +%.0f)", SysTxt(g_pm[k].sys), lv, ticket, PriceToPts(g_pm[k].mfe),
                                         DoubleToString(nsl, _Digits), PriceToPts(ShieldLock(lv)));
            Print(g_last_status);
         } else {
            g_pm[k].next_try = now_msc + 1000;
            if(++g_pm[k].fails % 30 == 1)
               PrintFormat("⚠️ เลื่อน SL โล่ #%I64u ไม่สำเร็จ: %u %s (ลองใหม่ทุก 1 วิ)", ticket, trade.ResultRetcode(), trade.ResultRetcodeDescription());
         }
         return;
      }
      why = StringFormat("โล่ +%.0f (ราคาย้อนเลยจุดล็อกก่อนเลื่อน SL ทัน)", PriceToPts(ShieldLock(lv)));
   }
   trade.SetExpertMagicNumber((ulong)SysMagic(g_pm[k].sys));
   if(trade.PositionClose(ticket)) {
      g_last_status = StringFormat("🌊 [%s] ปิดไม้ตามน้ำ #%I64u: %s | กำไร %+.0f จุด (สูงสุด %+.0f)", SysTxt(g_pm[k].sys), ticket, why, PriceToPts(prof), PriceToPts(g_pm[k].mfe));
      Print(g_last_status);
      g_pm[k].next_try = now_msc + 1000;
   } else {
      g_pm[k].next_try = now_msc + 1000;
      if(++g_pm[k].fails % 30 == 1)
         PrintFormat("⚠️ ปิดไม้ตามน้ำ #%I64u (%s) ไม่สำเร็จ: %u %s (ลองใหม่ทุก 1 วิ)", ticket, why, trade.ResultRetcode(), trade.ResultRetcodeDescription());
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
   for(int h = 0; h < 4; h++) {
      int    s   = h % 2;
      string np  = OBJ_PREFIX + "HL_PK" + IntegerToString(h), ns = OBJ_PREFIX + "HL_ST" + IntegerToString(h), nl = OBJ_PREFIX + "HL_SL" + IntegerToString(h);
      string nx  = OBJ_PREFIX + "HL_NX" + IntegerToString(h);
      color  clr = SysColor(h / 2, s);
      string sy  = SysTxt(h / 2);
      if(!g_h[h].active || g_h[h].rung < 0) { ObjectDelete(0, np); ObjectDelete(0, ns); ObjectDelete(0, nl); ObjectDelete(0, nx); continue; }
      datetime t0 = g_h[h].start;
      SetLevelLine(np, t0, t1, g_h[h].e, clr, STYLE_DOT, 1, StringFormat("[%s] ชุดล่า %d %s | ขั้น Z %s (%s, แตะที่ %s) | ยอดในขั้น %s | ไม้ชุดนี้ %d เสีย %d", sy, g_h[h].id, SideTxt(s),
                   RungTxt(g_h[h]), (g_h[h].sys == 0 ? "Z_reg" : "Z_SMA"), DoubleToString(g_h[h].rpx, _Digits), DoubleToString(g_h[h].e, _Digits), g_h[h].fills, g_h[h].losses));
      SetLevelLine(nx, t0, t1, g_h[h].npx, clr, STYLE_DASHDOTDOT, 1, StringFormat("[%s] ขั้นถัดไป Z %s @ %s (ห่างขั้นปัจจุบัน %.0f จุด) — ถึงแล้ว = Stop ขึ้นขั้นใหม่ / ไม้ในขั้นนี้ชน SL",
                   sy, NextTxt(g_h[h]), DoubleToString(g_h[h].npx, _Digits), PriceToPts(MathAbs(g_h[h].npx - g_h[h].rpx))));
      if(g_h[h].tk == 0) { ObjectDelete(0, ns); ObjectDelete(0, nl); continue; }
      SetLevelLine(ns, t0, t1, g_h[h].op, clr, STYLE_SOLID, 2, StringFormat("[%s] %s STOP @ %s (ห่างยอด %.0f จุด) | ไม้ที่ %d ของชุด %d ขั้น Z %s", sy, SideTxt(s), DoubleToString(g_h[h].op, _Digits),
                                                                     PriceToPts(MathAbs(g_h[h].e - g_h[h].op)), g_h[h].fills + 1, g_h[h].id, RungTxt(g_h[h])));
      SetLevelLine(nl, t0, t1, g_h[h].osl, clr, STYLE_DASH, 1, StringFormat("[%s] SL ของ %s STOP @ %s (ขั้นถัดไป Z %s %s %.0f)", sy, SideTxt(s), DoubleToString(g_h[h].osl, _Digits),
                                                                                   NextTxt(g_h[h]), (s == 0 ? "+" : "−"), InpSLBuffer_Pts));
   }
   for(int k = 0; k < 4; k++) {   // ตามน้ำ: Stop + SL ที่วางอยู่
      int    s  = k % 2, sys = 2 + k / 2;
      string ns = OBJ_PREFIX + "HL_TS" + IntegerToString(k), nl = OBJ_PREFIX + "HL_TL" + IntegerToString(k);
      if(g_t[k].tk == 0) { ObjectDelete(0, ns); ObjectDelete(0, nl); continue; }
      color  clr = SysColor(sys, s);
      SetLevelLine(ns, g_t[k].bar, t1, g_t[k].op, clr, STYLE_SOLID, 2, StringFormat("[%s] %s STOP ตามน้ำ @ %s (%s %s%.1f) | ไม้ที่ %d", SysTxt(sys), SideTxt(s), DoubleToString(g_t[k].op, _Digits),
                                                                         SysZTxt(sys), (s == 1 ? "+" : "−"), InpTrZ, g_t[k].seq + 1));
      SetLevelLine(nl, g_t[k].bar, t1, g_t[k].osl, clr, STYLE_DASH, 1, StringFormat("[%s] SL ของ %s STOP ตามน้ำ = ราคาเปิดแท่ง %s", SysTxt(sys), SideTxt(s), DoubleToString(g_t[k].osl, _Digits)));
   }
}

//====================================================================
// 🧪 TICK REPLAY — จำลองระบบ Stop ไล่หลังยอดจาก tick จริง (กติกาเดียวกับ EA จริง)
//====================================================================
#define RX_OPEN   0   // ถูกเกี่ยวแล้ว ถืออยู่
#define RX_SL     1   // ชน SL
#define RX_TIME   2   // ตัดจบตามเวลา (จบแท่งที่ N หลังแท่งที่เข้า / ก่อนตลาดพัก)
#define RX_OPP    3   // ตามน้ำ: แท่งปิดสวนทิศ → ปิดตอนเปิดแท่งใหม่
#define RX_WEEK   4   // บังคับปิดก่อนตลาดปิดสัปดาห์
#define RX_SHLD   5   // ตามน้ำ: ชน SL ที่เลื่อนด้วยโล่กำไร
#define RX_BRK    6   // ตามน้ำ: ตัดจบก่อนตลาดพัก

struct RTrade {
   int      side;          // 0 = SELL (ยอดเขา) / 1 = BUY (ก้นเหว)
   int      hunt;          // เลขชุดล่า
   int      seq;           // ไม้ที่เท่าไรของชุด
   double   p_order;       // ราคา Stop
   double   peak;          // ยอดตอนถูกเกี่ยว
   long     msc_in;
   int      dir;
   double   lot;
   double   p_in, sl, sl0;
   datetime deadline;       // เวลาตัดจบ
   double   zr_in, zs_in;   // Z ตอนถูกเกี่ยว
   int      sys;            // ระบบ (0 = REG / 1 = SMA)
   double   rung_z;         // ค่า Z ของขั้นที่วาง Stop
   double   rung_px;        // Bid ตอนแตะขั้น
   double   sl_rung_px;     // ราคาขั้นถัดไป (SL = ราคานี้ ± กันชน)
   int      loss_n;         // ไม้เสียของชุดก่อนไม้นี้
   int      sub;            // ขั้นย่อยตอนเข้า (1 = ขั้น Z เอง)
   double   bar_rng;        // ความกว้างแท่ง (TF ของ Z) ตอนเข้า (ราคา)
   datetime tbar;           // ตามน้ำ: แท่งที่เข้า
   datetime tchk;           // ตามน้ำ: แท่งปิดล่าสุดที่ตรวจแท่งสวนแล้ว
   int      shl;            // ตามน้ำ: ระดับโล่ที่ถึงแล้ว (0 / 1 / 2)
   double   mfe, mae;
   long     mfe_msc;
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
double     g_rp_bhi = 0.0, g_rp_blo = 0.0;   // High / Low (Bid) ของแท่งปัจจุบันจาก tick ที่เล่นแล้ว
datetime   g_rp_blk_bar   = 0;       // แท่งล่าสุดที่นับว่างดวาง Stop เพราะแท่งเล็ก
int        g_rp_blk_n     = 0;       // จำนวนแท่งที่งดวาง Stop เพราะแท่งเล็ก (ขณะมีชุดล่ารอ Stop)
ZCache     g_rp_zc;
Hunt       g_rh[4];                  // ชุดล่าจำลอง (index = ระบบ × 2 + ฝั่ง)
int        g_rp_hunt_seq[2] = {0, 0};
int        g_rp_halts[2]  = {0, 0};       // ชุดล่าที่ถูกหยุดเพราะขาดทุนสะสมถึงเกณฑ์
Trend      g_rtr[4];                 // ตามน้ำจำลอง (index = ระบบตามน้ำ × 2 + ฝั่ง)
int        g_rp_end_n     = 0;       // ครั้งที่ Stop ถูกลบ / ไม่วางเพราะ 30 วิท้ายแท่ง (นับต่อแท่ง)
datetime   g_rp_end_bar   = 0;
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
   g_rp_b = -1; g_rp_bar_t = 0; g_rp_zc.ok = false; g_rp_bhi = 0.0; g_rp_blo = 0.0; g_rp_blk_bar = 0; g_rp_blk_n = 0;
   for(int h = 0; h < 4; h++) { HuntClear(g_rh[h]); TrendClear(g_rtr[h]); }
   g_rp_end_n = 0; g_rp_end_bar = 0;
   g_rp_hunt_seq[0] = 0; g_rp_hunt_seq[1] = 0; g_rp_halts[0] = 0; g_rp_halts[1] = 0;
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
   g_rp_bhi = 0.0; g_rp_blo = 0.0;   // แท่งใหม่: เริ่มจด High / Low ใหม่ (จาก tick ไม่ใช้ High / Low ของแท่งที่รู้ล่วงหน้า)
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


bool RDone(int r) { return (r == RX_SL || r == RX_TIME || r == RX_WEEK || r == RX_OPP || r == RX_SHLD || r == RX_BRK); }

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
   if(IsTrend(g_rt[i].sys)) return;
   int h = g_rt[i].sys * 2 + g_rt[i].side;   // ไม้ของชุดล่าที่ยังล่าอยู่ → สุทธิของชุด + นับไม้เสีย + Lot
   if(g_rh[h].active && g_rh[h].id == g_rt[i].hunt) {
      bool was = g_rh[h].halt;
      HuntAddPnl(g_rh[h], diff, reason == RX_SL, g_rt[i].sub);
      if(!was && g_rh[h].halt) g_rp_halts[g_rt[i].sys]++;
   }
}

// Stop จำลองถูกเกี่ยว (Sell Stop = Bid ≤ ราคา Stop → ได้ Bid / Buy Stop = Ask ≥ ราคา Stop → ได้ Ask, ราคากระโดด = slippage ตามจริง)
void ReplayOpen(int h, long msc, double price) {
   int i = ArraySize(g_rt);
   ArrayResize(g_rt, i + 1, 256);
   int side = h % 2;
   int dir  = SideDir(side);
   g_rt[i].side = side; g_rt[i].hunt = g_rh[h].id; g_rt[i].seq = g_rh[h].fills + 1;
   g_rt[i].p_order = g_rh[h].op; g_rt[i].peak = g_rh[h].e; g_rt[i].msc_in = msc; g_rt[i].dir = dir; g_rt[i].lot = HuntLot(g_rh[h]);
   g_rt[i].p_in = price; g_rt[i].sl = g_rh[h].osl; g_rt[i].sl0 = g_rh[h].osl; g_rt[i].deadline = ExitDeadlineAt((datetime)(msc / 1000));
   g_rt[i].zr_in = g_rp_zr; g_rt[i].zs_in = g_rp_zs;
   g_rt[i].sys = g_rh[h].sys; g_rt[i].rung_z = RungZ(g_rh[h].rung); g_rt[i].rung_px = g_rh[h].rpx; g_rt[i].sl_rung_px = g_rh[h].npx; g_rt[i].loss_n = g_rh[h].losses;
   g_rt[i].sub = g_rh[h].sub; g_rt[i].bar_rng = (g_rp_bhi > 0.0 && g_rp_blo > 0.0) ? g_rp_bhi - g_rp_blo : 0.0;
   g_rt[i].tbar = 0; g_rt[i].tchk = 0; g_rt[i].shl = 0;
   g_rt[i].mfe = 0.0; g_rt[i].mae = 0.0; g_rt[i].mfe_msc = msc;
   g_rt[i].pa_sum = 0.0; g_rt[i].pa_ms = 0.0; g_rt[i].pa_fav = 0.0; g_rt[i].pa_msc = msc;
   g_rt[i].force_close = ForceCloseTimeAt((datetime)(msc / 1000));
   g_rt[i].msc_out = 0; g_rt[i].p_out = 0.0; g_rt[i].reason = RX_OPEN; g_rt[i].pnl = 0.0; g_rt[i].usd = 0.0; g_rt[i].drawn_final = false;
   int n = ArraySize(g_ropen);
   ArrayResize(g_ropen, n + 1, 64);
   g_ropen[n] = i;
   g_lbl_ver++;
}

// Stop ตามน้ำจำลองถูกเกี่ยว (k = ระบบตามน้ำ × 2 + ฝั่ง)
void ReplayOpenTrend(int k, long msc, double price) {
   int i = ArraySize(g_rt);
   ArrayResize(g_rt, i + 1, 256);
   int side = k % 2, sys = 2 + k / 2;
   g_rt[i].side = side; g_rt[i].hunt = g_rtr[k].seq + 1; g_rt[i].seq = 1;
   g_rt[i].p_order = g_rtr[k].op; g_rt[i].peak = g_rtr[k].bop; g_rt[i].msc_in = msc; g_rt[i].dir = SideDir(side); g_rt[i].lot = NormalizeLot(InpTrLot);
   g_rt[i].p_in = price; g_rt[i].sl = g_rtr[k].osl; g_rt[i].sl0 = g_rtr[k].osl; g_rt[i].deadline = TrendDeadlineAt((datetime)(msc / 1000));
   g_rt[i].zr_in = g_rp_zr; g_rt[i].zs_in = g_rp_zs;
   g_rt[i].sys = sys; g_rt[i].rung_z = InpTrZ; g_rt[i].rung_px = g_rtr[k].lvl; g_rt[i].sl_rung_px = g_rtr[k].bop; g_rt[i].loss_n = 0;
   g_rt[i].sub = 0; g_rt[i].bar_rng = (g_rp_bhi > 0.0 && g_rp_blo > 0.0) ? g_rp_bhi - g_rp_blo : 0.0;
   g_rt[i].tbar = g_rp_bar_t; g_rt[i].tchk = g_rp_bar_t; g_rt[i].shl = 0;
   g_rt[i].mfe = 0.0; g_rt[i].mae = 0.0; g_rt[i].mfe_msc = msc;
   g_rt[i].pa_sum = 0.0; g_rt[i].pa_ms = 0.0; g_rt[i].pa_fav = 0.0; g_rt[i].pa_msc = msc;
   g_rt[i].force_close = ForceCloseTimeAt((datetime)(msc / 1000));
   g_rt[i].msc_out = 0; g_rt[i].p_out = 0.0; g_rt[i].reason = RX_OPEN; g_rt[i].pnl = 0.0; g_rt[i].usd = 0.0; g_rt[i].drawn_final = false;
   int n = ArraySize(g_ropen);
   ArrayResize(g_ropen, n + 1, 64);
   g_ropen[n] = i;
   g_lbl_ver++;
}

// ตามน้ำจำลอง: ถือไม้ของระบบ sys ฝั่ง side อยู่ไหม
bool ReplayHolding(int sys, int side) {
   for(int k = 0; k < ArraySize(g_ropen); k++) { int i = g_ropen[k]; if(g_rt[i].sys == sys && g_rt[i].side == side) return true; }
   return false;
}

// ตามน้ำจำลอง: tick แรกของแท่งใหม่ → แท่งปิดหลังแท่งที่เข้าที่ยังไม่ตรวจ ปิดสวนทิศ → ปิดที่ราคา tick นี้ (= ตอนเปิดแท่งใหม่)
void ReplayTrendBars(long msc, double bid, double ask) {
   if(g_rp_b < 1) return;
   datetime last = g_rr[g_rp_b - 1].time;   // แท่งปิดล่าสุด
   for(int k = 0; k < ArraySize(g_ropen); k++) {
      int i = g_ropen[k];
      if(!IsTrend(g_rt[i].sys) || last <= g_rt[i].tchk) continue;
      bool opp = false;
      for(int j = g_rp_b - 1; j >= 0 && g_rr[j].time > g_rt[i].tchk; j--)
         if(g_rt[i].dir == 1 ? (g_rr[j].close < g_rr[j].open) : (g_rr[j].close > g_rr[j].open)) opp = true;
      g_rt[i].tchk = last;
      if(!opp) continue;
      double fav = (g_rt[i].dir == -1) ? (g_rt[i].p_in - ask) : (bid - g_rt[i].p_in);
      ProfitAvgAdd(i, msc, fav);
      ReplayClose(i, msc, (g_rt[i].dir == -1) ? ask : bid, RX_OPP);
   }
   ReplayPruneOpen();
}

// ลบไม้ที่ปิดแล้วออกจากรายการที่ถือ
void ReplayPruneOpen() {
   int n = ArraySize(g_ropen), w = 0;
   for(int k = 0; k < n; k++) if(g_rt[g_ropen[k]].reason == RX_OPEN) g_ropen[w++] = g_ropen[k];
   if(w != n) ArrayResize(g_ropen, w);
}

// เหตุการณ์ตามเวลาระหว่าง tick ก่อนหน้า → tick นี้ (ราคาของ tick ก่อนหน้า): ตัดจบตามเวลา / บังคับปิดสุดสัปดาห์
void ReplayTimeEvents(long msc) {
   if(!g_rp_have) return;
   for(int k = 0; k < ArraySize(g_ropen); k++) {
      int  i  = g_ropen[k];
      long wk = (g_rt[i].force_close > 0) ? (long)g_rt[i].force_close * 1000 : LONG_MAX;
      long dl = (g_rt[i].deadline > 0) ? (long)g_rt[i].deadline * 1000 : LONG_MAX;   // ตามน้ำที่ไม่มีตลาดพัก = ไม่มีเวลาตัดจบ
      long at = (dl < wk) ? dl : wk;
      if(at > msc) continue;
      if(at < g_rt[i].msc_in) at = g_rt[i].msc_in;
      ReplayClose(i, at, (g_rt[i].dir == -1) ? g_rp_ask : g_rp_bid, (dl < wk) ? (IsTrend(g_rt[i].sys) ? RX_BRK : RX_TIME) : RX_WEEK);
   }
   ReplayPruneOpen();
}

// ไม้ที่ถือด้วยราคา tick: SL → กำไรสูงสุด / ต่ำสุด / เฉลี่ย → โล่กำไร (ตามน้ำ) (ตัดจบตามเวลาอยู่ใน ReplayTimeEvents)
void ReplayManageTick(long msc, double bid, double ask) {
   for(int k = 0; k < ArraySize(g_ropen); k++) {
      int    i   = g_ropen[k];
      int    d   = g_rt[i].dir;
      double fav = (d == -1) ? (g_rt[i].p_in - ask) : (bid - g_rt[i].p_in);
      double px  = (d == -1) ? ask : bid;
      if(d == -1 ? (ask >= g_rt[i].sl) : (bid <= g_rt[i].sl)) { ProfitAvgAdd(i, msc, fav); ReplayClose(i, msc, px, (g_rt[i].shl > 0) ? RX_SHLD : RX_SL); continue; }
      if(fav > g_rt[i].mfe) { g_rt[i].mfe = fav; g_rt[i].mfe_msc = msc; }
      if(IsTrend(g_rt[i].sys)) {   // โล่กำไร: กำไรสูงสุดถึงเกณฑ์ → SL ล็อกกำไร (ไม่ถอยกลับ)
         int lv = ShieldLevel(g_rt[i].mfe);
         if(lv > g_rt[i].shl) {
            g_rt[i].shl = lv;
            double nsl = ND(g_rt[i].p_in + d * ShieldLock(lv));
            if(d * (nsl - g_rt[i].sl) > 0.0) g_rt[i].sl = nsl;
         }
      }
      if(fav < g_rt[i].mae) g_rt[i].mae = fav;
      ProfitAvgAdd(i, msc, fav);
   }
   ReplayPruneOpen();
}

void ReplayTick(const MqlTick &tk) {
   double bid = tk.bid, ask = tk.ask;
   if(bid <= 0.0 || ask <= 0.0) return;
   long     msc = (long)tk.time_msc;
   datetime t   = (datetime)(msc / 1000);
   ReplayTimeEvents(msc);                 // A) ตัดจบตามเวลา / ปิดสุดสัปดาห์ (ราคาของ tick ก่อนหน้า)
   if(!ReplayBarFor(t)) return;           // B) แคช Z ของแท่งของ tick นี้
   double zr = 0.0, zs = 0.0, fit, sig, mn, ssd;
   bool   fl;
   bool   zok = ZAtPrice(g_rp_zc, bid, zr, zs, fit, sig, fl, mn, ssd);
   if(zok) { g_rp_zr = zr; g_rp_zs = zs; }
   if(bid > g_rp_bhi) g_rp_bhi = bid;
   if(g_rp_blo <= 0.0 || bid < g_rp_blo) g_rp_blo = bid;
   if(ArraySize(g_ropen) > 0) ReplayTrendBars(msc, bid, ask);    // C0) ตามน้ำ: แท่งปิดสวนทิศ → ปิดตอนเปิดแท่งใหม่
   if(ArraySize(g_ropen) > 0) ReplayManageTick(msc, bid, ask);   // C) ไม้ที่ถือ
   // D) Stop จำลอง: ถูกเกี่ยวด้วยใบที่วางไว้ก่อน tick นี้ → อัปเดตขั้น / ยอด → ลบ / วาง / ขยับ (กติกาเดียวกับ EA จริง)
   bool   near_end = NearBarEnd(t);
   bool   allowed  = (GetTimeStateAt(t) == TS_OPEN) && !NearBreak(t) && !SpreadBlocked(g_rp_spread_blk, bid, ask);
   bool   bar_ok   = BarRangeOK(g_rp_bhi, g_rp_blo);
   double stops   = (double)SymbolInfoInteger(_Symbol, SYMBOL_TRADE_STOPS_LEVEL) * _Point;
   for(int h = 0; h < 4; h++) {   // 2 ระบบ × 2 ฝั่ง ทำงานอิสระ
      int s = h % 2;
      if(!SysOn(h / 2)) continue;
      if(g_rh[h].on && (s == 0 ? bid <= g_rh[h].op : ask >= g_rh[h].op)) {
         ReplayOpen(h, msc, (s == 0) ? bid : ask);
         HuntFilled(g_rh[h]);
      }
      if(zok) HuntUpdate(g_rh[h], h / 2, s, g_rp_zr, g_rp_zs, bid, ask, t, g_rp_hunt_seq[h / 2], g_rp_zc);
      if(allowed && !near_end && !bar_ok && HuntWant(g_rh[h]) && g_rp_blk_bar != g_rp_bar_t) { g_rp_blk_bar = g_rp_bar_t; g_rp_blk_n++; }
      if(allowed && near_end && g_rh[h].on && g_rp_end_bar != g_rp_bar_t) { g_rp_end_bar = g_rp_bar_t; g_rp_end_n++; }
      if(!(allowed && !near_end && bar_ok && HuntWant(g_rh[h]))) { g_rh[h].on = false; continue; }
      double p = ND(HuntStopPx(g_rh[h], s)), sl = ND(HuntSLPx(g_rh[h], s)), tp = 0.0;
      if(!HuntStopValid(s, p, sl, bid, ask, stops)) continue;
      if(g_rh[h].on && !HuntNeedMove(g_rh[h], s, p, sl, tp, msc)) continue;
      g_rh[h].on = true; g_rh[h].op = p; g_rh[h].osl = sl; g_rh[h].otp = tp; g_rh[h].next_mod = msc + (long)InpStopModSec * 1000;
   }
   for(int k = 0; k < 4; k++) {   // ตามน้ำ 2 ระบบ × 2 ฝั่ง: Stop ที่ Z ±InpTrZ ของแท่ง, SL = ราคาเปิดแท่ง
      int s = k % 2, sys = 2 + k / 2;
      if(!SysOn(sys)) continue;
      if(g_rtr[k].on && (s == 0 ? bid <= g_rtr[k].op : ask >= g_rtr[k].op)) {
         ReplayOpenTrend(k, msc, (s == 0) ? bid : ask);
         TrendFilled(g_rtr[k]);
      }
      if(g_rp_b >= 0) TrendBar(g_rtr[k], k / 2, s, g_rp_bar_t, g_rr[g_rp_b].open, g_rp_zc);
      if(!(allowed && !near_end && TrendWant(g_rtr[k]) && !ReplayHolding(sys, s))) { g_rtr[k].on = false; continue; }
      double p = ND(g_rtr[k].lvl), sl = ND(g_rtr[k].bop);
      if(!HuntStopValid(s, p, sl, bid, ask, stops)) continue;
      g_rtr[k].on = true; g_rtr[k].op = p; g_rtr[k].osl = sl;
   }
   g_rp_bid = bid; g_rp_ask = ask; g_rp_msc = msc;
   g_rp_have = true;
   g_rp_ticks++;
}

string ReplayReasonName(int r) {
   switch(r) {
      case RX_SL:    return "SL";
      case RX_TIME:  return "ตัดจบแท่ง";
      case RX_WEEK:  return "ปิดสัปดาห์";
      case RX_OPP:   return "แท่งสวน";
      case RX_SHLD:  return "โล่";
      case RX_BRK:   return "ก่อนตลาดพัก";
   }
   return "ถืออยู่";
}

string ReplayReasonCode(int r) {
   switch(r) {
      case RX_SL:    return "SL";
      case RX_TIME:  return "BAREND";
      case RX_WEEK:  return "WEEKCLOSE";
      case RX_OPP:   return "OPPBAR";
      case RX_SHLD:  return "SHIELD";
      case RX_BRK:   return "BREAK";
   }
   return "OPEN";
}

// มาร์กไม้จำลอง: ลูกศรเข้า + เส้นเข้า→ออก ทุกไม้ (ชี้ดูรายละเอียด) + ป้ายข้อความ (ระบบ S/B#ชุด-ไม้ที่) เฉพาะไม้สุดท้ายของแท่ง (TF ตัดจบ) ต่อระบบ
//   สีลูกศร / ป้าย = สีของระบบ + ฝั่ง | เส้นเข้า→ออก สีตามกำไร / ขาดทุน, REG ประ / SMA จุด
void DrawReplayTrade(int i, bool show_text, int cnt, int nopen, double usd_bar) {
   bool     is_sell = (g_rt[i].dir == -1);
   int      sy      = g_rt[i].sys;
   string   tag     = IsTrend(sy) ? StringFormat("%s %s#%d", SysTxt(sy), (is_sell ? "S" : "B"), g_rt[i].hunt)
                                      : StringFormat("%s %s#%d-%d", SysTxt(sy), (is_sell ? "S" : "B"), g_rt[i].hunt, g_rt[i].seq);
   int      r       = g_rt[i].reason;
   datetime t_in    = (datetime)(g_rt[i].msc_in / 1000);
   string   id      = IntegerToString(g_rt[i].msc_in) + "_" + IntegerToString(i);
   int      shift   = iBarShift(_Symbol, InpExit_Timeframe, t_in, false);
   bool     open    = (r == RX_OPEN);
   color    clr     = SysColor(sy, g_rt[i].side);   // สีของระบบ + ฝั่ง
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
         ObjectSetInteger(0, nl, OBJPROP_STYLE, (sy == 0) ? STYLE_DASH : (sy == 1) ? STYLE_DOT : (sy == 2) ? STYLE_DASHDOT : STYLE_DASHDOTDOT);   // REG ประ / SMA จุด / TR-REG ประจุด / TR-SMA ประจุดจุด
         ObjectSetInteger(0, nl, OBJPROP_RAY_RIGHT, false);
         ObjectSetInteger(0, nl, OBJPROP_SELECTABLE, false);
         ObjectSetInteger(0, nl, OBJPROP_HIDDEN, true);
      }
      ObjectSetInteger(0, nl, OBJPROP_COLOR, (g_rt[i].pnl > 0.0) ? InpClrSimWin : InpClrSimLoss);
   }
   string tip = StringFormat("จำลอง %s %s STOP %.2f lot @ %s → ได้ %s (%s, %s ของแท่ง) | ยอด %s | SL %s | ตัดจบ %s | Z ตอนเกี่ยว R %+.2f / S %+.2f",
                             tag, (is_sell ? "SELL" : "BUY"), g_rt[i].lot, DoubleToString(g_rt[i].p_order, _Digits), DoubleToString(g_rt[i].p_in, _Digits),
                             TimeToString(t_in, TIME_DATE|TIME_SECONDS), BarMinText(t_in), DoubleToString(g_rt[i].peak, _Digits), DoubleToString(g_rt[i].sl0, _Digits),
                             (g_rt[i].deadline > 0 ? TimeToString(g_rt[i].deadline, TIME_MINUTES|TIME_SECONDS) : "-"), g_rt[i].zr_in, g_rt[i].zs_in);
   if(IsTrend(sy))
      tip += StringFormat(" | ตามน้ำ %s %s%.1f @ %s | SL = เปิดแท่ง %s (ห่าง %.0f) | ออกเมื่อแท่งสวนทิศ | โล่ที่ถึง %d (SL ตอนนี้ %s)", SysZTxt(sy), (is_sell ? "−" : "+"), g_rt[i].rung_z,
                          DoubleToString(g_rt[i].rung_px, _Digits), DoubleToString(g_rt[i].sl0, _Digits), PriceToPts(MathAbs(g_rt[i].p_in - g_rt[i].sl0)), g_rt[i].shl,
                          DoubleToString(g_rt[i].sl, _Digits));
   else
      tip += StringFormat(" | ขั้น Z %.1f%s (%s) แตะที่ %s → SL ที่ขั้นถัดไป %s | ไม้เสียของชุดก่อนไม้นี้ %d | แท่งกว้าง %.0f", g_rt[i].rung_z,
                          (g_rt[i].sub > 1 ? "·" + IntegerToString(g_rt[i].sub) : ""), SysZTxt(sy),
                          DoubleToString(g_rt[i].rung_px, _Digits), DoubleToString(g_rt[i].sl_rung_px, _Digits), g_rt[i].loss_n, PriceToPts(g_rt[i].bar_rng));
   if(!open)
      tip += StringFormat("\nออก %s @ %s (%s) | %+.0f จุด | $%+.2f | ถือ %s | กำไรต่ำสุด %+.0f / สูงสุด %+.0f / เฉลี่ย %+.0f",
                          ReplayReasonName(r), DoubleToString(g_rt[i].p_out, _Digits), TimeToString((datetime)(g_rt[i].msc_out / 1000), TIME_DATE|TIME_SECONDS),
                          g_rt[i].pnl, g_rt[i].usd, ShortSec((g_rt[i].msc_out - g_rt[i].msc_in) / 1000), PriceToPts(g_rt[i].mae), PriceToPts(g_rt[i].mfe),
                          ProfitAvgPts(i));
   ObjectSetString(0, na, OBJPROP_TOOLTIP, tip);
   if(!open) ObjectSetString(0, nl, OBJPROP_TOOLTIP, tip);
   if(show_text) {   // ป้ายข้อความ: เฉพาะไม้สุดท้ายของแท่ง + สรุปทั้งแท่ง
      if(ObjectFind(0, nt) < 0) {
         ObjectCreate(0, nt, OBJ_TEXT, 0, t_in, g_rt[i].p_in);
         ObjectSetString(0,  nt, OBJPROP_FONT, "Arial");
         ObjectSetInteger(0, nt, OBJPROP_FONTSIZE, 7);
         ObjectSetInteger(0, nt, OBJPROP_ANCHOR, ANCHOR_RIGHT);
         ObjectSetInteger(0, nt, OBJPROP_SELECTABLE, false);
         ObjectSetInteger(0, nt, OBJPROP_HIDDEN, true);
         g_lbl_ver++;
      }
      ObjectSetInteger(0, nt, OBJPROP_COLOR, clr);
      string mfe_s = StringFormat(" | สูงสุด %+.0f @%s", PriceToPts(g_rt[i].mfe), ShortSec((g_rt[i].mfe_msc - g_rt[i].msc_in) / 1000));
      string bar_s = StringFormat(" (%s แท่งนี้ %d ไม้ รวม $%+.2f%s)", SysTxt(sy), cnt, usd_bar, (nopen > 0 ? StringFormat(" ถืออยู่ %d", nopen) : ""));
      string text  = open ? StringFormat("%s %.2f | %s | ถืออยู่%s%s   ", tag, g_rt[i].lot, BarMinText(t_in), mfe_s, bar_s)
                          : StringFormat("%s %.2f | %s | %s%s %+.0f ($%+.2f)%s%s   ", tag, g_rt[i].lot, BarMinText(t_in), ReplayReasonName(r),
                                         (r == RX_SHLD ? StringFormat(" +%.0f", PriceToPts(ShieldLock(g_rt[i].shl))) : ""), g_rt[i].pnl, g_rt[i].usd, mfe_s, bar_s);
      if(ObjectGetString(0, nt, OBJPROP_TEXT) != text) { ObjectSetString(0, nt, OBJPROP_TEXT, text); g_lbl_ver++; }
      ObjectSetString(0, nt, OBJPROP_TOOLTIP, tip);
   }
   else if(ObjectFind(0, nt) >= 0) { ObjectDelete(0, nt); g_lbl_ver++; }   // ไม่ใช่ไม้สุดท้ายของแท่งแล้ว → ลบป้ายข้อความ (ลูกศร / เส้นยังอยู่)
   g_rt[i].drawn_final = (!open && shift > 0 && nopen == 0);
}

void ReplayDraw() {
   int  n  = ArraySize(g_rt);
   long tf = PeriodSeconds(InpExit_Timeframe);
   if(tf <= 0) tf = 900;
   int    cnt[4], nop[4], last[4];
   double ub[4];
   int    i  = 0;
   while(i < n) {   // ไม้เรียงตามเวลาเข้า → ไม้ของแท่งเดียวกันอยู่ติดกัน | ป้ายข้อความแยกต่อระบบ
      long bar = (g_rt[i].msc_in / 1000) / tf;
      int  j   = i;
      bool fin = true;
      for(int y = 0; y < 4; y++) { cnt[y] = 0; nop[y] = 0; last[y] = -1; ub[y] = 0.0; }
      while(j < n && (g_rt[j].msc_in / 1000) / tf == bar) {
         int y = g_rt[j].sys;
         if(!g_rt[j].drawn_final) fin = false;
         cnt[y]++; last[y] = j;
         if(g_rt[j].reason == RX_OPEN) nop[y]++; else ub[y] += g_rt[j].usd;
         j++;
      }
      if(!fin) for(int k = i; k < j; k++) { int y = g_rt[k].sys; DrawReplayTrade(k, k == last[y], cnt[y], nop[y], ub[y]); }
      i = j;
   }
}

// สถิติของระบบ y (0 = REG / 1 = SMA) | y < 0 = รวมทั้งสองระบบ (บรรทัดเดียว)
string ReplayStatsFor(int y) {
   int    n = 0, w = 0, c_sl = 0, c_tm = 0, c_wk = 0, tm_w = 0, streak = 0, max_streak = 0, op = 0, sn0 = 0, sn1 = 0;
   double tm_pts = 0.0, tm_usd = 0.0, sl_pts = 0.0, usd = 0.0, peak = 0.0, dd = 0.0, su0 = 0.0, su1 = 0.0;
   int    hsz = (y < 0) ? 1 : g_rp_hunt_seq[y] + 1;
   int    hn[], hl[];
   double hu[], hz[];
   ArrayResize(hn, hsz); ArrayResize(hu, hsz); ArrayResize(hl, hsz); ArrayResize(hz, hsz);
   ArrayInitialize(hn, 0); ArrayInitialize(hu, 0.0); ArrayInitialize(hl, 0); ArrayInitialize(hz, 0.0);
   int    wz_n = 0, sb_n = 0, sb_w = 0, c_op = 0, c_sh = 0, c_br = 0, lp_n = 0;
   double sb_usd = 0.0, lot_max = 0.0, lp_usd = 0.0;
   double wz_sum = 0.0;
   for(int i = 0; i < ArraySize(g_rt); i++) {
      if(y >= 0 && g_rt[i].sys != y) continue;
      if(g_rt[i].reason == RX_OPEN) { op++; continue; }
      if(!RDone(g_rt[i].reason)) continue;
      n++; usd += g_rt[i].usd;
      if(g_rt[i].usd > 0.0) { w++; streak = 0; }
      else if(++streak > max_streak) max_streak = streak;
      if(usd > peak) peak = usd;
      if(usd - peak < dd) dd = usd - peak;
      if(g_rt[i].side == 0) { sn0++; su0 += g_rt[i].usd; } else { sn1++; su1 += g_rt[i].usd; }
      int h = g_rt[i].hunt;
      if(y >= 0 && h >= 0 && h < hsz) {
         hn[h]++; hu[h] += g_rt[i].usd;
         if(g_rt[i].pnl < 0.0) hl[h]++;
         if(g_rt[i].rung_z > hz[h]) hz[h] = g_rt[i].rung_z;
      }
      if(g_rt[i].pnl > 0.0) { wz_n++; wz_sum += g_rt[i].rung_z; }
      if(g_rt[i].sub > 1) { sb_n++; sb_usd += g_rt[i].usd; if(g_rt[i].pnl > 0.0) sb_w++; }
      if(g_rt[i].lot > lot_max) lot_max = g_rt[i].lot;
      if(g_rt[i].lot > NormalizeLot(InpLot) + 1e-8) { lp_n++; lp_usd += g_rt[i].usd; }
      switch(g_rt[i].reason) {
         case RX_SL:    c_sl++; sl_pts += g_rt[i].pnl; break;
         case RX_TIME:  c_tm++; tm_pts += g_rt[i].pnl; tm_usd += g_rt[i].usd; if(g_rt[i].pnl > 0.0) tm_w++; break;
         case RX_WEEK:  c_wk++; break;
         case RX_OPP:   c_op++; break;
         case RX_SHLD:  c_sh++; break;
         case RX_BRK:   c_br++; break;
      }
   }
   if(y < 0)
      return StringFormat("\n   รวมทุกระบบ: %d ไม้ | ชนะ %.0f%% | กำไรสุทธิ $%+.2f | DD $%.2f | SL %d ตัดจบแท่ง %d แท่งสวน %d โล่ %d ก่อนพัก %d ปิดสัปดาห์ %d | ถืออยู่ %d",
                          n, (n > 0 ? 100.0 * w / n : 0.0), usd, dd, c_sl, c_tm, c_op, c_sh, c_br, c_wk, op);
   int    hc = 0, hmax = 0, hrec = 0, lmax = 0, lsum = 0;
   double hworst = 0.0, zsum = 0.0, zmax = 0.0;
   for(int h = 1; h < hsz; h++) {
      if(hn[h] == 0) continue;
      hc++;
      if(hu[h] >= 0.0) hrec++;
      lsum += hl[h]; if(hl[h] > lmax) lmax = hl[h];
      zsum += hz[h]; if(hz[h] > zmax) zmax = hz[h];
      if(hn[h] > hmax)   hmax   = hn[h];
      if(hu[h] < hworst) hworst = hu[h];
   }
   string s = StringFormat("\n   [%s%s] %d ไม้ | ชนะ %.0f%% | กำไรสุทธิ $%+.2f | DD $%.2f | SL %d ตัดจบแท่ง %d ปิดสัปดาห์ %d | ถืออยู่ %d",
                           SysTxt(y), (SysOn(y) ? "" : " ปิดระบบ"), n, (n > 0 ? 100.0 * w / n : 0.0), usd, dd, c_sl, c_tm, c_wk, op);
   s += StringFormat("\n      SELL %d ไม้ $%+.2f | BUY %d ไม้ $%+.2f | ตัดจบแท่ง: กำไร %d / ขาดทุน-เสมอ %d เฉลี่ย %+.0f จุด ($%+.2f) | SL เฉลี่ย %+.0f จุด",
                     sn0, su0, sn1, su1, tm_w, c_tm - tm_w, (c_tm > 0 ? tm_pts / c_tm : 0.0), (c_tm > 0 ? tm_usd / c_tm : 0.0), (c_sl > 0 ? sl_pts / c_sl : 0.0));
   s += StringFormat("\n      ชุดล่าที่มีไม้ %d ชุด (สุทธิ ≥ 0: %d = %.0f%%) | ไม้ต่อชุด เฉลี่ย %.1f สูงสุด %d | เสียติดกันสูงสุด %d ไม้ | ชุดแย่สุด $%+.2f%s",
                     hc, hrec, (hc > 0 ? 100.0 * hrec / hc : 0.0), (hc > 0 ? (double)n / hc : 0.0), hmax, max_streak, hworst,
                     ((InpHuntMaxLoss_Pts > 0.0 || InpHuntMaxLosses > 0) ? StringFormat(" | หยุดชุด %d ครั้ง", g_rp_halts[y]) : ""));
   s += StringFormat("\n      ขั้นบันได: ไม้เสียต่อชุด เฉลี่ย %.1f สูงสุด %d | ขั้นสูงสุดที่วางไม้ต่อชุด เฉลี่ย Z %.1f สูงสุด Z %.1f | ไม้กำไร %d ไม้ เข้าที่ขั้นเฉลี่ย Z %.2f | ไม้จากขั้นย่อย %d ไม้ ชนะ %d สุทธิ $%+.2f",
                     (hc > 0 ? (double)lsum / hc : 0.0), lmax, (hc > 0 ? zsum / hc : 0.0), zmax, wz_n, (wz_n > 0 ? wz_sum / wz_n : 0.0), sb_n, sb_w, sb_usd);
   s += StringFormat("\n      Lot: สูงสุดที่ใช้ %.2f | ไม้ที่ Lot > %.2f (หลังโดน SL) %d ไม้ สุทธิ $%+.2f", lot_max, NormalizeLot(InpLot), lp_n, lp_usd);
   return s;
}

// สถิติระบบตามน้ำ y (2 = TR-REG / 3 = TR-SMA)
string TrendStatsFor(int y) {
   int    n = 0, w = 0, c_sl = 0, c_op = 0, c_sh = 0, c_br = 0, c_wk = 0, op = 0, sn0 = 0, sn1 = 0, r1 = 0, r2 = 0;
   double usd = 0.0, peak = 0.0, dd = 0.0, su0 = 0.0, su1 = 0.0, pts = 0.0, mfe_sum = 0.0;
   for(int i = 0; i < ArraySize(g_rt); i++) {
      if(g_rt[i].sys != y) continue;
      if(g_rt[i].reason == RX_OPEN) { op++; continue; }
      if(!RDone(g_rt[i].reason)) continue;
      n++; usd += g_rt[i].usd; pts += g_rt[i].pnl; mfe_sum += PriceToPts(g_rt[i].mfe);
      if(g_rt[i].usd > 0.0) w++;
      if(usd > peak) peak = usd;
      if(usd - peak < dd) dd = usd - peak;
      if(g_rt[i].side == 0) { sn0++; su0 += g_rt[i].usd; } else { sn1++; su1 += g_rt[i].usd; }
      if(g_rt[i].shl >= 1) r1++;
      if(g_rt[i].shl >= 2) r2++;
      switch(g_rt[i].reason) {
         case RX_SL:   c_sl++; break;
         case RX_OPP:  c_op++; break;
         case RX_SHLD: c_sh++; break;
         case RX_BRK:  c_br++; break;
         case RX_WEEK: c_wk++; break;
      }
   }
   string s = StringFormat("\n   [%s%s] %d ไม้ | ชนะ %.0f%% | กำไรสุทธิ $%+.2f | DD $%.2f | SL %d แท่งสวน %d โล่ %d ก่อนพัก %d ปิดสัปดาห์ %d | ถืออยู่ %d",
                           SysTxt(y), (SysOn(y) ? "" : " ปิดระบบ"), n, (n > 0 ? 100.0 * w / n : 0.0), usd, dd, c_sl, c_op, c_sh, c_br, c_wk, op);
   s += StringFormat("\n      SELL %d ไม้ $%+.2f | BUY %d ไม้ $%+.2f | เฉลี่ย %+.0f จุด/ไม้ | กำไรสูงสุดเฉลี่ย %+.0f | ถึงโล่ 1: %d ไม้ / โล่ 2: %d ไม้",
                     sn0, su0, sn1, su1, (n > 0 ? pts / n : 0.0), (n > 0 ? mfe_sum / n : 0.0), r1, r2);
   return s;
}

// สรุป: รวมทุกระบบ + แยกระบบ (ผลรวม / แยกฝั่ง / ตัดจบ vs SL / สถิติชุดล่า / ขั้นบันได / Lot) + ตามน้ำ
string ReplayStatsText() {
   if(!InpShowReplay) return "";
   string s = StringFormat("🧪 Replay %d วัน: %s", InpReplayDays, g_rp_status) + ReplayStatsFor(-1) + ReplayStatsFor(0) + ReplayStatsFor(1) + TrendStatsFor(2) + TrendStatsFor(3);
   if(InpMinBarRange_Pts > 0.0) s += StringFormat("\n   กรองแท่งเล็ก (< %.0f จุด): งดวาง Stop %d แท่ง (ขณะมีชุดล่ารอ Stop)", InpMinBarRange_Pts, g_rp_blk_n);
   if(InpNoStopBarEnd_Sec > 0) s += StringFormat("\n   งด Stop %d วิท้ายแท่ง: ลบ Stop ชุดล่าที่วางอยู่ %d แท่ง", InpNoStopBarEnd_Sec, g_rp_end_n);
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
   FileWriteString(h, "hunt_id,seq,side,time_in,stop_price,peak,price_in,lot,sl_init,sl_init_pts,exit_deadline,zreg_in,zsma_in,rung_z,system,rung_px,sl_rung_px,loss_count,sub_rung,bar_range_pts,shield_level," +
                      "time_out,exit,hold_sec,pnl_pts,usd,profit_min_pts,profit_max_pts,profit_avg_pts,profit_max_sec\r\n");
   for(int i = 0; i < ArraySize(g_rt); i++) {
      if(!RDone(g_rt[i].reason)) continue;
      string ln = StringFormat("%d,%d,%s,%s,%s,%s,%s,%.2f,%s,%.0f,%s,%.3f,%.3f,",
                               g_rt[i].hunt, g_rt[i].seq, (g_rt[i].dir == -1 ? "SELL" : "BUY"),
                               TimeToString((datetime)(g_rt[i].msc_in / 1000), TIME_DATE|TIME_SECONDS), DoubleToString(g_rt[i].p_order, _Digits),
                               DoubleToString(g_rt[i].peak, _Digits), DoubleToString(g_rt[i].p_in, _Digits), g_rt[i].lot,
                               DoubleToString(g_rt[i].sl0, _Digits), PriceToPts(MathAbs(g_rt[i].sl0 - g_rt[i].p_in)),
                               (g_rt[i].deadline > 0 ? TimeToString(g_rt[i].deadline, TIME_DATE|TIME_SECONDS) : ""), g_rt[i].zr_in, g_rt[i].zs_in);
      ln += StringFormat("%.1f,%s,%s,%s,%d,%d,%.0f,%d,", g_rt[i].rung_z, SysTxt(g_rt[i].sys), DoubleToString(g_rt[i].rung_px, _Digits),
                         DoubleToString(g_rt[i].sl_rung_px, _Digits), g_rt[i].loss_n, g_rt[i].sub, PriceToPts(g_rt[i].bar_rng), g_rt[i].shl);
      ln += StringFormat("%s,%s,%d,%.0f,%.2f,%.0f,%.0f,%.0f,%d\r\n",
                         TimeToString((datetime)(g_rt[i].msc_out / 1000), TIME_DATE|TIME_SECONDS), ReplayReasonCode(g_rt[i].reason),
                         (int)((g_rt[i].msc_out - g_rt[i].msc_in) / 1000), g_rt[i].pnl, g_rt[i].usd,
                         PriceToPts(g_rt[i].mae), PriceToPts(g_rt[i].mfe), ProfitAvgPts(i), (int)((g_rt[i].mfe_msc - g_rt[i].msc_in) / 1000));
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
   if(g_rp_caught) ReplayTimeEvents(now_msc);   // เวลาผ่านไปโดยไม่มี tick (ตัดจบตามเวลา / ปิดสัปดาห์)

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



// บรรทัดสถานะชุดล่า h (ระบบ × 2 + ฝั่ง) บน Dashboard
string HuntLine(int h) {
   int    s    = h % 2, sy = h / 2;
   string side = SysTxt(sy) + ((s == 0) ? " ↑ SELL (ยอดเขา)" : " ↓ BUY (ก้นเหว)");
   if(!SysOn(sy)) return side + " : ปิดระบบ";
   if(!g_h[h].active) return StringFormat("%s : รอ %s %s%.1f", side, SysZTxt(sy), (s == 0 ? "≥ +" : "≤ −"), InpHuntStartZ);
   string st = StringFormat("%s : ล่าอยู่ ชุด %d (เริ่ม %s)", side, g_h[h].id, TimeToString(g_h[h].start, TIME_MINUTES));
   if(g_h[h].rung < 0) return st + " | รอแตะขั้นแรก";
   st += StringFormat(" | 🪜 ขั้น Z %s (แตะ %s) → ขั้นถัดไป Z %s @ %s (ห่าง %.0f) | ยอดในขั้น %s | ยอดชุด %s", RungTxt(g_h[h]), DoubleToString(g_h[h].rpx, _Digits), NextTxt(g_h[h]),
                      DoubleToString(g_h[h].npx, _Digits), PriceToPts(MathAbs(g_h[h].npx - g_h[h].rpx)), DoubleToString(g_h[h].e, _Digits), DoubleToString(g_h[h].top, _Digits));
   if(g_h[h].subn > 1)
      st += StringFormat(" | ขั้นย่อย %d/%d ห่าง %.0f (ขั้น Z %.1f จริง @ %s)", g_h[h].sub, g_h[h].subn, PriceToPts(g_h[h].sstep), RungZ(g_h[h].rung + 1), DoubleToString(g_h[h].zpx, _Digits));
   st += StringFormat(" | ไม้ชุดนี้ %d เสีย %d%s", g_h[h].fills, g_h[h].losses, (InpHuntMaxLosses > 0 ? StringFormat(" / %d", InpHuntMaxLosses) : ""));
   st += StringFormat(" | สุทธิชุด %+.0f | Lot ไม้ถัดไป %.2f%s", PriceToPts(g_h[h].net), HuntLot(g_h[h]), (g_h[h].lotn > 0 ? StringFormat(" (SL +%d)", g_h[h].lotn) : ""));
   if(g_h[h].halt) return st + StringFormat(" | ⛔ หยุดชุด: เสีย %d ไม้ / ขาดทุนสะสม %.0f จุด (รอจบชุด %s ≤ %.1f)", g_h[h].losses, PriceToPts(MathMax(0.0, -g_h[h].net)), SysZTxt(sy), InpHuntEndZ);
   if(g_h[h].tk != 0)      st += StringFormat(" | 📌 Stop %s SL %s", DoubleToString(g_h[h].op, _Digits), DoubleToString(g_h[h].osl, _Digits));
   else if(!g_h[h].armed)  st += " | ⏳ ขั้นนี้เข้าไม้แล้ว รอขั้นถัดไป";
   else                    st += " | รอวาง Stop " + DoubleToString(HuntStopPx(g_h[h], s), _Digits) + " (ติดสเปรด / เวลา / ใกล้ตลาดพัก / แท่งเล็ก / 30 วิท้ายแท่ง / ราคาเลยจุด Stop)";
   return st;
}

// บรรทัดสถานะตามน้ำ k (ระบบตามน้ำ × 2 + ฝั่ง) บน Dashboard
string TrendLine(int k, const int &pc[]) {
   int    s = k % 2, sys = 2 + k / 2;
   string side = SysTxt(sys) + ((s == 1) ? " ↑ BUY" : " ↓ SELL");
   if(!SysOn(sys)) return side + " : ปิดระบบ";
   string st = side + StringFormat(" : แท่งนี้ %s %s%.1f", SysZTxt(sys), (s == 1 ? "+" : "−"), InpTrZ);
   if(g_t[k].lvl <= 0.0) return st + " → หาระดับไม่ได้ (รอข้อมูล)";
   st += StringFormat(" @ %s SL เปิดแท่ง %s (ห่าง %.0f) | เข้าแล้ว %d ไม้", DoubleToString(g_t[k].lvl, _Digits), DoubleToString(g_t[k].bop, _Digits),
                      PriceToPts(MathAbs(g_t[k].lvl - g_t[k].bop)), g_t[k].seq);
   if(pc[sys * 2 + s] > 0)  return st + " | 🌊 ถือไม้อยู่ (ไม่วางเพิ่ม)";
   if(g_t[k].done)          return st + " | ⏳ แท่งนี้เข้าแล้ว รอแท่งถัดไป";
   if(g_t[k].skip)          return st + StringFormat(" | ⛔ งดแท่งนี้ (ราคาเปิดเลยระดับ / SL < %.0f)", InpTrMinSL_Pts);
   if(g_t[k].tk != 0)       return st + " | 📌 วาง Stop แล้ว";
   return st + " | รอวาง Stop (ติดสเปรด / เวลา / ใกล้ตลาดพัก / 30 วิท้ายแท่ง / ราคาเลยระดับ)";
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
         long left = (long)(g_pm[k].deadline - now);
         if(IsTrend(g_pm[k].sys)) {
            int lv = ShieldLevel(g_pm[k].mfe);
            st = StringFormat(" | สูงสุด %+.0f | 🛡️ %s | ออกเมื่อแท่งสวนทิศ%s", PriceToPts(g_pm[k].mfe),
                              (lv > 0 ? StringFormat("โล่ %d ล็อก +%.0f", lv, PriceToPts(ShieldLock(lv))) : StringFormat("ยังไม่ถึงโล่ (%.0f)", InpTrShield1_Trig)),
                              (g_pm[k].deadline > 0 ? StringFormat(" / ก่อนพัก %s", TimeToString(g_pm[k].deadline, TIME_MINUTES)) : ""));
         } else
            st = StringFormat(" | สูงสุด %+.0f | ⏱️ ตัดจบ %s (อีก %s)", PriceToPts(g_pm[k].mfe), TimeToString(g_pm[k].deadline, TIME_MINUTES|TIME_SECONDS),
                              FormatDuration(left > 0 ? left : 0));
         break;
      }
      out += StringFormat("\n  #%I64u [%s] %s %s %.2f @ %s | กำไร %+.0f จุด | SL %s | ถือ %s%s", ticket, SysTxt(MagicSys(PositionGetInteger(POSITION_MAGIC))), PositionGetString(POSITION_COMMENT),
                          (is_buy ? "BUY" : "SELL"), PositionGetDouble(POSITION_VOLUME), DoubleToString(open, _Digits), prof,
                          DoubleToString(PositionGetDouble(POSITION_SL), _Digits), FormatDuration((long)(now - opened)), st);
   }
   return out;
}

void UpdateDashboard(int ts, datetime now) {
   if(!g_draw || !InpShowDashboard) return;
   double bid = SymbolInfoDouble(_Symbol, SYMBOL_BID), ask = SymbolInfoDouble(_Symbol, SYMBOL_ASK);
   int pc[];
   CountPositions(pc);
   string msg = StringFormat("=== 📊 7-Lines Counter EA v18.40 — สวน 2 ระบบ: REG (Z_reg, Magic %I64d) %s / SMA (Z_SMA, Magic %I64d) %s — Stop ขั้นบันได Z (เริ่ม Z ≥ %.1f ทุก %.1f Z ห่างขั้น ≥ %.0f | ขั้นย่อย: %s | แท่ง ≥ %.0f | จบ Z ≤ %.1f | Stop ห่างยอดในขั้น %.0f | SL ขั้นถัดไป ± %.0f | Lot %.2f +%.2f ต่อ SL (สูงสุด %s) | ตัดจบ: %s / ก่อนตลาดพัก %d วิ | หยุดชุด: เสีย %s ไม้ / ขาดทุนสะสม %s) ===\n",
                             SysMagic(0), (InpUseReg ? "เปิด" : "ปิด"), SysMagic(1), (InpUseSma ? "เปิด" : "ปิด"),
                             InpHuntStartZ, InpRungStep_Z, InpRungMinGap_Pts,
                             (SubGap() > 0.0 ? StringFormat("เปิด SL ≤ %.0f", InpMaxRisk_Pts) : "ปิด"), InpMinBarRange_Pts,
                             InpHuntEndZ, InpStopDist_Pts, InpSLBuffer_Pts, NormalizeLot(InpLot), InpLotStep, (InpLotMax > 0.0 ? DoubleToString(InpLotMax, 2) : "ไม่จำกัด"),
                             (InpExitBars == 0 ? "เปิดแท่ง " + StringSubstr(EnumToString(InpExit_Timeframe), 7) + " ใหม่" : StringFormat("จบแท่ง %s ที่ %d หลังแท่งเข้า", StringSubstr(EnumToString(InpExit_Timeframe), 7), InpExitBars)),
                             InpExitBeforeBreak_Sec,
                             (InpHuntMaxLosses > 0 ? IntegerToString(InpHuntMaxLosses) : "ไม่จำกัด"),
                             (InpHuntMaxLoss_Pts > 0.0 ? DoubleToString(InpHuntMaxLoss_Pts, 0) : "ไม่จำกัด"));
   msg += g_z_valid ? StringFormat("Z (%s, %d) : Z_reg %+.2f (กลาง %s, σ %.0f จุด%s) | Z_SMA %+.2f (SMA20 %s, σ %.0f จุด) | F %+.2f\n",
                                   EnumToString(InpZ_Timeframe), InpZ_Period, g_z_reg, DoubleToString(g_center, _Digits), PriceToPts(g_sigma),
                                   (g_sigma_floor ? " พื้น" : ""), g_z_sma, DoubleToString(g_sma_mean, _Digits), PriceToPts(g_sma_sd), g_bar0_fz)
                    : "Z : รอข้อมูลแท่งเทียน...\n";
   msg += StringFormat("ตามน้ำ : TR-REG (Magic %I64d) %s / TR-SMA (Magic %I64d) %s — Stop ที่ Z ±%.1f ฝั่งละ 1 ไม้ต่อแท่ง, SL เปิดแท่ง (≥ %.0f), Lot %.2f, ออกเมื่อแท่งสวนทิศ, โล่ %.0f→+%.0f / %.0f→+%.0f\n",
                       SysMagic(2), (InpUseTrReg ? "เปิด" : "ปิด"), SysMagic(3), (InpUseTrSma ? "เปิด" : "ปิด"), InpTrZ, InpTrMinSL_Pts, NormalizeLot(InpTrLot),
                       InpTrShield1_Trig, InpTrShield1_Lock, InpTrShield2_Trig, InpTrShield2_Lock);
   if(InpNoStopBarEnd_Sec > 0 && NearBarEnd(now)) msg += StringFormat("⏳ %d วินาทีสุดท้ายของแท่ง: งดวาง Stop ทุกระบบ\n", InpNoStopBarEnd_Sec);
   if(InpMinBarRange_Pts > 0.0) {
      bool bok = BarRangeOK(g_bar0_hi, g_bar0_lo);
      msg += StringFormat("แท่ง %s นี้ : กว้าง %.0f / %.0f จุด %s\n", StringSubstr(EnumToString(InpZ_Timeframe), 7),
                          (g_bar0_hi > 0.0 && g_bar0_lo > 0.0 ? PriceToPts(g_bar0_hi - g_bar0_lo) : 0.0), InpMinBarRange_Pts,
                          (bok ? "✅ วาง Stop ได้" : "⛔ งดวาง Stop (แท่งเล็ก)"));
   }
   for(int h = 0; h < 4; h++) msg += HuntLine(h) + "\n";
   for(int k = 0; k < 4; k++) msg += TrendLine(k, pc) + "\n";
   msg += StringFormat("ไม้ที่ถือ : REG SELL %d / BUY %d | SMA SELL %d / BUY %d | TR-REG SELL %d / BUY %d | TR-SMA SELL %d / BUY %d | สเปรด %.0f / %.0f จุด%s\n",
                       pc[0], pc[1], pc[2], pc[3], pc[4], pc[5], pc[6], pc[7], PriceToPts(ask - bid), InpMaxSpread_Pts,
                       (g_spread_blk ? " ⛔ สเปรดกว้าง: ลบ Stop ชั่วคราว (ยอดยังจดต่อ)" : ""));
   msg += "เวลาตลาด : " + TimeStateText(ts, now);
   datetime be = BreakCloseAt(now);
   if(be > now) msg += StringFormat(" | ตลาดพักถัดไป %s (อีก %s) → ตัดจบไม้ + ไม่มี Stop ตั้งแต่ %d วิก่อนพัก", TimeToString(be, TIME_DATE|TIME_MINUTES),
                                    FormatDuration((long)(be - now)), InpExitBeforeBreak_Sec);
   msg += "\n";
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
   if(InpHuntStartZ <= 0.0 || InpHuntEndZ >= InpHuntStartZ || InpRungStep_Z <= 0.0 || InpRungMinGap_Pts < 0.0 || InpStopDist_Pts <= 0.0 || InpSLBuffer_Pts < 0.0 || InpLot <= 0.0 ||
      InpStopModStep_Pts < 0.0 || InpStopModSec < 0 || InpHuntMaxLosses < 0) {
      Print("❌ ต้องเป็น: เริ่มล่า Z > 0, จบชุด Z < เริ่มล่า Z, ขั้น Z > 0, ห่างขั้นขั้นต่ำ ≥ 0, ระยะ Stop > 0, กันชน SL ≥ 0, Lot > 0, ระยะ / เวลาขยับ Stop ≥ 0, หยุดชุดเมื่อเสียครบ ≥ 0 ไม้");
      return(INIT_PARAMETERS_INCORRECT);
   }
   if(InpMaxRisk_Pts < 0.0 || InpMinBarRange_Pts < 0.0 ||
      (InpSubRung && InpMaxRisk_Pts > 0.0 && InpMaxRisk_Pts <= InpStopDist_Pts + InpSLBuffer_Pts)) {
      Print("❌ ขั้นย่อย: ความเสี่ยงสูงสุดต้องมากกว่า ระยะ Stop + กันชน SL (หรือ 0 = ปิด) | ขนาดแท่งขั้นต่ำ ≥ 0");
      return(INIT_PARAMETERS_INCORRECT);
   }
   if(!InpUseReg && !InpUseSma && !InpUseTrReg && !InpUseTrSma) { Print("❌ ต้องเปิดอย่างน้อย 1 ระบบ (InpUseReg / InpUseSma / InpUseTrReg / InpUseTrSma)"); return(INIT_PARAMETERS_INCORRECT); }
   if(InpLotStep < 0.0 || InpLotMax < 0.0 || InpNoStopBarEnd_Sec < 0 || InpTrZ <= 0.0 || InpTrMinSL_Pts < 0.0 || InpTrLot <= 0.0 ||
      InpTrShield1_Trig < 0.0 || InpTrShield2_Trig < 0.0 || InpTrShield1_Lock < 0.0 || InpTrShield2_Lock < 0.0 ||
      (InpTrShield1_Trig > 0.0 && InpTrShield1_Lock >= InpTrShield1_Trig) || (InpTrShield2_Trig > 0.0 && InpTrShield2_Lock >= InpTrShield2_Trig) ||
      (InpTrShield1_Trig > 0.0 && InpTrShield2_Trig > 0.0 && (InpTrShield2_Trig <= InpTrShield1_Trig || InpTrShield2_Lock < InpTrShield1_Lock))) {
      Print("❌ Lot เพิ่ม / Lot สูงสุด ≥ 0, งด Stop ท้ายแท่ง ≥ 0, ตามน้ำ: Z > 0, SL ขั้นต่ำ ≥ 0, Lot > 0, โล่: จุดล็อก < จุดเริ่ม และโล่ 2 สูงกว่าโล่ 1");
      return(INIT_PARAMETERS_INCORRECT);
   }
   if(InpExitBars < 0 || InpExitBeforeBreak_Sec < 0 || PeriodSeconds(InpExit_Timeframe) <= 0 || PeriodSeconds(InpExit_Timeframe) > (int)DAY_SEC) {
      Print("❌ ตัดจบ: จำนวนแท่ง ≥ 0, วินาทีก่อนตลาดพัก ≥ 0, TF ตัดจบไม่เกิน D1");
      return(INIT_PARAMETERS_INCORRECT);
   }
   if(InpHuntMaxLoss_Pts < 0.0 ||
      InpMaxSpread_Pts <= 0.0 || InpSigmaFloorMult < 0.0 || InpNoTradeAfterOpen_Min < 0 || InpNoTradeBeforeClose_Min < 0 || InpCloseBeforeClose_Min < 0) {
      Print("❌ หยุดชุดเมื่อขาดทุนสะสม / สเปรด / พื้นตัวหาร / เวลาห้ามเข้าก่อน-หลังตลาด ไม่ถูกต้อง");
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
   g_spread_blk = false; g_del_retry = 0; g_last_tick_msc = 0; g_tick_local = 0; g_heavy_ms = 0;
   g_hunt_seq[0] = 0; g_hunt_seq[1] = 0;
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
   HuntLiveSync(now, ts, g_last_tick_msc, tk.bid, tk.ask);
   UpdateLiveZLabel(tk.bid);
}

void OnTimer() {
   datetime now     = ServerNow();
   long     now_msc = NowMsc();
   int      ts      = GetTimeState(now);
   double   bid     = SymbolInfoDouble(_Symbol, SYMBOL_BID), ask = SymbolInfoDouble(_Symbol, SYMBOL_ASK);
   // 1. งานเทรดทุก 200 ms (แม้ไม่มี Tick): ปิดก่อนตลาดปิดสัปดาห์ / ตัดจบตามเวลา / ยอด + ซิงก์ Stop
   if(bid > 0.0 && ask > 0.0) UpdateZ(bid);
   if(ts == TS_CLOSING) CloseAllPositions();
   else if(bid > 0.0 && ask > 0.0) {
      if(ts != TS_CLOSED) ManagePositions(now_msc);
      HuntLiveSync(now, ts, now_msc, bid, ask);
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

// ดีลเปิดของ EA → Stop ของชุดล่าถูกเกี่ยว (ขั้นนี้ใช้แล้ว) / Stop ตามน้ำถูกเกี่ยว (แท่งนี้เข้าแล้ว)
void OnTradeTransaction(const MqlTradeTransaction &trans, const MqlTradeRequest &request, const MqlTradeResult &result) {
   if(trans.type != TRADE_TRANSACTION_DEAL_ADD || trans.deal == 0 || !HistoryDealSelect(trans.deal)) return;
   if(!OurMagic(HistoryDealGetInteger(trans.deal, DEAL_MAGIC)) || HistoryDealGetString(trans.deal, DEAL_SYMBOL) != _Symbol) return;
   if(HistoryDealGetInteger(trans.deal, DEAL_ENTRY) != DEAL_ENTRY_IN) return;
   int   s   = (HistoryDealGetInteger(trans.deal, DEAL_TYPE) == DEAL_TYPE_SELL) ? 0 : 1;
   int   h   = MagicSys(HistoryDealGetInteger(trans.deal, DEAL_MAGIC)) * 2 + s;
   ulong ord = (ulong)HistoryDealGetInteger(trans.deal, DEAL_ORDER);
   if(ord == 0) return;
   if(h >= 4) {   // ตามน้ำ
      int k = h - 4;
      if(ord != g_t[k].tk && ord != g_t[k].gone) return;
      g_last_status = TrendFillMsg(g_t[k], 2 + k / 2, s) + " @ " + DoubleToString(HistoryDealGetDouble(trans.deal, DEAL_PRICE), _Digits);
      Print(g_last_status);
      TrendFilled(g_t[k]);
      return;
   }
   if(ord != g_h[h].tk && ord != g_h[h].gone) return;
   g_last_status = FillMsg(g_h[h], s) + " @ " + DoubleToString(HistoryDealGetDouble(trans.deal, DEAL_PRICE), _Digits);
   Print(g_last_status);
   HuntFilled(g_h[h]);
}
//+------------------------------------------------------------------+

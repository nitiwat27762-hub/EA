//+------------------------------------------------------------------+
//|                                       EA counter Z2.5 H4.mq5     |
//|      Z Counter Stop EA for XAUUSD (H4 v1.10, Z2.5, REG only)     |
//+------------------------------------------------------------------+
//
// 🎯 นิยามระบบ (EA counter Z2.5 H4 = คัดลอกจาก EA counter Z2.5 v18.95 แล้วเปลี่ยนไปเล่น H4)
//    ต่างจากตัว M15: TF ของ Z = H4 + ชุดล่า H1 (v1.01) | กล่อง 2 ฝั่งแบบใหม่ (v1.03 / v1.04) | ไม่มีตัดจบฉุกเฉิน | ไม่บังคับปิดก่อนตลาดพักรายวัน (InpCloseBeforeBreak_Sec = −1)
//    ค่าระยะทุกตัว (จุด) เท่าตัว M15 | Magic 880300 (H4) / 880301 (H1) (รันพร้อมตัว M15 ได้) | ป้าย / CSV ใช้ชื่อ 7LCEA_H4_ (ไม่ทับตัว M15)
//    ประวัติเวอร์ชันอยู่ใน README.md
// 📏 หน่วย "จุด" ทุก input = จุดของราคาทศนิยม 3 ตำแหน่ง (0.001) → 1,000 จุด = 1.000 $ (โบรก 2 ตำแหน่ง แปลงให้อัตโนมัติ)
//  ล่ายอดเขา / ก้นเหวเมื่อ Z สุดขั้ว: Stop สวนกลับไล่ยอด → ยอดยังไปต่อ = ชน SL เมื่อได้ Z สูงสุดใหม่ (นับไม้เสีย)
//  แล้วไล่ Stop รอบใหม่ วนจนกว่าจะเจอยอดจริง
//
// 📐 Z-Score (20 แท่ง, รวมแท่งปัจจุบันที่ราคา Bid) — คิดแยก 2 TF: H4 (InpZ_Timeframe) / H1 (InpZ2_Timeframe)
//  • Z_reg = (ราคา − เส้นถดถอยเชิงเส้น) / max(StdDev รอบเส้นถดถอย, 0.5 × StdDev ของส่วนต่างราคาต่อแท่ง)
//  • FR = Z_reg ณ ราคาเปิดแท่ง — แสดงผลอย่างเดียว (ป้ายบนแท่ง / ป้าย Z สด)
//
// 🎯 ชุดล่า 2 ระบบ × 2 ฝั่ง (บน = SELL ที่ยอดเขา / ล่าง = BUY ที่ก้นเหว) ทำงานพร้อมกัน → Stop รอได้สูงสุด 4 ใบ
//    H4: เริ่มชุด Z_reg (H4) ≥ 2.5 / จบ ≤ 2.0 | Magic InpMagic | คอมเมนต์ "R-"
//    v1.10 H4 ต้องเป็นยอดของครึ่งวัน: วาง Stop ได้เฉพาะเมื่อยอดของรอบ (Bid) ห่างจากราคาสูงสุด (SELL) / ต่ำสุด (BUY) ใน 12 ชม. ที่ผ่านมา
//          ไม่เกินระยะ Stop (1,000) | 12 ชม. = เวลาตลาดเปิด (แท่ง M1 720 แท่ง + ราคาสด) | ไม่ผ่าน = ชุดยังทำงานแต่ไม่วาง Stop (รอทำยอดใหม่)
//          เช็คทุกครั้งที่จะวาง Stop (เริ่มชุด + ไล่รอบใหม่หลังไม้ปิด) | H1 / กล่อง ไม่กรอง
//    H1: เริ่มชุด Z_reg (H1) ≥ 2.8 / จบ ≤ 2.0 | Magic InpMagic2 | คอมเมนต์ "H1-"
//    v1.08 H1 ล่าตามเทรนด์ H4: จุด REG (H4) ของ 3 แท่งปิดล่าสุด A → B → C ลงทุกขั้น ≥ 1,000 = ขาลง → เริ่มชุดได้เฉพาะ SELL (Z H1 ≥ +2.8)
//          ขึ้นทุกขั้น ≥ 1,000 = ขาขึ้น → เฉพาะ BUY (Z H1 ≤ −2.8) | อื่นๆ = Sideway → 2 ฝั่ง | คิดใหม่ทุกครั้งที่แท่ง H4 ปิด (คงที่ทั้งแท่ง)
//          กรองแค่ตอนเริ่มชุด: ชุดที่ทำงานอยู่ทำต่อจนจบ (Z ≤ 2.0) | ไม้ที่ถืออยู่ถือต่อ | ชุดล่า H4 / กล่อง ไม่กรอง
//    แต่ละระบบใช้ Z / แท่ง / เส้น Z ของ TF ตัวเอง | ไม้ H4 กับไม้ H1 ฝั่งเดียวกันถือพร้อมกันได้
//  • เริ่มชุด → วาง Stop ไล่ยอดทันที (v1.07 กลับมาใช้แทนยอดต่ำลงของ v1.05): Sell Stop = Bid สูงสุดตั้งแต่เริ่มไล่ − 1,000 | Buy Stop = Ask ต่ำสุด + 1,000 | Stop ไม่มี TP (v1.02 ตั้ง TP ตอนถูกเกี่ยว)
//    - Stop เลื่อนเมื่อยอดเลื่อน ≥ 50 จุด ไม่ถี่กว่า 1 ครั้ง / วินาที | SL ระหว่างรอ = SL สำรองที่เพดาน (Stop ± 10,000)
//  • ถูกเกี่ยว → SL = ราคาที่ Z = Z สูงสุดในแท่งปัจจุบัน (TF ของชุด) + 0.1 (SELL + สเปด, ห่างราคาเข้าไม่เกิน 10,000) | แก้ไม่สำเร็จ → ลองใหม่ทุก 1 วิ
//  • ชุดเดียวกันถือทีละ 1 ไม้: ไม้ของชุดปิด (เช่น ชน SL ในแท่ง) → ไล่ Stop รอบใหม่ทันทีจากราคาตอนนั้น | ซ้อนไม้ข้ามชุดได้ (ชุดเก่าจบแต่ไม้ยังถือ)
//  • ไม้ปิดขาดทุน = นับไม้เสียของชุด | หยุดชุดเมื่อเสียครบ N ไม้ / ขาดทุนสะสม ≥ X (0 = ไม่จำกัด)
//  • จบชุดล่า: Z_reg กลับมา ≤ เกณฑ์จบ → ลบ Stop ที่รอ (ไม้ที่ถืออยู่ถือต่อ)
//  • ตัวกรอง: สเปรดเกิน 400 → ลบ Stop ชั่วคราว | แท่ง (TF ของชุด) ที่กำลังวิ่งกว้าง < 3,000 → งดวาง Stop | งดวาง Stop 2 วิสุดท้ายของแท่ง (TF ของชุด)
//    ช่วงห้ามเข้าหลังตลาดเปิด / ก่อนตลาดปิดสัปดาห์ / 60 วินาทีก่อนตลาดพัก (รายวัน) / ระหว่างตลาดพัก → ไม่มี Stop
//
// 💰 จัดการกำไร
//  • กำไร = ราคาปิดจริงเทียบราคาเข้า (SELL = Ask / BUY = Bid)
//  • โล่ขั้นบันได (v1.02, ทุกไม้): กำไรสูงสุดถึง 10,000 × n → SL = ราคาเข้า + 1,000 × n (ย้ายเฉพาะเมื่อดีกว่า | ราคาเลยโล่ก่อนย้าย SL สำเร็จ → ปิดไม้)
//      โล่ครั้งแรก → งดล่า
//  • v1.09 ตัดเมื่อเสียกำไร (ทุกไม้ ทุก TF): ทุกครั้งที่แท่ง (TF ของไม้) ปิด ดูกำไรตอนนั้น
//      ≥ 10,000 → ส่งต่อโล่ขั้นบันได (ปิดระบบนี้) | 1,000 – 10,000 → เปิดตัดเมื่อกำไรเหลือไม่ถึง 20% ของกำไรสูงสุด (เสียเกิน 80%)
//      < 1,000 / ขาดทุน → คงสถานะเดิม (รอแท่งถัดไป) | ระหว่างแท่งกำไรถึง 10,000 → ปิดระบบนี้ (แท่งปิดถัดไปกำไรตกกลับ < 10,000 = เปิดใหม่)
//  • v1.06 เป้า (แทน TP บนโบรก, โหมดหลัก) = max(20,000, ขาดทุนสุทธิวันนี้) คิดสดระหว่างถือ
//      ขาดทุนสุทธิ = max(0, −ผลรวมจุดของไม้ทุกตัว (H4 + H1 + กล่อง) ที่ปิดวันนี้) (เวลาเซิร์ฟเวอร์, เริ่มใหม่ 00:00) — วันแพ้เพิ่ม เป้าขยาย / ได้คืน เป้าหด
//      กำไรถึงเป้า → ล็อก SL ที่ เป้า − 3,000 + ไล่จี้ห่างราคาดีที่สุด 1 SD + งดล่า | โหมดปิดครึ่ง = TP บนโบรกตอนเข้าแบบเดิม
//  • โหมด Lot (InpLotMode): หลัก (ค่าเริ่มต้น) = Lot InpLot (0.01) | ปิดครึ่ง = Lot 2 × InpLot (0.02)
//  • แตะเส้น Z (Z_reg TF ของไม้ ที่ Bid = 0.0, เฉพาะไม้ที่ตอนเข้าเส้นอยู่ฝั่งกำไร):
//      โหมดหลัก = v1.06 ไล่จี้ห่างราคาดีที่สุด 1 SD (ตัวหาร Z_reg ของ TF ไม้ คิดใหม่ทุกแท่งปิด) ดึงทุก 3 วิ ขยับเฉพาะเมื่อดีกว่า | ราคาเลยจุดนั้นแล้ว = ปิดไม้
//      โหมดปิดครึ่ง = กำไร > 10,000 → ปิดครึ่ง + โล่ +5,000 + TP2 ที่ Z ตรงข้ามกับ Z ตอนเข้า | ไม่ถึง → ปิดทั้งไม้
//  • SL อยู่ที่ตัวที่ดีกว่าเสมอ (SL ตาม Z / โล่ / ล็อกเป้า / ไล่จี้ / โล่หลังปิดครึ่ง)
//  • มีไม้ที่มีโล่แล้ว / ไล่จี้อยู่ / ปิดครึ่งแล้ว (H4 หรือ H1) → งดล่าทั้ง 2 ระบบ 2 ฝั่ง (ลบ Stop ที่รอ + จบชุดล่า) จนกว่าไม้นั้นปิด
//  • ไม่บังคับปิดก่อนตลาดพักรายวัน (InpCloseBeforeBreak_Sec = −1, ตั้ง ≥ 0 = ปิดกี่วินาทีก่อนพัก) | ปิดทุกไม้ / ลบออเดอร์ 30 นาทีก่อนตลาดปิดสัปดาห์
//    ⚠️ ไม้ถือข้ามคืนได้ → มีค่า swap
//  • รีสตาร์ท EA: Z ตอนเข้าคิดย้อนจากแท่ง (TF ของไม้) ณ เวลาเข้า | SL ฝั่งกำไร = มีโล่แล้ว (งดล่า) | โหมดหลัก: ลบ TP ที่ค้าง (เวอร์ชันก่อน) → ใช้เป้า / โหมดปิดครึ่ง: ไม่มี TP → ตั้งจากขาดทุนสุทธิตอนนั้น | Volume < Lot (โหมดปิดครึ่ง) = ปิดครึ่งแล้ว
//
// 📦 กล่อง 2 ฝั่ง (v1.03 / v1.04 / v1.07) — นิยาม: จุดอ้างอิง (แท่ง Z2.5 ปิดแล้ว) ราคาต้องไปต่อสักทาง ไม่ sideway
//  • จุดอ้างอิง (จำไว้ตลอดวงจร): (1) ไม้ล่า (H4 / H1) ที่ถือข้ามแท่งปิด (TF ของไม้) แล้วชน SL จริง (ไม่ใช่ชนโล่ / ไล่จี้) → ราคา SL
//          (2) ไม้ใดก็ได้ (ไม้ล่า / ไม้กล่อง) ถูกตัดเสียกำไร → ราคาที่ตัด
//          (3) v1.07 ไม้ใดก็ได้ชนโล่ขั้นแรก (SL ยังอยู่ที่ราคาเข้า + 1,000 — ไม่นับโล่ขั้น 2+ / ไล่จี้ / ล็อกเป้า / ปิดครึ่ง) → ราคาโล่
//  • กล่องตรึงที่จุดอ้างอิง: Buy Stop = อ้างอิง + 1,000 / Sell Stop = อ้างอิง − 1,000 | SL = Stop อีกฝั่ง (ห่าง 2,000) | ไม้แรกไม่ถูกเกี่ยวใน 15 นาที → วงจรจบ
//    v1.07 ตอนวางคู่แรกราคาเลยจุด Stop ไปแล้ว → เข้าตลาดทันทีฝั่งที่ราคาไป (SL = Stop อีกฝั่ง)
//    v1.07 ไม้ชน SL → วาง Stop ฝั่งนั้นใหม่ที่จุดเดิมทันที (ปกติ Stop อีกฝั่งถูกเกี่ยวพร้อมกัน = กลับฝั่ง) | ไม่มีกรอบ / ด่านเวลา / จำกัดจำนวนกลับฝั่ง
//  • v1.07 ยกเลิกกล่อง = ไม้กล่องได้โล่ (กำไร 10,000) / ไล่จี้ / ถึงเป้า → ลบ Stop ที่รอ ไม้นั้นจัดการกำไรตามปกติ
//  • จบด้วยเหตุอื่น: ไม้กล่องปิดแบบไม่ชน SL, Stop หายไปโดยไม่ถูกเกี่ยว, รีสตาร์ท EA (สถานะไม่ได้เก็บ Stop ที่ค้างถูกลบ)
//  • ทีละ 1 กล่อง | ระหว่างวงจร → งดล่าทั้ง H4 / H1 | มีไม้โล่ / ไล่จี้ / ปิดครึ่ง / ถึงเป้าถืออยู่ → ไม่เปิดกล่องใหม่ (กล่องที่ยังไม่ถูกเกี่ยว = ลบ)
//  • ไม้กล่อง: Magic 880302 คอมเมนต์ "BOX<วงจร>-<กลับฝั่งแล้วกี่ครั้งตอนวาง>-<TF>-S / B" | ใช้ TF ของไม้ต้นทาง | เป้า / TP ตามโหมด
//  • ตัวกรอง: สเปรด / เวลาตลาด / ระยะขั้นต่ำโบรก (ไม่ใช้กรองแท่ง / 2 วิท้ายแท่ง) | InpBoxLife_Min = 0 → ปิดระบบกล่อง
//
// 🖼️ แสดงผล: ป้าย Z บนแท่ง H4 (R / FR) | ป้าย Z สด (H4 + H1) | เส้นยอด / Stop / SL ของทั้ง 4 ชุด | เส้น REG 20 แท่ง (H4) | แถบช่วงเวลา H1 (บีบเป็นแท่ง M15)
//  • v1.08 ป้ายเทรนด์ H4 ตัวใหญ่กลางบนกราฟ (แดง = ขาลง / เขียว = ขาขึ้น / เทา = Sideway) + บรรทัดเล็กตัวเลขจุด REG A → B → C
//  • ป้ายไม้จำลอง: ข้อความเฉพาะไม้สุดท้ายของแท่ง (H4) + สรุป | ลูกศร / เส้นของทุกไม้ (ชี้ดูรายละเอียด)
//
// 🧪 Tick Replay (ค่าเริ่มต้น 180 วัน): จำลองทั้ง 2 ระบบจาก tick จริงย้อนหลัง → สถิติ (รวม + แยก H4 / H1) + CSV (MQL5\Files\7LCEA_H4_Replay_<สัญลักษณ์>.csv, 41 คอลัมน์ — คอลัมน์แรก tf)
//  • exit: SL / SHIELD (ชนโล่ / โล่หลังปิดครึ่ง) / GIVEBACK (เสียกำไร > 80%) / TP / TRAIL (ชน SL ไล่จี้) / ZEXIT / TP2 / BREAK / WEEKCLOSE
//
// ⏱️ ความถี่: ทุก tick = Z สด / ยอด / จัดการกำไร / ซิงก์ Stop | ทุก 200 ms (Timer) = เหมือนกัน + ปิดสัปดาห์ | ทุก 1 วินาที = แสดงผล + Tick Replay
//
#property copyright   "Commander's Quant System"
#property version     "1.10"
#property description "EA counter Z2.5 H4: ชุดล่า Z_reg H4 (≥ 2.5, ยอดต้องใกล้ยอดครึ่งวัน) + H1 (≥ 2.8, เฉพาะฝั่งตามเทรนด์ H4 จากจุด REG 3 แท่งปิด) วาง Stop สวนกลับไล่ยอดห่าง 1,000 จุด, SL = Z สูงสุดในแท่ง + 0.1, โล่ขั้นบันได +1,000 ทุกกำไร 10,000, ตัดเมื่อเสียกำไร > 80% (เช็คทุกแท่งปิด), เป้า = max(20,000, ขาดทุนสุทธิวันนี้) ถึงแล้วล็อก + ไล่จี้ 1 SD, กล่อง ±1,000 ตรึงจุดอ้างอิง กลับฝั่งเมื่อชน SL จนไม้กล่องได้โล่ (เปิดจาก SL ข้ามแท่ง / ตัดเสียกำไร / ชนโล่ขั้นแรก), แตะเส้น Z ไล่จี้ 1 SD"

#include <Trade\Trade.mqh>

//====================================================================
// 🎛️ INPUT PARAMETERS
//====================================================================
// v18.91 โหมด Lot
enum ENUM_LOT_MODE {
   LOTMODE_SINGLE = 0,   // หลัก: Lot 0.01 — แตะเส้น Z ปิดทั้งไม้
   LOTMODE_HALF   = 1    // ปิดครึ่ง: Lot 0.02 — แตะเส้น Z กำไร > 10,000 ปิดครึ่ง + โล่ + TP2
};

input group "=== 1. Z-Score ==="
input ENUM_TIMEFRAMES InpZ_Timeframe       = PERIOD_H4;  // Timeframe ที่ใช้คำนวณ Z (H4)
input int             InpZ_Period          = 20;         // จำนวนแท่งของเส้นถดถอย / StdDev
input double          InpSigmaFloorMult    = 0.50;       // ตัวหาร Z_reg ต้องไม่น้อยกว่า ค่านี้ × StdDev ของการเปลี่ยนแปลงราคาต่อแท่ง

input group "=== 2. ชุดล่า Z_reg: Stop ไล่ยอด (ล่ายอดเขา / ก้นเหว) — ชุด H4 + ค่าที่ใช้ร่วมกับชุด H1 ==="
input double          InpHuntStartZ        = 2.50;       // ชุด H4: เริ่มล่า (วาง Stop ไล่ยอดทันที) เมื่อ Z_reg (H4, ทิศของฝั่ง) ถึงค่านี้
input double          InpHuntEndZ          = 2.00;       // ชุด H4: จบชุดล่าเมื่อ Z_reg (H4) กลับมา ≤ ค่านี้ (ลบ Stop + ล้างยอด / ไม้เสีย)
input double          InpSL_ZAdd           = 0.10;       // v18.86 SL หลังถูกเกี่ยว = ราคาที่ Z_reg = Z สูงสุดในแท่งปัจจุบัน + ค่านี้
input double          InpMaxRisk_Pts       = 10000.0;    // เพดาน SL (> 0): SL ห่างราคาเข้าไม่เกินกี่จุด + เป็น SL สำรองของ Stop ที่รอ (Stop ± ค่านี้)
input double          InpMinBarRange_Pts   = 3000.0;     // วาง Stop ได้เมื่อแท่ง (TF ของ Z) ที่กำลังวิ่งกว้าง High − Low ≥ กี่จุด (0 = ไม่กรอง)
input double          InpStopDist_Pts      = 1000.0;     // v18.86 Stop ห่างจากยอด (ตั้งแต่เริ่มไล่) กี่จุด
input int             InpTopHours          = 12;         // v1.10 ชุดล่า H4: ยอดของรอบต้องห่างยอดสูงสุด (SELL) / ต่ำสุด (BUY) ในกี่ ชม. ที่ผ่านมา (เวลาตลาดเปิด, แท่ง M1) ไม่เกินระยะ Stop (0 = ไม่กรอง)
input ENUM_LOT_MODE    InpLotMode           = LOTMODE_SINGLE; // v18.91 โหมด Lot: หลัก = InpLot ปิดทั้งไม้ที่เส้น Z / ปิดครึ่ง = 2 × InpLot ปิดครึ่ง + โล่ + TP2
input double          InpLot               = 0.01;       // Lot หลัก (โหมดปิดครึ่งใช้ 2 เท่า = 0.02 → ปิดครึ่งได้เท่า Lot หลัก)
input int             InpNoStopBarEnd_Sec  = 2;          // งดวาง Stop ช่วงกี่วินาทีสุดท้ายของแท่ง (TF ของ Z) (0 = ไม่งด)
input double          InpStopModStep_Pts   = 50.0;       // ขยับ Stop บนโบรกเมื่อราคาที่ควรเป็นเลื่อน ≥ กี่จุด
input int             InpStopModSec        = 1;          // ขยับ Stop แต่ละใบไม่ถี่กว่าทุกกี่วินาที
input double          InpSlippage_Pts      = 300.0;      // Slippage สูงสุดตอนส่งคำสั่ง (จุด)
input long            InpMagic             = 880300;     // Magic Number ชุดล่า H4 (ไม่ชนกับตัว M15 880200)
input string          InpOrderComment      = "7L-H4";    // คอมเมนต์ออเดอร์ (ต่อท้ายด้วย R- (H4) / H1- (H1) + S / B + เลขชุด)

input group "=== 2b. ชุดล่า H1 (ทำงานพร้อมชุดล่า H4 — กติกาเดียวกัน คิดจาก TF นี้ | v1.08 เริ่มชุดเฉพาะฝั่งตามเทรนด์ H4) ==="
input ENUM_TIMEFRAMES InpZ2_Timeframe      = PERIOD_H1;  // v1.01 TF ของชุดล่าที่ 2: Z / SL หลังเกี่ยว / แท่งกรอง / วินาทีท้ายแท่ง / เส้น Z / รอแท่งปิด
input double          InpHunt2StartZ       = 2.80;       // v1.01 เริ่มล่า H1 เมื่อ Z_reg (H1, ทิศของฝั่ง) ถึงค่านี้
input double          InpHunt2EndZ         = 2.00;       // v1.01 จบชุดล่า H1 เมื่อ Z_reg (H1) กลับมา ≤ ค่านี้
input double          InpTrendMin_Pts      = 1000.0;     // v1.08 เทรนด์ H4 (กรองชุดล่า H1): จุด REG แต่ละขั้น A → B → C (3 แท่งปิด) ต้องลง / ขึ้น ≥ กี่จุด (0 = แค่ทิศ)
input long            InpMagic2            = 880301;     // v1.01 Magic Number ชุดล่า H1 (ต้องไม่ซ้ำ InpMagic)

input group "=== 2c. กล่อง 2 ฝั่ง (v1.07: ตรึงที่จุดอ้างอิง = SL ไม้ล่าที่ข้ามแท่ง / ราคาที่ตัดเสียกำไร / ราคาโล่ขั้นแรก, กลับฝั่งเมื่อชน SL จนไม้กล่องได้โล่) ==="
input double          InpBoxDist_Pts       = 1000.0;     // v1.04 กล่อง: Stop ห่างจุดอ้างอิงฝั่งละกี่จุด (SL = Stop อีกฝั่ง)
input int             InpBoxLife_Min       = 15;         // v1.07 กล่อง: ไม้แรกต้องถูกเกี่ยวภายในกี่นาที (ไม่ถูกเกี่ยว → ลบ วงจรจบ) | 0 = ปิดระบบกล่อง
input long            InpBoxMagic          = 880302;     // v1.03 กล่อง: Magic Number (ต้องไม่ซ้ำ H4 / H1)

input group "=== 3. จัดการกำไร (โล่ขั้นบันได + ตัดเมื่อเสียกำไร + TP รายวัน + เส้น Z + ปิดก่อนตลาดปิดสัปดาห์) + หยุดชุดล่า ==="
input ENUM_TIMEFRAMES InpExit_Timeframe    = PERIOD_H4;  // TF ที่จัดกลุ่มป้ายไม้บนกราฟ (ป้ายข้อความเฉพาะไม้สุดท้ายของแท่ง)
input double          InpShieldTrig_Pts    = 10000.0;    // v1.02 โล่ขั้นบันได: กำไรสูงสุดถึงทุก ๆ กี่จุด → ดึงโล่ขึ้น 1 ขั้น (ขั้นแรก = งดล่า) | v1.09 กำไรตอนแท่งปิดถึงค่านี้ = ส่งต่อโล่ (ปิดระบบตัดเมื่อเสียกำไร)
input double          InpShieldLock_Pts    = 1000.0;     // v1.02 โล่ขั้นบันได: SL = ราคาเข้า + กี่จุดต่อขั้น (ขั้นที่ n = n × ค่านี้) | v1.09 กำไรตอนแท่งปิดถึงค่านี้ = เปิดตัดเมื่อเสียกำไร
input double          InpGiveback_Pct      = 80.0;       // v1.09 ทุกครั้งที่แท่ง (TF ของไม้) ปิด กำไร InpShieldLock_Pts – InpShieldTrig_Pts → ตัดจบเมื่อเสียกำไรเกินกี่ % ของกำไรสูงสุด
input double          InpTPMin_Pts         = 20000.0;    // v1.06 เป้าขั้นต่ำ (จุด): เป้า = max(ค่านี้, ขาดทุนสุทธิวันนี้) | โหมดหลัก: ถึงเป้า → ล็อก + ไล่จี้ 1 SD (ไม่มี TP บนโบรก) / โหมดปิดครึ่ง: TP ตอนเข้า
input double          InpExitZ             = 0.0;        // v18.88 ตัดจบที่เส้น Z: SELL Z_reg ≤ ค่านี้ / BUY Z_reg ≥ −ค่านี้ → ปิดทันที (0 = แตะเส้น REG, 0.3 = ปิดก่อนถึงเส้น)
input double          InpHalfMinProfit_Pts = 10000.0;    // v18.90 แตะเส้น Z: กำไร > กี่จุด → ปิดครึ่งแรก + โล่ + TP2 (ไม่ถึง = ปิดทั้งไม้)
input double          InpHalfLock_Pts      = 5000.0;     // v18.90 หลังปิดครึ่งแรก: ดึงโล่ (SL) มาที่ราคาเข้า + กี่จุด
input double          InpTrail_Pts         = 3000.0;     // v1.06 โหมดหลัก: ถึงเป้า → ล็อก SL ที่ เป้า − ค่านี้ (จุด, ต้อง < เป้าขั้นต่ำ)
input int             InpTrail_Sec         = 3;          // v18.94 โหมดหลัก: ดึง SL ไล่จี้ (1 SD) ทุกกี่วินาที
input int             InpCloseBeforeBreak_Sec = -1;      // ปิดทุกไม้ก่อนตลาดพักรายวันกี่วินาที (−1 = ไม่ปิด, ไม้ถือข้ามคืน | งดวาง Stop 60 วิก่อนพักเสมอ)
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
input int             InpTrendFontSize     = 18;         // v1.08 ขนาดตัวอักษรป้ายเทรนด์ H4 กลางบนกราฟ (0 = ไม่แสดง)
input bool            InpShowLevels        = true;       // แสดงเส้นยอด / Stop / SL สำรองของชุดล่า
input bool            InpShowBarZ          = true;       // แสดงป้ายค่า Z (R / FR) บนแท่งที่ Z_reg ถึงเกณฑ์เริ่มล่า
input int             InpBarZBars          = 2000;       // จำนวนแท่งย้อนหลัง (TF ของ Z) ที่แสดงป้าย (สูงสุด 20,000)
input int             InpBarZFontSize      = 8;          // ขนาดตัวอักษรป้าย Z บนแท่ง
input double          InpBarZOffset_Pts    = 300.0;      // ระยะห่างป้ายจากไส้เทียน (จุด)
input bool            InpShowRegLine       = true;       // แสดงเส้น REG (ค่าเส้นถดถอย 20 แท่ง, TF ของ Z) บนกราฟ ทั้งอดีตและปัจจุบัน (แสดงผลอย่างเดียว)
input int             InpMidLineBars       = 500;        // เส้น REG: ย้อนหลังกี่แท่ง (TF ของ Z, 1-5000)
input bool            InpShowReplay        = true;       // Tick Replay: จำลองไม้ย้อนหลังจาก tick จริง
input int             InpReplayDays        = 180;        // Tick Replay: ย้อนหลังกี่วัน (1-180, H4 ไม้น้อย → ค่าเริ่มต้น 180)
input bool            InpReplayCSV         = false;      // Tick Replay: บันทึกไม้ลง CSV (MQL5/Files) — ค่าเริ่มต้นปิด (v18.64)
input bool            InpShowH1Band        = true;       // แถบช่วงเวลา H1: แท่ง M15 ที่ราคาทำให้ Z_reg ของ H1 ถึง ±เกณฑ์ (แสดงผลอย่างเดียว)
input double          InpH1BandZ           = 2.5;        // แถบ H1: เกณฑ์ |Z| (ดูที่ High = Z+ / Low = Z−)
input int             InpH1BandDays        = 30;         // แถบ H1: ย้อนหลังกี่วัน (1-120)

input group "=== 6. สี ==="
input color           InpClrLiveSell       = clrOrangeRed;      // ป้าย Z สด: ถึงเกณฑ์ล่าฝั่งบน
input color           InpClrLiveBuy        = clrDeepSkyBlue;    // ป้าย Z สด: ถึงเกณฑ์ล่าฝั่งล่าง
input color           InpClrLiveNear       = clrGold;           // ป้าย Z สด: ใกล้เกณฑ์ล่า
input color           InpClrLiveNormal     = clrSilver;         // ป้าย Z สด: ปกติ
input color           InpClrBarZSell       = clrOrangeRed;      // ป้าย Z บนแท่ง: ฝั่งบน
input color           InpClrBarZBuy        = clrDeepSkyBlue;    // ป้าย Z บนแท่ง: ฝั่งล่าง
input color           InpClrRegSell        = clrViolet;         // SELL (ลูกศร / ป้ายไม้ / เส้นยอด-Stop-SL)
input color           InpClrRegBuy         = clrPaleGreen;      // BUY
input color           InpClrSimWin         = clrLimeGreen;      // มาร์กจำลอง: เส้นเข้า→ออก ไม้กำไร
input color           InpClrSimLoss        = clrTomato;         // มาร์กจำลอง: เส้นเข้า→ออก ไม้ขาดทุน
input color           InpClrH1Reg          = C'18,42,78';       // แถบ H1: Z_reg ถึงเกณฑ์ (น้ำเงินเข้ม สำหรับพื้นดำ)
input color           InpClrH1Text         = clrGray;           // แถบ H1: สีป้ายข้อความบนแถบ
input color           InpClrRegLine        = clrDodgerBlue;     // เส้น REG

//====================================================================
// 🔒 INTERNAL
//====================================================================
#define TS_OPEN       0
#define TS_WAIT_OPEN  1
#define TS_CLOSING    2
#define TS_CLOSED     3
#define TS_WAIT_CLOSE 4   // ใกล้ตลาดปิดสัปดาห์: ห้ามเข้าไม้ใหม่

#define TR_DN  (-1)   // v1.08 เทรนด์ H4: ขาลง (จุด REG A → B → C ลงทุกขั้น ≥ InpTrendMin_Pts)
#define TR_SW  0      // Sideway
#define TR_UP  1      // ขาขึ้น
#define TR_NA  9      // ยังคิดไม่ได้ (ประวัติไม่พอ) → ล่า 2 ฝั่ง

const string OBJ_PREFIX     = "7LCEA_H4_";
const string LABEL_LIVE_Z   = "7LCEA_H4_LIVE_Z";
const string LABEL_TREND    = "7LCEA_H4_TREND";    // v1.08 ป้ายเทรนด์ H4 (บรรทัดใหญ่)
const string LABEL_TREND2   = "7LCEA_H4_TREND2";   // v1.08 ตัวเลขจุด REG A → B → C (บรรทัดเล็ก)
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
   double   fr;           // FR: Z_float REG (+ = ราคาเปิดเหนือเส้นถดถอย)
};
struct ZCache {
   bool   ok;
   double ref, sY, sXY, sYY, sD, sDD, last_close;
};

// สถานะชุดล่าของฝั่งหนึ่ง (0 = ฝั่งบน SELL / 1 = ฝั่งล่าง BUY) — ใช้ร่วมกันทั้ง EA จริงและ Tick Replay
struct Hunt {
   bool     active;       // อยู่ในชุดล่า
   bool     armed;        // ต้องมี Stop ไล่ยอด (ชุดนี้ไม่มีไม้ถืออยู่)
   int      id;           // เลขชุดล่า
   int      fills;        // ไม้ที่ถูกเกี่ยวในชุดนี้
   int      losses;       // ไม้ของชุดนี้ที่ปิดขาดทุน
   datetime start;
   double   top;          // ยอดของชุด (Sell: Bid สูงสุด / Buy: Bid ต่ำสุด ตั้งแต่เริ่มชุด)
   double   e;            // ยอดตั้งแต่เริ่มไล่รอบนี้ (Sell: Bid สูงสุด / Buy: Ask ต่ำสุด) → Stop = ค่านี้ ∓ InpStopDist_Pts
   ulong    pos;          // v18.86 EA จริง: ไม้ของชุดนี้ที่ถืออยู่ (0 = ไม่มี) → ปิดแล้ว = ไล่รอบใหม่
   long     pmiss;        // v18.86 EA จริง: เห็นว่าไม้หายไปตอนไหน (รอดีลปิดในประวัติ)
   int      ri;           // v18.86 Replay: index ไม้ของชุดนี้ใน g_rt (−1 = ไม่มี)
   ulong    tk;           // Stop ที่วางอยู่ (EA จริง, 0 = ไม่มี)
   ulong    gone;         // Stop ที่หายไปโดยยังยืนยันไม่ได้ว่าถูกเกี่ยว (EA จริง)
   bool     on;           // มี Stop ที่วางอยู่ (Tick Replay)
   double   op, osl, otp; // ราคา / SL / TP ของ Stop ที่วางอยู่
   long     next_mod;     // ขยับได้อีกหลังเวลานี้ (msc)
   long     next_try;     // วาง / ขยับไม่สำเร็จ → ลองใหม่หลังเวลานี้ (msc, EA จริง)
   double   net;          // กำไร / ขาดทุนสุทธิของไม้ที่ปิดแล้วในชุดล่านี้ (ราคา, ไม่รวมไม้ที่ยังถือ)
   bool     halt;         // เสียครบ InpHuntMaxLosses ไม้ / ขาดทุนสะสมถึง InpHuntMaxLoss_Pts → หยุดวาง Stop จนจบชุด
   double   spx;          // Bid ตอนเริ่มชุด (v18.71 CSV)
   int      trd;          // v1.08 เทรนด์ H4 ตอนเริ่มชุด (ชุด H1 เริ่มได้เฉพาะฝั่งตามเทรนด์)
   double   eb;           // v1.10 ยอดของรอบนี้ที่ราคา Bid (Sell: สูงสุด / Buy: ต่ำสุด) → เทียบยอดครึ่งวัน
};

CTrade    trade;
double    g_pmult        = 1.0;
bool      g_draw         = true;

// --- Z engine (แคชผลรวมของแท่งที่ปิดแล้ว) — v1.01 แยก 2 TF: [0] = H4 (InpZ_Timeframe) / [1] = H1 (InpZ2_Timeframe) ---
struct ZLive {
   ZCache   zc;
   datetime bt;           // เวลาแท่งปัจจุบันของแคช
   bool     ready;
   bool     valid;        // Z สดคิดได้
   double   z;            // Z_reg สดที่ Bid
   double   ref;
   double   center;       // ราคาเส้นกลาง Regression
   double   sigma;        // ตัวหาร Regression ที่ใช้จริง
   bool     sfl;          // ตัวหารติดพื้น
   double   hi, lo, open; // High / Low (Bid) / Open ของแท่งปัจจุบัน
   double   fr;           // FR ของแท่งปัจจุบัน (Z_reg ณ ราคาเปิด)
};
ZLive     g_zv[2];

// --- ชุดล่า + Stop (EA จริง) ---
Hunt      g_h[4];                   // ชุดล่า index = ระบบ × 2 + ฝั่ง (v1.01: 0-1 = H4 SELL / BUY, 2-3 = H1 SELL / BUY)
int       g_hunt_seq     = 0;       // เลขชุดล่าล่าสุด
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
   int    fails;          // ส่งปิดไม่สำเร็จกี่ครั้ง (ลดข้อความซ้ำ)
   long   next_try;
   long   pid;            // POSITION_IDENTIFIER (หาดีลปิดในประวัติ)
   int    side;           // 0 = SELL / 1 = BUY
   int    tf;             // v1.01 ระบบของไม้ (0 = H4 / 1 = H1) จาก Magic
   int    hunt;           // เลขชุดล่าที่ไม้นี้สังกัด (0 = ไม่รู้ เช่นไม้ที่ค้างจากก่อนรีสตาร์ท)
   double open;           // ราคาเข้า
   long   gone_msc;       // เห็นว่าไม้ปิดแล้วตอนไหน (0 = ยังถือ) — รอดีลปิดในประวัติไม่เกิน 30 วิ
   bool   sh;             // v1.02 มีโล่แล้ว (กำไรสูงสุดถึง InpShieldTrig_Pts) → งดล่า
   long   sh_msc;         // เวลาที่โล่ครั้งแรก
   int    shn;            // v1.02 ขั้นโล่ล่าสุด (SL = ราคาเข้า + shn × InpShieldLock_Pts)
   datetime pbt;          // v1.09 แท่ง (TF ของไม้) ล่าสุดที่ดูอยู่ → แท่งนี้ปิด = ประเมินกำไร (ทุกแท่ง)
   bool   pev;            // ประเมินตอนแท่งปิดแล้วอย่างน้อย 1 ครั้ง
   bool   gb;             // v1.09 ตัดจบเมื่อเสียกำไร > InpGiveback_Pct เปิดอยู่ (แท่งปิดตอนกำไร InpShieldLock_Pts – InpShieldTrig_Pts)
   long   tp_try;         // v1.02 ตั้ง TP (ไม้ที่ยังไม่มี TP) ครั้งถัดไปได้ตอนไหน (ms)
   double shield;         // SL โล่ (ขั้นบันได / หลังปิดครึ่ง) ที่ต้องย้ายไป (0 = ไม่ต้องย้าย)
   long   sl_try;         // ย้าย SL โล่ครั้งถัดไปได้ตอนไหน (ms)
   int    xr;             // EA ตัดสินปิดไม้เอง: 0 = ยัง / XR_ZEXIT / XR_BREAK / XR_HALF / XR_TP2 / XR_GIVEBACK / XR_TP
   bool   zset;           // v18.88 ตัดสินแล้วว่าใช้ตัดจบที่เส้น Z ไหม (ต้องมี Z ตอนเห็นไม้)
   bool   zon;            // v18.88 เส้น Z อยู่ฝั่งกำไรตอนเข้า → ใช้กฎเส้น Z
   bool   old;            // v18.90 ไม้ที่ค้างจากก่อนรีสตาร์ท (เห็นครั้งแรกเกิน 5 วิหลังเข้า)
   bool   zin_ok;         // v18.90 รู้ Z ตอนเข้า
   double zin;            // v18.90 Z_reg ตอนเข้า → TP2 ที่ −zin
   bool   hf;             // v18.90 ปิดครึ่งแรกแล้ว
   bool   fin;            // ราคาเลยโล่ก่อนย้าย SL → ส่งปิดแล้ว
   double td;             // v1.06 ไล่จี้ห่างราคาดีที่สุดกี่จุด = 1 SD ของแท่งปัจจุบัน (0 = ไม่ไล่จี้)
   int    ti;             // v18.94 ดึง SL ทุกกี่วินาที
   long   tnext;          // v18.94 ดึงครั้งถัดไป (ms)
   int    tsrc;           // ที่มาของการไล่จี้ (1 = ถึงเป้า / 2 = แตะเส้น Z)
   int    tfail;          // v18.94 ดึง SL ไม่สำเร็จติดกันกี่ครั้ง (ลดข้อความซ้ำ)
   bool   tg;             // v1.06 กำไรถึงเป้าแล้ว (ล็อก SL + ไล่จี้)
   double tgp;            // v1.06 เป้า (จุด) ตอนถึง
};
PosMon    g_pm[];
bool      g_ext_pause    = false;   // งดล่าอยู่ (มีไม้โล่แล้ว / ไล่จี้ / ปิดครึ่ง)
datetime  g_dl_day       = 0;       // v1.02 วันของขาดทุนสุทธิ (เวลาเซิร์ฟเวอร์ 00:00)
double    g_dl_pts       = 0.0;     // v1.06 ขาดทุนสุทธิ (จุด) ของวันนี้ = max(0, −ผลรวมจุดของไม้ที่ปิดวันนี้)
bool      g_dl_dirty     = true;    // มีดีลปิดใหม่ → คิดใหม่
uint      g_dl_ms        = 0;

// v1.03 / v1.04 กล่อง 2 ฝั่ง — ใช้ร่วมกันทั้ง EA จริงและ Tick Replay (index ฝั่ง: 0 = SELL STOP ล่าง / 1 = BUY STOP บน)
#define BOX_WAIT 0   // ยังไม่ถูกเกี่ยว (รอวาง / วางอยู่)
#define BOX_OPEN 1   // ถูกเกี่ยว ถืออยู่
#define BOX_SL   2   // ปิดชน SL (→ อีกฝั่งถูกเกี่ยวแล้ว = วาง Stop ฝั่งนี้ใหม่ = กลับฝั่ง)
#define BXE_NOFILL 1 // เหตุจบวงจร: ไม้แรกไม่ถูกเกี่ยว (ครบอายุ / มีไม้โล่ / ช่วงห้ามเวลา / ราคาเลยก่อนวาง)
#define BXE_PROT   2 // v1.07 ไม้กล่องได้โล่ / ไล่จี้ / ถึงเป้า = ยกเลิกกล่อง
#define BXE_OTHER  4 // อื่น ๆ (ไม้กล่องปิดแบบไม่ชน SL, Stop หายไปโดยไม่ถูกเกี่ยว)
struct Box {
   bool     active;       // วงจรกล่องทำงาน → งดล่า
   int      id;           // เลขวงจร
   int      src;          // ที่มา: 1 = ไม้ล่าชน SL ข้ามแท่ง / 2 = ตัดเสียกำไร / 3 = v1.07 ชนโล่ขั้นแรก
   int      tf;           // TF ของไม้ต้นทาง (0 = H4 / 1 = H1) → ไม้กล่องใช้ Z / แท่งของ TF นี้
   datetime t0;           // เวลาเปิดวงจร
   double   mid, bp, sp;  // จุดอ้างอิง (ตรึงตลอดวงจร) / Buy Stop / Sell Stop
   int      nfill;        // ไม้ที่ถูกเกี่ยวแล้วในวงจร (กลับฝั่ง = nfill − 1)
   int      st[2];        // สถานะฝั่ง (BOX_*)
   bool     pl[2];        // Replay: Stop ฝั่งนี้วางอยู่
   ulong    tk[2];        // EA จริง: ออเดอร์ Stop → โพซิชัน
   int      ri[2];        // Replay: index ไม้ใน g_rt
   int      fn[2];        // ไม้ที่ถือฝั่งนี้: 0 = ไม้แรก / n = กลับฝั่งครั้งที่ n
   bool     sh[2];        // ไม้ของฝั่งนี้มีโล่ / ไล่จี้ / ปิดครึ่งแล้ว (→ วงจรจบ)
   long     wait[2];      // EA จริง: เห็นว่าไม้ปิดตอนไหน (รอดีลปิดในประวัติ)
   long     next_try;     // EA จริง: วางไม่สำเร็จ → ลองใหม่หลังเวลานี้ (msc)
   int      endr;         // เหตุจบวงจร (BXE_*)
};
// การเตรียมกล่อง: ไม้ล่าที่ถือข้ามแท่งปิด (TF ของไม้) → ชน SL = เปิดกล่องที่ราคา SL นั้น
struct BoxArm {
   ulong    tk;           // EA จริง: ticket ของไม้ล่า
   int      ri;           // Replay: index ไม้ใน g_rt
   int      side;
   int      tf;
   double   sl;           // ราคา SL ของไม้ล่า (= จุดอ้างอิงของกล่อง)
   long     wait;         // EA จริง: เห็นว่าไม้ปิดตอนไหน (รอดีลปิดในประวัติ)
};
// ไม้ที่เพิ่งถูกตัดเสียกำไร (EA จริง) → เปิดกล่องที่ราคาตัดเมื่อไม้หายจากรายการ
struct BoxGb {
   ulong    tk;
   int      tf;
   double   mid;
   long     msc;
};
Box       g_box;                    // v1.03 กล่อง 2 ฝั่ง (EA จริง)
int       g_box_seq      = 0;       // เลขวงจรล่าสุด
bool      g_box_new[2];             // แท่งใหม่ของ TF k → เตรียมกล่องจากไม้ล่าที่ถือข้ามแท่งปิด
BoxArm    g_barm[];
BoxGb     g_bgb[];
BoxArm    g_bs1[];                  // v1.07 ไม้ที่ได้โล่ขั้นแรก (SL ยังอยู่ที่โล่ขั้นแรก) → ชนโล่ = เปิดกล่องที่ราคานั้น
int       g_trend = TR_NA;              // v1.08 เทรนด์ H4 (EA จริง) ของแท่ง H4 ปัจจุบัน
double    g_tr_a = 0.0, g_tr_b = 0.0, g_tr_c = 0.0;   // จุด REG A / B / C ที่ใช้ตัดสิน
datetime  g_tr_bar = 0;                 // แท่ง H4 ที่คิดเทรนด์แล้ว (0 = ยังไม่คิด)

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

// v1.01 TF ของระบบ k (0 = H4 / 1 = H1)
ENUM_TIMEFRAMES ZTF(int k) { return (k == 0) ? InpZ_Timeframe : InpZ2_Timeframe; }
datetime CurrentZBarTime(int k = 0) {
   return iTime(_Symbol, ZTF(k), 0);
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

// v1.01 2 ระบบ: H4 (Magic = InpMagic) / H1 (InpMagic2)
bool   OurMagic(long m)    { return (m == InpMagic || m == InpMagic2 || m == InpBoxMagic); }   // v1.03 + กล่อง
color  SideColor(int side) { return (side == 0) ? InpClrRegSell : InpClrRegBuy; }

bool IsOurPosition() {
   return (OurMagic(PositionGetInteger(POSITION_MAGIC)) &&
           PositionGetString(POSITION_SYMBOL) == _Symbol);
}

// จำนวนไม้ที่ถือ แยกตามฝั่ง (0 SELL / 1 BUY)
void CountPositions(int &c[]) {
   ArrayResize(c, 2);
   ArrayInitialize(c, 0);
   for(int i = PositionsTotal() - 1; i >= 0; i--) {
      ulong ticket = PositionGetTicket(i);
      if(ticket == 0 || !IsOurPosition()) continue;
      c[(PositionGetInteger(POSITION_TYPE) == POSITION_TYPE_BUY) ? 1 : 0]++;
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
              double &z_reg, double &fit, double &sigma, bool &floored, double &slope) {
   double n   = (double)InpZ_Period;
   double sx  = n * (n - 1.0) / 2.0;
   double sxx = (n - 1.0) * n * (2.0 * n - 1.0) / 6.0;

   double denom = n * sxx - sx * sx;
   double b     = (n * sxy - sx * sy) / denom;
   double a     = (sy - b * sx) / n;
   fit          = a + b * (n - 1.0);
   slope        = b;   // ความชันเส้นถดถอย (ราคาต่อแท่ง)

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

   z_reg = (y_last - fit) / sigma;
   return true;
}

bool BuildZCache(const double &c[], ZCache &zc) {
   int n = InpZ_Period;
   zc.ok  = false;
   zc.ref = c[n - 1];

   // แคชแท่งปิด n-1 แท่งล่าสุดสำหรับคำนวณสด (x = 0..n-2) + ส่วนต่างระหว่างแท่งปิด (n-2 ค่า)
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

bool ZAtPrice(const ZCache &zc, double price, double &zr, double &fit, double &sig, bool &fl, double &slope) {
   if(!zc.ok) return false;
   double n  = (double)InpZ_Period;
   double y  = price - zc.ref;
   double d0 = price - zc.last_close;
   return ComputeZ(zc.sY + y, zc.sXY + (n - 1.0) * y, zc.sYY + y * y, y,
                   zc.sD + d0, zc.sDD + d0 * d0, zr, fit, sig, fl, slope);
}

// Z_reg ที่ราคา price ของแท่งปัจจุบัน
bool ZRegAt(const ZCache &zc, double price, double &z) {
   double fit, sig, sl;
   bool   fl;
   return ZAtPrice(zc, price, z, fit, sig, fl, sl);
}

// ราคาที่ทำให้ Z_reg (ทิศของฝั่ง) = target ในแท่งปัจจุบัน — ขยายช่วงจากค่าเฉลี่ยราคาปิดทีละเท่าตัว แล้วแบ่งครึ่ง (bisection, จาก v16)
bool LevelPrice(const ZCache &zc, int side, double target, double &price) {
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
      if(!ZRegAt(zc, hi, z)) return false;
      if(g * z >= target) { found = true; break; }
      lo = hi;
   }
   if(!found) return false;
   for(int it = 0; it < 60; it++) {
      double mid = (lo + hi) / 2.0;
      if(!ZRegAt(zc, mid, z)) return false;
      if(g * z >= target) hi = mid; else lo = mid;
   }
   price = hi;
   return true;
}

// Z_reg ของแท่ง j ที่ราคา price (ราคาปิด c[j-n+1 .. j-1] + price) + ความชันเส้นถดถอย (ราคาต่อแท่ง)
bool ZForBarPrice(const double &c[], int j, double price, double &z_reg, double &slope) {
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
   double fit, sig;
   bool   fl;
   return ComputeZ(sy, sxy, syy, y, sd, sdd, z_reg, fit, sig, fl, slope);
}

// FR = Z_reg ณ ราคาเปิดแท่งปัจจุบัน
double FloatRegAtOpen(const ZCache &zc, double open) {
   double zr, fit, sig, sl;
   bool   fl;
   if(open <= 0.0 || !ZAtPrice(zc, open, zr, fit, sig, fl, sl)) return 0.0;
   return zr;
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
// v1.01 ชุดล่า 4 ชุด: index h = ระบบ × 2 + ฝั่ง (0-1 = H4 SELL / BUY, 2-3 = H1 SELL / BUY)
int    HK(int h)          { return h >> 1; }
int    HS(int h)          { return h & 1; }
double HStartZ(int k)     { return (k == 0) ? InpHuntStartZ : InpHunt2StartZ; }
// v1.08 เทรนด์ H4 ให้ชุดล่า H1 ฝั่ง side เริ่มไหม (ขาลง = SELL เท่านั้น / ขาขึ้น = BUY เท่านั้น / Sideway / ยังไม่รู้ = 2 ฝั่ง)
bool   TrendAllows(int trd, int side) { return (trd == TR_DN) ? (side == 0) : (trd == TR_UP) ? (side == 1) : true; }
string TrendTxt(int trd)     { return (trd == TR_DN) ? "ขาลง" : (trd == TR_UP) ? "ขาขึ้น" : (trd == TR_SW) ? "Sideway" : "ยังไม่รู้"; }
string TrendHuntTxt(int trd) { return (trd == TR_DN) ? "ล่าเฉพาะ SELL" : (trd == TR_UP) ? "ล่าเฉพาะ BUY" : "ล่า 2 ฝั่ง"; }
double HEndZ(int k)       { return (k == 0) ? InpHuntEndZ   : InpHunt2EndZ; }
long   HMagic(int k)      { return (k == 0) ? InpMagic : InpMagic2; }
int    MagicTF(long m)    { return (m == InpMagic2) ? 1 : 0; }
string TFName(ENUM_TIMEFRAMES tf) { return StringSubstr(EnumToString(tf), 7); }   // "PERIOD_H1" → "H1"
string HName(int h)       { return TFName(ZTF(HK(h))) + " " + SideTxt(HS(h)); }

void HuntClear(Hunt &H) {
   H.active = false; H.armed = false; H.id = 0; H.fills = 0; H.losses = 0; H.start = 0;
   H.e = 0.0; H.eb = 0.0; H.pos = 0; H.pmiss = 0; H.ri = -1;
   H.top = 0.0;
   H.spx = 0.0;
   H.tk = 0; H.gone = 0; H.on = false; H.op = 0.0; H.osl = 0.0; H.otp = 0.0; H.next_mod = 0; H.next_try = 0;
   H.net = 0.0; H.halt = false;
}

// จบชุดล่า (Z กลับ ≤ เกณฑ์จบ / งดล่าเพราะมีไม้โล่แล้ว / ไล่จี้ / ปิดครึ่ง): ล้างยอด / ไม้เสีย / สุทธิ — Stop ที่วางอยู่ถูกลบในรอบซิงก์ถัดไป
//   ไม้ที่ถืออยู่ถือต่อตามกติกาเดิม (ไม่ผูกกับชุดใหม่)
void HuntEnd(Hunt &H) { H.active = false; H.armed = false; H.losses = 0; H.net = 0.0; H.halt = false; H.pos = 0; H.pmiss = 0; H.ri = -1; }

// ช่วง InpNoStopBarEnd_Sec วินาทีสุดท้ายของแท่ง (TF ของระบบ k) → งดวาง Stop
bool NearBarEnd(datetime t, int k) {
   if(InpNoStopBarEnd_Sec <= 0) return false;
   long tf = PeriodSeconds(ZTF(k));
   if(tf <= 0) return false;
   return ((long)t % tf) >= tf - (long)InpNoStopBarEnd_Sec;
}

// แท่ง (TF ของ Z) ที่กำลังวิ่งกว้างพอให้วาง Stop ไหม (High − Low ของ Bid ≥ InpMinBarRange_Pts)
bool BarRangeOK(double hi, double lo) {
   if(InpMinBarRange_Pts <= 0.0) return true;
   return (hi > 0.0 && lo > 0.0 && hi - lo >= PtsToPrice(InpMinBarRange_Pts) - _Point * 0.5);
}

// ไม้ของชุดล่านี้ปิด (diff = กำไรเป็นราคา) → สะสมสุทธิ + นับไม้เสีย → ถึงเกณฑ์ = หยุดชุด
void HuntAddPnl(Hunt &H, double diff) {
   H.net += diff;
   if(diff < 0.0) H.losses++;
   if(InpHuntMaxLoss_Pts > 0.0 && -H.net >= PtsToPrice(InpHuntMaxLoss_Pts) - _Point * 0.5) H.halt = true;
   if(InpHuntMaxLosses > 0 && H.losses >= InpHuntMaxLosses) H.halt = true;
}

// ราคา Stop ที่ควรเป็นตอนนี้: ยอดตั้งแต่เริ่มไล่ ∓ ระยะ Stop | SL สำรองระหว่างรอ = Stop ± เพดาน (v18.86)
double HuntStopPx(const Hunt &H, int side) { return H.e - SideG(side) * PtsToPrice(InpStopDist_Pts); }
double HuntSLPx(const Hunt &H, int side)   { return HuntStopPx(H, side) + SideG(side) * PtsToPrice(InpMaxRisk_Pts); }

// v18.86 SL หลังถูกเกี่ยว: Z สูงสุดในแท่งปัจจุบัน (ทิศของฝั่ง, ที่ราคา ext = High ของแท่ง (SELL) / Low (BUY)) + InpSL_ZAdd → ราคาที่ Z เท่านั้น
//   SELL + สเปด sp (ชน SL ด้วย Ask) | เพดาน InpMaxRisk_Pts จากราคาเข้า pin | zmx = Z สูงสุดในแท่ง, raw = ราคาก่อนติดเพดาน
bool HuntZSL(const ZCache &zc, int side, double ext, double pin, double sp, double &sl, double &zmx, double &raw) {
   int    g = SideG(side);
   double z, p;
   if(!ZRegAt(zc, ext, z)) return false;
   zmx = g * z;
   if(!LevelPrice(zc, side, zmx + InpSL_ZAdd, p)) return false;
   raw = p + ((side == 0) ? sp : 0.0);
   sl  = raw;
   double cap = pin + g * PtsToPrice(InpMaxRisk_Pts);
   if(g * (sl - cap) > 0.0) sl = cap;
   return true;
}

string HuntComment(const Hunt &H, int h) { return StringFormat("%s %s%s%d-%d", InpOrderComment, (HK(h) == 0 ? "R-" : TFName(InpZ2_Timeframe) + "-"), (HS(h) == 0 ? "S" : "B"), H.id, H.fills + 1); }

// อัปเดตชุดล่าด้วยราคา + Z_reg (TF ของระบบ k) ของ tick: เริ่มชุด (Z ≥ HStartZ → ไล่ Stop ทันที) / จบชุด (≤ HEndZ) → จดยอด
void HuntUpdate(Hunt &H, int k, int side, double zr, double bid, double ask, datetime t, int &seq, int trd) {
   int    g  = SideG(side);
   double zd = g * zr;
   double pe = (side == 0) ? bid : ask;
   if(!H.active) {
      if(zd < HStartZ(k)) return;
      if(k == 1 && !TrendAllows(trd, side)) return;   // v1.08 ชุดล่า H1 เริ่มได้เฉพาะฝั่งตามเทรนด์ H4 (ชุดที่ทำงานอยู่ไม่กรอง)
      H.active = true; H.armed = true; H.id = ++seq; H.fills = 0; H.losses = 0; H.start = t;
      H.e = pe; H.eb = bid; H.net = 0.0; H.halt = false; H.top = bid; H.pos = 0; H.pmiss = 0; H.ri = -1;
      H.spx = bid; H.trd = trd;
      return;
   }
   if(zd <= HEndZ(k)) { HuntEnd(H); return; }
   if(g * pe > g * H.e) H.e = pe;
   if(g * bid > g * H.eb) H.eb = bid;   // v1.10
   if(g * bid > g * H.top) H.top = bid;
}

// Stop ถูกเกี่ยว → ถือไม้นี้ (pos) ไม่วาง Stop จนกว่าไม้ปิด (v18.86)
void HuntFilled(Hunt &H, ulong pos) {
   H.armed = false; H.fills++; H.pos = pos; H.pmiss = 0;
   H.tk = 0; H.gone = 0; H.on = false;
}
// v18.86 ไม้ของชุดปิดแล้ว → ไล่ Stop รอบใหม่จากราคาตอนนี้
void HuntRearm(Hunt &H, int side, double bid, double ask) {
   H.pos = 0; H.pmiss = 0; H.ri = -1;
   if(H.active) { H.armed = true; H.e = (side == 0) ? bid : ask; H.eb = bid; }
}

// ฝั่งนี้ต้องมี Stop ไหม (ไม่รวมตัวกรองเวลา / สเปรด)
bool HuntWant(const Hunt &H) { return H.active && H.armed && !H.halt; }

// v1.10 ยอดของรอบ (Bid) ใกล้ยอดครึ่งวันไหม: SELL ≥ สูงสุด − InpStopDist_Pts / BUY ≤ ต่ำสุด + InpStopDist_Pts (ข้อมูลไม่พร้อม / ปิดตัวกรอง = ผ่าน)
bool TopNear(int side, double eb, bool ok, double hi, double lo) {
   if(!ok || InpTopHours <= 0) return true;
   double d = PtsToPrice(InpStopDist_Pts);
   return (side == 0) ? (eb >= hi - d - _Point * 0.5) : (eb <= lo + d + _Point * 0.5);
}
// EA จริง: สูงสุด / ต่ำสุดของแท่ง M1 ที่ปิดแล้วในหน้าต่าง (คิดใหม่ทุกแท่ง M1 ใหม่)
double   g_tw_hi = 0.0, g_tw_lo = 0.0;
datetime g_tw_bar = 0;
bool     g_tw_ok  = false;
void TopWinLive() {
   if(InpTopHours <= 0) { g_tw_ok = false; return; }
   datetime t0 = iTime(_Symbol, PERIOD_M1, 0);
   if(t0 == 0 || t0 == g_tw_bar) return;
   double h[], l[];
   int n = InpTopHours * 60 - 1;
   if(CopyHigh(_Symbol, PERIOD_M1, 1, n, h) < 1 || CopyLow(_Symbol, PERIOD_M1, 1, n, l) < 1) return;   // ยังไม่พร้อม → ลองใหม่รอบหน้า
   g_tw_hi = h[ArrayMaximum(h)]; g_tw_lo = l[ArrayMinimum(l)]; g_tw_bar = t0; g_tw_ok = true;
}
// หน้าต่างครบ = แท่ง M1 ที่ปิดแล้ว + แท่ง M1 ปัจจุบัน + ราคาสด
bool TopHiLoLive(double bid, double &hi, double &lo) {
   hi = 0.0; lo = 0.0;
   if(!g_tw_ok || bid <= 0.0) return false;
   double h0 = iHigh(_Symbol, PERIOD_M1, 0), l0 = iLow(_Symbol, PERIOD_M1, 0);
   hi = MathMax(g_tw_hi, MathMax(h0, bid));
   lo = MathMin(g_tw_lo, bid);
   if(l0 > 0.0) lo = MathMin(lo, l0);
   return true;
}



// ---------- v1.03 / v1.04 กล่อง 2 ฝั่ง ----------
bool     BoxOn()                    { return InpBoxLife_Min > 0; }
void BoxClear(Box &B) {
   B.active = false; B.id = 0; B.src = 0; B.tf = 0; B.t0 = 0; B.mid = 0.0; B.bp = 0.0; B.sp = 0.0;
   B.nfill = 0; B.next_try = 0; B.endr = 0;
   for(int s = 0; s < 2; s++) { B.st[s] = BOX_WAIT; B.pl[s] = false; B.tk[s] = 0; B.ri[s] = -1; B.fn[s] = 0; B.sh[s] = false; B.wait[s] = 0; }
}
// เปิดวงจรใหม่ที่จุดอ้างอิง mid (src: 1 = ไม้ล่าชน SL ข้ามแท่ง / 2 = ตัดเสียกำไร / 3 = ชนโล่ขั้นแรก) → Stop ± InpBoxDist_Pts (v1.07 ไม่มีกรอบ / ด่านเวลา)
void BoxStart(Box &B, datetime t, int src, int tf, double mid, int &seq) {
   BoxClear(B);
   B.active = true; B.id = ++seq; B.src = src; B.tf = tf; B.t0 = t; B.mid = mid;
   B.bp = ND(mid + PtsToPrice(InpBoxDist_Pts)); B.sp = ND(mid - PtsToPrice(InpBoxDist_Pts));
}
datetime BoxExpiry(const Box &B)    { return B.t0 + (datetime)((long)InpBoxLife_Min * 60); }   // ไม้แรกต้องถูกเกี่ยวก่อนเวลานี้
double   BoxPx(const Box &B, int s) { return (s == 0) ? B.sp : B.bp; }   // ราคา Stop ของฝั่ง
double   BoxSL(const Box &B, int s) { return (s == 0) ? B.bp : B.sp; }   // SL = Stop ของอีกฝั่ง
int      BoxFlips(const Box &B)     { return MathMax(0, B.nfill - 1); }  // กลับฝั่งแล้วกี่ครั้ง
// วาง Stop ฝั่ง s ได้ไหม (ห่างราคาเกิน stops level) / ราคาเลยจุด Stop ของฝั่งไหนแล้ว
bool     BoxValid(const Box &B, int s, double bid, double ask, double stops) { return (s == 0) ? (bid - B.sp >= stops + _Point) : (B.bp - ask >= stops + _Point); }
bool     BoxPassed(const Box &B, double bid, double ask) { return (ask >= B.bp || bid <= B.sp); }
string   BoxSrcTxt(int src)         { return (src == 3) ? "ชนโล่ขั้นแรก" : (src == 2) ? "ตัดเสียกำไร" : "ชน SL ข้ามแท่ง"; }
string   BoxEndTxt(int r) {
   switch(r) {
      case BXE_NOFILL: return "ไม้แรกไม่ถูกเกี่ยว";
      case BXE_PROT:   return "ไม้กล่องได้โล่ / ไล่จี้ = ยกเลิกกล่อง";
   }
   return "อื่น ๆ";
}
string   BoxStTxt(int st)           { return (st == BOX_OPEN) ? "ถืออยู่" : (st == BOX_SL) ? "ชน SL" : "รอ"; }
void ArmRemove(BoxArm &a[], int k) {
   int n = ArraySize(a);
   for(int j = k; j < n - 1; j++) a[j] = a[j + 1];
   if(n > 0) ArrayResize(a, n - 1);
}
// TF ของไม้จาก Magic (ไม้กล่อง = TF ในคอมเมนต์ "BOX<วงจร>-<n>-<TF>-S / B")
int PosTF(long m, string cm) {
   if(m == InpBoxMagic) return (StringFind(cm, "-" + TFName(ZTF(1)) + "-") >= 0) ? 1 : 0;
   return MagicTF(m);
}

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

// ห้ามวาง Stop: ระหว่างตลาดพัก หรือ ≤ InpCloseBeforeBreak_Sec ก่อนตลาดพัก (ไม้ที่เข้าตอนนี้จะถูกบังคับปิดทันที)
bool NearBreak(datetime t) {
   if(!g_session_ok || g_run_count == 0) return false;
   datetime o, c;
   if(!LocateSpanAt(g_runs, g_run_count, t, o, c)) return true;
   return t >= c - (datetime)MathMax(InpCloseBeforeBreak_Sec, 60);   // H4: งดวาง Stop อย่างน้อย 60 วิก่อนพัก (แม้ไม่บังคับปิด)
}


// v18.87-88 จัดการกำไร (prof = ราคา, ราคาปิดจริงเทียบราคาเข้า)
#define XR_ZEXIT    1
#define XR_BREAK    2
#define XR_HALF     3   // v18.90 ปิดครึ่งแรกที่เส้น Z
#define XR_TP2      4   // v18.90 ครึ่งหลังถึง TP2
#define XR_GIVEBACK 5   // v1.09 เสียกำไร > InpGiveback_Pct ของกำไรสูงสุด (ระบบเปิดจากการเช็คตอนแท่งปิด)
#define XR_TP       6   // v1.02 ราคาเลย TP ก่อนตั้ง TP สำเร็จ (โหมดปิดครึ่ง)
#define XR_SDX      7   // v1.06 ไล่จี้ 1 SD: ราคาเลย SL ที่ควรเป็นแล้ว → ปิดไม้
//   v1.02 โล่ขั้นบันได: กำไรสูงสุดถึง InpShieldTrig_Pts × n → SL = ราคาเข้า + n × InpShieldLock_Pts
bool   AboveTrig(double prof)            { return PriceToPts(prof) >= InpShieldTrig_Pts - 1e-6; }
int    ShieldStep(double mfe)            { return (mfe > 0.0) ? (int)MathFloor(PriceToPts(mfe) / InpShieldTrig_Pts + 1e-9) : 0; }
double ShieldPx(double open, int dir, int n) { return ND(open + dir * n * PtsToPrice(InpShieldLock_Pts)); }
// v1.02 เสียกำไรเกิน InpGiveback_Pct % ของกำไรสูงสุด
bool   GivebackHit(double prof, double mfe) { return mfe > 0.0 && prof < mfe * (1.0 - InpGiveback_Pct / 100.0); }
datetime DayStart(datetime t)            { return t - (datetime)(t % DAY_SEC); }
//   v18.88 ตัดจบที่เส้น Z: zs = Z ฝั่งของไม้ (SELL = +Z / BUY = −Z) → ใช้เมื่อตอนเข้า zs > InpExitZ, ปิดเมื่อ zs ≤ InpExitZ
double ZSide(int dir, double z)          { return -dir * z; }
bool   ZExitOn(int dir, double z_in)     { return ZSide(dir, z_in) > InpExitZ; }
bool   ZExitHit(int dir, double z)       { return ZSide(dir, z) <= InpExitZ; }
//   v18.90 กำไรพอให้ปิดครึ่ง / Lot ครึ่งหนึ่ง (0 = แบ่งไม่ได้) / TP2 = Z ตรงข้ามกับ Z ตอนเข้า
bool   HalfMode()                        { return InpLotMode == LOTMODE_HALF; }
double TradeLot()                        { return NormalizeLot(HalfMode() ? InpLot * 2.0 : InpLot); }   // v18.91 Lot ของไม้ใหม่ตามโหมด
string LotModeTxt()                      { return HalfMode() ? StringFormat("ปิดครึ่ง (Lot %.2f: แตะเส้น Z กำไร > %.0f ปิดครึ่ง + โล่ +%.0f + TP2)", TradeLot(), InpHalfMinProfit_Pts, InpHalfLock_Pts)
                                                             : StringFormat("หลัก (Lot %.2f: แตะเส้น Z / ถึงเป้า → ไล่จี้ห่างราคาดีที่สุด 1 SD ทุก %d วิ)", TradeLot(), InpTrail_Sec); }
bool   HalfProfOK(double prof)           { return prof - PtsToPrice(InpHalfMinProfit_Pts) > _Point * 0.5; }
double HalfLot(double lot) {
   double step = SymbolInfoDouble(_Symbol, SYMBOL_VOLUME_STEP), vmin = SymbolInfoDouble(_Symbol, SYMBOL_VOLUME_MIN);
   if(step <= 0.0) step = 0.01;
   double h = MathFloor(lot / 2.0 / step + 1e-9) * step;
   if(h < vmin - 1e-9 || lot - h < vmin - 1e-9) return 0.0;
   int digits = (int)MathMax(0, MathCeil(-MathLog10(step) - 1e-9));
   return NormalizeDouble(h, digits);
}
bool   TP2Hit(int dir, double z_in, double z) { return ZSide(dir, z) <= -ZSide(dir, z_in); }
//   v1.06 ไล่จี้ SL = ราคาดีที่สุด (ราคาเข้า ± กำไรสูงสุด, ราคาปิดจริง) ∓ ระยะ
double TrailBestPx(int dir, double open, double mfe, double pts) { return ND(open + dir * (mfe - PtsToPrice(pts))); }
//   v1.06 1 SD = ตัวหาร Z_reg ของแท่งปัจจุบัน คิดที่ราคาปิดแท่งก่อน → คงที่ทั้งแท่ง (เปลี่ยนเมื่อแท่งปิด)
bool BarSD(const ZCache &zc, double &sd) {
   double zr, fit, slp;
   bool   fl;
   sd = 0.0;
   if(!zc.ok || !ZAtPrice(zc, zc.last_close, zr, fit, sd, fl, slp)) return false;
   return sd > 0.0;
}
string TP2Txt(int dir, double z_in)      { return StringFormat("Z %s %+.2f", (dir == -1 ? "≤" : "≥"), -z_in); }
// v18.90 Z_reg (TF ของระบบ k) ที่ราคา price ในแท่งที่มีเวลา t — คิดย้อนจากประวัติ (ไม้ที่ค้างตอนรีสตาร์ท)
bool ZRegHistAt(int k, datetime t, double price, double &z) {
   int sh = iBarShift(_Symbol, ZTF(k), t, false);
   if(sh < 0) return false;
   datetime b = iTime(_Symbol, ZTF(k), sh);
   if(b <= 0) return false;
   double c[];
   if(CopyClose(_Symbol, ZTF(k), (datetime)(b - 1), InpZ_Period, c) != InpZ_Period) return false;
   ZCache zc;
   if(!BuildZCache(c, zc)) return false;
   return ZRegAt(zc, price, z);
}
string ZExitTxt(int dir)                 { return (dir == -1) ? StringFormat("Z ≤ %+.1f", InpExitZ) : StringFormat("Z ≥ %+.1f", -InpExitZ); }
//   บังคับปิดก่อนตลาดพักรายวัน: เวลาปิดของช่วงเปิดที่มีเวลา t (0 = ไม่รู้ / ไม่มีพัก)
datetime BreakForceAt(datetime t) { if(InpCloseBeforeBreak_Sec < 0) return 0; datetime be = BreakCloseAt(t); return (be > 0) ? be - (datetime)InpCloseBeforeBreak_Sec : 0; }   // −1 = ไม่บังคับปิด
string TimeOrNone(datetime d, int flags) { return (d <= 0) ? "ไม่มี" : TimeToString(d, flags); }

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
bool RefreshClosedBars(int k) {
   datetime t0 = CurrentZBarTime(k);
   if(t0 == 0) return false;
   if(g_zv[k].ready && t0 == g_zv[k].bt) return true;
   int    n = InpZ_Period;
   double c[];
   if(CopyClose(_Symbol, ZTF(k), 1, n, c) != n) { g_zv[k].ready = false; return false; }
   BuildZCache(c, g_zv[k].zc);
   g_zv[k].ref   = g_zv[k].zc.ref;
   g_zv[k].hi    = iHigh(_Symbol, ZTF(k), 0);
   g_zv[k].lo    = iLow (_Symbol, ZTF(k), 0);
   g_zv[k].open  = iOpen(_Symbol, ZTF(k), 0);
   g_zv[k].fr    = FloatRegAtOpen(g_zv[k].zc, g_zv[k].open);
   if(g_zv[k].bt > 0 && t0 != g_zv[k].bt) g_box_new[k] = true;   // v1.03 แท่งปิด → เตรียมกล่อง
   g_zv[k].bt    = t0;
   g_zv[k].ready = true;
   return true;
}

// v1.01 Z สดทั้ง 2 TF → true = คิดได้อย่างน้อย 1 TF
bool UpdateZ(double bid) {
   for(int k = 0; k < 2; k++) {
      g_zv[k].valid = false;
      if(!RefreshClosedBars(k)) continue;
      if(bid > g_zv[k].hi) g_zv[k].hi = bid;
      if(g_zv[k].lo <= 0.0 || bid < g_zv[k].lo) g_zv[k].lo = bid;
      double zr, fit, sig, sl;
      bool   fl;
      if(!ZAtPrice(g_zv[k].zc, bid, zr, fit, sig, fl, sl)) continue;
      g_zv[k].z      = zr;
      g_zv[k].center = g_zv[k].ref + fit; g_zv[k].sigma = sig; g_zv[k].sfl = fl;
      g_zv[k].valid  = true;
   }
   return g_zv[0].valid || g_zv[1].valid;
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

string FillMsg(const Hunt &H, int h) {
   return StringFormat("✅ %s STOP ถูกเกี่ยว (ชุด %d ไม้ที่ %d) → ตั้ง SL ที่ Z สูงสุดในแท่ง %s + %.1f | ไล่ Stop รอบใหม่เมื่อไม้นี้ปิด", HName(h), H.id, H.fills + 1, TFName(ZTF(HK(h))), InpSL_ZAdd);
}

// v18.86 คิว SL หลังถูกเกี่ยว (EA จริง): คิด SL จาก Z ครั้งเดียวแล้วแก้ SL ของไม้ | ไม่สำเร็จ → ลองใหม่ทุก 1 วินาที (สูงสุด 60 ครั้ง)
// v1.02 กำไร (จุด) ของโพซิชันที่ปิดหมดแล้ว: ราคาออกเฉลี่ย (ถ่วง Lot) เทียบราคาเข้า — ปิดครึ่ง = รวมทั้งไม้ | false = ยังถืออยู่ / ไม่มีในประวัติ
bool PosPnlPts(long pid, double &pts) {
   pts = 0.0;
   if(pid <= 0 || !HistorySelectByPosition(pid)) return false;
   double vi = 0.0, si = 0.0, vo = 0.0, so = 0.0;
   int    dir = 0;
   for(int i = HistoryDealsTotal() - 1; i >= 0; i--) {
      ulong d = HistoryDealGetTicket(i);
      if(d == 0) continue;
      long   en = HistoryDealGetInteger(d, DEAL_ENTRY);
      double v  = HistoryDealGetDouble(d, DEAL_VOLUME), p = HistoryDealGetDouble(d, DEAL_PRICE);
      if(en == DEAL_ENTRY_IN) { vi += v; si += v * p; dir = (HistoryDealGetInteger(d, DEAL_TYPE) == DEAL_TYPE_BUY) ? 1 : -1; }
      else if(en == DEAL_ENTRY_OUT || en == DEAL_ENTRY_OUT_BY) { vo += v; so += v * p; }
   }
   if(dir == 0 || vi <= 0.0 || vo < vi - 1e-9) return false;
   pts = PriceToPts(dir * (so / vo - si / vi));
   return true;
}

// v1.06 ขาดทุนสุทธิ (จุด) ของวันนี้ (เวลาเซิร์ฟเวอร์) = max(0, −ผลรวมจุดของไม้ H4 + H1 + กล่องที่ปิดหมดวันนี้ (กำไร + ขาดทุน))
//   แคชไว้ → คิดใหม่เมื่อมีดีลปิด / ขึ้นวันใหม่ / ทุก 60 วิ (ไม่เปลี่ยนโพซิชันที่เลือกอยู่)
double DayLossPts() {
   datetime now = ServerNow(), d0 = DayStart(now);
   if(!g_dl_dirty && d0 == g_dl_day && GetTickCount() - g_dl_ms < 60000) return g_dl_pts;
   g_dl_day = d0; g_dl_ms = GetTickCount(); g_dl_dirty = false; g_dl_pts = 0.0;
   if(!HistorySelect(d0, (datetime)(now + DAY_SEC))) { g_dl_dirty = true; return 0.0; }
   long pid[];
   int  np = 0;
   for(int i = HistoryDealsTotal() - 1; i >= 0; i--) {
      ulong d = HistoryDealGetTicket(i);
      if(d == 0 || !OurMagic(HistoryDealGetInteger(d, DEAL_MAGIC)) || HistoryDealGetString(d, DEAL_SYMBOL) != _Symbol) continue;
      long en = HistoryDealGetInteger(d, DEAL_ENTRY);
      if(en != DEAL_ENTRY_OUT && en != DEAL_ENTRY_OUT_BY) continue;
      long p   = HistoryDealGetInteger(d, DEAL_POSITION_ID);
      bool dup = false;
      for(int j = 0; j < np && !dup; j++) dup = (pid[j] == p);
      if(!dup) { ArrayResize(pid, np + 1); pid[np++] = p; }
   }
   double net = 0.0;
   for(int j = 0; j < np; j++) { double pts; if(PosPnlPts(pid[j], pts)) net += pts; }   // v1.06 สุทธิ
   g_dl_pts = MathMax(0.0, -net);
   return g_dl_pts;
}
// v1.06 เป้า (จุด) = max(InpTPMin_Pts, ขาดทุนสุทธิวันนี้) — โหมดหลักคิดสดระหว่างถือ / โหมดปิดครึ่ง = ระยะ TP ตอนเข้า
double TPDistPts() { return MathMax(InpTPMin_Pts, DayLossPts()); }

struct ZSlReq { ulong tk; int h; long next; int tries; };   // h = index ชุดล่า (v1.01)
ZSlReq g_zsl[];
void ZslAdd(ulong tk, int h) {
   if(tk == 0) return;
   for(int k = ArraySize(g_zsl) - 1; k >= 0; k--) if(g_zsl[k].tk == tk) return;
   int n = ArraySize(g_zsl);
   ArrayResize(g_zsl, n + 1);
   g_zsl[n].tk = tk; g_zsl[n].h = h; g_zsl[n].next = 0; g_zsl[n].tries = 0;
}
void ZslRemove(int k) {
   int n = ArraySize(g_zsl);
   for(int j = k; j < n - 1; j++) g_zsl[j] = g_zsl[j + 1];
   if(n > 0) ArrayResize(g_zsl, n - 1);
}
bool ZslHas(ulong tk) { for(int k = ArraySize(g_zsl) - 1; k >= 0; k--) if(g_zsl[k].tk == tk) return true; return false; }
void ZslLive(long now_msc, double bid, double ask) {
   for(int k = ArraySize(g_zsl) - 1; k >= 0; k--) {
      if(now_msc < g_zsl[k].next) continue;
      ulong t = g_zsl[k].tk;
      int   h = g_zsl[k].h, s = HS(h), f = HK(h);
      g_zsl[k].next = now_msc + 1000;
      if(++g_zsl[k].tries > 60) { PrintFormat("⚠️ ตั้ง SL ตาม Z ของไม้ #%I64u ไม่สำเร็จ → คง SL สำรอง", t); ZslRemove(k); continue; }
      if(!PositionSelectByTicket(t)) continue;   // ยังไม่เห็นโพซิชัน / ปิดแล้ว → ลองใหม่ (ครบจำนวนครั้งแล้วเลิก)
      double pin = PositionGetDouble(POSITION_PRICE_OPEN);
      double ext = (s == 0) ? MathMax(g_zv[f].hi, bid) : MathMin(g_zv[f].lo, bid);
      double sl, zmx, raw;
      if(!HuntZSL(g_zv[f].zc, s, ext, pin, ask - bid, sl, zmx, raw)) continue;
      double stops = (double)SymbolInfoInteger(_Symbol, SYMBOL_TRADE_STOPS_LEVEL) * _Point;
      if(s == 0 && sl < ask + stops + _Point) sl = ask + stops + _Point;
      if(s == 1 && sl > bid - stops - _Point) sl = bid - stops - _Point;
      sl = ND(sl);
      double tp = PositionGetDouble(POSITION_TP), tpd = 0.0;   // v1.02 ยังไม่มี TP → TP = max(InpTPMin_Pts, ขาดทุนสุทธิของวัน) ตั้งพร้อม SL
      if(tp <= 0.0 && HalfMode()) {   // v1.06 TP บนโบรกเฉพาะโหมดปิดครึ่ง
         tpd = TPDistPts();
         double tw = ND(pin + SideDir(s) * PtsToPrice(tpd));
         if(SideDir(s) * (tw - ((s == 0) ? ask : bid)) > stops + _Point) tp = tw; else tpd = 0.0;   // ราคาเลย TP แล้ว → ไม่ตั้ง (ManagePositions ปิดให้)
      }
      if(trade.PositionModify(t, sl, tp)) {
         g_last_status = StringFormat("🎯 SL ไม้ #%I64u (%s) = %s ← Z สูงสุดในแท่ง %+.2f + %.1f%s%s", t, HName(h), DoubleToString(sl, _Digits), SideG(s) * zmx, InpSL_ZAdd,
                                      (s == 0 ? StringFormat(" + สเปด %.0f", PriceToPts(ask - bid)) : ""), (MathAbs(sl - ND(raw)) > _Point * 0.5 ? StringFormat(" (ติดเพดาน %.0f)", InpMaxRisk_Pts) : ""));
         if(tpd > 0.0) g_last_status += StringFormat(" | TP %s (%.0f จุด = max(%.0f, ขาดทุนสุทธิวันนี้ %.0f))", DoubleToString(tp, _Digits), tpd, InpTPMin_Pts, DayLossPts());
         if(!HalfMode()) g_last_status += StringFormat(" | 🎯 เป้า %.0f จุด (ขาดทุนสุทธิวันนี้ %.0f) → ถึงแล้วล็อก + ไล่จี้ 1 SD", TPDistPts(), DayLossPts());   // v1.06
         Print(g_last_status);
         for(int j = ArraySize(g_pm) - 1; j >= 0; j--) if(g_pm[j].tk == t) { if(g_pm[j].tp_try < now_msc + 3000) g_pm[j].tp_try = now_msc + 3000; break; }   // TPSync รอข้อมูลโพซิชันอัปเดตก่อน
         ZslRemove(k);
      }
   }
}

// v18.86 ไม้ของชุดปิดแล้ว (EA จริง) → ไล่รอบใหม่ | ยังไม่เห็นดีลปิดในประวัติ → รอไม่เกิน 30 วิ
void HuntPosLive(Hunt &H, int s, long now_msc, double bid, double ask) {
   if(H.pos == 0) return;
   if(PositionSelectByTicket(H.pos)) { H.pmiss = 0; return; }
   if(PosCloseReason(H.pos) < 0) {
      if(H.pmiss == 0) H.pmiss = now_msc;
      if(now_msc - H.pmiss < 30000) return;
   }
   PrintFormat("🔁 ไม้ #%I64u ของชุดล่า %d (%s) ปิดแล้ว → ไล่ Stop รอบใหม่", H.pos, H.id, SideTxt(s));
   HuntRearm(H, s, bid, ask);
}

// ซิงก์ Stop ของชุดล่าทั้ง 4 ชุด (H4 / H1 × 2 ฝั่ง) (ทุก tick + 200 ms):
//   อัปเดตขั้น / ยอด → ลบ Stop ที่ไม่ควรมี (นอกชุดล่า / ขั้นนี้เข้าแล้ว / หยุดชุด / ช่วงห้ามเข้า / ใกล้ตลาดพัก / สเปรดกว้าง / แท่งเล็ก / วินาทีท้ายแท่ง / ใบซ้ำ / ออเดอร์ชนิดอื่น) → วางที่ขาด → ขยับตามยอด / ขั้น
// มีไม้จริง (H4 / H1) ที่มีโล่แล้ว / ไล่จี้อยู่ / ปิดครึ่งแล้ว ยังถืออยู่ไหม (→ งดล่าทั้ง 2 ระบบ)
bool ShieldPausedLive() {
   for(int i = ArraySize(g_pm) - 1; i >= 0; i--) if((g_pm[i].sh || g_pm[i].td > 0.0 || g_pm[i].hf || g_pm[i].tg) && PositionSelectByTicket(g_pm[i].tk)) return true;   // มีโล่ / ไล่จี้ / ปิดครึ่งแล้ว
   return false;
}

void HuntLiveSync(datetime now, int ts, long now_msc, double bid, double ask) {
   TrendLive();   // v1.08 เทรนด์ H4 (กรองการเริ่มชุดล่า H1)
   TopWinLive();  // v1.10 ยอดครึ่งวัน (กรองการวาง Stop ชุดล่า H4)
   BoxLiveSync(now, ts, now_msc, bid, ask);   // v1.03 กล่อง 2 ฝั่ง (ก่อนชุดล่า)
   if(!g_zv[0].valid && !g_zv[1].valid) return;
   bool pause = g_box.active || ShieldPausedLive();   // v1.03 + วงจรกล่องทำงาน   // มีไม้โล่แล้ว / ไล่จี้ / ปิดครึ่ง → จบทุกชุด + ไม่วาง Stop (ใบที่รอถูกลบในลูปด้านล่าง)
   if(pause != g_ext_pause) {
      g_ext_pause   = pause;
      g_last_status = (pause && g_box.active) ? StringFormat("⏸️ งดล่า (H4 + H1): กล่อง %d ทำงาน → ลบ Stop ที่รอ + จบชุดล่าทุกชุด (กลับมาล่าเมื่อวงจรกล่องจบ)", g_box.id)
                    : pause ? StringFormat("⏸️ งดล่า (H4 + H1): มีไม้โล่แล้ว (กำไรเคยถึง %.0f) / ไล่จี้ SL / ปิดครึ่งแล้ว → ลบ Stop ที่รอ + จบชุดล่าทุกชุด จนกว่าไม้นั้นปิด", InpShieldTrig_Pts)
                            : "▶️ กลับมาล่าตามปกติ (เริ่มชุดใหม่เมื่อ Z ถึงเกณฑ์)";
      Print(g_last_status);
   }
   ZslLive(now_msc, bid, ask);   // v18.86 SL ตาม Z ของไม้ที่เพิ่งถูกเกี่ยว (ทำแม้งดล่า)
   for(int h = 0; h < 4; h++) {
      if(pause) { if(g_h[h].active) HuntEnd(g_h[h]); continue; }
      int k = HK(h), s = HS(h);
      HuntPosLive(g_h[h], s, now_msc, bid, ask);
      if(g_zv[k].valid) HuntUpdate(g_h[h], k, s, g_zv[k].z, bid, ask, now, g_hunt_seq, g_trend);
   }
   bool base = !pause && (ts == TS_OPEN) && !NearBreak(now) && TradeAllowed() && !SpreadBlocked(g_spread_blk, bid, ask);
   bool want[4], seen[4];
   double twh, twl;
   bool   twok = TopHiLoLive(bid, twh, twl);   // v1.10
   for(int h = 0; h < 4; h++) {   // v18.82 ซ้อนไม้ได้ | v1.01 แท่งกรอง / วินาทีท้ายแท่ง ตาม TF ของระบบ | v1.10 H4 ยอดต้องใกล้ยอดครึ่งวัน
      int k = HK(h);
      want[h] = base && g_zv[k].valid && BarRangeOK(g_zv[k].hi, g_zv[k].lo) && !NearBarEnd(now, k) && HuntWant(g_h[h])
                && (k != 0 || TopNear(HS(h), g_h[h].eb, twok, twh, twl));
      seen[h] = false;
   }
   for(int i = OrdersTotal() - 1; i >= 0; i--) {
      ulong t = OrderGetTicket(i);
      if(t == 0 || !IsOurOrder()) continue;
      if(OrderGetInteger(ORDER_MAGIC) == InpBoxMagic) {   // v1.03 ใบของกล่อง: ของวงจรนี้ = ข้าม / ค้าง (รีสตาร์ท / วงจรจบแล้ว) = ลบ
         if(g_box.active && (t == g_box.tk[0] || t == g_box.tk[1])) continue;
         if(now >= g_del_retry && !trade.OrderDelete(t)) g_del_retry = now + 1;
         continue;
      }
      int  s       = -1;
      bool is_stop = HuntOrderType(OrderGetInteger(ORDER_TYPE), s);
      int  h       = is_stop ? MagicTF(OrderGetInteger(ORDER_MAGIC)) * 2 + s : -1;   // ระบบจาก Magic + ฝั่งจากชนิด Stop
      if(is_stop && want[h] && !seen[h] && (g_h[h].tk == t || g_h[h].tk == 0)) {   // ใบของชุดล่า (หรือรับใบที่ค้างจากก่อนรีสตาร์ท)
         seen[h] = true;
         g_h[h].tk = t; g_h[h].op = OrderGetDouble(ORDER_PRICE_OPEN); g_h[h].osl = OrderGetDouble(ORDER_SL); g_h[h].otp = OrderGetDouble(ORDER_TP);
         continue;
      }
      if(is_stop && g_h[h].tk == t) { g_h[h].tk = 0; g_h[h].gone = t; }   // เลิกติดตามใบนี้ (ถ้าถูกเกี่ยวระหว่างลบ OnTradeTransaction ยังรู้)
      if(now < g_del_retry) continue;
      if(!trade.OrderDelete(t)) g_del_retry = now + 1;
   }
   for(int h = 0; h < 4; h++) HuntLiveSide(g_h[h], h, seen[h], want[h], now_msc, bid, ask);
}

// ชุด h (ระบบ × 2 + ฝั่ง): ใบที่หายไป (ถูกเกี่ยว?) → วาง Stop ที่ขาด → ขยับตามยอด
void HuntLiveSide(Hunt &H, int h, bool seen, bool want, long now_msc, double bid, double ask) {
   int s = HS(h);
   if(H.tk != 0 && !seen) {
      ulong t = H.tk;
      if(StopWasFilled(t)) { g_last_status = FillMsg(H, h); Print(g_last_status); HuntFilled(H, t); ZslAdd(t, h); }
      else { H.tk = 0; H.gone = t; H.next_try = now_msc + 3000; }   // ยังยืนยันไม่ได้ → รอดีลจาก OnTradeTransaction ก่อนวางใหม่
   }
   if(!want || now_msc < H.next_try) return;
   double stops  = (double)SymbolInfoInteger(_Symbol, SYMBOL_TRADE_STOPS_LEVEL)  * _Point;
   double freeze = (double)SymbolInfoInteger(_Symbol, SYMBOL_TRADE_FREEZE_LEVEL) * _Point;
   double p  = ND(HuntStopPx(H, s)), sl = ND(HuntSLPx(H, s));   // SL สำรอง (เพดาน) — SL จริงตั้งหลังถูกเกี่ยว (v18.86)
   if(!HuntStopValid(s, p, sl, bid, ask, stops)) return;   // ราคาหันเลยจุด Stop ไปแล้ว / ชิดเกิน → รอ
   double tp = 0.0;   // Stop ไม่มี TP (v1.02 ตั้ง TP ตอนถูกเกี่ยวพร้อม SL ตาม Z)
   if(H.tk == 0) {
      string cm = HuntComment(H, h);
      trade.SetExpertMagicNumber((ulong)HMagic(HK(h)));
      double lot = TradeLot();
      bool   ok = (s == 0) ? trade.SellStop(lot, p, _Symbol, sl, tp, ORDER_TIME_GTC, 0, cm)
                           : trade.BuyStop (lot, p, _Symbol, sl, tp, ORDER_TIME_GTC, 0, cm);
      uint   rc = trade.ResultRetcode();
      if(ok && (rc == TRADE_RETCODE_DONE || rc == TRADE_RETCODE_PLACED) && trade.ResultOrder() > 0) {
         H.tk = trade.ResultOrder(); H.op = p; H.osl = sl; H.otp = tp; H.next_mod = now_msc + (long)InpStopModSec * 1000;
         g_last_status = StringFormat("📌 วาง %s STOP %.2f lot #%I64u @ %s (ยอด %s ∓ %.0f) | SL สำรอง %s | ชุด %d ไม้ที่ %d, เสียแล้ว %d ไม้",
                                      HName(h), lot, H.tk, DoubleToString(p, _Digits), DoubleToString(H.e, _Digits), InpStopDist_Pts, DoubleToString(sl, _Digits),
                                      H.id, H.fills + 1, H.losses);
         Print(g_last_status);
      } else {
         H.next_try    = now_msc + 1000;
         g_last_status = StringFormat("❌ วาง %s STOP ไม่สำเร็จ: %u %s", HName(h), rc, trade.ResultRetcodeDescription());
         Print(g_last_status);
      }
      return;
   }
   if(!HuntNeedMove(H, s, p, sl, tp, now_msc)) return;
   if(s == 0 ? (bid - H.op <= freeze) : (H.op - ask <= freeze)) return;   // ราคาชิด Stop เกิน freeze level → โบรกไม่ให้แก้
   if(trade.OrderModify(H.tk, p, sl, tp, ORDER_TIME_GTC, 0)) { H.op = p; H.osl = sl; H.otp = tp; H.next_mod = now_msc + (long)InpStopModSec * 1000; }
   else {
      H.next_try = now_msc + 1000;
      PrintFormat("⚠️ ขยับ %s STOP #%I64u ไม่สำเร็จ: %u %s (จะลองใหม่)", HName(h), H.tk, trade.ResultRetcode(), trade.ResultRetcodeDescription());
   }
}

// เหตุปิดของไม้ (ดีลปิดในประวัติ): 1 = ชน SL / 0 = แบบอื่น / −1 = ยังไม่มีในประวัติ
int PosCloseReason(ulong tk) {
   if(!HistorySelectByPosition((long)tk)) return -1;
   for(int i = HistoryDealsTotal() - 1; i >= 0; i--) {
      ulong d = HistoryDealGetTicket(i);
      if(d == 0) continue;
      long en = HistoryDealGetInteger(d, DEAL_ENTRY);
      if(en != DEAL_ENTRY_OUT && en != DEAL_ENTRY_OUT_BY) continue;
      return (HistoryDealGetInteger(d, DEAL_REASON) == DEAL_REASON_SL) ? 1 : 0;
   }
   return -1;
}

// ---------- v1.03 กล่อง 2 ฝั่ง (EA จริง) ----------
string BoxTag(int s) { return StringFormat("กล่อง %d %s STOP", g_box.id, SideTxt(s)); }

// ไม้นี้มีโล่ / ไล่จี้ / ปิดครึ่งแล้วไหม (ปิดที่ SL = ชนโล่ / ไล่จี้ ไม่ใช่ชน SL)
bool PosShielded(ulong tk) {
   for(int i = ArraySize(g_pm) - 1; i >= 0; i--) if(g_pm[i].tk == tk) return g_pm[i].sh || g_pm[i].td > 0.0 || g_pm[i].hf || g_pm[i].tg;   // v1.06 + ถึงเป้า
   return false;
}

// ไม้ถูกตัดเสียกำไรสำเร็จ (ManagePositions) → จด (เปิดกล่องเมื่อไม้หายจากรายการ)
void BoxGbAdd(ulong tk, int tf, double mid, long now_msc) {
   if(!BoxOn()) return;
   int n = ArraySize(g_bgb);
   ArrayResize(g_bgb, n + 1);
   g_bgb[n].tk = tk; g_bgb[n].tf = tf; g_bgb[n].mid = mid; g_bgb[n].msc = now_msc;
}
void BgbRemove(int k) {
   int n = ArraySize(g_bgb);
   for(int j = k; j < n - 1; j++) g_bgb[j] = g_bgb[j + 1];
   if(n > 0) ArrayResize(g_bgb, n - 1);
}

// v1.07 ไม้ได้โล่ขั้นแรก (SL = ราคาโล่) → จด: ชนโล่ขั้นแรก = เปิดกล่องที่ราคาโล่
void BoxS1Add(ulong tk, int tf, double sl, int dir) {
   if(!BoxOn()) return;
   for(int k = ArraySize(g_bs1) - 1; k >= 0; k--) if(g_bs1[k].tk == tk) return;
   int n = ArraySize(g_bs1);
   ArrayResize(g_bs1, n + 1);
   g_bs1[n].tk = tk; g_bs1[n].ri = -1; g_bs1[n].tf = tf; g_bs1[n].sl = sl; g_bs1[n].wait = 0; g_bs1[n].side = (dir == 1) ? 1 : 0;
}
// v1.07 SL ของไม้ยังเป็นโล่ขั้นแรกไหม (ไม่ใช่โล่ขั้น 2+ / ไล่จี้ / ล็อกเป้า / ปิดครึ่ง)
bool PosS1(ulong tk) {
   for(int i = ArraySize(g_pm) - 1; i >= 0; i--) if(g_pm[i].tk == tk) return g_pm[i].sh && g_pm[i].shn == 1 && g_pm[i].td <= 0.0 && !g_pm[i].tg && !g_pm[i].hf;
   return false;
}

// เปิดวงจรกล่อง (src: 1 = ไม้ล่าชน SL ข้ามแท่ง / 2 = ตัดเสียกำไร / 3 = v1.07 ชนโล่ขั้นแรก) — ทีละ 1 กล่อง / มีไม้โล่ถืออยู่ = ไม่เปิด
void BoxTrigLive(int src, int tf, double mid, datetime now, bool xp, string why) {
   if(!BoxOn()) return;
   if(g_box.active) { PrintFormat("📦 ไม่เปิดกล่องใหม่: %s แต่กล่อง %d ยังทำงานอยู่ (ทีละ 1 กล่อง)", why, g_box.id); return; }
   if(xp) { PrintFormat("📦 ไม่เปิดกล่อง: %s แต่มีไม้โล่ / ไล่จี้ / ปิดครึ่ง / ถึงเป้าถืออยู่", why); return; }
   BoxStart(g_box, now, src, tf, mid, g_box_seq);
   g_last_status = StringFormat("📦 เปิดกล่อง %d (%s, %s): %s → จุดอ้างอิง %s | BUY STOP %s / SELL STOP %s (SL = Stop อีกฝั่ง, ชน SL = กลับฝั่ง) | ยกเลิกเมื่อไม้กล่องได้โล่ / ไล่จี้ | งดล่าจนกว่าวงจรจบ",
                                g_box.id, BoxSrcTxt(src), TFName(ZTF(tf)), why, DoubleToString(g_box.mid, _Digits), DoubleToString(g_box.bp, _Digits), DoubleToString(g_box.sp, _Digits));
   Print(g_last_status);
}

// วาง Stop ฝั่ง s ของกล่อง (Magic ของกล่อง, คอมเมนต์ "BOX<วงจร>-<รอบ>-<TF>-S / B")
bool BoxPlaceLive(int s, long now_msc) {
   double p  = BoxPx(g_box, s), sl = BoxSL(g_box, s);
   string cm = StringFormat("%s BOX%d-%d-%s-%s", InpOrderComment, g_box.id, BoxFlips(g_box), TFName(ZTF(g_box.tf)), (s == 0 ? "S" : "B"));   // v1.04 เลขกลาง = กลับฝั่งแล้วกี่ครั้งตอนวาง
   double lot = TradeLot();
   trade.SetExpertMagicNumber((ulong)InpBoxMagic);
   bool   ok = (s == 0) ? trade.SellStop(lot, p, _Symbol, sl, 0.0, ORDER_TIME_GTC, 0, cm)
                        : trade.BuyStop (lot, p, _Symbol, sl, 0.0, ORDER_TIME_GTC, 0, cm);
   uint   rc = trade.ResultRetcode();
   trade.SetExpertMagicNumber((ulong)InpMagic);
   if(ok && (rc == TRADE_RETCODE_DONE || rc == TRADE_RETCODE_PLACED) && trade.ResultOrder() > 0) {
      g_box.tk[s]   = trade.ResultOrder();
      g_last_status = StringFormat("📦 วาง %s %.2f lot #%I64u @ %s | SL %s (Stop อีกฝั่ง) | จุดอ้างอิง %s%s", BoxTag(s), lot, g_box.tk[s], DoubleToString(p, _Digits),
                                   DoubleToString(sl, _Digits), DoubleToString(g_box.mid, _Digits), (g_box.nfill > 0 ? " | รอกลับฝั่ง" : ""));
      Print(g_last_status);
      return true;
   }
   g_box.next_try = now_msc + 1000;
   g_last_status  = StringFormat("❌ วาง %s ไม่สำเร็จ: %u %s", BoxTag(s), rc, trade.ResultRetcodeDescription());
   Print(g_last_status);
   return false;
}

// v1.07 วางคู่แรกไม่ทัน (ราคาเลยจุด Stop ฝั่ง s ไปแล้ว) → เข้าตลาดฝั่ง s ทันที (SL = Stop อีกฝั่ง)
bool BoxMarketLive(int s, long now_msc, double bid, double ask, double stops) {
   double sl = BoxSL(g_box, s);
   if(s == 1 ? (bid - sl < stops + _Point) : (sl - ask < stops + _Point)) return false;   // SL ชิดเกิน (ราคากลับมาที่ Stop อีกฝั่ง) → รอ
   string cm = StringFormat("%s BOX%d-%d-%s-%s", InpOrderComment, g_box.id, BoxFlips(g_box), TFName(ZTF(g_box.tf)), (s == 0 ? "S" : "B"));
   double lot = TradeLot();
   trade.SetExpertMagicNumber((ulong)InpBoxMagic);
   bool   ok = (s == 1) ? trade.Buy(lot, _Symbol, 0.0, sl, 0.0, cm) : trade.Sell(lot, _Symbol, 0.0, sl, 0.0, cm);
   uint   rc = trade.ResultRetcode();
   trade.SetExpertMagicNumber((ulong)InpMagic);
   if(ok && rc == TRADE_RETCODE_DONE && trade.ResultOrder() > 0) {
      g_box.tk[s] = trade.ResultOrder();
      PrintFormat("📦 กล่อง %d: ราคาเลยจุด %s STOP %s ก่อนวางได้ → เข้าตลาด %s #%I64u @ %s | SL %s (Stop อีกฝั่ง)", g_box.id, SideTxt(s), DoubleToString(BoxPx(g_box, s), _Digits),
                  SideTxt(s), g_box.tk[s], DoubleToString(trade.ResultPrice(), _Digits), DoubleToString(sl, _Digits));
      BoxFillLive(s, g_box.tk[s], trade.ResultPrice());
      return true;
   }
   g_box.next_try = now_msc + 1000;
   g_last_status  = StringFormat("❌ กล่อง %d: เข้าตลาด %s ไม่สำเร็จ: %u %s", g_box.id, SideTxt(s), rc, trade.ResultRetcodeDescription());
   Print(g_last_status);
   return false;
}

// v1.04 Stop ฝั่ง s ถูกเกี่ยว → ถือไม้ (ไม้แรก / กลับฝั่งครั้งที่ n)
void BoxFillLive(int s, ulong t, double px) {
   if(g_box.st[s] != BOX_WAIT) return;
   g_box.st[s] = BOX_OPEN; g_box.sh[s] = false; g_box.wait[s] = 0;
   g_box.fn[s] = g_box.nfill++;
   g_last_status = StringFormat("✅ %s #%I64u ถูกเกี่ยว%s (%s) | SL %s", BoxTag(s), t, (px > 0.0 ? " @ " + DoubleToString(px, _Digits) : ""),
                                (g_box.fn[s] == 0 ? "ไม้แรก" : StringFormat("กลับฝั่งครั้งที่ %d", g_box.fn[s])), DoubleToString(BoxSL(g_box, s), _Digits));
   Print(g_last_status);
}

// v1.04 จบวงจร: ลบ Stop ที่รอ (ไม่สำเร็จ → ลูปออเดอร์ใน HuntLiveSync ลบให้) | ไม้ที่ถือ ถือต่อ
void BoxEndLive(int r, string why) {
   for(int s = 0; s < 2; s++) {
      ulong t = g_box.tk[s];
      if(g_box.st[s] == BOX_WAIT && t != 0 && OrderSelect(t) && !trade.OrderDelete(t))
         PrintFormat("⚠️ ลบ %s #%I64u ไม่สำเร็จ: %u %s (จะลองใหม่)", BoxTag(s), t, trade.ResultRetcode(), trade.ResultRetcodeDescription());
   }
   g_box.endr   = r;
   g_box.active = false;
   g_last_status = StringFormat("📦 กล่อง %d จบ: %s (%s) | กลับฝั่ง %d ครั้ง → %s", g_box.id, BoxEndTxt(r), why, BoxFlips(g_box),
                                (ShieldPausedLive() ? "งดล่าต่อจนไม้โล่ / ไล่จี้ปิด" : "กลับมาล่าตามปกติ"));
   Print(g_last_status);
}

// แท่ง (TF q) ปิด: ไม้ล่าของ TF นั้นที่ยังถือ (ยังไม่โล่ / ไล่จี้, มี SL) = ถือข้ามแท่ง → เตรียมกล่องที่ราคา SL ของไม้นั้น
void BoxArmLive(int q) {
   long mg = (q == 0) ? InpMagic : InpMagic2;
   for(int i = PositionsTotal() - 1; i >= 0; i--) {
      ulong t = PositionGetTicket(i);
      if(t == 0 || PositionGetInteger(POSITION_MAGIC) != mg || PositionGetString(POSITION_SYMBOL) != _Symbol) continue;
      double sl = PositionGetDouble(POSITION_SL);
      if(sl <= 0.0 || PosShielded(t)) continue;
      bool has = false;
      for(int k = ArraySize(g_barm) - 1; k >= 0; k--) if(g_barm[k].tk == t) { g_barm[k].sl = sl; has = true; }
      if(has) continue;
      int n = ArraySize(g_barm);
      ArrayResize(g_barm, n + 1);
      g_barm[n].tk = t; g_barm[n].ri = -1; g_barm[n].tf = q; g_barm[n].sl = sl; g_barm[n].wait = 0;
      g_barm[n].side = (PositionGetInteger(POSITION_TYPE) == POSITION_TYPE_BUY) ? 1 : 0;
      PrintFormat("📦 เตรียมกล่อง: ไม้ล่า #%I64u (%s %s) ถือข้ามแท่ง %s ปิด → ชน SL %s = เปิดกล่องที่ราคานั้น", t, TFName(ZTF(q)), SideTxt(g_barm[n].side), TFName(ZTF(q)), DoubleToString(sl, _Digits));
   }
}

// ซิงก์กล่อง (ทุก tick + 200 ms, ก่อนซิงก์ชุดล่า): ไม้ล่าที่เตรียมไว้ชน SL / ไม้ที่ถูกตัดเสียกำไร = เปิดกล่อง → ขั้นของกล่อง → แท่งปิด = เตรียมไม้ล่าที่ถือข้ามแท่ง
void BoxLiveSync(datetime now, int ts, long now_msc, double bid, double ask) {
   bool xp = ShieldPausedLive();   // มีไม้โล่ / ไล่จี้ / ปิดครึ่งถืออยู่ → ไม่เปิดกล่องใหม่ / กล่องที่ยังไม่ถูกเกี่ยว = ลบ
   for(int k = ArraySize(g_barm) - 1; k >= 0; k--) {   // ไม้ล่าที่เตรียมไว้: ถืออยู่ = อัปเดต SL / ได้โล่ = ยกเลิก | ปิดแล้ว: ชน SL = เปิดกล่อง
      ulong t = g_barm[k].tk;
      if(PositionSelectByTicket(t)) {
         if(PosShielded(t)) { PrintFormat("📦 ยกเลิกการเตรียมกล่องของไม้ #%I64u (ได้โล่ / ไล่จี้แล้ว → ปิดที่ SL ไม่ใช่ชน SL)", t); ArmRemove(g_barm, k); }
         else if(PositionGetDouble(POSITION_SL) > 0.0) g_barm[k].sl = PositionGetDouble(POSITION_SL);   // SL ล่าสุด = จุดอ้างอิงของกล่อง
         continue;
      }
      int r = PosCloseReason(t);
      if(r < 0) {   // ดีลปิดยังไม่มาในประวัติ → รอไม่เกิน 30 วิ แล้วถือว่าปิดแบบอื่น
         if(g_barm[k].wait == 0) g_barm[k].wait = now_msc;
         if(now_msc - g_barm[k].wait < 30000) continue;
         r = 0;
      }
      if(r == 1) BoxTrigLive(1, g_barm[k].tf, g_barm[k].sl, now, xp, StringFormat("ไม้ล่า #%I64u (%s) ถือข้ามแท่งแล้วชน SL %s", t, SideTxt(g_barm[k].side), DoubleToString(g_barm[k].sl, _Digits)));
      ArmRemove(g_barm, k);
   }
   for(int k = ArraySize(g_bgb) - 1; k >= 0; k--) {   // ไม้ที่ถูกตัดเสียกำไร (ทุกไม้) → เปิดกล่องที่ราคาตัด เมื่อไม้หายจากรายการ
      if(PositionSelectByTicket(g_bgb[k].tk)) { if(now_msc - g_bgb[k].msc < 30000) continue; }
      else BoxTrigLive(2, g_bgb[k].tf, g_bgb[k].mid, now, xp, StringFormat("ไม้ #%I64u ถูกตัดเสียกำไรที่ %s", g_bgb[k].tk, DoubleToString(g_bgb[k].mid, _Digits)));
      BgbRemove(k);
   }
   for(int k = ArraySize(g_bs1) - 1; k >= 0; k--) {   // v1.07 ไม้ที่ได้โล่ขั้นแรก: ถือ = อัปเดตราคาโล่ / SL ไม่ใช่โล่ขั้นแรกแล้ว = ยกเลิก | ปิดชน SL = เปิดกล่องที่ราคาโล่
      ulong t = g_bs1[k].tk;
      if(PositionSelectByTicket(t)) {
         if(!PosS1(t)) ArmRemove(g_bs1, k);
         else { double psl = PositionGetDouble(POSITION_SL); if(psl > 0.0) g_bs1[k].sl = psl; }
         continue;
      }
      int r = PosCloseReason(t);
      if(r < 0) {   // ดีลปิดยังไม่มาในประวัติ → รอไม่เกิน 30 วิ แล้วถือว่าปิดแบบอื่น
         if(g_bs1[k].wait == 0) g_bs1[k].wait = now_msc;
         if(now_msc - g_bs1[k].wait < 30000) continue;
         r = 0;
      }
      if(r == 1) BoxTrigLive(3, g_bs1[k].tf, g_bs1[k].sl, now, xp, StringFormat("ไม้ #%I64u (%s) ชนโล่ขั้นแรกที่ %s", t, SideTxt(g_bs1[k].side), DoubleToString(g_bs1[k].sl, _Digits)));
      ArmRemove(g_bs1, k);
   }
   if(g_box.active) BoxLiveStep(now, ts, now_msc, bid, ask, xp);
   for(int q = 0; q < 2; q++) if(g_box_new[q]) { g_box_new[q] = false; if(BoxOn()) BoxArmLive(q); }
}

void BoxLiveStep(datetime now, int ts, long now_msc, double bid, double ask, bool xp) {
   for(int s = 0; s < 2; s++) {   // ใบที่หาย (ถูกเกี่ยว?) → ไม้ที่ถือ: ได้โล่? / ปิดแล้ว: ชน SL (รอกลับฝั่ง) หรือแบบอื่น (จบ)
      ulong t = g_box.tk[s];
      if(g_box.st[s] == BOX_WAIT && t != 0 && !OrderSelect(t)) {
         if(StopWasFilled(t)) BoxFillLive(s, t, 0.0);
         else {   // ยังไม่เห็นโพซิชัน / ประวัติ → รอไม่เกิน 5 วิ แล้วถือว่าหายไปโดยไม่ถูกเกี่ยว
            if(g_box.wait[s] == 0) g_box.wait[s] = now_msc;
            if(now_msc - g_box.wait[s] < 5000) continue;
            BoxEndLive(g_box.nfill == 0 ? BXE_NOFILL : BXE_OTHER, StringFormat("%s #%I64u หายไปโดยไม่ถูกเกี่ยว", BoxTag(s), t));
            return;
         }
      }
      if(g_box.st[s] != BOX_OPEN) continue;
      if(PositionSelectByTicket(t)) { if(PosShielded(t)) g_box.sh[s] = true; continue; }
      int r = PosCloseReason(t);
      if(r < 0) {   // ดีลปิดยังไม่มาในประวัติ → รอไม่เกิน 30 วิ แล้วถือว่าปิดแบบอื่น
         if(g_box.wait[s] == 0) g_box.wait[s] = now_msc;
         if(now_msc - g_box.wait[s] < 30000) continue;
         r = 0;
      }
      g_box.wait[s] = 0;
      if(r != 1 || g_box.sh[s]) { BoxEndLive(BXE_OTHER, StringFormat("ไม้ #%I64u (%s) ปิดแบบไม่ชน SL", t, SideTxt(s))); return; }
      g_box.st[s] = BOX_SL;
      g_last_status = StringFormat("💰 ไม้ %s #%I64u ชน SL → กลับฝั่ง", BoxTag(s), t);
      Print(g_last_status);
   }
   for(int s = 0; s < 2; s++)   // v1.07 ไม้กล่องได้โล่ / ไล่จี้ / ถึงเป้า → ยกเลิกกล่อง (ไม้นั้นจัดการกำไรตามปกติ)
      if(g_box.st[s] == BOX_OPEN && g_box.sh[s]) { BoxEndLive(BXE_PROT, StringFormat("ไม้ #%I64u (%s) ได้โล่ / ไล่จี้ → ยกเลิกกล่อง", g_box.tk[s], SideTxt(s))); return; }
   for(int s = 0; s < 2; s++)   // v1.07 ฝั่งที่ชน SL → วาง Stop ฝั่งนี้ใหม่ที่จุดเดิมทันที (ไม่ต้องรออีกฝั่ง / ไม่มีกรอบ / ด่านเวลา)
      if(g_box.st[s] == BOX_SL) { g_box.st[s] = BOX_WAIT; g_box.tk[s] = 0; g_box.next_try = 0; }
   bool tok  = (ts == TS_OPEN) && !NearBreak(now);
   bool anyp = (g_box.tk[0] != 0 || g_box.tk[1] != 0);
   if(g_box.nfill == 0) {   // ยังไม่มีไม้แรก: ครบอายุ / มีไม้โล่ / เข้าช่วงห้ามเวลา → จบ | วาง Stop คู่แรก
      bool expd = (now >= BoxExpiry(g_box));
      if(expd || xp || (anyp && !tok)) { BoxEndLive(BXE_NOFILL, expd ? StringFormat("ไม่ถูกเกี่ยวภายใน %d นาที", InpBoxLife_Min) : xp ? "มีไม้โล่ถืออยู่" : "ช่วงห้ามเวลา"); return; }
   }
   if(!tok || !TradeAllowed() || now_msc < g_box.next_try || SpreadBlocked(g_spread_blk, bid, ask)) return;
   double stops = (double)SymbolInfoInteger(_Symbol, SYMBOL_TRADE_STOPS_LEVEL) * _Point;
   if(g_box.nfill == 0 && !anyp && BoxPassed(g_box, bid, ask)) { BoxMarketLive((ask >= g_box.bp) ? 1 : 0, now_msc, bid, ask, stops); return; }   // v1.07 ราคาเลยจุด Stop → เข้าตลาด
   for(int s = 1; s >= 0; s--)   // วาง Stop ที่ยังไม่ได้วาง (คู่แรก / ฝั่งที่เพิ่งชน SL = กลับฝั่ง) — วางไม่ได้ (ราคาเลย) = รอ, ไม้ที่ถือชน SL แล้วอีกฝั่งไม่มี → จบใน 30 วิ
      if(g_box.st[s] == BOX_WAIT && g_box.tk[s] == 0 && BoxValid(g_box, s, bid, ask, stops) && !BoxPlaceLive(s, now_msc)) break;
}

// เริ่ม EA ใหม่: ชุดล่าเริ่มใหม่ (ขั้น / ไม้เสีย = 0) — ไม้ที่ถือ ถือต่อด้วย SL เดิม + จัดการกำไร (ไม่สังกัดชุด)
void HuntRestore() {
   for(int h = 0; h < 4; h++) HuntClear(g_h[h]);
   BoxClear(g_box); g_box_seq = 0; g_box_new[0] = false; g_box_new[1] = false; ArrayResize(g_barm, 0); ArrayResize(g_bgb, 0); ArrayResize(g_bs1, 0);   // v1.03 สถานะกล่องไม่ได้เก็บ: Stop กล่องที่ค้างถูกลบในรอบซิงก์แรก (ไม้กล่องที่ถือ ถือต่อ)
   int np = 0, nb = 0;
   for(int i = OrdersTotal() - 1; i >= 0; i--) {
      ulong t = OrderGetTicket(i);
      int   s = -1;
      if(t == 0 || !IsOurOrder()) continue;
      if(OrderGetInteger(ORDER_MAGIC) == InpBoxMagic) nb++;
      else if(HuntOrderType(OrderGetInteger(ORDER_TYPE), s)) np++;
   }
   if(nb > 0) PrintFormat("♻️ เริ่มใหม่: สถานะกล่องไม่ได้เก็บไว้ → ลบ Stop ของกล่องที่ค้าง %d ใบ (ไม้กล่องที่ถือ ถือต่อด้วย SL / TP เดิม + จัดการกำไรตามปกติ)", nb);
   if(np > 0) PrintFormat("♻️ เริ่มใหม่: ยอด / ไม้เสียของชุดเดิมไม่ได้เก็บไว้ → Stop ที่ค้าง %d ใบ ถูกรับต่อเมื่อ Z_reg (TF ของชุด) ถึงเกณฑ์เริ่มล่า (เริ่มชุดใหม่) ไม่งั้นถูกลบ", np);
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
      trade.SetExpertMagicNumber((ulong)PositionGetInteger(POSITION_MAGIC));   // ดีลปิดใช้ Magic เดียวกับไม้
      if(trade.PositionClose(ticket)) PrintFormat("🛑 ปิดไม้ #%I64u ก่อนตลาดปิดสัปดาห์", ticket);
      else PrintFormat("❌ ปิดไม้ #%I64u ไม่สำเร็จ: %u %s (จะลองใหม่)", ticket, trade.ResultRetcode(), trade.ResultRetcodeDescription());
   }
}

// สถานะไม้ (สร้างเมื่อเห็นไม้ครั้งแรก) — v18.88 เส้น Z อยู่ฝั่งไหนดูจาก Z (TF ของไม้) ตอนนี้ (ไม้ใหม่ = ตอนเข้า) | รีสตาร์ท: SL อยู่ฝั่งกำไรแล้ว = มีโล่แล้ว (งดล่า)
//   ไม้ที่เปิดหลังชุดล่าของฝั่งเริ่ม = ไม้ของชุดนั้น (ไม้ที่ค้างจากก่อนรีสตาร์ท = ไม่สังกัดชุด)
int PosMonGet(ulong tk, long pid, long open_msc, long now_msc, double prof, int dir, double open_px, double sl) {
   for(int i = ArraySize(g_pm) - 1; i >= 0; i--) if(g_pm[i].tk == tk) return i;
   int n    = ArraySize(g_pm);
   int side = (dir == -1) ? 0 : 1;
   long mg   = PositionGetInteger(POSITION_MAGIC);
   bool bx   = (mg == InpBoxMagic);   // v1.03 ไม้กล่อง: TF จากคอมเมนต์ (TF ของไม้ต้นทาง) / ไม่สังกัดชุดล่า
   int  f    = PosTF(mg, PositionGetString(POSITION_COMMENT));   // v1.01 ระบบของไม้ (0 = H4 / 1 = H1)
   int  h    = f * 2 + side;
   bool own  = !bx && g_h[h].active && open_msc >= (long)g_h[h].start * 1000;   // ไม้ที่เปิดหลังชุดล่าของฝั่งเริ่ม = ไม้ของชุดนั้น
   ArrayResize(g_pm, n + 1);
   g_pm[n].tk       = tk;
   g_pm[n].open_msc = open_msc;
   g_pm[n].mfe      = MathMax(0.0, prof);
   g_pm[n].mfe_msc  = now_msc;
   g_pm[n].tf       = f;
   g_pm[n].sh       = (sl > 0.0 && dir * (sl - open_px) > _Point * 0.5);   // รีสตาร์ท: SL ฝั่งกำไร = มีโล่แล้ว (ไม่ประเมินตอนแท่งปิด)
   g_pm[n].sh_msc   = g_pm[n].sh ? now_msc : 0;
   g_pm[n].shn      = g_pm[n].sh ? (int)MathFloor(PriceToPts(dir * (sl - open_px)) / MathMax(InpShieldLock_Pts, 1.0) + 1e-9) : 0;   // ขั้นที่ SL เดิมดีกว่าแล้ว
   g_pm[n].pbt      = 0;
   g_pm[n].pev      = false;
   g_pm[n].gb       = false;
   g_pm[n].tp_try   = (bx || now_msc - open_msc > 5000) ? 0 : open_msc + 10000;   // ไม้ใหม่: TP ตั้งพร้อม SL ตาม Z → ตรวจซ้ำหลังเข้า 10 วิ | v1.03 ไม้กล่อง (SL จาก Stop) → ตั้ง TP ทันที
   g_pm[n].shield   = 0.0;
   g_pm[n].sl_try   = 0;
   g_pm[n].xr       = 0;
   g_pm[n].old      = (now_msc - open_msc > 5000);
   g_pm[n].zin_ok   = false;
   g_pm[n].zin      = 0.0;
   if(g_pm[n].old) { double zh = 0.0; if(ZRegHistAt(f, (datetime)(open_msc / 1000), open_px, zh)) { g_pm[n].zin = zh; g_pm[n].zin_ok = true; } }
   else if(g_zv[f].valid) { g_pm[n].zin = g_zv[f].z; g_pm[n].zin_ok = true; }
   g_pm[n].zset     = g_pm[n].zin_ok || g_zv[f].valid;
   g_pm[n].zon      = g_pm[n].zin_ok ? ZExitOn(dir, g_pm[n].zin) : (g_zv[f].valid && ZExitOn(dir, g_zv[f].z));
   g_pm[n].hf       = HalfMode() && g_pm[n].old && PositionGetDouble(POSITION_VOLUME) < TradeLot() - 1e-9;   // v18.91 เฉพาะโหมดปิดครึ่ง
   if(g_pm[n].old)
      PrintFormat("♻️ ไม้ #%I64u: Z ตอนเข้า %s | %s%s", tk, (g_pm[n].zin_ok ? StringFormat("%+.2f", g_pm[n].zin) : "คิดไม่ได้ (ไม่มี TP2)"),
                  (g_pm[n].zon ? "เส้น Z อยู่ฝั่งกำไร" : "ไม่ใช้กฎเส้น Z"), (g_pm[n].hf ? " | Volume < Lot = ปิดครึ่งแล้ว" : ""));
   g_pm[n].fin      = false;
   g_pm[n].td = 0.0; g_pm[n].ti = 0; g_pm[n].tnext = 0; g_pm[n].tsrc = 0; g_pm[n].tfail = 0;   // v18.94
   g_pm[n].tg = false; g_pm[n].tgp = 0.0;   // v1.06
   if(g_pm[n].sh) PrintFormat("♻️ ไม้ #%I64u SL อยู่ฝั่งกำไร %+.0f จุด → ถือว่ามีโล่แล้ว (ขั้น %d) → งดล่าจนไม้ปิด", tk, PriceToPts(dir * (sl - open_px)), g_pm[n].shn);
   g_pm[n].fails    = 0;
   g_pm[n].next_try = 0;
   g_pm[n].pid      = pid;
   g_pm[n].side     = side;
   g_pm[n].hunt     = own ? g_h[h].id : 0;
   g_pm[n].open     = open_px;
   g_pm[n].gone_msc = 0;
   return n;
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

// ลบสถานะของไม้ที่ปิดแล้ว — ไม้ของชุดล่าที่ยังล่าอยู่: นำกำไร / ขาดทุนเข้าสุทธิของชุด + นับไม้เสีย (ขาดทุน = เสีย ทั้ง SL และตัดจบ) ก่อนลบ
void PosMonPrune(long now_msc) {
   int n = ArraySize(g_pm), w = 0;
   for(int i = 0; i < n; i++) {
      if(PositionSelectByTicket(g_pm[i].tk)) { g_pm[w++] = g_pm[i]; continue; }
      if(g_pm[i].hunt > 0) {
         int s = g_pm[i].side, h = g_pm[i].tf * 2 + s;
         if(g_pm[i].gone_msc == 0) g_pm[i].gone_msc = now_msc;
         double px;
         if(PosClosePrice(g_pm[i].pid, px)) {
            if(g_h[h].active && g_h[h].id == g_pm[i].hunt) {
               double diff = SideDir(s) * (px - g_pm[i].open);
               bool   was  = g_h[h].halt;
               HuntAddPnl(g_h[h], diff);
               g_last_status = StringFormat("💰 ไม้ #%I64u ชุด %s %d ปิด %+.0f จุด → สุทธิชุด %+.0f | เสียแล้ว %d ไม้%s", g_pm[i].tk, HName(h), g_pm[i].hunt,
                                            PriceToPts(diff), PriceToPts(g_h[h].net), g_h[h].losses,
                                            (!was && g_h[h].halt ? StringFormat(" | ⛔ ถึงเกณฑ์หยุดชุด (เสีย %d ไม้ / ขาดทุนสะสม %.0f จุด) → หยุดชุดนี้", g_h[h].losses, PriceToPts(MathMax(0.0, -g_h[h].net))) : ""));
               Print(g_last_status);
            }
         } else if(now_msc - g_pm[i].gone_msc < 30000) { g_pm[w++] = g_pm[i]; continue; }   // ประวัติยังไม่มา → รอ (ไม่เกิน 30 วิ)
         else PrintFormat("⚠️ ไม่พบดีลปิดของไม้ #%I64u ในประวัติ → ไม่นับเข้าสุทธิ / ไม้เสียของชุด", g_pm[i].tk);
      }
   }
   if(w != n) ArrayResize(g_pm, w);
}

long NowMsc() {
   long srv = (long)ServerNow() * 1000;
   if(g_last_tick_msc <= 0) return srv;
   return MathMax(g_last_tick_msc + (long)(GetTickCount() - g_tick_local), srv);
}


// โล่ (v1.02 ขั้นบันได / v18.90 หลังปิดครึ่ง): SL ยังไม่ถึงโล่ → ย้าย (ไม่สำเร็จ ลองใหม่ทุก 1 วิ) | ราคาย้อนถึงโล่ / ชิดเกินจะวาง SL → ปิดไม้ทันที
//   ต้องเลือกโพซิชัน (PositionSelectByTicket) ก่อนเรียก
void SLSync(int k, ulong ticket, int dir, double bid, double ask, long now_msc) {
   double want = g_pm[k].shield;
   if(want <= 0.0) return;
   double cur = PositionGetDouble(POSITION_SL);
   if(cur > 0.0 && dir * (cur - want) >= -_Point * 0.5) { g_pm[k].shield = 0.0; return; }   // SL อยู่ที่นั่นแล้ว (หรือดีกว่า)
   double stops  = (double)SymbolInfoInteger(_Symbol, SYMBOL_TRADE_STOPS_LEVEL)  * _Point;
   double freeze = (double)SymbolInfoInteger(_Symbol, SYMBOL_TRADE_FREEZE_LEVEL) * _Point;
   double px     = (dir == 1) ? bid : ask;   // ราคาปิดจริง
   string tag    = "โล่";
   g_pm[k].sl_try = now_msc + 1000;
   trade.SetExpertMagicNumber((ulong)PositionGetInteger(POSITION_MAGIC));
   if(dir * (px - want) <= MathMax(stops, freeze) + _Point) {   // ราคาเลยจุดนั้นแล้ว / ชิดเกินจะวาง SL → ปิดไม้ทันที
      if(trade.PositionClose(ticket)) {
         g_pm[k].fin   = true;
         g_last_status = StringFormat("🛡️ ราคาเลย%s %s ก่อนย้าย SL สำเร็จ → ปิดไม้ #%I64u ที่ %s", tag, DoubleToString(want, _Digits), ticket, DoubleToString(px, _Digits));
         Print(g_last_status);
      }
      else PrintFormat("⚠️ ปิดไม้ #%I64u (ถึง%s) ไม่สำเร็จ: %u %s (ลองใหม่ทุก 1 วิ)", ticket, tag, trade.ResultRetcode(), trade.ResultRetcodeDescription());
      return;
   }
   if(trade.PositionModify(ticket, want, PositionGetDouble(POSITION_TP))) {
      g_pm[k].shield = 0.0;
      PrintFormat("🛡️ ย้าย SL #%I64u → %s %s (%+.0f จุดจากราคาเข้า)", ticket, tag, DoubleToString(want, _Digits), PriceToPts(dir * (want - g_pm[k].open)));
   }
   else
      PrintFormat("⚠️ ย้าย SL (%s) #%I64u ไม่สำเร็จ: %u %s (ลองใหม่ทุก 1 วิ)", tag, ticket, trade.ResultRetcode(), trade.ResultRetcodeDescription());
}


// v18.94 เริ่มไล่จี้ SL (แตะเส้น Z) → true = เริ่ม / เปลี่ยนระยะ (มีอยู่แล้วใช้ระยะที่แคบกว่า)
bool SDTrailStart(int k, int f, int src) {   // v1.06 เริ่มไล่จี้ห่างราคาดีที่สุด 1 SD (TF ของไม้) — เริ่มแล้ว = false
   if(g_pm[k].td > 0.0) return false;
   double sd;
   if(!BarSD(g_zv[f].zc, sd)) return false;
   g_pm[k].td = PriceToPts(sd); g_pm[k].ti = MathMax(1, InpTrail_Sec); g_pm[k].tnext = 0; g_pm[k].tsrc = src; g_pm[k].tfail = 0;
   return true;
}

// v18.94 / v1.06 ดึง SL ไล่จี้ (ห่างราคาดีที่สุด 1 SD) ทุก ti วินาที (ขยับเฉพาะเมื่อดีกว่า SL เดิม | ชิดเกินระยะขั้นต่ำของโบรก → รอรอบถัดไป)
void TrailLive(int k, ulong ticket, int dir, double bid, double ask, long now_msc) {
   if(g_pm[k].td <= 0.0 || now_msc < g_pm[k].tnext || !PositionSelectByTicket(ticket)) return;
   g_pm[k].tnext = now_msc + (long)g_pm[k].ti * 1000;
   double want = TrailBestPx(dir, g_pm[k].open, g_pm[k].mfe, g_pm[k].td), cur = PositionGetDouble(POSITION_SL);   // v1.06 ห่างราคาดีที่สุด 1 SD
   if(cur > 0.0 && dir * (want - cur) <= _Point * 0.5) return;
   double stops  = (double)SymbolInfoInteger(_Symbol, SYMBOL_TRADE_STOPS_LEVEL)  * _Point;
   double freeze = (double)SymbolInfoInteger(_Symbol, SYMBOL_TRADE_FREEZE_LEVEL) * _Point;
   double px     = (dir == 1) ? bid : ask;
   if(dir * (px - want) <= 0.0) { g_pm[k].xr = XR_SDX; g_pm[k].next_try = 0; return; }   // v1.06 ราคาเลย SL ที่ควรเป็นแล้ว (SD แคบลงตอนแท่งปิด / เริ่มไล่หลังราคาถอยเกิน 1 SD) → ปิดไม้
   if(dir * (px - want) <= MathMax(stops, freeze) + _Point) return;
   trade.SetExpertMagicNumber((ulong)PositionGetInteger(POSITION_MAGIC));
   if(trade.PositionModify(ticket, want, PositionGetDouble(POSITION_TP))) g_pm[k].tfail = 0;
   else if(++g_pm[k].tfail % 30 == 1)
      PrintFormat("⚠️ ไล่จี้ SL #%I64u → %s ไม่สำเร็จ: %u %s (ลองใหม่ทุก %d วิ)", ticket, DoubleToString(want, _Digits), trade.ResultRetcode(), trade.ResultRetcodeDescription(), g_pm[k].ti);
}

// v1.02 ไม้ที่ยังไม่มี TP (รีสตาร์ท / ตั้ง SL ตาม Z ไม่สำเร็จ) → ตั้ง TP = max(InpTPMin_Pts, ขาดทุนสุทธิของวัน) | ราคาเลย TP แล้ว → ปิดไม้
//   ไม้ใหม่ตั้ง TP พร้อม SL ตาม Z (ZslLive) → ที่นี่รอคิวนั้นเสร็จก่อน | true = แก้ไม้สำเร็จ (ข้ามงานอื่นของไม้นี้รอบนี้ เพราะข้อมูลโพซิชันยังไม่อัปเดต)
bool TPSync(int k, ulong ticket, int dir, double open, double bid, double ask, long now_msc) {
   if(now_msc < g_pm[k].tp_try || g_pm[k].xr != 0 || g_pm[k].fin || !PositionSelectByTicket(ticket)) return false;
   if(!HalfMode()) {   // v1.06 โหมดหลักไม่ใช้ TP บนโบรก (เป้า → ล็อก + ไล่จี้ 1 SD) → TP ที่ค้างจากเวอร์ชันก่อน = ลบ
      if(PositionGetDouble(POSITION_TP) <= 0.0) return false;
      g_pm[k].tp_try = now_msc + 1000;
      trade.SetExpertMagicNumber((ulong)PositionGetInteger(POSITION_MAGIC));
      if(trade.PositionModify(ticket, PositionGetDouble(POSITION_SL), 0.0)) {
         PrintFormat("🎯 ลบ TP ไม้ #%I64u → ใช้เป้า %.0f จุด (ถึงแล้วล็อก + ไล่จี้ 1 SD)", ticket, TPDistPts());
         return true;
      }
      if(++g_pm[k].fails % 30 == 1)
         PrintFormat("⚠️ ลบ TP ไม้ #%I64u ไม่สำเร็จ: %u %s (ลองใหม่ทุก 1 วิ)", ticket, trade.ResultRetcode(), trade.ResultRetcodeDescription());
      return false;
   }
   if(PositionGetDouble(POSITION_TP) > 0.0) return false;
   if(ZslHas(ticket)) { g_pm[k].tp_try = now_msc + 3000; return false; }
   g_pm[k].tp_try = now_msc + 1000;
   double tpd    = TPDistPts(), want = ND(open + dir * PtsToPrice(tpd));
   double stops  = (double)SymbolInfoInteger(_Symbol, SYMBOL_TRADE_STOPS_LEVEL)  * _Point;
   double freeze = (double)SymbolInfoInteger(_Symbol, SYMBOL_TRADE_FREEZE_LEVEL) * _Point;
   double px     = (dir == 1) ? bid : ask;
   if(dir * (want - px) <= MathMax(stops, freeze) + _Point) { g_pm[k].xr = XR_TP; g_pm[k].next_try = 0; return false; }   // ราคาเลย TP แล้ว → ปิดไม้
   trade.SetExpertMagicNumber((ulong)PositionGetInteger(POSITION_MAGIC));
   if(trade.PositionModify(ticket, PositionGetDouble(POSITION_SL), want)) {
      PrintFormat("🎯 ตั้ง TP ไม้ #%I64u = %s (%.0f จุด = max(%.0f, ขาดทุนสุทธิวันนี้ %.0f))", ticket, DoubleToString(want, _Digits), tpd, InpTPMin_Pts, DayLossPts());
      return true;
   }
   if(++g_pm[k].fails % 30 == 1)
      PrintFormat("⚠️ ตั้ง TP ไม้ #%I64u ไม่สำเร็จ: %u %s (ลองใหม่ทุก 1 วิ)", ticket, trade.ResultRetcode(), trade.ResultRetcodeDescription());
   return false;
}

// ทุกไม้ (ทุก tick + 200 ms): จดกำไรสูงสุด → v1.02 ตั้ง TP (ไม้ที่ยังไม่มี) → โล่ขั้นบันได (กำไรสูงสุดถึง InpShieldTrig_Pts × n → SL ราคาเข้า + n × InpShieldLock_Pts)
//   → v1.09 ทุกครั้งที่แท่ง (TF ของไม้) ปิด: กำไร ≥ InpShieldTrig_Pts = ส่งต่อโล่ / ≥ InpShieldLock_Pts = เปิดตัดจบเมื่อเสียกำไร > InpGiveback_Pct (ระหว่างแท่งกำไรถึง InpShieldTrig_Pts = ปิดระบบนี้)
//   → แตะเส้น Z (Z_reg TF ของไม้: SELL ≤ InpExitZ / BUY ≥ −InpExitZ, เฉพาะไม้ที่เส้นอยู่ฝั่งกำไรตอนเข้า): โหมดหลัก = ไล่จี้ / โหมดปิดครึ่ง = ปิดครึ่ง + โล่ + TP2 → บังคับปิดก่อนตลาดพักรายวัน (ถ้าตั้งไว้)
//   (ปิดก่อนตลาดปิดสัปดาห์ = CloseAllPositions)
void ManagePositions(long now_msc) {
   double bid = SymbolInfoDouble(_Symbol, SYMBOL_BID), ask = SymbolInfoDouble(_Symbol, SYMBOL_ASK);
   if(bid <= 0.0 || ask <= 0.0) return;
   PosMonPrune(now_msc);
   datetime now = (datetime)(now_msc / 1000);
   datetime bf  = BreakForceAt(now);
   for(int i = PositionsTotal() - 1; i >= 0; i--) {
      ulong ticket = PositionGetTicket(i);
      if(ticket == 0 || !IsOurPosition()) continue;
      int    dir  = (PositionGetInteger(POSITION_TYPE) == POSITION_TYPE_BUY) ? 1 : -1;
      double open = PositionGetDouble(POSITION_PRICE_OPEN);
      double prof = (dir == 1) ? (bid - open) : (open - ask);   // ราคาปิดจริง
      int    k    = PosMonGet(ticket, PositionGetInteger(POSITION_IDENTIFIER), PositionGetInteger(POSITION_TIME_MSC), now_msc, prof, dir, open,
                             PositionGetDouble(POSITION_SL));
      int    f    = g_pm[k].tf;            // v1.01 ระบบของไม้ (0 = H4 / 1 = H1) → Z / แท่งของ TF นั้น
      bool   zv   = g_zv[f].valid;
      double zz   = g_zv[f].z;
      if(prof > g_pm[k].mfe) { g_pm[k].mfe = prof; g_pm[k].mfe_msc = now_msc; }
      if(TPSync(k, ticket, dir, open, bid, ask, now_msc)) continue;   // v1.02 เพิ่งตั้ง TP → งานอื่นรอบถัดไป
      int sn = ShieldStep(g_pm[k].mfe);
      if(sn > g_pm[k].shn && PositionSelectByTicket(ticket)) {   // v1.02 โล่ขั้นบันได: กำไรสูงสุดถึงขั้นใหม่ → SL = ราคาเข้า + sn × InpShieldLock_Pts (ย้ายเฉพาะเมื่อดีกว่า)
         double want  = ShieldPx(open, dir, sn), cur = PositionGetDouble(POSITION_SL);
         bool   bet   = (cur > 0.0 && dir * (cur - want) >= -_Point * 0.5);
         bool   first = !g_pm[k].sh;
         g_pm[k].shn = sn;
         if(first) { g_pm[k].sh = true; g_pm[k].sh_msc = now_msc; }   // โล่ครั้งแรก → งดล่า
         if(first && sn == 1 && !bet) BoxS1Add(ticket, f, want, dir);   // v1.07 โล่ขั้นแรก → ชนโล่ = เปิดกล่อง
         if(!bet && (g_pm[k].shield <= 0.0 || dir * (want - g_pm[k].shield) > _Point * 0.5)) { g_pm[k].shield = want; g_pm[k].sl_try = 0; }
         g_last_status = StringFormat("🛡️ โล่ขั้น %d #%I64u (%s) กำไรสูงสุด %+.0f จุด → %s%s", sn, ticket, PositionGetString(POSITION_COMMENT), PriceToPts(g_pm[k].mfe),
                                      (bet ? StringFormat("SL เดิม %s ดีกว่าแล้ว (ไม่ย้าย)", DoubleToString(cur, _Digits))
                                           : StringFormat("ย้าย SL ไป %s (ราคาเข้า %+.0f)", DoubleToString(want, _Digits), sn * InpShieldLock_Pts)),
                                      (first ? " + งดล่า" : ""));
         Print(g_last_status);
      }
      if(g_pm[k].xr == 0) {   // v1.09 ทุกครั้งที่แท่ง (TF ของไม้) ปิด: กำไร ≥ InpShieldTrig_Pts = ส่งต่อโล่ขั้นบันได / ≥ InpShieldLock_Pts = เปิดตัดเมื่อเสียกำไร / น้อยกว่า = คงเดิม
         datetime cb = CurrentZBarTime(f);
         if(g_pm[k].pbt <= 0) g_pm[k].pbt = cb;
         else if(cb > g_pm[k].pbt) {
            g_pm[k].pbt = cb; g_pm[k].pev = true;
            if(AboveTrig(prof)) {
               if(g_pm[k].gb) { g_pm[k].gb = false; PrintFormat("🛡️ แท่ง %s ปิด: ไม้ #%I64u กำไร %+.0f จุด (≥ %.0f) → ส่งต่อโล่ขั้นบันได ปิดระบบตัดเมื่อเสียกำไร", TFName(ZTF(f)), ticket, PriceToPts(prof), InpShieldTrig_Pts); }
            }
            else if(PriceToPts(prof) >= InpShieldLock_Pts - 1e-6 && !g_pm[k].gb) {
               g_pm[k].gb = true;
               PrintFormat("📉 แท่ง %s ปิด: ไม้ #%I64u กำไร %+.0f จุด (%.0f – %.0f) → ตัดจบเมื่อเสียกำไร > %.0f%% ของกำไรสูงสุด (ตอนนี้ %+.0f → ตัดที่กำไร < %+.0f)", TFName(ZTF(f)), ticket,
                           PriceToPts(prof), InpShieldLock_Pts, InpShieldTrig_Pts, InpGiveback_Pct, PriceToPts(g_pm[k].mfe), PriceToPts(g_pm[k].mfe) * (1.0 - InpGiveback_Pct / 100.0));
            }
         }
      }
      if(g_pm[k].gb) {   // ตัดเมื่อเสียกำไร | ระหว่างแท่งกำไรถึง InpShieldTrig_Pts → ปิดระบบนี้ ส่งต่อโล่ขั้นบันได (v1.09 แท่งปิดถัดไปประเมินใหม่)
         if(AboveTrig(prof)) { g_pm[k].gb = false; PrintFormat("✅ ไม้ #%I64u กำไรกลับมา %+.0f จุด (≥ %.0f) → ปิดระบบตัดเมื่อเสียกำไร ใช้โล่ขั้นบันได", ticket, PriceToPts(prof), InpShieldTrig_Pts); }
         else if(g_pm[k].xr == 0 && GivebackHit(prof, g_pm[k].mfe)) { g_pm[k].xr = XR_GIVEBACK; g_pm[k].next_try = 0; }
      }
      if(!HalfMode() && !g_pm[k].tg && g_pm[k].xr == 0 && !g_pm[k].fin) {   // v1.06 กำไรถึงเป้า (คิดสด) → ล็อก SL ที่ เป้า − InpTrail_Pts + ไล่จี้ 1 SD + งดล่า
         double tgp = TPDistPts();
         if(PriceToPts(prof) >= tgp - 1e-6 && PositionSelectByTicket(ticket)) {
            double lk  = ND(open + dir * PtsToPrice(tgp - InpTrail_Pts)), cur = PositionGetDouble(POSITION_SL);
            bool   bet = (cur > 0.0 && dir * (cur - lk) >= -_Point * 0.5);
            g_pm[k].tg = true; g_pm[k].tgp = tgp;
            if(!bet && (g_pm[k].shield <= 0.0 || dir * (lk - g_pm[k].shield) > _Point * 0.5)) { g_pm[k].shield = lk; g_pm[k].sl_try = 0; }
            bool st = SDTrailStart(k, f, 1);
            g_last_status = StringFormat("🎯 ถึงเป้า #%I64u (%s) กำไร %+.0f จุด (เป้า %.0f = max(%.0f, ขาดทุนสุทธิวันนี้ %.0f)) → ล็อก SL %s (%+.0f จุด)%s + งดล่า", ticket,
                                         PositionGetString(POSITION_COMMENT), PriceToPts(prof), tgp, InpTPMin_Pts, DayLossPts(), DoubleToString(bet ? cur : lk, _Digits), tgp - InpTrail_Pts,
                                         (st ? StringFormat(" + ไล่จี้ห่างราคาดีที่สุด 1 SD (%.0f จุด)", g_pm[k].td) : ""));
            Print(g_last_status);
         }
      }
      if(g_pm[k].fin) continue;   // ราคาเลยโล่ → ส่งปิดแล้ว (รอไม้หาย)
      if(g_pm[k].shield > 0.0 && now_msc >= g_pm[k].sl_try && PositionSelectByTicket(ticket)) {
         SLSync(k, ticket, dir, bid, ask, now_msc);
         if(g_pm[k].fin) continue;
      }
      if(g_pm[k].xr == 0) {
         if(bf > 0 && now >= bf) g_pm[k].xr = XR_BREAK;
         else if(zv) {
            if(!g_pm[k].zset) {
               g_pm[k].zset = true; g_pm[k].zon = ZExitOn(dir, zz);
               if(!g_pm[k].zin_ok && !g_pm[k].old) { g_pm[k].zin = zz; g_pm[k].zin_ok = true; }
            }
            else if(g_pm[k].hf) { if(g_pm[k].zin_ok && TP2Hit(dir, g_pm[k].zin, zz)) g_pm[k].xr = XR_TP2; }   // v18.90 ครึ่งหลัง → TP2
            else if(g_pm[k].zon && ZExitHit(dir, zz)) {   // แตะเส้น Z
               if(!HalfMode()) {   // v18.94 โหมดหลัก = ไล่จี้ SL
                  if(SDTrailStart(k, f, 2)) {   // v1.06 ไล่จี้ 1 SD
                     g_last_status = StringFormat("🎯 ไม้ #%I64u แตะเส้น Z %s (Z %+.2f) กำไร %+.0f จุด → ไล่จี้ห่างราคาดีที่สุด 1 SD (%.0f จุด) ทุก %d วิ + งดล่า", ticket, TFName(ZTF(f)), zz, PriceToPts(prof), g_pm[k].td, InpTrail_Sec);
                     Print(g_last_status);
                  }
               }
               else g_pm[k].xr = (HalfProfOK(prof) && HalfLot(PositionGetDouble(POSITION_VOLUME)) > 0.0) ? XR_HALF : XR_ZEXIT;   // v18.90 โหมดปิดครึ่ง: กำไร > InpHalfMinProfit_Pts = ปิดครึ่ง ไม่งั้นปิดทั้งไม้
            }
         }
         if(g_pm[k].xr != 0) g_pm[k].next_try = 0;
      }
      if(!HalfMode() && g_pm[k].xr == 0) {   // v1.06 ระยะไล่จี้ = 1 SD ของแท่งปัจจุบัน (เปลี่ยนเมื่อแท่งปิด) | ถึงเป้าแล้วแต่ยังเริ่มไล่ไม่ได้ (ไม่มี Z) → ลองใหม่
         double sd;
         if(g_pm[k].td > 0.0) { if(BarSD(g_zv[f].zc, sd)) g_pm[k].td = PriceToPts(sd); }
         else if(g_pm[k].tg) SDTrailStart(k, f, 1);
      }
      if(g_pm[k].xr == 0) TrailLive(k, ticket, dir, bid, ask, now_msc);   // v18.94 ไล่จี้ SL
      if(g_pm[k].xr == 0 || now_msc < g_pm[k].next_try || !PositionSelectByTicket(ticket)) continue;
      string cm  = PositionGetString(POSITION_COMMENT);
      trade.SetExpertMagicNumber((ulong)PositionGetInteger(POSITION_MAGIC));   // ดีลปิดใช้ Magic เดียวกับไม้
      g_pm[k].next_try = now_msc + 1000;
      if(g_pm[k].xr == XR_HALF) {   // v18.90 ปิดครึ่งแรก → โล่ +InpHalfLock_Pts + TP2
         double vol = PositionGetDouble(POSITION_VOLUME), hv = HalfLot(vol);
         if(hv <= 0.0) g_pm[k].xr = XR_ZEXIT;   // แบ่งไม่ได้แล้ว → ปิดทั้งไม้
         else {
            double want = ND(open + dir * PtsToPrice(InpHalfLock_Pts)), cur = PositionGetDouble(POSITION_SL);
            if(trade.PositionClosePartial(ticket, hv)) {
               g_pm[k].hf = true; g_pm[k].xr = 0; g_pm[k].fails = 0;
               bool bet = (cur > 0.0 && dir * (cur - want) >= -_Point * 0.5);
               if(!bet && (g_pm[k].shield <= 0.0 || dir * (want - g_pm[k].shield) > _Point * 0.5)) { g_pm[k].shield = want; g_pm[k].sl_try = 0; }
               g_last_status = StringFormat("✂️ ปิดครึ่งแรก %.2f lot #%I64u (%s) ที่เส้น Z (Z %+.2f) กำไร %+.0f จุด → โล่ %s (ราคาเข้า %+.0f) | TP2 %s",
                                            hv, ticket, cm, zz, PriceToPts(prof), DoubleToString(bet ? cur : want, _Digits), InpHalfLock_Pts,
                                            (g_pm[k].zin_ok ? TP2Txt(dir, g_pm[k].zin) + StringFormat(" (Z ตอนเข้า %+.2f)", g_pm[k].zin) : "ไม่มี (ไม่รู้ Z ตอนเข้า)"));
               Print(g_last_status);
            } else {
               g_pm[k].fails++;
               if(g_pm[k].fails % 30 == 1)
                  PrintFormat("⚠️ ปิดครึ่งแรก #%I64u ไม่สำเร็จ: %u %s (ลองใหม่ทุก 1 วิ, ครั้งที่ %d)", ticket, trade.ResultRetcode(), trade.ResultRetcodeDescription(), g_pm[k].fails);
            }
            continue;
         }
      }
      string why = (g_pm[k].xr == XR_BREAK) ? StringFormat("ก่อนตลาดพัก %d วิ", InpCloseBeforeBreak_Sec)
                 : (g_pm[k].xr == XR_GIVEBACK) ? StringFormat("เสียกำไร > %.0f%% ของกำไรสูงสุด %+.0f", InpGiveback_Pct, PriceToPts(g_pm[k].mfe))
                 : (g_pm[k].xr == XR_TP)    ? StringFormat("ราคาเลย TP %.0f จุดก่อนตั้ง TP", TPDistPts())
                 : (g_pm[k].xr == XR_SDX)   ? StringFormat("ไล่จี้ 1 SD: ราคาถอยจากราคาดีที่สุดเกิน %.0f จุด", g_pm[k].td)
                 : (g_pm[k].xr == XR_TP2)   ? StringFormat("TP2 %s, Z ตอนนี้ %+.2f", TP2Txt(dir, g_pm[k].zin), zz)
                                            : StringFormat("แตะเส้น Z: %s, Z ตอนนี้ %+.2f, กำไรไม่เกิน %.0f", ZExitTxt(dir), zz, InpHalfMinProfit_Pts);
      if(trade.PositionClose(ticket)) {
         if(g_pm[k].xr == XR_GIVEBACK) BoxGbAdd(ticket, f, (trade.ResultPrice() > 0.0 ? trade.ResultPrice() : ((dir == 1) ? bid : ask)), now_msc);   // v1.03 → กล่องที่ราคาตัด
         g_last_status = StringFormat("%s ตัดจบ (%s) #%I64u (%s) เข้า %s | กำไร %+.0f จุด (สูงสุด %+.0f)%s", (g_pm[k].xr == XR_BREAK ? "⏱️" : g_pm[k].xr == XR_GIVEBACK ? "📉" : "🎯"), why, ticket, cm,
                                      TimeToString((datetime)(g_pm[k].open_msc / 1000), TIME_MINUTES|TIME_SECONDS), PriceToPts(prof), PriceToPts(g_pm[k].mfe),
                                      (g_pm[k].hf ? " | ครึ่งหลัง" : g_pm[k].sh ? StringFormat(" | โล่ขั้น %d", g_pm[k].shn) : ""));
         Print(g_last_status);
      } else {
         g_pm[k].fails++;
         if(g_pm[k].fails % 30 == 1)
            PrintFormat("⚠️ ตัดจบ (%s) #%I64u ไม่สำเร็จ: %u %s (ลองใหม่ทุก 1 วิ, ครั้งที่ %d)", why, ticket, trade.ResultRetcode(), trade.ResultRetcodeDescription(), g_pm[k].fails);
      }
   }
}

//====================================================================
// 🏷️ ป้าย Z บนแท่ง (R / FR)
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
      double ar = g * v.zr[side], fr = g * v.fr;
      bool   show = v.ok[side] && ar >= InpHuntStartZ;
      if(!show) { DeleteLabel(name); continue; }
      double price = (side == 0) ? (v.hi + off) : (v.lo - off);
      EnsureBarText(name, v.t, price, side == 0, (side == 0 ? InpClrBarZSell : InpClrBarZBuy), true);
      SetLabelText(name, StringFormat("R%+.2f  FR%+.1f", v.zr[side], fr));
      ObjectSetString(0, name, OBJPROP_TOOLTIP,
                      StringFormat("%s | ที่ %s: Z_reg %+.2f (เกณฑ์เริ่มล่า %.1f) | FR %+.2f",
                                   TimeToString(v.t, TIME_DATE|TIME_MINUTES), (side == 0 ? "High" : "Low"), v.zr[side], InpHuntStartZ, fr));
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
      double  zh = 0.0, zl = 0.0, fzr = 0.0, sl = 0.0;
      v.t = r[j].time; v.hi = r[j].high; v.lo = r[j].low; v.open = r[j].open;
      v.ok[0] = ZForBarPrice(c, j, r[j].high, zh, sl); v.zr[0] = zh;
      v.ok[1] = ZForBarPrice(c, j, r[j].low,  zl, sl); v.zr[1] = zl;
      v.fr = ZForBarPrice(c, j, r[j].open, fzr, sl) ? fzr : 0.0;   // FR = Z_reg ณ ราคาเปิด
      SetBarZLabels(v);
   }
}

void UpdateBarZLabels() {
   if(!g_draw || !InpShowBarZ || !g_zv[0].ready) return;
   datetime t0 = CurrentZBarTime();
   if(t0 == 0) return;
   if(g_barz_bar == 0) { EvaluateClosedBars(1, InpBarZBars); g_barz_bar = t0; }
   else if(t0 != g_barz_bar) { EvaluateClosedBars(1, 1); PruneBarZLabels(); g_barz_bar = t0; }
   BarView v;
   v.t = t0; v.hi = g_zv[0].hi; v.lo = g_zv[0].lo; v.open = g_zv[0].open; v.fr = g_zv[0].fr;
   double px[2];
   px[0] = g_zv[0].hi; px[1] = g_zv[0].lo;
   for(int s = 0; s < 2; s++) {
      double z = 0.0, fit, sig, sl;
      bool   fl;
      v.ok[s] = (px[s] > 0.0) && ZAtPrice(g_zv[0].zc, px[s], z, fit, sig, fl, sl);
      v.zr[s] = v.ok[s] ? z : 0.0;
   }
   SetBarZLabels(v);
}

//====================================================================
// 📈 เส้น REG (v18.68, แสดงผลอย่างเดียว): ค่าเส้นถดถอย 20 แท่งที่ใช้คิด Z_reg ของแต่ละแท่ง (v18.71 เอาเส้น SMA20 ออก)
//====================================================================
datetime g_ml_bar = 0;                     // แท่ง (TF ของ Z) ที่วาดอดีตล่าสุด (0 = ยังไม่วาด)
datetime g_ml_t   = 0;                     // เวลาแท่งปิดล่าสุดที่วาด (จุดเริ่มของเส้นปัจจุบัน)
double   g_ml_r   = 0.0;                   // REG ของแท่งปิดล่าสุด

// ค่าเส้นถดถอยที่แท่ง j (ราคาปิด c[j - n + 1 .. j], c เรียงเก่า → ใหม่)
bool RegAt(const double &c[], int j, double &reg) {
   int n = InpZ_Period;
   if(j < n - 1) return false;
   double ref = c[j], sy = 0.0, sxy = 0.0;
   for(int k = 0; k < n; k++) { double y = c[j - n + 1 + k] - ref; sy += y; sxy += k * y; }
   double N  = (double)n;
   double sx = N * (N - 1.0) / 2.0, sxx = (N - 1.0) * N * (2.0 * N - 1.0) / 6.0;
   double b  = (N * sxy - sx * sy) / (N * sxx - sx * sx);
   double a  = (sy - b * sx) / N;
   reg = ref + a + b * (N - 1.0);
   return true;
}

// v1.08 เทรนด์ H4 จากจุด REG 3 จุด A → B → C: ลงทุกขั้น ≥ InpTrendMin_Pts = ขาลง / ขึ้นทุกขั้น = ขาขึ้น / อื่นๆ = Sideway
int TrendOf(double ra, double rb, double rc) {
   double m = PtsToPrice(InpTrendMin_Pts), d1 = rb - ra, d2 = rc - rb;
   if(d1 < 0.0 && d2 < 0.0 && -d1 >= m && -d2 >= m) return TR_DN;
   if(d1 > 0.0 && d2 > 0.0 &&  d1 >= m &&  d2 >= m) return TR_UP;
   return TR_SW;
}
// แท่งปิด rr[last − 2] = A / rr[last − 1] = B / rr[last] = C (rr เรียงเก่า → ใหม่) — ค่าเดียวกับเส้น REG บนกราฟ
int TrendFromRates(const MqlRates &rr[], int last, double &ra, double &rb, double &rc) {
   int n = InpZ_Period;
   ra = 0.0; rb = 0.0; rc = 0.0;
   if(last < n + 1 || last >= ArraySize(rr)) return TR_NA;
   double c[];
   ArrayResize(c, n + 2);
   for(int i = 0; i < n + 2; i++) c[i] = rr[last - n - 1 + i].close;
   if(!RegAt(c, n - 1, ra) || !RegAt(c, n, rb) || !RegAt(c, n + 1, rc)) return TR_NA;
   return TrendOf(ra, rb, rc);
}
// EA จริง: แท่ง H4 ใหม่เปิด → คิดเทรนด์จาก 3 แท่งปิดล่าสุด (คงที่ทั้งแท่ง)
void TrendLive() {
   datetime t0 = iTime(_Symbol, InpZ_Timeframe, 0);
   if(t0 == 0 || t0 == g_tr_bar) return;
   MqlRates r[];
   int got = CopyRates(_Symbol, InpZ_Timeframe, 1, InpZ_Period + 2, r);
   if(got < InpZ_Period + 2) return;   // ประวัติยังไม่พร้อม → ลองใหม่รอบหน้า
   double ra, rb, rc;
   int tr = TrendFromRates(r, got - 1, ra, rb, rc);
   if(tr == TR_NA) return;
   g_tr_bar = t0; g_tr_a = ra; g_tr_b = rb; g_tr_c = rc;
   if(tr != g_trend) {
      g_last_status = StringFormat("📈 เทรนด์ H4 = %s → ชุดล่า H1 %s (REG %s → %s → %s)", TrendTxt(tr), TrendHuntTxt(tr),
                                   DoubleToString(ra, _Digits), DoubleToString(rb, _Digits), DoubleToString(rc, _Digits));
      Print(g_last_status);
   }
   g_trend = tr;
}

// v1.08 ป้ายเทรนด์ H4 ตัวใหญ่ กลางด้านบนกราฟ (บรรทัดเล็กใต้ป้าย = จุด REG A → B → C)
void TrendText(string name, string txt, color clr, int fs, int y, long wpx) {
   if(ObjectFind(0, name) < 0) {
      ObjectCreate(0, name, OBJ_LABEL, 0, 0, 0);
      ObjectSetInteger(0, name, OBJPROP_CORNER, CORNER_LEFT_UPPER);
      ObjectSetInteger(0, name, OBJPROP_ANCHOR, ANCHOR_UPPER);
      ObjectSetString(0,  name, OBJPROP_FONT, "Arial Bold");
      ObjectSetInteger(0, name, OBJPROP_SELECTABLE, false);
      ObjectSetInteger(0, name, OBJPROP_HIDDEN, true);
      ObjectSetInteger(0, name, OBJPROP_BACK, false);
   }
   ObjectSetInteger(0, name, OBJPROP_FONTSIZE, fs);
   ObjectSetInteger(0, name, OBJPROP_COLOR, clr);
   ObjectSetInteger(0, name, OBJPROP_XDISTANCE, (int)(wpx / 2));
   ObjectSetInteger(0, name, OBJPROP_YDISTANCE, y);
   ObjectSetString(0,  name, OBJPROP_TEXT, txt);
}
void DrawTrend() {
   if(!g_draw) return;
   if(InpTrendFontSize <= 0) { ObjectDelete(0, LABEL_TREND); ObjectDelete(0, LABEL_TREND2); return; }
   long   wpx = ChartGetInteger(0, CHART_WIDTH_IN_PIXELS);
   color  clr = (g_trend == TR_DN) ? clrTomato : (g_trend == TR_UP) ? clrLimeGreen : clrSilver;
   string t1  = (g_trend == TR_DN) ? "H4 ขาลง ▼ → H1 ล่าเฉพาะ SELL"
              : (g_trend == TR_UP) ? "H4 ขาขึ้น ▲ → H1 ล่าเฉพาะ BUY"
              : (g_trend == TR_SW) ? "H4 Sideway ↔ → H1 ล่า 2 ฝั่ง"
                                   : "H4 เทรนด์: รอข้อมูลแท่ง → H1 ล่า 2 ฝั่ง";
   string t2  = (g_trend == TR_NA) ? " "
              : StringFormat("REG A → B → C: %s → %s → %s (%+.0f / %+.0f จุด, ขั้นต่ำ %.0f)", DoubleToString(g_tr_a, _Digits), DoubleToString(g_tr_b, _Digits),
                             DoubleToString(g_tr_c, _Digits), PriceToPts(g_tr_b - g_tr_a), PriceToPts(g_tr_c - g_tr_b), InpTrendMin_Pts);
   TrendText(LABEL_TREND,  t1, clr, InpTrendFontSize, 8, wpx);
   TrendText(LABEL_TREND2, t2, clr, MathMax(8, InpTrendFontSize / 2), 8 + (int)(InpTrendFontSize * 1.8), wpx);
}

void MidSeg(string name, datetime t0, double p0, datetime t1, double p1, color clr, string tip) {
   if(ObjectFind(0, name) < 0) {
      ObjectCreate(0, name, OBJ_TREND, 0, t0, p0, t1, p1);
      ObjectSetInteger(0, name, OBJPROP_RAY_RIGHT, false);
      ObjectSetInteger(0, name, OBJPROP_STYLE, STYLE_SOLID);
      ObjectSetInteger(0, name, OBJPROP_WIDTH, 1);
      ObjectSetInteger(0, name, OBJPROP_BACK, true);
      ObjectSetInteger(0, name, OBJPROP_SELECTABLE, false);
      ObjectSetInteger(0, name, OBJPROP_HIDDEN, true);
   } else {
      ObjectMove(0, name, 0, t0, p0);
      ObjectMove(0, name, 1, t1, p1);
   }
   ObjectSetInteger(0, name, OBJPROP_COLOR, clr);
   ObjectSetString(0, name, OBJPROP_TOOLTIP, tip);
}

// ทุก 1 วินาที: แท่งใหม่ / ครั้งแรก → วาดอดีตใหม่ (InpMidLineBars แท่งปิด) | ทุกครั้ง → เส้นจากแท่งปิดล่าสุดถึงแท่งปัจจุบัน (ค่าสดที่ Bid)
void UpdateMidLines() {
   string pre = OBJ_PREFIX + "ML_";
   if(!g_draw || !InpShowRegLine) {
      if(g_ml_bar != 0) { ObjectsDeleteAll(0, pre); g_ml_bar = 0; }
      return;
   }
   datetime t0 = CurrentZBarTime();
   if(t0 == 0 || !g_zv[0].valid) return;
   string tf = StringSubstr(EnumToString(InpZ_Timeframe), 7);
   if(t0 != g_ml_bar) {
      int      n = InpZ_Period;
      MqlRates r[];
      int got = CopyRates(_Symbol, InpZ_Timeframe, 1, InpMidLineBars + n, r);
      if(got < n + 1) return;   // ประวัติยังไม่พร้อม → ลองใหม่รอบหน้า
      double c[];
      ArrayResize(c, got);
      for(int i = 0; i < got; i++) c[i] = r[i].close;
      ObjectsDeleteAll(0, pre);
      bool have = false;
      for(int j = n - 1; j < got; j++) {
         double rg;
         if(!RegAt(c, j, rg)) continue;
         if(have) MidSeg(pre + "R_" + IntegerToString((long)r[j].time), g_ml_t, g_ml_r, r[j].time, rg, InpClrRegLine,
                         StringFormat("REG %d (%s) %s @ %s", n, tf, DoubleToString(rg, _Digits), TimeToString(r[j].time, TIME_DATE|TIME_MINUTES)));
         g_ml_t = r[j].time; g_ml_r = rg; have = true;
      }
      if(!have) return;
      g_ml_bar = t0;
   }
   MidSeg(pre + "R_NOW", g_ml_t, g_ml_r, t0, g_zv[0].center, InpClrRegLine,
          StringFormat("REG %d (%s) ปัจจุบัน %s (สดที่ Bid)", InpZ_Period, tf, DoubleToString(g_zv[0].center, _Digits)));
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
   for(int h = 0; h < 4; h++) {   // v1.01 4 ชุด (H4 / H1 × 2 ฝั่ง)
      int    s   = HS(h);
      string np  = OBJ_PREFIX + "HL_PK" + IntegerToString(h), ns = OBJ_PREFIX + "HL_ST" + IntegerToString(h), nl = OBJ_PREFIX + "HL_SL" + IntegerToString(h);
      color  clr = SideColor(s);
      if(!g_h[h].active) { ObjectDelete(0, np); ObjectDelete(0, ns); ObjectDelete(0, nl); continue; }
      datetime t0 = g_h[h].start;
      SetLevelLine(np, t0, t1, g_h[h].e, clr, STYLE_DOT, 1, StringFormat("ชุดล่า %d %s | ยอดตั้งแต่เริ่มไล่ %s | ไม้ชุดนี้ %d เสีย %d", g_h[h].id, HName(h),
                   DoubleToString(g_h[h].e, _Digits), g_h[h].fills, g_h[h].losses));
      if(g_h[h].tk == 0) { ObjectDelete(0, ns); ObjectDelete(0, nl); continue; }
      SetLevelLine(ns, t0, t1, g_h[h].op, clr, STYLE_SOLID, 2, StringFormat("%s STOP @ %s (ห่างยอด %.0f จุด) | ไม้ที่ %d ของชุด %d", HName(h), DoubleToString(g_h[h].op, _Digits),
                                                                     PriceToPts(MathAbs(g_h[h].e - g_h[h].op)), g_h[h].fills + 1, g_h[h].id));
      SetLevelLine(nl, t0, t1, g_h[h].osl, clr, STYLE_DASH, 1, StringFormat("SL สำรองของ %s STOP @ %s (Stop ± %.0f) — ถูกเกี่ยวแล้วตั้ง SL ที่ Z สูงสุดในแท่ง + %.1f", HName(h), DoubleToString(g_h[h].osl, _Digits),
                                                                                   InpMaxRisk_Pts, InpSL_ZAdd));
   }
   for(int s = 0; s < 2; s++) {   // v1.03 Stop ของกล่องที่วางอยู่
      string nb = OBJ_PREFIX + "HL_BX" + IntegerToString(s);
      if(!g_box.active || g_box.st[s] != BOX_WAIT || g_box.tk[s] == 0) { ObjectDelete(0, nb); continue; }
      SetLevelLine(nb, g_box.t0, t1, BoxPx(g_box, s), SideColor(s), STYLE_SOLID, 2, StringFormat("%s @ %s | SL %s (Stop อีกฝั่ง) | จุดอ้างอิง %s (%s)", BoxTag(s),
                   DoubleToString(BoxPx(g_box, s), _Digits), DoubleToString(BoxSL(g_box, s), _Digits), DoubleToString(g_box.mid, _Digits), BoxSrcTxt(g_box.src)));
   }
}

//====================================================================
// 🧪 TICK REPLAY — จำลองระบบ Stop ไล่หลังยอดจาก tick จริง (กติกาเดียวกับ EA จริง)
//====================================================================
#define RX_OPEN     0   // ถูกเกี่ยวแล้ว ถืออยู่
#define RX_SL       1   // ชน SL
#define RX_BREAK    2   // v18.87 บังคับปิดก่อนตลาดพักรายวัน
#define RX_SHIELD   3   // ชนโล่ (v1.02 ขั้นบันได / หลังปิดครึ่ง = SL ฝั่งกำไรที่ไม่ได้ไล่จี้) — ไม่นับเป็นชน SL
#define RX_WEEK     4   // บังคับปิดก่อนตลาดปิดสัปดาห์
#define RX_ZEXIT    5   // v18.88 แตะเส้น Z (v18.90: กำไรไม่ถึง → ปิดทั้งไม้)
#define RX_TP2      6   // v18.90 ครึ่งหลังถึง TP2 (Z ตรงข้ามกับ Z ตอนเข้า)
#define RX_TRAIL    7   // v18.94 ชน SL ไล่จี้ — ไม่นับเป็นชน SL
#define RX_GIVEBACK 8   // v1.09 เสียกำไร > InpGiveback_Pct ของกำไรสูงสุด (ระบบเปิดจากการเช็คตอนแท่งปิด)
#define RX_TP       9   // v1.02 ถึง TP (max(InpTPMin_Pts, ขาดทุนสุทธิของวัน))

struct RTrade {
   int      side;          // 0 = SELL (ยอดเขา) / 1 = BUY (ก้นเหว)
   int      tf;            // v1.01 ระบบ (0 = H4 / 1 = H1)
   int      hunt;          // เลขชุดล่า
   int      seq;           // ไม้ที่เท่าไรของชุด (ไม้กล่อง = รอบ)
   int      box;           // v1.03 เลขวงจรกล่อง (0 = ไม้ล่า)
   int      bflip;         // v1.04 ไม้กล่อง: 0 = ไม้แรก / n = กลับฝั่งครั้งที่ n
   int      bsrc;          // v1.03 ที่มาของกล่อง (1 = ชน SL ข้ามแท่ง / 2 = ตัดเสียกำไร)
   double   p_order;       // ราคา Stop
   double   peak;          // ยอดตอนถูกเกี่ยว
   long     msc_in;
   int      dir;
   double   lot;
   double   p_in, sl, sl0;
   datetime brk_close;      // v18.87 เวลาบังคับปิดก่อนตลาดพักรายวัน (0 = ไม่มี)
   bool     sh;             // v1.02 มีโล่แล้ว (กำไรสูงสุดถึง InpShieldTrig_Pts → งดล่า)
   long     sh_msc;         // เวลาที่โล่ครั้งแรก
   int      shn;            // v1.02 ขั้นโล่สูงสุด
   datetime pbt;            // v1.09 แท่ง (TF ของไม้) ล่าสุดที่ดูอยู่ → แท่งนี้ปิด = ประเมินกำไร (ทุกแท่ง)
   bool     pev;            // ประเมินตอนแท่งปิดแล้วอย่างน้อย 1 ครั้ง
   double   pev_pts;        // กำไร (จุด) ตอนแท่งปิดล่าสุด
   bool     gb;             // v1.02 ตัดเมื่อเสียกำไรเปิดอยู่
   double   tp_pts, tp_px;  // v1.06 tp_pts = เป้าตอนเข้า (จุด) | tp_px = TP บนโบรก (โหมดปิดครึ่ง, โหมดหลัก = 0)
   bool     zon;            // v18.88 เส้น Z อยู่ฝั่งกำไรตอนเข้า → ใช้ตัดจบที่เส้น Z
   double   z_out;          // v18.88 Z_reg ตอนออก
   bool     hf;             // v18.90 ปิดครึ่งแรกแล้ว
   long     hf_msc;         // v18.90 เวลาปิดครึ่งแรก
   double   hf_px, hf_lot;  // v18.90 ราคา / Lot ที่ปิดครึ่งแรก
   double   hf_pnl;         // v18.90 กำไรครึ่งแรก (จุด)
   double   tr_d;           // v1.06 ไล่จี้ห่างราคาดีที่สุดกี่จุด = 1 SD ของแท่งปัจจุบัน (0 = ไม่ไล่จี้)
   int      tr_i;           // v18.94 ดึงทุกกี่วินาที
   long     tr_next;        // v18.94 ดึงครั้งถัดไป (msc)
   int      tr_src;         // ที่มาของการไล่จี้ (1 = ถึงเป้า / 2 = แตะเส้น Z)
   bool     tg;             // v1.06 กำไรถึงเป้าแล้ว
   double   tg_pts;         // v1.06 เป้า (จุด) ตอนถึง
   double   zr_in;          // Z_reg ตอนถูกเกี่ยว
   double   rung_z;         // v18.86 Z สูงสุดในแท่งตอนถูกเกี่ยว (ทิศของฝั่ง)
   double   rung_px;        // v18.86 ราคา High (SELL) / Low (BUY) ของแท่งที่ใช้คิด Z สูงสุด
   double   sl_rung_px;     // v18.86 ราคาที่ Z = Z สูงสุด + 0.1 (SELL + สเปด) ก่อนติดเพดาน
   int      loss_n;         // ไม้เสียของชุดก่อนไม้นี้
   bool     capped;         // SL ถูกจำกัดด้วยเพดาน InpMaxRisk_Pts (ราคาที่ Z สูงสุด + 0.1 ไกลกว่า)
   double   bar_rng;        // ความกว้างแท่ง (TF ของไม้) ตอนเข้า (ราคา)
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
   // v18.71: คอลัมน์วิเคราะห์ (CSV) — v18.72 ลบคอลัมน์ที่ไม่ได้ผล, v18.74 ลบระยะโยน
   double   spx;            // Bid ตอนเริ่มชุดล่า
   double   swing;          // พื้นของการโยน: SELL = Low ต่ำสุด / BUY = High สูงสุด ของ InpZ_Period แท่งปิดก่อนแท่งที่เข้า + แท่งที่เข้าถึงตอนเข้า (0 = ไม่มีข้อมูล)
   double   mid;            // ราคาเส้น REG ตอนเข้า (ที่ Bid)
   double   slope;          // ความชันเส้น REG (TF ของ Z) ตอนเข้า (ราคาต่อแท่ง)
   double   sig;            // ตัวหาร Z_reg (σ) ตอนเข้า (ราคา)
   bool     h1ok;           // คิด Z H1 ได้
   double   h1z, h1s;       // Z_reg H1 ตอนเข้า / ความชันเส้น REG H1 (ราคาต่อแท่ง H1)
   int      trd;            // v1.08 เทรนด์ H4 ตอนเริ่มชุด (ไม้ H1) / TR_NA = ไม่ใช้
   bool     drawn_final;
};

RTrade     g_rt[];
int        g_ropen[];                // index ของไม้จำลองที่ยังถืออยู่
MqlRates   g_rr[], g_rr1[];          // v1.01 แท่ง H4 / H1
// v1.01 สถานะต่อ TF ([0] = H4 / [1] = H1)
int        g_rp_b[2];
datetime   g_rp_bar_t[2];
double     g_rp_bhi[2], g_rp_blo[2];  // High / Low (Bid) ของแท่งปัจจุบันจาก tick ที่เล่นแล้ว
datetime   g_rp_blk_bar[2];           // แท่งล่าสุดที่นับว่างดวาง Stop เพราะแท่งเล็ก
int        g_rp_blk_n[2];             // จำนวนแท่งที่งดวาง Stop เพราะแท่งเล็ก (ขณะมีชุดล่ารอ Stop)
bool       g_rp_sw_ok[2];             // Low ต่ำสุด / High สูงสุด ของ InpZ_Period แท่งปิดก่อนแท่งปัจจุบัน (CSV)
double     g_rp_sw_lo[2], g_rp_sw_hi[2];
ZCache     g_rp_zc[2];
bool       g_rp_zok[2];               // Z สดของ tick ล่าสุดคิดได้
double     g_rp_zr[2];
double     g_rp_ctr[2], g_rp_sig[2], g_rp_slope[2];   // เส้น REG / σ / ความชัน ณ tick ล่าสุด (CSV)
Hunt       g_rh[4];                  // ชุดล่าจำลอง (index = ระบบ × 2 + ฝั่ง)
int        g_rp_hunt_seq  = 0;
int        g_rp_halts     = 0;       // ชุดล่าที่ถูกหยุดเพราะขาดทุนสะสมถึงเกณฑ์
Box        g_rb;                     // v1.03 กล่องจำลอง
BoxArm     g_rbarm[];                // ไม้ล่าจำลองที่ถือข้ามแท่ง (ชน SL = เปิดกล่อง)
BoxGb      g_rbgb[];                 // ไม้จำลองที่เพิ่งถูกตัดเสียกำไร (tick นี้)
BoxGb      g_rbs1[];                 // v1.07 ไม้จำลองที่เพิ่งชนโล่ขั้นแรก (tick นี้)
int        g_rp_box_seq   = 0;
int        g_rp_bx_arm    = 0;       // ไม้ล่าที่ถูกเตรียมกล่อง (ถือข้ามแท่ง)
int        g_rp_bx_trig[3], g_rp_bx_cyc[3], g_rp_bx_busy[3], g_rp_bx_xp[3];   // แยกที่มา [0] = SL ข้ามแท่ง / [1] = ตัดเสียกำไร / [2] = v1.07 ชนโล่ขั้นแรก: ที่มา / เปิดวงจร / ไม่เปิด (มีกล่อง / มีไม้โล่)
int        g_rp_bx_flip[3], g_rp_bx_fmax[3], g_rp_bx_prot[3], g_rp_bx_nf[3], g_rp_bx_oth[3];   // v1.07 กลับฝั่ง (รวม / สูงสุด) / จบ: ได้โล่ (ยกเลิก) / ไม่ถูกเกี่ยว / อื่น
double     g_rp_bx_ctm[3];           // v1.07 นาทีรวมกว่าไม้กล่องจะได้โล่ (ยกเลิกกล่อง)
int        g_rp_trend = TR_NA;       // v1.08 เทรนด์ H4 ของแท่ง H4 ที่กำลังเล่น (จาก 3 แท่งปิดก่อนหน้า)
double     g_rp_tw_mh[], g_rp_tw_ml[];   // v1.10 สูงสุด / ต่ำสุด (Bid) ของนาทีที่ปิดแล้ว (วง InpTopHours × 60 − 1 นาทีที่มี tick)
int        g_rp_tw_n = 0, g_rp_tw_i = 0; // จำนวนในวง / ตำแหน่งถัดไป
long       g_rp_tw_min = -1;            // นาทีปัจจุบัน (เวลา / 60, −1 = ยังไม่มี)
double     g_rp_tw_ch = 0.0, g_rp_tw_cl = 0.0, g_rp_tw_hi = 0.0, g_rp_tw_lo = 0.0;   // นาทีปัจจุบัน / ของนาทีในวง
bool       g_rp_spread_blk = false;
int        g_rp_csv_rows  = -1;
double     g_rp_bid = 0.0, g_rp_ask = 0.0;
datetime   g_rp_dl_day = 0;          // v1.02 วันของขาดทุนสุทธิจำลอง
double     g_rp_dl_pts = 0.0;        // v1.06 ผลรวมจุด (กำไร + ขาดทุน) ของไม้จำลองที่ปิดวันนั้น
datetime   g_rp_h1_bar    = 0;       // ชั่วโมงที่แคชราคาปิด H1 ไว้ (v18.71 CSV)
bool       g_rp_h1_ok     = false;
double     g_rp_h1c[];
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

// ไม้จำลองมีโล่แล้ว / ไล่จี้อยู่ / ปิดครึ่งแล้ว → งดล่า
bool RProt(int i) { return g_rt[i].sh || g_rt[i].tr_d > 0.0 || g_rt[i].hf || g_rt[i].tg; }   // v1.06 + ถึงเป้า
bool RSDTrailStart(int i, int src) {   // v1.06 เริ่มไล่จี้ห่างราคาดีที่สุด 1 SD (TF ของไม้)
   if(g_rt[i].tr_d > 0.0) return false;
   double sd;
   if(!BarSD(g_rp_zc[g_rt[i].tf], sd)) return false;
   g_rt[i].tr_d = PriceToPts(sd); g_rt[i].tr_i = MathMax(1, InpTrail_Sec); g_rt[i].tr_next = 0; g_rt[i].tr_src = src;
   return true;
}

// v1.06 ขาดทุนสุทธิจำลองของวัน (ของเวลา msc) = max(0, −ผลรวมจุดของไม้ที่ปิดวันนั้น) — ขึ้นวันใหม่เริ่มนับใหม่
double RDayLoss(long msc) {
   datetime d = DayStart((datetime)(msc / 1000));
   if(d != g_rp_dl_day) { g_rp_dl_day = d; g_rp_dl_pts = 0.0; }
   return MathMax(0.0, -g_rp_dl_pts);
}
void RDayLossAdd(long msc, double pnl) { RDayLoss(msc); g_rp_dl_pts += pnl; }

void ReplayReset() {
   ArrayResize(g_rt, 0);
   ArrayResize(g_ropen, 0);
   ArrayResize(g_rr, 0); ArrayResize(g_rr1, 0);
   for(int q = 0; q < 2; q++) {
      g_rp_b[q] = -1; g_rp_bar_t[q] = 0; g_rp_zc[q].ok = false; g_rp_bhi[q] = 0.0; g_rp_blo[q] = 0.0; g_rp_blk_bar[q] = 0; g_rp_blk_n[q] = 0;
      g_rp_sw_ok[q] = false; g_rp_sw_lo[q] = 0.0; g_rp_sw_hi[q] = 0.0;
      g_rp_zok[q] = false; g_rp_zr[q] = 0.0; g_rp_ctr[q] = 0.0; g_rp_sig[q] = 0.0; g_rp_slope[q] = 0.0;
   }
   for(int h = 0; h < 4; h++) HuntClear(g_rh[h]);
   g_rp_hunt_seq = 0; g_rp_halts = 0;
   BoxClear(g_rb); ArrayResize(g_rbarm, 0); ArrayResize(g_rbgb, 0); ArrayResize(g_rbs1, 0); g_rp_box_seq = 0; g_rp_bx_arm = 0;   // v1.03
   ArrayInitialize(g_rp_bx_trig, 0); ArrayInitialize(g_rp_bx_cyc, 0); ArrayInitialize(g_rp_bx_busy, 0); ArrayInitialize(g_rp_bx_xp, 0);
   ArrayInitialize(g_rp_bx_flip, 0); ArrayInitialize(g_rp_bx_fmax, 0); ArrayInitialize(g_rp_bx_prot, 0); ArrayInitialize(g_rp_bx_nf, 0); ArrayInitialize(g_rp_bx_oth, 0);
   ArrayInitialize(g_rp_bx_ctm, 0.0);
   g_rp_spread_blk = false;
   g_rp_csv_rows = -1;
   g_rp_bid = 0.0; g_rp_ask = 0.0;
   g_rp_trend = TR_NA;   // v1.08
   ArrayResize(g_rp_tw_mh, 0); ArrayResize(g_rp_tw_ml, 0); g_rp_tw_n = 0; g_rp_tw_i = 0; g_rp_tw_min = -1;   // v1.10
   g_rp_tw_ch = 0.0; g_rp_tw_cl = 0.0; g_rp_tw_hi = 0.0; g_rp_tw_lo = 0.0;
   g_rp_dl_day = 0; g_rp_dl_pts = 0.0;
   g_rp_h1_bar = 0; g_rp_h1_ok = false; ArrayResize(g_rp_h1c, 0);
   g_rp_msc = 0; g_rp_have = false; g_rp_init = false; g_rp_caught = false;
   g_rp_cursor = 0; g_rp_retry = 0; g_rp_ticks = 0;
   g_rp_fail_cur = -1; g_rp_fail_ms = 0; g_rp_skip_n = 0; g_rp_skip_txt = "";
   ArrayResize(g_rp_buf, 0); g_rp_buf_i = 0; g_rp_buf_n = 0; g_rp_buf_to = 0;
   g_rp_status = "ยังไม่เริ่ม";
}

// v1.01 แท่งของ TF q (0 = H4 / 1 = H1)
bool ReplayLoadRatesTF(int q) {
   ENUM_TIMEFRAMES tf = ZTF(q);
   int per_day = (int)(DAY_SEC / MathMax(60, PeriodSeconds(tf)));
   int count   = (InpReplayDays + 4) * per_day + InpZ_Period + 10;
   int got = (q == 0) ? CopyRates(_Symbol, tf, 0, count, g_rr) : CopyRates(_Symbol, tf, 0, count, g_rr1);
   return (got > InpZ_Period + 3);
}
bool ReplayLoadRates() { return ReplayLoadRatesTF(0) && ReplayLoadRatesTF(1); }


// เข้าแท่งใหม่ (TF q): แคช Z ของแท่ง
// v1.10 Replay: สูงสุด / ต่ำสุด (Bid) รายนาทีจาก tick → หน้าต่างยอดครึ่งวัน (เหมือนแท่ง M1 ของ EA จริง)
void ReplayTopTick(datetime t, double bid) {
   int cap = InpTopHours * 60 - 1;
   if(cap < 1) return;
   long mn = (long)t / 60;
   if(mn == g_rp_tw_min) { if(bid > g_rp_tw_ch) g_rp_tw_ch = bid; if(bid < g_rp_tw_cl) g_rp_tw_cl = bid; return; }
   if(g_rp_tw_min >= 0) {   // นาทีก่อนปิด → ใส่วง แล้วคิดสูงสุด / ต่ำสุดของวงใหม่
      if(ArraySize(g_rp_tw_mh) != cap) { ArrayResize(g_rp_tw_mh, cap); ArrayResize(g_rp_tw_ml, cap); g_rp_tw_n = 0; g_rp_tw_i = 0; }
      g_rp_tw_mh[g_rp_tw_i] = g_rp_tw_ch; g_rp_tw_ml[g_rp_tw_i] = g_rp_tw_cl;
      g_rp_tw_i = (g_rp_tw_i + 1) % cap;
      if(g_rp_tw_n < cap) g_rp_tw_n++;
      g_rp_tw_hi = g_rp_tw_mh[0]; g_rp_tw_lo = g_rp_tw_ml[0];
      for(int k = 1; k < g_rp_tw_n; k++) { if(g_rp_tw_mh[k] > g_rp_tw_hi) g_rp_tw_hi = g_rp_tw_mh[k]; if(g_rp_tw_ml[k] < g_rp_tw_lo) g_rp_tw_lo = g_rp_tw_ml[k]; }
   }
   g_rp_tw_min = mn; g_rp_tw_ch = bid; g_rp_tw_cl = bid;
}
bool ReplayTopHiLo(double &hi, double &lo) {
   hi = 0.0; lo = 0.0;
   if(g_rp_tw_min < 0) return false;
   hi = g_rp_tw_ch; lo = g_rp_tw_cl;
   if(g_rp_tw_n > 0) { hi = MathMax(hi, g_rp_tw_hi); lo = MathMin(lo, g_rp_tw_lo); }
   return true;
}

void ReplayEnterBar(int q, const MqlRates &rr[], int b) {
   g_rp_b[q] = b;
   if(rr[b].time == g_rp_bar_t[q]) return;
   g_rp_bar_t[q] = rr[b].time;
   if(q == 0) { double ra, rb, rc; g_rp_trend = TrendFromRates(rr, b - 1, ra, rb, rc); }   // v1.08 เทรนด์ H4 จาก 3 แท่งปิดก่อนแท่งนี้
   g_rp_bhi[q] = 0.0; g_rp_blo[q] = 0.0;   // แท่งใหม่: เริ่มจด High / Low ใหม่ (จาก tick ไม่ใช้ High / Low ของแท่งที่รู้ล่วงหน้า)
   g_rp_zc[q].ok = false;
   g_rp_sw_ok[q] = false;
   int n = InpZ_Period;
   if(b >= n) {
      g_rp_sw_lo[q] = rr[b - n].low; g_rp_sw_hi[q] = rr[b - n].high;   // พื้นของการโยน (แท่งปิดก่อนแท่งนี้)
      for(int k = b - n + 1; k < b; k++) { if(rr[k].low < g_rp_sw_lo[q]) g_rp_sw_lo[q] = rr[k].low; if(rr[k].high > g_rp_sw_hi[q]) g_rp_sw_hi[q] = rr[k].high; }
      g_rp_sw_ok[q] = true;
      double c[];
      ArrayResize(c, n);
      for(int i = 0; i < n; i++) c[i] = rr[b - n + i].close;
      BuildZCache(c, g_rp_zc[q]);
   }
   ReplayBoxArm(q);   // v1.03 แท่ง (TF q) ปิด → ไม้ล่าที่ถือข้ามแท่ง = เตรียมกล่อง
}

bool ReplayBarFor(int q, MqlRates &rr[], datetime t) {
   int n = ArraySize(rr);
   if(n == 0) return false;
   if(t >= rr[n - 1].time + (datetime)PeriodSeconds(ZTF(q))) {
      if(!ReplayLoadRatesTF(q)) return false;
      n = ArraySize(rr);
      g_rp_b[q] = -1;
   }
   if(g_rp_b[q] < 0 || g_rp_b[q] >= n || rr[g_rp_b[q]].time > t) {
      int b = -1;
      for(int i = n - 1; i >= 0; i--) if(rr[i].time <= t) { b = i; break; }
      if(b < 0) return false;
      ReplayEnterBar(q, rr, b);
      return true;
   }
   int b = g_rp_b[q];
   while(b + 1 < n && rr[b + 1].time <= t) b++;
   ReplayEnterBar(q, rr, b);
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


// พื้นของการโยน: SELL = Low ต่ำสุด / BUY = High สูงสุด ของ InpZ_Period แท่งปิดก่อนแท่งปัจจุบัน + แท่งปัจจุบันถึง tick นี้ (Bid) — 0 = ข้อมูลไม่พอ
double ReplaySwing(int q, int side) {
   if(!g_rp_sw_ok[q]) return 0.0;
   if(side == 0) return (g_rp_blo[q] > 0.0) ? MathMin(g_rp_sw_lo[q], g_rp_blo[q]) : g_rp_sw_lo[q];
   return MathMax(g_rp_sw_hi[q], g_rp_bhi[q]);
}

// Z_reg H1 ที่ราคา price ตอนเวลา t: InpZ_Period − 1 แท่ง H1 ที่ปิดแล้วก่อนชั่วโมงของ t + ราคานี้ (ไม่ใช้ราคาปิดของชั่วโมงที่ยังไม่จบ) — แคชต่อชั่วโมง
bool ReplayH1Z(datetime t, double price, double &z, double &slope) {
   int      m  = InpZ_Period - 1;
   datetime hb = (datetime)((long)t - (long)t % 3600);
   if(hb != g_rp_h1_bar || !g_rp_h1_ok) {
      g_rp_h1_bar = hb;
      g_rp_h1_ok  = (CopyClose(_Symbol, PERIOD_H1, hb - 1, m, g_rp_h1c) == m);
   }
   if(!g_rp_h1_ok) return false;
   return ZForBarPrice(g_rp_h1c, m, price, z, slope);
}

bool RDone(int r) { return (r == RX_SL || r == RX_BREAK || r == RX_WEEK || r == RX_SHIELD || r == RX_ZEXIT || r == RX_TP2 || r == RX_TRAIL || r == RX_GIVEBACK || r == RX_TP); }

// v18.90 ปิดครึ่งแรกของไม้จำลองที่เส้น Z → โล่ +InpHalfLock_Pts (ย้ายเฉพาะเมื่อดีกว่า) + TP2
void ReplayHalf(int i, long msc, double px, double hv) {
   int d = g_rt[i].dir;
   g_rt[i].hf = true; g_rt[i].hf_msc = msc; g_rt[i].hf_px = px; g_rt[i].hf_lot = hv;
   g_rt[i].hf_pnl = PriceToPts(d * (px - g_rt[i].p_in));
   double sp = ND(g_rt[i].p_in + d * PtsToPrice(InpHalfLock_Pts));
   if(d * (sp - g_rt[i].sl) > 0.0) g_rt[i].sl = sp;
   g_lbl_ver++;
}

// ปิดไม้จำลอง (index ใน g_rt)
void ReplayClose(int i, long msc_out, double price, int reason) {
   if(i < 0 || g_rt[i].reason != RX_OPEN) return;
   g_rt[i].msc_out = msc_out;
   g_rt[i].p_out   = price;
   g_rt[i].reason  = reason;
   g_rt[i].z_out   = g_rp_zr[g_rt[i].tf];
   double diff     = (g_rt[i].dir == -1) ? (g_rt[i].p_in - price) : (price - g_rt[i].p_in);
   ProfitAvgAdd(i, msc_out, diff);
   if(g_rt[i].hf && g_rt[i].lot > 0.0) {   // v18.90 ปิดครึ่งแรกไปแล้ว → กำไรรวม = ครึ่งแรก + ครึ่งหลัง (คิดเป็นจุดต่อ Lot เต็ม)
      double rem = g_rt[i].lot - g_rt[i].hf_lot;
      diff = (PtsToPrice(g_rt[i].hf_pnl) * g_rt[i].hf_lot + diff * rem) / g_rt[i].lot;
   }
   g_rt[i].pnl     = PriceToPts(diff);
   g_rt[i].usd     = diff * g_rt[i].lot * g_contract;
   RDayLossAdd(msc_out, g_rt[i].pnl);   // v1.06 ขาดทุนสุทธิของวัน → เป้าของไม้ที่ถือ / ไม้ถัดไป
   if(reason == RX_GIVEBACK && BoxOn()) {   // v1.03 ถูกตัดเสียกำไร (ทุกไม้) → เปิดกล่องที่ราคาตัด (ReplayBoxTick ของ tick นี้)
      int nb = ArraySize(g_rbgb);
      ArrayResize(g_rbgb, nb + 1);
      g_rbgb[nb].tk = 0; g_rbgb[nb].tf = g_rt[i].tf; g_rbgb[nb].mid = price; g_rbgb[nb].msc = msc_out;
   }
   int h = g_rt[i].tf * 2 + g_rt[i].side;   // ไม้ของชุดล่าที่ยังล่าอยู่ → สุทธิของชุด + นับไม้เสีย
   if(g_rt[i].box == 0 && g_rh[h].active && g_rh[h].id == g_rt[i].hunt) {
      bool was = g_rh[h].halt;
      HuntAddPnl(g_rh[h], diff);
      if(!was && g_rh[h].halt) g_rp_halts++;
   }
}

// Stop จำลองถูกเกี่ยว (Sell Stop = Bid ≤ ราคา Stop → ได้ Bid / Buy Stop = Ask ≥ ราคา Stop → ได้ Ask, ราคากระโดด = slippage ตามจริง)
void ReplayOpen(int h, long msc, double price, double bid, double ask) {
   int i = ArraySize(g_rt);
   ArrayResize(g_rt, i + 1, 256);
   int side = HS(h), f = HK(h);   // v1.01 ฝั่ง / ระบบ
   int dir  = SideDir(side);
   g_rt[i].side = side; g_rt[i].tf = f; g_rt[i].hunt = g_rh[h].id; g_rt[i].seq = g_rh[h].fills + 1;
   g_rt[i].box = 0; g_rt[i].bflip = 0; g_rt[i].bsrc = 0;
   g_rt[i].p_order = g_rh[h].op; g_rt[i].peak = g_rh[h].e; g_rt[i].msc_in = msc; g_rt[i].dir = dir; g_rt[i].lot = TradeLot();
   // v18.86 SL หลังถูกเกี่ยว = Z สูงสุดในแท่ง (High / Low ของแท่งถึง tick นี้) + InpSL_ZAdd (SELL + สเปด) | คิดไม่ได้ = SL สำรอง
   double zsl = g_rh[h].osl, zmx = 0.0, zraw = g_rh[h].osl;
   double zext = (side == 0) ? MathMax(g_rp_bhi[f], bid) : ((g_rp_blo[f] > 0.0) ? MathMin(g_rp_blo[f], bid) : bid);
   if(!HuntZSL(g_rp_zc[f], side, zext, price, ask - bid, zsl, zmx, zraw)) { zsl = g_rh[h].osl; zraw = zsl; }
   else {
      double stops = (double)SymbolInfoInteger(_Symbol, SYMBOL_TRADE_STOPS_LEVEL) * _Point;
      if(side == 0 && zsl < ask + stops + _Point) zsl = ask + stops + _Point;
      if(side == 1 && zsl > bid - stops - _Point) zsl = bid - stops - _Point;
      zsl = ND(zsl);
   }
   g_rt[i].p_in = price; g_rt[i].sl = zsl; g_rt[i].sl0 = zsl;
   g_rt[i].tp_pts = MathMax(InpTPMin_Pts, RDayLoss(msc)); g_rt[i].tp_px = HalfMode() ? ND(price + dir * PtsToPrice(g_rt[i].tp_pts)) : 0.0;   // v1.02 TP = max(ขั้นต่ำ, ขาดทุนสุทธิของวัน)
   g_rt[i].brk_close = BreakForceAt((datetime)(msc / 1000)); g_rt[i].sh = false; g_rt[i].sh_msc = 0; g_rt[i].shn = 0; g_rt[i].pbt = g_rp_bar_t[f]; g_rt[i].pev = false; g_rt[i].pev_pts = 0.0; g_rt[i].gb = false; g_rt[i].hf = false; g_rt[i].hf_msc = 0; g_rt[i].hf_px = 0.0; g_rt[i].hf_lot = 0.0; g_rt[i].hf_pnl = 0.0;
   g_rt[i].tr_d = 0.0; g_rt[i].tr_i = 0; g_rt[i].tr_next = 0; g_rt[i].tr_src = 0; g_rt[i].tg = false; g_rt[i].tg_pts = 0.0;   // v18.94
   g_rt[i].zr_in = g_rp_zr[f]; g_rt[i].zon = ZExitOn(dir, g_rp_zr[f]); g_rt[i].z_out = 0.0;
   g_rt[i].rung_z = zmx; g_rt[i].rung_px = zext; g_rt[i].sl_rung_px = zraw; g_rt[i].loss_n = g_rh[h].losses;
   g_rt[i].capped = (MathAbs(zsl - ND(zraw)) > _Point * 0.5); g_rt[i].bar_rng = (g_rp_bhi[f] > 0.0 && g_rp_blo[f] > 0.0) ? g_rp_bhi[f] - g_rp_blo[f] : 0.0;
   g_rt[i].mfe = 0.0; g_rt[i].mae = 0.0; g_rt[i].mfe_msc = msc;
   g_rt[i].pa_sum = 0.0; g_rt[i].pa_ms = 0.0; g_rt[i].pa_fav = 0.0; g_rt[i].pa_msc = msc;
   g_rt[i].force_close = ForceCloseTimeAt((datetime)(msc / 1000));
   g_rt[i].msc_out = 0; g_rt[i].p_out = 0.0; g_rt[i].reason = RX_OPEN; g_rt[i].pnl = 0.0; g_rt[i].usd = 0.0; g_rt[i].drawn_final = false;
   // v18.71: คอลัมน์วิเคราะห์ (ค่าตอนถูกเกี่ยว — ไม่ใช้ข้อมูลล่วงหน้า)
   g_rt[i].spx = g_rh[h].spx; g_rt[i].trd = (f == 1) ? g_rh[h].trd : TR_NA;   // v1.08
   g_rt[i].swing = ReplaySwing(f, side); g_rt[i].mid = g_rp_ctr[f]; g_rt[i].slope = g_rp_slope[f]; g_rt[i].sig = g_rp_sig[f];
   double hz = 0.0, hs = 0.0;
   g_rt[i].h1ok = ReplayH1Z((datetime)(msc / 1000), bid, hz, hs);
   g_rt[i].h1z  = hz; g_rt[i].h1s = hs;
   int n = ArraySize(g_ropen);
   ArrayResize(g_ropen, n + 1, 64);
   g_ropen[n] = i;
   g_lbl_ver++;
}

// มีไม้จำลองที่โล่แล้ว / ไล่จี้อยู่ยังถืออยู่ไหม (→ งดล่า)
bool ReplayShieldOpen() {
   for(int k = 0; k < ArraySize(g_ropen); k++) if(RProt(g_ropen[k]) && g_rt[g_ropen[k]].reason == RX_OPEN) return true;
   return false;
}

// v1.03 แท่ง (TF q) ปิด (ก่อนเล่น tick แรกของแท่งใหม่): ไม้ล่าจำลองของ TF นั้นที่ยังถือ (ยังไม่โล่ / ไล่จี้) → เตรียมกล่องที่ SL
void ReplayBoxArm(int q) {
   if(!BoxOn()) return;
   for(int k = 0; k < ArraySize(g_ropen); k++) {
      int i = g_ropen[k];
      if(g_rt[i].box > 0 || g_rt[i].tf != q || RProt(i) || g_rt[i].reason != RX_OPEN) continue;
      bool has = false;
      for(int a = ArraySize(g_rbarm) - 1; a >= 0; a--) if(g_rbarm[a].ri == i) { has = true; break; }
      if(has) continue;
      int n = ArraySize(g_rbarm);
      ArrayResize(g_rbarm, n + 1, 16);
      g_rbarm[n].tk = 0; g_rbarm[n].ri = i; g_rbarm[n].side = g_rt[i].side; g_rbarm[n].tf = q; g_rbarm[n].sl = g_rt[i].sl; g_rbarm[n].wait = 0;
      g_rp_bx_arm++;
   }
}

// v1.03 Stop ของกล่องจำลองถูกเกี่ยว (ราคาของ tick นี้, กติกาเดียวกับ Stop ของชุดล่า) — TF ของไม้ต้นทาง / TP ตอนเข้า | v1.04 ไม้แรก / กลับฝั่ง
void ReplayOpenBox(int s, long msc, double price, double bid, double ask) {
   int i = ArraySize(g_rt);
   ArrayResize(g_rt, i + 1, 256);
   int f = g_rb.tf, dir = SideDir(s);
   int fnum = g_rb.nfill;   // v1.04 0 = ไม้แรก / n = กลับฝั่งครั้งที่ n
   g_rt[i].side = s; g_rt[i].tf = f; g_rt[i].hunt = g_rb.id; g_rt[i].seq = fnum;
   g_rt[i].box = g_rb.id; g_rt[i].bflip = fnum; g_rt[i].bsrc = g_rb.src;
   g_rt[i].p_order = BoxPx(g_rb, s); g_rt[i].peak = g_rb.mid; g_rt[i].msc_in = msc; g_rt[i].dir = dir; g_rt[i].lot = TradeLot();
   g_rt[i].p_in = price; g_rt[i].sl = BoxSL(g_rb, s); g_rt[i].sl0 = g_rt[i].sl;
   g_rt[i].tp_pts = MathMax(InpTPMin_Pts, RDayLoss(msc)); g_rt[i].tp_px = HalfMode() ? ND(price + dir * PtsToPrice(g_rt[i].tp_pts)) : 0.0;
   g_rt[i].brk_close = BreakForceAt((datetime)(msc / 1000)); g_rt[i].sh = false; g_rt[i].sh_msc = 0; g_rt[i].shn = 0; g_rt[i].pbt = g_rp_bar_t[f]; g_rt[i].pev = false; g_rt[i].pev_pts = 0.0; g_rt[i].gb = false;
   g_rt[i].hf = false; g_rt[i].hf_msc = 0; g_rt[i].hf_px = 0.0; g_rt[i].hf_lot = 0.0; g_rt[i].hf_pnl = 0.0;
   g_rt[i].tr_d = 0.0; g_rt[i].tr_i = 0; g_rt[i].tr_next = 0; g_rt[i].tr_src = 0; g_rt[i].tg = false; g_rt[i].tg_pts = 0.0;
   g_rt[i].zr_in = g_rp_zr[f]; g_rt[i].zon = ZExitOn(dir, g_rp_zr[f]); g_rt[i].z_out = 0.0;
   g_rt[i].rung_z = 0.0; g_rt[i].rung_px = g_rb.mid; g_rt[i].sl_rung_px = g_rt[i].sl; g_rt[i].loss_n = 0;
   g_rt[i].capped = false; g_rt[i].bar_rng = (g_rp_bhi[f] > 0.0 && g_rp_blo[f] > 0.0) ? g_rp_bhi[f] - g_rp_blo[f] : 0.0;
   g_rt[i].mfe = 0.0; g_rt[i].mae = 0.0; g_rt[i].mfe_msc = msc;
   g_rt[i].pa_sum = 0.0; g_rt[i].pa_ms = 0.0; g_rt[i].pa_fav = 0.0; g_rt[i].pa_msc = msc;
   g_rt[i].force_close = ForceCloseTimeAt((datetime)(msc / 1000));
   g_rt[i].msc_out = 0; g_rt[i].p_out = 0.0; g_rt[i].reason = RX_OPEN; g_rt[i].pnl = 0.0; g_rt[i].usd = 0.0; g_rt[i].drawn_final = false;
   g_rt[i].trd = TR_NA;
   g_rt[i].spx = g_rb.mid; g_rt[i].swing = 0.0; g_rt[i].mid = g_rp_ctr[f]; g_rt[i].slope = g_rp_slope[f]; g_rt[i].sig = g_rp_sig[f];
   double hz = 0.0, hs = 0.0;
   g_rt[i].h1ok = ReplayH1Z((datetime)(msc / 1000), bid, hz, hs);
   g_rt[i].h1z  = hz; g_rt[i].h1s = hs;
   int n = ArraySize(g_ropen);
   ArrayResize(g_ropen, n + 1, 64);
   g_ropen[n] = i;
   g_rb.st[s] = BOX_OPEN; g_rb.ri[s] = i; g_rb.pl[s] = false; g_rb.sh[s] = false; g_rb.fn[s] = fnum; g_rb.nfill++;
   g_lbl_ver++;
}

// v1.03 ที่มาของกล่องจำลอง → เปิดวงจร (ทีละ 1 กล่อง / มีไม้โล่ถืออยู่ = ไม่เปิด)
void ReplayBoxTrig(int src, int tf, double mid, datetime t, bool xp) {
   int b = src - 1;
   g_rp_bx_trig[b]++;
   if(g_rb.active) { g_rp_bx_busy[b]++; return; }
   if(xp) { g_rp_bx_xp[b]++; return; }
   BoxStart(g_rb, t, src, tf, mid, g_rp_box_seq);
   g_rp_bx_cyc[b]++;
}

// v1.04 กล่องจำลองต่อ tick (หลังจัดการไม้ที่ถือ → ไม้ที่ชน SL ปิดก่อน แล้ว Stop อีกฝั่งถูกเกี่ยวที่ tick เดียวกัน = กลับฝั่ง) → หลุดกรอบ / ด่านเวลา
void ReplayBoxTick(long msc, datetime t, double bid, double ask, double stops) {
   bool xp = ReplayShieldOpen();   // มีไม้โล่ / ไล่จี้ / ปิดครึ่ง / ถึงเป้าถืออยู่ → ไม่เปิดกล่องใหม่ / กล่องที่ยังไม่ถูกเกี่ยว = จบ
   for(int k = ArraySize(g_rbarm) - 1; k >= 0; k--) {   // ไม้ล่าที่ถือข้ามแท่ง: ชน SL = เปิดกล่องที่ราคา SL / ได้โล่ / ปิดแบบอื่น = ยกเลิก
      int i = g_rbarm[k].ri;
      if(g_rt[i].reason == RX_OPEN) { if(RProt(i)) ArmRemove(g_rbarm, k); continue; }
      if(g_rt[i].reason == RX_SL && BoxOn()) ReplayBoxTrig(1, g_rbarm[k].tf, g_rt[i].sl, t, xp);
      ArmRemove(g_rbarm, k);
   }
   for(int k = 0; k < ArraySize(g_rbgb); k++) ReplayBoxTrig(2, g_rbgb[k].tf, g_rbgb[k].mid, t, xp);   // ถูกตัดเสียกำไร → กล่องที่ราคาตัด
   ArrayResize(g_rbgb, 0);
   for(int k = 0; k < ArraySize(g_rbs1); k++) ReplayBoxTrig(3, g_rbs1[k].tf, g_rbs1[k].mid, t, xp);   // v1.07 ชนโล่ขั้นแรก → กล่องที่ราคาโล่
   ArrayResize(g_rbs1, 0);
   if(!g_rb.active) return;
   for(int s = 0; s < 2; s++) {   // ไม้ที่ถือ: ได้โล่ / ไล่จี้ = ยกเลิก (v1.07) | ปิดแล้ว: ชน SL = รอกลับฝั่ง / แบบอื่น = จบ
      if(g_rb.st[s] != BOX_OPEN) continue;
      int i = g_rb.ri[s];
      if(g_rt[i].reason == RX_OPEN) { if(RProt(i)) { ReplayBoxEnd(BXE_PROT, t); return; } continue; }   // v1.07 ได้โล่ / ไล่จี้ = ยกเลิก
      if(g_rt[i].reason != RX_SL) { ReplayBoxEnd(BXE_OTHER, t); return; }
      g_rb.st[s] = BOX_SL;
   }
   for(int s = 0; s < 2; s++)   // Stop ถูกเกี่ยว (ไม้ที่ชน SL ปิดไปก่อนแล้วใน tick นี้)
      if(g_rb.st[s] == BOX_WAIT && g_rb.pl[s] && (s == 0 ? bid <= g_rb.sp : ask >= g_rb.bp)) ReplayOpenBox(s, msc, (s == 0) ? bid : ask, bid, ask);
   for(int s = 0; s < 2; s++) {   // v1.07 ฝั่งที่ชน SL → วาง Stop ฝั่งนี้ใหม่ที่จุดเดิมทันที (ไม่ต้องรออีกฝั่ง)
      if(g_rb.st[s] != BOX_SL) continue;
      g_rb.st[s] = BOX_WAIT; g_rb.pl[s] = false;
   }
   bool tok = (GetTimeStateAt(t) == TS_OPEN) && !NearBreak(t);
   bool anyp = (g_rb.pl[0] || g_rb.pl[1]);
   if(g_rb.nfill == 0) {   // ยังไม่มีไม้แรก: มีไม้โล่ / ครบอายุ / ช่วงห้ามเวลา → จบ | วาง Stop คู่แรก
      if(xp || t >= BoxExpiry(g_rb) || (anyp && !tok)) { ReplayBoxEnd(BXE_NOFILL, t); return; }
      if(!anyp && tok && !SpreadBlocked(g_rp_spread_blk, bid, ask)) {
         if(BoxPassed(g_rb, bid, ask)) { int sm = (ask >= g_rb.bp) ? 1 : 0; ReplayOpenBox(sm, msc, (sm == 1) ? ask : bid, bid, ask); return; }   // v1.07 ราคาเลยจุด Stop ก่อนวาง → เข้าตลาด (SL = Stop อีกฝั่ง)
         if(BoxValid(g_rb, 0, bid, ask, stops) && BoxValid(g_rb, 1, bid, ask, stops)) { g_rb.pl[0] = true; g_rb.pl[1] = true; }
      }
      return;
   }
   if(!tok || SpreadBlocked(g_rp_spread_blk, bid, ask)) return;
   for(int s = 0; s < 2; s++)   // วาง Stop กลับฝั่งที่ยังไม่ได้วาง (วางไม่ได้ = รอ tick ถัดไป)
      if(g_rb.st[s] == BOX_WAIT && !g_rb.pl[s] && BoxValid(g_rb, s, bid, ask, stops)) g_rb.pl[s] = true;
}

// v1.04 วงจรกล่องจำลองจบ (เหตุ BXE_*) → นับสถิติ (Stop ที่รอหายไป / ไม้ที่ถือ ถือต่อ)
void ReplayBoxEnd(int r, datetime t) {
   int b = MathMax(0, MathMin(2, g_rb.src - 1));
   int f = BoxFlips(g_rb);
   g_rp_bx_flip[b] += f;
   if(f > g_rp_bx_fmax[b]) g_rp_bx_fmax[b] = f;
   if(r == BXE_PROT)        { g_rp_bx_prot[b]++; g_rp_bx_ctm[b] += (double)(t - g_rb.t0) / 60.0; }
   else if(r == BXE_NOFILL) g_rp_bx_nf[b]++;
   else                     g_rp_bx_oth[b]++;
   g_rb.endr   = r;
   g_rb.active = false;
}

// ลบไม้ที่ปิดแล้วออกจากรายการที่ถือ
void ReplayPruneOpen() {
   int n = ArraySize(g_ropen), w = 0;
   for(int k = 0; k < n; k++) if(g_rt[g_ropen[k]].reason == RX_OPEN) g_ropen[w++] = g_ropen[k];
   if(w != n) ArrayResize(g_ropen, w);
}

// เหตุการณ์ตามเวลาระหว่าง tick ก่อนหน้า → tick นี้ (ราคาของ tick ก่อนหน้า): v18.87 บังคับปิดก่อนตลาดพักรายวัน / ก่อนปิดสัปดาห์
void ReplayTimeEvents(long msc) {
   if(!g_rp_have) return;
   for(int k = 0; k < ArraySize(g_ropen); k++) {
      int    i  = g_ropen[k];
      if(g_rt[i].reason != RX_OPEN) continue;
      double px = (g_rt[i].dir == -1) ? g_rp_ask : g_rp_bid;
      long   wk = (g_rt[i].force_close > 0) ? (long)g_rt[i].force_close * 1000 : LONG_MAX;
      long   bk = (g_rt[i].brk_close > 0)   ? (long)g_rt[i].brk_close * 1000   : LONG_MAX;
      long   at = (wk <= bk) ? wk : bk;
      if(at > msc) continue;
      if(at < g_rt[i].msc_in) at = g_rt[i].msc_in;
      ReplayClose(i, at, px, (wk <= bk) ? RX_WEEK : RX_BREAK);
   }
   ReplayPruneOpen();
}

// ไม้ที่ถือด้วยราคา tick: SL / ชนโล่ / ชนไล่จี้ / TP (โหมดปิดครึ่ง) / v1.06 เป้า → กำไรสูงสุด / ต่ำสุด / เฉลี่ย → โล่ขั้นบันได → แท่งที่โล่ครั้งแรกปิด (กำไร < ขั้นโล่ = ตัดเมื่อเสียกำไร)
//   → เส้น Z ของ TF ของไม้ (ไล่จี้ / ปิดครึ่ง / ปิดทั้งไม้) → TP2 (ปิดก่อนตลาดพัก / สัปดาห์อยู่ใน ReplayTimeEvents)
void ReplayManageTick(long msc, double bid, double ask) {
   for(int k = 0; k < ArraySize(g_ropen); k++) {
      int    i   = g_ropen[k];
      int    d   = g_rt[i].dir;
      int    f   = g_rt[i].tf;   // v1.01 ระบบของไม้ → Z / แท่งของ TF นั้น
      double fav = (d == -1) ? (g_rt[i].p_in - ask) : (bid - g_rt[i].p_in);   // ราคาปิดจริง
      double px  = (d == -1) ? ask : bid;
      if(d == -1 ? (ask >= g_rt[i].sl) : (bid <= g_rt[i].sl)) {   // ชน SL / ชนไล่จี้ / ชนโล่ (SL ฝั่งกำไร)
         ProfitAvgAdd(i, msc, fav);
         int rx = g_rt[i].tr_d > 0.0 ? RX_TRAIL : (d * (g_rt[i].sl - g_rt[i].p_in) > 0.0) ? RX_SHIELD : RX_SL;
         if(rx == RX_SHIELD && g_rt[i].shn == 1 && !g_rt[i].tg && !g_rt[i].hf && BoxOn()) {   // v1.07 ชนโล่ขั้นแรก → กล่องที่ราคาโล่
            int nb = ArraySize(g_rbs1);
            ArrayResize(g_rbs1, nb + 1);
            g_rbs1[nb].tk = 0; g_rbs1[nb].tf = f; g_rbs1[nb].mid = g_rt[i].sl; g_rbs1[nb].msc = msc;
         }
         ReplayClose(i, msc, px, rx);
         continue;
      }
      if(g_rt[i].tp_px > 0.0 && (d == -1 ? (ask <= g_rt[i].tp_px) : (bid >= g_rt[i].tp_px))) {   // v1.02 ถึง TP
         ProfitAvgAdd(i, msc, fav);
         ReplayClose(i, msc, px, RX_TP);
         continue;
      }
      if(fav > g_rt[i].mfe) { g_rt[i].mfe = fav; g_rt[i].mfe_msc = msc; }
      if(fav < g_rt[i].mae) g_rt[i].mae = fav;
      ProfitAvgAdd(i, msc, fav);
      int sn = ShieldStep(g_rt[i].mfe);
      if(sn > g_rt[i].shn) {   // v1.02 โล่ขั้นบันได: SL = ราคาเข้า + sn × InpShieldLock_Pts (ย้ายเฉพาะเมื่อดีกว่า) | ขั้นแรก → งดล่า + รอแท่ง (TF ของไม้) นี้ปิด
         double sp = ShieldPx(g_rt[i].p_in, d, sn);
         if(d * (sp - g_rt[i].sl) > 0.0) g_rt[i].sl = sp;
         g_rt[i].shn = sn;
         if(!g_rt[i].sh) { g_rt[i].sh = true; g_rt[i].sh_msc = msc; }
         g_lbl_ver++;
      }
      if(g_rp_bar_t[f] > g_rt[i].pbt) {   // v1.09 ทุกครั้งที่แท่ง (TF ของไม้) ปิด: ≥ ขั้นโล่ = ส่งต่อโล่ / ≥ InpShieldLock_Pts = เปิดตัดเมื่อเสียกำไร / น้อยกว่า = คงเดิม
         g_rt[i].pbt = g_rp_bar_t[f]; g_rt[i].pev = true; g_rt[i].pev_pts = PriceToPts(fav);
         if(AboveTrig(fav)) g_rt[i].gb = false;
         else if(g_rt[i].pev_pts >= InpShieldLock_Pts - 1e-6) g_rt[i].gb = true;
      }
      if(g_rt[i].gb) {   // ระหว่างแท่งกำไรถึงขั้นโล่ → ปิดระบบนี้ ส่งต่อโล่ขั้นบันได
         if(AboveTrig(fav)) g_rt[i].gb = false;
         else if(GivebackHit(fav, g_rt[i].mfe)) { ReplayClose(i, msc, px, RX_GIVEBACK); continue; }
      }
      if(!HalfMode() && !g_rt[i].tg) {   // v1.06 กำไรถึงเป้า (max(InpTPMin_Pts, ขาดทุนสุทธิของวันจำลอง) คิดสด) → ล็อก SL ที่ เป้า − InpTrail_Pts + ไล่จี้ 1 SD
         double tgp = MathMax(InpTPMin_Pts, RDayLoss(msc));
         if(PriceToPts(fav) >= tgp - 1e-6) {
            double lk = ND(g_rt[i].p_in + d * PtsToPrice(tgp - InpTrail_Pts));
            if(d * (lk - g_rt[i].sl) > 0.0) g_rt[i].sl = lk;
            g_rt[i].tg = true; g_rt[i].tg_pts = tgp;
            g_lbl_ver++;
         }
      }
      if(!HalfMode() && g_rt[i].tg && g_rt[i].tr_d <= 0.0) RSDTrailStart(i, 1);
      if(g_rp_zok[f] && g_rt[i].zon) {
         if(g_rt[i].hf) { if(TP2Hit(d, g_rt[i].zr_in, g_rp_zr[f])) ReplayClose(i, msc, px, RX_TP2); }   // v18.90 ครึ่งหลัง → TP2
         else if(ZExitHit(d, g_rp_zr[f])) {   // แตะเส้น Z
            double hv = HalfLot(g_rt[i].lot);
            if(!HalfMode()) RSDTrailStart(i, 2);   // v1.06 โหมดหลัก = ไล่จี้ 1 SD
            else if(HalfProfOK(fav) && hv > 0.0) ReplayHalf(i, msc, px, hv);   // v18.90 โหมดปิดครึ่ง
            else ReplayClose(i, msc, px, RX_ZEXIT);
         }
      }
      if(g_rt[i].reason == RX_OPEN && g_rt[i].tr_d > 0.0 && msc >= g_rt[i].tr_next) {   // v1.06 ไล่จี้ห่างราคาดีที่สุด 1 SD (ขยับเฉพาะเมื่อดีกว่า | เลยราคาแล้ว = ปิดที่ tick ถัดไป)
         g_rt[i].tr_next = msc + (long)g_rt[i].tr_i * 1000;
         double sd;
         if(BarSD(g_rp_zc[f], sd)) g_rt[i].tr_d = PriceToPts(sd);
         double tw = TrailBestPx(d, g_rt[i].p_in, g_rt[i].mfe, g_rt[i].tr_d);
         if(d * (tw - g_rt[i].sl) > _Point * 0.5) g_rt[i].sl = tw;
      }
   }
   ReplayPruneOpen();
}

void ReplayTick(const MqlTick &tk) {
   double bid = tk.bid, ask = tk.ask;
   if(bid <= 0.0 || ask <= 0.0) return;
   long     msc = (long)tk.time_msc;
   datetime t   = (datetime)(msc / 1000);
   ReplayTimeEvents(msc);                 // A) ปิดก่อนตลาดพัก / ปิดสุดสัปดาห์ (ราคาของ tick ก่อนหน้า)
   ReplayTopTick(t, bid);                 // v1.10 หน้าต่างยอดครึ่งวัน
   if(!ReplayBarFor(0, g_rr, t)) return;  // B) แคช Z ของแท่ง H4 / H1 ของ tick นี้
   bool b1 = ReplayBarFor(1, g_rr1, t);
   for(int q = 0; q < 2; q++) {
      g_rp_zok[q] = false;
      if(q == 1 && !b1) continue;
      double zr = 0.0, fit, sig, slp;
      bool   fl;
      g_rp_zok[q] = ZAtPrice(g_rp_zc[q], bid, zr, fit, sig, fl, slp);
      if(g_rp_zok[q]) { g_rp_zr[q] = zr; g_rp_ctr[q] = g_rp_zc[q].ref + fit; g_rp_sig[q] = sig; g_rp_slope[q] = slp; }
      if(bid > g_rp_bhi[q]) g_rp_bhi[q] = bid;
      if(g_rp_blo[q] <= 0.0 || bid < g_rp_blo[q]) g_rp_blo[q] = bid;
   }
   if(ArraySize(g_ropen) > 0) ReplayManageTick(msc, bid, ask);   // C) ไม้ที่ถือ
   // D) Stop จำลอง: ถูกเกี่ยวด้วยใบที่วางไว้ก่อน tick นี้ → อัปเดตขั้น / ยอด → ลบ / วาง / ขยับ (กติกาเดียวกับ EA จริง)
   bool   base    = (GetTimeStateAt(t) == TS_OPEN) && !NearBreak(t) && !SpreadBlocked(g_rp_spread_blk, bid, ask);
   double stops   = (double)SymbolInfoInteger(_Symbol, SYMBOL_TRADE_STOPS_LEVEL) * _Point;
   ReplayBoxTick(msc, t, bid, ask, stops);   // E) v1.03 กล่อง 2 ฝั่ง
   bool   pause   = ReplayShieldOpen() || g_rb.active;   // มีไม้โล่แล้ว / ไล่จี้ / ปิดครึ่ง / v1.03 วงจรกล่องทำงาน → ลบ Stop + จบชุดล่าทุกชุด (ทั้ง 2 ระบบ)
   double twh, twl;
   bool   twok = ReplayTopHiLo(twh, twl);   // v1.10
   for(int h = 0; h < 4; h++) {   // 2 ระบบ × 2 ฝั่ง ทำงานอิสระ
      int s = HS(h), q = HK(h);
      if(pause) { g_rh[h].on = false; if(g_rh[h].active) HuntEnd(g_rh[h]); continue; }
      if(g_rh[h].ri >= 0 && g_rt[g_rh[h].ri].reason != RX_OPEN) HuntRearm(g_rh[h], s, bid, ask);   // v18.86 ไม้ของชุดปิดแล้ว → ไล่รอบใหม่
      if(g_rh[h].on && (s == 0 ? bid <= g_rh[h].op : ask >= g_rh[h].op)) {
         ReplayOpen(h, msc, (s == 0) ? bid : ask, bid, ask);
         HuntFilled(g_rh[h], 0);
         g_rh[h].ri = ArraySize(g_rt) - 1;
      }
      if(g_rp_zok[q]) HuntUpdate(g_rh[h], q, s, g_rp_zr[q], bid, ask, t, g_rp_hunt_seq, g_rp_trend);
      bool allowed = base && (q == 0 || b1) && !NearBarEnd(t, q);
      bool bar_ok  = BarRangeOK(g_rp_bhi[q], g_rp_blo[q]);
      if(allowed && !bar_ok && HuntWant(g_rh[h]) && g_rp_blk_bar[q] != g_rp_bar_t[q]) { g_rp_blk_bar[q] = g_rp_bar_t[q]; g_rp_blk_n[q]++; }
      bool top_ok  = (q != 0) || TopNear(s, g_rh[h].eb, twok, twh, twl);   // v1.10 H4 ยอดต้องใกล้ยอดครึ่งวัน
      if(!(allowed && bar_ok && top_ok && HuntWant(g_rh[h]))) { g_rh[h].on = false; continue; }   // v18.82 ซ้อนไม้ได้
      double p = ND(HuntStopPx(g_rh[h], s)), sl = ND(HuntSLPx(g_rh[h], s)), tp = 0.0;   // SL สำรอง (เพดาน)
      if(!HuntStopValid(s, p, sl, bid, ask, stops)) continue;
      if(g_rh[h].on && !HuntNeedMove(g_rh[h], s, p, sl, tp, msc)) continue;
      g_rh[h].on = true; g_rh[h].op = p; g_rh[h].osl = sl; g_rh[h].otp = tp; g_rh[h].next_mod = msc + (long)InpStopModSec * 1000;
   }
   g_rp_bid = bid; g_rp_ask = ask; g_rp_msc = msc;
   g_rp_have = true;
   g_rp_ticks++;
}

string ReplayReasonName(int r) {
   switch(r) {
      case RX_SL:       return "SL";
      case RX_BREAK:    return "ก่อนตลาดพัก";
      case RX_WEEK:     return "ปิดสัปดาห์";
      case RX_SHIELD:   return "โล่";
      case RX_GIVEBACK: return "ตัดเสียกำไร";
      case RX_TP:       return "TP";
      case RX_ZEXIT:    return StringFormat("ตัดจบ Z %.1f", InpExitZ);
      case RX_TP2:      return "TP2";
      case RX_TRAIL:    return "ไล่จี้";
   }
   return "ถืออยู่";
}

// ชื่อเหตุออกของไม้ i
string ReplayExitName(int i) {
   return g_rt[i].hf ? StringFormat("ครึ่ง %+.0f / %s", g_rt[i].hf_pnl, ReplayReasonName(g_rt[i].reason)) : ReplayReasonName(g_rt[i].reason); }

string ReplayReasonCode(int r) {
   switch(r) {
      case RX_SL:       return "SL";
      case RX_BREAK:    return "BREAK";
      case RX_WEEK:     return "WEEKCLOSE";
      case RX_SHIELD:   return "SHIELD";
      case RX_ZEXIT:    return "ZEXIT";
      case RX_TP2:      return "TP2";
      case RX_TRAIL:    return "TRAIL";
      case RX_GIVEBACK: return "GIVEBACK";
      case RX_TP:       return "TP";
   }
   return "OPEN";
}

// มาร์กไม้จำลอง: ลูกศรเข้า + เส้นเข้า→ออก ทุกไม้ (ชี้ดูรายละเอียด) + ป้ายข้อความ (S/B#ชุด-ไม้ที่) เฉพาะไม้สุดท้ายของแท่ง (TF ตัดจบ)
//   สีลูกศร / ป้าย = สีของฝั่ง | เส้นเข้า→ออก (ประ) สีตามกำไร / ขาดทุน
void DrawReplayTrade(int i, bool show_text, int cnt, int nopen, double usd_bar) {
   bool     is_sell = (g_rt[i].dir == -1);
   string   tag     = StringFormat("%s%s %s#%d-%d", (g_rt[i].box > 0 ? "BOX-" : ""), TFName(ZTF(g_rt[i].tf)), (is_sell ? "S" : "B"), g_rt[i].hunt, g_rt[i].seq);   // ไม้กล่อง: #วงจร-กลับฝั่งครั้งที่ (0 = ไม้แรก)
   int      r       = g_rt[i].reason;
   datetime t_in    = (datetime)(g_rt[i].msc_in / 1000);
   string   id      = IntegerToString(g_rt[i].msc_in) + "_" + IntegerToString(i);
   int      shift   = iBarShift(_Symbol, InpExit_Timeframe, t_in, false);
   bool     open    = (r == RX_OPEN);
   color    clr     = SideColor(g_rt[i].side);   // สีของฝั่ง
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
   string tip = StringFormat("จำลอง %s %s STOP %.2f lot @ %s → ได้ %s (%s, %s ของแท่ง) | ยอด %s | SL %s | ปิดก่อนตลาดพัก %s | Z_reg ตอนเกี่ยว %+.2f",
                             tag, (is_sell ? "SELL" : "BUY"), g_rt[i].lot, DoubleToString(g_rt[i].p_order, _Digits), DoubleToString(g_rt[i].p_in, _Digits),
                             TimeToString(t_in, TIME_DATE|TIME_SECONDS), BarMinText(t_in), DoubleToString(g_rt[i].peak, _Digits), DoubleToString(g_rt[i].sl0, _Digits),
                             TimeOrNone(g_rt[i].brk_close, TIME_MINUTES|TIME_SECONDS), g_rt[i].zr_in);
   if(g_rt[i].box > 0) tip += StringFormat(" | 📦 กล่อง %d (%s) จุดอ้างอิง %s | %s → SL = Stop อีกฝั่ง", g_rt[i].box, BoxSrcTxt(g_rt[i].bsrc), DoubleToString(g_rt[i].peak, _Digits),
                                           (g_rt[i].bflip == 0 ? "ไม้แรก" : StringFormat("กลับฝั่งครั้งที่ %d", g_rt[i].bflip)));
   else tip += StringFormat(" | Z สูงสุดในแท่ง %.2f%s ที่ %s → SL ที่ Z + %.1f = %s | ไม้เสียของชุดก่อนไม้นี้ %d | แท่งกว้าง %.0f", g_rt[i].rung_z,
                       (g_rt[i].capped ? StringFormat(" ⚠️ SL ติดเพดาน %.0f", InpMaxRisk_Pts) : ""),
                       DoubleToString(g_rt[i].rung_px, _Digits), InpSL_ZAdd, DoubleToString(g_rt[i].sl_rung_px, _Digits), g_rt[i].loss_n, PriceToPts(g_rt[i].bar_rng));
   if(g_rt[i].box == 0 && g_rt[i].tf == 1) tip += StringFormat(" | 📈 เทรนด์ H4 ตอนเริ่มชุด: %s (%s)", TrendTxt(g_rt[i].trd), TrendHuntTxt(g_rt[i].trd));   // v1.08
   tip += HalfMode() ? StringFormat(" | 🎯 TP %s (%.0f จุด)", DoubleToString(g_rt[i].tp_px, _Digits), g_rt[i].tp_pts)
        : g_rt[i].tg   ? StringFormat(" | 🔒 ถึงเป้า %.0f จุด → ล็อก %+.0f + ไล่จี้ 1 SD", g_rt[i].tg_pts, g_rt[i].tg_pts - InpTrail_Pts)
                       : StringFormat(" | 🎯 เป้าตอนเข้า %.0f จุด (ไม่ถึง)", g_rt[i].tp_pts);   // v1.06
   if(g_rt[i].sh) tip += StringFormat(" | 🛡️ โล่ขั้น %d (ขั้นแรก %s)", g_rt[i].shn, TimeToString((datetime)(g_rt[i].sh_msc / 1000), TIME_MINUTES|TIME_SECONDS));
   tip += StringFormat(" | 📉 แท่ง %s ปิดล่าสุด: %s | ตัดเมื่อเสียกำไร > %.0f%%: %s", TFName(ZTF(g_rt[i].tf)),   // v1.09
                       (!g_rt[i].pev ? "ยังไม่มี" : StringFormat("กำไร %+.0f → %s", g_rt[i].pev_pts, (g_rt[i].pev_pts >= InpShieldTrig_Pts - 1e-6 ? "ส่งต่อโล่"
                                                                : g_rt[i].pev_pts >= InpShieldLock_Pts - 1e-6 ? "เปิดระบบตัด" : "ไม่ถึง 1 ขั้นล็อก (คงเดิม)"))),
                       InpGiveback_Pct, (g_rt[i].gb ? "เปิด" : "ปิด"));
   tip += !g_rt[i].zon ? " | ไม่ใช้กฎเส้น Z (เส้นอยู่ฝั่งขาดทุนตอนเข้า)"
        : HalfMode()   ? StringFormat(" | 🎯 เส้น Z (%s): กำไร > %.0f ปิดครึ่ง / ไม่ถึงปิดทั้งไม้", ZExitTxt(g_rt[i].dir), InpHalfMinProfit_Pts)
                       : StringFormat(" | เส้น Z (%s): ไล่จี้ 1 SD", ZExitTxt(g_rt[i].dir));
   if(g_rt[i].tr_d > 0.0) tip += StringFormat(" | 🎯 ไล่จี้ห่างราคาดีที่สุด 1 SD (เริ่มที่%s, ล่าสุด %.0f จุด)", (g_rt[i].tr_src == 1 ? "เป้า" : "เส้น Z"), g_rt[i].tr_d);
   if(g_rt[i].hf)
      tip += StringFormat(" | ✂️ ปิดครึ่งแรก %.2f lot %s @ %s (%+.0f จุด) → โล่ +%.0f, TP2 %s", g_rt[i].hf_lot, TimeToString((datetime)(g_rt[i].hf_msc / 1000), TIME_MINUTES|TIME_SECONDS),
                          DoubleToString(g_rt[i].hf_px, _Digits), g_rt[i].hf_pnl, InpHalfLock_Pts, TP2Txt(g_rt[i].dir, g_rt[i].zr_in));
   if(!open)
      tip += StringFormat("\nออก %s @ %s (%s) | %+.0f จุด | $%+.2f | ถือ %s | กำไรต่ำสุด %+.0f / สูงสุด %+.0f / เฉลี่ย %+.0f",
                          ReplayExitName(i), DoubleToString(g_rt[i].p_out, _Digits), TimeToString((datetime)(g_rt[i].msc_out / 1000), TIME_DATE|TIME_SECONDS),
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
      string bar_s = StringFormat(" (แท่งนี้ %d ไม้ รวม $%+.2f%s)", cnt, usd_bar, (nopen > 0 ? StringFormat(" ถืออยู่ %d", nopen) : ""));
      string text  = open ? StringFormat("%s %.2f | %s | ถืออยู่%s%s   ", tag, g_rt[i].lot, BarMinText(t_in), mfe_s, bar_s)
                          : StringFormat("%s %.2f | %s | %s %+.0f ($%+.2f)%s%s   ", tag, g_rt[i].lot, BarMinText(t_in), ReplayExitName(i), g_rt[i].pnl, g_rt[i].usd, mfe_s, bar_s);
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
   int  i  = 0;
   while(i < n) {   // ไม้เรียงตามเวลาเข้า → ไม้ของแท่งเดียวกันอยู่ติดกัน
      long   bar = (g_rt[i].msc_in / 1000) / tf;
      int    j   = i, cnt = 0, nop = 0, last = -1;
      double ub  = 0.0;
      bool   fin = true;
      while(j < n && (g_rt[j].msc_in / 1000) / tf == bar) {
         if(!g_rt[j].drawn_final) fin = false;
         cnt++; last = j;
         if(g_rt[j].reason == RX_OPEN) nop++; else ub += g_rt[j].usd;
         j++;
      }
      if(!fin) for(int k = i; k < j; k++) DrawReplayTrade(k, k == last, cnt, nop, ub);
      i = j;
   }
}

// สถิติ: ผลรวม / แยกระบบ H4 / H1 / โล่ - ตัดเสียกำไร - TP / แยกฝั่ง / สถิติชุดล่า
string ReplayStats() {
   int    n = 0, w = 0, c_sl = 0, c_bk = 0, c_wk = 0, c_sh = 0, c_zx = 0, c_shn = 0, c_tp = 0, c_hf = 0, hf_tp = 0, hf_sh = 0, hf_bk = 0, hf_wk = 0, streak = 0, max_streak = 0, op = 0, sn0 = 0, sn1 = 0;
   double hf_pts = 0.0, zx_pts = 0.0, sh_pts = 0.0, bk_pts = 0.0, sl_pts = 0.0, usd = 0.0, peak = 0.0, dd = 0.0, su0 = 0.0, su1 = 0.0;
   int    hsz = g_rp_hunt_seq + 1;
   int    hn[], hl[];
   double hu[], hz[];
   ArrayResize(hn, hsz); ArrayResize(hu, hsz); ArrayResize(hl, hsz); ArrayResize(hz, hsz);
   ArrayInitialize(hn, 0); ArrayInitialize(hu, 0.0); ArrayInitialize(hl, 0); ArrayInitialize(hz, 0.0);
   int    wz_n = 0, cp_n = 0, cp_w = 0;
   int    c_tr = 0, c_gb = 0, c_tpx = 0, sh_max = 0;               // ไล่จี้ / v1.02 ตัดเสียกำไร / TP / ขั้นโล่สูงสุด
   double tr_pts = 0.0, tr_usd = 0.0, gb_pts = 0.0, gb_usd = 0.0, tpx_usd = 0.0, tp_sum = 0.0, shx_usd = 0.0;
   int    c_tg = 0;                                               // v1.06 ถึงเป้า
   double tg_sum = 0.0, tg_ex = 0.0, tg_usd = 0.0;
   int    fn[2], fw[2], fsl[2], ftr[2], fsh[2], ftp[2];            // v1.01 แยก H4 / H1
   double fu[2], fpk[2], fdd[2];
   ArrayInitialize(fn, 0); ArrayInitialize(fw, 0); ArrayInitialize(fsl, 0); ArrayInitialize(ftr, 0); ArrayInitialize(fsh, 0); ArrayInitialize(ftp, 0);
   ArrayInitialize(fu, 0.0); ArrayInitialize(fpk, 0.0); ArrayInitialize(fdd, 0.0);
   double cp_usd = 0.0;
   double wz_sum = 0.0;
   int    bn[3], bw[3];                                            // v1.03 ไม้กล่อง แยกที่มา (v1.07 + ชนโล่ขั้นแรก)
   double bu[3];
   ArrayInitialize(bn, 0); ArrayInitialize(bw, 0); ArrayInitialize(bu, 0.0);
   for(int i = 0; i < ArraySize(g_rt); i++) {
      if(g_rt[i].reason == RX_OPEN) { op++; continue; }
      if(!RDone(g_rt[i].reason)) continue;
      n++; usd += g_rt[i].usd;
      if(g_rt[i].usd > 0.0) { w++; streak = 0; }
      else if(++streak > max_streak) max_streak = streak;
      if(usd > peak) peak = usd;
      if(usd - peak < dd) dd = usd - peak;
      if(g_rt[i].side == 0) { sn0++; su0 += g_rt[i].usd; } else { sn1++; su1 += g_rt[i].usd; }
      if(g_rt[i].shn > sh_max) sh_max = g_rt[i].shn;
      tp_sum += g_rt[i].tp_pts;
      if(g_rt[i].tg) { c_tg++; tg_sum += g_rt[i].tg_pts; tg_ex += g_rt[i].pnl - g_rt[i].tg_pts; tg_usd += g_rt[i].usd; }   // v1.06
      if(g_rt[i].box > 0) {   // v1.03 ไม้กล่อง → บรรทัดกล่อง (ไม่นับในระบบ H4 / H1 / ชุดล่า)
         int b = MathMax(0, MathMin(2, g_rt[i].bsrc - 1));
         bn[b]++; bu[b] += g_rt[i].usd; if(g_rt[i].usd > 0.0) bw[b]++;
      } else {
         int q = g_rt[i].tf;
         fn[q]++; fu[q] += g_rt[i].usd; if(g_rt[i].usd > 0.0) fw[q]++;
         if(fu[q] > fpk[q]) fpk[q] = fu[q];
         if(fu[q] - fpk[q] < fdd[q]) fdd[q] = fu[q] - fpk[q];
         if(g_rt[i].reason == RX_SL) fsl[q]++; else if(g_rt[i].reason == RX_TRAIL) ftr[q]++; else if(g_rt[i].reason == RX_SHIELD) fsh[q]++; else if(g_rt[i].reason == RX_TP) ftp[q]++;
         int h = g_rt[i].hunt;
         if(h >= 0 && h < hsz) {
            hn[h]++; hu[h] += g_rt[i].usd;
            if(g_rt[i].pnl < 0.0) hl[h]++;
            if(g_rt[i].rung_z > hz[h]) hz[h] = g_rt[i].rung_z;
         }
         if(g_rt[i].pnl > 0.0) { wz_n++; wz_sum += g_rt[i].rung_z; }
      }
      if(g_rt[i].sh) c_shn++;
      if(g_rt[i].capped) { cp_n++; cp_usd += g_rt[i].usd; if(g_rt[i].pnl > 0.0) cp_w++; }
      switch(g_rt[i].reason) {
         case RX_SL:       c_sl++; sl_pts += g_rt[i].pnl; break;
         case RX_BREAK:    c_bk++; bk_pts += g_rt[i].pnl; break;
         case RX_WEEK:     c_wk++; break;
         case RX_SHIELD:   c_sh++; sh_pts += g_rt[i].pnl; shx_usd += g_rt[i].usd; break;
         case RX_ZEXIT: c_zx++; zx_pts += g_rt[i].pnl; break;
         case RX_TP2:   c_tp++; break;
         case RX_TRAIL: c_tr++; tr_pts += g_rt[i].pnl; tr_usd += g_rt[i].usd; break;
         case RX_GIVEBACK: c_gb++; gb_pts += g_rt[i].pnl; gb_usd += g_rt[i].usd; break;
         case RX_TP:    c_tpx++; tpx_usd += g_rt[i].usd; break;
      }
      if(g_rt[i].hf) {   // v18.90 ปิดครึ่งแรก → ครึ่งหลังออกด้วยอะไร
         c_hf++; hf_pts += g_rt[i].hf_pnl;
         if(g_rt[i].reason == RX_TP2) hf_tp++; else if(g_rt[i].reason == RX_SHIELD) hf_sh++; else if(g_rt[i].reason == RX_BREAK) hf_bk++; else if(g_rt[i].reason == RX_WEEK) hf_wk++;
      }
   }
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
   string s = StringFormat("\n   REG %d ไม้ | ชนะ %.0f%% | กำไรสุทธิ $%+.2f | DD $%.2f | ออก: SL %d / โล่ %d / ตัดเสียกำไร %d / TP %d / ไล่จี้ %d / ตัดจบ Z %d / TP2 %d / ก่อนตลาดพัก %d / ปิดสัปดาห์ %d | ถืออยู่ %d",
                           n, (n > 0 ? 100.0 * w / n : 0.0), usd, dd, c_sl, c_sh, c_gb, c_tpx, c_tr, c_zx, c_tp, c_bk, c_wk, op);
   for(int q = 0; q < 2; q++)   // v1.01 แยกระบบ
      s += StringFormat("\n      %s: %d ไม้ | ชนะ %.0f%% | $%+.2f | DD $%.2f | SL %d / โล่ %d / TP %d / ไล่จี้ %d", TFName(ZTF(q)), fn[q], (fn[q] > 0 ? 100.0 * fw[q] / fn[q] : 0.0), fu[q], fdd[q], fsl[q], fsh[q], ftp[q], ftr[q]);
   s += StringFormat("\n      🛡️ โล่ %d ไม้ (ขั้นสูงสุด %d) ชนโล่ %d ไม้ $%+.2f | 📉 ตัดเสียกำไร %d ไม้ $%+.2f เฉลี่ย %+.0f จุด | %s | ไล่จี้ออก %d ไม้ $%+.2f",
                     c_shn, sh_max, c_sh, shx_usd, c_gb, gb_usd, (c_gb > 0 ? gb_pts / c_gb : 0.0), (HalfMode() ? StringFormat("🎯 TP %d ไม้ $%+.2f (ระยะ TP เฉลี่ย %.0f จุด)", c_tpx, tpx_usd, (n > 0 ? tp_sum / n : 0.0))
                                 : StringFormat("🎯 ถึงเป้า %d ไม้ $%+.2f (เป้าเฉลี่ย %.0f จุด, ได้เกินเป้าเฉลี่ย %+.0f จุด)", c_tg, tg_usd, (c_tg > 0 ? tg_sum / c_tg : 0.0), (c_tg > 0 ? tg_ex / c_tg : 0.0))),
                     c_tr, tr_usd);
   if(BoxOn() || bn[0] + bn[1] + bn[2] > 0) {   // v1.04 กล่อง 2 ฝั่ง แยกที่มา (v1.07 + ชนโล่ขั้นแรก)
      s += "\n      📦 กล่อง:";
      for(int b = 0; b < 3; b++) {
         int ne = g_rp_bx_prot[b] + g_rp_bx_nf[b] + g_rp_bx_oth[b];   // วงจรที่จบแล้ว
         s += StringFormat("%s %s %d วงจร · กลับฝั่ง เฉลี่ย %.1f สูงสุด %d · ได้โล่ (ยกเลิก) %d (เฉลี่ย %.0f นาที) ไม่ถูกเกี่ยว %d อื่น %d · %d ไม้ ชนะ %.0f%% $%+.2f",
                           (b == 0 ? "" : " |"), BoxSrcTxt(b + 1), g_rp_bx_cyc[b], (ne > 0 ? (double)g_rp_bx_flip[b] / ne : 0.0), g_rp_bx_fmax[b],
                           g_rp_bx_prot[b], (g_rp_bx_prot[b] > 0 ? g_rp_bx_ctm[b] / g_rp_bx_prot[b] : 0.0), g_rp_bx_nf[b], g_rp_bx_oth[b],
                           bn[b], (bn[b] > 0 ? 100.0 * bw[b] / bn[b] : 0.0), bu[b]);
      }
      int nb = g_rp_bx_busy[0] + g_rp_bx_busy[1] + g_rp_bx_busy[2], nx = g_rp_bx_xp[0] + g_rp_bx_xp[1] + g_rp_bx_xp[2];
      if(nb + nx > 0) s += StringFormat(" | ไม่เปิด: มีกล่องอยู่ %d / มีไม้โล่ %d", nb, nx);
   }
   if(HalfMode() || c_hf > 0)
      s += StringFormat("\n      ✂️ ปิดครึ่งที่เส้น Z %d ไม้ (ครึ่งแรกเฉลี่ย %+.0f จุด) → ครึ่งหลัง: TP2 %d / โล่ %d / ก่อนตลาดพัก %d / ปิดสัปดาห์ %d",
                        c_hf, (c_hf > 0 ? hf_pts / c_hf : 0.0), hf_tp, hf_sh, hf_bk, hf_wk);
   s += StringFormat("\n      SELL %d ไม้ $%+.2f | BUY %d ไม้ $%+.2f | เฉลี่ย (จุด): SL %+.0f / ตัดจบ Z %+.0f / ก่อนตลาดพัก %+.0f",
                     sn0, su0, sn1, su1, (c_sl > 0 ? sl_pts / c_sl : 0.0), (c_zx > 0 ? zx_pts / c_zx : 0.0), (c_bk > 0 ? bk_pts / c_bk : 0.0));
   s += StringFormat("\n      ชุดล่าที่มีไม้ %d ชุด (สุทธิ ≥ 0: %d = %.0f%%) | ไม้ต่อชุด เฉลี่ย %.1f สูงสุด %d | เสียติดกันสูงสุด %d ไม้ | ชุดแย่สุด $%+.2f%s",
                     hc, hrec, (hc > 0 ? 100.0 * hrec / hc : 0.0), (hc > 0 ? (double)n / hc : 0.0), hmax, max_streak, hworst,
                     ((InpHuntMaxLoss_Pts > 0.0 || InpHuntMaxLosses > 0) ? StringFormat(" | หยุดชุด %d ครั้ง", g_rp_halts) : ""));
   s += StringFormat("\n      ชุดล่า: ไม้เสียต่อชุด เฉลี่ย %.1f สูงสุด %d | Z สูงสุดในแท่งตอนเกี่ยว (สูงสุดต่อชุด) เฉลี่ย %.2f สูงสุด %.2f | ไม้กำไร %d ไม้ Z สูงสุดในแท่งเฉลี่ย %.2f | SL ติดเพดาน %d ไม้ ชนะ %d สุทธิ $%+.2f",
                     (hc > 0 ? (double)lsum / hc : 0.0), lmax, (hc > 0 ? zsum / hc : 0.0), zmax, wz_n, (wz_n > 0 ? wz_sum / wz_n : 0.0), cp_n, cp_w, cp_usd);
   return s;
}

// สรุป Tick Replay
string ReplayStatsText() {
   if(!InpShowReplay) return "";
   string s = StringFormat("🧪 Replay %d วัน: %s", InpReplayDays, g_rp_status) + ReplayStats();
   if(InpMinBarRange_Pts > 0.0) s += StringFormat("\n   กรองแท่งเล็ก (< %.0f จุด): งดวาง Stop %s %d / %s %d แท่ง (ขณะมีชุดล่ารอ Stop)", InpMinBarRange_Pts,
                                                  TFName(ZTF(0)), g_rp_blk_n[0], TFName(ZTF(1)), g_rp_blk_n[1]);
   if(g_rp_skip_n > 0) s += StringFormat("\n   ⚠️ ข้ามช่วงที่ดึง tick ไม่ได้ %d ช่วง (ล่าสุด %s)", g_rp_skip_n, g_rp_skip_txt);
   if(InpReplayCSV && g_rp_csv_rows >= 0) s += StringFormat("\n   📄 CSV: MQL5\\Files\\%s (%d ไม้)", ReplayCSVName(), g_rp_csv_rows);
   return s;
}

string ReplayCSVName() { return "7LCEA_H4_Replay_" + _Symbol + ".csv"; }

// เขียนไม้จำลองที่ปิดแล้ว — เขียนใหม่ทั้งไฟล์เมื่อมีไม้ปิดเพิ่ม
void ReplayWriteCSV(int done) {
   string fn = ReplayCSVName();
   int h = FileOpen(fn, FILE_WRITE | FILE_TXT | FILE_ANSI);
   if(h == INVALID_HANDLE) { PrintFormat("⚠️ เขียนไฟล์ %s ไม่สำเร็จ (error %d)", fn, GetLastError()); return; }
   FileWriteString(h, "tf,hunt_id,seq,side,time_in,stop_price,peak,price_in,lot,sl_init,sl_init_pts,tp_pts,shield_time,zreg_in,zmax_bar,bar_ext_px,sl_z_px,loss_count,sl_capped,bar_range_pts," +
                      "time_out,exit,hold_sec,pnl_pts,usd,profit_min_pts,profit_max_pts,profit_avg_pts,profit_max_sec,shield_step,z_out,bar_close_pts," +
                      "hunt_start_px,swing20_px,reg_mid_in,h1_zreg_in,h1_slope_pts,tf_slope_pts,sd_reg_pts,half_time,half_pnl_pts\r\n");   // v1.02 41 คอลัมน์ (+ tp_pts, prot → shield_time / shield_step / bar_close_pts)
   for(int i = 0; i < ArraySize(g_rt); i++) {
      if(!RDone(g_rt[i].reason)) continue;
      bool   bx = (g_rt[i].box > 0);   // v1.03 ไม้กล่อง: tf = BOX-H4 / BOX-H1, hunt_id = วงจร, seq = กลับฝั่งครั้งที่ (0 = ไม้แรก, v1.04), คอลัมน์ของชุดล่า = "-"
      string ln = StringFormat("%s,%d,%d,%s,%s,%s,%s,%s,%.2f,%s,%.0f,%.0f,%s,%.3f,",
                               (bx ? "BOX-" : "") + TFName(ZTF(g_rt[i].tf)), g_rt[i].hunt, g_rt[i].seq, (g_rt[i].dir == -1 ? "SELL" : "BUY"),
                               TimeToString((datetime)(g_rt[i].msc_in / 1000), TIME_DATE|TIME_SECONDS), DoubleToString(g_rt[i].p_order, _Digits),
                               DoubleToString(g_rt[i].peak, _Digits), DoubleToString(g_rt[i].p_in, _Digits), g_rt[i].lot,
                               DoubleToString(g_rt[i].sl0, _Digits), PriceToPts(MathAbs(g_rt[i].sl0 - g_rt[i].p_in)), g_rt[i].tp_pts,
                               (g_rt[i].sh ? TimeToString((datetime)(g_rt[i].sh_msc / 1000), TIME_DATE|TIME_SECONDS) : "-"), g_rt[i].zr_in);
      ln += StringFormat("%s,%s,%s,%s,%s,%.0f,", (bx ? "-" : DoubleToString(g_rt[i].rung_z, 2)), (bx ? "-" : DoubleToString(g_rt[i].rung_px, _Digits)),
                         (bx ? "-" : DoubleToString(g_rt[i].sl_rung_px, _Digits)), (bx ? "-" : IntegerToString(g_rt[i].loss_n)), (bx ? "-" : (g_rt[i].capped ? "1" : "0")), PriceToPts(g_rt[i].bar_rng));
      ln += StringFormat("%s,%s,%d,%.0f,%.2f,%.0f,%.0f,%.0f,%d,%d,%s,%s,",
                         TimeToString((datetime)(g_rt[i].msc_out / 1000), TIME_DATE|TIME_SECONDS), ReplayReasonCode(g_rt[i].reason),
                         (int)((g_rt[i].msc_out - g_rt[i].msc_in) / 1000), g_rt[i].pnl, g_rt[i].usd,
                         PriceToPts(g_rt[i].mae), PriceToPts(g_rt[i].mfe), ProfitAvgPts(i), (int)((g_rt[i].mfe_msc - g_rt[i].msc_in) / 1000),
                         g_rt[i].shn, DoubleToString(g_rt[i].z_out, 2), (g_rt[i].pev ? DoubleToString(g_rt[i].pev_pts, 0) : "-"));
      // v18.71-72: คอลัมน์วิเคราะห์ (ช่องว่าง = ไม่มีข้อมูล)
      ln += StringFormat("%s,%s,%s,%s,%s,%.1f,%.0f,%s,%s\r\n",
                         (bx ? "-" : DoubleToString(g_rt[i].spx, _Digits)), (bx ? "-" : g_rt[i].swing > 0.0 ? DoubleToString(g_rt[i].swing, _Digits) : ""), DoubleToString(g_rt[i].mid, _Digits),
                         (g_rt[i].h1ok ? DoubleToString(g_rt[i].h1z, 3) : ""), (g_rt[i].h1ok ? DoubleToString(PriceToPts(g_rt[i].h1s), 1) : ""),
                         PriceToPts(g_rt[i].slope), PriceToPts(g_rt[i].sig),
                         (g_rt[i].hf ? TimeToString((datetime)(g_rt[i].hf_msc / 1000), TIME_DATE|TIME_SECONDS) : "-"), (g_rt[i].hf ? DoubleToString(g_rt[i].hf_pnl, 0) : "-"));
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
   if(g_rp_caught) ReplayTimeEvents(now_msc);   // เวลาผ่านไปโดยไม่มี tick (ปิดก่อนตลาดพัก / ปิดสัปดาห์)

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
// 🟦 แถบช่วงเวลา H1: แท่ง M15 ที่ราคาทำให้ Z_reg ของแท่ง H1 ถึง ±InpH1BandZ (แสดงผลอย่างเดียว ไม่กระทบการเทรด) — v18.71 เอา Z_SMA ออก
//====================================================================
string g_h1b_sig = "";   // ลายเซ็นของแถบชุดล่าสุด (เปลี่ยน = วาดใหม่)
string g_h1b_now = "";   // สถานะชั่วโมงปัจจุบัน (Dashboard)
int    g_h1b_n   = 0;    // จำนวนแถบ

// ทุก 1 วินาที: แต่ละแท่ง M15 → Z_reg ของแท่ง H1 ที่ครอบอยู่ (ย้อน InpZ_Period แท่ง H1) ที่ High / Low ของแท่ง M15 → แท่งที่ถึงเกณฑ์ → รวมแท่งติดกัน (ทิศเดียวกัน) เป็นแถบ
void UpdateH1Bands() {
   string pre = OBJ_PREFIX + "H1B_";
   if(!g_draw || !InpShowH1Band) {
      if(g_h1b_sig != "") { ObjectsDeleteAll(0, pre); g_h1b_sig = ""; g_h1b_n = 0; g_h1b_now = ""; }
      return;
   }
   int             n   = InpZ_Period;
   ENUM_TIMEFRAMES stf = (PeriodSeconds(InpZ_Timeframe) <= 3600) ? InpZ_Timeframe : PERIOD_M15;   // แท่งย่อย (M15) ต้องไม่ใหญ่กว่า H1
   long            sec = PeriodSeconds(stf);
   MqlRates        r[], m[];
   int got = CopyRates(_Symbol, PERIOD_H1, 0, InpH1BandDays * 24 + n + 5, r);
   int gm  = CopyRates(_Symbol, stf, 0, (int)(InpH1BandDays * DAY_SEC / sec) + 8, m);
   if(got < n + 1 || gm < 1) return;   // ประวัติยังไม่พร้อม → ลองใหม่รอบหน้า
   double c[];
   ArrayResize(c, got);
   for(int i = 0; i < got; i++) c[i] = r[i].close;
   int      dir[], hj[];
   double   zrx[];
   ArrayResize(dir, gm); ArrayResize(hj, gm); ArrayResize(zrx, gm);
   datetime from = m[gm - 1].time - (datetime)((long)InpH1BandDays * DAY_SEC);
   double   pmin = DBL_MAX, pmax = 0.0;
   int      j    = 0;
   for(int k = 0; k < gm; k++) {
      dir[k] = 0; hj[k] = -1; zrx[k] = 0.0;
      while(j + 1 < got && r[j + 1].time <= m[k].time) j++;   // แท่ง H1 ที่ครอบแท่ง M15 นี้
      if(m[k].time < from || r[j].time > m[k].time || m[k].time >= r[j].time + 3600 || j < n - 1) continue;
      hj[k] = j;
      if(m[k].low  < pmin) pmin = m[k].low;
      if(m[k].high > pmax) pmax = m[k].high;
      double rh, rl, slp;
      if(!ZForBarPrice(c, j, m[k].high, rh, slp) || !ZForBarPrice(c, j, m[k].low, rl, slp)) continue;
      bool hu = (rh >= InpH1BandZ), hd = (rl <= -InpH1BandZ);
      if(!hu && !hd) continue;
      bool up = hu && (!hd || rh >= -rl);   // ถึงทั้งสองทิศในแท่งเดียว → ทิศที่ Z ไกลกว่า
      dir[k]  = up ? 1 : -1;
      zrx[k]  = up ? rh : rl;
   }
   int last = gm - 1;
   g_h1b_now = (dir[last] == 0) ? "ไม่ถึงเกณฑ์"
             : StringFormat("%s (R %+.2f)", (dir[last] > 0 ? "▲" : "▼"), zrx[last]);
   // รวมแท่ง M15 ติดกัน (เวลาต่อกัน + ทิศเดียวกัน, ข้ามชั่วโมงได้)
   int      bs[], be[];
   double   bzr[], bpx[];
   string   sig = "";
   int      nb  = 0;
   int      k   = 0;
   while(k < gm) {
      if(dir[k] == 0) { k++; continue; }
      int    e  = k, d = dir[k];
      double zr = zrx[k], px = (d > 0) ? m[k].high : m[k].low;
      while(e + 1 < gm && dir[e + 1] == d && (long)m[e + 1].time == (long)m[e].time + sec) {
         e++;
         if(d * zrx[e] > d * zr) zr = zrx[e];
         if(d > 0 ? (m[e].high > px) : (m[e].low < px)) px = (d > 0) ? m[e].high : m[e].low;
      }
      ArrayResize(bs, nb + 1); ArrayResize(be, nb + 1); ArrayResize(bzr, nb + 1); ArrayResize(bpx, nb + 1);
      bs[nb] = k; be[nb] = e; bzr[nb] = zr; bpx[nb] = px;
      sig += StringFormat("%I64d-%I64d-%d-%.2f-%s;", (long)m[k].time, (long)m[e].time, d, zr, DoubleToString(px, _Digits));
      nb++;
      k = e + 1;
   }
   if(sig == g_h1b_sig) return;
   g_h1b_sig = sig;
   g_h1b_n   = nb;
   double plo = pmin * 0.5, phi = pmax * 1.5;   // เต็มความสูงกราฟ (ช่วงราคากว้างกว่าที่ใช้จริงมาก)
   double off = PtsToPrice(InpBarZOffset_Pts) * 2.0;
   string keep = "|";
   for(int b = 0; b < nb; b++) {
      int      k0 = bs[b], k1 = be[b], d = dir[k0];
      datetime t0 = m[k0].time, t1 = (datetime)((long)m[k1].time + sec);
      string   id = IntegerToString((long)t0) + "_" + IntegerToString(d);
      string   nr = pre + "R" + id, nt = pre + "T" + id;
      string   lv = "";   // ราคาเกณฑ์ของแต่ละชั่วโมงในแถบ (คงที่ทั้งชั่วโมง)
      int      hp = -1, hc = 0;
      for(int q = k0; q <= k1 && hc < 4; q++) {
         int jh = hj[q];
         if(jh == hp || jh < n) continue;
         hp = jh; hc++;
         double cc[];
         ArrayResize(cc, n);
         for(int i = 0; i < n; i++) cc[i] = c[jh - n + i];
         ZCache zc;
         double pr = 0.0;
         if(!BuildZCache(cc, zc)) continue;
         bool okr = LevelPrice(zc, (d > 0 ? 0 : 1), InpH1BandZ, pr);
         lv += StringFormat("\nเกณฑ์ชั่วโมง %s: Z_reg %s %s", TimeToString(r[jh].time, TIME_MINUTES), (d > 0 ? "≥" : "≤"), (okr ? DoubleToString(pr, _Digits) : "-"));
      }
      string   tip = StringFormat("H1 %s%.1f (%s) | %s – %s (%d แท่ง %s) | Z_reg สุด %+.2f", (d > 0 ? "Z ≥ +" : "Z ≤ −"), InpH1BandZ,
                                  (d > 0 ? "ยอดเขา" : "ก้นเหว"),
                                  TimeToString(t0, TIME_DATE|TIME_MINUTES), TimeToString(t1, TIME_MINUTES), k1 - k0 + 1, StringSubstr(EnumToString(stf), 7), bzr[b]) + lv;
      if(ObjectFind(0, nr) < 0) {
         ObjectCreate(0, nr, OBJ_RECTANGLE, 0, t0, plo, t1, phi);
         ObjectSetInteger(0, nr, OBJPROP_BACK, true);
         ObjectSetInteger(0, nr, OBJPROP_FILL, true);
         ObjectSetInteger(0, nr, OBJPROP_SELECTABLE, false);
         ObjectSetInteger(0, nr, OBJPROP_HIDDEN, true);
      }
      ObjectMove(0, nr, 0, t0, plo);
      ObjectMove(0, nr, 1, t1, phi);
      ObjectSetInteger(0, nr, OBJPROP_COLOR, InpClrH1Reg);
      ObjectSetString(0, nr, OBJPROP_TOOLTIP, tip);
      double py = (d > 0) ? bpx[b] + off : bpx[b] - off;
      if(ObjectFind(0, nt) < 0) {
         ObjectCreate(0, nt, OBJ_TEXT, 0, t0, py);
         ObjectSetString(0, nt, OBJPROP_FONT, "Arial");
         ObjectSetInteger(0, nt, OBJPROP_FONTSIZE, 7);
         ObjectSetInteger(0, nt, OBJPROP_SELECTABLE, false);
         ObjectSetInteger(0, nt, OBJPROP_HIDDEN, true);
      }
      ObjectMove(0, nt, 0, t0, py);
      ObjectSetInteger(0, nt, OBJPROP_ANCHOR, (d > 0) ? ANCHOR_LEFT_LOWER : ANCHOR_LEFT_UPPER);
      ObjectSetInteger(0, nt, OBJPROP_COLOR, InpClrH1Text);
      ObjectSetString(0, nt, OBJPROP_TEXT, StringFormat("H1 %s R%+.1f", (d > 0 ? "▲" : "▼"), bzr[b]));
      ObjectSetString(0, nt, OBJPROP_TOOLTIP, tip);
      keep += nr + "|" + nt + "|";
   }
   for(int i = ObjectsTotal(0, -1, -1) - 1; i >= 0; i--) {   // ลบแถบที่ไม่อยู่ในชุดล่าสุด (เลื่อนออกนอกช่วงย้อนหลัง / เปลี่ยนทิศ)
      string o = ObjectName(0, i, -1, -1);
      if(StringFind(o, pre) == 0 && StringFind(keep, "|" + o + "|") < 0) ObjectDelete(0, o);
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
   if(!g_zv[0].valid) {
      if(ObjectFind(0, LABEL_LIVE_Z) >= 0) ObjectDelete(0, LABEL_LIVE_Z);
      g_live_z_text = "";
      return;
   }
   string text = StringFormat("R %+.2f | FR %+.1f | %s %s ▶", g_zv[0].z, g_zv[0].fr, TFName(InpZ2_Timeframe), (g_zv[1].valid ? StringFormat("%+.2f", g_zv[1].z) : "-"));   // v1.01 + Z H1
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
   ObjectSetInteger(0, LABEL_LIVE_Z, OBJPROP_COLOR, LiveZColor(g_zv[0].z));
   ObjectSetString(0,  LABEL_LIVE_Z, OBJPROP_TOOLTIP,
                   StringFormat("%s Z_reg %+.3f (กลาง %s, σ %.0f จุด) | FR %+.2f | %s Z_reg %s", TFName(InpZ_Timeframe), g_zv[0].z, DoubleToString(g_zv[0].center, _Digits), PriceToPts(g_zv[0].sigma), g_zv[0].fr,
                                TFName(InpZ2_Timeframe), (g_zv[1].valid ? StringFormat("%+.3f (กลาง %s)", g_zv[1].z, DoubleToString(g_zv[1].center, _Digits)) : "-")));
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
                               ArraySize(g_rt), ArraySize(g_zl_names), g_lbl_ver, g_zv[0].hi, g_zv[0].lo);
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
      double hi = (live && g_zv[0].hi > 0.0) ? g_zv[0].hi : zb[q2].high;
      double lo = (live && g_zv[0].lo > 0.0) ? g_zv[0].lo : zb[q2].low;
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
   int    s    = HS(h), q = HK(h);
   double twh = 0.0, twl = 0.0;
   bool   twok = (q == 0) && TopHiLoLive(SymbolInfoDouble(_Symbol, SYMBOL_BID), twh, twl);   // v1.10 ยอดครึ่งวัน (H4)
   string side = TFName(ZTF(q)) + ((s == 0) ? " ↑ SELL (ยอดเขา)" : " ↓ BUY (ก้นเหว)");
   if(!g_h[h].active && q == 1 && !TrendAllows(g_trend, s)) return StringFormat("%s : งด (สวนเทรนด์ H4 %s)", side, TrendTxt(g_trend));   // v1.08
   if(!g_h[h].active) return StringFormat("%s : รอ Z_reg %s %s%.1f", side, TFName(ZTF(q)), (s == 0 ? "≥ +" : "≤ −"), HStartZ(q));
   string st = StringFormat("%s : ล่าอยู่ ชุด %d (เริ่ม %s) | ยอดรอบนี้ %s | ยอดชุด %s", side, g_h[h].id, TimeToString(g_h[h].start, TIME_MINUTES),
                            DoubleToString(g_h[h].e, _Digits), DoubleToString(g_h[h].top, _Digits));
   st += StringFormat(" | ไม้ชุดนี้ %d เสีย %d%s", g_h[h].fills, g_h[h].losses, (InpHuntMaxLosses > 0 ? StringFormat(" / %d", InpHuntMaxLosses) : ""));
   st += StringFormat(" | สุทธิชุด %+.0f", PriceToPts(g_h[h].net));
   if(g_h[h].halt) return st + StringFormat(" | ⛔ หยุดชุด: เสีย %d ไม้ / ขาดทุนสะสม %.0f จุด (รอจบชุด Z_reg ≤ %.1f)", g_h[h].losses, PriceToPts(MathMax(0.0, -g_h[h].net)), HEndZ(q));
   if(g_h[h].tk != 0)      st += StringFormat(" | 📌 Stop %s SL สำรอง %s", DoubleToString(g_h[h].op, _Digits), DoubleToString(g_h[h].osl, _Digits));
   else if(!g_h[h].armed)  st += StringFormat(" | ⏳ ถือไม้ #%I64u ของชุดนี้ → ไล่ Stop รอบใหม่เมื่อไม้ปิด", g_h[h].pos);
   else if(q == 0 && !TopNear(s, g_h[h].eb, twok, twh, twl))   // v1.10
                           st += StringFormat(" | ⏳ รอทำยอดใหม่ %d ชม.: ยอดรอบนี้ %s ต้อง %s %s (%s %s %s %.0f)", InpTopHours, DoubleToString(g_h[h].eb, _Digits), (s == 0 ? "≥" : "≤"),
                                             DoubleToString(s == 0 ? twh - PtsToPrice(InpStopDist_Pts) : twl + PtsToPrice(InpStopDist_Pts), _Digits),
                                             (s == 0 ? "สูงสุด" : "ต่ำสุด"), DoubleToString(s == 0 ? twh : twl, _Digits), (s == 0 ? "−" : "+"), InpStopDist_Pts);
   else                    st += " | รอวาง Stop " + DoubleToString(HuntStopPx(g_h[h], s), _Digits) + " (ติดสเปรด / เวลา / ใกล้ตลาดพัก / แท่งเล็ก / วินาทีท้ายแท่ง / ราคาเลยจุด Stop)";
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
         if(g_pm[k].shn > 0) st += StringFormat(" | 🛡️ โล่ขั้น %d", g_pm[k].shn);   // v1.02
         if(g_pm[k].gb) st += StringFormat(" | 📉 ตัดถ้ากำไร < %+.0f", PriceToPts(g_pm[k].mfe) * (1.0 - InpGiveback_Pct / 100.0));   // v1.09
         if(g_pm[k].hf) st += " | ✂️ ปิดครึ่งแล้ว | TP2 " + (g_pm[k].zin_ok ? TP2Txt(is_buy ? 1 : -1, g_pm[k].zin) : "ไม่มี");
         else if(g_pm[k].td > 0.0) st += StringFormat(" | 🎯 ไล่จี้ห่างราคาดีที่สุด 1 SD = %.0f จุด", g_pm[k].td);   // v1.06
         else if(g_pm[k].zon) st += HalfMode() ? StringFormat(" | 🎯 เส้น Z (%s): กำไร > %.0f ปิดครึ่ง / ไม่ถึงปิดทั้งไม้", ZExitTxt(is_buy ? 1 : -1), InpHalfMinProfit_Pts)
                                               : StringFormat(" | เส้น Z (%s): ไล่จี้ 1 SD", ZExitTxt(is_buy ? 1 : -1));
         if(!HalfMode()) st += g_pm[k].tg ? StringFormat(" | 🔒 ถึงเป้า %.0f → ล็อก %+.0f", g_pm[k].tgp, g_pm[k].tgp - InpTrail_Pts) : StringFormat(" | 🎯 เป้า %.0f", TPDistPts());   // v1.06
         if(!g_pm[k].hf && MathAbs(PositionGetDouble(POSITION_VOLUME) - TradeLot()) > 1e-9) st += " ⚠️ Lot ไม่ตรงโหมด";
         break;
      }
      out += StringFormat("\n  #%I64u %s %s %.2f @ %s | กำไร %+.0f จุด | SL %s%s | ถือ %s%s", ticket, PositionGetString(POSITION_COMMENT),
                          (is_buy ? "BUY" : "SELL"), PositionGetDouble(POSITION_VOLUME), DoubleToString(open, _Digits), prof,
                          DoubleToString(PositionGetDouble(POSITION_SL), _Digits), (PositionGetDouble(POSITION_TP) > 0.0 ? " | TP " + DoubleToString(PositionGetDouble(POSITION_TP), _Digits) : ""), FormatDuration((long)(now - opened)), st);
   }
   return out;
}

// v1.03 บรรทัดกล่อง (Dashboard, เฉพาะตอนกล่องทำงาน)
string BoxLine() {
   string s = StringFormat("📦 กล่อง %d (%s, %s) อ้างอิง %s : BUY STOP %s %s / SELL STOP %s %s | กลับฝั่ง %d (ยกเลิกเมื่อได้โล่)", g_box.id, BoxSrcTxt(g_box.src), TFName(ZTF(g_box.tf)),
                           DoubleToString(g_box.mid, _Digits), DoubleToString(g_box.bp, _Digits), BoxStTxt(g_box.st[1]), DoubleToString(g_box.sp, _Digits), BoxStTxt(g_box.st[0]),
                           BoxFlips(g_box));
   if(g_box.nfill == 0) s += " | ไม้แรกหมดเวลา " + TimeToString(BoxExpiry(g_box), TIME_MINUTES|TIME_SECONDS);
   return s + " | งดล่า";
}

void UpdateDashboard(int ts, datetime now) {
   if(!g_draw || !InpShowDashboard) return;
   double bid = SymbolInfoDouble(_Symbol, SYMBOL_BID), ask = SymbolInfoDouble(_Symbol, SYMBOL_ASK);
   int pc[];
   CountPositions(pc);
   string msg = StringFormat("=== 📊 7-Lines Counter EA H4 v1.10 (Z2.5) — REG (Z_reg) — ชุดล่า H4 (Magic %I64d: เริ่ม Z ≥ %.1f / จบ ≤ %.1f, ยอดใกล้ยอดครึ่งวัน) + %s (Magic %I64d: เริ่ม Z ≥ %.1f / จบ ≤ %.1f, เฉพาะฝั่งตามเทรนด์ H4) | แท่ง ≥ %.0f | งด Stop %d วิท้ายแท่ง | Stop ห่างยอด %.0f | SL หลังเกี่ยว = Z สูงสุดในแท่ง + %.1f (SELL + สเปด, เพดาน %s) | ชุดละ 1 ไม้ ปิดแล้วไล่ใหม่ | โหมด %s | โล่ขั้นบันได: ทุกกำไร %.0f → SL ราคาเข้า +%.0f ต่อขั้น | %s | %s | แตะเส้น Z (Z %.1f) ตามโหมด | ปิดก่อนตลาดพัก: %s / ปิดทุกไม้ %d นาทีก่อนปิดสัปดาห์ | หยุดชุด: เสีย %s ไม้ / ขาดทุนสะสม %s) ===\n",
                             InpMagic, InpHuntStartZ, InpHuntEndZ, TFName(InpZ2_Timeframe), InpMagic2, InpHunt2StartZ, InpHunt2EndZ,
                             InpMinBarRange_Pts, InpNoStopBarEnd_Sec, InpStopDist_Pts, InpSL_ZAdd, (InpMaxRisk_Pts > 0.0 ? DoubleToString(InpMaxRisk_Pts, 0) : "ไม่จำกัด"), LotModeTxt(),
                             InpShieldTrig_Pts, InpShieldLock_Pts,
                             (HalfMode() ? StringFormat("TP = max(%.0f, ขาดทุนสุทธิวันนี้)", InpTPMin_Pts) : StringFormat("เป้า = max(%.0f, ขาดทุนสุทธิวันนี้) → ล็อก เป้า − %.0f + ไล่จี้ 1 SD", InpTPMin_Pts, InpTrail_Pts)),
                             (BoxOn() ? StringFormat("กล่อง ±%.0f ตรึงจุดอ้างอิง ชน SL = กลับฝั่ง จนไม้กล่องได้โล่ (ไม้ล่าชน SL ข้ามแท่ง / ตัดเสียกำไร / ชนโล่ขั้นแรก, Magic %I64d)", InpBoxDist_Pts, InpBoxMagic) : "ปิดกล่อง"), InpExitZ, (InpCloseBeforeBreak_Sec < 0 ? "ไม่ปิด (ถือข้ามคืน)" : StringFormat("%d วิก่อนพัก", InpCloseBeforeBreak_Sec)), InpCloseBeforeClose_Min,
                             (InpHuntMaxLosses > 0 ? IntegerToString(InpHuntMaxLosses) : "ไม่จำกัด"),
                             (InpHuntMaxLoss_Pts > 0.0 ? DoubleToString(InpHuntMaxLoss_Pts, 0) : "ไม่จำกัด"));
   for(int q = 0; q < 2; q++) {   // v1.01 Z + แท่งปัจจุบัน ของ H4 / H1 (บรรทัดละ TF)
      msg += g_zv[q].valid ? StringFormat("Z (%s, %d) : Z_reg %+.2f (กลาง %s, σ %.0f จุด%s)", TFName(ZTF(q)), InpZ_Period, g_zv[q].z,
                                          DoubleToString(g_zv[q].center, _Digits), PriceToPts(g_zv[q].sigma), (g_zv[q].sfl ? " พื้น" : ""))
                           : StringFormat("Z (%s) : รอข้อมูลแท่งเทียน...", TFName(ZTF(q)));
      if(InpMinBarRange_Pts > 0.0)
         msg += StringFormat(" | แท่ง %s นี้ กว้าง %.0f / %.0f จุด %s", TFName(ZTF(q)), (g_zv[q].hi > 0.0 && g_zv[q].lo > 0.0 ? PriceToPts(g_zv[q].hi - g_zv[q].lo) : 0.0),
                             InpMinBarRange_Pts, (BarRangeOK(g_zv[q].hi, g_zv[q].lo) ? "✅ วาง Stop ได้" : "⛔ งดวาง Stop (แท่งเล็ก)"));
      msg += "\n";
   }
   for(int h = 0; h < 4; h++) msg += HuntLine(h) + "\n";
   if(g_box.active) msg += BoxLine() + "\n";   // v1.03 แสดงเฉพาะตอนกล่องทำงาน
   msg += StringFormat("ไม้ที่ถือ : SELL %d / BUY %d | 🎯 %s %.0f จุด (ขาดทุนสุทธิวันนี้ %.0f) | สเปรด %.0f / %.0f จุด%s\n", pc[0], pc[1], (HalfMode() ? "TP ไม้ใหม่" : "เป้า"), TPDistPts(), DayLossPts(), PriceToPts(ask - bid), InpMaxSpread_Pts,
                       (g_spread_blk ? " ⛔ สเปรดกว้าง: ลบ Stop ชั่วคราว (ยอดยังจดต่อ)" : ""));
   if(InpShowH1Band) msg += StringFormat("แถบ H1 (|Z| ≥ %.1f, %d วัน, บีบเป็นแท่ง %s) : %d แถบ | แท่งนี้ %s\n", InpH1BandZ, InpH1BandDays,
                                         StringSubstr(EnumToString(PeriodSeconds(InpZ_Timeframe) <= 3600 ? InpZ_Timeframe : PERIOD_M15), 7), g_h1b_n, (g_h1b_now == "" ? "รอข้อมูล H1" : g_h1b_now));
   msg += "เวลาตลาด : " + TimeStateText(ts, now);
   datetime be = BreakCloseAt(now);
   if(be > now) msg += StringFormat(" | ตลาดพักถัดไป %s (อีก %s) → %sไม่มี Stop ตั้งแต่ %d วิก่อนพัก", TimeToString(be, TIME_DATE|TIME_MINUTES),
                                    FormatDuration((long)(be - now)), (InpCloseBeforeBreak_Sec < 0 ? "" : "ปิดทุกไม้ + "), (int)MathMax(InpCloseBeforeBreak_Sec, 60));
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
   if(InpMidLineBars < 1 || InpMidLineBars > 5000) { Print("❌ InpMidLineBars ต้องอยู่ระหว่าง 1-5000"); return(INIT_PARAMETERS_INCORRECT); }
   if(InpReplayDays < 1 || InpReplayDays > 180) { Print("❌ InpReplayDays ต้องอยู่ระหว่าง 1-180"); return(INIT_PARAMETERS_INCORRECT); }
   if(InpH1BandDays < 1 || InpH1BandDays > 120 || InpH1BandZ <= 0.0) { Print("❌ แถบ H1: ย้อนหลัง 1-120 วัน, เกณฑ์ Z > 0"); return(INIT_PARAMETERS_INCORRECT); }
   if(InpHuntStartZ <= 0.0 || InpHuntEndZ >= InpHuntStartZ || InpSL_ZAdd <= 0.0 || InpStopDist_Pts <= 0.0 || InpLot <= 0.0 ||
      InpStopModStep_Pts < 0.0 || InpStopModSec < 0 || InpHuntMaxLosses < 0) {
      Print("❌ ต้องเป็น: เริ่มล่า Z > 0, จบชุด Z < เริ่มล่า Z, SL เหนือ Z สูงสุด > 0, ระยะ Stop > 0, Lot > 0, ระยะ / เวลาขยับ Stop ≥ 0, หยุดชุดเมื่อเสียครบ ≥ 0 ไม้");
      return(INIT_PARAMETERS_INCORRECT);
   }
   if(InpHunt2StartZ <= 0.0 || InpHunt2EndZ >= InpHunt2StartZ || InpExitZ >= InpHunt2EndZ || InpMagic2 == InpMagic || PeriodSeconds(InpZ2_Timeframe) <= 0 || InpTrendMin_Pts < 0.0) {
      Print("❌ v1.01 ชุดล่า H1: เริ่มล่า Z > 0, จบชุด Z < เริ่มล่า Z และ > Z ตัดจบ, Magic H1 ต้องไม่ซ้ำ Magic H4, v1.08 ขั้นต่ำเทรนด์ H4 ≥ 0");
      return(INIT_PARAMETERS_INCORRECT);
   }
   if(InpTopHours < 0 || InpTopHours > 72) { Print("❌ v1.10 InpTopHours ต้องอยู่ระหว่าง 0-72"); return(INIT_PARAMETERS_INCORRECT); }
   if(InpMaxRisk_Pts < 100.0 || InpMinBarRange_Pts < 0.0 || InpNoStopBarEnd_Sec < 0) {
      Print("❌ เพดาน SL ต้อง ≥ 100 จุด (v18.86 ใช้เป็น SL สำรองของ Stop) | ขนาดแท่งขั้นต่ำ ≥ 0 | งด Stop ท้ายแท่ง ≥ 0 วินาที");
      return(INIT_PARAMETERS_INCORRECT);
   }
   if(InpShieldTrig_Pts <= 0.0 || InpShieldLock_Pts < 0.0 || InpShieldLock_Pts >= InpShieldTrig_Pts || InpGiveback_Pct <= 0.0 || InpGiveback_Pct >= 100.0 || InpTPMin_Pts <= 0.0 ||
      InpExitZ < -1.0 || InpExitZ >= InpHuntEndZ || InpHalfLock_Pts < 0.0 || InpHalfLock_Pts >= InpHalfMinProfit_Pts || InpCloseBeforeBreak_Sec < -1 || PeriodSeconds(InpExit_Timeframe) <= 0 || PeriodSeconds(InpExit_Timeframe) > (int)DAY_SEC) {
      Print("❌ จัดการกำไร: ขั้นโล่ > 0, โล่ต่อขั้น ≥ 0 และน้อยกว่าขั้นโล่, เสียกำไรมากกว่า 0 และน้อยกว่า 100%, TP ขั้นต่ำ > 0, Z ตัดจบ −1.0 ถึงน้อยกว่า Z จบชุด, โล่หลังปิดครึ่ง ≥ 0 และน้อยกว่ากำไรที่ปิดครึ่ง, วินาทีก่อนตลาดพัก ≥ −1 (−1 = ไม่ปิด), TF จัดกลุ่มป้ายไม่เกิน D1");
      return(INIT_PARAMETERS_INCORRECT);
   }
   if(InpBoxDist_Pts <= 0.0 || InpBoxLife_Min < 0 || InpBoxMagic == InpMagic || InpBoxMagic == InpMagic2) {
      Print("❌ กล่อง: ระยะ Stop > 0 จุด, อายุไม้แรก ≥ 0 นาที (0 = ปิดกล่อง), Magic กล่องต้องไม่ซ้ำ H4 / H1");
      return(INIT_PARAMETERS_INCORRECT);
   }
   if(InpTrail_Pts <= 0.0 || InpTrail_Pts >= InpTPMin_Pts || InpTrail_Sec < 1) {
      Print("❌ ไล่จี้ SL: ระยะล็อกใต้เป้า > 0 และ < เป้าขั้นต่ำ, ดึงทุก ≥ 1 วินาที");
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
   for(int k = 0; k < 2; k++) { g_zv[k].zc.ok = false; g_zv[k].bt = 0; g_zv[k].ready = false; g_zv[k].valid = false; g_zv[k].z = 0.0; g_zv[k].hi = 0.0; g_zv[k].lo = 0.0; g_zv[k].fr = 0.0; }
   g_blk_valid = false;
   g_dl_dirty  = true;   // v1.02 คิดขาดทุนสุทธิของวันใหม่
   g_spread_blk = false; g_ext_pause = false; g_del_retry = 0; g_last_tick_msc = 0; g_tick_local = 0; g_heavy_ms = 0;
   g_hunt_seq = 0;
   HuntRestore();
   ArrayResize(g_pm, 0);
   ArrayResize(g_zl_names, 0); ArrayResize(g_zl_times, 0); g_barz_bar = 0; g_lbl_ver = 0; g_lay_sig = ""; g_ml_bar = 0;
   g_last_comment = ""; g_live_z_text = ""; g_live_z_y = -1; g_last_status = "เริ่มทำงาน";
   g_trend = TR_NA; g_tr_bar = 0; g_tr_a = 0.0; g_tr_b = 0.0; g_tr_c = 0.0;   // v1.08
   g_tw_bar = 0; g_tw_ok = false;   // v1.10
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
   // 1. งานเทรดทุก 200 ms (แม้ไม่มี Tick): ปิดก่อนตลาดปิดสัปดาห์ / จัดการกำไร + ปิดก่อนตลาดพัก / ยอด + ซิงก์ Stop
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
   UpdateMidLines();
   UpdateH1Bands();
   ReplayStep();
   DrawHunt();
   DrawTrend();   // v1.08
   LayoutLabels();
   if(bid > 0.0) UpdateLiveZLabel(bid);
   UpdateDashboard(ts, now);
   ChartRedraw(0);
}

void OnChartEvent(const int id, const long &lparam, const double &dparam, const string &sparam) {
   if(id != CHARTEVENT_CHART_CHANGE || !g_draw) return;
   LayoutLabels();
   DrawTrend();   // v1.08 ความกว้างกราฟเปลี่ยน → จัดกลางใหม่
   double bid = SymbolInfoDouble(_Symbol, SYMBOL_BID);
   if(bid > 0.0) { g_live_z_y = -1; UpdateLiveZLabel(bid); ChartRedraw(0); }
}

// ดีลเปิดของ EA → Stop ของชุดล่าถูกเกี่ยว (ถือไม้นี้ + ตั้ง SL ตาม Z, v18.86)
void OnTradeTransaction(const MqlTradeTransaction &trans, const MqlTradeRequest &request, const MqlTradeResult &result) {
   if(trans.type != TRADE_TRANSACTION_DEAL_ADD || trans.deal == 0 || !HistoryDealSelect(trans.deal)) return;
   long mg = HistoryDealGetInteger(trans.deal, DEAL_MAGIC);
   if(!OurMagic(mg) || HistoryDealGetString(trans.deal, DEAL_SYMBOL) != _Symbol) return;
   long den = HistoryDealGetInteger(trans.deal, DEAL_ENTRY);
   if(den == DEAL_ENTRY_OUT || den == DEAL_ENTRY_OUT_BY) { g_dl_dirty = true; return; }   // v1.02 ดีลปิด → คิดขาดทุนสุทธิของวันใหม่
   if(den != DEAL_ENTRY_IN) return;
   int   s   = (HistoryDealGetInteger(trans.deal, DEAL_TYPE) == DEAL_TYPE_SELL) ? 0 : 1;
   int   h   = MagicTF(mg) * 2 + s;   // v1.01 ระบบจาก Magic
   ulong ord = (ulong)HistoryDealGetInteger(trans.deal, DEAL_ORDER);
   if(mg == InpBoxMagic) {   // v1.03 Stop ของกล่องถูกเกี่ยว (SL = Stop อีกฝั่ง / TP ตั้งใน ManagePositions)
      if(g_box.active && ord != 0 && g_box.tk[s] == ord) BoxFillLive(s, ord, HistoryDealGetDouble(trans.deal, DEAL_PRICE));
      return;
   }
   if(ord == 0 || (ord != g_h[h].tk && ord != g_h[h].gone)) return;
   g_last_status = FillMsg(g_h[h], h) + " @ " + DoubleToString(HistoryDealGetDouble(trans.deal, DEAL_PRICE), _Digits);
   Print(g_last_status);
   HuntFilled(g_h[h], ord);
   ZslAdd(ord, h);
}
//+------------------------------------------------------------------+

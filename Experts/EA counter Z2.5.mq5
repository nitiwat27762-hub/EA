//+------------------------------------------------------------------+
//|                                       Seven_Lines_Counter_EA.mq5 |
//|      Z Rung-Ladder Stop EA for XAUUSD (v18.78, Z2.5, REG only)   |
//+------------------------------------------------------------------+
//
// 🎯 นิยามระบบ (EA counter Z2.5 v18.78 = Counter EA v18.66 + ไม้ขยายเวลาแบบใหม่ของ Seven_Lines v18.70 + เส้น REG บนกราฟ + FR | v18.71: ระบบเดียว REG — เอาระบบ SMA ออกทั้งหมด + CSV เพิ่มคอลัมน์วิเคราะห์ | v18.72: กรองระยะโยน < 4.5σ | v18.73: กรองเทรนด์ REG | v18.74: เอากรองเทรนด์ / ระยะโยนออกทั้งหมด | v18.75: กล่อง 2 ฝั่ง | v18.76: กล่องรับไม้ต่อจากชุดล่าที่ชน SL | v18.77: อายุกล่องอิงแท่ง M15 | v18.78: กันไม้ซ้อน + Lot ตามงบ + ไม้ขยายเวลาไล่ 1σ / TP 5× ขาดทุนในแท่ง / แบ่งครึ่ง (เอาออกด้วย Z 1.5 ออก))
//    Stop ขั้นบันไดทุก 0.1 Z_reg ไล่หลังยอด 500, SL = ขั้นถัดไป (เพดาน 10,000 จาก Stop) + กรองแท่ง ≥ 3,000, ตัดจบไม้ 60 นาทีหลังเข้า
//    ไม้ขยายเวลาเมื่อกำไร > 10,000: โล่ +3,000 ดึง +1,000 ทุกแท่งปิด + ไล่ 1σ จากกำไรสูงสุด | TP = 5 × ขาดทุนในแท่ง | lot > 0.02 แบ่งครึ่ง
//    Magic ค่าเริ่มต้น 880200 (ไม่ชนกับ Seven_Lines_Counter_EA) ประวัติทุกเวอร์ชันอยู่ใน README.md
// 📏 หน่วย "จุด" ทุก input = จุดของราคาทศนิยม 3 ตำแหน่ง (0.001) → 1,000 จุด = 1.000 $ (โบรก 2 ตำแหน่ง แปลงให้อัตโนมัติ)
//  ล่ายอดเขา / ก้นเหวเมื่อ Z สุดขั้ว: ทุกขั้น Z วาง Stop สวนกลับ → ยอดยังไปต่อ = ชน SL ที่ขั้นถัดไป (นับไม้เสีย)
//  แล้วขั้นถัดไปวาง Stop ใหม่ วนจนกว่าจะเจอยอดจริง (Stop ถูกเกี่ยวแล้วราคาไม่กลับไปถึงขั้นถัดไป)
//
// 📐 Z-Score (TF ของ Z, 20 แท่ง, รวมแท่งปัจจุบันที่ราคา Bid)
//  • Z_reg = (ราคา − เส้นถดถอยเชิงเส้น) / max(StdDev รอบเส้นถดถอย, 0.5 × StdDev ของส่วนต่างราคาต่อแท่ง)
//  • FR (Z_float REG, v18.69) = (ราคาเปิดแท่ง − เส้นถดถอยตอนเปิดแท่ง) ÷ ตัวหาร Z_reg = Z_reg ณ ราคาเปิด — แสดงผลอย่างเดียว (ป้ายบนแท่ง / ป้าย Z สด)
//
// 🔀 ระบบเดียว: REG (v18.71 เอาระบบ SMA ออก) — เริ่ม / ขั้นบันได / จบชุด ดู Z_reg | Magic = InpMagic | คอมเมนต์ "R-"
//  • ชุดล่าฝั่งบน + ฝั่งล่าง (2 ชุด, Stop รอพร้อมกันได้สูงสุด 2 ใบ) | สีบนกราฟแยกตามฝั่ง (ลูกศร / ป้ายไม้ / เส้นยอด-Stop-SL)
//
// 🪜 ชุดล่าขั้นบันได (แยกฝั่ง: บน = SELL ที่ยอดเขา / ล่าง = BUY ที่ก้นเหว)
//  • เริ่มชุด: Z_reg (ทิศของฝั่ง) ≥ 2.5 = ขั้นแรก (Z 2.5)
//  • ขั้นบันได: Z 2.5 / 2.6 / 2.7 / … (ทุก 0.1) — Bid แตะขั้นใหม่ (Z_reg) = ขั้นทำงาน
//    - ขั้นต้องห่างกันอย่างน้อย 500 จุด (0.1 Z ได้น้อยกว่านี้ → ใช้ 500)
//    - ขั้นใหม่ต้องเป็นยอดใหม่ของชุด: Bid เลยยอดสูงสุด (ฝั่งล่าง = ต่ำสุด) ตั้งแต่เริ่มชุด ทุกแท่ง → Stop ใหม่สูงกว่า Stop เดิมเสมอ
//    - ราคาของขั้นถัดไปคำนวณตอนแตะขั้นแล้วล็อกไว้ (ขึ้นแท่งใหม่ไม่ขยับ) | ราคาเลยราคาที่ล็อกไว้ = นับเป็นขั้นถัดไปด้วย
//    - นับขั้นเป็นค่า Z: ขั้นที่ใช้แล้วไม่ใช้ซ้ำ ขั้นถัดไปต้องสูงกว่าขั้นสูงสุดที่เคยแตะในชุดเสมอ
//  • ในขั้น: Sell Stop = Bid สูงสุดตั้งแต่แตะขั้น − 500 (ไล่ตามยอดใหม่ภายในขั้น) | SL = ราคาขั้นถัดไป + 100 | ไม่มี TP
//    - Buy กลับด้าน: Buy Stop = Ask ต่ำสุดตั้งแต่แตะขั้น + 500 | SL = ราคาขั้นถัดไป − 100
//    - เพดาน SL (v18.50, v18.61 = 10,000): SL ห่างราคา Stop ไม่เกิน 10,000 จุด (ขั้นถัดไปไกลกว่านั้น → SL = Stop ± 10,000 เลื่อนตาม Stop ขณะรอ, เข้าแล้วคงที่)
//      ชน SL ที่เพดานก่อนราคาถึงขั้นถัดไป → ขั้นนั้นใช้แล้ว รอขั้น Z ถัดไปจริง
//    - Stop เลื่อนเมื่อยอดเลื่อน ≥ 50 จุด ไม่ถี่กว่า 1 ครั้ง / วินาที
//  • ขั้นละไม่เกิน 1 ไม้: ถูกเกี่ยวแล้วรอขั้นถัดไป | ถึงขั้นถัดไปโดย Stop ยังไม่ถูกเกี่ยว = ย้าย Stop ขึ้นขั้นใหม่ (ไม่นับเป็นไม้เสีย)
//  • กันไม้ซ้อน (v18.78): ฝั่งไหนยังถือไม้ของชุดล่า (ทุกชุด ไม่นับไม้กล่อง) → ฝั่งนั้นไม่วาง Stop (ใบที่ค้างถูกลบ) จนกว่าไม้นั้นปิด
//    ขั้น / ยอดในขั้นยังนับต่อ → ไม้เดิมปิดแล้วขั้นยังไม่ถูกเกี่ยว = วาง Stop ต่อทันที (ยอดในขั้น ∓ 500)
//  • ไม้ปิดขาดทุน (ชน SL หรือตัดจบตามเวลาแล้วขาดทุน) = นับไม้เสียของชุด | หยุดชุดเมื่อเสียครบ N ไม้ / ขาดทุนสะสม ≥ X (0 = ไม่จำกัด)
//  • จบชุดล่า: Z_reg กลับมา ≤ 2.0 (v18.61, เดิม 1.0) → ลบ Stop ที่รอ + ล้างขั้น / ไม้เสีย (ไม้ที่ถืออยู่ถือต่อจนชน SL / ครบเวลา)
//  • Lot ตามงบ (v18.78): floor(Balance / 100 $) × 0.01 (ขั้นต่ำ 0.01) คิดตอนวาง Stop ใบใหม่ (ใบที่รออยู่ไม่เปลี่ยน) | สเปรดเกิน 400 → ลบ Stop ชั่วคราว (ยอดยังจดต่อ, วางคืนเมื่อสเปรด ≤ 80%)
//  • ช่วงห้ามเข้าหลังตลาดเปิด / ก่อนตลาดปิดสัปดาห์ / 60 วินาทีก่อนตลาดพัก (รายวัน) / ระหว่างตลาดพัก → ไม่มี Stop
//  • กรองแท่ง (v18.30): แท่ง M15 ที่กำลังวิ่งกว้าง (High − Low) < 3,000 จุด (v18.61, เดิม 10,000) → งดวาง Stop (ขั้น / ยอดยังนับต่อ) ถึงเกณฑ์แล้วผ่านทั้งแท่ง
//  • งดวาง Stop 2 วินาทีสุดท้ายของแท่ง M15 (v18.50)
//  • v18.72-74: ไม่มีกรองระยะโยน / กรองเทรนด์ (v18.72 ใช้ระยะโยน < 4.5σ, v18.73 ใช้ทิศเส้น REG — Replay 180 วัน ช่วงข้อมูลที่ไม่เคยใช้ยังขาดทุนทั้งคู่ → v18.74 เอาออก)
//
// ⏱️ ตัดจบไม้ตามเวลา (ทุกไม้ กำไรหรือขาดทุน, ไม่มี TP) + ไม้ขยายเวลา (v18.67 = กติกาเดียวกับ Seven_Lines_Counter_EA v18.70)
//  • v18.61: ปิดเมื่อถือครบ 60 นาทีนับจากเวลาเข้า เช่น เข้า 10:07:20 → ปิด 11:07:20
//  • ตลาดพัก (รายวัน, หาจาก Session ของโบรก) มาก่อนเวลานั้น → ปิด 60 วินาทีก่อนตลาดพัก
//  • ไม้ขยายเวลา: ระหว่างถือ กำไร > 10,000 จุด (ทันที, ราคาปิดจริง SELL = Ask / BUY = Bid) → โล่ (SL) = ราคาเข้า + 3,000 จุด + ยกเลิกเวลาตัดจบ 60 นาที
//    - ทุกครั้งที่แท่ง M15 ปิด ดึงโล่ +1,000 จุด (ครั้งแรกเมื่อแท่งที่สร้างโล่ปิด) | โล่ใหม่เลยราคาปัจจุบัน / ราคาย้อนถึงโล่ก่อนย้าย SL สำเร็จ → ปิดไม้ทันที (นับเป็นชนโล่)
//    - โล่ไล่ 1σ (v18.78): โล่ = ราคาดีสุดตั้งแต่เข้า − σ (ตัวหาร Z_reg สด) เมื่อล็อกกำไรได้มากกว่าโล่ตามแท่ง | โล่ขยับเข้าหากำไรอย่างเดียว ครั้งละ ≥ 50 จุด
//    - TP (v18.78) = ราคาเข้า ± 5 × ขาดทุนรวม (จุด) ของไม้ทุกไม้ของ EA ที่ปิดในแท่ง M15 ที่ไม้นี้เข้า (นับถึงตอนเริ่มขยายเวลา)
//      ขาดทุน 0 / TP ไม่เลยราคาปัจจุบัน → ไม่มี TP (ออกด้วยโล่)
//    - แบ่งครึ่ง (v18.78): lot > 0.02 → ตอนเริ่มขยายเวลาปิดส่วนน้อย (ปัดลงครึ่ง เช่น 0.03 → ปิด 0.01 ถือ 0.02) ส่วนที่เหลือถือต่อด้วยโล่ / TP
//    - v18.78 เอาการออกด้วย Z (กลับมา 1.5) ออก → ออกด้วยโล่ / TP / ก่อนตลาดพัก 60 วินาที / ก่อนตลาดปิดสัปดาห์ เท่านั้น
//    - ระหว่างมีไม้ขยายเวลา: งดล่าทั้ง 2 ฝั่ง (ลบ Stop ที่รอ + จบชุดล่า) จนกว่าไม้นั้นปิด แล้วเริ่มชุดใหม่ตามกติกาปกติ
//    - รีสตาร์ท EA: SL อยู่ฝั่งกำไร = ไม้ขยายเวลา (โล่ = SL เดิม, ดึงโล่เมื่อแท่งปัจจุบันปิด + ไล่ 1σ, TP เดิม, ไม่แบ่งครึ่งซ้ำ)
//  • ปิดทุกไม้ + ลบออเดอร์ 30 นาทีก่อนตลาดปิดสัปดาห์ (เหมือนเดิม)
//
// 📦 กล่อง 2 ฝั่ง (v18.75, v18.76 = รับไม้ต่อจากชุดล่า): ชุดล่าสวนผิดทางจนชน SL → ไม้ถัดไปส่งให้กล่องทำงานแทน
//  • เตรียมกล่อง: ทุกครั้งที่แท่ง M15 ปิด ไม้ของชุดล่าที่ยังถืออยู่ (ไม่ใช่ไม้ขยายเวลา) = เตรียมกล่องไว้ที่ราคา SL ของไม้นั้น
//    - ไม้นั้นชน SL → เปิดกล่อง: จุดกลาง = ราคา SL นั้น | Buy Stop = กลาง + 2,000 / Sell Stop = กลาง − 2,000 | SL = ราคา Stop ของอีกฝั่ง (ห่าง 4,000)
//    - ไม้นั้นปิดแบบอื่น (ครบเวลา / ก่อนตลาดพัก / ปิดสัปดาห์) หรือกลายเป็นไม้ขยายเวลา → ยกเลิกการเตรียม
//    - หลายไม้ถูกเตรียมพร้อมกัน → ไม้ไหนชน SL ก่อนได้กล่อง | ทีละ 1 กล่อง (มีกล่องทำงานอยู่ → ไม้ที่ชน SL ไม่เปิดกล่องใหม่)
//    - ไม้ที่เข้าและปิดภายในแท่งเดียวกัน (ไม่ได้ถือข้ามแท่งปิด) = ไม่เตรียมกล่อง | ไม่ใช้เงื่อนไข |Z| ของแท่งปิด (v18.75) แล้ว
//  • อายุกล่อง (v18.77) อิงเวลาแท่ง M15 ไม่จับเวลาเอง: ไม่มีฝั่งไหนถูกเกี่ยวจนแท่ง M15 ที่เปิดกล่องปิด → ลบทั้ง 2 ใบ กล่องจบ
//    เช่น เปิดกล่อง 10:07 → ลบตอน 10:15 | เปิด 10:14:50 → เหลือ 10 วินาที
//  • ฝั่งแรกถูกเกี่ยว → Stop อีกฝั่งคาไว้ (= จุด SL ของไม้แรก → ชน SL แล้วกลับฝั่งทันที)
//    - ไม้แรกปิดแบบไม่ชน SL (ครบเวลา / ก่อนตลาดพัก / ปิดสัปดาห์) หรือกลายเป็นไม้ขยายเวลา → ลบ Stop อีกฝั่ง
//  • ไม้ของกล่องใช้กติกาตัดจบ 60 นาที + ไม้ขยายเวลาเหมือนไม้ล่า | Lot เดียวกับชุดล่า | Magic = InpMagic + 1 (880201) | คอมเมนต์ "BOX<เลขกล่อง>-S / B"
//  • ระหว่างกล่องทำงาน (มี Stop รอ / ไม้ของกล่องถืออยู่) → งดล่าทั้ง 2 ฝั่ง (ลบ Stop ที่รอ + จบชุดล่า) | กล่องจบ → กลับมาล่า (ไม้ขยายเวลาที่ค้างยังงดล่าตามเดิม)
//  • ตัวกรอง: สเปรด / ตลาดพัก / 60 นาทีหลังเปิด-ก่อนปิดสัปดาห์ / ระยะขั้นต่ำของโบรก (ไม่ใช้กรองแท่ง ≥ 3,000 และ 2 วิท้ายแท่ง)
//    - ติดตัวกรองตอนเปิดกล่อง → รอวางด้วยจุดกลางเดิม (ภายในแท่งเดิม) | ราคาเลยจุด Stop ก่อนวาง → ยกเลิกกล่อง | ยังไม่มีฝั่งไหนถูกเกี่ยวแล้วเข้าช่วงห้ามเวลา → ลบ
//  • รีสตาร์ท EA: สถานะกล่อง / การเตรียมไม่ได้เก็บ → Stop ของกล่องที่ค้างถูกลบ (ไม้ที่ถือ ถือต่อด้วยกติกาตัดจบ / ขยายเวลา, เตรียมใหม่เมื่อแท่งถัดไปปิด)
//  • Tick Replay จำลองด้วย (สรุปแยกบรรทัด "กล่อง") แต่ไม่บันทึกลง CSV
//
//  • ป้ายไม้จำลองบนกราฟ: ข้อความเฉพาะไม้สุดท้ายของแท่ง M15 นั้น + สรุป (แท่งนี้ N ไม้ รวม $x) | ลูกศร / เส้นของทุกไม้ยังอยู่ (ชี้ดูรายละเอียด)
//
// 🟦 แถบช่วงเวลา H1 (v18.60, แสดงผลอย่างเดียว): ช่วงที่ราคาทำให้ Z_reg ของ H1 (20 แท่ง H1) ถึง ±2.5
//  • v18.63: บีบเหลือเฉพาะแท่ง M15 ที่ High (Z+) / Low (Z−) ถึงเกณฑ์ (ราคาเกณฑ์ของชั่วโมงคงที่ทั้งชั่วโมง) เช่น แตะ 20:32 → แถบ 20:30–20:45
//  • สีน้ำเงินเข้ม (ปรับได้) | ป้าย ▲ / ▼ + Z_reg สูงสุด | แท่ง M15 ติดกัน ทิศเดียวกัน = แถบเดียว (ข้ามชั่วโมงได้) | ย้อนหลัง 30 วัน | แท่งปัจจุบันอัปเดตสด
//
// 📈 เส้น REG บนกราฟ (v18.68, แสดงผลอย่างเดียว): ค่าของเส้นถดถอยเชิงเส้น 20 แท่งที่แท่งนั้น (Linear Regression Curve, TF ของ Z) — แสดงได้ทุก TF ของกราฟ
//  • อดีต: แต่ละแท่งปิดใช้ 20 แท่งที่จบที่แท่งนั้น (ค่าคงที่ ไม่วาดใหม่ย้อนหลัง) ต่อเป็นเส้น | ปัจจุบัน: จุดของแท่งที่กำลังวิ่งขยับตาม Bid สด
//  • ย้อนหลัง 500 แท่ง (ปรับได้ 1-5,000) | สีฟ้า (ปรับได้) | เปิด / ปิดได้
//
// 🧪 Tick Replay: จำลองระบบเดียวกันจาก tick จริงย้อนหลัง → สถิติชุดล่า / ไม้ต่อชุด / เสียติดกันสูงสุด + CSV
//  • v18.78: ทุนจำลอง (InpReplayStartBal, 0 = Balance บัญชี) ทบตามไม้ที่ปิด → Lot ตามงบ | CSV: lot = lot ตอนเข้า, pnl_pts = จุดเฉลี่ยถ่วง lot (รวมส่วนที่แบ่งปิด), usd = จริง
//  • v18.71-72: CSV คอลัมน์วิเคราะห์ท้ายตาราง (จุดเริ่มชุด / พื้นของการโยน / เส้น REG / Z H1 / ความชัน / σ) — v18.72 ลบคอลัมน์ที่ไม่ได้ผลออก, v18.74 ลบ throw_sd (คิดย้อนหลังได้จาก peak / swing20_px / sd_reg_pts)
//
// ⏱️ ความถี่: ทุก tick = Z สด / ยอด / ตัดจบตามเวลา / ซิงก์ Stop | ทุก 200 ms (Timer) = เหมือนกัน + ปิดสัปดาห์ | ทุก 1 วินาที = แสดงผล + Tick Replay
//
#property copyright   "Commander's Quant System"
#property version     "18.78"
#property description "ระบบ REG (Z_reg) Stop ขั้นบันได Z: ทุก 0.1 Z (เริ่ม 2.5, แท่ง ≥ 3,000) วาง Stop สวนกลับไล่หลังยอด 500 จุด, SL = ขั้นถัดไป + 100 (เพดาน 10,000), ชน SL = ขั้นถัดไปทำงานต่อ + นับไม้เสีย, ตัดจบเมื่อถือครบ 60 นาที / ไม้ขยายเวลา (กำไร > 10,000: โล่ +3,000 +1,000 ต่อแท่ง + ไล่ 1σ, TP 5× ขาดทุนในแท่ง, lot > 0.02 แบ่งครึ่ง), ถือไม้ล่าอยู่ = ไม่วางขั้นใหม่, Lot 0.01 ต่อ $100 + กล่อง 2 ฝั่ง (ไม้ล่าที่ถือข้ามแท่งปิดชน SL → Stop ± 2,000 จาก SL นั้น, SL = Stop อีกฝั่ง) สำหรับ XAUUSD (บัญชี Hedging)"

#include <Trade\Trade.mqh>

//====================================================================
// 🎛️ INPUT PARAMETERS
//====================================================================
input group "=== 1. Z-Score ==="
input ENUM_TIMEFRAMES InpZ_Timeframe       = PERIOD_M15; // Timeframe ที่ใช้คำนวณ Z
input int             InpZ_Period          = 20;         // จำนวนแท่งของเส้นถดถอย / StdDev
input double          InpSigmaFloorMult    = 0.50;       // ตัวหาร Z_reg ต้องไม่น้อยกว่า ค่านี้ × StdDev ของการเปลี่ยนแปลงราคาต่อแท่ง

input group "=== 2. Stop ขั้นบันได Z_reg (ล่ายอดเขา / ก้นเหว) ==="
input double          InpHuntStartZ        = 2.50;       // เริ่มล่า + ขั้นแรก เมื่อ Z_reg (ทิศของฝั่ง) ถึงค่านี้
input double          InpHuntEndZ          = 2.00;       // จบชุดล่าเมื่อ Z_reg กลับมา ≤ ค่านี้ (ลบ Stop + ล้างขั้น / ไม้เสีย)
input double          InpRungStep_Z        = 0.10;       // ขั้นบันไดห่างกันกี่ Z (ขั้นถัดไป = SL ของไม้ในขั้นนี้)
input double          InpRungMinGap_Pts    = 500.0;      // ขั้นต้องห่างกันอย่างน้อยกี่จุด (ขั้น Z ได้น้อยกว่านี้ → ใช้ค่านี้)
input double          InpMaxRisk_Pts       = 10000.0;    // เพดาน SL: SL ห่างราคา Stop ไม่เกินกี่จุด (ขั้นถัดไปไกลกว่านี้ → SL = Stop ± ค่านี้, 0 = ไม่จำกัด)
input double          InpMinBarRange_Pts   = 3000.0;     // วาง Stop ได้เมื่อแท่ง (TF ของ Z) ที่กำลังวิ่งกว้าง High − Low ≥ กี่จุด (0 = ไม่กรอง)
input double          InpStopDist_Pts      = 500.0;      // Stop ห่างจากยอดในขั้นกี่จุด (ไล่ตามยอดใหม่ภายในขั้น, ราคาหันกลับเท่านี้ = เข้า)
input double          InpSLBuffer_Pts      = 100.0;      // SL = ราคาขั้นถัดไป + ค่านี้ (Sell, Buy กลับด้าน) — เผื่อสเปรด ให้ Bid แตะขั้นถัดไปก่อน SL ชน
input double          InpLotBudget_USD     = 100.0;      // v18.78 Lot ตามงบ: Balance ทุก ๆ เท่านี้ ($) = +0.01 lot (ขั้นต่ำ 0.01) — คิดตอนวาง Stop ใบใหม่
input double          InpLotMax            = 0.0;        // v18.78 Lot สูงสุด (0 = ไม่จำกัด นอกจากเพดานของโบรก)
input int             InpNoStopBarEnd_Sec  = 2;          // งดวาง Stop ช่วงกี่วินาทีสุดท้ายของแท่ง (TF ของ Z) (0 = ไม่งด)
input double          InpStopModStep_Pts   = 50.0;       // ขยับ Stop บนโบรกเมื่อราคาที่ควรเป็นเลื่อน ≥ กี่จุด
input int             InpStopModSec        = 1;          // ขยับ Stop แต่ละใบไม่ถี่กว่าทุกกี่วินาที
input double          InpSlippage_Pts      = 300.0;      // Slippage สูงสุดตอนส่งคำสั่ง (จุด)
input long            InpMagic             = 880200;     // Magic Number (v18.71: ระบบเดียว REG)
input string          InpOrderComment      = "7L-CNT";   // คอมเมนต์ออเดอร์ (ต่อท้ายด้วย R- + S / B + เลขชุดล่า-ไม้ที่)

input group "=== 2b. กล่อง 2 ฝั่ง (v18.75-76) ==="
input bool            InpBoxOn             = true;       // กล่อง 2 ฝั่ง: ไม้ล่าที่ถือข้ามแท่งปิดชน SL → วาง Buy Stop / Sell Stop รอบ SL นั้น (SL = Stop อีกฝั่ง) + งดล่าจนกล่องจบ
input double          InpBoxDist_Pts       = 2000.0;     // กล่อง: Stop ห่างจุดกลาง (ราคา SL ของไม้ล่าที่ชน) ฝั่งละกี่จุด

input group "=== 3. ตัดจบไม้ตามเวลา + ไม้ขยายเวลา (โล่ / Z) + หยุดชุด ==="
input ENUM_TIMEFRAMES InpExit_Timeframe    = PERIOD_M15; // TF ที่จัดกลุ่มป้ายไม้บนกราฟ (ป้ายข้อความเฉพาะไม้สุดท้ายของแท่ง)
input int             InpExitMinutes       = 60;         // ตัดจบไม้เมื่อถือครบกี่นาทีนับจากเวลาเข้า (เข้า 10:07 → ปิด 11:07)
input int             InpExitBeforeBreak_Sec = 60;       // ตลาดพักมาก่อนครบเวลา → ตัดจบก่อนพักกี่วินาที (ช่วงนี้ไม่มี Stop ด้วย)
input double          InpExtMinProfit_Pts  = 10000.0;    // ไม้ขยายเวลา: กำไร > กี่จุด (ทันที ระหว่างถือ) → โล่ + ยกเลิกเวลาตัดจบ (0 = ปิด)
input double          InpExtShieldStep_Pts = 3000.0;     // ไม้ขยายเวลา: โล่แรก (SL ฝั่งกำไร) = ราคาเข้า + กี่จุด
input double          InpExtShieldBarStep_Pts = 1000.0;  // ไม้ขยายเวลา: ทุกครั้งที่แท่ง (TF ของ Z) ปิด ดึงโล่เพิ่มกี่จุด (เริ่มที่แท่งที่สร้างโล่ปิด, 0 = ไม่ดึง)
input double          InpExtTPMult         = 5.0;        // v18.78 ไม้ขยายเวลา: TP = ราคาเข้า ± ค่านี้ × ขาดทุนรวม (จุด) ของไม้ที่ปิดในแท่ง (TF ของ Z) ที่ไม้นี้เข้า (ขาดทุน 0 / TP ไม่เลยราคา = ไม่มี TP)
input bool            InpExtPauseHunt      = true;       // ไม้ขยายเวลา: งดล่าทั้ง 2 ฝั่ง (ลบ Stop ที่รอ + จบชุดล่า) จนกว่าไม้นั้นปิด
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
input bool            InpShowBarZ          = true;       // แสดงป้ายค่า Z (R / FR) บนแท่งที่ Z_reg ถึงเกณฑ์เริ่มล่า
input int             InpBarZBars          = 2000;       // จำนวนแท่งย้อนหลัง (TF ของ Z) ที่แสดงป้าย (สูงสุด 20,000)
input int             InpBarZFontSize      = 8;          // ขนาดตัวอักษรป้าย Z บนแท่ง
input double          InpBarZOffset_Pts    = 300.0;      // ระยะห่างป้ายจากไส้เทียน (จุด)
input bool            InpShowRegLine       = true;       // แสดงเส้น REG (ค่าเส้นถดถอย 20 แท่ง, TF ของ Z) บนกราฟ ทั้งอดีตและปัจจุบัน (แสดงผลอย่างเดียว)
input int             InpMidLineBars       = 500;        // เส้น REG: ย้อนหลังกี่แท่ง (TF ของ Z, 1-5000)
input bool            InpShowReplay        = true;       // Tick Replay: จำลองไม้ย้อนหลังจาก tick จริง
input int             InpReplayDays        = 10;         // Tick Replay: ย้อนหลังกี่วัน (1-180)
input double          InpReplayStartBal    = 0.0;        // v18.78 Tick Replay: ทุนจำลองเริ่มต้น ($) ทบตามไม้ที่ปิด → Lot ตามงบ (0 = Balance บัญชีตอนนี้)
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

const string OBJ_PREFIX     = "7LCEA_";
const string LABEL_LIVE_Z   = "7LCEA_LIVE_Z";
const long   WEEK_SEC       = 604800;
const long   DAY_SEC        = 86400;
const long   MERGE_GAP_SEC  = 12 * 3600;   // ช่องว่าง session สั้นกว่านี้ (เช่นพักรายวัน) ถือว่าตลาดยังเปิด
const long   RUN_GAP_SEC    = 120;         // ช่องว่าง session ไม่เกินนี้ = ต่อกัน | เกิน = ตลาดพัก (ตัดจบไม้ก่อนพัก)
const double NEAR_ZONE      = 0.5;         // ระยะ "ใกล้เกณฑ์ล่า" สำหรับสีป้าย Z สด
const int    RP_SKIP_SEC    = 30;          // ดึง tick ช่วงหนึ่งไม่สำเร็จนานเกินนี้ → ข้ามช่วงนั้น
const long   RP_BUDGET_US   = 150000;      // เล่นซ้ำได้ไม่เกินกี่ไมโครวินาทีต่อรอบ
const datetime FAR_TIME     = D'3000.01.01 00:00';   // ไม่มีเวลาตัดจบ (ไม้ขยายเวลา: ตัดจบด้วยโล่ / Z / ก่อนตลาดพัก / ปิดสัปดาห์)
const double SPLIT_MIN_LOT  = 0.02;        // v18.78 แบ่งครึ่ง: ไม้ขยายเวลาที่ lot เกินนี้ → ปิดส่วนน้อย (ปัดลงครึ่ง) ถือส่วนมากต่อ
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
   bool     armed;        // ขั้นปัจจุบันยังไม่มีไม้ถูกเกี่ยว → ต้องมี Stop ไล่หลังยอดในขั้น
   int      id;           // เลขชุดล่า
   int      fills;        // ไม้ที่ถูกเกี่ยวในชุดนี้
   int      losses;       // ไม้ของชุดนี้ที่ปิดขาดทุน (ชน SL ที่ขั้นถัดไป)
   datetime start;
   int      rung;         // ขั้นปัจจุบัน (0 = InpHuntStartZ, 1 = + InpRungStep_Z, … / −1 = ยังไม่แตะ)
   double   rpx;          // Bid ตอนแตะขั้นปัจจุบัน
   double   npx;          // ราคาขั้น Z ถัดไป (คำนวณตอนแตะขั้นแล้วล็อก, ห่างราคาแตะ ≥ InpRungMinGap_Pts) → SL = ราคานี้ ± กันชน (ไม่เกินเพดาน)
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
   double   spx;          // Bid ตอนเริ่มชุด (v18.71 CSV)
   double   olot;         // Lot ของ Stop ที่วางอยู่ (Tick Replay, v18.78 คิดตอนวางใบใหม่)
};

// v18.75 กล่อง 2 ฝั่ง — ใช้ร่วมกันทั้ง EA จริงและ Tick Replay (index ฝั่ง: 0 = SELL STOP ล่าง / 1 = BUY STOP บน)
#define BOX_WAIT 0   // ยังไม่ถูกเกี่ยว (รอวาง / วางอยู่)
#define BOX_OPEN 1   // ถูกเกี่ยว ถืออยู่
#define BOX_SL   2   // ปิดชน SL
#define BOX_DONE 3   // ปิดแบบอื่น (ครบเวลา / ขยายเวลา / ปิดสัปดาห์)
#define BOX_CXL  4   // ยกเลิก (ไม่ถูกเกี่ยว)
struct Box {
   bool     active;       // กล่องทำงาน (มี Stop รอ / ไม้ถืออยู่) → งดล่า
   int      id;
   datetime t0;           // เวลาที่เปิดกล่อง (ไม้ล่าชน SL)
   int      hside;        // ฝั่งของไม้ล่าที่ชน SL
   int      hunt;         // เลขชุดล่าของไม้นั้น (0 = ไม่รู้)
   double   mid, bp, sp;  // จุดกลาง / Buy Stop / Sell Stop
   bool     placed;       // Replay: วาง Stop แล้ว
   int      st[2];        // สถานะฝั่ง (BOX_*)
   ulong    tk[2];        // EA จริง: ออเดอร์ Stop → โพซิชัน (ticket เดียวกันในบัญชี Hedging)
   int      ri[2];        // Replay: index ไม้ใน g_rt
   bool     ext[2];       // ไม้ของฝั่งนี้เป็นไม้ขยายเวลาแล้ว
   long     wait[2];      // EA จริง: เห็นว่าไม้ปิดตอนไหน (รอดีลปิดในประวัติ)
   long     sl_msc;       // EA จริง: เวลาที่ไม้แรกปิดชน SL (Stop อีกฝั่งต้องถูกเกี่ยวตามมา)
   long     next_try;     // EA จริง: วางไม่สำเร็จ → ลองใหม่หลังเวลานี้ (msc)
   double   lot;          // Replay: Lot ของกล่อง (v18.78 คิดตอนวาง)
};

// v18.76 การเตรียมกล่อง: ไม้ล่าที่ถือข้ามแท่งปิด → ชน SL = เปิดกล่องที่ราคา SL นั้น
struct BoxArm {
   ulong    tk;           // EA จริง: ticket ของไม้ล่า
   int      ri;           // Replay: index ไม้ใน g_rt
   int      side;
   int      hunt;
   double   sl;           // ราคา SL ของไม้ล่า (= จุดกลางของกล่อง)
   long     wait;         // EA จริง: เห็นว่าไม้ปิดตอนไหน (รอดีลปิดในประวัติ)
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
double    g_z_reg        = 0.0;
double    g_center       = 0.0;   // ราคาเส้นกลาง Regression
double    g_sigma        = 0.0;   // ตัวหาร Regression ที่ใช้จริง
bool      g_sigma_floor  = false;
double    g_bar0_hi      = 0.0;
double    g_bar0_lo      = 0.0;
double    g_bar0_open    = 0.0;
double    g_bar0_fr      = 0.0;   // FR ของแท่งปัจจุบัน (Z_reg ณ ราคาเปิด)

// --- ชุดล่า + Stop (EA จริง) ---
Hunt      g_h[2];                   // ชุดล่า index = ฝั่ง (0 SELL / 1 BUY)
bool      g_hold[2];                // v18.78 ฝั่งนี้มีไม้ของชุดล่าถืออยู่ → ยังไม่วาง Stop ขั้นใหม่ (กันไม้ซ้อน)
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
   datetime deadline;     // เวลาตัดจบ (ถือครบ InpExitMinutes นาที / ก่อนตลาดพัก | ไม้ขยายเวลา: ก่อนตลาดพัก / FAR_TIME)
   int    fails;          // ตัดจบไม่สำเร็จกี่ครั้ง (ลดข้อความซ้ำ)
   long   next_try;
   long   pid;            // POSITION_IDENTIFIER (หาดีลปิดในประวัติ)
   int    side;           // 0 = SELL / 1 = BUY
   int    hunt;           // เลขชุดล่าที่ไม้นี้สังกัด (0 = ไม่รู้ เช่นไม้ที่ค้างจากก่อนรีสตาร์ท)
   double open;           // ราคาเข้า
   long   gone_msc;       // เห็นว่าไม้ปิดแล้วตอนไหน (0 = ยังถือ) — รอดีลปิดในประวัติไม่เกิน 30 วิ
   int    ext;            // 1 = เป็นไม้ขยายเวลาแล้ว (v18.67)
   double chk;            // กำไรตอนเริ่มขยายเวลา (ราคา)
   double shield;         // SL โล่ที่ต้องเป็น (0 = ยังไม่มีโล่)
   double sh0;            // โล่แรก (ราคา) — โล่ = โล่แรก + แท่งที่ปิดแล้ว × InpExtShieldBarStep_Pts
   datetime sbar;         // แท่ง (TF ของ Z) ที่สร้างโล่
   double tp;             // v18.78 TP ที่ต้องเป็น (InpExtTPMult × ขาดทุนในแท่ง, 0 = ไม่มี)
   double loss;           // v18.78 ขาดทุนรวมในแท่งที่เข้า (ราคา) ตอนเริ่มขยายเวลา
   int    half;           // v18.78 แบ่งครึ่ง: 0 = ยังไม่ขยายเวลา / 1 = รอปิดส่วนน้อย / 2 = ปิดแล้วหรือไม่ต้องแบ่ง
   long   half_try;       // แบ่งครึ่งครั้งถัดไปได้ตอนไหน (ms)
   long   sl_try;         // ย้าย SL โล่ครั้งถัดไปได้ตอนไหน (ms)
   bool   brk;            // เวลาตัดจบถูกตลาดพักตัดก่อน → ตัดจบโดยไม่ตรวจกำไร
   bool   fin;            // ตัดสินแล้วว่าตัดจบ (ส่งปิดไม่สำเร็จ → ลองปิดซ้ำ)
};
PosMon    g_pm[];
bool      g_ext_pause    = false;   // งดล่าอยู่ (มีไม้ขยายเวลา / กล่องทำงาน)
Box       g_box;                    // v18.75 กล่อง 2 ฝั่ง (EA จริง)
int       g_box_seq      = 0;
bool      g_box_new      = false;   // เพิ่งขึ้นแท่งใหม่ (เตรียมกล่องจากไม้ล่าที่ถือข้ามแท่งปิด)
BoxArm    g_barm[];                 // v18.76 การเตรียมกล่อง (EA จริง)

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

// v18.78 Lot ตามงบ: floor(Balance / InpLotBudget_USD) × 0.01 (ขั้นต่ำ 0.01, ไม่เกิน InpLotMax / เพดานโบรก)
double BudgetLot(double bal) {
   double lot = MathMax(1.0, MathFloor(bal / InpLotBudget_USD + 1e-9)) * 0.01;
   if(InpLotMax > 0.0 && lot > InpLotMax) lot = InpLotMax;
   return NormalizeLot(lot);
}
double LiveLot() { return BudgetLot(AccountInfoDouble(ACCOUNT_BALANCE)); }
// v18.78 แบ่งครึ่ง: lot > SPLIT_MIN_LOT → lot ส่วนน้อยที่ปิด (ปัดลงครึ่ง เช่น 0.03 → 0.01, 0.05 → 0.02) | 0 = ไม่แบ่ง
double SplitLot(double lot) {
   if(lot <= SPLIT_MIN_LOT + 1e-9) return 0.0;
   double part = NormalizeLot(lot * 0.5);
   return (part > 0.0 && part < lot - 1e-9) ? part : 0.0;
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

// v18.71: ระบบเดียว (REG, Magic = InpMagic) | v18.75: กล่อง 2 ฝั่ง = InpMagic + 1
long   BoxMagic()          { return InpMagic + 1; }
bool   OurMagic(long m)    { return (m == InpMagic || m == BoxMagic()); }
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

void HuntClear(Hunt &H) {
   H.active = false; H.armed = false; H.id = 0; H.fills = 0; H.losses = 0; H.start = 0;
   H.rung = -1; H.rpx = 0.0; H.npx = 0.0; H.e = 0.0;
   H.top = 0.0;
   H.spx = 0.0;
   H.tk = 0; H.gone = 0; H.on = false; H.op = 0.0; H.osl = 0.0; H.otp = 0.0; H.next_mod = 0; H.next_try = 0;
   H.net = 0.0; H.halt = false; H.olot = 0.0;
}

// จบชุดล่า (Z กลับ ≤ InpHuntEndZ / งดล่าระหว่างไม้ขยายเวลา): ล้างขั้น / ไม้เสีย / สุทธิ — Stop ที่วางอยู่ถูกลบในรอบซิงก์ถัดไป
void HuntEnd(Hunt &H) { H.active = false; H.armed = false; H.rung = -1; H.losses = 0; H.net = 0.0; H.halt = false; }

// ค่า Z ของขั้น r
double RungZ(int r) { return InpHuntStartZ + r * InpRungStep_Z; }

// ชื่อขั้นปัจจุบัน / ขั้นถัดไป เช่น "3.8" / "3.9"
string RungTxt(const Hunt &H) { return DoubleToString(RungZ(H.rung), 1); }
string NextTxt(const Hunt &H) { return DoubleToString(RungZ(H.rung + 1), 1); }

// ช่วง InpNoStopBarEnd_Sec วินาทีสุดท้ายของแท่ง (TF ของ Z) → งดวาง Stop
bool NearBarEnd(datetime t) {
   if(InpNoStopBarEnd_Sec <= 0) return false;
   long tf = PeriodSeconds(InpZ_Timeframe);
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

// ราคา Stop / SL ที่ควรเป็นตอนนี้: Stop = ยอดในขั้น ∓ ระยะ Stop | SL = ราคาขั้นถัดไป ± กันชน (ห่าง Stop ไม่เกินเพดาน)
double HuntStopPx(const Hunt &H, int side) { return H.e   - SideG(side) * PtsToPrice(InpStopDist_Pts); }
double HuntSLRaw(const Hunt &H, int side)  { return H.npx + SideG(side) * PtsToPrice(InpSLBuffer_Pts); }
// SL ห่างราคา Stop ไม่เกินเพดาน InpMaxRisk_Pts (0 = ไม่จำกัด)
double HuntSLPx(const Hunt &H, int side) {
   double sl = HuntSLRaw(H, side);
   if(InpMaxRisk_Pts <= 0.0) return sl;
   int    g   = SideG(side);
   double cap = HuntStopPx(H, side) + g * PtsToPrice(InpMaxRisk_Pts);
   return (g * (sl - cap) > 0.0) ? cap : sl;
}

string HuntComment(const Hunt &H, int side) { return StringFormat("%s R-%s%d-%d", InpOrderComment, (side == 0 ? "S" : "B"), H.id, H.fills + 1); }

// อัปเดตชุดล่าด้วยราคา + Z_reg ของ tick: เริ่ม / จบชุด → จดยอดในขั้น → แตะขั้นใหม่ = ขั้นทำงาน (armed, ยอดเริ่มใหม่, ล็อกราคาขั้นถัดไป)
//   ต้องเป็นยอดใหม่ของชุดก่อน → ขั้นใหม่ = Z_reg ถึงขั้นที่สูงกว่า (และห่างขั้นเดิม ≥ InpRungMinGap_Pts) หรือ Bid เลยราคาขั้น Z ถัดไปที่ล็อกไว้
void HuntUpdate(Hunt &H, int side, double zr, double bid, double ask, datetime t, int &seq, const ZCache &zc) {
   int    g  = SideG(side);
   double zd = g * zr;
   double pe = (side == 0) ? bid : ask;
   if(!H.active) {
      if(zd < InpHuntStartZ) return;
      H.active = true; H.armed = false; H.id = ++seq; H.fills = 0; H.losses = 0; H.start = t;
      H.rung = -1; H.rpx = 0.0; H.npx = 0.0; H.e = pe; H.net = 0.0; H.halt = false; H.top = bid;
      H.spx = bid;
   }
   else if(zd <= InpHuntEndZ) { HuntEnd(H); return; }
   if(g * pe > g * H.e) H.e = pe;
   bool fresh = (H.rung < 0) || g * (bid - H.top) > 0.0;   // ขั้นใหม่ต้องเป็นยอดใหม่ของชุด (ทุกแท่งตั้งแต่เริ่มชุด)
   if(g * bid > g * H.top) H.top = bid;
   if(!fresh) return;
   double gap = MathMax(PtsToPrice(InpRungMinGap_Pts), _Point);   // อย่างน้อย 1 จุด (กันขั้นถัดไปทับราคาปัจจุบัน)
   int    k   = (int)MathFloor((zd - InpHuntStartZ) / InpRungStep_Z + 1e-9);
   bool   up  = (H.rung < 0) ? (k >= 0)
                             : ((k > H.rung && g * (bid - H.rpx) >= gap - _Point * 0.5) || g * (bid - H.npx) >= 0.0);
   if(!up) return;
   H.rung  = (k > H.rung + 1) ? k : H.rung + 1;
   H.rpx   = bid;
   H.e     = pe;
   H.armed = true;
   double p;
   H.npx = (LevelPrice(zc, side, RungZ(H.rung + 1), p) && g * (p - bid) >= gap) ? p : bid + g * gap;
}

// Stop ถูกเกี่ยว → ขั้นนี้ใช้แล้ว (ไม้ถัดไปรอขั้นถัดไป)
void HuntFilled(Hunt &H) {
   H.armed = false; H.fills++;
   H.tk = 0; H.gone = 0; H.on = false;
}

// ฝั่งนี้ต้องมี Stop ไหม (ไม่รวมตัวกรองเวลา / สเปรด)
bool HuntWant(const Hunt &H) { return H.active && H.armed && !H.halt; }


// ---------- v18.75 กล่อง 2 ฝั่ง ----------
void BoxClear(Box &B) {
   B.active = false; B.id = 0; B.t0 = 0; B.hside = -1; B.hunt = 0; B.mid = 0.0; B.bp = 0.0; B.sp = 0.0; B.placed = false;
   B.sl_msc = 0; B.next_try = 0; B.lot = 0.0;
   for(int s = 0; s < 2; s++) { B.st[s] = BOX_WAIT; B.tk[s] = 0; B.ri[s] = -1; B.ext[s] = false; B.wait[s] = 0; }
}
// เปิดกล่อง (v18.76): จุดกลาง mid (ราคา SL ของไม้ล่าที่ชน) ± InpBoxDist_Pts
void BoxStart(Box &B, datetime t, const BoxArm &a, int &seq) {
   BoxClear(B);
   B.active = true; B.id = ++seq; B.t0 = t; B.hside = a.side; B.hunt = a.hunt;
   double mid = a.sl;
   B.mid = mid;
   B.bp = ND(mid + PtsToPrice(InpBoxDist_Pts)); B.sp = ND(mid - PtsToPrice(InpBoxDist_Pts));
}
// v18.77 อายุกล่อง: Stop ที่ยังไม่ถูกเกี่ยวหมดอายุตอนแท่ง (TF ของ Z) ที่เปิดกล่องปิด — อิงเวลาแท่ง ไม่จับเวลาเอง
datetime BoxExpiry(const Box &B) { return BarStartOf(B.t0) + (datetime)PeriodSeconds(InpZ_Timeframe); }
void ArmRemove(BoxArm &a[], int k) {
   int n = ArraySize(a);
   for(int j = k; j < n - 1; j++) a[j] = a[j + 1];
   if(n > 0) ArrayResize(a, n - 1);
}
double BoxPx(const Box &B, int s) { return (s == 0) ? B.sp : B.bp; }   // ราคา Stop ของฝั่ง
double BoxSL(const Box &B, int s) { return (s == 0) ? B.bp : B.sp; }   // SL = Stop ของอีกฝั่ง
bool   BoxFilled(int st)          { return (st == BOX_OPEN || st == BOX_SL || st == BOX_DONE); }
bool   BoxAnyFill(const Box &B)   { return BoxFilled(B.st[0]) || BoxFilled(B.st[1]); }
bool   BoxDone(const Box &B)      { return B.st[0] != BOX_WAIT && B.st[0] != BOX_OPEN && B.st[1] != BOX_WAIT && B.st[1] != BOX_OPEN; }
// วาง Stop ฝั่ง s ได้ไหม (ห่างราคาเกิน stops level) / ราคาเลยจุด Stop ของฝั่งไหนแล้ว
bool   BoxValid(const Box &B, int s, double bid, double ask, double stops) { return (s == 0) ? (bid - B.sp >= stops + _Point) : (B.bp - ask >= stops + _Point); }
bool   BoxPassed(const Box &B, double bid, double ask) { return (ask >= B.bp || bid <= B.sp); }
// ฝั่งที่ถูกเกี่ยวก่อน (ไม้แรกของกล่อง) — ใช้เลขไม้ 1 / 2
int    BoxSeq(const Box &B, int s) { return BoxFilled(B.st[1 - s]) ? 2 : 1; }
string BoxStTxt(int st) {
   switch(st) {
      case BOX_OPEN: return "ถืออยู่";
      case BOX_SL:   return "ชน SL";
      case BOX_DONE: return "ปิดแล้ว";
      case BOX_CXL:  return "ยกเลิก";
   }
   return "รอ";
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

// ห้ามวาง Stop: ระหว่างตลาดพัก หรือ ≤ InpExitBeforeBreak_Sec ก่อนตลาดพัก (ไม้ที่เข้าตอนนี้จะถูกตัดจบทันที)
bool NearBreak(datetime t) {
   if(!g_session_ok || g_run_count == 0) return false;
   datetime o, c;
   if(!LocateSpanAt(g_runs, g_run_count, t, o, c)) return true;
   return t >= c - (datetime)InpExitBeforeBreak_Sec;
}

// เวลาตัดจบของไม้ที่เข้าตอน t_in: ถือครบ InpExitMinutes นาที (ไม้ขยายเวลา ext = ไม่มี)
//   หรือ InpExitBeforeBreak_Sec ก่อนตลาดพัก ถ้ามาก่อน (brk = true)
datetime ExitDeadline(datetime t_in, bool ext, bool &brk) {
   datetime d  = ext ? FAR_TIME : t_in + (datetime)((long)InpExitMinutes * 60);
   datetime be = BreakCloseAt(t_in);
   brk = false;
   if(be > 0 && be - (datetime)InpExitBeforeBreak_Sec < d) { d = be - (datetime)InpExitBeforeBreak_Sec; brk = true; }
   return d;
}

// ไม้ขยายเวลา (v18.67): เปิดใช้ไหม / ผ่านเกณฑ์ไหม (กำไร > InpExtMinProfit_Pts) / โล่แรก / โล่ตามแท่งที่ปิด / ข้อความเวลาตัดจบ
bool ExtEnabled() { return InpExtMinProfit_Pts > 0.0; }
bool ExtPass(double prof) { return ExtEnabled() && prof - PtsToPrice(InpExtMinProfit_Pts) > _Point * 0.5; }
double ExtShieldPx(double open, int dir) { return ND(open + dir * PtsToPrice(InpExtShieldStep_Pts)); }
// โล่ ณ เวลา t: โล่แรก + จำนวนแท่ง (TF ของ Z) ที่ปิดแล้วนับจากแท่งที่สร้างโล่ × InpExtShieldBarStep_Pts
double ExtShieldAt(double sh0, int dir, datetime sbar, datetime t) {
   long tf = PeriodSeconds(InpZ_Timeframe);
   if(tf <= 0 || InpExtShieldBarStep_Pts <= 0.0 || t <= sbar) return sh0;
   long nb = ((long)BarStartOf(t) - (long)sbar) / tf;
   return (nb > 0) ? ND(sh0 + dir * PtsToPrice((double)nb * InpExtShieldBarStep_Pts)) : sh0;
}
// v18.78 โล่ไล่ 1σ: ราคาดีสุดตั้งแต่เข้า (กำไรสูงสุด mfe) − σ (ตัวหาร Z_reg สด) | 0 = ไม่มี σ
double ExtTrailPx(double open, int dir, double mfe, double sig) { return (sig > 0.0) ? ND(open + dir * (mfe - sig)) : 0.0; }
// โล่ขยับเมื่อดีขึ้นอย่างน้อย InpStopModStep_Pts (กันย้าย SL ถี่)
double ExtMoveMin() { return MathMax(PtsToPrice(InpStopModStep_Pts), _Point) - _Point * 0.5; }
// v18.78 TP ของไม้ขยายเวลา: ราคาเข้า ± InpExtTPMult × ขาดทุนในแท่ง (ต้องเลยราคาปิดปัจจุบัน px ไม่งั้น = ไม่มี TP)
double ExtTPPx(double open, int dir, double loss, double px) {
   if(InpExtTPMult <= 0.0 || loss <= 0.0) return 0.0;
   double tp = ND(open + dir * InpExtTPMult * loss);
   return (dir * (tp - px) > 0.0) ? tp : 0.0;
}
string DeadlineTxt(datetime d, int flags) { return (d >= FAR_TIME) ? "ไม่มี" : TimeToString(d, flags); }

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
   bool   newbar = (g_zbar_time != 0 && t0 != g_zbar_time);   // v18.75: ขึ้นแท่งใหม่ระหว่างรัน (เริ่ม EA กลางแท่ง = ไม่นับ)
   int    n = InpZ_Period;
   double c[];
   if(CopyClose(_Symbol, InpZ_Timeframe, 1, n, c) != n) { g_z_ready = false; return false; }
   BuildZCache(c, g_zc);
   g_ref       = g_zc.ref;
   g_bar0_hi   = iHigh(_Symbol, InpZ_Timeframe, 0);
   g_bar0_lo   = iLow (_Symbol, InpZ_Timeframe, 0);
   g_bar0_open = iOpen(_Symbol, InpZ_Timeframe, 0);
   g_bar0_fr   = FloatRegAtOpen(g_zc, g_bar0_open);
   if(newbar) g_box_new = true;   // v18.76: เตรียมกล่องจากไม้ล่าที่ถือข้ามแท่งปิด
   g_zbar_time = t0;
   g_z_ready   = true;
   return true;
}

bool UpdateZ(double bid) {
   g_z_valid = false;
   if(!RefreshClosedBars()) return false;
   if(bid > g_bar0_hi) g_bar0_hi = bid;
   if(g_bar0_lo <= 0.0 || bid < g_bar0_lo) g_bar0_lo = bid;
   double zr, fit, sig, sl;
   bool   fl;
   if(!ZAtPrice(g_zc, bid, zr, fit, sig, fl, sl)) return false;
   g_z_reg = zr;
   g_center = g_ref + fit; g_sigma = sig; g_sigma_floor = fl;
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
   return StringFormat("✅ %s STOP ถูกเกี่ยว (ชุด %d ไม้ที่ %d, ขั้น Z_reg %s) → ไม้ถัดไปรอขั้น %s (%s)", SideTxt(s), H.id, H.fills + 1,
                       RungTxt(H), NextTxt(H), DoubleToString(H.npx, _Digits));
}

// ซิงก์ Stop ของทั้ง 2 ชุดล่า (2 ฝั่ง) (ทุก tick + 200 ms):
//   อัปเดตขั้น / ยอด → ลบ Stop ที่ไม่ควรมี (นอกชุดล่า / ขั้นนี้เข้าแล้ว / หยุดชุด / ช่วงห้ามเข้า / ใกล้ตลาดพัก / สเปรดกว้าง / แท่งเล็ก / วินาทีท้ายแท่ง / ใบซ้ำ / ออเดอร์ชนิดอื่น) → วางที่ขาด → ขยับตามยอด / ขั้น
// มีไม้จริงที่ขยายเวลาตัดจบอยู่ไหม (→ งดล่า)
bool ExtPausedLive() {
   if(!InpExtPauseHunt) return false;
   for(int i = ArraySize(g_pm) - 1; i >= 0; i--) if(g_pm[i].ext > 0 && PositionSelectByTicket(g_pm[i].tk)) return true;
   return false;
}

// v18.78 กันไม้ซ้อน: ฝั่ง s มีไม้ของชุดล่า (Magic ชุดล่า ทุกชุด ไม่นับไม้กล่อง) ถืออยู่ไหม → ยังไม่วาง Stop ขั้นใหม่จนกว่าไม้นั้นปิด
bool HuntHoldLive(int s) {
   for(int i = PositionsTotal() - 1; i >= 0; i--) {
      ulong t = PositionGetTicket(i);
      if(t == 0 || PositionGetInteger(POSITION_MAGIC) != InpMagic || PositionGetString(POSITION_SYMBOL) != _Symbol) continue;
      if(((PositionGetInteger(POSITION_TYPE) == POSITION_TYPE_BUY) ? 1 : 0) == s) return true;
   }
   return false;
}

void HuntLiveSync(datetime now, int ts, long now_msc, double bid, double ask) {
   if(!g_z_valid) return;
   bool pause = ExtPausedLive() || g_box.active;   // มีไม้ขยายเวลา / กล่อง 2 ฝั่งทำงาน (v18.75) → จบทุกชุด + ไม่วาง Stop (ใบที่รอถูกลบในลูปด้านล่าง)
   if(pause != g_ext_pause) {
      g_ext_pause   = pause;
      g_last_status = pause ? (g_box.active ? "⏸️ งดล่า: กล่อง 2 ฝั่งทำงาน → ลบ Stop ที่รอ + จบชุดล่าทุกชุด จนกว่ากล่องจบ"
                                            : "⏸️ งดล่า: มีไม้ขยายเวลา → ลบ Stop ที่รอ + จบชุดล่าทุกชุด จนกว่าไม้นั้นปิด")
                            : "▶️ กลับมาล่าตามปกติ (เริ่มชุดใหม่เมื่อ Z ถึงเกณฑ์)";
      Print(g_last_status);
   }
   for(int h = 0; h < 2; h++) {
      if(pause) { if(g_h[h].active) HuntEnd(g_h[h]); continue; }
      HuntUpdate(g_h[h], h, g_z_reg, bid, ask, now, g_hunt_seq, g_zc);
   }
   bool allowed = !pause && (ts == TS_OPEN) && !NearBreak(now) && TradeAllowed() && !SpreadBlocked(g_spread_blk, bid, ask) && BarRangeOK(g_bar0_hi, g_bar0_lo) && !NearBarEnd(now);
   bool want[2], seen[2];
   for(int h = 0; h < 2; h++) { g_hold[h] = HuntHoldLive(h); want[h] = allowed && HuntWant(g_h[h]) && !g_hold[h]; seen[h] = false; }   // v18.78 ถือไม้ล่าอยู่ = ไม่วาง (ใบที่ค้างถูกลบ)
   for(int i = OrdersTotal() - 1; i >= 0; i--) {
      ulong t = OrderGetTicket(i);
      if(t == 0 || !IsOurOrder()) continue;
      if(OrderGetInteger(ORDER_MAGIC) == BoxMagic()) {   // v18.75: ใบของกล่อง → ซิงก์ใน BoxLiveSync | ใบที่ไม่ได้ติดตาม (ค้างจากก่อนรีสตาร์ท) → ลบ
         if((t != g_box.tk[0] && t != g_box.tk[1]) || !g_box.active) { if(now >= g_del_retry && !trade.OrderDelete(t)) g_del_retry = now + 1; }
         continue;
      }
      int  s       = -1;
      bool is_stop = HuntOrderType(OrderGetInteger(ORDER_TYPE), s);
      int  h       = is_stop ? s : -1;   // ฝั่งจากชนิด Stop
      if(is_stop && want[h] && !seen[h] && (g_h[h].tk == t || g_h[h].tk == 0)) {   // ใบของชุดล่า (หรือรับใบที่ค้างจากก่อนรีสตาร์ท)
         seen[h] = true;
         g_h[h].tk = t; g_h[h].op = OrderGetDouble(ORDER_PRICE_OPEN); g_h[h].osl = OrderGetDouble(ORDER_SL); g_h[h].otp = OrderGetDouble(ORDER_TP);
         continue;
      }
      if(is_stop && g_h[h].tk == t) { g_h[h].tk = 0; g_h[h].gone = t; }   // เลิกติดตามใบนี้ (ถ้าถูกเกี่ยวระหว่างลบ OnTradeTransaction ยังรู้)
      if(now < g_del_retry) continue;
      if(!trade.OrderDelete(t)) g_del_retry = now + 1;
   }
   for(int h = 0; h < 2; h++) HuntLiveSide(g_h[h], h, seen[h], want[h], now_msc, bid, ask);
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
   double tp = 0.0;   // ไม่มี TP (ออกด้วย SL หรือตัดจบตามเวลา)
   if(H.tk == 0) {
      string cm = HuntComment(H, s);
      trade.SetExpertMagicNumber((ulong)InpMagic);
      double lot = LiveLot();   // v18.78 Lot ตามงบ (คิดตอนวางใบใหม่)
      bool   ok = (s == 0) ? trade.SellStop(lot, p, _Symbol, sl, tp, ORDER_TIME_GTC, 0, cm)
                           : trade.BuyStop (lot, p, _Symbol, sl, tp, ORDER_TIME_GTC, 0, cm);
      uint   rc = trade.ResultRetcode();
      if(ok && (rc == TRADE_RETCODE_DONE || rc == TRADE_RETCODE_PLACED) && trade.ResultOrder() > 0) {
         H.tk = trade.ResultOrder(); H.op = p; H.osl = sl; H.otp = tp; H.next_mod = now_msc + (long)InpStopModSec * 1000;
         g_last_status = StringFormat("📌 วาง %s STOP %.2f lot #%I64u @ %s | SL %s (ขั้นถัดไป Z %s%s) | ชุด %d ไม้ที่ %d, ขั้น Z_reg %s, เสียแล้ว %d ไม้",
                                      SideTxt(s), lot, H.tk, DoubleToString(p, _Digits), DoubleToString(sl, _Digits), NextTxt(H),
                                      (MathAbs(sl - ND(HuntSLRaw(H, s))) > _Point * 0.5 ? StringFormat(", ⚠️ เพดาน SL %.0f", InpMaxRisk_Pts) : ""),
                                      H.id, H.fills + 1, RungTxt(H), H.losses);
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

// ---------- v18.75 กล่อง 2 ฝั่ง (EA จริง) ----------
string BoxTag(int s) { return StringFormat("กล่อง %d %s STOP", g_box.id, SideTxt(s)); }

// ไม้ของกล่องเป็นไม้ขยายเวลาแล้วไหม
bool BoxPosExt(ulong tk) {
   for(int i = ArraySize(g_pm) - 1; i >= 0; i--) if(g_pm[i].tk == tk) return (g_pm[i].ext > 0);
   return false;
}

// เหตุปิดของไม้ (ดีลปิดในประวัติ): 1 = ชน SL / 0 = แบบอื่น / −1 = ยังไม่มีในประวัติ
int BoxCloseReason(ulong tk) {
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

// ยกเลิก Stop ฝั่ง s ที่ยังไม่ถูกเกี่ยว (ลบไม่สำเร็จ → คงสถานะรอ ลองใหม่รอบถัดไป)
void BoxCancelLive(int s) {
   if(g_box.st[s] != BOX_WAIT) return;
   ulong t = g_box.tk[s];
   if(t != 0 && OrderSelect(t)) {
      if(!trade.OrderDelete(t)) { PrintFormat("⚠️ ลบ %s #%I64u ไม่สำเร็จ: %u %s (จะลองใหม่)", BoxTag(s), t, trade.ResultRetcode(), trade.ResultRetcodeDescription()); return; }
   }
   else if(t != 0 && StopWasFilled(t)) { g_box.st[s] = BOX_OPEN; return; }
   g_box.st[s] = BOX_CXL; g_box.tk[s] = 0;
}

// วาง Stop ฝั่ง s ของกล่อง (Magic ของกล่อง)
bool BoxPlaceLive(int s, long now_msc, datetime now) {
   double p = BoxPx(g_box, s), sl = BoxSL(g_box, s);
   string cm = StringFormat("%s BOX%d-%s", InpOrderComment, g_box.id, (s == 0 ? "S" : "B"));
   trade.SetExpertMagicNumber((ulong)BoxMagic());
   double lot = LiveLot();   // v18.78 Lot ตามงบ
   bool   ok = (s == 0) ? trade.SellStop(lot, p, _Symbol, sl, 0.0, ORDER_TIME_GTC, 0, cm)
                        : trade.BuyStop (lot, p, _Symbol, sl, 0.0, ORDER_TIME_GTC, 0, cm);
   uint   rc = trade.ResultRetcode();
   trade.SetExpertMagicNumber((ulong)InpMagic);
   if(ok && (rc == TRADE_RETCODE_DONE || rc == TRADE_RETCODE_PLACED) && trade.ResultOrder() > 0) {
      g_box.tk[s]   = trade.ResultOrder();
      g_last_status = StringFormat("📦 วาง %s %.2f lot #%I64u @ %s | SL %s (Stop อีกฝั่ง) | จุดกลาง %s = SL ของไม้ล่า %s ชุด %d",
                                   BoxTag(s), lot, g_box.tk[s], DoubleToString(p, _Digits), DoubleToString(sl, _Digits), DoubleToString(g_box.mid, _Digits), SideTxt(g_box.hside), g_box.hunt);
      Print(g_last_status);
      return true;
   }
   g_box.next_try = now_msc + 1000;
   g_last_status  = StringFormat("❌ วาง %s ไม่สำเร็จ: %u %s", BoxTag(s), rc, trade.ResultRetcodeDescription());
   Print(g_last_status);
   return false;
}

// ซิงก์กล่อง (ทุก tick + 200 ms, ก่อนซิงก์ชุดล่า): ไม้ล่าที่เตรียมไว้ชน SL = เปิดกล่อง (v18.76) → ใบที่หาย (ถูกเกี่ยว?) → ไม้ปิด (SL / แบบอื่น)
//   → ลบอีกฝั่งเมื่อไม้แรกปิดแบบไม่ชน SL / เป็นไม้ขยายเวลา → ยังไม่มีฝั่งไหนถูกเกี่ยว: แท่งที่เปิดกล่องปิด / ติดเวลา = ลบ, ยังไม่วาง = วางเมื่อผ่านตัวกรอง → จบกล่อง
void BoxLiveSync(datetime now, int ts, long now_msc, double bid, double ask) {
   for(int k = ArraySize(g_barm) - 1; k >= 0; k--) {   // v18.76: ไม้ล่าที่เตรียมไว้ → ชน SL = เปิดกล่อง / ปิดแบบอื่น / ขยายเวลา = ยกเลิก
      ulong t = g_barm[k].tk;
      if(PositionSelectByTicket(t)) {
         if(BoxPosExt(t)) { PrintFormat("📦 ยกเลิกการเตรียมกล่องที่ SL ของไม้ #%I64u (เป็นไม้ขยายเวลา)", t); ArmRemove(g_barm, k); }
         continue;
      }
      int r = BoxCloseReason(t);
      if(r < 0) {   // ดีลปิดยังไม่มาในประวัติ → รอไม่เกิน 30 วิ แล้วถือว่าปิดแบบอื่น
         if(g_barm[k].wait == 0) g_barm[k].wait = now_msc;
         if(now_msc - g_barm[k].wait < 30000) continue;
         r = 0;
      }
      if(r == 1 && InpBoxOn && !g_box.active) {
         BoxStart(g_box, now, g_barm[k], g_box_seq);
         g_last_status = StringFormat("📦 เปิดกล่อง %d: ไม้ล่า #%I64u (%s ชุด %d) ชน SL %s → BUY STOP %s / SELL STOP %s | งดล่าจนกว่ากล่องจบ",
                                      g_box.id, t, SideTxt(g_box.hside), g_box.hunt, DoubleToString(g_box.mid, _Digits), DoubleToString(g_box.bp, _Digits), DoubleToString(g_box.sp, _Digits));
         Print(g_last_status);
      }
      ArmRemove(g_barm, k);
   }
   if(g_box.active) BoxLiveStep(now, ts, now_msc, bid, ask);
   if(g_box_new) {   // แท่งปิด → เตรียมกล่องที่ SL ของไม้ล่าที่ยังถืออยู่
      g_box_new = false;
      if(InpBoxOn) BoxArmLive();
   }
}

// v18.76 แท่งปิด: ไม้ของชุดล่าที่ยังถือ (ไม่ใช่ไม้ขยายเวลา, มี SL) → เตรียมกล่องที่ราคา SL ของไม้นั้น
void BoxArmLive() {
   for(int i = PositionsTotal() - 1; i >= 0; i--) {
      ulong t = PositionGetTicket(i);
      if(t == 0 || PositionGetInteger(POSITION_MAGIC) != InpMagic || PositionGetString(POSITION_SYMBOL) != _Symbol) continue;
      double sl = PositionGetDouble(POSITION_SL);
      if(sl <= 0.0 || BoxPosExt(t)) continue;
      bool has = false;
      for(int k = ArraySize(g_barm) - 1; k >= 0; k--) if(g_barm[k].tk == t) { g_barm[k].sl = sl; has = true; }
      if(has) continue;
      int n = ArraySize(g_barm);
      ArrayResize(g_barm, n + 1);
      g_barm[n].tk = t; g_barm[n].ri = -1; g_barm[n].sl = sl; g_barm[n].wait = 0;
      g_barm[n].side = (PositionGetInteger(POSITION_TYPE) == POSITION_TYPE_BUY) ? 1 : 0;
      g_barm[n].hunt = 0;
      for(int k = ArraySize(g_pm) - 1; k >= 0; k--) if(g_pm[k].tk == t) { g_barm[n].hunt = g_pm[k].hunt; break; }
      PrintFormat("📦 เตรียมกล่องที่ SL %s ของไม้ล่า #%I64u (%s) — ชน SL = เปิดกล่อง", DoubleToString(sl, _Digits), t, SideTxt(g_barm[n].side));
   }
}

void BoxLiveStep(datetime now, int ts, long now_msc, double bid, double ask) {
   for(int s = 0; s < 2; s++) {
      ulong t = g_box.tk[s];
      if(g_box.st[s] == BOX_WAIT && t != 0 && !OrderSelect(t)) {
         if(StopWasFilled(t)) { g_box.st[s] = BOX_OPEN; g_last_status = StringFormat("✅ %s #%I64u ถูกเกี่ยว (ไม้ที่ %d ของกล่อง)", BoxTag(s), t, BoxSeq(g_box, s)); Print(g_last_status); }
         else { g_box.st[s] = BOX_CXL; g_box.tk[s] = 0; PrintFormat("⚠️ %s #%I64u หายไปโดยไม่ถูกเกี่ยว → ยกเลิกฝั่งนี้", BoxTag(s), t); }
      }
      if(g_box.st[s] != BOX_OPEN) continue;
      if(PositionSelectByTicket(t)) { if(BoxPosExt(t)) g_box.ext[s] = true; continue; }
      int r = BoxCloseReason(t);
      if(r < 0) {   // ดีลปิดยังไม่มาในประวัติ → รอไม่เกิน 30 วิ แล้วถือว่าปิดแบบอื่น
         if(g_box.wait[s] == 0) g_box.wait[s] = now_msc;
         if(now_msc - g_box.wait[s] < 30000) continue;
         r = 0;
      }
      g_box.st[s] = (r == 1 && !g_box.ext[s]) ? BOX_SL : BOX_DONE;
      if(g_box.st[s] == BOX_SL && g_box.sl_msc == 0) g_box.sl_msc = now_msc;
      g_last_status = StringFormat("💰 ไม้ %s ปิด (%s)", BoxTag(s), (g_box.st[s] == BOX_SL ? "ชน SL" : "ไม่ชน SL"));
      Print(g_last_status);
   }
   for(int s = 0; s < 2; s++) {   // ไม้ฝั่ง s ปิดแบบไม่ชน SL / เป็นไม้ขยายเวลา → ลบ Stop อีกฝั่ง | ชน SL แล้วอีกฝั่งไม่ถูกเกี่ยวใน 30 วิ (ไม่ควรเกิด) → ลบ
      int o = 1 - s;
      if(g_box.st[o] != BOX_WAIT || g_box.tk[o] == 0) continue;
      if(g_box.st[s] == BOX_DONE || (g_box.st[s] == BOX_OPEN && g_box.ext[s]) ||
         (g_box.st[s] == BOX_SL && g_box.sl_msc > 0 && now_msc - g_box.sl_msc > 30000)) BoxCancelLive(o);
   }
   if(!BoxAnyFill(g_box)) {
      bool tok  = (ts == TS_OPEN) && !NearBreak(now);
      bool anyp = (g_box.tk[0] != 0 || g_box.tk[1] != 0);
      bool expd = (now >= BoxExpiry(g_box));
      if(expd || (anyp && !tok)) {   // แท่งที่เปิดกล่องปิด / เข้าช่วงห้ามเวลา โดยยังไม่มีฝั่งไหนถูกเกี่ยว → ลบทั้ง 2 ใบ
         BoxCancelLive(0); BoxCancelLive(1);
         if(BoxDone(g_box)) { g_last_status = StringFormat("📦 กล่อง %d: ไม่ถูกเกี่ยว%s → ลบ Stop", g_box.id, (expd ? "ภายในแท่ง" : " (เข้าช่วงห้ามเวลา)")); Print(g_last_status); }
      }
      else if(tok && TradeAllowed() && now_msc >= g_box.next_try && !SpreadBlocked(g_spread_blk, bid, ask)) {
         double stops = (double)SymbolInfoInteger(_Symbol, SYMBOL_TRADE_STOPS_LEVEL) * _Point;
         if(!anyp && BoxPassed(g_box, bid, ask)) {   // ราคาเลยจุด Stop ก่อนวาง → ข้ามแท่งนี้
            g_box.st[0] = BOX_CXL; g_box.st[1] = BOX_CXL;
            g_last_status = StringFormat("📦 กล่อง %d: ราคาเลยจุด Stop ก่อนวางได้ → ยกเลิกกล่อง", g_box.id);
            Print(g_last_status);
         }
         else for(int s = 1; s >= 0; s--)
            if(g_box.st[s] == BOX_WAIT && g_box.tk[s] == 0 && BoxValid(g_box, s, bid, ask, stops) && !BoxPlaceLive(s, now_msc, now)) break;
      }
   }
   if(BoxDone(g_box)) {
      g_box.active  = false;
      g_last_status = StringFormat("📦 กล่อง %d จบ (BUY %s / SELL %s) → กลับมาล่าตามปกติ", g_box.id, BoxStTxt(g_box.st[1]), BoxStTxt(g_box.st[0]));
      Print(g_last_status);
   }
}

// เริ่ม EA ใหม่: ชุดล่าเริ่มใหม่ (ขั้น / ไม้เสีย = 0) — ไม้ที่ถือ ถือต่อด้วย SL เดิม + ตัดจบตามเวลาเข้า (ไม่สังกัดชุด)
void HuntRestore() {
   for(int h = 0; h < 2; h++) HuntClear(g_h[h]);
   BoxClear(g_box); g_box_seq = 0; g_box_new = false; ArrayResize(g_barm, 0);   // v18.75-76: Stop ของกล่องที่ค้างถูกลบในรอบซิงก์แรก
   int np = 0;
   for(int i = OrdersTotal() - 1; i >= 0; i--) {
      ulong t = OrderGetTicket(i);
      int   s = -1;
      if(t != 0 && IsOurOrder() && OrderGetInteger(ORDER_MAGIC) == InpMagic && HuntOrderType(OrderGetInteger(ORDER_TYPE), s)) np++;
   }
   if(np > 0) PrintFormat("♻️ เริ่มใหม่: ขั้น / ไม้เสียของชุดเดิมไม่ได้เก็บไว้ → Stop ที่ค้าง %d ใบ ถูกรับต่อเมื่อ Z_reg ถึง %.1f (เริ่มชุดใหม่ที่ขั้นปัจจุบัน) ไม่งั้นถูกลบ", np, InpHuntStartZ);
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

// สถานะไม้ (สร้างเมื่อเห็นไม้ครั้งแรก) — รีสตาร์ท: ประมาณกำไรสูงสุดจากแท่ง M1 ตั้งแต่เข้า
//   ไม้ที่เปิดหลังชุดล่าของฝั่งเริ่ม = ไม้ของชุดนั้น (ไม้ที่ค้างจากก่อนรีสตาร์ท = ไม่สังกัดชุด) | เวลาตัดจบคิดจากเวลาเข้า → ไม้ที่ค้างก็ตัดจบได้
int PosMonGet(ulong tk, long pid, long open_msc, long now_msc, double prof, int dir, double open_px, double sl) {
   for(int i = ArraySize(g_pm) - 1; i >= 0; i--) if(g_pm[i].tk == tk) return i;
   int n    = ArraySize(g_pm);
   int side = (dir == -1) ? 0 : 1;
   int  h    = side;
   bool own  = PositionGetInteger(POSITION_MAGIC) == InpMagic && g_h[h].active && open_msc >= (long)g_h[h].start * 1000;   // ไม้ของกล่อง (v18.75) ไม่สังกัดชุดล่า
   ArrayResize(g_pm, n + 1);
   g_pm[n].tk       = tk;
   g_pm[n].open_msc = open_msc;
   g_pm[n].mfe      = MathMax(MathMax(0.0, prof), MfeSince(dir, open_px, (datetime)(open_msc / 1000)));
   g_pm[n].mfe_msc  = now_msc;
   g_pm[n].ext      = 0;
   g_pm[n].chk      = 0.0;
   g_pm[n].shield   = 0.0;
   g_pm[n].sh0      = 0.0;
   g_pm[n].sbar     = 0;
   g_pm[n].tp       = 0.0;
   g_pm[n].loss     = 0.0;
   g_pm[n].half     = 0;
   g_pm[n].half_try = 0;
   g_pm[n].sl_try   = 0;
   g_pm[n].fin      = false;
   if(ExtEnabled() && InpExtShieldStep_Pts > 0.0 && sl > 0.0 && dir * (sl - open_px) >= PtsToPrice(InpExtShieldStep_Pts) * 0.5) {   // รีสตาร์ท: SL ฝั่งกำไร = ไม้ขยายเวลา
      g_pm[n].ext    = 1;
      g_pm[n].chk    = prof;
      g_pm[n].shield = sl;
      g_pm[n].sh0    = sl;
      g_pm[n].sbar   = BarStartOf((datetime)(now_msc / 1000));
      g_pm[n].tp     = PositionGetDouble(POSITION_TP);   // v18.78 TP เดิม (ไม่คิดใหม่) | แบ่งครึ่ง = ถือว่าทำแล้ว
      g_pm[n].half   = 2;
      PrintFormat("♻️ ไม้ #%I64u SL อยู่ฝั่งกำไร %+.0f จุด → ถือเป็นไม้ขยายเวลา (โล่ = SL เดิม, ดึงโล่ +%.0f เมื่อแท่งนี้ปิด + ไล่ 1σ, TP เดิม %s, ไม่แบ่งครึ่งซ้ำ)",
                  tk, PriceToPts(dir * (sl - open_px)), InpExtShieldBarStep_Pts, (g_pm[n].tp > 0.0 ? DoubleToString(g_pm[n].tp, _Digits) : "ไม่มี"));
   }
   bool brk = false;
   g_pm[n].deadline = ExitDeadline((datetime)(open_msc / 1000), g_pm[n].ext > 0, brk);
   g_pm[n].brk      = brk;
   g_pm[n].fails    = 0;
   g_pm[n].next_try = 0;
   g_pm[n].pid      = pid;
   g_pm[n].side     = side;
   g_pm[n].hunt     = own ? g_h[h].id : 0;
   g_pm[n].open     = open_px;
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

// ลบสถานะของไม้ที่ปิดแล้ว — ไม้ของชุดล่าที่ยังล่าอยู่: นำกำไร / ขาดทุนเข้าสุทธิของชุด + นับไม้เสีย (ขาดทุน = เสีย ทั้ง SL และตัดจบ) ก่อนลบ
void PosMonPrune(long now_msc) {
   int n = ArraySize(g_pm), w = 0;
   for(int i = 0; i < n; i++) {
      if(PositionSelectByTicket(g_pm[i].tk)) { g_pm[w++] = g_pm[i]; continue; }
      if(g_pm[i].hunt > 0) {
         int s = g_pm[i].side, h = s;
         if(g_pm[i].gone_msc == 0) g_pm[i].gone_msc = now_msc;
         double px;
         if(PosClosePrice(g_pm[i].pid, px)) {
            if(g_h[h].active && g_h[h].id == g_pm[i].hunt) {
               double diff = SideDir(s) * (px - g_pm[i].open);
               bool   was  = g_h[h].halt;
               HuntAddPnl(g_h[h], diff);
               g_last_status = StringFormat("💰 ไม้ #%I64u ชุด %s %d ปิด %+.0f จุด → สุทธิชุด %+.0f | เสียแล้ว %d ไม้%s", g_pm[i].tk, SideTxt(s), g_pm[i].hunt,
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


// ทุกไม้ (ทุก tick + 200 ms): จดกำไรสูงสุด + ไม้ขยายเวลา (กำไร > InpExtMinProfit_Pts) + ตัดจบเมื่อถึงเวลา (ถือครบ InpExitMinutes นาที / ก่อนตลาดพัก) | v18.78: โล่ไล่ 1σ / TP / แบ่งครึ่ง (ไม่มีออกด้วย Z แล้ว)
// โล่ของไม้ขยายเวลา: SL ยังไม่ถึงโล่ → ย้าย (ไม่สำเร็จ ลองใหม่ทุก 1 วิ) | ราคาย้อนถึงโล่ / ชิดเกินจะวาง SL (รวมโล่ที่ดึงตามแท่งเลยราคา) → ปิดไม้ทันที
//   ต้องเลือกโพซิชัน (PositionSelectByTicket) ก่อนเรียก
void ExtShieldSync(int k, ulong ticket, int dir, double bid, double ask, long now_msc) {
   double want = g_pm[k].shield, tp = g_pm[k].tp;
   double cur  = PositionGetDouble(POSITION_SL), ctp = PositionGetDouble(POSITION_TP);
   bool   nsl  = (want > 0.0 && !(cur > 0.0 && dir * (cur - want) >= -_Point * 0.5));   // SL ยังไม่ถึงโล่
   bool   ntp  = (tp > 0.0 && MathAbs(ctp - tp) > _Point * 0.5);                         // v18.78 TP ยังไม่ได้ตั้ง
   if(!nsl && !ntp) return;
   double stops  = (double)SymbolInfoInteger(_Symbol, SYMBOL_TRADE_STOPS_LEVEL)  * _Point;
   double freeze = (double)SymbolInfoInteger(_Symbol, SYMBOL_TRADE_FREEZE_LEVEL) * _Point;
   double px     = (dir == 1) ? bid : ask;   // ราคาปิดจริง
   double gap    = MathMax(stops, freeze) + _Point;
   bool   hsh    = nsl && dir * (px - want) <= gap;   // ราคาย้อนถึงโล่ / ชิดเกินจะวาง SL
   bool   htp    = ntp && dir * (tp - px) <= gap;     // ราคาถึง TP / ชิดเกินจะวาง TP
   g_pm[k].sl_try = now_msc + 1000;
   trade.SetExpertMagicNumber((ulong)PositionGetInteger(POSITION_MAGIC));
   if(hsh || htp) {
      if(trade.PositionClose(ticket)) {
         g_pm[k].fin   = true;
         g_last_status = hsh ? StringFormat("🛡️ ราคาย้อนถึงโล่ %s ก่อนย้าย SL สำเร็จ → ปิดไม้ #%I64u ที่ %s", DoubleToString(want, _Digits), ticket, DoubleToString(px, _Digits))
                             : StringFormat("🎯 ราคาถึง TP %s ก่อนตั้ง TP สำเร็จ → ปิดไม้ #%I64u ที่ %s", DoubleToString(tp, _Digits), ticket, DoubleToString(px, _Digits));
         Print(g_last_status);
      }
      else PrintFormat("⚠️ ปิดไม้ #%I64u (ถึง%s) ไม่สำเร็จ: %u %s (ลองใหม่ทุก 1 วิ)", ticket, (hsh ? "โล่" : " TP"), trade.ResultRetcode(), trade.ResultRetcodeDescription());
      return;
   }
   if(trade.PositionModify(ticket, (nsl ? want : cur), (ntp ? tp : ctp))) {
      if(nsl) PrintFormat("🛡️ ย้าย SL #%I64u → โล่ %s (%+.0f จุดจากราคาเข้า)", ticket, DoubleToString(want, _Digits), PriceToPts(dir * (want - g_pm[k].open)));
      if(ntp) PrintFormat("🎯 ตั้ง TP #%I64u → %s (%+.0f จุด = %.1f × ขาดทุนในแท่ง %.0f จุด)", ticket, DoubleToString(tp, _Digits), PriceToPts(dir * (tp - g_pm[k].open)),
                          InpExtTPMult, PriceToPts(g_pm[k].loss));
   }
   else
      PrintFormat("⚠️ ย้าย SL / ตั้ง TP #%I64u ไม่สำเร็จ: %u %s (ลองใหม่ทุก 1 วิ)", ticket, trade.ResultRetcode(), trade.ResultRetcodeDescription());
}

// v18.78 แบ่งครึ่ง: ไม้ขยายเวลาที่ lot > SPLIT_MIN_LOT → ปิดส่วนน้อย (ปัดลงครึ่ง) ส่วนที่เหลือถือต่อด้วยโล่ / TP — ต้องเลือกโพซิชันก่อนเรียก
void ExtHalfClose(int k, ulong ticket, long now_msc) {
   double vol  = PositionGetDouble(POSITION_VOLUME);
   double part = SplitLot(vol);
   if(part <= 0.0) { g_pm[k].half = 2; return; }
   trade.SetExpertMagicNumber((ulong)PositionGetInteger(POSITION_MAGIC));
   if(trade.PositionClosePartial(ticket, part)) {
      g_pm[k].half  = 2;
      g_last_status = StringFormat("✂️ แบ่งครึ่ง: ปิด %.2f จาก %.2f lot ของไม้ขยายเวลา #%I64u → ที่เหลือ %.2f ถือต่อ (โล่ / TP)", part, vol, ticket, vol - part);
      Print(g_last_status);
   } else {
      g_pm[k].half_try = now_msc + 1000;
      PrintFormat("⚠️ แบ่งครึ่ง #%I64u ไม่สำเร็จ: %u %s (ลองใหม่ทุก 1 วิ)", ticket, trade.ResultRetcode(), trade.ResultRetcodeDescription());
   }
}

// v18.78 ขาดทุนรวม (ราคา, ค่าบวก) ของไม้ทุกไม้ของ EA (ชุดล่า + กล่อง ทุกฝั่ง) ที่ปิดในแท่ง (TF ของ Z) ที่เวลา t_in อยู่ — จากดีลปิดในประวัติ
double BarLossLive(datetime t_in, datetime now) {
   datetime b0 = BarStartOf(t_in), b1 = b0 + (datetime)PeriodSeconds(InpZ_Timeframe);
   if(!HistorySelect(b0, (now < b1 ? now : b1) + 1)) return 0.0;
   double c = SymbolInfoDouble(_Symbol, SYMBOL_TRADE_CONTRACT_SIZE);
   if(c <= 0.0) c = 100.0;
   double sum = 0.0;
   for(int i = HistoryDealsTotal() - 1; i >= 0; i--) {
      ulong d = HistoryDealGetTicket(i);
      if(d == 0 || !OurMagic(HistoryDealGetInteger(d, DEAL_MAGIC)) || HistoryDealGetString(d, DEAL_SYMBOL) != _Symbol) continue;
      long en = HistoryDealGetInteger(d, DEAL_ENTRY);
      if(en != DEAL_ENTRY_OUT && en != DEAL_ENTRY_OUT_BY) continue;
      datetime dt = (datetime)HistoryDealGetInteger(d, DEAL_TIME);
      if(dt < b0 || dt >= b1) continue;
      double pr = HistoryDealGetDouble(d, DEAL_PROFIT), v = HistoryDealGetDouble(d, DEAL_VOLUME);
      if(pr < 0.0 && v > 0.0) sum += -pr / (v * c);
   }
   return sum;
}

void ManagePositions(long now_msc) {
   double bid = SymbolInfoDouble(_Symbol, SYMBOL_BID), ask = SymbolInfoDouble(_Symbol, SYMBOL_ASK);
   if(bid <= 0.0 || ask <= 0.0) return;
   PosMonPrune(now_msc);
   datetime now = (datetime)(now_msc / 1000);
   for(int i = PositionsTotal() - 1; i >= 0; i--) {
      ulong ticket = PositionGetTicket(i);
      if(ticket == 0 || !IsOurPosition()) continue;
      int    dir  = (PositionGetInteger(POSITION_TYPE) == POSITION_TYPE_BUY) ? 1 : -1;
      double open = PositionGetDouble(POSITION_PRICE_OPEN);
      double prof = (dir == 1) ? (bid - open) : (open - ask);
      int    k    = PosMonGet(ticket, PositionGetInteger(POSITION_IDENTIFIER), PositionGetInteger(POSITION_TIME_MSC), now_msc, prof, dir, open,
                             PositionGetDouble(POSITION_SL));
      if(prof > g_pm[k].mfe) { g_pm[k].mfe = prof; g_pm[k].mfe_msc = now_msc; }
      if(g_pm[k].ext == 0 && !g_pm[k].fin && ExtPass(prof)) {   // v18.70: กำไรผ่านเกณฑ์ (ทันที) → ไม้ขยายเวลา: โล่ + ยกเลิกเวลาตัดจบ | v18.78: TP + แบ่งครึ่ง
         bool   brk = false;
         double vol = PositionGetDouble(POSITION_VOLUME);
         g_pm[k].ext      = 1;
         g_pm[k].chk      = prof;
         g_pm[k].sh0      = ExtShieldPx(open, dir);
         g_pm[k].shield   = g_pm[k].sh0;
         g_pm[k].sbar     = BarStartOf(now);
         g_pm[k].half     = (SplitLot(vol) > 0.0) ? 1 : 2;
         g_pm[k].half_try = 0;
         g_pm[k].loss     = BarLossLive((datetime)(g_pm[k].open_msc / 1000), now);
         g_pm[k].tp       = ExtTPPx(open, dir, g_pm[k].loss, (dir == 1) ? bid : ask);
         g_pm[k].deadline = ExitDeadline((datetime)(g_pm[k].open_msc / 1000), true, brk);
         g_pm[k].brk      = brk;
         g_pm[k].sl_try   = 0;
         g_last_status = StringFormat("🛡️ ไม้ขยายเวลา #%I64u กำไร %+.0f จุด (> %.0f) → โล่ %+.0f จุด (SL %s) ดึง +%.0f ทุกแท่งปิด + ไล่ 1σ | TP %s (ขาดทุนในแท่ง %.0f × %.1f)%s%s%s",
                                      ticket, PriceToPts(prof), InpExtMinProfit_Pts, InpExtShieldStep_Pts, DoubleToString(g_pm[k].shield, _Digits),
                                      InpExtShieldBarStep_Pts, (g_pm[k].tp > 0.0 ? DoubleToString(g_pm[k].tp, _Digits) : "ไม่มี"), PriceToPts(g_pm[k].loss), InpExtTPMult,
                                      (g_pm[k].half == 1 ? StringFormat(" | ✂️ แบ่งครึ่ง %.2f lot", SplitLot(vol)) : ""),
                                      (brk ? " / ก่อนตลาดพัก " + TimeToString(g_pm[k].deadline, TIME_MINUTES) : ""),
                                      (InpExtPauseHunt ? " | ⏸️ งดล่าจนกว่าไม้นี้ปิด" : ""));
         Print(g_last_status);
      }
      if(g_pm[k].ext > 0 && !g_pm[k].fin) {
         double sh = ExtShieldAt(g_pm[k].sh0, dir, g_pm[k].sbar, now);   // ดึงโล่ตามแท่งที่ปิด
         double tr = g_z_valid ? ExtTrailPx(open, dir, g_pm[k].mfe, g_sigma) : 0.0;   // v18.78 ไล่ 1σ จากกำไรสูงสุด
         if(tr > 0.0 && dir * (tr - sh) > 0.0) sh = tr;
         if(dir * (sh - g_pm[k].shield) >= ExtMoveMin()) { g_pm[k].shield = sh; g_pm[k].sl_try = 0; }
         if(g_pm[k].half == 1 && now_msc >= g_pm[k].half_try && PositionSelectByTicket(ticket)) ExtHalfClose(k, ticket, now_msc);
         if(now_msc >= g_pm[k].sl_try && PositionSelectByTicket(ticket)) ExtShieldSync(k, ticket, dir, bid, ask, now_msc);
      }
      if(g_pm[k].fin && g_pm[k].ext > 0 && now_msc < (long)g_pm[k].deadline * 1000) continue;   // ปิดด้วยโล่ / TP อยู่ (ลองซ้ำใน ExtShieldSync)
      if(now_msc < (long)g_pm[k].deadline * 1000 || now_msc < g_pm[k].next_try || !PositionSelectByTicket(ticket)) continue;
      g_pm[k].fin = true;
      string cm = PositionGetString(POSITION_COMMENT);
      string why = g_pm[k].brk ? "ก่อนตลาดพัก" : "ครบเวลา";
      string xs  = (g_pm[k].ext > 0) ? StringFormat(" | ไม้ขยายเวลา (กำไรตอนเริ่ม %+.0f, โล่ %+.0f)", PriceToPts(g_pm[k].chk), PriceToPts(dir * (g_pm[k].shield - open))) : "";
      trade.SetExpertMagicNumber((ulong)PositionGetInteger(POSITION_MAGIC));   // ดีลปิดใช้ Magic เดียวกับไม้
      if(trade.PositionClose(ticket)) {
         g_last_status = StringFormat("⏱️ ตัดจบ (%s) #%I64u (%s) เข้า %s | กำไร %+.0f จุด (สูงสุด %+.0f)%s", why, ticket, cm,
                                      TimeToString((datetime)(g_pm[k].open_msc / 1000), TIME_MINUTES|TIME_SECONDS), PriceToPts(prof), PriceToPts(g_pm[k].mfe), xs);
         Print(g_last_status);
         g_pm[k].next_try = now_msc + 1000;
      } else {
         g_pm[k].fails++;
         g_pm[k].next_try = now_msc + 1000;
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
   if(!g_draw || !InpShowBarZ || !g_z_ready) return;
   datetime t0 = CurrentZBarTime();
   if(t0 == 0) return;
   if(g_barz_bar == 0) { EvaluateClosedBars(1, InpBarZBars); g_barz_bar = t0; }
   else if(t0 != g_barz_bar) { EvaluateClosedBars(1, 1); PruneBarZLabels(); g_barz_bar = t0; }
   BarView v;
   v.t = t0; v.hi = g_bar0_hi; v.lo = g_bar0_lo; v.open = g_bar0_open; v.fr = g_bar0_fr;
   double px[2];
   px[0] = g_bar0_hi; px[1] = g_bar0_lo;
   for(int s = 0; s < 2; s++) {
      double z = 0.0, fit, sig, sl;
      bool   fl;
      v.ok[s] = (px[s] > 0.0) && ZAtPrice(g_zc, px[s], z, fit, sig, fl, sl);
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
   if(t0 == 0 || !g_z_valid) return;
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
   MidSeg(pre + "R_NOW", g_ml_t, g_ml_r, t0, g_center, InpClrRegLine,
          StringFormat("REG %d (%s) ปัจจุบัน %s (สดที่ Bid)", InpZ_Period, tf, DoubleToString(g_center, _Digits)));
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
      string nx  = OBJ_PREFIX + "HL_NX" + IntegerToString(s);
      color  clr = SideColor(s);
      if(!g_h[s].active || g_h[s].rung < 0) { ObjectDelete(0, np); ObjectDelete(0, ns); ObjectDelete(0, nl); ObjectDelete(0, nx); continue; }
      datetime t0 = g_h[s].start;
      SetLevelLine(np, t0, t1, g_h[s].e, clr, STYLE_DOT, 1, StringFormat("ชุดล่า %d %s | ขั้น Z_reg %s (แตะที่ %s) | ยอดในขั้น %s | ไม้ชุดนี้ %d เสีย %d", g_h[s].id, SideTxt(s),
                   RungTxt(g_h[s]), DoubleToString(g_h[s].rpx, _Digits), DoubleToString(g_h[s].e, _Digits), g_h[s].fills, g_h[s].losses));
      SetLevelLine(nx, t0, t1, g_h[s].npx, clr, STYLE_DASHDOTDOT, 1, StringFormat("ขั้นถัดไป Z %s @ %s (ห่างขั้นปัจจุบัน %.0f จุด) — ถึงแล้ว = Stop ขึ้นขั้นใหม่ / ไม้ในขั้นนี้ชน SL",
                   NextTxt(g_h[s]), DoubleToString(g_h[s].npx, _Digits), PriceToPts(MathAbs(g_h[s].npx - g_h[s].rpx))));
      if(g_h[s].tk == 0) { ObjectDelete(0, ns); ObjectDelete(0, nl); continue; }
      SetLevelLine(ns, t0, t1, g_h[s].op, clr, STYLE_SOLID, 2, StringFormat("%s STOP @ %s (ห่างยอด %.0f จุด) | ไม้ที่ %d ของชุด %d ขั้น Z %s", SideTxt(s), DoubleToString(g_h[s].op, _Digits),
                                                                     PriceToPts(MathAbs(g_h[s].e - g_h[s].op)), g_h[s].fills + 1, g_h[s].id, RungTxt(g_h[s])));
      SetLevelLine(nl, t0, t1, g_h[s].osl, clr, STYLE_DASH, 1, StringFormat("SL ของ %s STOP @ %s (ขั้นถัดไป Z %s %s %.0f, เพดานห่าง Stop %.0f)", SideTxt(s), DoubleToString(g_h[s].osl, _Digits),
                                                                                   NextTxt(g_h[s]), (s == 0 ? "+" : "−"), InpSLBuffer_Pts, InpMaxRisk_Pts));
   }
}

//====================================================================
// 🧪 TICK REPLAY — จำลองระบบ Stop ไล่หลังยอดจาก tick จริง (กติกาเดียวกับ EA จริง)
//====================================================================
#define RX_OPEN   0   // ถูกเกี่ยวแล้ว ถืออยู่
#define RX_SL     1   // ชน SL
#define RX_TIME   2   // ตัดจบตามเวลา (ถือครบ InpExitMinutes นาที / ก่อนตลาดพัก)
#define RX_SHIELD 3   // ชนโล่ (ไม้ขยายเวลา: SL ฝั่งกำไร / โล่ที่ดึงตามแท่งเลยราคา)
#define RX_WEEK   4   // บังคับปิดก่อนตลาดปิดสัปดาห์
#define RX_TP     5   // v18.78 ไม้ขยายเวลา: ถึง TP (InpExtTPMult × ขาดทุนในแท่ง) — v18.67-77 รหัสนี้คือออกด้วย Z 1.5 (เอาออกแล้ว)

struct RTrade {
   int      side;          // 0 = SELL (ยอดเขา) / 1 = BUY (ก้นเหว)
   int      hunt;          // เลขชุดล่า (0 = ไม้ของกล่อง)
   int      box;           // v18.75: เลขกล่อง (0 = ไม้ของชุดล่า) — ไม้ของกล่องไม่ลง CSV
   int      seq;           // ไม้ที่เท่าไรของชุด
   double   p_order;       // ราคา Stop
   double   peak;          // ยอดตอนถูกเกี่ยว
   long     msc_in;
   int      dir;
   double   lot;
   double   p_in, sl, sl0;
   datetime deadline;       // เวลาตัดจบ (ไม้ขยายเวลา: ก่อนตลาดพัก / FAR_TIME)
   int      ext;            // 1 = ไม้ขยายเวลา (v18.67)
   double   chk;            // กำไรตอนเริ่มขยายเวลา (ราคา)
   double   sh0;            // โล่แรก (ราคา)
   datetime sbar;           // แท่งที่สร้างโล่
   double   tp;             // v18.78 TP (InpExtTPMult × ขาดทุนในแท่ง, 0 = ไม่มี)
   double   loss;           // v18.78 ขาดทุนรวมในแท่งที่เข้า (ราคา) ตอนเริ่มขยายเวลา
   double   hlot, hpx;      // v18.78 แบ่งครึ่ง: lot ที่ปิดไป / ราคาปิด (0 = ไม่ได้แบ่ง)
   long     hmsc;
   bool     brk;            // เวลาตัดจบถูกตลาดพักตัดก่อน
   double   zr_in;          // Z_reg ตอนถูกเกี่ยว
   double   rung_z;         // ค่า Z ของขั้นที่วาง Stop
   double   rung_px;        // Bid ตอนแตะขั้น
   double   sl_rung_px;     // ราคาขั้นถัดไป (SL = ราคานี้ ± กันชน)
   int      loss_n;         // ไม้เสียของชุดก่อนไม้นี้
   bool     capped;         // SL ถูกจำกัดด้วยเพดาน InpMaxRisk_Pts (ขั้นถัดไปไกลกว่า)
   double   bar_rng;        // ความกว้างแท่ง (TF ของ Z) ตอนเข้า (ราคา)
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
bool       g_rp_sw_ok     = false;   // v18.72: Low ต่ำสุด / High สูงสุด ของ InpZ_Period แท่งปิดก่อนแท่งปัจจุบัน (แคชต่อแท่ง, CSV)
double     g_rp_sw_lo = 0.0, g_rp_sw_hi = 0.0;
ZCache     g_rp_zc;
Hunt       g_rh[2];                  // ชุดล่าจำลอง (index = ฝั่ง)
Box        g_rb;                     // v18.75 กล่องจำลอง
BoxArm     g_rbarm[];                // v18.76 การเตรียมกล่องจำลอง
int        g_rp_box_seq   = 0;       // กล่องที่เปิด
int        g_rp_box_nf    = 0;       // กล่องที่ไม่ถูกเกี่ยวเลย (รวมข้ามแท่ง)
int        g_rp_box_2sl   = 0;       // กล่องที่ชน SL ทั้ง 2 ฝั่ง
int        g_rp_stk_n     = 0;       // v18.78 ขั้นที่ถูกกันไม้ซ้อน (ฝั่งนั้นถือไม้ล่าอยู่ตอนขั้นทำงาน)
int        g_rp_stk_id[2];           // ชุด / ขั้นล่าสุดที่นับแล้ว (ต่อฝั่ง)
int        g_rp_stk_rung[2];
double     g_rp_bal0      = 0.0;     // v18.78 ทุนจำลองเริ่มต้น / ปัจจุบัน ($) → Lot ตามงบ
double     g_rp_bal       = 0.0;
int        g_rp_hunt_seq  = 0;
int        g_rp_halts     = 0;       // ชุดล่าที่ถูกหยุดเพราะขาดทุนสะสมถึงเกณฑ์
bool       g_rp_spread_blk = false;
int        g_rp_csv_rows  = -1;
double     g_rp_bid = 0.0, g_rp_ask = 0.0, g_rp_zr = 0.0;
double     g_rp_ctr = 0.0, g_rp_sig = 0.0, g_rp_slope = 0.0;   // เส้น REG / σ / ความชัน ณ tick ล่าสุด (v18.71 CSV)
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

void ReplayReset() {
   ArrayResize(g_rt, 0);
   ArrayResize(g_ropen, 0);
   ArrayResize(g_rr, 0);
   g_rp_b = -1; g_rp_bar_t = 0; g_rp_zc.ok = false; g_rp_bhi = 0.0; g_rp_blo = 0.0; g_rp_blk_bar = 0; g_rp_blk_n = 0;
   g_rp_sw_ok = false; g_rp_sw_lo = 0.0; g_rp_sw_hi = 0.0;
   for(int h = 0; h < 2; h++) HuntClear(g_rh[h]);
   g_rp_hunt_seq = 0; g_rp_halts = 0;
   BoxClear(g_rb); g_rp_box_seq = 0; g_rp_box_nf = 0; g_rp_box_2sl = 0; ArrayResize(g_rbarm, 0);
   g_rp_stk_n = 0; for(int h = 0; h < 2; h++) { g_rp_stk_id[h] = 0; g_rp_stk_rung[h] = -1; }
   g_rp_bal0 = 0.0; g_rp_bal = 0.0;
   g_rp_spread_blk = false;
   g_rp_csv_rows = -1;
   g_rp_bid = 0.0; g_rp_ask = 0.0; g_rp_zr = 0.0; g_rp_ctr = 0.0; g_rp_sig = 0.0; g_rp_slope = 0.0;
   g_rp_h1_bar = 0; g_rp_h1_ok = false; ArrayResize(g_rp_h1c, 0);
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
   g_rp_sw_ok = false;
   int n = InpZ_Period;
   if(b >= n) {
      g_rp_sw_lo = g_rr[b - n].low; g_rp_sw_hi = g_rr[b - n].high;   // พื้นของการโยน (แท่งปิดก่อนแท่งนี้)
      for(int k = b - n + 1; k < b; k++) { if(g_rr[k].low < g_rp_sw_lo) g_rp_sw_lo = g_rr[k].low; if(g_rr[k].high > g_rp_sw_hi) g_rp_sw_hi = g_rr[k].high; }
      g_rp_sw_ok = true;
      double c[];
      ArrayResize(c, n);
      for(int i = 0; i < n; i++) c[i] = g_rr[b - n + i].close;
      BuildZCache(c, g_rp_zc);
   }
   if(InpBoxOn) ReplayBoxArm();   // v18.76: แท่งปิด → เตรียมกล่องที่ SL ของไม้ล่าที่ยังถือ
}

// v18.76 แท่งปิด (ก่อนเล่น tick แรกของแท่งใหม่): ไม้ล่าจำลองที่ยังถือ (ไม่ใช่ไม้ขยายเวลา) → เตรียมกล่องที่ราคา SL ของไม้นั้น
void ReplayBoxArm() {
   for(int k = 0; k < ArraySize(g_ropen); k++) {
      int i = g_ropen[k];
      if(g_rt[i].box > 0 || g_rt[i].ext > 0 || g_rt[i].reason != RX_OPEN) continue;
      bool has = false;
      for(int a = ArraySize(g_rbarm) - 1; a >= 0; a--) if(g_rbarm[a].ri == i) { has = true; break; }
      if(has) continue;
      int n = ArraySize(g_rbarm);
      ArrayResize(g_rbarm, n + 1, 16);
      g_rbarm[n].tk = 0; g_rbarm[n].ri = i; g_rbarm[n].side = g_rt[i].side; g_rbarm[n].hunt = g_rt[i].hunt; g_rbarm[n].sl = g_rt[i].sl; g_rbarm[n].wait = 0;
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


// พื้นของการโยน: SELL = Low ต่ำสุด / BUY = High สูงสุด ของ InpZ_Period แท่งปิดก่อนแท่งปัจจุบัน + แท่งปัจจุบันถึง tick นี้ (Bid) — 0 = ข้อมูลไม่พอ
double ReplaySwing(int side) {
   if(!g_rp_sw_ok) return 0.0;
   if(side == 0) return (g_rp_blo > 0.0) ? MathMin(g_rp_sw_lo, g_rp_blo) : g_rp_sw_lo;
   return MathMax(g_rp_sw_hi, g_rp_bhi);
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

bool RDone(int r) { return (r == RX_SL || r == RX_TIME || r == RX_WEEK || r == RX_SHIELD || r == RX_TP); }

// v18.78 Lot ตามงบของทุนจำลอง
double RpLot() { return BudgetLot(g_rp_bal); }

// v18.78 กันไม้ซ้อน (จำลอง): ฝั่ง s มีไม้ของชุดล่า (ไม่นับไม้กล่อง) ถืออยู่ไหม
bool ReplayHold(int s) {
   for(int k = 0; k < ArraySize(g_ropen); k++) { int i = g_ropen[k]; if(g_rt[i].box == 0 && g_rt[i].side == s && g_rt[i].reason == RX_OPEN) return true; }
   return false;
}

// v18.78 ขาดทุนรวม (ราคา, ค่าบวก) ของไม้จำลองทุกไม้ (ชุดล่า + กล่อง ทุกฝั่ง) ที่ปิดในแท่ง (TF ของ Z) ที่ไม้เข้า (msc_in)
double ReplayBarLoss(long msc_in) {
   long   b0  = (long)BarStartOf((datetime)(msc_in / 1000)) * 1000, b1 = b0 + (long)PeriodSeconds(InpZ_Timeframe) * 1000;
   double sum = 0.0;
   for(int i = ArraySize(g_rt) - 1; i >= 0; i--)
      if(RDone(g_rt[i].reason) && g_rt[i].msc_out >= b0 && g_rt[i].msc_out < b1 && g_rt[i].pnl < 0.0) sum += PtsToPrice(-g_rt[i].pnl);
   return sum;
}

// ปิดไม้จำลอง (index ใน g_rt)
void ReplayClose(int i, long msc_out, double price, int reason) {
   if(i < 0 || g_rt[i].reason != RX_OPEN) return;
   g_rt[i].msc_out = msc_out;
   g_rt[i].p_out   = price;
   g_rt[i].reason  = reason;
   double diff     = (g_rt[i].dir == -1) ? (g_rt[i].p_in - price) : (price - g_rt[i].p_in);
   double rl       = g_rt[i].lot - g_rt[i].hlot;   // v18.78 lot ที่ถือถึงตอนปิด (แบ่งครึ่งแล้ว = ส่วนที่เหลือ)
   double hd       = (g_rt[i].hlot > 0.0) ? g_rt[i].dir * (g_rt[i].hpx - g_rt[i].p_in) : 0.0;
   double ru       = diff * rl * g_contract;
   g_rt[i].pnl     = PriceToPts((hd * g_rt[i].hlot + diff * rl) / g_rt[i].lot);   // จุดเฉลี่ยถ่วง lot
   g_rt[i].usd     = hd * g_rt[i].hlot * g_contract + ru;
   g_rp_bal       += ru;   // ส่วนที่แบ่งปิดเข้าทุนไปแล้วตอนแบ่ง
   ProfitAvgAdd(i, msc_out, diff);
   int h = g_rt[i].side;   // ไม้ของชุดล่าที่ยังล่าอยู่ → สุทธิของชุด + นับไม้เสีย
   if(g_rt[i].box == 0 && g_rh[h].active && g_rh[h].id == g_rt[i].hunt) {
      bool was = g_rh[h].halt;
      HuntAddPnl(g_rh[h], diff);
      if(!was && g_rh[h].halt) g_rp_halts++;
   }
}

// Stop จำลองถูกเกี่ยว (Sell Stop = Bid ≤ ราคา Stop → ได้ Bid / Buy Stop = Ask ≥ ราคา Stop → ได้ Ask, ราคากระโดด = slippage ตามจริง)
void ReplayOpen(int h, long msc, double price, double bid) {
   int i = ArraySize(g_rt);
   ArrayResize(g_rt, i + 1, 256);
   int side = h;
   int dir  = SideDir(side);
   g_rt[i].side = side; g_rt[i].hunt = g_rh[h].id; g_rt[i].box = 0; g_rt[i].seq = g_rh[h].fills + 1;
   g_rt[i].p_order = g_rh[h].op; g_rt[i].peak = g_rh[h].e; g_rt[i].msc_in = msc; g_rt[i].dir = dir; g_rt[i].lot = (g_rh[h].olot > 0.0) ? g_rh[h].olot : RpLot();
   g_rt[i].p_in = price; g_rt[i].sl = g_rh[h].osl; g_rt[i].sl0 = g_rh[h].osl;
   bool brk0 = false;
   g_rt[i].deadline = ExitDeadline((datetime)(msc / 1000), false, brk0); g_rt[i].brk = brk0; g_rt[i].ext = 0; g_rt[i].chk = 0.0;
   g_rt[i].sh0 = 0.0; g_rt[i].sbar = 0; g_rt[i].tp = 0.0; g_rt[i].loss = 0.0; g_rt[i].hlot = 0.0; g_rt[i].hpx = 0.0; g_rt[i].hmsc = 0;
   g_rt[i].zr_in = g_rp_zr;
   g_rt[i].rung_z = RungZ(g_rh[h].rung); g_rt[i].rung_px = g_rh[h].rpx; g_rt[i].sl_rung_px = g_rh[h].npx; g_rt[i].loss_n = g_rh[h].losses;
   g_rt[i].capped = (MathAbs(g_rh[h].osl - ND(HuntSLRaw(g_rh[h], side))) > _Point * 0.5); g_rt[i].bar_rng = (g_rp_bhi > 0.0 && g_rp_blo > 0.0) ? g_rp_bhi - g_rp_blo : 0.0;
   g_rt[i].mfe = 0.0; g_rt[i].mae = 0.0; g_rt[i].mfe_msc = msc;
   g_rt[i].pa_sum = 0.0; g_rt[i].pa_ms = 0.0; g_rt[i].pa_fav = 0.0; g_rt[i].pa_msc = msc;
   g_rt[i].force_close = ForceCloseTimeAt((datetime)(msc / 1000));
   g_rt[i].msc_out = 0; g_rt[i].p_out = 0.0; g_rt[i].reason = RX_OPEN; g_rt[i].pnl = 0.0; g_rt[i].usd = 0.0; g_rt[i].drawn_final = false;
   // v18.71: คอลัมน์วิเคราะห์ (ค่าตอนถูกเกี่ยว — ไม่ใช้ข้อมูลล่วงหน้า)
   g_rt[i].spx = g_rh[h].spx;
   g_rt[i].swing = ReplaySwing(side); g_rt[i].mid = g_rp_ctr; g_rt[i].slope = g_rp_slope; g_rt[i].sig = g_rp_sig;
   double hz = 0.0, hs = 0.0;
   g_rt[i].h1ok = ReplayH1Z((datetime)(msc / 1000), bid, hz, hs);
   g_rt[i].h1z  = hz; g_rt[i].h1s = hs;
   int n = ArraySize(g_ropen);
   ArrayResize(g_ropen, n + 1, 64);
   g_ropen[n] = i;
   g_lbl_ver++;
}

// v18.75 Stop ของกล่องจำลองถูกเกี่ยว (ราคาของ tick นี้, กติกาเดียวกับ Stop ของชุดล่า)
void ReplayOpenBox(int s, long msc, double price) {
   int i = ArraySize(g_rt);
   ArrayResize(g_rt, i + 1, 256);
   g_rt[i].side = s; g_rt[i].hunt = g_rb.hunt; g_rt[i].box = g_rb.id; g_rt[i].seq = BoxSeq(g_rb, s);
   g_rt[i].p_order = BoxPx(g_rb, s); g_rt[i].peak = g_rb.mid; g_rt[i].msc_in = msc; g_rt[i].dir = SideDir(s); g_rt[i].lot = (g_rb.lot > 0.0) ? g_rb.lot : RpLot();
   g_rt[i].p_in = price; g_rt[i].sl = BoxSL(g_rb, s); g_rt[i].sl0 = g_rt[i].sl;
   bool brk0 = false;
   g_rt[i].deadline = ExitDeadline((datetime)(msc / 1000), false, brk0); g_rt[i].brk = brk0; g_rt[i].ext = 0; g_rt[i].chk = 0.0;
   g_rt[i].sh0 = 0.0; g_rt[i].sbar = 0; g_rt[i].tp = 0.0; g_rt[i].loss = 0.0; g_rt[i].hlot = 0.0; g_rt[i].hpx = 0.0; g_rt[i].hmsc = 0;
   g_rt[i].zr_in = g_rp_zr;
   g_rt[i].rung_z = 0.0; g_rt[i].rung_px = g_rb.mid; g_rt[i].sl_rung_px = g_rt[i].sl; g_rt[i].loss_n = 0;
   g_rt[i].capped = false; g_rt[i].bar_rng = (g_rp_bhi > 0.0 && g_rp_blo > 0.0) ? g_rp_bhi - g_rp_blo : 0.0;
   g_rt[i].mfe = 0.0; g_rt[i].mae = 0.0; g_rt[i].mfe_msc = msc;
   g_rt[i].pa_sum = 0.0; g_rt[i].pa_ms = 0.0; g_rt[i].pa_fav = 0.0; g_rt[i].pa_msc = msc;
   g_rt[i].force_close = ForceCloseTimeAt((datetime)(msc / 1000));
   g_rt[i].msc_out = 0; g_rt[i].p_out = 0.0; g_rt[i].reason = RX_OPEN; g_rt[i].pnl = 0.0; g_rt[i].usd = 0.0; g_rt[i].drawn_final = false;
   g_rt[i].spx = g_rb.mid; g_rt[i].swing = 0.0; g_rt[i].mid = g_rp_ctr; g_rt[i].slope = g_rp_slope; g_rt[i].sig = g_rp_sig;
   g_rt[i].h1ok = false; g_rt[i].h1z = 0.0; g_rt[i].h1s = 0.0;
   int n = ArraySize(g_ropen);
   ArrayResize(g_ropen, n + 1, 64);
   g_ropen[n] = i;
   g_rb.st[s] = BOX_OPEN; g_rb.ri[s] = i;
   g_lbl_ver++;
}

// v18.75 กล่องจำลองต่อ tick (หลังจัดการไม้ที่ถือ → ไม้ที่ชน SL ปิดก่อน แล้ว Stop อีกฝั่งถูกเกี่ยวที่ tick เดียวกัน)
void ReplayBoxTick(long msc, datetime t, double bid, double ask, double stops) {
   for(int k = ArraySize(g_rbarm) - 1; k >= 0; k--) {   // v18.76: ไม้ล่าที่เตรียมไว้ → ชน SL = เปิดกล่อง / ปิดแบบอื่น / ขยายเวลา = ยกเลิก
      int i = g_rbarm[k].ri;
      if(g_rt[i].reason == RX_OPEN) { if(g_rt[i].ext > 0) ArmRemove(g_rbarm, k); continue; }
      if(g_rt[i].reason == RX_SL && InpBoxOn && !g_rb.active) BoxStart(g_rb, t, g_rbarm[k], g_rp_box_seq);
      ArmRemove(g_rbarm, k);
   }
   if(!g_rb.active) return;
   for(int s = 0; s < 2; s++) {   // ไม้ที่ถือ: ปิดแล้ว? / เป็นไม้ขยายเวลา?
      if(g_rb.st[s] != BOX_OPEN) continue;
      int i = g_rb.ri[s];
      if(g_rt[i].reason == RX_OPEN) { if(g_rt[i].ext > 0) g_rb.ext[s] = true; continue; }
      g_rb.st[s] = (g_rt[i].reason == RX_SL) ? BOX_SL : BOX_DONE;
   }
   for(int s = 0; s < 2; s++) {   // ไม้ฝั่ง s ปิดแบบไม่ชน SL / เป็นไม้ขยายเวลา → ยกเลิก Stop อีกฝั่ง
      int o = 1 - s;
      if(g_rb.st[o] == BOX_WAIT && BoxFilled(g_rb.st[s]) && (g_rb.st[s] == BOX_DONE || g_rb.ext[s])) g_rb.st[o] = BOX_CXL;
   }
   if(g_rb.placed) for(int s = 0; s < 2; s++)   // Stop ถูกเกี่ยว
      if(g_rb.st[s] == BOX_WAIT && (s == 0 ? bid <= g_rb.sp : ask >= g_rb.bp)) ReplayOpenBox(s, msc, (s == 0) ? bid : ask);
   if(!BoxAnyFill(g_rb)) {
      bool tok = (GetTimeStateAt(t) == TS_OPEN) && !NearBreak(t);
      if(t >= BoxExpiry(g_rb) || (g_rb.placed && !tok)) { g_rb.st[0] = BOX_CXL; g_rb.st[1] = BOX_CXL; }   // แท่งที่เปิดกล่องปิด / ช่วงห้ามเวลา → ลบ
      else if(!g_rb.placed && tok && !SpreadBlocked(g_rp_spread_blk, bid, ask)) {
         if(BoxPassed(g_rb, bid, ask)) { g_rb.st[0] = BOX_CXL; g_rb.st[1] = BOX_CXL; }   // ราคาเลยจุด Stop ก่อนวาง → ยกเลิกกล่อง
         else if(BoxValid(g_rb, 0, bid, ask, stops) && BoxValid(g_rb, 1, bid, ask, stops)) { g_rb.placed = true; g_rb.lot = RpLot(); }
      }
   }
   if(BoxDone(g_rb)) ReplayBoxFinish();
}

// กล่องจำลองจบ → นับสถิติ
void ReplayBoxFinish() {
   if(!BoxAnyFill(g_rb)) g_rp_box_nf++;
   if(g_rb.st[0] == BOX_SL && g_rb.st[1] == BOX_SL) g_rp_box_2sl++;
   g_rb.active = false;
}

// ลบไม้ที่ปิดแล้วออกจากรายการที่ถือ
void ReplayPruneOpen() {
   int n = ArraySize(g_ropen), w = 0;
   for(int k = 0; k < n; k++) if(g_rt[g_ropen[k]].reason == RX_OPEN) g_ropen[w++] = g_ropen[k];
   if(w != n) ArrayResize(g_ropen, w);
}

// เหตุการณ์ตามเวลาระหว่าง tick ก่อนหน้า → tick นี้ (ราคาของ tick ก่อนหน้า): ตัดจบตามเวลา / ก่อนตลาดพัก / บังคับปิดสุดสัปดาห์
void ReplayTimeEvents(long msc) {
   if(!g_rp_have) return;
   for(int k = 0; k < ArraySize(g_ropen); k++) {
      int  i  = g_ropen[k];
      long wk = (g_rt[i].force_close > 0) ? (long)g_rt[i].force_close * 1000 : LONG_MAX;
      long dl = (long)g_rt[i].deadline * 1000;
      long at = (dl < wk) ? dl : wk;
      if(at > msc) continue;
      if(at < g_rt[i].msc_in) at = g_rt[i].msc_in;
      ReplayClose(i, at, (g_rt[i].dir == -1) ? g_rp_ask : g_rp_bid, (dl < wk) ? RX_TIME : RX_WEEK);
   }
   ReplayPruneOpen();
}

// ไม้ที่ถือด้วยราคา tick: ดึงโล่ตามแท่ง → SL / โล่ → TP (v18.78) → ไม้ขยายเวลา (กำไร > เกณฑ์: TP / แบ่งครึ่ง) → กำไรสูงสุด / ต่ำสุด / เฉลี่ย (ตัดจบตามเวลาอยู่ใน ReplayTimeEvents)
void ReplayManageTick(long msc, double bid, double ask, bool zok) {
   datetime t = (datetime)(msc / 1000);
   for(int k = 0; k < ArraySize(g_ropen); k++) {
      int    i   = g_ropen[k];
      int    d   = g_rt[i].dir;
      double fav = (d == -1) ? (g_rt[i].p_in - ask) : (bid - g_rt[i].p_in);
      double px  = (d == -1) ? ask : bid;
      if(g_rt[i].ext > 0) {   // ดึงโล่ตามแท่งที่ปิด + v18.78 ไล่ 1σ จากกำไรสูงสุด (เลยราคา = ชนโล่ทันที)
         double sh = ExtShieldAt(g_rt[i].sh0, d, g_rt[i].sbar, t);
         double tr = ExtTrailPx(g_rt[i].p_in, d, MathMax(g_rt[i].mfe, fav), g_rp_sig);
         if(tr > 0.0 && d * (tr - sh) > 0.0) sh = tr;
         if(d * (sh - g_rt[i].sl) >= ExtMoveMin()) { g_rt[i].sl = sh; g_lbl_ver++; }
      }
      if(d == -1 ? (ask >= g_rt[i].sl) : (bid <= g_rt[i].sl)) { ProfitAvgAdd(i, msc, fav); ReplayClose(i, msc, px, (g_rt[i].ext > 0) ? RX_SHIELD : RX_SL); continue; }
      if(g_rt[i].tp > 0.0 && (d == -1 ? (ask <= g_rt[i].tp) : (bid >= g_rt[i].tp))) { ProfitAvgAdd(i, msc, fav); ReplayClose(i, msc, px, RX_TP); continue; }   // v18.78 TP
      if(g_rt[i].ext == 0 && ExtPass(fav)) {   // v18.70: ไม้ขยายเวลา (ทันที) → โล่ + ยกเลิกเวลาตัดจบ | v18.78: TP + แบ่งครึ่ง
         bool brk = false;
         g_rt[i].ext = 1; g_rt[i].chk = fav;
         g_rt[i].sh0 = ExtShieldPx(g_rt[i].p_in, d); g_rt[i].sbar = BarStartOf(t);
         if(d * (g_rt[i].sh0 - g_rt[i].sl) > 0.0) g_rt[i].sl = g_rt[i].sh0;
         g_rt[i].loss = ReplayBarLoss(g_rt[i].msc_in);
         g_rt[i].tp   = ExtTPPx(g_rt[i].p_in, d, g_rt[i].loss, px);
         double part = SplitLot(g_rt[i].lot);
         if(part > 0.0) { g_rt[i].hlot = part; g_rt[i].hpx = px; g_rt[i].hmsc = msc; g_rp_bal += fav * part * g_contract; }
         g_rt[i].deadline = ExitDeadline((datetime)(g_rt[i].msc_in / 1000), true, brk); g_rt[i].brk = brk;
         g_lbl_ver++;
      }
      if(fav > g_rt[i].mfe) { g_rt[i].mfe = fav; g_rt[i].mfe_msc = msc; }
      if(fav < g_rt[i].mae) g_rt[i].mae = fav;
      ProfitAvgAdd(i, msc, fav);
   }
   ReplayPruneOpen();
}

// มีไม้จำลองที่เป็นไม้ขยายเวลาอยู่ไหม (→ งดล่า)
bool ReplayExtOpen() {
   if(!InpExtPauseHunt) return false;
   for(int k = 0; k < ArraySize(g_ropen); k++) if(g_rt[g_ropen[k]].ext > 0) return true;
   return false;
}

void ReplayTick(const MqlTick &tk) {
   double bid = tk.bid, ask = tk.ask;
   if(bid <= 0.0 || ask <= 0.0) return;
   long     msc = (long)tk.time_msc;
   datetime t   = (datetime)(msc / 1000);
   ReplayTimeEvents(msc);                 // A) ตัดจบตามเวลา / ปิดสุดสัปดาห์ (ราคาของ tick ก่อนหน้า)
   if(!ReplayBarFor(t)) return;           // B) แคช Z ของแท่งของ tick นี้
   double zr = 0.0, fit, sig, slp;
   bool   fl;
   bool   zok = ZAtPrice(g_rp_zc, bid, zr, fit, sig, fl, slp);
   if(zok) { g_rp_zr = zr; g_rp_ctr = g_rp_zc.ref + fit; g_rp_sig = sig; g_rp_slope = slp; }
   if(bid > g_rp_bhi) g_rp_bhi = bid;
   if(g_rp_blo <= 0.0 || bid < g_rp_blo) g_rp_blo = bid;
   if(ArraySize(g_ropen) > 0) ReplayManageTick(msc, bid, ask, zok);   // C) ไม้ที่ถือ
   // D) Stop จำลอง: ถูกเกี่ยวด้วยใบที่วางไว้ก่อน tick นี้ → อัปเดตขั้น / ยอด → ลบ / วาง / ขยับ (กติกาเดียวกับ EA จริง)
   bool   allowed = (GetTimeStateAt(t) == TS_OPEN) && !NearBreak(t) && !SpreadBlocked(g_rp_spread_blk, bid, ask) && !NearBarEnd(t);
   bool   bar_ok  = BarRangeOK(g_rp_bhi, g_rp_blo);
   double stops   = (double)SymbolInfoInteger(_Symbol, SYMBOL_TRADE_STOPS_LEVEL) * _Point;
   ReplayBoxTick(msc, t, bid, ask, stops);   // E) กล่อง 2 ฝั่ง (v18.75)
   bool   pause   = ReplayExtOpen() || g_rb.active;   // มีไม้ขยายเวลา / กล่องทำงาน → ลบ Stop + จบชุดล่าทุกชุด
   for(int h = 0; h < 2; h++) {   // 2 ฝั่ง ทำงานอิสระ
      int s = h;
      if(pause) { g_rh[h].on = false; if(g_rh[h].active) HuntEnd(g_rh[h]); continue; }
      if(g_rh[h].on && (s == 0 ? bid <= g_rh[h].op : ask >= g_rh[h].op)) {
         ReplayOpen(h, msc, (s == 0) ? bid : ask, bid);
         HuntFilled(g_rh[h]);
      }
      if(zok) HuntUpdate(g_rh[h], s, g_rp_zr, bid, ask, t, g_rp_hunt_seq, g_rp_zc);
      if(allowed && !bar_ok && HuntWant(g_rh[h]) && g_rp_blk_bar != g_rp_bar_t) { g_rp_blk_bar = g_rp_bar_t; g_rp_blk_n++; }
      bool hold = ReplayHold(s);   // v18.78 กันไม้ซ้อน: ถือไม้ล่าฝั่งนี้อยู่ = ยังไม่วาง Stop ขั้นใหม่
      if(hold && HuntWant(g_rh[h]) && (g_rp_stk_id[h] != g_rh[h].id || g_rp_stk_rung[h] != g_rh[h].rung)) { g_rp_stk_id[h] = g_rh[h].id; g_rp_stk_rung[h] = g_rh[h].rung; g_rp_stk_n++; }
      if(!(allowed && bar_ok && HuntWant(g_rh[h]) && !hold)) { g_rh[h].on = false; continue; }
      double p = ND(HuntStopPx(g_rh[h], s)), sl = ND(HuntSLPx(g_rh[h], s)), tp = 0.0;
      if(!HuntStopValid(s, p, sl, bid, ask, stops)) continue;
      if(g_rh[h].on && !HuntNeedMove(g_rh[h], s, p, sl, tp, msc)) continue;
      if(!g_rh[h].on) g_rh[h].olot = RpLot();   // v18.78 Lot ตามงบ ตอนวางใบใหม่
      g_rh[h].on = true; g_rh[h].op = p; g_rh[h].osl = sl; g_rh[h].otp = tp; g_rh[h].next_mod = msc + (long)InpStopModSec * 1000;
   }
   g_rp_bid = bid; g_rp_ask = ask; g_rp_msc = msc;
   g_rp_have = true;
   g_rp_ticks++;
}

string ReplayReasonName(int r) {
   switch(r) {
      case RX_SL:    return "SL";
      case RX_TIME:  return "ครบเวลา";
      case RX_WEEK:  return "ปิดสัปดาห์";
      case RX_SHIELD: return "โล่";
      case RX_TP:    return "TP";
   }
   return "ถืออยู่";
}

// ชื่อเหตุออกของไม้ i (ตัดจบเพราะตลาดพักมาก่อน = "ก่อนตลาดพัก")
string ReplayExitName(int i) {
   if(g_rt[i].reason == RX_TIME && g_rt[i].brk) return "ก่อนตลาดพัก";
   return ReplayReasonName(g_rt[i].reason);
}

string ReplayReasonCode(int r) {
   switch(r) {
      case RX_SL:    return "SL";
      case RX_TIME:  return "TIMEOUT";
      case RX_WEEK:  return "WEEKCLOSE";
      case RX_SHIELD: return "SHIELD";
      case RX_TP:    return "TP";
   }
   return "OPEN";
}

// มาร์กไม้จำลอง: ลูกศรเข้า + เส้นเข้า→ออก ทุกไม้ (ชี้ดูรายละเอียด) + ป้ายข้อความ (S/B#ชุด-ไม้ที่) เฉพาะไม้สุดท้ายของแท่ง (TF ตัดจบ)
//   สีลูกศร / ป้าย = สีของฝั่ง | เส้นเข้า→ออก (ประ) สีตามกำไร / ขาดทุน
void DrawReplayTrade(int i, bool show_text, int cnt, int nopen, double usd_bar) {
   bool     is_sell = (g_rt[i].dir == -1);
   bool     is_box  = (g_rt[i].box > 0);
   string   tag     = is_box ? StringFormat("%s#BOX%d-%d", (is_sell ? "S" : "B"), g_rt[i].box, g_rt[i].seq)
                             : StringFormat("%s#%d-%d", (is_sell ? "S" : "B"), g_rt[i].hunt, g_rt[i].seq);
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
   string tip = StringFormat("จำลอง %s %s STOP %.2f lot @ %s → ได้ %s (%s, %s ของแท่ง) | ยอด %s | SL %s | ตัดจบ %s | Z_reg ตอนเกี่ยว %+.2f",
                             tag, (is_sell ? "SELL" : "BUY"), g_rt[i].lot, DoubleToString(g_rt[i].p_order, _Digits), DoubleToString(g_rt[i].p_in, _Digits),
                             TimeToString(t_in, TIME_DATE|TIME_SECONDS), BarMinText(t_in), DoubleToString(g_rt[i].peak, _Digits), DoubleToString(g_rt[i].sl0, _Digits),
                             DeadlineTxt(g_rt[i].deadline, TIME_MINUTES|TIME_SECONDS), g_rt[i].zr_in);
   if(is_box) tip += StringFormat(" | กล่อง %d: รับไม้ต่อจากชุดล่า %d ที่ชน SL → จุดกลาง (SL นั้น) %s, SL = Stop อีกฝั่ง %s", g_rt[i].box, g_rt[i].hunt,
                                  DoubleToString(g_rt[i].rung_px, _Digits), DoubleToString(g_rt[i].sl_rung_px, _Digits));
   else tip += StringFormat(" | ขั้น Z_reg %.1f%s แตะที่ %s → SL ที่ขั้นถัดไป %s | ไม้เสียของชุดก่อนไม้นี้ %d | แท่งกว้าง %.0f", g_rt[i].rung_z,
                       (g_rt[i].capped ? StringFormat(" ⚠️ SL ติดเพดาน %.0f", InpMaxRisk_Pts) : ""),
                       DoubleToString(g_rt[i].rung_px, _Digits), DoubleToString(g_rt[i].sl_rung_px, _Digits), g_rt[i].loss_n, PriceToPts(g_rt[i].bar_rng));
   if(g_rt[i].ext > 0)
      tip += StringFormat(" | ไม้ขยายเวลา (กำไรตอนเริ่ม %+.0f) → โล่ล่าสุด %+.0f จุด (SL %s, ไล่ 1σ) | TP %s (ขาดทุนในแท่ง %.0f × %.1f)%s", PriceToPts(g_rt[i].chk),
                          PriceToPts(g_rt[i].dir * (g_rt[i].sl - g_rt[i].p_in)), DoubleToString(g_rt[i].sl, _Digits),
                          (g_rt[i].tp > 0.0 ? StringFormat("%s (%+.0f)", DoubleToString(g_rt[i].tp, _Digits), PriceToPts(g_rt[i].dir * (g_rt[i].tp - g_rt[i].p_in))) : "ไม่มี"),
                          PriceToPts(g_rt[i].loss), InpExtTPMult,
                          (g_rt[i].hlot > 0.0 ? StringFormat(" | ✂️ แบ่งปิด %.2f lot @ %s (%+.0f)", g_rt[i].hlot, DoubleToString(g_rt[i].hpx, _Digits), PriceToPts(g_rt[i].dir * (g_rt[i].hpx - g_rt[i].p_in))) : ""));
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

// สถิติ: ผลรวม / แยกฝั่ง / ตัดจบ vs SL / สถิติชุดล่า / ขั้นบันได
string ReplayStats() {
   int    n = 0, w = 0, c_sl = 0, c_tm = 0, c_wk = 0, c_sh = 0, c_tp = 0, tm_w = 0, streak = 0, max_streak = 0, op = 0, sn0 = 0, sn1 = 0;
   double tm_pts = 0.0, tm_usd = 0.0, sl_pts = 0.0, usd = 0.0, peak = 0.0, dd = 0.0, su0 = 0.0, su1 = 0.0;
   int    hsz = g_rp_hunt_seq + 1;
   int    hn[], hl[];
   double hu[], hz[];
   ArrayResize(hn, hsz); ArrayResize(hu, hsz); ArrayResize(hl, hsz); ArrayResize(hz, hsz);
   ArrayInitialize(hn, 0); ArrayInitialize(hu, 0.0); ArrayInitialize(hl, 0); ArrayInitialize(hz, 0.0);
   int    wz_n = 0, cp_n = 0, cp_w = 0;
   double cp_usd = 0.0;
   double wz_sum = 0.0;
   int    bxn = 0, bxw = 0;                                        // v18.75 กล่อง
   double bxu = 0.0, bxpk = 0.0, bxdd = 0.0, tot = 0.0, tpk = 0.0, tdd = 0.0;
   for(int i = 0; i < ArraySize(g_rt); i++) {
      if(g_rt[i].reason == RX_OPEN) { op++; continue; }
      if(!RDone(g_rt[i].reason)) continue;
      tot += g_rt[i].usd; if(tot > tpk) tpk = tot; if(tot - tpk < tdd) tdd = tot - tpk;   // รวมล่า + กล่อง (เรียงตามเวลาเข้า)
      if(g_rt[i].box > 0) {   // ไม้ของกล่อง: สถิติแยก
         bxn++; bxu += g_rt[i].usd; if(g_rt[i].usd > 0.0) bxw++;
         if(bxu > bxpk) bxpk = bxu;
         if(bxu - bxpk < bxdd) bxdd = bxu - bxpk;
         continue;
      }
      n++; usd += g_rt[i].usd;
      if(g_rt[i].usd > 0.0) { w++; streak = 0; }
      else if(++streak > max_streak) max_streak = streak;
      if(usd > peak) peak = usd;
      if(usd - peak < dd) dd = usd - peak;
      if(g_rt[i].side == 0) { sn0++; su0 += g_rt[i].usd; } else { sn1++; su1 += g_rt[i].usd; }
      int h = g_rt[i].hunt;
      if(h >= 0 && h < hsz) {
         hn[h]++; hu[h] += g_rt[i].usd;
         if(g_rt[i].pnl < 0.0) hl[h]++;
         if(g_rt[i].rung_z > hz[h]) hz[h] = g_rt[i].rung_z;
      }
      if(g_rt[i].pnl > 0.0) { wz_n++; wz_sum += g_rt[i].rung_z; }
      if(g_rt[i].capped) { cp_n++; cp_usd += g_rt[i].usd; if(g_rt[i].pnl > 0.0) cp_w++; }
      switch(g_rt[i].reason) {
         case RX_SL:    c_sl++; sl_pts += g_rt[i].pnl; break;
         case RX_TIME:  c_tm++; tm_pts += g_rt[i].pnl; tm_usd += g_rt[i].usd; if(g_rt[i].pnl > 0.0) tm_w++; break;
         case RX_WEEK:  c_wk++; break;
         case RX_SHIELD: c_sh++; break;
         case RX_TP:     c_tp++; break;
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
   string s = StringFormat("\n   REG %d ไม้ | ชนะ %.0f%% | กำไรสุทธิ $%+.2f | DD $%.2f | SL %d โล่ %d TP %d ครบเวลา %d ปิดสัปดาห์ %d | ถืออยู่ %d | ทุน $%.2f → $%.2f (Lot ตามงบ 0.01 / $%.0f)",
                           n, (n > 0 ? 100.0 * w / n : 0.0), usd, dd, c_sl, c_sh, c_tp, c_tm, c_wk, op, g_rp_bal0, g_rp_bal, InpLotBudget_USD);
   s += StringFormat("\n      SELL %d ไม้ $%+.2f | BUY %d ไม้ $%+.2f | ครบเวลา: กำไร %d / ขาดทุน-เสมอ %d เฉลี่ย %+.0f จุด ($%+.2f) | SL เฉลี่ย %+.0f จุด",
                     sn0, su0, sn1, su1, tm_w, c_tm - tm_w, (c_tm > 0 ? tm_pts / c_tm : 0.0), (c_tm > 0 ? tm_usd / c_tm : 0.0), (c_sl > 0 ? sl_pts / c_sl : 0.0));
   s += StringFormat("\n      ชุดล่าที่มีไม้ %d ชุด (สุทธิ ≥ 0: %d = %.0f%%) | ไม้ต่อชุด เฉลี่ย %.1f สูงสุด %d | เสียติดกันสูงสุด %d ไม้ | ชุดแย่สุด $%+.2f%s",
                     hc, hrec, (hc > 0 ? 100.0 * hrec / hc : 0.0), (hc > 0 ? (double)n / hc : 0.0), hmax, max_streak, hworst,
                     ((InpHuntMaxLoss_Pts > 0.0 || InpHuntMaxLosses > 0) ? StringFormat(" | หยุดชุด %d ครั้ง", g_rp_halts) : ""));
   s += StringFormat("\n      ขั้นบันได: ไม้เสียต่อชุด เฉลี่ย %.1f สูงสุด %d | ขั้นสูงสุดที่วางไม้ต่อชุด เฉลี่ย Z %.1f สูงสุด Z %.1f | ไม้กำไร %d ไม้ เข้าที่ขั้นเฉลี่ย Z %.2f | SL ติดเพดาน %d ไม้ ชนะ %d สุทธิ $%+.2f | กันไม้ซ้อน %d ขั้น",
                     (hc > 0 ? (double)lsum / hc : 0.0), lmax, (hc > 0 ? zsum / hc : 0.0), zmax, wz_n, (wz_n > 0 ? wz_sum / wz_n : 0.0), cp_n, cp_w, cp_usd, g_rp_stk_n);
   if(InpBoxOn || bxn > 0)
      s += StringFormat("\n   📦 กล่อง %d กล่อง (ไม่ถูกเกี่ยว %d | SL 2 ฝั่ง %d) | %d ไม้ ชนะ %.0f%% | $%+.2f | DD $%.2f || รวมล่า + กล่อง $%+.2f DD $%.2f",
                        g_rp_box_seq, g_rp_box_nf, g_rp_box_2sl, bxn, (bxn > 0 ? 100.0 * bxw / bxn : 0.0), bxu, bxdd, tot, tdd);
   return s;
}

// สรุป Tick Replay
string ReplayStatsText() {
   if(!InpShowReplay) return "";
   string s = StringFormat("🧪 Replay %d วัน: %s", InpReplayDays, g_rp_status) + ReplayStats();
   if(InpMinBarRange_Pts > 0.0) s += StringFormat("\n   กรองแท่งเล็ก (< %.0f จุด): งดวาง Stop %d แท่ง (ขณะมีชุดล่ารอ Stop)", InpMinBarRange_Pts, g_rp_blk_n);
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
   FileWriteString(h, "hunt_id,seq,side,time_in,stop_price,peak,price_in,lot,sl_init,sl_init_pts,exit_deadline,zreg_in,rung_z,rung_px,sl_rung_px,loss_count,sl_capped,bar_range_pts," +
                      "time_out,exit,hold_sec,pnl_pts,usd,profit_min_pts,profit_max_pts,profit_avg_pts,profit_max_sec,ext_n,chk_pnl_pts,shield_pts," +
                      "hunt_start_px,swing20_px,reg_mid_in,h1_zreg_in,h1_slope_pts,m15_slope_pts,sd_reg_pts\r\n");
   for(int i = 0; i < ArraySize(g_rt); i++) {
      if(!RDone(g_rt[i].reason) || g_rt[i].box > 0) continue;   // v18.75: ไม้ของกล่องไม่ลง CSV
      string ln = StringFormat("%d,%d,%s,%s,%s,%s,%s,%.2f,%s,%.0f,%s,%.3f,",
                               g_rt[i].hunt, g_rt[i].seq, (g_rt[i].dir == -1 ? "SELL" : "BUY"),
                               TimeToString((datetime)(g_rt[i].msc_in / 1000), TIME_DATE|TIME_SECONDS), DoubleToString(g_rt[i].p_order, _Digits),
                               DoubleToString(g_rt[i].peak, _Digits), DoubleToString(g_rt[i].p_in, _Digits), g_rt[i].lot,
                               DoubleToString(g_rt[i].sl0, _Digits), PriceToPts(MathAbs(g_rt[i].sl0 - g_rt[i].p_in)),
                               (g_rt[i].deadline >= FAR_TIME ? "-" : TimeToString(g_rt[i].deadline, TIME_DATE|TIME_SECONDS)), g_rt[i].zr_in);
      ln += StringFormat("%.1f,%s,%s,%d,%d,%.0f,", g_rt[i].rung_z, DoubleToString(g_rt[i].rung_px, _Digits),
                         DoubleToString(g_rt[i].sl_rung_px, _Digits), g_rt[i].loss_n, (g_rt[i].capped ? 1 : 0), PriceToPts(g_rt[i].bar_rng));
      ln += StringFormat("%s,%s,%d,%.0f,%.2f,%.0f,%.0f,%.0f,%d,%d,%.0f,%.0f,",
                         TimeToString((datetime)(g_rt[i].msc_out / 1000), TIME_DATE|TIME_SECONDS), ReplayReasonCode(g_rt[i].reason),
                         (int)((g_rt[i].msc_out - g_rt[i].msc_in) / 1000), g_rt[i].pnl, g_rt[i].usd,
                         PriceToPts(g_rt[i].mae), PriceToPts(g_rt[i].mfe), ProfitAvgPts(i), (int)((g_rt[i].mfe_msc - g_rt[i].msc_in) / 1000),
                         g_rt[i].ext, PriceToPts(g_rt[i].chk), (g_rt[i].ext > 0 ? PriceToPts(g_rt[i].dir * (g_rt[i].sl - g_rt[i].p_in)) : 0.0));
      // v18.71-72: คอลัมน์วิเคราะห์ (ช่องว่าง = ไม่มีข้อมูล)
      ln += StringFormat("%s,%s,%s,%s,%s,%.1f,%.0f\r\n",
                         DoubleToString(g_rt[i].spx, _Digits), (g_rt[i].swing > 0.0 ? DoubleToString(g_rt[i].swing, _Digits) : ""), DoubleToString(g_rt[i].mid, _Digits),
                         (g_rt[i].h1ok ? DoubleToString(g_rt[i].h1z, 3) : ""), (g_rt[i].h1ok ? DoubleToString(PriceToPts(g_rt[i].h1s), 1) : ""),
                         PriceToPts(g_rt[i].slope), PriceToPts(g_rt[i].sig));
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
      g_rp_bal0   = (InpReplayStartBal > 0.0) ? InpReplayStartBal : AccountInfoDouble(ACCOUNT_BALANCE);   // v18.78 ทุนจำลอง
      g_rp_bal    = g_rp_bal0;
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
      for(int i = 0; i < ArraySize(g_rt); i++) if(RDone(g_rt[i].reason) && g_rt[i].box == 0) done++;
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
   if(!g_z_valid) {
      if(ObjectFind(0, LABEL_LIVE_Z) >= 0) ObjectDelete(0, LABEL_LIVE_Z);
      g_live_z_text = "";
      return;
   }
   string text = StringFormat("R %+.2f | FR %+.1f ▶", g_z_reg, g_bar0_fr);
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
   ObjectSetInteger(0, LABEL_LIVE_Z, OBJPROP_COLOR, LiveZColor(g_z_reg));
   ObjectSetString(0,  LABEL_LIVE_Z, OBJPROP_TOOLTIP,
                   StringFormat("Z_reg %+.3f (กลาง %s, σ %.0f จุด) | FR %+.2f", g_z_reg, DoubleToString(g_center, _Digits), PriceToPts(g_sigma), g_bar0_fr));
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



// บรรทัดสถานะชุดล่าฝั่ง s บน Dashboard
string HuntLine(int s) {
   string side = (s == 0) ? "↑ SELL (ยอดเขา)" : "↓ BUY (ก้นเหว)";
   if(!g_h[s].active) return StringFormat("%s : รอ Z_reg %s%.1f", side, (s == 0 ? "≥ +" : "≤ −"), InpHuntStartZ);
   string st = StringFormat("%s : ล่าอยู่ ชุด %d (เริ่ม %s)", side, g_h[s].id, TimeToString(g_h[s].start, TIME_MINUTES));
   if(g_h[s].rung < 0) return st + " | รอแตะขั้นแรก";
   st += StringFormat(" | 🪜 ขั้น Z %s (แตะ %s) → ขั้นถัดไป Z %s @ %s (ห่าง %.0f) | ยอดในขั้น %s | ยอดชุด %s", RungTxt(g_h[s]), DoubleToString(g_h[s].rpx, _Digits), NextTxt(g_h[s]),
                      DoubleToString(g_h[s].npx, _Digits), PriceToPts(MathAbs(g_h[s].npx - g_h[s].rpx)), DoubleToString(g_h[s].e, _Digits), DoubleToString(g_h[s].top, _Digits));
   if(InpMaxRisk_Pts > 0.0 && g_h[s].armed && PriceToPts(MathAbs(HuntSLRaw(g_h[s], s) - HuntStopPx(g_h[s], s))) > InpMaxRisk_Pts + 0.5)
      st += StringFormat(" | ⚠️ SL ติดเพดาน %.0f (ขั้นถัดไปไกลกว่า)", InpMaxRisk_Pts);
   st += StringFormat(" | ไม้ชุดนี้ %d เสีย %d%s", g_h[s].fills, g_h[s].losses, (InpHuntMaxLosses > 0 ? StringFormat(" / %d", InpHuntMaxLosses) : ""));
   st += StringFormat(" | สุทธิชุด %+.0f", PriceToPts(g_h[s].net));
   if(g_h[s].halt) return st + StringFormat(" | ⛔ หยุดชุด: เสีย %d ไม้ / ขาดทุนสะสม %.0f จุด (รอจบชุด Z_reg ≤ %.1f)", g_h[s].losses, PriceToPts(MathMax(0.0, -g_h[s].net)), InpHuntEndZ);
   if(g_h[s].tk != 0)      st += StringFormat(" | 📌 Stop %s SL %s", DoubleToString(g_h[s].op, _Digits), DoubleToString(g_h[s].osl, _Digits));
   else if(!g_h[s].armed)  st += " | ⏳ ขั้นนี้เข้าไม้แล้ว รอขั้นถัดไป";
   else if(g_hold[s])      st += " | ⏳ รอไม้เดิมปิด (ฝั่งนี้ถือไม้ล่าอยู่ → ยังไม่วาง Stop ขั้นนี้)";
   else                    st += " | รอวาง Stop " + DoubleToString(HuntStopPx(g_h[s], s), _Digits) + " (ติดสเปรด / เวลา / ใกล้ตลาดพัก / แท่งเล็ก / วินาทีท้ายแท่ง / ราคาเลยจุด Stop)";
   return st;
}

// v18.75 บรรทัดกล่อง 2 ฝั่งบน Dashboard
string BoxLine() {
   if(!InpBoxOn) return "";
   if(!g_box.active) {
      string a = "";
      for(int k = 0; k < ArraySize(g_barm); k++) a += StringFormat(" | %s #%I64u SL %s", SideTxt(g_barm[k].side), g_barm[k].tk, DoubleToString(g_barm[k].sl, _Digits));
      return StringFormat("📦 กล่อง 2 ฝั่ง (Stop ± %.0f จาก SL ของไม้ล่า, SL = Stop อีกฝั่ง, Magic %I64d) : %s\n", InpBoxDist_Pts, BoxMagic(),
                          (a == "" ? "รอไม้ล่าที่ถือข้ามแท่งปิด" : "เตรียมไว้ (ชน SL = เปิดกล่อง)" + a));
   }
   return StringFormat("📦 กล่อง %d (ไม้ล่า %s ชุด %d ชน SL %s) : กลาง %s | BUY STOP %s %s | SELL STOP %s %s%s | ⏸️ งดล่า\n", g_box.id, SideTxt(g_box.hside), g_box.hunt,
                       TimeToString(g_box.t0, TIME_MINUTES|TIME_SECONDS), DoubleToString(g_box.mid, _Digits), DoubleToString(g_box.bp, _Digits), BoxLiveTxt(1),
                       DoubleToString(g_box.sp, _Digits), BoxLiveTxt(0), (BoxAnyFill(g_box) ? "" : " | ลบถ้าไม่ถูกเกี่ยว " + TimeToString(BoxExpiry(g_box), TIME_MINUTES|TIME_SECONDS)));
}
string BoxLiveTxt(int s) { return (g_box.st[s] == BOX_WAIT) ? (g_box.tk[s] != 0 ? "📌 วางแล้ว" : "รอวาง") : BoxStTxt(g_box.st[s]); }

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
         st = StringFormat(" | สูงสุด %+.0f", PriceToPts(g_pm[k].mfe));
         if(g_pm[k].ext > 0) st += StringFormat(" | 🛡️ ไม้ขยายเวลา โล่ %+.0f | TP %s%s", PriceToPts((is_buy ? 1 : -1) * (g_pm[k].shield - open)),
                                             (g_pm[k].tp > 0.0 ? StringFormat("%+.0f", PriceToPts((is_buy ? 1 : -1) * (g_pm[k].tp - open))) : "ไม่มี"),
                                             (g_pm[k].half == 1 ? " | ✂️ รอแบ่งครึ่ง" : ""));
         if(g_pm[k].deadline < FAR_TIME)
            st += StringFormat(" | ⏱️ ตัดจบ %s (อีก %s)", TimeToString(g_pm[k].deadline, TIME_MINUTES|TIME_SECONDS), FormatDuration(left > 0 ? left : 0));
         break;
      }
      out += StringFormat("\n  #%I64u %s %s %.2f @ %s | กำไร %+.0f จุด | SL %s | ถือ %s%s", ticket, PositionGetString(POSITION_COMMENT),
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
   string msg = StringFormat("=== 📊 7-Lines Counter EA v18.78 (Z2.5) — REG (Z_reg, Magic %I64d) — Stop ขั้นบันได Z (เริ่ม Z ≥ %.1f ทุก %.1f Z ห่างขั้น ≥ %.0f | แท่ง ≥ %.0f | งด Stop %d วิท้ายแท่ง | จบ Z ≤ %.1f | Stop ห่างยอดในขั้น %.0f | SL ขั้นถัดไป ± %.0f (เพดาน %s) | ถือไม้ล่าอยู่ = ไม่วางขั้นใหม่ | Lot %.2f (0.01 / $%.0f) | ตัดจบ: ถือครบ %d นาที / ก่อนตลาดพัก %d วิ | ไม้ขยายเวลา: กำไร > %.0f → โล่ %.0f +%.0f/แท่ง + ไล่ 1σ, TP %.1f× ขาดทุนในแท่ง, lot > %.2f แบ่งครึ่ง | หยุดชุด: เสีย %s ไม้ / ขาดทุนสะสม %s) ===\n",
                             InpMagic,
                             InpHuntStartZ, InpRungStep_Z, InpRungMinGap_Pts,
                             InpMinBarRange_Pts, InpNoStopBarEnd_Sec,
                             InpHuntEndZ, InpStopDist_Pts, InpSLBuffer_Pts, (InpMaxRisk_Pts > 0.0 ? DoubleToString(InpMaxRisk_Pts, 0) : "ไม่จำกัด"), LiveLot(), InpLotBudget_USD,
                             InpExitMinutes, InpExitBeforeBreak_Sec, InpExtMinProfit_Pts, InpExtShieldStep_Pts, InpExtShieldBarStep_Pts, InpExtTPMult, SPLIT_MIN_LOT,
                             (InpHuntMaxLosses > 0 ? IntegerToString(InpHuntMaxLosses) : "ไม่จำกัด"),
                             (InpHuntMaxLoss_Pts > 0.0 ? DoubleToString(InpHuntMaxLoss_Pts, 0) : "ไม่จำกัด"));
   msg += g_z_valid ? StringFormat("Z (%s, %d) : Z_reg %+.2f (กลาง %s, σ %.0f จุด%s)\n",
                                   EnumToString(InpZ_Timeframe), InpZ_Period, g_z_reg, DoubleToString(g_center, _Digits), PriceToPts(g_sigma),
                                   (g_sigma_floor ? " พื้น" : ""))
                    : "Z : รอข้อมูลแท่งเทียน...\n";
   if(InpMinBarRange_Pts > 0.0) {
      bool bok = BarRangeOK(g_bar0_hi, g_bar0_lo);
      msg += StringFormat("แท่ง %s นี้ : กว้าง %.0f / %.0f จุด %s\n", StringSubstr(EnumToString(InpZ_Timeframe), 7),
                          (g_bar0_hi > 0.0 && g_bar0_lo > 0.0 ? PriceToPts(g_bar0_hi - g_bar0_lo) : 0.0), InpMinBarRange_Pts,
                          (bok ? "✅ วาง Stop ได้" : "⛔ งดวาง Stop (แท่งเล็ก)"));
   }
   for(int h = 0; h < 2; h++) msg += HuntLine(h) + "\n";
   msg += BoxLine();
   msg += StringFormat("ไม้ที่ถือ : SELL %d / BUY %d | สเปรด %.0f / %.0f จุด%s\n", pc[0], pc[1], PriceToPts(ask - bid), InpMaxSpread_Pts,
                       (g_spread_blk ? " ⛔ สเปรดกว้าง: ลบ Stop ชั่วคราว (ยอดยังจดต่อ)" : ""));
   if(InpShowH1Band) msg += StringFormat("แถบ H1 (|Z| ≥ %.1f, %d วัน, บีบเป็นแท่ง M15) : %d แถบ | แท่งนี้ %s\n", InpH1BandZ, InpH1BandDays, g_h1b_n, (g_h1b_now == "" ? "รอข้อมูล H1" : g_h1b_now));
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
   if(InpMidLineBars < 1 || InpMidLineBars > 5000) { Print("❌ InpMidLineBars ต้องอยู่ระหว่าง 1-5000"); return(INIT_PARAMETERS_INCORRECT); }
   if(InpReplayDays < 1 || InpReplayDays > 180) { Print("❌ InpReplayDays ต้องอยู่ระหว่าง 1-180"); return(INIT_PARAMETERS_INCORRECT); }
   if(InpH1BandDays < 1 || InpH1BandDays > 120 || InpH1BandZ <= 0.0) { Print("❌ แถบ H1: ย้อนหลัง 1-120 วัน, เกณฑ์ Z > 0"); return(INIT_PARAMETERS_INCORRECT); }
   if(InpHuntStartZ <= 0.0 || InpHuntEndZ >= InpHuntStartZ || InpRungStep_Z <= 0.0 || InpRungMinGap_Pts < 0.0 || InpStopDist_Pts <= 0.0 || InpSLBuffer_Pts < 0.0 || InpLotBudget_USD <= 0.0 || InpLotMax < 0.0 ||
      InpStopModStep_Pts < 0.0 || InpStopModSec < 0 || InpHuntMaxLosses < 0) {
      Print("❌ ต้องเป็น: เริ่มล่า Z > 0, จบชุด Z < เริ่มล่า Z, ขั้น Z > 0, ห่างขั้นขั้นต่ำ ≥ 0, ระยะ Stop > 0, กันชน SL ≥ 0, งบต่อ 0.01 lot > 0, Lot สูงสุด ≥ 0, ระยะ / เวลาขยับ Stop ≥ 0, หยุดชุดเมื่อเสียครบ ≥ 0 ไม้");
      return(INIT_PARAMETERS_INCORRECT);
   }
   if(InpMaxRisk_Pts < 0.0 || (InpMaxRisk_Pts > 0.0 && InpMaxRisk_Pts < 100.0) || InpMinBarRange_Pts < 0.0 || InpNoStopBarEnd_Sec < 0) {
      Print("❌ เพดาน SL ต้องเป็น 0 (ไม่จำกัด) หรือ ≥ 100 จุด | ขนาดแท่งขั้นต่ำ ≥ 0 | งด Stop ท้ายแท่ง ≥ 0 วินาที");
      return(INIT_PARAMETERS_INCORRECT);
   }
   if(InpExitMinutes < 1 || InpExitBeforeBreak_Sec < 0 || PeriodSeconds(InpExit_Timeframe) <= 0 || PeriodSeconds(InpExit_Timeframe) > (int)DAY_SEC) {
      Print("❌ ตัดจบ: ถือ ≥ 1 นาที, วินาทีก่อนตลาดพัก ≥ 0, TF จัดกลุ่มป้ายไม่เกิน D1");
      return(INIT_PARAMETERS_INCORRECT);
   }
   if(InpExtMinProfit_Pts < 0.0 || InpExtShieldStep_Pts < 0.0 || InpExtShieldBarStep_Pts < 0.0 || InpExtTPMult < 0.0 || InpReplayStartBal < 0.0) {
      Print("❌ ไม้ขยายเวลา: กำไรขั้นต่ำ / โล่แรก / ดึงโล่ต่อแท่ง / ตัวคูณ TP ต้อง ≥ 0 | ทุนจำลอง ≥ 0");
      return(INIT_PARAMETERS_INCORRECT);
   }
   if(InpBoxDist_Pts <= 0.0) { Print("❌ กล่อง 2 ฝั่ง: ระยะ Stop จากจุดกลาง > 0 จุด"); return(INIT_PARAMETERS_INCORRECT); }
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
   g_hold[0] = false; g_hold[1] = false;
   g_spread_blk = false; g_ext_pause = false; g_del_retry = 0; g_last_tick_msc = 0; g_tick_local = 0; g_heavy_ms = 0;
   g_hunt_seq = 0;
   HuntRestore();
   ArrayResize(g_pm, 0);
   ArrayResize(g_zl_names, 0); ArrayResize(g_zl_times, 0); g_barz_bar = 0; g_lbl_ver = 0; g_lay_sig = ""; g_ml_bar = 0;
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
   BoxLiveSync(now, ts, g_last_tick_msc, tk.bid, tk.ask);   // v18.75 (ก่อนชุดล่า → งดล่าทันทีที่เปิดกล่อง)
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
      BoxLiveSync(now, ts, now_msc, bid, ask);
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

// ดีลเปิดของ EA → Stop ของชุดล่าถูกเกี่ยว (ขั้นนี้ใช้แล้ว)
void OnTradeTransaction(const MqlTradeTransaction &trans, const MqlTradeRequest &request, const MqlTradeResult &result) {
   if(trans.type != TRADE_TRANSACTION_DEAL_ADD || trans.deal == 0 || !HistoryDealSelect(trans.deal)) return;
   if(HistoryDealGetInteger(trans.deal, DEAL_MAGIC) != InpMagic || HistoryDealGetString(trans.deal, DEAL_SYMBOL) != _Symbol) return;   // ไม้ของกล่อง (v18.75) ไม่เกี่ยว
   if(HistoryDealGetInteger(trans.deal, DEAL_ENTRY) != DEAL_ENTRY_IN) return;
   int   s   = (HistoryDealGetInteger(trans.deal, DEAL_TYPE) == DEAL_TYPE_SELL) ? 0 : 1;
   int   h   = s;
   ulong ord = (ulong)HistoryDealGetInteger(trans.deal, DEAL_ORDER);
   if(ord == 0 || (ord != g_h[h].tk && ord != g_h[h].gone)) return;
   g_last_status = FillMsg(g_h[h], s) + " @ " + DoubleToString(HistoryDealGetDouble(trans.deal, DEAL_PRICE), _Digits);
   Print(g_last_status);
   HuntFilled(g_h[h]);
}
//+------------------------------------------------------------------+

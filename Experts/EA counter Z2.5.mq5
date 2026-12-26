//+------------------------------------------------------------------+
//|                                       Seven_Lines_Counter_EA.mq5 |
//|      Z Rung-Ladder Stop EA for XAUUSD (v18.94, Z2.5, REG only)   |
//+------------------------------------------------------------------+
//
// 🎯 นิยามระบบ (EA counter Z2.5 v18.94 = Counter EA v18.66 + ไม้ขยายเวลาแบบใหม่ของ Seven_Lines v18.70 + เส้น REG บนกราฟ + FR | v18.71: ระบบเดียว REG — เอาระบบ SMA ออกทั้งหมด + CSV เพิ่มคอลัมน์วิเคราะห์ | v18.72: กรองระยะโยน < 4.5σ | v18.73: กรองเทรนด์ REG | v18.74: เอากรองเทรนด์ / ระยะโยนออกทั้งหมด | v18.75: กล่อง 2 ฝั่ง | v18.76: กล่องรับไม้ต่อจากชุดล่าที่ชน SL | v18.77: อายุกล่องอิงแท่ง M15 | v18.78: กันไม้ซ้อน + Lot ตามงบ + ไม้ขยายเวลาไล่ 1σ / TP 5× ขาดทุนในแท่ง / แบ่งครึ่ง (เอาออกด้วย Z 1.5 ออก) | v18.79: ไม้ขยายเวลาตามแท่ง (High / Low ใหม่) + โล่กันทุน, เอาโล่ไล่ / TP / แบ่งครึ่ง / Lot ตามงบออก | v18.80: โล่กันทุนตาม R + SL ตามแท่ง | v18.81: ไม้ขยายเวลาแบบ v18.66 (ครบ 60 นาที กำไร > 10,000 → +30 นาที สูงสุด 3 ครั้ง, โล่ +3,000 ต่อครั้ง) + ออกด้วย Z 1.0 — เอาของ v18.79-80 ออก | v18.82: TF H1, กล่องอายุ 5 นาที, SL = ขั้นถัดไปพอดี (ไม่มีระยะเผื่อ), ซ้อนไม้ได้ (เอากันไม้ซ้อนของ v18.78 ออก) | v18.83: SL ของ SELL = ขั้นถัดไป + สเปดที่วัดตอนวาง / ขยับ Stop (ชน SL เมื่อ Bid ถึงขั้น), BUY = ขั้นถัดไปพอดี | v18.84: กลับมาเทรด M15, กล่อง 2 ฝั่งเปิดเฉพาะตอนไม้ล่าชน SL แล้ว Z_reg ทิศเดียวกับไม้ ≥ 2.5 ทั้ง M15 และ H1 (อาจเกิดเทรนด์) | v18.85: M15 = ผ่านเพราะไม้มาจากชุดล่า (Z แท่งใหม่ถูกคิดใหม่ → เช็คตอนชน SL แทบไม่ผ่าน), H1 = Z ทิศเดียวกับไม้เคยถึง 2.5 ตั้งแต่เตรียมกล่องจนชน SL | v18.86: ชุดล่าแบบใหม่ ไม่มีขั้นบันได — Z ≥ 2.5 วาง Stop ไล่ยอดห่าง 1,000, ถูกเกี่ยวแล้ว SL = Z สูงสุดในแท่ง + 0.1, ไม้ปิด = ไล่รอบใหม่ | v18.87: จัดการกำไรแบบใหม่ — กำไร > 3,000 โล่ +500, กำไรสูงสุด > 6,000 แล้วเสียกำไร ≥ 45% = ตัดจบ, ปิดทุกไม้ก่อนตลาดพักรายวัน 60 วิ / ก่อนปิดสัปดาห์ 30 นาที — เอาตัดจบ 60 นาที / ไม้ขยายเวลา / ออกด้วย Z / งดล่าระหว่างมีไม้ขยายเวลาออก | v18.88: เอาตัดจบเมื่อเสียกำไรออก, โล่เป็นกำไร > 10,000 → +1,000, ตัดจบเมื่อราคาแตะเส้น Z (Z = 0) ถ้าเส้นอยู่ฝั่งกำไรตอนเข้า | v18.89: มีไม้ที่โล่แล้ว = งดล่า + งดกล่อง จนกว่าไม้นั้นปิด | v18.90: Lot 0.02, แตะเส้น Z ตอนกำไร > 10,000 = ปิดครึ่งแรก + โล่ +5,000 + TP2 ที่ Z ตรงข้ามกับ Z ตอนเข้า, กำไรไม่ถึง = ปิดทั้งไม้ | v18.91: โหมด Lot — หลัก = Lot 0.01 ปิดทั้งไม้ที่ Z 0.0, ปิดครึ่ง = Lot 0.02 + ปิดครึ่ง / TP2 แบบ v18.90 | v18.92: ลองเริ่ม / จบชุดล่าด้วย Z + FR | v18.93: ยกเลิก Z + FR ของ v18.92 (ทดสอบไม่ผ่าน) → กลับเป็นแบบ v18.91 | v18.94: โหมดหลักแตะเส้น Z = ไล่จี้ SL 3,000 ทุก 3 วิ + ตัดจบฉุกเฉินตอนแท่งที่เข้าปิด (ไส้ / กำไร))
//    Stop ไล่ยอดห่าง 1,000 เมื่อ Z_reg ≥ 2.5, SL = Z สูงสุดในแท่ง + 0.1 (เพดาน 10,000) + กรองแท่ง ≥ 3,000
//    v18.88 จัดการกำไร: กำไร > 10,000 → โล่ (SL = ราคาเข้า + 1,000) | ราคาแตะเส้น Z (Z_reg = 0): กำไร > 10,000 = ปิดครึ่ง + โล่ +5,000 + TP2 ที่ −Z ตอนเข้า, ไม่ถึง = ปิดทั้งไม้ | มีไม้โล่แล้ว = งดล่า + งดกล่อง
//    Magic ค่าเริ่มต้น 880200 (ไม่ชนกับ Seven_Lines_Counter_EA) ประวัติทุกเวอร์ชันอยู่ใน README.md
// 📏 หน่วย "จุด" ทุก input = จุดของราคาทศนิยม 3 ตำแหน่ง (0.001) → 1,000 จุด = 1.000 $ (โบรก 2 ตำแหน่ง แปลงให้อัตโนมัติ)
//  ล่ายอดเขา / ก้นเหวเมื่อ Z สุดขั้ว: Stop สวนกลับไล่ยอด → ยอดยังไปต่อ = ชน SL เมื่อได้ Z สูงสุดใหม่ (นับไม้เสีย)
//  แล้วไล่ Stop รอบใหม่ วนจนกว่าจะเจอยอดจริง
//
// 📐 Z-Score (TF ของ Z, 20 แท่ง, รวมแท่งปัจจุบันที่ราคา Bid)
//  • Z_reg = (ราคา − เส้นถดถอยเชิงเส้น) / max(StdDev รอบเส้นถดถอย, 0.5 × StdDev ของส่วนต่างราคาต่อแท่ง)
//  • FR (Z_float REG, v18.69) = (ราคาเปิดแท่ง − เส้นถดถอยตอนเปิดแท่ง) ÷ ตัวหาร Z_reg = Z_reg ณ ราคาเปิด — แสดงผลอย่างเดียว (ป้ายบนแท่ง / ป้าย Z สด)
//
// 🔀 ระบบเดียว: REG (v18.71 เอาระบบ SMA ออก) — เริ่ม / SL / จบชุด ดู Z_reg | Magic = InpMagic | คอมเมนต์ "R-"
//  • ชุดล่าฝั่งบน + ฝั่งล่าง (2 ชุด, Stop รอพร้อมกันได้สูงสุด 2 ใบ) | สีบนกราฟแยกตามฝั่ง (ลูกศร / ป้ายไม้ / เส้นยอด-Stop-SL)
//
// 🎯 ชุดล่า (v18.86 ไม่มีขั้นบันได) (แยกฝั่ง: บน = SELL ที่ยอดเขา / ล่าง = BUY ที่ก้นเหว)
//  • เริ่มชุด: Z_reg (ทิศของฝั่ง) ≥ 2.5 → วาง Stop ไล่ยอดทันที
//  • Sell Stop = Bid สูงสุดตั้งแต่เริ่มไล่ (เริ่มชุด / ไล่รอบใหม่) − 1,000 | Buy Stop = Ask ต่ำสุด + 1,000 | ไม่มี TP
//    - Stop เลื่อนเมื่อยอดเลื่อน ≥ 50 จุด ไม่ถี่กว่า 1 ครั้ง / วินาที
//  • SL ระหว่างรอ = SL สำรองที่เพดาน (Stop ± 10,000, เลื่อนตาม Stop) — ไม่คิด Z ทุก tick (ลด CPU)
//  • ถูกเกี่ยว → คิด SL ครั้งเดียวแล้วแก้ SL ของไม้: Z สูงสุดในแท่งปัจจุบัน (= Z ที่ High / Low ของแท่งถึงตอนนั้น) + 0.1 → ราคาที่ Z เท่านั้น
//    - SELL + สเปดตอนเกี่ยว (ชน SL ด้วย Ask → ชนตอน Bid ถึง Z นั้นพอดี) | BUY พอดี | ห่างราคาเข้าไม่เกิน 10,000 (เพดาน)
//    - ชน SL = ได้ Z สูงสุดใหม่ (ถูกเกี่ยวในแท่งใหม่ = Z ถูกคิดใหม่ → SL ใกล้ขึ้น = อาจเป็นเทรนด์ → ส่งให้กล่องประเมิน)
//    - แก้ SL ไม่สำเร็จ → ลองใหม่ทุก 1 วินาที (ไม้ยังมี SL สำรองคุม)
//  • ชุดเดียวกันถือทีละ 1 ไม้: ไม้ของชุดปิด (ชน SL / โล่ / ตัดจบ / แบบอื่น) → ไล่ Stop รอบใหม่ทันทีจากราคาตอนนั้น
//  • ซ้อนไม้ข้ามชุดได้ (v18.82): ชุดเก่าจบแต่ไม้ยังถือ → ชุดใหม่วาง Stop ได้
//  • ไม้ปิดขาดทุน (ชน SL หรือปิดแบบอื่นแล้วขาดทุน) = นับไม้เสียของชุด | หยุดชุดเมื่อเสียครบ N ไม้ / ขาดทุนสะสม ≥ X (0 = ไม่จำกัด)
//  • จบชุดล่า: Z_reg กลับมา ≤ 2.0 (v18.61, เดิม 1.0) → ลบ Stop ที่รอ + ล้างยอด / ไม้เสีย (ไม้ที่ถืออยู่ถือต่อจนชน SL / ครบเวลา)
//  • Lot 0.01 ทุกไม้ (v18.79 เอา Lot ตามงบ / แบ่งครึ่งของ v18.78 ออก) | สเปรดเกิน 400 → ลบ Stop ชั่วคราว (ยอดยังจดต่อ, วางคืนเมื่อสเปรด ≤ 80%)
//  • ช่วงห้ามเข้าหลังตลาดเปิด / ก่อนตลาดปิดสัปดาห์ / 60 วินาทีก่อนตลาดพัก (รายวัน) / ระหว่างตลาดพัก → ไม่มี Stop
//  • กรองแท่ง (v18.30): แท่ง (TF ของ Z) ที่กำลังวิ่งกว้าง (High − Low) < 3,000 จุด (v18.61, เดิม 10,000) → งดวาง Stop (ยอดยังนับต่อ) ถึงเกณฑ์แล้วผ่านทั้งแท่ง
//  • งดวาง Stop 2 วินาทีสุดท้ายของแท่ง (TF ของ Z) (v18.50)
//  • v18.72-74: ไม่มีกรองระยะโยน / กรองเทรนด์ (v18.72 ใช้ระยะโยน < 4.5σ, v18.73 ใช้ทิศเส้น REG — Replay 180 วัน ช่วงข้อมูลที่ไม่เคยใช้ยังขาดทุนทั้งคู่ → v18.74 เอาออก)
//
// 💰 จัดการกำไร (v18.88, ทุกไม้ ทั้งชุดล่าและกล่อง, ไม่มี TP) — v18.88 เอาตัดจบเมื่อเสียกำไร 45% (v18.87) ออก
//  • กำไร = ราคาปิดจริงเทียบราคาเข้า (SELL = Ask / BUY = Bid)
//  • โล่: กำไร > 10,000 จุด → ย้าย SL ไปราคาเข้า + 1,000 จุด (ครั้งเดียว, ย้ายเฉพาะเมื่อดีกว่า SL เดิม)
//  • v18.91 โหมด Lot (InpLotMode): หลัก (ค่าเริ่มต้น) = Lot InpLot (0.01), แตะเส้น Z → ไล่จี้ SL (v18.94, เดิมปิดทั้งไม้)
//      ปิดครึ่ง = Lot 2 × InpLot (0.02), แตะเส้น Z → ทำตามด้านล่าง | เปลี่ยนโหมด: Lot ใหม่ใช้กับไม้ที่เปิดหลังจากนั้น, กฎเส้น Z ใช้ตามโหมดปัจจุบันกับทุกไม้
//  • ที่เส้น Z: Z_reg (TF ของ Z, แท่งปัจจุบัน, ที่ Bid) แตะเส้น REG = Z 0.0 (InpExitZ) → โหมดหลัก = ไล่จี้ SL ห่าง 3,000 ทุก 3 วิ (v18.94) | โหมดปิดครึ่ง = เช็คกำไรตอนนั้น (v18.90)
//      กำไร > 10,000 (InpHalfMinProfit_Pts) → ปิดครึ่งแรก + ดึงโล่ (SL) มาที่ราคาเข้า + 5,000 (InpHalfLock_Pts)
//        ครึ่งหลัง: TP2 ที่ Z ตรงข้ามกับ Z ตอนเข้า (เข้าที่ Z 2.8 → TP2 ที่ Z −2.8, EA เฝ้าทุก tick ไม่วาง TP ที่โบรก)
//        ออกด้วย TP2 / ชนโล่ +5,000 / บังคับปิดก่อนตลาดพัก / ปิดสัปดาห์ (กฎเส้น Z ไม่ทำซ้ำ) | แบ่งครึ่งไม่ได้ (Lot เล็กเกิน) = ปิดทั้งไม้
//      กำไร ≤ 10,000 → ปิดทั้งไม้ที่ราคาตลาดทันที
//      SELL: Z ≤ 0.0 / BUY: Z ≥ 0.0 | ใช้เฉพาะไม้ที่ตอนเข้าเส้นอยู่ฝั่งกำไร (SELL เข้าที่ Z > 0 / BUY เข้าที่ Z < 0)
//      ไม้ล่าใช้ได้เสมอ | ไม้กล่องที่เส้นอยู่ฝั่งขาดทุน (เช่น BUY เหนือเส้น) ไม่ใช้ → ปล่อยให้ SL ทำงาน
//  • ชนโล่ / ปิดที่เส้น Z / ปิดครึ่ง / TP2 ไม่ใช่ "ชน SL": ไม้ล่า = ไม่เปิดกล่อง (ไม้ที่โล่แล้วถูกยกเลิกการเตรียมกล่อง) | ไม้ของกล่อง = ปิดแบบไม่ชน SL → ลบ Stop อีกฝั่ง กล่องจบ กลับมาล่า
//  • v18.89 มีไม้ที่โล่แล้วถืออยู่ (ไม้ล่าหรือไม้กล่อง) → งดล่าทั้ง 2 ฝั่ง (ลบ Stop ที่รอ + จบชุดล่า) + งดกล่อง
//      (ยกเลิกการเตรียม / ไม่เปิดกล่องใหม่ / กล่องที่ยังไม่ถูกเกี่ยว = ลบ Stop) จนกว่าไม้นั้นปิด → กลับมาล่า (เริ่มชุดใหม่เมื่อ Z ถึง 2.5)
//  • ไม้ของชุดล่าปิด (เหตุใดก็ได้) → ถ้ายังอยู่ในชุดล่า (Z > 2.0) และไม่งดล่า ไล่ Stop รอบใหม่ตามปกติ (v18.86)
//  • v18.94 ไล่จี้ SL: SELL SL = Ask + ระยะ / BUY SL = Bid − ระยะ ดึงทุก N วิ ขยับเฉพาะเมื่อดีกว่า SL เดิม (ไม่ถอย) | 2 กฎพร้อมกัน = ใช้ระยะที่แคบกว่า
//      แตะเส้น Z (โหมดหลัก) = 3,000 ทุก 3 วิ (InpTrail_Pts / InpTrail_Sec) | หลังแท่งที่เข้าปิด = 2,000 ทุก 1 วิ (InpWickTrail_Pts / InpWickTrail_Sec)
//      มีไม้ไล่จี้ถืออยู่ = งดล่า + งดกล่อง (แบบไม้โล่) | ชน SL ไล่จี้ ไม่ใช่ "ชน SL" (ไม่เปิดกล่อง)
//  • v18.94 ตัดจบฉุกเฉิน (ไม้ล่าเท่านั้น, ประเมินครั้งเดียวตอนแท่ง (TF ของ Z) ที่เข้าปิด, ไม้ที่โล่แล้ว = ยกเว้น):
//      นิยามสวนกลับที่ปลายยอด → ราคาเข้าต้องอยู่ในไส้ของแท่งนั้น: SELL ≥ max(Open, Close) / BUY ≤ min(Open, Close) — ไม่อยู่ในไส้ → ตัดจบทันที
//      อยู่ในไส้: กำไร 1 - 3,000 (InpWickCut_Pts) → ตัดจบ | > 3,000 → ไล่จี้ SL ห่าง 2,000 ทุก 1 วิ | ≤ 0 → ถือต่อ
//      ตัดจบ = ปิดที่ราคาตลาด (tick แรกของแท่งใหม่) ไม่ใช่ "ชน SL" | รีสตาร์ท: ไม้ที่แท่งเข้าปิดไปแล้ว = ประเมินย้อนด้วยแท่งนั้นทันที
//  • บังคับปิดทุกไม้ 60 วินาทีก่อนตลาดพักรายวัน (หาจาก Session ของโบรก, ช่วงนี้ไม่วาง Stop ด้วย) + ปิดทุกไม้ / ลบออเดอร์ 30 นาทีก่อนตลาดปิดสัปดาห์
//  • รีสตาร์ท EA: Z ตอนเข้าคิดย้อนจากแท่ง (TF ของ Z) ณ เวลาเข้า (คิดไม่ได้ = ดูเส้นจาก Z ตอนนี้, ไม่มี TP2) | SL ฝั่งกำไร = โล่แล้ว | Volume < Lot = ปิดครึ่งแล้ว
//
// 📦 กล่อง 2 ฝั่ง (v18.75, v18.76 = รับไม้ต่อจากชุดล่า): ชุดล่าสวนผิดทางจนชน SL → ไม้ถัดไปส่งให้กล่องทำงานแทน
//  • เตรียมกล่อง: ทุกครั้งที่แท่ง (TF ของ Z) ปิด ไม้ของชุดล่าที่ยังถืออยู่ (ยังไม่โล่) = เตรียมกล่องไว้ที่ราคา SL ของไม้นั้น
//    - v18.85 เงื่อนไขเปิดกล่อง (อาจเกิดเทรนด์) = Z ≥ 2.5 ทั้ง M15 และ H1:
//      M15: ผ่านเสมอ เพราะไม้มาจากชุดล่าที่เข้าที่ขั้น Z ≥ 2.5 (ชน SL เกิดในแท่งใหม่ที่ Z ถูกคิดใหม่ → เช็คตอนนั้นแทบไม่ผ่าน = v18.84 ได้ 0 กล่อง)
//      H1 (TF ยืนยัน): Z_reg ที่ Bid ทิศเดียวกับไม้ "เคยถึง" InpHuntStartZ ทุก tick ตั้งแต่เตรียมกล่อง (แท่งปิด) จนชน SL (รวม tick ที่ชน)
//      ไม่ผ่าน → ไม่เปิดกล่อง ไม่งดล่า ชุดล่าเดินต่อตามปกติ
//    - ไม้นั้นชน SL → เปิดกล่อง: จุดกลาง = ราคา SL นั้น | Buy Stop = กลาง + 2,000 / Sell Stop = กลาง − 2,000 | SL = ราคา Stop ของอีกฝั่ง (ห่าง 4,000)
//    - ไม้นั้นปิดแบบอื่น (ชนโล่ / ปิดที่เส้น Z / TP2 / ก่อนตลาดพัก / ปิดสัปดาห์) หรือโล่แล้ว (v18.87) → ยกเลิกการเตรียม
//    - หลายไม้ถูกเตรียมพร้อมกัน → ไม้ไหนชน SL ก่อนได้กล่อง | ทีละ 1 กล่อง (มีกล่องทำงานอยู่ → ไม้ที่ชน SL ไม่เปิดกล่องใหม่)
//    - ไม้ที่เข้าและปิดภายในแท่งเดียวกัน (ไม่ได้ถือข้ามแท่งปิด) = ไม่เตรียมกล่อง | ไม่ใช้เงื่อนไข |Z| ของแท่งปิด (v18.75) แล้ว
//  • อายุกล่อง (v18.82) 5 นาทีนับจากเปิดกล่อง (ไม้ล่าชน SL): ไม่มีฝั่งไหนถูกเกี่ยวภายในเวลานี้ → ลบทั้ง 2 ใบ กล่องจบ
//    เช่น ชน SL 10:07:20 → ลบตอน 10:12:20 (v18.77-81 = จนแท่ง M15 ที่เปิดกล่องปิด)
//  • ฝั่งแรกถูกเกี่ยว → Stop อีกฝั่งคาไว้ (= จุด SL ของไม้แรก → ชน SL แล้วกลับฝั่งทันที)
//    - ไม้แรกปิดแบบไม่ชน SL (ชนโล่ / ปิดที่เส้น Z / TP2 / ก่อนตลาดพัก / ปิดสัปดาห์) หรือโล่แล้ว (v18.87) → ลบ Stop อีกฝั่ง
//  • ไม้ของกล่องใช้กติกาจัดการกำไรเหมือนไม้ล่า (v18.87) | Lot เดียวกับชุดล่า | Magic = InpMagic + 1 (880201) | คอมเมนต์ "BOX<เลขกล่อง>-S / B"
//  • ระหว่างกล่องทำงาน (มี Stop รอ / ไม้ของกล่องถืออยู่) → งดล่าทั้ง 2 ฝั่ง (ลบ Stop ที่รอ + จบชุดล่า) | กล่องจบ → กลับมาล่า (ไม้ที่โล่แล้วที่ยังถือ ยังงดล่าตามเดิม)
//  • ตัวกรอง: สเปรด / ตลาดพัก / 60 นาทีหลังเปิด-ก่อนปิดสัปดาห์ / ระยะขั้นต่ำของโบรก (ไม่ใช้กรองแท่ง ≥ 3,000 และ 2 วิท้ายแท่ง)
//    - ติดตัวกรองตอนเปิดกล่อง → รอวางด้วยจุดกลางเดิม (ภายในอายุกล่อง) | ราคาเลยจุด Stop ก่อนวาง → ยกเลิกกล่อง | ยังไม่มีฝั่งไหนถูกเกี่ยวแล้วเข้าช่วงห้ามเวลา → ลบ
//  • รีสตาร์ท EA: สถานะกล่อง / การเตรียมไม่ได้เก็บ → Stop ของกล่องที่ค้างถูกลบ (ไม้ที่ถือ ถือต่อด้วยกติกาจัดการกำไร, เตรียมใหม่เมื่อแท่งถัดไปปิด)
//  • Tick Replay จำลองด้วย (สรุปแยกบรรทัด "กล่อง") แต่ไม่บันทึกลง CSV
//
//  • ป้ายไม้จำลองบนกราฟ: ข้อความเฉพาะไม้สุดท้ายของแท่ง (TF ของ Z) นั้น + สรุป (แท่งนี้ N ไม้ รวม $x) | ลูกศร / เส้นของทุกไม้ยังอยู่ (ชี้ดูรายละเอียด)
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
//  • v18.87 CSV: shield_time = เวลาที่โล่ (- = ไม่โล่), shield_on = 0/1, z_out = Z_reg ตอนออก (v18.88), shield_pts = ราคา SL โล่, half_time / half_pnl_pts = ปิดครึ่งแรก (v18.90, 39 คอลัมน์) | exit: SL / SHIELD / ZEXIT (แตะเส้น Z ปิดทั้งไม้) / TP2 (v18.90) / TRAIL (ชน SL ไล่จี้) / CUT (ตัดจบฉุกเฉิน, v18.94) / BREAK (ก่อนตลาดพัก) / WEEKCLOSE
//  • v18.71-72: CSV คอลัมน์วิเคราะห์ท้ายตาราง (จุดเริ่มชุด / พื้นของการโยน / เส้น REG / Z H1 / ความชัน / σ) — v18.72 ลบคอลัมน์ที่ไม่ได้ผลออก, v18.74 ลบ throw_sd (คิดย้อนหลังได้จาก peak / swing20_px / sd_reg_pts)
//
// ⏱️ ความถี่: ทุก tick = Z สด / ยอด / จัดการกำไร (โล่ / ตัดจบ / ปิดก่อนตลาดพัก) / ซิงก์ Stop | ทุก 200 ms (Timer) = เหมือนกัน + ปิดสัปดาห์ | ทุก 1 วินาที = แสดงผล + Tick Replay
//
#property copyright   "Commander's Quant System"
#property version     "18.94"
#property description "ระบบ REG (Z_reg) ชุดล่า: Z ≥ 2.5 (แท่ง ≥ 3,000) วาง Stop สวนกลับไล่ยอดห่าง 1,000 จุด, ถูกเกี่ยว → SL = Z สูงสุดในแท่ง + 0.1 (SELL + สเปด, เพดาน 10,000), ไม้ปิด = ไล่รอบใหม่, จัดการกำไร: กำไร > 10,000 โล่ +1,000, Lot 0.01 ราคาแตะเส้น Z (Z = 0) = ปิดทั้งไม้ (โหมดปิดครึ่ง: Lot 0.02 กำไร > 10,000 = ปิดครึ่ง + โล่ +5,000 + TP2 ที่ −Z ตอนเข้า), มีไม้โล่แล้ว = งดล่า + กล่อง, ปิดทุกไม้ก่อนตลาดพัก / ปิดสัปดาห์, ซ้อนไม้ได้ + กล่อง 2 ฝั่ง (ไม้ล่าที่ถือข้ามแท่งปิดชน SL → Stop ± 2,000 จาก SL นั้น, SL = Stop อีกฝั่ง, อายุ 5 นาที, เฉพาะตอน Z H1 เคยถึง 2.5 ระหว่างรอ) สำหรับ XAUUSD (บัญชี Hedging)"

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
input ENUM_TIMEFRAMES InpZ_Timeframe       = PERIOD_M15; // Timeframe ที่ใช้คำนวณ Z (v18.84 กลับเป็น M15)
input int             InpZ_Period          = 20;         // จำนวนแท่งของเส้นถดถอย / StdDev
input double          InpSigmaFloorMult    = 0.50;       // ตัวหาร Z_reg ต้องไม่น้อยกว่า ค่านี้ × StdDev ของการเปลี่ยนแปลงราคาต่อแท่ง

input group "=== 2. ชุดล่า Z_reg: Stop ไล่ยอด (ล่ายอดเขา / ก้นเหว) ==="
input double          InpHuntStartZ        = 2.50;       // เริ่มล่า (วาง Stop ไล่ยอดทันที) เมื่อ Z_reg (ทิศของฝั่ง) ถึงค่านี้
input double          InpHuntEndZ          = 2.00;       // จบชุดล่าเมื่อ Z_reg กลับมา ≤ ค่านี้ (ลบ Stop + ล้างยอด / ไม้เสีย)
input double          InpSL_ZAdd           = 0.10;       // v18.86 SL หลังถูกเกี่ยว = ราคาที่ Z_reg = Z สูงสุดในแท่งปัจจุบัน + ค่านี้
input double          InpMaxRisk_Pts       = 10000.0;    // เพดาน SL (> 0): SL ห่างราคาเข้าไม่เกินกี่จุด + เป็น SL สำรองของ Stop ที่รอ (Stop ± ค่านี้)
input double          InpMinBarRange_Pts   = 3000.0;     // วาง Stop ได้เมื่อแท่ง (TF ของ Z) ที่กำลังวิ่งกว้าง High − Low ≥ กี่จุด (0 = ไม่กรอง)
input double          InpStopDist_Pts      = 1000.0;     // v18.86 Stop ห่างจากยอด (ตั้งแต่เริ่มไล่) กี่จุด
input ENUM_LOT_MODE    InpLotMode           = LOTMODE_SINGLE; // v18.91 โหมด Lot: หลัก = InpLot ปิดทั้งไม้ที่เส้น Z / ปิดครึ่ง = 2 × InpLot ปิดครึ่ง + โล่ + TP2
input double          InpLot               = 0.01;       // Lot หลัก (โหมดปิดครึ่งใช้ 2 เท่า = 0.02 → ปิดครึ่งได้เท่า Lot หลัก)
input int             InpNoStopBarEnd_Sec  = 2;          // งดวาง Stop ช่วงกี่วินาทีสุดท้ายของแท่ง (TF ของ Z) (0 = ไม่งด)
input double          InpStopModStep_Pts   = 50.0;       // ขยับ Stop บนโบรกเมื่อราคาที่ควรเป็นเลื่อน ≥ กี่จุด
input int             InpStopModSec        = 1;          // ขยับ Stop แต่ละใบไม่ถี่กว่าทุกกี่วินาที
input double          InpSlippage_Pts      = 300.0;      // Slippage สูงสุดตอนส่งคำสั่ง (จุด)
input long            InpMagic             = 880200;     // Magic Number (v18.71: ระบบเดียว REG)
input string          InpOrderComment      = "7L-CNT";   // คอมเมนต์ออเดอร์ (ต่อท้ายด้วย R- + S / B + เลขชุดล่า-ไม้ที่)

input group "=== 2b. กล่อง 2 ฝั่ง (v18.75-76) ==="
input bool            InpBoxOn             = true;       // กล่อง 2 ฝั่ง: ไม้ล่าที่ถือข้ามแท่งปิดชน SL → วาง Buy Stop / Sell Stop รอบ SL นั้น (SL = Stop อีกฝั่ง) + งดล่าจนกล่องจบ
input double          InpBoxDist_Pts       = 2000.0;     // กล่อง: Stop ห่างจุดกลาง (ราคา SL ของไม้ล่าที่ชน) ฝั่งละกี่จุด
input int             InpBoxLife_Min       = 5;          // v18.82 กล่อง: อายุกี่นาทีนับจากเปิดกล่อง (ยังไม่มีฝั่งไหนถูกเกี่ยว → ลบทั้ง 2 ใบ)
input ENUM_TIMEFRAMES InpBoxConfirm_TF     = PERIOD_H1;  // v18.84-85 กล่อง: TF ยืนยัน — เปิดกล่องเมื่อ Z_reg ของ TF นี้ทิศเดียวกับไม้เคยถึงเกณฑ์เริ่มล่า ตั้งแต่เตรียมกล่องจนชน SL

input group "=== 3. จัดการกำไร (v18.88: โล่ + ตัดจบที่เส้น Z + ปิดก่อนตลาดพัก) + หยุดชุด ==="
input ENUM_TIMEFRAMES InpExit_Timeframe    = PERIOD_M15; // TF ที่จัดกลุ่มป้ายไม้บนกราฟ (ป้ายข้อความเฉพาะไม้สุดท้ายของแท่ง)
input double          InpShieldTrig_Pts    = 10000.0;    // v18.88 โล่: กำไร > กี่จุด → ย้าย SL ไปราคาเข้า + InpShieldLock_Pts (ครั้งเดียว)
input double          InpShieldLock_Pts    = 1000.0;     // v18.88 โล่: SL = ราคาเข้า + กี่จุด (ต้องน้อยกว่า InpShieldTrig_Pts)
input double          InpExitZ             = 0.0;        // v18.88 ตัดจบที่เส้น Z: SELL Z_reg ≤ ค่านี้ / BUY Z_reg ≥ −ค่านี้ → ปิดทันที (0 = แตะเส้น REG, 0.3 = ปิดก่อนถึงเส้น)
input double          InpHalfMinProfit_Pts = 10000.0;    // v18.90 แตะเส้น Z: กำไร > กี่จุด → ปิดครึ่งแรก + โล่ + TP2 (ไม่ถึง = ปิดทั้งไม้)
input double          InpHalfLock_Pts      = 5000.0;     // v18.90 หลังปิดครึ่งแรก: ดึงโล่ (SL) มาที่ราคาเข้า + กี่จุด
input double          InpTrail_Pts         = 3000.0;     // v18.94 โหมดหลัก: แตะเส้น Z → ไล่จี้ SL ห่างราคากี่จุด (ขยับเฉพาะเมื่อดีกว่า, มีไม้ไล่จี้ = งดล่า + กล่อง)
input int             InpTrail_Sec         = 3;          // v18.94 โหมดหลัก: ดึง SL ไล่จี้ทุกกี่วินาที
input double          InpWickCut_Pts       = 3000.0;     // v18.94 ตัดจบฉุกเฉิน: แท่งที่ไม้ล่าเข้าปิด ราคาเข้าอยู่ในไส้ แต่กำไร 1 - ค่านี้ → ตัดจบ (ไม่อยู่ในไส้ = ตัดจบเสมอ)
input double          InpWickTrail_Pts     = 2000.0;     // v18.94 ตัดจบฉุกเฉิน: อยู่ในไส้ กำไร > InpWickCut_Pts → ไล่จี้ SL ห่างราคากี่จุด
input int             InpWickTrail_Sec     = 1;          // v18.94 ตัดจบฉุกเฉิน: ดึง SL ไล่จี้ทุกกี่วินาที
input int             InpCloseBeforeBreak_Sec = 60;      // v18.87 ปิดทุกไม้ก่อนตลาดพักรายวันกี่วินาที (ช่วงนี้ไม่วาง Stop ด้วย)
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
input bool            InpShowLevels        = true;       // แสดงเส้นยอด / Stop / SL สำรองของชุดล่า
input bool            InpShowBarZ          = true;       // แสดงป้ายค่า Z (R / FR) บนแท่งที่ Z_reg ถึงเกณฑ์เริ่มล่า
input int             InpBarZBars          = 2000;       // จำนวนแท่งย้อนหลัง (TF ของ Z) ที่แสดงป้าย (สูงสุด 20,000)
input int             InpBarZFontSize      = 8;          // ขนาดตัวอักษรป้าย Z บนแท่ง
input double          InpBarZOffset_Pts    = 300.0;      // ระยะห่างป้ายจากไส้เทียน (จุด)
input bool            InpShowRegLine       = true;       // แสดงเส้น REG (ค่าเส้นถดถอย 20 แท่ง, TF ของ Z) บนกราฟ ทั้งอดีตและปัจจุบัน (แสดงผลอย่างเดียว)
input int             InpMidLineBars       = 500;        // เส้น REG: ย้อนหลังกี่แท่ง (TF ของ Z, 1-5000)
input bool            InpShowReplay        = true;       // Tick Replay: จำลองไม้ย้อนหลังจาก tick จริง
input int             InpReplayDays        = 30;         // Tick Replay: ย้อนหลังกี่วัน (1-180)
input bool            InpReplayCSV         = false;      // Tick Replay: บันทึกไม้ลง CSV (MQL5/Files) — ค่าเริ่มต้นปิด (v18.64)
input bool            InpShowH1Band        = true;       // แถบช่วงเวลา H1: แท่ง M15 ที่ราคาทำให้ Z_reg ของ H1 ถึง ±เกณฑ์ (แสดงผลอย่างเดียว, v18.84 เปิดกลับ: เห็นช่วงที่กล่องเปิดได้)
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
};

// v18.75 กล่อง 2 ฝั่ง — ใช้ร่วมกันทั้ง EA จริงและ Tick Replay (index ฝั่ง: 0 = SELL STOP ล่าง / 1 = BUY STOP บน)
#define BOX_WAIT 0   // ยังไม่ถูกเกี่ยว (รอวาง / วางอยู่)
#define BOX_OPEN 1   // ถูกเกี่ยว ถืออยู่
#define BOX_SL   2   // ปิดชน SL
#define BOX_DONE 3   // ปิดแบบอื่น (โล่ / ปิดที่เส้น Z / TP2 / ก่อนตลาดพัก / ปิดสัปดาห์)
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
   bool     sh[2];        // v18.87 ไม้ของฝั่งนี้โล่แล้ว (→ ลบ Stop อีกฝั่ง, ปิดที่ SL = ไม่ชน SL)
   long     wait[2];      // EA จริง: เห็นว่าไม้ปิดตอนไหน (รอดีลปิดในประวัติ)
   long     sl_msc;       // EA จริง: เวลาที่ไม้แรกปิดชน SL (Stop อีกฝั่งต้องถูกเกี่ยวตามมา)
   long     next_try;     // EA จริง: วางไม่สำเร็จ → ลองใหม่หลังเวลานี้ (msc)
};

// v18.76 การเตรียมกล่อง: ไม้ล่าที่ถือข้ามแท่งปิด → ชน SL = เปิดกล่องที่ราคา SL นั้น
struct BoxArm {
   ulong    tk;           // EA จริง: ticket ของไม้ล่า
   int      ri;           // Replay: index ไม้ใน g_rt
   int      side;
   int      hunt;
   double   sl;           // ราคา SL ของไม้ล่า (= จุดกลางของกล่อง)
   long     wait;         // EA จริง: เห็นว่าไม้ปิดตอนไหน (รอดีลปิดในประวัติ)
   bool     hok;          // v18.85 มีค่า Z ของ TF ยืนยันอย่างน้อย 1 ครั้งระหว่างรอ
   double   hz;           // v18.85 Z ของ TF ยืนยัน ทิศเดียวกับไม้ (SELL = +Z, BUY = −Z) สูงสุดระหว่างรอ
   bool     hfin;         // v18.85 EA จริง: จด Z ตอนเห็นไม้ปิดแล้ว (ไม่จดต่อระหว่างรอดีลในประวัติ)
};

CTrade    trade;
double    g_pmult        = 1.0;
bool      g_draw         = true;

// --- Z engine (แคชผลรวมของแท่งที่ปิดแล้ว) ---
ZCache    g_zc;
ZCache    g_cz;                     // v18.84 Z ของ TF ยืนยันกล่อง (EA จริง)
datetime  g_cz_bt = 0;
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
   int    hunt;           // เลขชุดล่าที่ไม้นี้สังกัด (0 = ไม่รู้ เช่นไม้ที่ค้างจากก่อนรีสตาร์ท)
   double open;           // ราคาเข้า
   long   gone_msc;       // เห็นว่าไม้ปิดแล้วตอนไหน (0 = ยังถือ) — รอดีลปิดในประวัติไม่เกิน 30 วิ
   bool   sh;             // v18.87 โล่แล้ว → ปิดที่ SL = "ชนโล่" ไม่ใช่ชน SL (ไม่เปิดกล่อง / ไม้กล่อง = ปิดแบบไม่ชน SL)
   long   sh_msc;         // v18.87 เวลาที่โล่
   double shield;         // SL โล่ที่ต้องย้ายไป (0 = ไม่ต้องย้าย)
   long   sl_try;         // ย้าย SL โล่ครั้งถัดไปได้ตอนไหน (ms)
   int    xr;             // EA ตัดสินปิดไม้เอง: 0 = ยัง / XR_ZEXIT / XR_BREAK
   bool   zset;           // v18.88 ตัดสินแล้วว่าใช้ตัดจบที่เส้น Z ไหม (ต้องมี Z ตอนเห็นไม้)
   bool   zon;            // v18.88 เส้น Z อยู่ฝั่งกำไรตอนเข้า → ใช้กฎเส้น Z
   bool   old;            // v18.90 ไม้ที่ค้างจากก่อนรีสตาร์ท (เห็นครั้งแรกเกิน 5 วิหลังเข้า)
   bool   zin_ok;         // v18.90 รู้ Z ตอนเข้า
   double zin;            // v18.90 Z_reg ตอนเข้า → TP2 ที่ −zin
   bool   hf;             // v18.90 ปิดครึ่งแรกแล้ว
   bool   fin;            // ราคาเลยโล่ก่อนย้าย SL → ส่งปิดแล้ว
   bool   wk;             // v18.94 ประเมินไส้ตอนแท่งที่เข้าปิดแล้ว
   int    cutw;           // v18.94 ตัดจบฉุกเฉิน: 1 = ไม่อยู่ในไส้ / 2 = กำไรน้อย
   double td;             // v18.94 ไล่จี้ SL ห่างกี่จุด (0 = ไม่ไล่จี้)
   int    ti;             // v18.94 ดึง SL ทุกกี่วินาที
   long   tnext;          // v18.94 ดึงครั้งถัดไป (ms)
   int    tsrc;           // v18.94 1 = หลังแท่งที่เข้าปิด / 2 = แตะเส้น Z
   int    tfail;          // v18.94 ดึง SL ไม่สำเร็จติดกันกี่ครั้ง (ลดข้อความซ้ำ)
};
PosMon    g_pm[];
bool      g_ext_pause    = false;   // งดล่าอยู่ (กล่องทำงาน)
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
   H.e = 0.0; H.pos = 0; H.pmiss = 0; H.ri = -1;
   H.top = 0.0;
   H.spx = 0.0;
   H.tk = 0; H.gone = 0; H.on = false; H.op = 0.0; H.osl = 0.0; H.otp = 0.0; H.next_mod = 0; H.next_try = 0;
   H.net = 0.0; H.halt = false;
}

// จบชุดล่า (Z กลับ ≤ InpHuntEndZ / งดล่าระหว่างกล่องทำงาน): ล้างยอด / ไม้เสีย / สุทธิ — Stop ที่วางอยู่ถูกลบในรอบซิงก์ถัดไป
//   ไม้ที่ถืออยู่ถือต่อตามกติกาเดิม (ไม่ผูกกับชุดใหม่)
void HuntEnd(Hunt &H) { H.active = false; H.armed = false; H.losses = 0; H.net = 0.0; H.halt = false; H.pos = 0; H.pmiss = 0; H.ri = -1; }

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

string HuntComment(const Hunt &H, int side) { return StringFormat("%s R-%s%d-%d", InpOrderComment, (side == 0 ? "S" : "B"), H.id, H.fills + 1); }

// อัปเดตชุดล่าด้วยราคา + Z_reg ของ tick (v18.86): เริ่มชุด (Z ≥ InpHuntStartZ → ไล่ Stop ทันที) / จบชุด (≤ InpHuntEndZ) → จดยอด
void HuntUpdate(Hunt &H, int side, double zr, double bid, double ask, datetime t, int &seq) {
   int    g  = SideG(side);
   double zd = g * zr;
   double pe = (side == 0) ? bid : ask;
   if(!H.active) {
      if(zd < InpHuntStartZ) return;
      H.active = true; H.armed = true; H.id = ++seq; H.fills = 0; H.losses = 0; H.start = t;
      H.e = pe; H.net = 0.0; H.halt = false; H.top = bid; H.pos = 0; H.pmiss = 0; H.ri = -1;
      H.spx = bid;
      return;
   }
   if(zd <= InpHuntEndZ) { HuntEnd(H); return; }
   if(g * pe > g * H.e) H.e = pe;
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
   if(H.active) { H.armed = true; H.e = (side == 0) ? bid : ask; }
}

// ฝั่งนี้ต้องมี Stop ไหม (ไม่รวมตัวกรองเวลา / สเปรด)
bool HuntWant(const Hunt &H) { return H.active && H.armed && !H.halt; }


// ---------- v18.75 กล่อง 2 ฝั่ง ----------
void BoxClear(Box &B) {
   B.active = false; B.id = 0; B.t0 = 0; B.hside = -1; B.hunt = 0; B.mid = 0.0; B.bp = 0.0; B.sp = 0.0; B.placed = false;
   B.sl_msc = 0; B.next_try = 0;
   for(int s = 0; s < 2; s++) { B.st[s] = BOX_WAIT; B.tk[s] = 0; B.ri[s] = -1; B.sh[s] = false; B.wait[s] = 0; }
}
// เปิดกล่อง (v18.76): จุดกลาง mid (ราคา SL ของไม้ล่าที่ชน) ± InpBoxDist_Pts
void BoxStart(Box &B, datetime t, const BoxArm &a, int &seq) {
   BoxClear(B);
   B.active = true; B.id = ++seq; B.t0 = t; B.hside = a.side; B.hunt = a.hunt;
   double mid = a.sl;
   B.mid = mid;
   B.bp = ND(mid + PtsToPrice(InpBoxDist_Pts)); B.sp = ND(mid - PtsToPrice(InpBoxDist_Pts));
}
// v18.82 อายุกล่อง: Stop ที่ยังไม่ถูกเกี่ยวหมดอายุ InpBoxLife_Min นาทีหลังเปิดกล่อง (ไม้ล่าชน SL)
datetime BoxExpiry(const Box &B) { return B.t0 + (datetime)((long)InpBoxLife_Min * 60); }
string   TFName(ENUM_TIMEFRAMES tf)  { return StringSubstr(EnumToString(tf), 7); }   // "PERIOD_H1" → "H1"
// v18.84-85 Z_reg ของ TF ยืนยันที่ราคา price ณ เวลา t: แท่งที่ครอบ t คิดที่ price + InpZ_Period แท่งปิดก่อนหน้า (Replay, แคชต่อแท่ง zc / bt)
bool ConfirmZAt(datetime t, double price, double &z, ZCache &zc, datetime &bt) {
   if(!zc.ok || bt <= 0 || t < bt || t >= bt + (datetime)PeriodSeconds(InpBoxConfirm_TF)) {
      zc.ok = false; bt = 0;
      int sh = iBarShift(_Symbol, InpBoxConfirm_TF, t, false);
      if(sh < 0) return false;
      datetime b = iTime(_Symbol, InpBoxConfirm_TF, sh);
      if(b <= 0) return false;
      int    n = InpZ_Period;
      double c[];
      if(CopyClose(_Symbol, InpBoxConfirm_TF, (datetime)(b - 1), n, c) != n) return false;
      if(!BuildZCache(c, zc)) return false;
      bt = b;
   }
   return ZRegAt(zc, price, z);
}
// v18.84 เหมือนกัน แต่แท่งปัจจุบัน (EA จริง, แคชต่อแท่ง)
bool ConfirmZLive(double price, double &z) {
   datetime bt = iTime(_Symbol, InpBoxConfirm_TF, 0);
   if(bt <= 0) return false;
   if(!g_cz.ok || g_cz_bt != bt) {
      int    n = InpZ_Period;
      double c[];
      if(CopyClose(_Symbol, InpBoxConfirm_TF, 1, n, c) != n) { g_cz.ok = false; return false; }
      BuildZCache(c, g_cz);
      g_cz_bt = bt;
   }
   return ZRegAt(g_cz, price, z);
}
// v18.85 จด Z ของ TF ยืนยัน (ทิศเดียวกับไม้) สูงสุดระหว่างรอ
void ArmNoteZ(BoxArm &a, bool ok, double z) {
   if(!ok) return;
   double d = SideG(a.side) * z;
   if(!a.hok || d > a.hz) a.hz = d;
   a.hok = true;
}
// v18.85 เงื่อนไขเปิดกล่อง: M15 ผ่านเสมอ (ไม้มาจากชุดล่า Z ≥ 2.5) | TF ยืนยันเคยถึง InpHuntStartZ ระหว่างรอ
bool   BoxGateOK(const BoxArm &a)  { return a.hok && a.hz >= InpHuntStartZ - 1e-9; }
string BoxGateTxt(const BoxArm &a) {
   return StringFormat("Z %s สูงสุดระหว่างรอ %s (ต้อง %s%.1f)", TFName(InpBoxConfirm_TF), (a.hok ? StringFormat("%+.2f", SideG(a.side) * a.hz) : "ไม่มีข้อมูล"),
                       (a.side == 0 ? "≥ +" : "≤ −"), InpHuntStartZ);
}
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

// ห้ามวาง Stop: ระหว่างตลาดพัก หรือ ≤ InpCloseBeforeBreak_Sec ก่อนตลาดพัก (ไม้ที่เข้าตอนนี้จะถูกบังคับปิดทันที)
bool NearBreak(datetime t) {
   if(!g_session_ok || g_run_count == 0) return false;
   datetime o, c;
   if(!LocateSpanAt(g_runs, g_run_count, t, o, c)) return true;
   return t >= c - (datetime)InpCloseBeforeBreak_Sec;
}


// v18.87-88 จัดการกำไร (prof = ราคา, ราคาปิดจริงเทียบราคาเข้า)
#define XR_ZEXIT    1
#define XR_BREAK    2
#define XR_HALF     3   // v18.90 ปิดครึ่งแรกที่เส้น Z
#define XR_TP2      4   // v18.90 ครึ่งหลังถึง TP2
//   โล่: กำไร > InpShieldTrig_Pts → SL = ราคาเข้า + InpShieldLock_Pts (ครั้งเดียว)
bool   ShieldHit(double prof)            { return prof - PtsToPrice(InpShieldTrig_Pts) > _Point * 0.5; }
double ShieldPx(double open, int dir)    { return ND(open + dir * PtsToPrice(InpShieldLock_Pts)); }
//   v18.88 ตัดจบที่เส้น Z: zs = Z ฝั่งของไม้ (SELL = +Z / BUY = −Z) → ใช้เมื่อตอนเข้า zs > InpExitZ, ปิดเมื่อ zs ≤ InpExitZ
double ZSide(int dir, double z)          { return -dir * z; }
bool   ZExitOn(int dir, double z_in)     { return ZSide(dir, z_in) > InpExitZ; }
bool   ZExitHit(int dir, double z)       { return ZSide(dir, z) <= InpExitZ; }
//   v18.90 กำไรพอให้ปิดครึ่ง / Lot ครึ่งหนึ่ง (0 = แบ่งไม่ได้) / TP2 = Z ตรงข้ามกับ Z ตอนเข้า
bool   HalfMode()                        { return InpLotMode == LOTMODE_HALF; }
double TradeLot()                        { return NormalizeLot(HalfMode() ? InpLot * 2.0 : InpLot); }   // v18.91 Lot ของไม้ใหม่ตามโหมด
string LotModeTxt()                      { return HalfMode() ? StringFormat("ปิดครึ่ง (Lot %.2f: แตะเส้น Z กำไร > %.0f ปิดครึ่ง + โล่ +%.0f + TP2)", TradeLot(), InpHalfMinProfit_Pts, InpHalfLock_Pts)
                                                             : StringFormat("หลัก (Lot %.2f: แตะเส้น Z ไล่จี้ SL ห่าง %.0f ทุก %d วิ)", TradeLot(), InpTrail_Pts, InpTrail_Sec); }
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
#define XR_CUT      5   // v18.94 ตัดจบฉุกเฉิน (แท่งที่เข้าปิด: ไม่อยู่ในไส้ / กำไรน้อย)
// v18.94 ตัดจบฉุกเฉิน: แท่ง (TF ของ Z) ที่ไม้ล่าเข้าปิด → ราคาเข้าต้องอยู่ในไส้ (SELL ≥ max(Open, Close) / BUY ≤ min(Open, Close))
//   0 = ถือต่อ (อยู่ในไส้ กำไร ≤ 0) / 1 = ตัด (ไม่อยู่ในไส้) / 2 = ตัด (อยู่ในไส้ กำไร 1 - InpWickCut_Pts) / 3 = ไล่จี้ SL (กำไร > InpWickCut_Pts)
bool   WickIn(int dir, double open_px, double bo, double bc) { return (dir == -1) ? (open_px - MathMax(bo, bc) >= -_Point * 0.5) : (MathMin(bo, bc) - open_px >= -_Point * 0.5); }
int    WickVerdict(int dir, double open_px, double bo, double bc, double prof) {
   if(!WickIn(dir, open_px, bo, bc)) return 1;
   if(prof <= 0.0) return 0;
   return (prof - PtsToPrice(InpWickCut_Pts) > _Point * 0.5) ? 3 : 2;
}
string CutTxt(int v) { return (v == 1) ? "ตัดจบฉุกเฉิน: แท่งที่เข้าปิดแล้ว ราคาเข้าไม่อยู่ในไส้" : StringFormat("ตัดจบฉุกเฉิน: อยู่ในไส้ แต่กำไร ≤ %.0f", InpWickCut_Pts); }
//   v18.94 ไล่จี้ SL: SELL = Ask + ระยะ / BUY = Bid − ระยะ
double TrailPx(int dir, double bid, double ask, double pts) { return ND((dir == 1) ? bid - PtsToPrice(pts) : ask + PtsToPrice(pts)); }
string TP2Txt(int dir, double z_in)      { return StringFormat("Z %s %+.2f", (dir == -1 ? "≤" : "≥"), -z_in); }
// v18.90 Z_reg (TF ของ Z) ที่ราคา price ในแท่งที่มีเวลา t — คิดย้อนจากประวัติ (ไม้ที่ค้างตอนรีสตาร์ท)
bool ZRegHistAt(datetime t, double price, double &z) {
   int sh = iBarShift(_Symbol, InpZ_Timeframe, t, false);
   if(sh < 0) return false;
   datetime b = iTime(_Symbol, InpZ_Timeframe, sh);
   if(b <= 0) return false;
   double c[];
   if(CopyClose(_Symbol, InpZ_Timeframe, (datetime)(b - 1), InpZ_Period, c) != InpZ_Period) return false;
   ZCache zc;
   if(!BuildZCache(c, zc)) return false;
   return ZRegAt(zc, price, z);
}
string ZExitTxt(int dir)                 { return (dir == -1) ? StringFormat("Z ≤ %+.1f", InpExitZ) : StringFormat("Z ≥ %+.1f", -InpExitZ); }
//   บังคับปิดก่อนตลาดพักรายวัน: เวลาปิดของช่วงเปิดที่มีเวลา t (0 = ไม่รู้ / ไม่มีพัก)
datetime BreakForceAt(datetime t) { datetime be = BreakCloseAt(t); return (be > 0) ? be - (datetime)InpCloseBeforeBreak_Sec : 0; }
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
   return StringFormat("✅ %s STOP ถูกเกี่ยว (ชุด %d ไม้ที่ %d) → ตั้ง SL ที่ Z สูงสุดในแท่ง + %.1f | ไล่ Stop รอบใหม่เมื่อไม้นี้ปิด", SideTxt(s), H.id, H.fills + 1, InpSL_ZAdd);
}

// v18.86 คิว SL หลังถูกเกี่ยว (EA จริง): คิด SL จาก Z ครั้งเดียวแล้วแก้ SL ของไม้ | ไม่สำเร็จ → ลองใหม่ทุก 1 วินาที (สูงสุด 60 ครั้ง)
struct ZSlReq { ulong tk; int side; long next; int tries; };
ZSlReq g_zsl[];
void ZslAdd(ulong tk, int side) {
   if(tk == 0) return;
   for(int k = ArraySize(g_zsl) - 1; k >= 0; k--) if(g_zsl[k].tk == tk) return;
   int n = ArraySize(g_zsl);
   ArrayResize(g_zsl, n + 1);
   g_zsl[n].tk = tk; g_zsl[n].side = side; g_zsl[n].next = 0; g_zsl[n].tries = 0;
}
void ZslRemove(int k) {
   int n = ArraySize(g_zsl);
   for(int j = k; j < n - 1; j++) g_zsl[j] = g_zsl[j + 1];
   if(n > 0) ArrayResize(g_zsl, n - 1);
}
void ZslLive(long now_msc, double bid, double ask) {
   for(int k = ArraySize(g_zsl) - 1; k >= 0; k--) {
      if(now_msc < g_zsl[k].next) continue;
      ulong t = g_zsl[k].tk;
      int   s = g_zsl[k].side;
      g_zsl[k].next = now_msc + 1000;
      if(++g_zsl[k].tries > 60) { PrintFormat("⚠️ ตั้ง SL ตาม Z ของไม้ #%I64u ไม่สำเร็จ → คง SL สำรอง", t); ZslRemove(k); continue; }
      if(!PositionSelectByTicket(t)) continue;   // ยังไม่เห็นโพซิชัน / ปิดแล้ว → ลองใหม่ (ครบจำนวนครั้งแล้วเลิก)
      double pin = PositionGetDouble(POSITION_PRICE_OPEN);
      double ext = (s == 0) ? MathMax(g_bar0_hi, bid) : MathMin(g_bar0_lo, bid);
      double sl, zmx, raw;
      if(!HuntZSL(g_zc, s, ext, pin, ask - bid, sl, zmx, raw)) continue;
      double stops = (double)SymbolInfoInteger(_Symbol, SYMBOL_TRADE_STOPS_LEVEL) * _Point;
      if(s == 0 && sl < ask + stops + _Point) sl = ask + stops + _Point;
      if(s == 1 && sl > bid - stops - _Point) sl = bid - stops - _Point;
      sl = ND(sl);
      if(trade.PositionModify(t, sl, PositionGetDouble(POSITION_TP))) {
         g_last_status = StringFormat("🎯 SL ไม้ #%I64u (%s) = %s ← Z สูงสุดในแท่ง %+.2f + %.1f%s%s", t, SideTxt(s), DoubleToString(sl, _Digits), SideG(s) * zmx, InpSL_ZAdd,
                                      (s == 0 ? StringFormat(" + สเปด %.0f", PriceToPts(ask - bid)) : ""), (MathAbs(sl - ND(raw)) > _Point * 0.5 ? StringFormat(" (ติดเพดาน %.0f)", InpMaxRisk_Pts) : ""));
         Print(g_last_status);
         ZslRemove(k);
      }
   }
}

// v18.86 ไม้ของชุดปิดแล้ว (EA จริง) → ไล่รอบใหม่ | ยังไม่เห็นดีลปิดในประวัติ → รอไม่เกิน 30 วิ
void HuntPosLive(Hunt &H, int s, long now_msc, double bid, double ask) {
   if(H.pos == 0) return;
   if(PositionSelectByTicket(H.pos)) { H.pmiss = 0; return; }
   if(BoxCloseReason(H.pos) < 0) {
      if(H.pmiss == 0) H.pmiss = now_msc;
      if(now_msc - H.pmiss < 30000) return;
   }
   PrintFormat("🔁 ไม้ #%I64u ของชุดล่า %d (%s) ปิดแล้ว → ไล่ Stop รอบใหม่", H.pos, H.id, SideTxt(s));
   HuntRearm(H, s, bid, ask);
}

// ซิงก์ Stop ของทั้ง 2 ชุดล่า (2 ฝั่ง) (ทุก tick + 200 ms):
//   อัปเดตขั้น / ยอด → ลบ Stop ที่ไม่ควรมี (นอกชุดล่า / ขั้นนี้เข้าแล้ว / หยุดชุด / ช่วงห้ามเข้า / ใกล้ตลาดพัก / สเปรดกว้าง / แท่งเล็ก / วินาทีท้ายแท่ง / ใบซ้ำ / ออเดอร์ชนิดอื่น) → วางที่ขาด → ขยับตามยอด / ขั้น
// v18.89 มีไม้จริงที่โล่แล้วยังถืออยู่ไหม (→ งดล่า + งดกล่อง)
bool ShieldPausedLive() {
   for(int i = ArraySize(g_pm) - 1; i >= 0; i--) if((g_pm[i].sh || g_pm[i].td > 0.0) && PositionSelectByTicket(g_pm[i].tk)) return true;   // v18.94 + ไล่จี้
   return false;
}

void HuntLiveSync(datetime now, int ts, long now_msc, double bid, double ask) {
   if(!g_z_valid) return;
   bool pause = ShieldPausedLive() || g_box.active;   // v18.89 มีไม้โล่แล้ว / กล่อง 2 ฝั่งทำงาน (v18.75) → จบทุกชุด + ไม่วาง Stop (ใบที่รอถูกลบในลูปด้านล่าง)
   if(pause != g_ext_pause) {
      g_ext_pause   = pause;
      g_last_status = pause ? (g_box.active ? "⏸️ งดล่า: กล่อง 2 ฝั่งทำงาน → ลบ Stop ที่รอ + จบชุดล่าทุกชุด จนกว่ากล่องจบ"
                                            : "⏸️ งดล่า: มีไม้ที่โล่แล้ว / ไล่จี้ SL อยู่ → ลบ Stop ที่รอ + จบชุดล่าทุกชุด + งดกล่อง จนกว่าไม้นั้นปิด")
                            : "▶️ กลับมาล่าตามปกติ (เริ่มชุดใหม่เมื่อ Z ถึงเกณฑ์)";
      Print(g_last_status);
   }
   ZslLive(now_msc, bid, ask);   // v18.86 SL ตาม Z ของไม้ที่เพิ่งถูกเกี่ยว (ทำแม้งดล่า)
   for(int h = 0; h < 2; h++) {
      if(pause) { if(g_h[h].active) HuntEnd(g_h[h]); continue; }
      HuntPosLive(g_h[h], h, now_msc, bid, ask);
      HuntUpdate(g_h[h], h, g_z_reg, bid, ask, now, g_hunt_seq);
   }
   bool allowed = !pause && (ts == TS_OPEN) && !NearBreak(now) && TradeAllowed() && !SpreadBlocked(g_spread_blk, bid, ask) && BarRangeOK(g_bar0_hi, g_bar0_lo) && !NearBarEnd(now);
   bool want[2], seen[2];
   for(int h = 0; h < 2; h++) { want[h] = allowed && HuntWant(g_h[h]); seen[h] = false; }   // v18.82 ซ้อนไม้ได้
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
      if(StopWasFilled(t)) { g_last_status = FillMsg(H, s); Print(g_last_status); HuntFilled(H, t); ZslAdd(t, s); }
      else { H.tk = 0; H.gone = t; H.next_try = now_msc + 3000; }   // ยังยืนยันไม่ได้ → รอดีลจาก OnTradeTransaction ก่อนวางใหม่
   }
   if(!want || now_msc < H.next_try) return;
   double stops  = (double)SymbolInfoInteger(_Symbol, SYMBOL_TRADE_STOPS_LEVEL)  * _Point;
   double freeze = (double)SymbolInfoInteger(_Symbol, SYMBOL_TRADE_FREEZE_LEVEL) * _Point;
   double p  = ND(HuntStopPx(H, s)), sl = ND(HuntSLPx(H, s));   // SL สำรอง (เพดาน) — SL จริงตั้งหลังถูกเกี่ยว (v18.86)
   if(!HuntStopValid(s, p, sl, bid, ask, stops)) return;   // ราคาหันเลยจุด Stop ไปแล้ว / ชิดเกิน → รอ
   double tp = 0.0;   // ไม่มี TP (ออกด้วย SL / โล่ / ตัดจบที่เส้น Z / ปิดก่อนตลาดพัก)
   if(H.tk == 0) {
      string cm = HuntComment(H, s);
      trade.SetExpertMagicNumber((ulong)InpMagic);
      double lot = TradeLot();
      bool   ok = (s == 0) ? trade.SellStop(lot, p, _Symbol, sl, tp, ORDER_TIME_GTC, 0, cm)
                           : trade.BuyStop (lot, p, _Symbol, sl, tp, ORDER_TIME_GTC, 0, cm);
      uint   rc = trade.ResultRetcode();
      if(ok && (rc == TRADE_RETCODE_DONE || rc == TRADE_RETCODE_PLACED) && trade.ResultOrder() > 0) {
         H.tk = trade.ResultOrder(); H.op = p; H.osl = sl; H.otp = tp; H.next_mod = now_msc + (long)InpStopModSec * 1000;
         g_last_status = StringFormat("📌 วาง %s STOP %.2f lot #%I64u @ %s (ยอด %s ∓ %.0f) | SL สำรอง %s | ชุด %d ไม้ที่ %d, เสียแล้ว %d ไม้",
                                      SideTxt(s), lot, H.tk, DoubleToString(p, _Digits), DoubleToString(H.e, _Digits), InpStopDist_Pts, DoubleToString(sl, _Digits),
                                      H.id, H.fills + 1, H.losses);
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

// v18.87 ไม้นี้โล่แล้วไหม (ปิดที่ SL = ชนโล่ ไม่ใช่ชน SL)
bool PosShielded(ulong tk) {
   for(int i = ArraySize(g_pm) - 1; i >= 0; i--) if(g_pm[i].tk == tk) return g_pm[i].sh || g_pm[i].td > 0.0;   // v18.94 ไล่จี้ = ปิดที่ SL ไม่นับเป็นชน SL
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
   double lot = TradeLot();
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
//   → ลบอีกฝั่งเมื่อไม้แรกปิดแบบไม่ชน SL / โล่แล้ว → ยังไม่มีฝั่งไหนถูกเกี่ยว: แท่งที่เปิดกล่องปิด / ติดเวลา = ลบ, ยังไม่วาง = วางเมื่อผ่านตัวกรอง → จบกล่อง
void BoxLiveSync(datetime now, int ts, long now_msc, double bid, double ask) {
   bool xp = ShieldPausedLive();   // v18.89 มีไม้โล่แล้ว → งดกล่อง: ยกเลิกการเตรียม / ไม่เปิดกล่องใหม่ / กล่องที่ยังไม่ถูกเกี่ยว = ลบ
   if(xp && ArraySize(g_barm) > 0) { PrintFormat("📦 ยกเลิกการเตรียมกล่อง %d ไม้ (มีไม้ที่โล่แล้ว → งดกล่อง)", ArraySize(g_barm)); ArrayResize(g_barm, 0); }
   double czv = 0.0;
   bool   czo = (ArraySize(g_barm) > 0) && ConfirmZLive(bid, czv);   // v18.85 Z ของ TF ยืนยันที่ Bid ของ tick นี้
   for(int k = ArraySize(g_barm) - 1; k >= 0; k--) {   // v18.76: ไม้ล่าที่เตรียมไว้ → ชน SL = เปิดกล่อง / ปิดแบบอื่น / โล่แล้ว = ยกเลิก
      ulong t = g_barm[k].tk;
      if(PositionSelectByTicket(t)) {
         if(PosShielded(t)) { PrintFormat("📦 ยกเลิกการเตรียมกล่องที่ SL ของไม้ #%I64u (โล่แล้ว → ปิดที่ SL = ชนโล่ ไม่เปิดกล่อง)", t); ArmRemove(g_barm, k); }
         else {
            if(PositionGetDouble(POSITION_SL) > 0.0) g_barm[k].sl = PositionGetDouble(POSITION_SL);   // SL ล่าสุด = จุดกลางกล่อง
            ArmNoteZ(g_barm[k], czo, czv);
         }
         continue;
      }
      if(!g_barm[k].hfin) { ArmNoteZ(g_barm[k], czo, czv); g_barm[k].hfin = true; }   // tick แรกที่เห็นไม้ปิด (≈ ตอนชน SL)
      int r = BoxCloseReason(t);
      if(r < 0) {   // ดีลปิดยังไม่มาในประวัติ → รอไม่เกิน 30 วิ แล้วถือว่าปิดแบบอื่น
         if(g_barm[k].wait == 0) g_barm[k].wait = now_msc;
         if(now_msc - g_barm[k].wait < 30000) continue;
         r = 0;
      }
      string gtx = BoxGateTxt(g_barm[k]);
      if(r == 1 && InpBoxOn && !g_box.active && !BoxGateOK(g_barm[k])) {   // v18.85 Z ของ TF ยืนยันไม่เคยถึงระหว่างรอ → ไม่เปิดกล่อง ล่าต่อ
         g_last_status = StringFormat("📦 ไม่เปิดกล่อง: ไม้ล่า #%I64u (%s) ชน SL แต่ %s", t, SideTxt(g_barm[k].side), gtx);
         Print(g_last_status);
      }
      else if(r == 1 && InpBoxOn && !g_box.active) {
         BoxStart(g_box, now, g_barm[k], g_box_seq);
         g_last_status = StringFormat("📦 เปิดกล่อง %d: ไม้ล่า #%I64u (%s ชุด %d) ชน SL %s, %s → BUY STOP %s / SELL STOP %s | งดล่าจนกว่ากล่องจบ",
                                      g_box.id, t, SideTxt(g_box.hside), g_box.hunt, DoubleToString(g_box.mid, _Digits), gtx,
                                      DoubleToString(g_box.bp, _Digits), DoubleToString(g_box.sp, _Digits));
         Print(g_last_status);
      }
      ArmRemove(g_barm, k);
   }
   if(g_box.active) BoxLiveStep(now, ts, now_msc, bid, ask, xp);
   if(g_box_new) {   // แท่งปิด → เตรียมกล่องที่ SL ของไม้ล่าที่ยังถืออยู่
      g_box_new = false;
      if(InpBoxOn && !xp) BoxArmLive();
   }
}

// v18.76 แท่งปิด: ไม้ของชุดล่าที่ยังถือ (ยังไม่โล่, มี SL) → เตรียมกล่องที่ราคา SL ของไม้นั้น
void BoxArmLive() {
   for(int i = PositionsTotal() - 1; i >= 0; i--) {
      ulong t = PositionGetTicket(i);
      if(t == 0 || PositionGetInteger(POSITION_MAGIC) != InpMagic || PositionGetString(POSITION_SYMBOL) != _Symbol) continue;
      double sl = PositionGetDouble(POSITION_SL);
      if(sl <= 0.0 || PosShielded(t)) continue;
      bool has = false;
      for(int k = ArraySize(g_barm) - 1; k >= 0; k--) if(g_barm[k].tk == t) { g_barm[k].sl = sl; has = true; }
      if(has) continue;
      int n = ArraySize(g_barm);
      ArrayResize(g_barm, n + 1);
      g_barm[n].tk = t; g_barm[n].ri = -1; g_barm[n].sl = sl; g_barm[n].wait = 0; g_barm[n].hok = false; g_barm[n].hz = 0.0; g_barm[n].hfin = false;
      g_barm[n].side = (PositionGetInteger(POSITION_TYPE) == POSITION_TYPE_BUY) ? 1 : 0;
      g_barm[n].hunt = 0;
      for(int k = ArraySize(g_pm) - 1; k >= 0; k--) if(g_pm[k].tk == t) { g_barm[n].hunt = g_pm[k].hunt; break; }
      PrintFormat("📦 เตรียมกล่องที่ SL %s ของไม้ล่า #%I64u (%s) — ชน SL = เปิดกล่อง", DoubleToString(sl, _Digits), t, SideTxt(g_barm[n].side));
   }
}

void BoxLiveStep(datetime now, int ts, long now_msc, double bid, double ask, bool xp) {
   for(int s = 0; s < 2; s++) {
      ulong t = g_box.tk[s];
      if(g_box.st[s] == BOX_WAIT && t != 0 && !OrderSelect(t)) {
         if(StopWasFilled(t)) { g_box.st[s] = BOX_OPEN; g_last_status = StringFormat("✅ %s #%I64u ถูกเกี่ยว (ไม้ที่ %d ของกล่อง)", BoxTag(s), t, BoxSeq(g_box, s)); Print(g_last_status); }
         else { g_box.st[s] = BOX_CXL; g_box.tk[s] = 0; PrintFormat("⚠️ %s #%I64u หายไปโดยไม่ถูกเกี่ยว → ยกเลิกฝั่งนี้", BoxTag(s), t); }
      }
      if(g_box.st[s] != BOX_OPEN) continue;
      if(PositionSelectByTicket(t)) { if(PosShielded(t)) g_box.sh[s] = true; continue; }
      int r = BoxCloseReason(t);
      if(r < 0) {   // ดีลปิดยังไม่มาในประวัติ → รอไม่เกิน 30 วิ แล้วถือว่าปิดแบบอื่น
         if(g_box.wait[s] == 0) g_box.wait[s] = now_msc;
         if(now_msc - g_box.wait[s] < 30000) continue;
         r = 0;
      }
      g_box.st[s] = (r == 1 && !g_box.sh[s]) ? BOX_SL : BOX_DONE;
      if(g_box.st[s] == BOX_SL && g_box.sl_msc == 0) g_box.sl_msc = now_msc;
      g_last_status = StringFormat("💰 ไม้ %s ปิด (%s)", BoxTag(s), (g_box.st[s] == BOX_SL ? "ชน SL" : g_box.sh[s] ? "โล่แล้ว / ไม่ชน SL" : "ไม่ชน SL"));
      Print(g_last_status);
   }
   for(int s = 0; s < 2; s++) {   // ไม้ฝั่ง s ปิดแบบไม่ชน SL / โล่แล้ว → ลบ Stop อีกฝั่ง | ชน SL แล้วอีกฝั่งไม่ถูกเกี่ยวใน 30 วิ (ไม่ควรเกิด) → ลบ
      int o = 1 - s;
      if(g_box.st[o] != BOX_WAIT || g_box.tk[o] == 0) continue;
      if(g_box.st[s] == BOX_DONE || (g_box.st[s] == BOX_OPEN && g_box.sh[s]) ||
         (g_box.st[s] == BOX_SL && g_box.sl_msc > 0 && now_msc - g_box.sl_msc > 30000)) BoxCancelLive(o);
   }
   if(!BoxAnyFill(g_box)) {
      bool tok  = (ts == TS_OPEN) && !NearBreak(now);
      bool anyp = (g_box.tk[0] != 0 || g_box.tk[1] != 0);
      bool expd = (now >= BoxExpiry(g_box));
      if(expd || xp || (anyp && !tok)) {   // ครบอายุกล่อง (v18.82) / มีไม้โล่แล้ว (v18.89) / เข้าช่วงห้ามเวลา โดยยังไม่มีฝั่งไหนถูกเกี่ยว → ลบทั้ง 2 ใบ
         BoxCancelLive(0); BoxCancelLive(1);
         if(BoxDone(g_box)) { g_last_status = StringFormat("📦 กล่อง %d: ไม่ถูกเกี่ยว%s → ลบ Stop", g_box.id, (expd ? StringFormat("ภายใน %d นาที", InpBoxLife_Min) : xp ? " (มีไม้ที่โล่แล้ว → งดกล่อง)" : " (เข้าช่วงห้ามเวลา)")); Print(g_last_status); }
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

// เริ่ม EA ใหม่: ชุดล่าเริ่มใหม่ (ขั้น / ไม้เสีย = 0) — ไม้ที่ถือ ถือต่อด้วย SL เดิม + จัดการกำไร (ไม่สังกัดชุด)
void HuntRestore() {
   for(int h = 0; h < 2; h++) HuntClear(g_h[h]);
   BoxClear(g_box); g_box_seq = 0; g_box_new = false; ArrayResize(g_barm, 0);   // v18.75-76: Stop ของกล่องที่ค้างถูกลบในรอบซิงก์แรก
   int np = 0;
   for(int i = OrdersTotal() - 1; i >= 0; i--) {
      ulong t = OrderGetTicket(i);
      int   s = -1;
      if(t != 0 && IsOurOrder() && OrderGetInteger(ORDER_MAGIC) == InpMagic && HuntOrderType(OrderGetInteger(ORDER_TYPE), s)) np++;
   }
   if(np > 0) PrintFormat("♻️ เริ่มใหม่: ยอด / ไม้เสียของชุดเดิมไม่ได้เก็บไว้ → Stop ที่ค้าง %d ใบ ถูกรับต่อเมื่อ Z_reg ถึง %.1f (เริ่มชุดใหม่) ไม่งั้นถูกลบ", np, InpHuntStartZ);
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

// สถานะไม้ (สร้างเมื่อเห็นไม้ครั้งแรก) — v18.88 เส้น Z อยู่ฝั่งไหนดูจาก Z ตอนนี้ (ไม้ใหม่ = ตอนเข้า) | รีสตาร์ท: SL อยู่ฝั่งกำไรแล้ว = ถือว่าโล่แล้ว
//   ไม้ที่เปิดหลังชุดล่าของฝั่งเริ่ม = ไม้ของชุดนั้น (ไม้ที่ค้างจากก่อนรีสตาร์ท = ไม่สังกัดชุด)
int PosMonGet(ulong tk, long pid, long open_msc, long now_msc, double prof, int dir, double open_px, double sl) {
   for(int i = ArraySize(g_pm) - 1; i >= 0; i--) if(g_pm[i].tk == tk) return i;
   int n    = ArraySize(g_pm);
   int side = (dir == -1) ? 0 : 1;
   int  h    = side;
   bool own  = PositionGetInteger(POSITION_MAGIC) == InpMagic && g_h[h].active && open_msc >= (long)g_h[h].start * 1000;   // ไม้ของกล่อง (v18.75) ไม่สังกัดชุดล่า
   ArrayResize(g_pm, n + 1);
   g_pm[n].tk       = tk;
   g_pm[n].open_msc = open_msc;
   g_pm[n].mfe      = MathMax(0.0, prof);
   g_pm[n].mfe_msc  = now_msc;
   g_pm[n].sh       = (sl > 0.0 && dir * (sl - open_px) > _Point * 0.5);
   g_pm[n].sh_msc   = g_pm[n].sh ? now_msc : 0;
   g_pm[n].shield   = 0.0;
   g_pm[n].sl_try   = 0;
   g_pm[n].xr       = 0;
   g_pm[n].old      = (now_msc - open_msc > 5000);
   g_pm[n].zin_ok   = false;
   g_pm[n].zin      = 0.0;
   if(g_pm[n].old) { double zh = 0.0; if(ZRegHistAt((datetime)(open_msc / 1000), open_px, zh)) { g_pm[n].zin = zh; g_pm[n].zin_ok = true; } }
   else if(g_z_valid) { g_pm[n].zin = g_z_reg; g_pm[n].zin_ok = true; }
   g_pm[n].zset     = g_pm[n].zin_ok || g_z_valid;
   g_pm[n].zon      = g_pm[n].zin_ok ? ZExitOn(dir, g_pm[n].zin) : (g_z_valid && ZExitOn(dir, g_z_reg));
   g_pm[n].hf       = HalfMode() && g_pm[n].old && PositionGetDouble(POSITION_VOLUME) < TradeLot() - 1e-9;   // v18.91 เฉพาะโหมดปิดครึ่ง
   if(g_pm[n].old)
      PrintFormat("♻️ ไม้ #%I64u: Z ตอนเข้า %s | %s%s", tk, (g_pm[n].zin_ok ? StringFormat("%+.2f", g_pm[n].zin) : "คิดไม่ได้ (ไม่มี TP2)"),
                  (g_pm[n].zon ? "เส้น Z อยู่ฝั่งกำไร" : "ไม่ใช้กฎเส้น Z"), (g_pm[n].hf ? " | Volume < Lot = ปิดครึ่งแล้ว" : ""));
   g_pm[n].fin      = false;
   g_pm[n].wk = false; g_pm[n].cutw = 0; g_pm[n].td = 0.0; g_pm[n].ti = 0; g_pm[n].tnext = 0; g_pm[n].tsrc = 0; g_pm[n].tfail = 0;   // v18.94
   if(g_pm[n].sh && now_msc - open_msc > 5000)
      PrintFormat("♻️ ไม้ #%I64u SL อยู่ฝั่งกำไร %+.0f จุด → ถือว่าโล่แล้ว", tk, PriceToPts(dir * (sl - open_px)));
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


// โล่ (v18.87): SL ยังไม่ถึงโล่ → ย้าย (ไม่สำเร็จ ลองใหม่ทุก 1 วิ) | ราคาย้อนถึงโล่ / ชิดเกินจะวาง SL → ปิดไม้ทันที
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


// v18.94 เริ่มไล่จี้ SL (ระยะที่แคบกว่าชนะ) → true = เริ่ม / เปลี่ยนระยะ
bool TrailStart(int k, double pts, int sec, int src) {
   if(g_pm[k].td > 0.0 && g_pm[k].td <= pts + 1e-9) return false;
   g_pm[k].td = pts; g_pm[k].ti = MathMax(1, sec); g_pm[k].tnext = 0; g_pm[k].tsrc = src; g_pm[k].tfail = 0;
   return true;
}

// v18.94 ดึง SL ไล่จี้ทุก ti วินาที (ขยับเฉพาะเมื่อดีกว่า SL เดิม | ชิดเกินระยะขั้นต่ำของโบรก → รอรอบถัดไป)
void TrailLive(int k, ulong ticket, int dir, double bid, double ask, long now_msc) {
   if(g_pm[k].td <= 0.0 || now_msc < g_pm[k].tnext || !PositionSelectByTicket(ticket)) return;
   g_pm[k].tnext = now_msc + (long)g_pm[k].ti * 1000;
   double want = TrailPx(dir, bid, ask, g_pm[k].td), cur = PositionGetDouble(POSITION_SL);
   if(cur > 0.0 && dir * (want - cur) <= _Point * 0.5) return;
   double stops  = (double)SymbolInfoInteger(_Symbol, SYMBOL_TRADE_STOPS_LEVEL)  * _Point;
   double freeze = (double)SymbolInfoInteger(_Symbol, SYMBOL_TRADE_FREEZE_LEVEL) * _Point;
   double px     = (dir == 1) ? bid : ask;
   if(dir * (px - want) <= MathMax(stops, freeze) + _Point) return;
   trade.SetExpertMagicNumber((ulong)PositionGetInteger(POSITION_MAGIC));
   if(trade.PositionModify(ticket, want, PositionGetDouble(POSITION_TP))) g_pm[k].tfail = 0;
   else if(++g_pm[k].tfail % 30 == 1)
      PrintFormat("⚠️ ไล่จี้ SL #%I64u → %s ไม่สำเร็จ: %u %s (ลองใหม่ทุก %d วิ)", ticket, DoubleToString(want, _Digits), trade.ResultRetcode(), trade.ResultRetcodeDescription(), g_pm[k].ti);
}

// v18.94 ตัดจบฉุกเฉิน (EA จริง): ไม้ล่าที่แท่ง (TF ของ Z) ที่เข้าปิดแล้ว → ประเมินครั้งเดียว | โล่แล้ว = ยกเว้น | รีสตาร์ท = ประเมินย้อนด้วยแท่งนั้น
void WickLive(int k, ulong ticket, int dir, double open, double prof) {
   if(g_pm[k].sh || g_pm[k].xr != 0) { g_pm[k].wk = true; return; }
   datetime ot = (datetime)(g_pm[k].open_msc / 1000);
   int      bs = iBarShift(_Symbol, InpZ_Timeframe, ot, false);
   if(bs < 1) return;   // แท่งที่เข้ายังไม่ปิด / ข้อมูลยังไม่พร้อม
   datetime bt = iTime(_Symbol, InpZ_Timeframe, bs);
   double   bo = iOpen(_Symbol, InpZ_Timeframe, bs), bc = iClose(_Symbol, InpZ_Timeframe, bs);
   if(bt <= 0 || bt > ot || bo <= 0.0 || bc <= 0.0) return;
   g_pm[k].wk = true;
   int v = WickVerdict(dir, open, bo, bc, prof);
   if(v == 1 || v == 2) { g_pm[k].xr = XR_CUT; g_pm[k].cutw = v; g_pm[k].next_try = 0; }
   else if(v == 3) TrailStart(k, InpWickTrail_Pts, InpWickTrail_Sec, 1);
   g_last_status = StringFormat("🔎 ไม้ #%I64u แท่ง %s ที่เข้าปิด (O %s / C %s, เข้า %s): %s | กำไร %+.0f จุด → %s", ticket, TimeToString(bt, TIME_MINUTES),
                                DoubleToString(bo, _Digits), DoubleToString(bc, _Digits), DoubleToString(open, _Digits), (v == 1 ? "ไม่อยู่ในไส้" : "อยู่ในไส้"), PriceToPts(prof),
                                (v == 1 || v == 2) ? "ตัดจบ" : (v == 3) ? StringFormat("ไล่จี้ SL ห่าง %.0f ทุก %d วิ + งดล่า", InpWickTrail_Pts, InpWickTrail_Sec) : "ถือต่อ (กำไร ≤ 0)");
   Print(g_last_status);
}

// v18.87 ทุกไม้ (ทุก tick + 200 ms): จดกำไรสูงสุด → โล่ (กำไร > InpShieldTrig_Pts → SL = ราคาเข้า + InpShieldLock_Pts ครั้งเดียว)
//   → v18.88-90 แตะเส้น Z (SELL Z_reg ≤ InpExitZ / BUY ≥ −InpExitZ, เฉพาะไม้ที่เส้นอยู่ฝั่งกำไรตอนเข้า): กำไร > InpHalfMinProfit_Pts = ปิดครึ่ง + โล่ + TP2 ไม่งั้นปิดทั้งไม้ → บังคับปิด InpCloseBeforeBreak_Sec ก่อนตลาดพักรายวัน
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
      long   mg   = PositionGetInteger(POSITION_MAGIC);
      int    k    = PosMonGet(ticket, PositionGetInteger(POSITION_IDENTIFIER), PositionGetInteger(POSITION_TIME_MSC), now_msc, prof, dir, open,
                             PositionGetDouble(POSITION_SL));
      if(prof > g_pm[k].mfe) { g_pm[k].mfe = prof; g_pm[k].mfe_msc = now_msc; }
      if(!g_pm[k].sh && ShieldHit(prof) && PositionSelectByTicket(ticket)) {   // โล่ (ครั้งเดียว, ย้ายเฉพาะเมื่อดีกว่า SL เดิม)
         double want = ShieldPx(open, dir), cur = PositionGetDouble(POSITION_SL);
         bool   bet  = (cur > 0.0 && dir * (cur - want) >= -_Point * 0.5);
         g_pm[k].sh     = true;
         g_pm[k].sh_msc = now_msc;
         g_pm[k].shield = bet ? 0.0 : want;
         g_pm[k].sl_try = 0;
         g_last_status = StringFormat("🛡️ โล่ #%I64u (%s) กำไร %+.0f จุด (> %.0f) → %s", ticket, PositionGetString(POSITION_COMMENT), PriceToPts(prof), InpShieldTrig_Pts,
                                      (bet ? StringFormat("SL เดิม %s ดีกว่าแล้ว (ไม่ย้าย)", DoubleToString(cur, _Digits))
                                           : StringFormat("ย้าย SL ไป %s (ราคาเข้า %+.0f)", DoubleToString(want, _Digits), InpShieldLock_Pts)));
         Print(g_last_status);
      }
      if(g_pm[k].fin) continue;   // ราคาเลยโล่ → ส่งปิดแล้ว (รอไม้หาย)
      if(g_pm[k].shield > 0.0 && now_msc >= g_pm[k].sl_try && PositionSelectByTicket(ticket)) {
         SLSync(k, ticket, dir, bid, ask, now_msc);
         if(g_pm[k].fin) continue;
      }
      if(!g_pm[k].wk && mg == InpMagic) WickLive(k, ticket, dir, open, prof);   // v18.94 ตัดจบฉุกเฉิน (แท่งที่เข้าปิด)
      if(g_pm[k].xr == 0) {
         if(bf > 0 && now >= bf) g_pm[k].xr = XR_BREAK;
         else if(g_z_valid) {
            if(!g_pm[k].zset) {
               g_pm[k].zset = true; g_pm[k].zon = ZExitOn(dir, g_z_reg);
               if(!g_pm[k].zin_ok && !g_pm[k].old) { g_pm[k].zin = g_z_reg; g_pm[k].zin_ok = true; }
            }
            else if(g_pm[k].hf) { if(g_pm[k].zin_ok && TP2Hit(dir, g_pm[k].zin, g_z_reg)) g_pm[k].xr = XR_TP2; }   // v18.90 ครึ่งหลัง → TP2
            else if(g_pm[k].zon && ZExitHit(dir, g_z_reg)) {   // แตะเส้น Z
               if(!HalfMode()) {   // v18.94 โหมดหลัก = ไล่จี้ SL
                  if(TrailStart(k, InpTrail_Pts, InpTrail_Sec, 2)) {
                     g_last_status = StringFormat("🎯 ไม้ #%I64u แตะเส้น Z (Z %+.2f) กำไร %+.0f จุด → ไล่จี้ SL ห่าง %.0f ทุก %d วิ + งดล่า", ticket, g_z_reg, PriceToPts(prof), InpTrail_Pts, InpTrail_Sec);
                     Print(g_last_status);
                  }
               }
               else g_pm[k].xr = (HalfProfOK(prof) && HalfLot(PositionGetDouble(POSITION_VOLUME)) > 0.0) ? XR_HALF : XR_ZEXIT;   // v18.90 โหมดปิดครึ่ง: กำไร > InpHalfMinProfit_Pts = ปิดครึ่ง ไม่งั้นปิดทั้งไม้
            }
         }
         if(g_pm[k].xr != 0) g_pm[k].next_try = 0;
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
               if(!g_pm[k].sh) { g_pm[k].sh = true; g_pm[k].sh_msc = now_msc; }
               bool bet = (cur > 0.0 && dir * (cur - want) >= -_Point * 0.5);
               if(!bet) { g_pm[k].shield = want; g_pm[k].sl_try = 0; }
               g_last_status = StringFormat("✂️ ปิดครึ่งแรก %.2f lot #%I64u (%s) ที่เส้น Z (Z %+.2f) กำไร %+.0f จุด → โล่ %s (ราคาเข้า %+.0f) | TP2 %s",
                                            hv, ticket, cm, g_z_reg, PriceToPts(prof), DoubleToString(bet ? cur : want, _Digits), InpHalfLock_Pts,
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
                 : (g_pm[k].xr == XR_CUT)   ? CutTxt(g_pm[k].cutw)
                 : (g_pm[k].xr == XR_TP2)   ? StringFormat("TP2 %s, Z ตอนนี้ %+.2f", TP2Txt(dir, g_pm[k].zin), g_z_reg)
                                            : StringFormat("แตะเส้น Z: %s, Z ตอนนี้ %+.2f, กำไรไม่เกิน %.0f", ZExitTxt(dir), g_z_reg, InpHalfMinProfit_Pts);
      if(trade.PositionClose(ticket)) {
         g_last_status = StringFormat("%s ตัดจบ (%s) #%I64u (%s) เข้า %s | กำไร %+.0f จุด (สูงสุด %+.0f)%s", (g_pm[k].xr == XR_BREAK ? "⏱️" : g_pm[k].xr == XR_CUT ? "🚨" : "🎯"), why, ticket, cm,
                                      TimeToString((datetime)(g_pm[k].open_msc / 1000), TIME_MINUTES|TIME_SECONDS), PriceToPts(prof), PriceToPts(g_pm[k].mfe),
                                      (g_pm[k].hf ? " | ครึ่งหลัง" : g_pm[k].sh ? " | โล่แล้ว" : ""));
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
      color  clr = SideColor(s);
      ObjectDelete(0, OBJ_PREFIX + "HL_NX" + IntegerToString(s));   // v18.86 ไม่มีเส้นขั้นถัดไปแล้ว
      if(!g_h[s].active) { ObjectDelete(0, np); ObjectDelete(0, ns); ObjectDelete(0, nl); continue; }
      datetime t0 = g_h[s].start;
      SetLevelLine(np, t0, t1, g_h[s].e, clr, STYLE_DOT, 1, StringFormat("ชุดล่า %d %s | ยอดตั้งแต่เริ่มไล่ %s | ไม้ชุดนี้ %d เสีย %d", g_h[s].id, SideTxt(s),
                   DoubleToString(g_h[s].e, _Digits), g_h[s].fills, g_h[s].losses));
      if(g_h[s].tk == 0) { ObjectDelete(0, ns); ObjectDelete(0, nl); continue; }
      SetLevelLine(ns, t0, t1, g_h[s].op, clr, STYLE_SOLID, 2, StringFormat("%s STOP @ %s (ห่างยอด %.0f จุด) | ไม้ที่ %d ของชุด %d", SideTxt(s), DoubleToString(g_h[s].op, _Digits),
                                                                     PriceToPts(MathAbs(g_h[s].e - g_h[s].op)), g_h[s].fills + 1, g_h[s].id));
      SetLevelLine(nl, t0, t1, g_h[s].osl, clr, STYLE_DASH, 1, StringFormat("SL สำรองของ %s STOP @ %s (Stop ± %.0f) — ถูกเกี่ยวแล้วตั้ง SL ที่ Z สูงสุดในแท่ง + %.1f", SideTxt(s), DoubleToString(g_h[s].osl, _Digits),
                                                                                   InpMaxRisk_Pts, InpSL_ZAdd));
   }
}

//====================================================================
// 🧪 TICK REPLAY — จำลองระบบ Stop ไล่หลังยอดจาก tick จริง (กติกาเดียวกับ EA จริง)
//====================================================================
#define RX_OPEN     0   // ถูกเกี่ยวแล้ว ถืออยู่
#define RX_SL       1   // ชน SL (ไม้ล่า = ส่งต่อกล่องได้)
#define RX_BREAK    2   // v18.87 บังคับปิดก่อนตลาดพักรายวัน
#define RX_SHIELD   3   // v18.87 ชนโล่ (SL ที่ย้ายไปราคาเข้า + InpShieldLock_Pts) — ไม่นับเป็นชน SL
#define RX_WEEK     4   // บังคับปิดก่อนตลาดปิดสัปดาห์
#define RX_ZEXIT    5   // v18.88 แตะเส้น Z (v18.90: กำไรไม่ถึง → ปิดทั้งไม้)
#define RX_TP2      6   // v18.90 ครึ่งหลังถึง TP2 (Z ตรงข้ามกับ Z ตอนเข้า)
#define RX_TRAIL    7   // v18.94 ชน SL ไล่จี้ — ไม่นับเป็นชน SL
#define RX_CUT      8   // v18.94 ตัดจบฉุกเฉิน (แท่งที่เข้าปิด)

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
   datetime brk_close;      // v18.87 เวลาบังคับปิดก่อนตลาดพักรายวัน (0 = ไม่มี)
   bool     sh;             // v18.87 โล่แล้ว
   long     sh_msc;         // v18.87 เวลาที่โล่
   double   sh_px;          // v18.87 SL หลังโล่
   bool     zon;            // v18.88 เส้น Z อยู่ฝั่งกำไรตอนเข้า → ใช้ตัดจบที่เส้น Z
   double   z_out;          // v18.88 Z_reg ตอนออก
   bool     hf;             // v18.90 ปิดครึ่งแรกแล้ว
   long     hf_msc;         // v18.90 เวลาปิดครึ่งแรก
   double   hf_px, hf_lot;  // v18.90 ราคา / Lot ที่ปิดครึ่งแรก
   double   hf_pnl;         // v18.90 กำไรครึ่งแรก (จุด)
   bool     wk;             // v18.94 ประเมินไส้ตอนแท่งที่เข้าปิดแล้ว (ไม้กล่อง = ไม่ประเมิน)
   datetime wbt;            // v18.94 เวลาแท่ง (TF ของ Z) ที่เข้า
   int      cutw;           // v18.94 ตัดจบฉุกเฉิน: 1 = ไม่อยู่ในไส้ / 2 = กำไรน้อย
   double   tr_d;           // v18.94 ไล่จี้ SL ห่างกี่จุด (0 = ไม่ไล่จี้)
   int      tr_i;           // v18.94 ดึงทุกกี่วินาที
   long     tr_next;        // v18.94 ดึงครั้งถัดไป (msc)
   int      tr_src;         // v18.94 1 = หลังแท่งที่เข้าปิด / 2 = แตะเส้น Z
   double   zr_in;          // Z_reg ตอนถูกเกี่ยว
   double   rung_z;         // v18.86 Z สูงสุดในแท่งตอนถูกเกี่ยว (ทิศของฝั่ง)
   double   rung_px;        // v18.86 ราคา High (SELL) / Low (BUY) ของแท่งที่ใช้คิด Z สูงสุด
   double   sl_rung_px;     // v18.86 ราคาที่ Z = Z สูงสุด + 0.1 (SELL + สเปด) ก่อนติดเพดาน
   int      loss_n;         // ไม้เสียของชุดก่อนไม้นี้
   bool     capped;         // SL ถูกจำกัดด้วยเพดาน InpMaxRisk_Pts (ราคาที่ Z สูงสุด + 0.1 ไกลกว่า)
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
int        g_rp_box_arm   = 0;       // v18.85 ไม้ล่าที่ถูกเตรียมกล่อง
int        g_rp_box_asl   = 0;       // v18.85 ในนั้น: ชน SL
int        g_rp_box_busy  = 0;       // v18.85 ชน SL ตอนมีกล่องทำงานอยู่
int        g_rp_box_gate  = 0;       // v18.84 ชน SL แต่ Z ของ TF ยืนยันไม่เคยถึงระหว่างรอ
int        g_rp_box_gnd   = 0;       // v18.84 ชน SL แต่ไม่มีข้อมูล Z ของ TF ยืนยันเลย
ZCache     g_rp_cz;                  // v18.85 แคช Z ของ TF ยืนยัน (Replay)
datetime   g_rp_cz_bt     = 0;
int        g_rp_box_nf    = 0;       // กล่องที่ไม่ถูกเกี่ยวเลย (รวมข้ามแท่ง)
int        g_rp_box_2sl   = 0;       // กล่องที่ชน SL ทั้ง 2 ฝั่ง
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

// v18.94 ไม้จำลองโล่แล้ว / ไล่จี้อยู่ → งดล่า + งดกล่อง, ปิดที่ SL ไม่นับเป็นชน SL
bool RProt(int i) { return g_rt[i].sh || g_rt[i].tr_d > 0.0; }
bool RTrailStart(int i, double pts, int sec, int src) {
   if(g_rt[i].tr_d > 0.0 && g_rt[i].tr_d <= pts + 1e-9) return false;
   g_rt[i].tr_d = pts; g_rt[i].tr_i = MathMax(1, sec); g_rt[i].tr_next = 0; g_rt[i].tr_src = src;
   return true;
}
// v18.94 Open / Close ของแท่ง (TF ของ Z) เวลา bt จากแท่งที่โหลดไว้ (แท่งปิดแล้ว)
bool ReplayBarOC(datetime bt, double &bo, double &bc) {
   for(int b = MathMin(g_rp_b, ArraySize(g_rr) - 1); b >= 0; b--) {
      if(g_rr[b].time < bt) return false;
      if(g_rr[b].time == bt) { bo = g_rr[b].open; bc = g_rr[b].close; return true; }
   }
   return false;
}

void ReplayReset() {
   ArrayResize(g_rt, 0);
   ArrayResize(g_ropen, 0);
   ArrayResize(g_rr, 0);
   g_rp_b = -1; g_rp_bar_t = 0; g_rp_zc.ok = false; g_rp_bhi = 0.0; g_rp_blo = 0.0; g_rp_blk_bar = 0; g_rp_blk_n = 0;
   g_rp_sw_ok = false; g_rp_sw_lo = 0.0; g_rp_sw_hi = 0.0;
   for(int h = 0; h < 2; h++) HuntClear(g_rh[h]);
   g_rp_hunt_seq = 0; g_rp_halts = 0;
   BoxClear(g_rb); g_rp_box_seq = 0; g_rp_box_arm = 0; g_rp_box_asl = 0; g_rp_box_busy = 0; g_rp_box_gate = 0; g_rp_box_gnd = 0; g_rp_cz.ok = false; g_rp_cz_bt = 0; g_rp_box_nf = 0; g_rp_box_2sl = 0; ArrayResize(g_rbarm, 0);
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
   if(InpBoxOn && !ReplayShieldOpen()) ReplayBoxArm();   // v18.76: แท่งปิด → เตรียมกล่องที่ SL ของไม้ล่าที่ยังถือ (v18.87: ยังไม่โล่)
}

// v18.76 แท่งปิด (ก่อนเล่น tick แรกของแท่งใหม่): ไม้ล่าจำลองที่ยังถือ (ยังไม่โล่) → เตรียมกล่องที่ราคา SL ของไม้นั้น
void ReplayBoxArm() {
   for(int k = 0; k < ArraySize(g_ropen); k++) {
      int i = g_ropen[k];
      if(g_rt[i].box > 0 || RProt(i) || g_rt[i].reason != RX_OPEN) continue;
      bool has = false;
      for(int a = ArraySize(g_rbarm) - 1; a >= 0; a--) if(g_rbarm[a].ri == i) { has = true; break; }
      if(has) continue;
      int n = ArraySize(g_rbarm);
      ArrayResize(g_rbarm, n + 1, 16);
      g_rbarm[n].tk = 0; g_rbarm[n].ri = i; g_rbarm[n].side = g_rt[i].side; g_rbarm[n].hunt = g_rt[i].hunt; g_rbarm[n].sl = g_rt[i].sl; g_rbarm[n].wait = 0;
      g_rbarm[n].hok = false; g_rbarm[n].hz = 0.0; g_rbarm[n].hfin = false;
      g_rp_box_arm++;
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

bool RDone(int r) { return (r == RX_SL || r == RX_BREAK || r == RX_WEEK || r == RX_SHIELD || r == RX_ZEXIT || r == RX_TP2 || r == RX_TRAIL || r == RX_CUT); }

// v18.90 ปิดครึ่งแรกของไม้จำลองที่เส้น Z → โล่ +InpHalfLock_Pts (ย้ายเฉพาะเมื่อดีกว่า) + TP2
void ReplayHalf(int i, long msc, double px, double hv) {
   int d = g_rt[i].dir;
   g_rt[i].hf = true; g_rt[i].hf_msc = msc; g_rt[i].hf_px = px; g_rt[i].hf_lot = hv;
   g_rt[i].hf_pnl = PriceToPts(d * (px - g_rt[i].p_in));
   double sp = ND(g_rt[i].p_in + d * PtsToPrice(InpHalfLock_Pts));
   if(d * (sp - g_rt[i].sl) > 0.0) g_rt[i].sl = sp;
   if(!g_rt[i].sh) { g_rt[i].sh = true; g_rt[i].sh_msc = msc; }
   g_rt[i].sh_px = g_rt[i].sl;
   g_lbl_ver++;
}

// ปิดไม้จำลอง (index ใน g_rt)
void ReplayClose(int i, long msc_out, double price, int reason) {
   if(i < 0 || g_rt[i].reason != RX_OPEN) return;
   g_rt[i].msc_out = msc_out;
   g_rt[i].p_out   = price;
   g_rt[i].reason  = reason;
   g_rt[i].z_out   = g_rp_zr;
   double diff     = (g_rt[i].dir == -1) ? (g_rt[i].p_in - price) : (price - g_rt[i].p_in);
   ProfitAvgAdd(i, msc_out, diff);
   if(g_rt[i].hf && g_rt[i].lot > 0.0) {   // v18.90 ปิดครึ่งแรกไปแล้ว → กำไรรวม = ครึ่งแรก + ครึ่งหลัง (คิดเป็นจุดต่อ Lot เต็ม)
      double rem = g_rt[i].lot - g_rt[i].hf_lot;
      diff = (PtsToPrice(g_rt[i].hf_pnl) * g_rt[i].hf_lot + diff * rem) / g_rt[i].lot;
   }
   g_rt[i].pnl     = PriceToPts(diff);
   g_rt[i].usd     = diff * g_rt[i].lot * g_contract;
   int h = g_rt[i].side;   // ไม้ของชุดล่าที่ยังล่าอยู่ → สุทธิของชุด + นับไม้เสีย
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
   int side = h;
   int dir  = SideDir(side);
   g_rt[i].side = side; g_rt[i].hunt = g_rh[h].id; g_rt[i].box = 0; g_rt[i].seq = g_rh[h].fills + 1;
   g_rt[i].p_order = g_rh[h].op; g_rt[i].peak = g_rh[h].e; g_rt[i].msc_in = msc; g_rt[i].dir = dir; g_rt[i].lot = TradeLot();
   // v18.86 SL หลังถูกเกี่ยว = Z สูงสุดในแท่ง (High / Low ของแท่งถึง tick นี้) + InpSL_ZAdd (SELL + สเปด) | คิดไม่ได้ = SL สำรอง
   double zsl = g_rh[h].osl, zmx = 0.0, zraw = g_rh[h].osl;
   double zext = (side == 0) ? MathMax(g_rp_bhi, bid) : ((g_rp_blo > 0.0) ? MathMin(g_rp_blo, bid) : bid);
   if(!HuntZSL(g_rp_zc, side, zext, price, ask - bid, zsl, zmx, zraw)) { zsl = g_rh[h].osl; zraw = zsl; }
   else {
      double stops = (double)SymbolInfoInteger(_Symbol, SYMBOL_TRADE_STOPS_LEVEL) * _Point;
      if(side == 0 && zsl < ask + stops + _Point) zsl = ask + stops + _Point;
      if(side == 1 && zsl > bid - stops - _Point) zsl = bid - stops - _Point;
      zsl = ND(zsl);
   }
   g_rt[i].p_in = price; g_rt[i].sl = zsl; g_rt[i].sl0 = zsl;
   g_rt[i].brk_close = BreakForceAt((datetime)(msc / 1000)); g_rt[i].sh = false; g_rt[i].sh_msc = 0; g_rt[i].sh_px = 0.0; g_rt[i].hf = false; g_rt[i].hf_msc = 0; g_rt[i].hf_px = 0.0; g_rt[i].hf_lot = 0.0; g_rt[i].hf_pnl = 0.0;
   g_rt[i].wk = false; g_rt[i].wbt = g_rp_bar_t; g_rt[i].cutw = 0; g_rt[i].tr_d = 0.0; g_rt[i].tr_i = 0; g_rt[i].tr_next = 0; g_rt[i].tr_src = 0;   // v18.94
   g_rt[i].zr_in = g_rp_zr; g_rt[i].zon = ZExitOn(dir, g_rp_zr); g_rt[i].z_out = 0.0;
   g_rt[i].rung_z = zmx; g_rt[i].rung_px = zext; g_rt[i].sl_rung_px = zraw; g_rt[i].loss_n = g_rh[h].losses;
   g_rt[i].capped = (MathAbs(zsl - ND(zraw)) > _Point * 0.5); g_rt[i].bar_rng = (g_rp_bhi > 0.0 && g_rp_blo > 0.0) ? g_rp_bhi - g_rp_blo : 0.0;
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
   g_rt[i].p_order = BoxPx(g_rb, s); g_rt[i].peak = g_rb.mid; g_rt[i].msc_in = msc; g_rt[i].dir = SideDir(s); g_rt[i].lot = TradeLot();
   g_rt[i].p_in = price; g_rt[i].sl = BoxSL(g_rb, s); g_rt[i].sl0 = g_rt[i].sl;
   g_rt[i].brk_close = BreakForceAt((datetime)(msc / 1000)); g_rt[i].sh = false; g_rt[i].sh_msc = 0; g_rt[i].sh_px = 0.0; g_rt[i].hf = false; g_rt[i].hf_msc = 0; g_rt[i].hf_px = 0.0; g_rt[i].hf_lot = 0.0; g_rt[i].hf_pnl = 0.0;
   g_rt[i].wk = true; g_rt[i].wbt = g_rp_bar_t; g_rt[i].cutw = 0; g_rt[i].tr_d = 0.0; g_rt[i].tr_i = 0; g_rt[i].tr_next = 0; g_rt[i].tr_src = 0;   // v18.94 ไม้กล่องไม่ประเมินไส้
   g_rt[i].zr_in = g_rp_zr; g_rt[i].zon = ZExitOn(SideDir(s), g_rp_zr); g_rt[i].z_out = 0.0;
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
// v18.89 มีไม้จำลองที่โล่แล้วยังถืออยู่ไหม (→ งดล่า + งดกล่อง)
bool ReplayShieldOpen() {
   for(int k = 0; k < ArraySize(g_ropen); k++) if(RProt(g_ropen[k]) && g_rt[g_ropen[k]].reason == RX_OPEN) return true;
   return false;
}

void ReplayBoxTick(long msc, datetime t, double bid, double ask, double stops) {
   bool xp = ReplayShieldOpen();   // v18.89 มีไม้โล่แล้ว → งดกล่อง: ยกเลิกการเตรียม / ไม่เปิดกล่องใหม่ / กล่องที่ยังไม่ถูกเกี่ยว = ลบ
   if(xp) ArrayResize(g_rbarm, 0);
   double czv = 0.0;
   bool   czo = (ArraySize(g_rbarm) > 0) && ConfirmZAt(t, bid, czv, g_rp_cz, g_rp_cz_bt);   // v18.85 Z ของ TF ยืนยันที่ Bid ของ tick นี้
   for(int k = ArraySize(g_rbarm) - 1; k >= 0; k--) {   // v18.76: ไม้ล่าที่เตรียมไว้ → ชน SL = เปิดกล่อง / ปิดแบบอื่น / โล่แล้ว = ยกเลิก
      int i = g_rbarm[k].ri;
      if(g_rt[i].reason == RX_OPEN) { if(RProt(i)) ArmRemove(g_rbarm, k); else ArmNoteZ(g_rbarm[k], czo, czv); continue; }
      if(g_rt[i].reason == RX_SL) {
         ArmNoteZ(g_rbarm[k], czo, czv);   // รวม tick ที่ชน SL
         g_rp_box_asl++;
         if(!InpBoxOn) ;   // ปิดกล่อง → ไม่ทำอะไร
         else if(g_rb.active) g_rp_box_busy++;
         else if(BoxGateOK(g_rbarm[k])) BoxStart(g_rb, t, g_rbarm[k], g_rp_box_seq);   // v18.85 Z ของ TF ยืนยันเคยถึงระหว่างรอ
         else { g_rp_box_gate++; if(!g_rbarm[k].hok) g_rp_box_gnd++; }
      }
      ArmRemove(g_rbarm, k);
   }
   if(!g_rb.active) return;
   for(int s = 0; s < 2; s++) {   // ไม้ที่ถือ: ปิดแล้ว? / โล่แล้ว?
      if(g_rb.st[s] != BOX_OPEN) continue;
      int i = g_rb.ri[s];
      if(g_rt[i].reason == RX_OPEN) { if(RProt(i)) g_rb.sh[s] = true; continue; }
      g_rb.st[s] = (g_rt[i].reason == RX_SL) ? BOX_SL : BOX_DONE;
   }
   for(int s = 0; s < 2; s++) {   // ไม้ฝั่ง s ปิดแบบไม่ชน SL / โล่แล้ว → ยกเลิก Stop อีกฝั่ง
      int o = 1 - s;
      if(g_rb.st[o] == BOX_WAIT && BoxFilled(g_rb.st[s]) && (g_rb.st[s] == BOX_DONE || g_rb.sh[s])) g_rb.st[o] = BOX_CXL;
   }
   if(g_rb.placed) for(int s = 0; s < 2; s++)   // Stop ถูกเกี่ยว
      if(g_rb.st[s] == BOX_WAIT && (s == 0 ? bid <= g_rb.sp : ask >= g_rb.bp)) ReplayOpenBox(s, msc, (s == 0) ? bid : ask);
   if(!BoxAnyFill(g_rb)) {
      bool tok = (GetTimeStateAt(t) == TS_OPEN) && !NearBreak(t);
      if(xp || t >= BoxExpiry(g_rb) || (g_rb.placed && !tok)) { g_rb.st[0] = BOX_CXL; g_rb.st[1] = BOX_CXL; }   // มีไม้โล่แล้ว / ครบอายุกล่อง / ช่วงห้ามเวลา → ลบ
      else if(!g_rb.placed && tok && !SpreadBlocked(g_rp_spread_blk, bid, ask)) {
         if(BoxPassed(g_rb, bid, ask)) { g_rb.st[0] = BOX_CXL; g_rb.st[1] = BOX_CXL; }   // ราคาเลยจุด Stop ก่อนวาง → ยกเลิกกล่อง
         else if(BoxValid(g_rb, 0, bid, ask, stops) && BoxValid(g_rb, 1, bid, ask, stops)) { g_rb.placed = true; }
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

// ไม้ที่ถือด้วยราคา tick (v18.87): SL / ชนโล่ → กำไรสูงสุด / ต่ำสุด / เฉลี่ย → โล่ → เส้น Z (ปิดครึ่ง / ปิดทั้งไม้) → TP2 (ปิดก่อนตลาดพัก / สัปดาห์อยู่ใน ReplayTimeEvents)
void ReplayManageTick(long msc, double bid, double ask, bool zok) {
   for(int k = 0; k < ArraySize(g_ropen); k++) {
      int    i   = g_ropen[k];
      int    d   = g_rt[i].dir;
      double fav = (d == -1) ? (g_rt[i].p_in - ask) : (bid - g_rt[i].p_in);   // ราคาปิดจริง
      double px  = (d == -1) ? ask : bid;
      if(d == -1 ? (ask >= g_rt[i].sl) : (bid <= g_rt[i].sl)) {   // ชน SL / ชนโล่
         ProfitAvgAdd(i, msc, fav);
         ReplayClose(i, msc, px, g_rt[i].tr_d > 0.0 ? RX_TRAIL : g_rt[i].sh ? RX_SHIELD : RX_SL);   // v18.94 ไล่จี้
         continue;
      }
      if(fav > g_rt[i].mfe) { g_rt[i].mfe = fav; g_rt[i].mfe_msc = msc; }
      if(fav < g_rt[i].mae) g_rt[i].mae = fav;
      ProfitAvgAdd(i, msc, fav);
      if(!g_rt[i].sh && ShieldHit(fav)) {   // v18.87 โล่ (ครั้งเดียว, ย้ายเฉพาะเมื่อดีกว่า SL เดิม)
         double sp = ShieldPx(g_rt[i].p_in, d);
         if(d * (sp - g_rt[i].sl) > 0.0) g_rt[i].sl = sp;
         g_rt[i].sh = true; g_rt[i].sh_msc = msc; g_rt[i].sh_px = g_rt[i].sl;
         g_lbl_ver++;
      }
      if(!g_rt[i].wk && g_rp_bar_t > g_rt[i].wbt) {   // v18.94 ตัดจบฉุกเฉิน: แท่งที่เข้าปิดแล้ว (ประเมินครั้งเดียว, โล่แล้ว = ยกเว้น)
         g_rt[i].wk = true;
         double bo = 0.0, bc = 0.0;
         if(!g_rt[i].sh && ReplayBarOC(g_rt[i].wbt, bo, bc)) {
            int v = WickVerdict(d, g_rt[i].p_in, bo, bc, fav);
            if(v == 1 || v == 2) { g_rt[i].cutw = v; ReplayClose(i, msc, px, RX_CUT); continue; }
            if(v == 3) RTrailStart(i, InpWickTrail_Pts, InpWickTrail_Sec, 1);
         }
      }
      if(zok && g_rt[i].zon) {
         if(g_rt[i].hf) { if(TP2Hit(d, g_rt[i].zr_in, g_rp_zr)) ReplayClose(i, msc, px, RX_TP2); }   // v18.90 ครึ่งหลัง → TP2
         else if(ZExitHit(d, g_rp_zr)) {   // แตะเส้น Z
            double hv = HalfLot(g_rt[i].lot);
            if(!HalfMode()) RTrailStart(i, InpTrail_Pts, InpTrail_Sec, 2);   // v18.94 โหมดหลัก = ไล่จี้ SL
            else if(HalfProfOK(fav) && hv > 0.0) ReplayHalf(i, msc, px, hv);   // v18.90 โหมดปิดครึ่ง
            else ReplayClose(i, msc, px, RX_ZEXIT);
         }
      }
      if(g_rt[i].reason == RX_OPEN && g_rt[i].tr_d > 0.0 && msc >= g_rt[i].tr_next) {   // v18.94 ไล่จี้ SL (ขยับเฉพาะเมื่อดีกว่า)
         g_rt[i].tr_next = msc + (long)g_rt[i].tr_i * 1000;
         double tw = TrailPx(d, bid, ask, g_rt[i].tr_d);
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
   bool   pause   = ReplayShieldOpen() || g_rb.active;   // v18.89 มีไม้โล่แล้ว / กล่องทำงาน → ลบ Stop + จบชุดล่าทุกชุด
   for(int h = 0; h < 2; h++) {   // 2 ฝั่ง ทำงานอิสระ
      int s = h;
      if(pause) { g_rh[h].on = false; if(g_rh[h].active) HuntEnd(g_rh[h]); continue; }
      if(g_rh[h].ri >= 0 && g_rt[g_rh[h].ri].reason != RX_OPEN) HuntRearm(g_rh[h], s, bid, ask);   // v18.86 ไม้ของชุดปิดแล้ว → ไล่รอบใหม่
      if(g_rh[h].on && (s == 0 ? bid <= g_rh[h].op : ask >= g_rh[h].op)) {
         ReplayOpen(h, msc, (s == 0) ? bid : ask, bid, ask);
         HuntFilled(g_rh[h], 0);
         g_rh[h].ri = ArraySize(g_rt) - 1;
      }
      if(zok) HuntUpdate(g_rh[h], s, g_rp_zr, bid, ask, t, g_rp_hunt_seq);
      if(allowed && !bar_ok && HuntWant(g_rh[h]) && g_rp_blk_bar != g_rp_bar_t) { g_rp_blk_bar = g_rp_bar_t; g_rp_blk_n++; }
      if(!(allowed && bar_ok && HuntWant(g_rh[h]))) { g_rh[h].on = false; continue; }   // v18.82 ซ้อนไม้ได้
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
      case RX_ZEXIT:    return StringFormat("ตัดจบ Z %.1f", InpExitZ);
      case RX_TP2:      return "TP2";
      case RX_TRAIL:    return "ไล่จี้";
      case RX_CUT:      return "ตัดฉุกเฉิน";
   }
   return "ถืออยู่";
}

// ชื่อเหตุออกของไม้ i
string ReplayExitName(int i) {
   if(g_rt[i].reason == RX_CUT) return (g_rt[i].cutw == 1) ? "ตัดฉุกเฉิน (ไม่อยู่ในไส้)" : StringFormat("ตัดฉุกเฉิน (กำไร ≤ %.0f)", InpWickCut_Pts);   // v18.94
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
      case RX_CUT:      return "CUT";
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
   string tip = StringFormat("จำลอง %s %s STOP %.2f lot @ %s → ได้ %s (%s, %s ของแท่ง) | ยอด %s | SL %s | ปิดก่อนตลาดพัก %s | Z_reg ตอนเกี่ยว %+.2f",
                             tag, (is_sell ? "SELL" : "BUY"), g_rt[i].lot, DoubleToString(g_rt[i].p_order, _Digits), DoubleToString(g_rt[i].p_in, _Digits),
                             TimeToString(t_in, TIME_DATE|TIME_SECONDS), BarMinText(t_in), DoubleToString(g_rt[i].peak, _Digits), DoubleToString(g_rt[i].sl0, _Digits),
                             TimeOrNone(g_rt[i].brk_close, TIME_MINUTES|TIME_SECONDS), g_rt[i].zr_in);
   if(is_box) tip += StringFormat(" | กล่อง %d: รับไม้ต่อจากชุดล่า %d ที่ชน SL → จุดกลาง (SL นั้น) %s, SL = Stop อีกฝั่ง %s", g_rt[i].box, g_rt[i].hunt,
                                  DoubleToString(g_rt[i].rung_px, _Digits), DoubleToString(g_rt[i].sl_rung_px, _Digits));
   else tip += StringFormat(" | Z สูงสุดในแท่ง %.2f%s ที่ %s → SL ที่ Z + %.1f = %s | ไม้เสียของชุดก่อนไม้นี้ %d | แท่งกว้าง %.0f", g_rt[i].rung_z,
                       (g_rt[i].capped ? StringFormat(" ⚠️ SL ติดเพดาน %.0f", InpMaxRisk_Pts) : ""),
                       DoubleToString(g_rt[i].rung_px, _Digits), InpSL_ZAdd, DoubleToString(g_rt[i].sl_rung_px, _Digits), g_rt[i].loss_n, PriceToPts(g_rt[i].bar_rng));
   if(g_rt[i].sh)
      tip += StringFormat(" | 🛡️ โล่ %s → SL %s (%+.0f จุด)", TimeToString((datetime)(g_rt[i].sh_msc / 1000), TIME_MINUTES|TIME_SECONDS),
                          DoubleToString(g_rt[i].sh_px, _Digits), PriceToPts(g_rt[i].dir * (g_rt[i].sh_px - g_rt[i].p_in)));
   tip += !g_rt[i].zon ? " | ไม่ใช้กฎเส้น Z (เส้นอยู่ฝั่งขาดทุนตอนเข้า)"
        : HalfMode()   ? StringFormat(" | 🎯 เส้น Z (%s): กำไร > %.0f ปิดครึ่ง / ไม่ถึงปิดทั้งไม้", ZExitTxt(g_rt[i].dir), InpHalfMinProfit_Pts)
                       : StringFormat(" | 🎯 เส้น Z (%s): ไล่จี้ SL ห่าง %.0f", ZExitTxt(g_rt[i].dir), InpTrail_Pts);
   if(g_rt[i].tr_d > 0.0) tip += StringFormat(" | 🎯 ไล่จี้ SL ห่าง %.0f ทุก %d วิ (%s)", g_rt[i].tr_d, g_rt[i].tr_i, (g_rt[i].tr_src == 1 ? "หลังแท่งเข้าปิด" : "แตะเส้น Z"));   // v18.94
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

// สถิติ: ผลรวม / แยกฝั่ง / ตัดจบ vs SL / สถิติชุดล่า / ขั้นบันได
string ReplayStats() {
   int    n = 0, w = 0, c_sl = 0, c_bk = 0, c_wk = 0, c_sh = 0, c_zx = 0, c_shn = 0, c_tp = 0, c_hf = 0, hf_tp = 0, hf_sh = 0, hf_bk = 0, hf_wk = 0, streak = 0, max_streak = 0, op = 0, sn0 = 0, sn1 = 0;
   double hf_pts = 0.0, zx_pts = 0.0, sh_pts = 0.0, bk_pts = 0.0, sl_pts = 0.0, usd = 0.0, peak = 0.0, dd = 0.0, su0 = 0.0, su1 = 0.0;
   int    hsz = g_rp_hunt_seq + 1;
   int    hn[], hl[];
   double hu[], hz[];
   ArrayResize(hn, hsz); ArrayResize(hu, hsz); ArrayResize(hl, hsz); ArrayResize(hz, hsz);
   ArrayInitialize(hn, 0); ArrayInitialize(hu, 0.0); ArrayInitialize(hl, 0); ArrayInitialize(hz, 0.0);
   int    wz_n = 0, cp_n = 0, cp_w = 0;
   int    c_tr = 0, tr1 = 0, tr2 = 0, c_ct = 0, ct1 = 0, ct2 = 0;      // v18.94 ไล่จี้ / ตัดจบฉุกเฉิน
   double tr_pts = 0.0, tr_usd = 0.0, ct_pts = 0.0, ct_usd = 0.0;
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
      if(g_rt[i].sh) c_shn++;
      if(g_rt[i].capped) { cp_n++; cp_usd += g_rt[i].usd; if(g_rt[i].pnl > 0.0) cp_w++; }
      switch(g_rt[i].reason) {
         case RX_SL:       c_sl++; sl_pts += g_rt[i].pnl; break;
         case RX_BREAK:    c_bk++; bk_pts += g_rt[i].pnl; break;
         case RX_WEEK:     c_wk++; break;
         case RX_SHIELD:   c_sh++; sh_pts += g_rt[i].pnl; break;
         case RX_ZEXIT: c_zx++; zx_pts += g_rt[i].pnl; break;
         case RX_TP2:   c_tp++; break;
         case RX_TRAIL: c_tr++; tr_pts += g_rt[i].pnl; tr_usd += g_rt[i].usd; if(g_rt[i].tr_src == 1) tr1++; else tr2++; break;
         case RX_CUT:   c_ct++; ct_pts += g_rt[i].pnl; ct_usd += g_rt[i].usd; if(g_rt[i].cutw == 1) ct1++; else ct2++; break;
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
   string s = StringFormat("\n   REG %d ไม้ | ชนะ %.0f%% | กำไรสุทธิ $%+.2f | DD $%.2f | ออก: SL %d / โล่ %d / ไล่จี้ %d / ตัดฉุกเฉิน %d / ตัดจบ Z %d / TP2 %d / ก่อนตลาดพัก %d / ปิดสัปดาห์ %d | ถืออยู่ %d",
                           n, (n > 0 ? 100.0 * w / n : 0.0), usd, dd, c_sl, c_sh, c_tr, c_ct, c_zx, c_tp, c_bk, c_wk, op);
   s += StringFormat("\n      🚨 ตัดจบฉุกเฉิน %d ไม้ (ไม่อยู่ในไส้ %d / อยู่ในไส้ กำไร ≤ %.0f %d) $%+.2f เฉลี่ย %+.0f จุด | 🎯 ไล่จี้ออก %d ไม้ (หลังแท่งเข้าปิด %d / แตะเส้น Z %d) $%+.2f เฉลี่ย %+.0f จุด",
                     c_ct, ct1, InpWickCut_Pts, ct2, ct_usd, (c_ct > 0 ? ct_pts / c_ct : 0.0), c_tr, tr1, tr2, tr_usd, (c_tr > 0 ? tr_pts / c_tr : 0.0));
   s += StringFormat("\n      ✂️ ปิดครึ่งที่เส้น Z %d ไม้ (ครึ่งแรกเฉลี่ย %+.0f จุด) → ครึ่งหลัง: TP2 %d / โล่ %d / ก่อนตลาดพัก %d / ปิดสัปดาห์ %d",
                     c_hf, (c_hf > 0 ? hf_pts / c_hf : 0.0), hf_tp, hf_sh, hf_bk, hf_wk);
   s += StringFormat("\n      SELL %d ไม้ $%+.2f | BUY %d ไม้ $%+.2f | เฉลี่ย (จุด): SL %+.0f / โล่ %+.0f / ตัดจบ Z %+.0f / ก่อนตลาดพัก %+.0f | เคยโล่ %d ไม้",
                     sn0, su0, sn1, su1, (c_sl > 0 ? sl_pts / c_sl : 0.0), (c_sh > 0 ? sh_pts / c_sh : 0.0), (c_zx > 0 ? zx_pts / c_zx : 0.0), (c_bk > 0 ? bk_pts / c_bk : 0.0), c_shn);
   s += StringFormat("\n      ชุดล่าที่มีไม้ %d ชุด (สุทธิ ≥ 0: %d = %.0f%%) | ไม้ต่อชุด เฉลี่ย %.1f สูงสุด %d | เสียติดกันสูงสุด %d ไม้ | ชุดแย่สุด $%+.2f%s",
                     hc, hrec, (hc > 0 ? 100.0 * hrec / hc : 0.0), (hc > 0 ? (double)n / hc : 0.0), hmax, max_streak, hworst,
                     ((InpHuntMaxLoss_Pts > 0.0 || InpHuntMaxLosses > 0) ? StringFormat(" | หยุดชุด %d ครั้ง", g_rp_halts) : ""));
   s += StringFormat("\n      ชุดล่า: ไม้เสียต่อชุด เฉลี่ย %.1f สูงสุด %d | Z สูงสุดในแท่งตอนเกี่ยว (สูงสุดต่อชุด) เฉลี่ย %.2f สูงสุด %.2f | ไม้กำไร %d ไม้ Z สูงสุดในแท่งเฉลี่ย %.2f | SL ติดเพดาน %d ไม้ ชนะ %d สุทธิ $%+.2f",
                     (hc > 0 ? (double)lsum / hc : 0.0), lmax, (hc > 0 ? zsum / hc : 0.0), zmax, wz_n, (wz_n > 0 ? wz_sum / wz_n : 0.0), cp_n, cp_w, cp_usd);
   if(InpBoxOn || bxn > 0)
      s += StringFormat("\n   📦 กล่อง: เตรียม %d ไม้ → ชน SL %d → มีกล่องอยู่แล้ว %d | Z %s ไม่ถึง %d%s → เปิด %d กล่อง (ไม่ถูกเกี่ยว %d | SL 2 ฝั่ง %d) | %d ไม้ ชนะ %.0f%% | $%+.2f | DD $%.2f || รวมล่า + กล่อง $%+.2f DD $%.2f",
                        g_rp_box_arm, g_rp_box_asl, g_rp_box_busy, TFName(InpBoxConfirm_TF), g_rp_box_gate, StringFormat(" | ไม่มีข้อมูล %d", g_rp_box_gnd), g_rp_box_seq, g_rp_box_nf, g_rp_box_2sl, bxn, (bxn > 0 ? 100.0 * bxw / bxn : 0.0), bxu, bxdd, tot, tdd);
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
   FileWriteString(h, "hunt_id,seq,side,time_in,stop_price,peak,price_in,lot,sl_init,sl_init_pts,shield_time,zreg_in,zmax_bar,bar_ext_px,sl_z_px,loss_count,sl_capped,bar_range_pts," +
                      "time_out,exit,hold_sec,pnl_pts,usd,profit_min_pts,profit_max_pts,profit_avg_pts,profit_max_sec,shield_on,z_out,shield_pts," +
                      "hunt_start_px,swing20_px,reg_mid_in,h1_zreg_in,h1_slope_pts,m15_slope_pts,sd_reg_pts,half_time,half_pnl_pts\r\n");
   for(int i = 0; i < ArraySize(g_rt); i++) {
      if(!RDone(g_rt[i].reason) || g_rt[i].box > 0) continue;   // v18.75: ไม้ของกล่องไม่ลง CSV
      string ln = StringFormat("%d,%d,%s,%s,%s,%s,%s,%.2f,%s,%.0f,%s,%.3f,",
                               g_rt[i].hunt, g_rt[i].seq, (g_rt[i].dir == -1 ? "SELL" : "BUY"),
                               TimeToString((datetime)(g_rt[i].msc_in / 1000), TIME_DATE|TIME_SECONDS), DoubleToString(g_rt[i].p_order, _Digits),
                               DoubleToString(g_rt[i].peak, _Digits), DoubleToString(g_rt[i].p_in, _Digits), g_rt[i].lot,
                               DoubleToString(g_rt[i].sl0, _Digits), PriceToPts(MathAbs(g_rt[i].sl0 - g_rt[i].p_in)),
                               (g_rt[i].sh ? TimeToString((datetime)(g_rt[i].sh_msc / 1000), TIME_DATE|TIME_SECONDS) : "-"), g_rt[i].zr_in);
      ln += StringFormat("%.2f,%s,%s,%d,%d,%.0f,", g_rt[i].rung_z, DoubleToString(g_rt[i].rung_px, _Digits),
                         DoubleToString(g_rt[i].sl_rung_px, _Digits), g_rt[i].loss_n, (g_rt[i].capped ? 1 : 0), PriceToPts(g_rt[i].bar_rng));
      ln += StringFormat("%s,%s,%d,%.0f,%.2f,%.0f,%.0f,%.0f,%d,%d,%s,%s,",
                         TimeToString((datetime)(g_rt[i].msc_out / 1000), TIME_DATE|TIME_SECONDS), ReplayReasonCode(g_rt[i].reason),
                         (int)((g_rt[i].msc_out - g_rt[i].msc_in) / 1000), g_rt[i].pnl, g_rt[i].usd,
                         PriceToPts(g_rt[i].mae), PriceToPts(g_rt[i].mfe), ProfitAvgPts(i), (int)((g_rt[i].mfe_msc - g_rt[i].msc_in) / 1000),
                         (g_rt[i].sh ? 1 : 0), DoubleToString(g_rt[i].z_out, 2), (g_rt[i].sh ? DoubleToString(g_rt[i].sh_px, _Digits) : "-"));
      // v18.71-72: คอลัมน์วิเคราะห์ (ช่องว่าง = ไม่มีข้อมูล)
      ln += StringFormat("%s,%s,%s,%s,%s,%.1f,%.0f,%s,%s\r\n",
                         DoubleToString(g_rt[i].spx, _Digits), (g_rt[i].swing > 0.0 ? DoubleToString(g_rt[i].swing, _Digits) : ""), DoubleToString(g_rt[i].mid, _Digits),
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
   string st = StringFormat("%s : ล่าอยู่ ชุด %d (เริ่ม %s) | ยอดรอบนี้ %s | ยอดชุด %s", side, g_h[s].id, TimeToString(g_h[s].start, TIME_MINUTES),
                            DoubleToString(g_h[s].e, _Digits), DoubleToString(g_h[s].top, _Digits));
   st += StringFormat(" | ไม้ชุดนี้ %d เสีย %d%s", g_h[s].fills, g_h[s].losses, (InpHuntMaxLosses > 0 ? StringFormat(" / %d", InpHuntMaxLosses) : ""));
   st += StringFormat(" | สุทธิชุด %+.0f", PriceToPts(g_h[s].net));
   if(g_h[s].halt) return st + StringFormat(" | ⛔ หยุดชุด: เสีย %d ไม้ / ขาดทุนสะสม %.0f จุด (รอจบชุด Z_reg ≤ %.1f)", g_h[s].losses, PriceToPts(MathMax(0.0, -g_h[s].net)), InpHuntEndZ);
   if(g_h[s].tk != 0)      st += StringFormat(" | 📌 Stop %s SL สำรอง %s", DoubleToString(g_h[s].op, _Digits), DoubleToString(g_h[s].osl, _Digits));
   else if(!g_h[s].armed)  st += StringFormat(" | ⏳ ถือไม้ #%I64u ของชุดนี้ → ไล่ Stop รอบใหม่เมื่อไม้ปิด", g_h[s].pos);
   else                    st += " | รอวาง Stop " + DoubleToString(HuntStopPx(g_h[s], s), _Digits) + " (ติดสเปรด / เวลา / ใกล้ตลาดพัก / แท่งเล็ก / วินาทีท้ายแท่ง / ราคาเลยจุด Stop)";
   return st;
}

// v18.75 บรรทัดกล่อง 2 ฝั่งบน Dashboard
string BoxLine() {
   if(!InpBoxOn) return "";
   if(!g_box.active) {
      string a = "";
      for(int k = 0; k < ArraySize(g_barm); k++) a += StringFormat(" | %s #%I64u SL %s, %s", SideTxt(g_barm[k].side), g_barm[k].tk, DoubleToString(g_barm[k].sl, _Digits), BoxGateTxt(g_barm[k]));
      double zc = 0.0;
      bool   oc = ConfirmZLive(SymbolInfoDouble(_Symbol, SYMBOL_BID), zc);
      return StringFormat("📦 กล่อง 2 ฝั่ง (Stop ± %.0f จาก SL ของไม้ล่า, SL = Stop อีกฝั่ง, เปิดเมื่อ Z %s เคยถึง %.1f ระหว่างรอ, Magic %I64d) | Z %s ตอนนี้ %s : %s\n", InpBoxDist_Pts,
                          TFName(InpBoxConfirm_TF), InpHuntStartZ, BoxMagic(), TFName(InpBoxConfirm_TF), (oc ? StringFormat("%+.2f", zc) : "-"),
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
         if(g_pm[k].sh) st += " | 🛡️ โล่แล้ว";
         if(g_pm[k].hf) st += " | ✂️ ปิดครึ่งแล้ว | TP2 " + (g_pm[k].zin_ok ? TP2Txt(is_buy ? 1 : -1, g_pm[k].zin) : "ไม่มี");
         else if(g_pm[k].td > 0.0) st += StringFormat(" | 🎯 ไล่จี้ SL ห่าง %.0f ทุก %d วิ (%s)", g_pm[k].td, g_pm[k].ti, (g_pm[k].tsrc == 1 ? "หลังแท่งเข้าปิด" : "แตะเส้น Z"));   // v18.94
         else if(g_pm[k].zon) st += HalfMode() ? StringFormat(" | 🎯 เส้น Z (%s): กำไร > %.0f ปิดครึ่ง / ไม่ถึงปิดทั้งไม้", ZExitTxt(is_buy ? 1 : -1), InpHalfMinProfit_Pts)
                                               : StringFormat(" | 🎯 เส้น Z (%s): ไล่จี้ SL ห่าง %.0f", ZExitTxt(is_buy ? 1 : -1), InpTrail_Pts);
         if(!g_pm[k].wk && !g_pm[k].sh && PositionGetInteger(POSITION_MAGIC) == InpMagic) st += " | 🔎 รอประเมินไส้ตอนแท่งที่เข้าปิด";
         if(!g_pm[k].hf && MathAbs(PositionGetDouble(POSITION_VOLUME) - TradeLot()) > 1e-9) st += " ⚠️ Lot ไม่ตรงโหมด";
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
   string msg = StringFormat("=== 📊 7-Lines Counter EA v18.94 (Z2.5) — REG (Z_reg, Magic %I64d) — ชุดล่า (เริ่ม Z ≥ %.1f | แท่ง ≥ %.0f | งด Stop %d วิท้ายแท่ง | จบ Z ≤ %.1f | Stop ห่างยอด %.0f | SL หลังเกี่ยว = Z สูงสุดในแท่ง + %.1f (SELL + สเปด, เพดาน %s) | ชุดละ 1 ไม้ ปิดแล้วไล่ใหม่ | กล่องอายุ %d นาที | โหมด %s | จัดการกำไร: กำไร > %.0f → โล่ +%.0f (มีไม้โล่ = งดล่า + กล่อง) | แตะเส้น Z (Z %.1f) ตามโหมด | ตัดจบฉุกเฉินตอนแท่งที่เข้าปิด: ไม่อยู่ในไส้ / กำไร ≤ %.0f = ปิด, > %.0f = ไล่จี้ %.0f (มีไม้ไล่จี้ = งดล่า) | ปิดทุกไม้ %d วิก่อนตลาดพัก / %d นาทีก่อนปิดสัปดาห์ | หยุดชุด: เสีย %s ไม้ / ขาดทุนสะสม %s) ===\n",
                             InpMagic,
                             InpHuntStartZ,
                             InpMinBarRange_Pts, InpNoStopBarEnd_Sec,
                             InpHuntEndZ, InpStopDist_Pts, InpSL_ZAdd, (InpMaxRisk_Pts > 0.0 ? DoubleToString(InpMaxRisk_Pts, 0) : "ไม่จำกัด"), InpBoxLife_Min, LotModeTxt(),
                             InpShieldTrig_Pts, InpShieldLock_Pts, InpExitZ, InpWickCut_Pts, InpWickCut_Pts, InpWickTrail_Pts, InpCloseBeforeBreak_Sec, InpCloseBeforeClose_Min,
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
   if(InpShowH1Band) msg += StringFormat("แถบ H1 (|Z| ≥ %.1f, %d วัน, บีบเป็นแท่ง %s) : %d แถบ | แท่งนี้ %s\n", InpH1BandZ, InpH1BandDays,
                                         StringSubstr(EnumToString(PeriodSeconds(InpZ_Timeframe) <= 3600 ? InpZ_Timeframe : PERIOD_M15), 7), g_h1b_n, (g_h1b_now == "" ? "รอข้อมูล H1" : g_h1b_now));
   msg += "เวลาตลาด : " + TimeStateText(ts, now);
   datetime be = BreakCloseAt(now);
   if(be > now) msg += StringFormat(" | ตลาดพักถัดไป %s (อีก %s) → ปิดทุกไม้ + ไม่มี Stop ตั้งแต่ %d วิก่อนพัก", TimeToString(be, TIME_DATE|TIME_MINUTES),
                                    FormatDuration((long)(be - now)), InpCloseBeforeBreak_Sec);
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
   if(InpMaxRisk_Pts < 100.0 || InpMinBarRange_Pts < 0.0 || InpNoStopBarEnd_Sec < 0) {
      Print("❌ เพดาน SL ต้อง ≥ 100 จุด (v18.86 ใช้เป็น SL สำรองของ Stop) | ขนาดแท่งขั้นต่ำ ≥ 0 | งด Stop ท้ายแท่ง ≥ 0 วินาที");
      return(INIT_PARAMETERS_INCORRECT);
   }
   if(InpShieldTrig_Pts <= 0.0 || InpShieldLock_Pts < 0.0 || InpShieldLock_Pts >= InpShieldTrig_Pts ||
      InpExitZ < -1.0 || InpExitZ >= InpHuntEndZ || InpHalfLock_Pts < 0.0 || InpHalfLock_Pts >= InpHalfMinProfit_Pts || InpCloseBeforeBreak_Sec < 0 || PeriodSeconds(InpExit_Timeframe) <= 0 || PeriodSeconds(InpExit_Timeframe) > (int)DAY_SEC) {
      Print("❌ จัดการกำไร: โล่เมื่อกำไร > 0, ระยะโล่ ≥ 0 และน้อยกว่ากำไรที่โล่, Z ตัดจบ −1.0 ถึงน้อยกว่า Z จบชุด, โล่หลังปิดครึ่ง ≥ 0 และน้อยกว่ากำไรที่ปิดครึ่ง, วินาทีก่อนตลาดพัก ≥ 0, TF จัดกลุ่มป้ายไม่เกิน D1");
      return(INIT_PARAMETERS_INCORRECT);
   }
   if(InpTrail_Pts <= 0.0 || InpTrail_Sec < 1 || InpWickCut_Pts < 0.0 || InpWickTrail_Pts <= 0.0 || InpWickTrail_Sec < 1) {
      Print("❌ v18.94 ไล่จี้ SL: ระยะ > 0 จุด, ดึงทุก ≥ 1 วินาที | ตัดจบฉุกเฉิน: กำไรที่ตัด ≥ 0");
      return(INIT_PARAMETERS_INCORRECT);
   }
   if(InpBoxDist_Pts <= 0.0 || InpBoxLife_Min < 1) { Print("❌ กล่อง 2 ฝั่ง: ระยะ Stop จากจุดกลาง > 0 จุด, อายุกล่อง ≥ 1 นาที"); return(INIT_PARAMETERS_INCORRECT); }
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
   // 1. งานเทรดทุก 200 ms (แม้ไม่มี Tick): ปิดก่อนตลาดปิดสัปดาห์ / จัดการกำไร + ปิดก่อนตลาดพัก / ยอด + ซิงก์ Stop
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

// ดีลเปิดของ EA → Stop ของชุดล่าถูกเกี่ยว (ถือไม้นี้ + ตั้ง SL ตาม Z, v18.86)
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
   HuntFilled(g_h[h], ord);
   ZslAdd(ord, s);
}
//+------------------------------------------------------------------+

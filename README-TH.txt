ระบบยืม-คืนหนังสือ LibrarySystem เชื่อม Supabase

ไฟล์ในโฟลเดอร์นี้:
- index.html: หน้าเริ่มต้น
- 1.html: เข้าสู่ระบบสมาชิก
- 2.html: เข้าสู่ระบบผู้ดูแลระบบ
- 3.html: สมัครสมาชิก
- Mainpage.html: หน้าหลักสมาชิก
- adminMainpage.html: หน้าหลักผู้ดูแลระบบ
- supabase-config.js: Project URL และ Publishable Key
- supabase-setup.sql: SQL สำหรับเตรียมฐานข้อมูล/นโยบาย/ฟังก์ชันยืมคืน

วิธีติดตั้ง:
1) เปิด Supabase > SQL Editor > New query
2) วางไฟล์ supabase-setup.sql ทั้งหมด แล้วกด Run
3) อัปโหลดไฟล์ทั้งหมดในโฟลเดอร์นี้ไปไว้ในโฟลเดอร์เดียวกันบน GitHub Pages
4) สมัครบัญชีผู้ดูแลระบบผ่านหน้า 3.html ก่อน (ใช้อีเมลที่ต้องการเป็น Admin)
5) หลังสมัครแล้ว เปิด SQL Editor และรันคำสั่งนี้ โดยเปลี่ยนอีเมลให้ตรงกับบัญชีที่สมัคร:
   UPDATE public.profiles SET role = 'admin' WHERE id = (SELECT id FROM auth.users WHERE email = 'YOUR_ADMIN_EMAIL');
6) หากเปิด Email Confirmation ใน Supabase Auth ต้องกดยืนยันอีเมลก่อนเข้าสู่ระบบ

หมายเหตุ:
- Publishable Key ใช้ในเบราว์เซอร์ได้ แต่ห้ามใส่ Secret/service_role key หรือ Database Password ในไฟล์เว็บ
- ยืมได้ครั้งละ 1 เล่ม และระบบกำหนดคืน 14 วัน
- ระบบบันทึกยืม/คืนผ่าน RPC เพื่อปรับจำนวนคงเหลือแบบ transaction
- เปิดหน้าเว็บผ่าน GitHub Pages หรือ local server (เช่น VS Code Live Server) ไม่แนะนำเปิดด้วย file://

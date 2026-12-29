ระบบยืม-คืนหนังสือ LibrarySystem เชื่อม Supabase

ไฟล์: index.html, 1.html (สมาชิก), 2.html (ผู้ดูแล), 3.html (สมัคร), Mainpage.html,
adminMainpage.html, supabase-config.js, supabase-setup.sql

ขั้นตอนติดตั้ง
1) Supabase > Project Settings > API Keys: ตรวจว่า Publishable key และ Project URL ตรงกับ supabase-config.js
2) Supabase > SQL Editor > New query: วาง supabase-setup.sql ทั้งไฟล์ แล้วกด Run (รันซ้ำได้)
3) Authentication > Sign In / Providers > Email: ปิด "Confirm email" (สำหรับทดสอบ/ส่งงาน)
4) VS Code: ติดตั้ง extension "Live Server" เปิดโฟลเดอร์ แล้วคลิกขวา index.html > Open with Live Server
5) สมัครบัญชีที่จะเป็นผู้ดูแลผ่านหน้า "สมัครสมาชิกใหม่"
6) SQL Editor รัน (เปลี่ยนอีเมล):
   UPDATE public.profiles SET role = 'admin'
   WHERE id = (SELECT id FROM auth.users WHERE email = 'YOUR_ADMIN_EMAIL');
7) กดออกจากระบบ แล้วเข้าใหม่ที่หน้าผู้ดูแลระบบ

ทดสอบ
- สมัครสมาชิกอีกบัญชี > ยืม 1 เล่ม > เลขหนังสือว่างลดลง > กดคืน > เลขกลับมา
- เข้าผู้ดูแล เห็นชื่อผู้ยืม และบันทึกคืนแทนได้
- สมาชิกคนอื่นต้องเห็นเล่มที่ถูกยืมเป็นปุ่มสีเทา

หมายเหตุ
- ห้ามใส่ Secret/service_role key หรือรหัสฐานข้อมูลในไฟล์เว็บ
- ปุ่ม "บันทึกยืม" ในหน้าผู้ดูแล จะบันทึกเป็นการยืมของบัญชีผู้ดูแลเอง
- ถ้าจะเปิด Confirm email ให้ใช้งานจริง ต้องตั้งค่า Custom SMTP และ Site URL

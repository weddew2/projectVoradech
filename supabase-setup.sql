-- LibrarySystem: run this script once in Supabase SQL Editor.
-- It adds missing columns, seeds the original 20 demo books if books is empty,
-- configures profile creation and RLS, and creates safe borrow/return RPC functions.

ALTER TABLE public.books
  ADD COLUMN IF NOT EXISTS code text,
  ADD COLUMN IF NOT EXISTS series text,
  ADD COLUMN IF NOT EXISTS total_copies integer NOT NULL DEFAULT 1,
  ADD COLUMN IF NOT EXISTS available_copies integer NOT NULL DEFAULT 1,
  ADD COLUMN IF NOT EXISTS image_url text,
  ADD COLUMN IF NOT EXISTS description text;

ALTER TABLE public.profiles
  ADD COLUMN IF NOT EXISTS full_name text,
  ADD COLUMN IF NOT EXISTS student_id text,
  ADD COLUMN IF NOT EXISTS phone text,
  ADD COLUMN IF NOT EXISTS role text NOT NULL DEFAULT 'student',
  ADD COLUMN IF NOT EXISTS created_at timestamptz NOT NULL DEFAULT now();

ALTER TABLE public.borrow_records
  ADD COLUMN IF NOT EXISTS quantity integer NOT NULL DEFAULT 1,
  ADD COLUMN IF NOT EXISTS borrow_date date NOT NULL DEFAULT CURRENT_DATE,
  ADD COLUMN IF NOT EXISTS due_date date,
  ADD COLUMN IF NOT EXISTS status text NOT NULL DEFAULT 'borrowed',
  ADD COLUMN IF NOT EXISTS returned_at timestamptz,
  ADD COLUMN IF NOT EXISTS created_at timestamptz NOT NULL DEFAULT now();

ALTER TABLE public.return_records
  ADD COLUMN IF NOT EXISTS return_date timestamptz NOT NULL DEFAULT now(),
  ADD COLUMN IF NOT EXISTS quantity integer NOT NULL DEFAULT 1,
  ADD COLUMN IF NOT EXISTS note text,
  ADD COLUMN IF NOT EXISTS created_at timestamptz NOT NULL DEFAULT now();

ALTER TABLE public.history
  ADD COLUMN IF NOT EXISTS description text,
  ADD COLUMN IF NOT EXISTS created_at timestamptz NOT NULL DEFAULT now();

-- Add the original sample catalog only when no books exist yet.
INSERT INTO public.books (code, series, title, author, category, isbn, total_copies, available_copies, description)
SELECT v.code, v.series, v.title, v.author, v.category, v.code, 1, 1, v.title
FROM (VALUES
('B001','เรื่องที่ 1: พื้นฐานการเขียนเว็บยุคใหม่','เล่ม 1: โครงสร้างเอกสาร HTML5','วิชัย พัฒนากุล','เทคโนโลยีเว็บ'),
('B002','เรื่องที่ 1: พื้นฐานการเขียนเว็บยุคใหม่','เล่ม 2: การใช้แท็กเชิงความหมาย','วิชัย พัฒนากุล','เทคโนโลยีเว็บ'),
('B003','เรื่องที่ 1: พื้นฐานการเขียนเว็บยุคใหม่','เล่ม 3: การจัดเลย์เอาต์ด้วย Flexbox','วิชัย พัฒนากุล','เทคโนโลยีเว็บ'),
('B004','เรื่องที่ 1: พื้นฐานการเขียนเว็บยุคใหม่','เล่ม 4: การจัดกริดด้วย CSS Grid','วิชัย พัฒนากุล','เทคโนโลยีเว็บ'),
('B005','เรื่องที่ 1: พื้นฐานการเขียนเว็บยุคใหม่','เล่ม 5: การออกแบบรองรับมือถือ','วิชัย พัฒนากุล','เทคโนโลยีเว็บ'),
('B006','เรื่องที่ 2: ฐานข้อมูลเชิงสัมพันธ์และการออกแบบ','เล่ม 1: แนวคิดฐานข้อมูลและ DBMS','อารีย์ ศรีสุข','ฐานข้อมูล'),
('B007','เรื่องที่ 2: ฐานข้อมูลเชิงสัมพันธ์และการออกแบบ','เล่ม 2: การเขียนแผนภาพ ER Diagram','อารีย์ ศรีสุข','ฐานข้อมูล'),
('B008','เรื่องที่ 2: ฐานข้อมูลเชิงสัมพันธ์และการออกแบบ','เล่ม 3: คีย์หลักและคีย์นอก','อารีย์ ศรีสุข','ฐานข้อมูล'),
('B009','เรื่องที่ 2: ฐานข้อมูลเชิงสัมพันธ์และการออกแบบ','เล่ม 4: การทำ Normalization 1NF-3NF','อารีย์ ศรีสุข','ฐานข้อมูล'),
('B010','เรื่องที่ 2: ฐานข้อมูลเชิงสัมพันธ์และการออกแบบ','เล่ม 5: คำสั่ง SQL และการ JOIN ตาราง','อารีย์ ศรีสุข','ฐานข้อมูล'),
('B011','เรื่องที่ 3: การเขียนโปรแกรมเชิงวัตถุ','เล่ม 1: คลาสและออบเจกต์เบื้องต้น','ธนากร วิทยา','การเขียนโปรแกรม'),
('B012','เรื่องที่ 3: การเขียนโปรแกรมเชิงวัตถุ','เล่ม 2: คอนสตรักเตอร์และค่าเริ่มต้น','ธนากร วิทยา','การเขียนโปรแกรม'),
('B013','เรื่องที่ 3: การเขียนโปรแกรมเชิงวัตถุ','เล่ม 3: การห่อหุ้มข้อมูล Encapsulation','ธนากร วิทยา','การเขียนโปรแกรม'),
('B014','เรื่องที่ 3: การเขียนโปรแกรมเชิงวัตถุ','เล่ม 4: การสืบทอด Inheritance','ธนากร วิทยา','การเขียนโปรแกรม'),
('B015','เรื่องที่ 3: การเขียนโปรแกรมเชิงวัตถุ','เล่ม 5: พหุสัณฐาน Polymorphism','ธนากร วิทยา','การเขียนโปรแกรม'),
('B016','เรื่องที่ 4: การวิเคราะห์และออกแบบระบบ','เล่ม 1: วงจรการพัฒนาระบบ SDLC','นภา เก่งกาจ','วิศวกรรมซอฟต์แวร์'),
('B017','เรื่องที่ 4: การวิเคราะห์และออกแบบระบบ','เล่ม 2: การเก็บความต้องการผู้ใช้','นภา เก่งกาจ','วิศวกรรมซอฟต์แวร์'),
('B018','เรื่องที่ 4: การวิเคราะห์และออกแบบระบบ','เล่ม 3: การเขียน Use Case Diagram','นภา เก่งกาจ','วิศวกรรมซอฟต์แวร์'),
('B019','เรื่องที่ 4: การวิเคราะห์และออกแบบระบบ','เล่ม 4: การออกแบบหน้าจอ Wireframe','นภา เก่งกาจ','วิศวกรรมซอฟต์แวร์'),
('B020','เรื่องที่ 4: การวิเคราะห์และออกแบบระบบ','เล่ม 5: การทดสอบระบบก่อนใช้งานจริง','นภา เก่งกาจ','วิศวกรรมซอฟต์แวร์')
) AS v(code,series,title,author,category)
WHERE NOT EXISTS (SELECT 1 FROM public.books);

-- Helper function avoids recursive RLS checks on profiles.
CREATE OR REPLACE FUNCTION public.is_library_admin()
RETURNS boolean
LANGUAGE sql STABLE SECURITY DEFINER
SET search_path = public
AS $$
  SELECT EXISTS (
    SELECT 1 FROM public.profiles p
    WHERE p.id = auth.uid() AND p.role = 'admin'
  );
$$;

-- Create a profile automatically after Supabase Auth signup.
CREATE OR REPLACE FUNCTION public.handle_new_library_user()
RETURNS trigger
LANGUAGE plpgsql SECURITY DEFINER
SET search_path = public
AS $$
BEGIN
  INSERT INTO public.profiles (id, full_name, phone, student_id, role)
  VALUES (
    NEW.id,
    COALESCE(NEW.raw_user_meta_data->>'full_name', ''),
    COALESCE(NEW.raw_user_meta_data->>'phone', ''),
    COALESCE(NEW.raw_user_meta_data->>'phone', ''),
    'student'
  )
  ON CONFLICT (id) DO UPDATE SET
    full_name = EXCLUDED.full_name,
    phone = EXCLUDED.phone,
    student_id = EXCLUDED.student_id;
  RETURN NEW;
END;
$$;

DROP TRIGGER IF EXISTS on_auth_user_created_library ON auth.users;
CREATE TRIGGER on_auth_user_created_library
AFTER INSERT ON auth.users
FOR EACH ROW EXECUTE FUNCTION public.handle_new_library_user();

-- RLS policies (drop first so this script can be safely re-run).
ALTER TABLE public.books ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.profiles ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.borrow_records ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.return_records ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.history ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS "Books readable by everyone" ON public.books;
CREATE POLICY "Books readable by everyone" ON public.books
FOR SELECT TO anon, authenticated USING (true);
DROP POLICY IF EXISTS "Admins manage books" ON public.books;
CREATE POLICY "Admins manage books" ON public.books
FOR ALL TO authenticated USING (public.is_library_admin())
WITH CHECK (public.is_library_admin());

DROP POLICY IF EXISTS "Users read own profile or admins read all" ON public.profiles;
CREATE POLICY "Users read own profile or admins read all" ON public.profiles
FOR SELECT TO authenticated
USING (id = auth.uid() OR public.is_library_admin());

DROP POLICY IF EXISTS "Users view own borrow records" ON public.borrow_records;
DROP POLICY IF EXISTS "Admins view all borrow records" ON public.borrow_records;
DROP POLICY IF EXISTS "Students view own borrow records" ON public.borrow_records;
DROP POLICY IF EXISTS "Students create own borrow records" ON public.borrow_records;
DROP POLICY IF EXISTS "Admins update borrow records" ON public.borrow_records;
CREATE POLICY "Users view own borrow records" ON public.borrow_records
FOR SELECT TO authenticated
USING (user_id = auth.uid() OR public.is_library_admin());

DROP POLICY IF EXISTS "Students view own returns" ON public.return_records;
DROP POLICY IF EXISTS "Admins view all returns" ON public.return_records;
DROP POLICY IF EXISTS "Admins create returns" ON public.return_records;
CREATE POLICY "Users view own returns" ON public.return_records
FOR SELECT TO authenticated
USING (user_id = auth.uid() OR public.is_library_admin());

DROP POLICY IF EXISTS "Users view own history" ON public.history;
DROP POLICY IF EXISTS "Admins view all history" ON public.history;
DROP POLICY IF EXISTS "Users create own history" ON public.history;
CREATE POLICY "Users view own history" ON public.history
FOR SELECT TO authenticated
USING (user_id = auth.uid() OR public.is_library_admin());

-- Borrow one book atomically: stock check, loan record, stock decrement, history.
CREATE OR REPLACE FUNCTION public.borrow_book(p_book_id bigint, p_due_date date, p_quantity integer DEFAULT 1)
RETURNS bigint
LANGUAGE plpgsql SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_user uuid := auth.uid();
  v_available integer;
  v_borrow_id bigint;
  v_title text;
BEGIN
  IF v_user IS NULL THEN RAISE EXCEPTION 'กรุณาเข้าสู่ระบบก่อนยืมหนังสือ'; END IF;
  IF p_quantity IS NULL OR p_quantity < 1 THEN RAISE EXCEPTION 'จำนวนหนังสือไม่ถูกต้อง'; END IF;
  SELECT available_copies, title INTO v_available, v_title
  FROM public.books WHERE id = p_book_id FOR UPDATE;
  IF NOT FOUND THEN RAISE EXCEPTION 'ไม่พบหนังสือที่เลือก'; END IF;
  IF v_available < p_quantity THEN RAISE EXCEPTION 'หนังสือคงเหลือไม่เพียงพอ'; END IF;
  IF p_due_date < CURRENT_DATE THEN RAISE EXCEPTION 'วันกำหนดคืนต้องไม่อยู่ในอดีต'; END IF;

  INSERT INTO public.borrow_records(user_id, book_id, quantity, borrow_date, due_date, status)
  VALUES (v_user, p_book_id, p_quantity, CURRENT_DATE, p_due_date, 'borrowed')
  RETURNING id INTO v_borrow_id;
  UPDATE public.books SET available_copies = available_copies - p_quantity WHERE id = p_book_id;
  INSERT INTO public.history(user_id, borrow_id, book_id, action, description)
  VALUES (v_user, v_borrow_id, p_book_id, 'borrow', 'ยืมหนังสือ: ' || v_title);
  RETURN v_borrow_id;
END;
$$;

-- Return a whole loan atomically. Students may return only their own loans; admins may return any.
CREATE OR REPLACE FUNCTION public.return_book(p_borrow_id bigint, p_note text DEFAULT NULL)
RETURNS void
LANGUAGE plpgsql SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_user uuid := auth.uid();
  v_loan public.borrow_records%ROWTYPE;
  v_title text;
BEGIN
  IF v_user IS NULL THEN RAISE EXCEPTION 'กรุณาเข้าสู่ระบบก่อนคืนหนังสือ'; END IF;
  SELECT * INTO v_loan FROM public.borrow_records WHERE id = p_borrow_id FOR UPDATE;
  IF NOT FOUND THEN RAISE EXCEPTION 'ไม่พบรายการยืม'; END IF;
  IF v_loan.user_id <> v_user AND NOT public.is_library_admin() THEN
    RAISE EXCEPTION 'คุณไม่มีสิทธิ์คืนรายการยืมนี้';
  END IF;
  IF v_loan.status <> 'borrowed' THEN RAISE EXCEPTION 'รายการนี้ถูกคืนแล้ว'; END IF;
  SELECT title INTO v_title FROM public.books WHERE id = v_loan.book_id;
  INSERT INTO public.return_records(borrow_id, user_id, quantity, note)
  VALUES (v_loan.id, v_loan.user_id, v_loan.quantity, p_note);
  UPDATE public.borrow_records SET status = 'returned', returned_at = now() WHERE id = v_loan.id;
  UPDATE public.books SET available_copies = available_copies + v_loan.quantity WHERE id = v_loan.book_id;
  INSERT INTO public.history(user_id, borrow_id, book_id, action, description)
  VALUES (v_loan.user_id, v_loan.id, v_loan.book_id, 'return', 'คืนหนังสือ: ' || COALESCE(v_title, 'ไม่ทราบชื่อ'));
END;
$$;

GRANT EXECUTE ON FUNCTION public.borrow_book(bigint, date, integer) TO authenticated;
GRANT EXECUTE ON FUNCTION public.return_book(bigint, text) TO authenticated;
GRANT EXECUTE ON FUNCTION public.is_library_admin() TO authenticated;

-- After creating your admin account through the website, run this separately:
-- UPDATE public.profiles SET role = 'admin' WHERE id = (SELECT id FROM auth.users WHERE email = 'YOUR_ADMIN_EMAIL');

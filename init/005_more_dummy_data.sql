-- ============================================================
-- MORE DUMMY DATA — 50 additional rows across 5 tables
-- 10 users, 10 customer_vehicles, 15 orders,
-- 10 order_items, 5 reminders
-- ============================================================

DO $$
DECLARE
  -- Resolve existing mitra (Bengkel Hendra Motor — Verified)
  v_mitra_1   UUID;

  -- Resolve existing SKUs for order items
  v_sku_shell  UUID;
  v_sku_jasa   UUID;
  v_sku_rem_dp UUID;

  -- New users (10)
  v_u1  UUID := gen_random_uuid();
  v_u2  UUID := gen_random_uuid();
  v_u3  UUID := gen_random_uuid();
  v_u4  UUID := gen_random_uuid();
  v_u5  UUID := gen_random_uuid();
  v_u6  UUID := gen_random_uuid();
  v_u7  UUID := gen_random_uuid();
  v_u8  UUID := gen_random_uuid();
  v_u9  UUID := gen_random_uuid();
  v_u10 UUID := gen_random_uuid();

  -- New customer vehicles (10)
  v_cv1  UUID := gen_random_uuid();
  v_cv2  UUID := gen_random_uuid();
  v_cv3  UUID := gen_random_uuid();
  v_cv4  UUID := gen_random_uuid();
  v_cv5  UUID := gen_random_uuid();
  v_cv6  UUID := gen_random_uuid();
  v_cv7  UUID := gen_random_uuid();
  v_cv8  UUID := gen_random_uuid();
  v_cv9  UUID := gen_random_uuid();
  v_cv10 UUID := gen_random_uuid();

  -- New orders (15)
  v_o1  UUID := gen_random_uuid();
  v_o2  UUID := gen_random_uuid();
  v_o3  UUID := gen_random_uuid();
  v_o4  UUID := gen_random_uuid();
  v_o5  UUID := gen_random_uuid();
  v_o6  UUID := gen_random_uuid();
  v_o7  UUID := gen_random_uuid();
  v_o8  UUID := gen_random_uuid();
  v_o9  UUID := gen_random_uuid();
  v_o10 UUID := gen_random_uuid();
  v_o11 UUID := gen_random_uuid();
  v_o12 UUID := gen_random_uuid();
  v_o13 UUID := gen_random_uuid();
  v_o14 UUID := gen_random_uuid();
  v_o15 UUID := gen_random_uuid();

BEGIN

  -- ── Resolve existing FK references ─────────────────────
  SELECT id INTO v_mitra_1  FROM mitras WHERE name = 'Bengkel Hendra Motor' LIMIT 1;
  SELECT id INTO v_sku_shell  FROM skus WHERE sku_code = 'OLI-SHELL-5W30' LIMIT 1;
  SELECT id INTO v_sku_jasa   FROM skus WHERE sku_code = 'JASA-GANTI-OLI' LIMIT 1;
  SELECT id INTO v_sku_rem_dp FROM skus WHERE sku_code = 'REM-DP-AKEBONO' LIMIT 1;

  -- ── 10 New Customer Users ───────────────────────────────
  INSERT INTO users (id, phone, name, email, role) VALUES
    (v_u1,  '6281222000001', 'Rizky Firmansyah',  'rizky.firmansyah@email.com',  'Customer'),
    (v_u2,  '6281222000002', 'Nurul Hidayah',     'nurul.hidayah@email.com',     'Customer'),
    (v_u3,  '6281222000003', 'Dian Permata',      'dian.permata@email.com',      'Customer'),
    (v_u4,  '6281222000004', 'Fajar Nugroho',     'fajar.nugroho@email.com',     'Customer'),
    (v_u5,  '6281222000005', 'Lestari Wulandari', 'lestari.wulandari@email.com', 'Customer'),
    (v_u6,  '6281222000006', 'Bagus Setiawan',    'bagus.setiawan@email.com',    'Customer'),
    (v_u7,  '6281222000007', 'Fitri Handayani',   'fitri.handayani@email.com',   'Customer'),
    (v_u8,  '6281222000008', 'Wahyu Prasetyo',    'wahyu.prasetyo@email.com',    'Customer'),
    (v_u9,  '6281222000009', 'Ayu Ratnasari',     'ayu.ratnasari@email.com',     'Customer'),
    (v_u10, '6281222000010', 'Gilang Ramadhan',   'gilang.ramadhan@email.com',   'Customer')
  ON CONFLICT (phone) DO NOTHING;

  -- ── 10 New Customer Vehicles ────────────────────────────
  INSERT INTO customer_vehicles (id, customer_user_id, brand, model_name, year, plate, fuel_type, current_mileage, is_primary) VALUES
    (v_cv1,  v_u1,  'Toyota',    'Avanza',    2020, 'B 2001 ZZA', 'Bensin', 38000, TRUE),
    (v_cv2,  v_u2,  'Honda',     'Jazz',      2019, 'B 2002 ZZB', 'Bensin', 52000, TRUE),
    (v_cv3,  v_u3,  'Suzuki',    'Ertiga',    2021, 'D 2003 ZZC', 'Bensin', 21000, TRUE),
    (v_cv4,  v_u4,  'Daihatsu',  'Xenia',     2017, 'D 2004 ZZD', 'Bensin', 77000, TRUE),
    (v_cv5,  v_u5,  'Mitsubishi','Xpander',   2022, 'B 2005 ZZE', 'Bensin', 15000, TRUE),
    (v_cv6,  v_u6,  'Toyota',    'Innova',    2018, 'F 2006 ZZF', 'Bensin', 90000, TRUE),
    (v_cv7,  v_u7,  'Honda',     'Brio',      2023, 'B 2007 ZZG', 'Bensin',  8000, TRUE),
    (v_cv8,  v_u8,  'Toyota',    'Avanza',    2016, 'G 2008 ZZH', 'Bensin', 112000, TRUE),
    (v_cv9,  v_u9,  'Suzuki',    'Baleno',    2020, 'B 2009 ZZI', 'Bensin', 34000, TRUE),
    (v_cv10, v_u10, 'Honda',     'HR-V',      2021, 'B 2010 ZZJ', 'Bensin', 28000, TRUE)
  ON CONFLICT (plate) DO NOTHING;

  -- ── 15 New Orders ───────────────────────────────────────
  INSERT INTO orders (id, order_number, customer_user_id, mitra_id, vehicle_id, vehicle_plate, service_channel, status, scheduled_at, subtotal, tax_amount, total_amount, created_at) VALUES
    (v_o1,  'ORD-2026-0006', v_u1,  v_mitra_1, v_cv1,  'B 2001 ZZA', 'Oto-Drop', 'Done',     '2026-01-05 09:00+07', 150000,  16500,  166500,  '2026-01-05 08:00+07'),
    (v_o2,  'ORD-2026-0007', v_u2,  v_mitra_1, v_cv2,  'B 2002 ZZB', 'Oto-Drop', 'Done',     '2026-01-10 10:00+07', 225000,  24750,  249750,  '2026-01-10 09:00+07'),
    (v_o3,  'ORD-2026-0008', v_u3,  v_mitra_1, v_cv3,  'D 2003 ZZC', 'Oto-Home', 'Done',     '2026-01-15 11:00+07', 175000,  19250,  194250,  '2026-01-15 10:00+07'),
    (v_o4,  'ORD-2026-0009', v_u4,  v_mitra_1, v_cv4,  'D 2004 ZZD', 'Oto-Drop', 'Canceled', '2026-01-20 09:00+07', 130000,  14300,  144300,  '2026-01-20 08:30+07'),
    (v_o5,  'ORD-2026-0010', v_u5,  v_mitra_1, v_cv5,  'B 2005 ZZE', 'Oto-Drop', 'Done',     '2026-01-25 14:00+07', 350000,  38500,  388500,  '2026-01-25 13:00+07'),
    (v_o6,  'ORD-2026-0011', v_u6,  v_mitra_1, v_cv6,  'F 2006 ZZF', 'Oto-Home', 'Done',     '2026-02-01 09:00+07', 200000,  22000,  222000,  '2026-02-01 08:00+07'),
    (v_o7,  'ORD-2026-0012', v_u7,  v_mitra_1, v_cv7,  'B 2007 ZZG', 'Oto-Drop', 'Done',     '2026-02-05 10:30+07', 125000,  13750,  138750,  '2026-02-05 09:30+07'),
    (v_o8,  'ORD-2026-0013', v_u8,  v_mitra_1, v_cv8,  'G 2008 ZZH', 'Oto-Drop', 'Canceled', '2026-02-10 11:00+07', 160000,  17600,  177600,  '2026-02-10 10:00+07'),
    (v_o9,  'ORD-2026-0014', v_u9,  v_mitra_1, v_cv9,  'B 2009 ZZI', 'Oto-Home', 'Done',     '2026-02-15 13:00+07', 275000,  30250,  305250,  '2026-02-15 12:00+07'),
    (v_o10, 'ORD-2026-0015', v_u10, v_mitra_1, v_cv10, 'B 2010 ZZJ', 'Oto-Drop', 'Done',     '2026-02-20 09:00+07', 190000,  20900,  210900,  '2026-02-20 08:00+07'),
    (v_o11, 'ORD-2026-0016', v_u1,  v_mitra_1, v_cv1,  'B 2001 ZZA', 'Oto-Drop', 'Ongoing',  '2026-03-01 10:00+07', 150000,  16500,  166500,  '2026-03-01 09:00+07'),
    (v_o12, 'ORD-2026-0017', v_u2,  v_mitra_1, v_cv2,  'B 2002 ZZB', 'Oto-Home', 'Accepted', '2026-03-10 11:00+07', 225000,  24750,  249750,  '2026-03-10 09:00+07'),
    (v_o13, 'ORD-2026-0018', v_u3,  v_mitra_1, v_cv3,  'D 2003 ZZC', 'Oto-Drop', 'Booking',  '2026-03-20 09:00+07', 175000,  19250,  194250,  '2026-03-20 08:00+07'),
    (v_o14, 'ORD-2026-0019', v_u4,  v_mitra_1, v_cv4,  'D 2004 ZZD', 'Oto-Drop', 'Booking',  '2026-03-25 14:00+07', 130000,  14300,  144300,  '2026-03-25 13:00+07'),
    (v_o15, 'ORD-2026-0020', v_u5,  v_mitra_1, v_cv5,  'B 2005 ZZE', 'Oto-Home', 'Booking',  '2026-03-28 10:00+07', 350000,  38500,  388500,  '2026-03-28 09:00+07')
  ON CONFLICT (order_number) DO NOTHING;

  -- ── 10 Order Items (2 per first 5 orders) ───────────────
  INSERT INTO order_items (id, order_id, sku_id, part_name, qty, unit_price, subtotal) VALUES
    (gen_random_uuid(), v_o1,  v_sku_shell,  'Shell Helix HX7 5W-30 (1L)',  1, 85000,  85000),
    (gen_random_uuid(), v_o1,  v_sku_jasa,   'Jasa Ganti Oli',              1, 65000,  65000),
    (gen_random_uuid(), v_o2,  v_sku_shell,  'Shell Helix HX7 5W-30 (1L)',  2, 85000, 170000),
    (gen_random_uuid(), v_o2,  v_sku_jasa,   'Jasa Ganti Oli',              1, 55000,  55000),
    (gen_random_uuid(), v_o3,  v_sku_rem_dp, 'Kampas Rem Depan Akebono',    1, 110000, 110000),
    (gen_random_uuid(), v_o3,  v_sku_jasa,   'Jasa Penggantian Rem',        1, 65000,  65000),
    (gen_random_uuid(), v_o5,  v_sku_shell,  'Shell Helix HX7 5W-30 (1L)',  2, 85000, 170000),
    (gen_random_uuid(), v_o5,  v_sku_rem_dp, 'Kampas Rem Depan Akebono',    1, 110000, 110000),
    (gen_random_uuid(), v_o6,  v_sku_shell,  'Shell Helix HX7 5W-30 (1L)',  1, 85000,  85000),
    (gen_random_uuid(), v_o6,  v_sku_jasa,   'Jasa Ganti Oli',              1, 115000, 115000)
  ON CONFLICT DO NOTHING;

  -- ── 5 Reminders ─────────────────────────────────────────
  INSERT INTO reminders (id, customer_user_id, vehicle_id, category, title, message, severity, is_dismissed, scheduled_at) VALUES
    (gen_random_uuid(), v_u1,  v_cv1,  'oil_change',  'Ganti Oli Segera',             'Kendaraan Anda sudah mencapai 38.000 km. Segera ganti oli.', 'critical', FALSE, '2026-03-28 08:00+07'),
    (gen_random_uuid(), v_u4,  v_cv4,  'oil_change',  'Jadwal Ganti Oli',             'Kendaraan Anda sudah mencapai 77.000 km. Waktunya ganti oli.','warning', FALSE, '2026-03-29 08:00+07'),
    (gen_random_uuid(), v_u6,  v_cv6,  'tire_rotation','Rotasi Ban Diperlukan',        'Kendaraan Anda sudah mencapai 90.000 km. Lakukan rotasi ban.', 'critical', FALSE, '2026-03-28 08:00+07'),
    (gen_random_uuid(), v_u8,  v_cv8,  'oil_change',  'Ganti Oli Mendesak',           'Kendaraan sudah 112.000 km. Ganti oli segera untuk menjaga mesin.','critical', FALSE, '2026-03-27 08:00+07'),
    (gen_random_uuid(), v_u2,  v_cv2,  'tire_rotation','Periksa Kondisi Ban',          'Kendaraan Anda sudah mencapai 52.000 km. Periksa kondisi ban.', 'info',     FALSE, '2026-04-05 08:00+07')
  ON CONFLICT DO NOTHING;

END $$;

-- ============================================================
-- DUMMY DATA — covers all admin panel CRUD models
-- Uses DO $$ block so gen_random_uuid() is called once per
-- variable and reused across all cross-table references.
-- ============================================================

DO $$
DECLARE
  -- Brand IDs (looked up from existing seed)
  v_brand_toyota    UUID;
  v_brand_honda     UUID;
  v_brand_suzuki    UUID;
  v_brand_daihatsu  UUID;
  v_brand_mitsubishi UUID;

  -- Users
  v_user_budi    UUID := gen_random_uuid();
  v_user_siti    UUID := gen_random_uuid();
  v_user_ahmad   UUID := gen_random_uuid();
  v_user_hendra  UUID := gen_random_uuid();
  v_user_dewi    UUID := gen_random_uuid();
  v_user_rudi    UUID := gen_random_uuid();
  v_user_andi    UUID := gen_random_uuid();
  v_user_joko    UUID := gen_random_uuid();
  v_user_maya    UUID := gen_random_uuid();

  -- Vehicle models
  v_vm_avanza    UUID := gen_random_uuid();
  v_vm_innova    UUID := gen_random_uuid();
  v_vm_brio      UUID := gen_random_uuid();
  v_vm_jazz      UUID := gen_random_uuid();
  v_vm_ertiga    UUID := gen_random_uuid();
  v_vm_xenia     UUID := gen_random_uuid();
  v_vm_xpander   UUID := gen_random_uuid();

  -- Customer vehicles
  v_cv_budi      UUID := gen_random_uuid();
  v_cv_siti      UUID := gen_random_uuid();
  v_cv_ahmad     UUID := gen_random_uuid();

  -- Mitras
  v_mitra_1      UUID := gen_random_uuid();
  v_mitra_2      UUID := gen_random_uuid();
  v_mitra_3      UUID := gen_random_uuid();
  v_mitra_4      UUID := gen_random_uuid();

  -- Mitra documents
  v_doc_1        UUID := gen_random_uuid();
  v_doc_2        UUID := gen_random_uuid();
  v_doc_3        UUID := gen_random_uuid();
  v_doc_4        UUID := gen_random_uuid();

  -- Mitra staff
  v_staff_1      UUID := gen_random_uuid();
  v_staff_2      UUID := gen_random_uuid();
  v_staff_3      UUID := gen_random_uuid();
  v_staff_4      UUID := gen_random_uuid();

  -- Service pits
  v_pit_1        UUID := gen_random_uuid();
  v_pit_2        UUID := gen_random_uuid();
  v_pit_3        UUID := gen_random_uuid();

  -- SKUs
  v_sku_shell    UUID := gen_random_uuid();
  v_sku_castrol  UUID := gen_random_uuid();
  v_sku_foli     UUID := gen_random_uuid();
  v_sku_rem_dp   UUID := gen_random_uuid();
  v_sku_rem_blk  UUID := gen_random_uuid();
  v_sku_fudara   UUID := gen_random_uuid();
  v_sku_busi     UUID := gen_random_uuid();
  v_sku_jasa     UUID := gen_random_uuid();

  -- RFID batches
  v_rfid_b1      UUID := gen_random_uuid();
  v_rfid_b2      UUID := gen_random_uuid();

  -- Service packages
  v_pkg_1        UUID := gen_random_uuid();
  v_pkg_2        UUID := gen_random_uuid();
  v_pkg_3        UUID := gen_random_uuid();

  -- Procurement orders
  v_proc_1       UUID := gen_random_uuid();
  v_proc_2       UUID := gen_random_uuid();

  -- Wallets
  v_wallet_1     UUID := gen_random_uuid();
  v_wallet_2     UUID := gen_random_uuid();

  -- Orders
  v_order_1      UUID := gen_random_uuid();
  v_order_2      UUID := gen_random_uuid();
  v_order_3      UUID := gen_random_uuid();
  v_order_4      UUID := gen_random_uuid();
  v_order_5      UUID := gen_random_uuid();

  -- Tx groups for ledger
  v_txg_1        UUID := gen_random_uuid();
  v_txg_2        UUID := gen_random_uuid();
  v_txg_3        UUID := gen_random_uuid();

  -- Withdrawal requests
  v_wd_1         UUID := gen_random_uuid();
  v_wd_2         UUID := gen_random_uuid();

  -- Disputes
  v_dispute_1    UUID := gen_random_uuid();
  v_dispute_2    UUID := gen_random_uuid();

BEGIN

  -- ── Resolve brand IDs ──────────────────────────────────
  SELECT id INTO v_brand_toyota     FROM vehicle_brands WHERE name = 'Toyota';
  SELECT id INTO v_brand_honda      FROM vehicle_brands WHERE name = 'Honda';
  SELECT id INTO v_brand_suzuki     FROM vehicle_brands WHERE name = 'Suzuki';
  SELECT id INTO v_brand_daihatsu   FROM vehicle_brands WHERE name = 'Daihatsu';
  SELECT id INTO v_brand_mitsubishi FROM vehicle_brands WHERE name = 'Mitsubishi';

  -- ── Users ──────────────────────────────────────────────
  INSERT INTO users (id, phone, name, email, role) VALUES
    (v_user_budi,   '6281111000001', 'Budi Santoso',  'budi.santoso@email.com',   'Customer'),
    (v_user_siti,   '6281111000002', 'Siti Rahayu',   'siti.rahayu@email.com',    'Customer'),
    (v_user_ahmad,  '6281111000003', 'Ahmad Fauzi',   'ahmad.fauzi@email.com',    'Customer'),
    (v_user_hendra, '6281111000004', 'Hendra Wijaya', 'hendra.bengkel@email.com', 'Bengkel'),
    (v_user_dewi,   '6281111000005', 'Dewi Kusuma',   'dewi.bengkel@email.com',   'Bengkel'),
    (v_user_rudi,   '6281111000006', 'Rudi Hartono',  'rudi.mekanik@email.com',   'Mekanik'),
    (v_user_andi,   '6281111000007', 'Andi Pratama',  'andi.mekanik@email.com',   'Mekanik'),
    (v_user_joko,   '6281111000008', 'Joko Susilo',   'joko.driver@email.com',    'Driver'),
    (v_user_maya,   '6281111000009', 'Maya Sari',     'maya.cs@email.com',        'CS')
  ON CONFLICT (phone) DO NOTHING;

  -- ── Vehicle Models ─────────────────────────────────────
  INSERT INTO vehicle_models (id, brand_id, name, year_from, year_to, transmission, fuel_type) VALUES
    (v_vm_avanza,   v_brand_toyota,     'Avanza',  2012, 2024, 'MT',  'Bensin'),
    (v_vm_innova,   v_brand_toyota,     'Innova',  2005, 2024, 'MT',  'Bensin'),
    (v_vm_brio,     v_brand_honda,      'Brio',    2012, 2024, 'CVT', 'Bensin'),
    (v_vm_jazz,     v_brand_honda,      'Jazz',    2008, 2024, 'CVT', 'Bensin'),
    (v_vm_ertiga,   v_brand_suzuki,     'Ertiga',  2012, 2024, 'MT',  'Bensin'),
    (v_vm_xenia,    v_brand_daihatsu,   'Xenia',   2004, 2024, 'MT',  'Bensin'),
    (v_vm_xpander,  v_brand_mitsubishi, 'Xpander', 2017, 2024, 'AT',  'Bensin')
  ON CONFLICT DO NOTHING;

  -- ── Customer Vehicles ──────────────────────────────────
  INSERT INTO customer_vehicles (id, customer_user_id, brand, model_name, year, plate, fuel_type, current_mileage, is_primary) VALUES
    (v_cv_budi,  v_user_budi,  'Toyota',   'Avanza', 2019, 'B 1234 ABC', 'Bensin', 45000, TRUE),
    (v_cv_siti,  v_user_siti,  'Honda',    'Brio',   2021, 'D 5678 XYZ', 'Bensin', 22000, TRUE),
    (v_cv_ahmad, v_user_ahmad, 'Daihatsu', 'Xenia',  2018, 'L 9012 MNO', 'Bensin', 63000, TRUE)
  ON CONFLICT (plate) DO NOTHING;

  -- ── Mitras ─────────────────────────────────────────────
  INSERT INTO mitras (id, owner_user_id, name, status, tier, address, city, lat, lng, phone, commission_rate, rating, total_reviews) VALUES
    (v_mitra_1, v_user_hendra, 'Bengkel Hendra Motor',  'Verified',  'Gold',   'Jl. Raya Bogor No. 123', 'Jakarta Timur', -6.3032,  106.8527, '0214567001', 0.0500, 4.7, 38),
    (v_mitra_2, v_user_dewi,   'Dewi Auto Service',     'Pending',   'Silver', 'Jl. Sudirman No. 45',    'Bandung',       -6.9175,  107.6191, '0224567002', 0.0500, 0.0,  0),
    (v_mitra_3, v_user_hendra, 'Hendra Express Servis', 'Suspended', 'Silver', 'Jl. Gatot Subroto No. 67','Surabaya',     -7.2575,  112.7521, '0314567003', 0.0500, 3.8, 12),
    (v_mitra_4, v_user_dewi,   'Maju Jaya Motor',       'Rejected',  'Silver', 'Jl. Ahmad Yani No. 89',  'Medan',          3.5952,   98.6722, '0614567004', 0.0500, 0.0,  0)
  ON CONFLICT DO NOTHING;

  -- ── Mitra Documents ────────────────────────────────────
  INSERT INTO mitra_documents (id, mitra_id, doc_type, file_url, verified) VALUES
    (v_doc_1, v_mitra_1, 'KTP',  'https://storage.example.com/docs/ktp_hendra.jpg',  TRUE),
    (v_doc_2, v_mitra_1, 'SIUP', 'https://storage.example.com/docs/siup_hendra.jpg', TRUE),
    (v_doc_3, v_mitra_2, 'KTP',  'https://storage.example.com/docs/ktp_dewi.jpg',    FALSE),
    (v_doc_4, v_mitra_2, 'STNK', 'https://storage.example.com/docs/stnk_dewi.jpg',   FALSE)
  ON CONFLICT DO NOTHING;

  -- ── Mitra Staff ────────────────────────────────────────
  INSERT INTO mitra_staff (id, mitra_id, user_id, role) VALUES
    (v_staff_1, v_mitra_1, v_user_hendra, 'SA-Mitra'),
    (v_staff_2, v_mitra_1, v_user_rudi,   'Mechanic'),
    (v_staff_3, v_mitra_1, v_user_andi,   'Mechanic'),
    (v_staff_4, v_mitra_2, v_user_dewi,   'SA-Mitra')
  ON CONFLICT DO NOTHING;

  -- ── Service Pits ───────────────────────────────────────
  INSERT INTO service_pits (id, mitra_id, name, is_active, is_occupied) VALUES
    (v_pit_1, v_mitra_1, 'Pit 1', TRUE, FALSE),
    (v_pit_2, v_mitra_1, 'Pit 2', TRUE, FALSE),
    (v_pit_3, v_mitra_2, 'Pit A', TRUE, FALSE)
  ON CONFLICT DO NOTHING;

  -- ── SKUs ───────────────────────────────────────────────
  INSERT INTO skus (id, sku_code, name, category, unit, base_price, description) VALUES
    (v_sku_shell,   'OLI-SHELL-1L',   'Oli Mesin Shell Helix HX3 1L',  'Oli',        'pcs', 65000, 'Oli mesin mineral Shell Helix HX3 SAE 20W-50'),
    (v_sku_castrol, 'OLI-CASTROL-1L', 'Oli Mesin Castrol GTX 1L',      'Oli',        'pcs', 70000, 'Oli mesin mineral Castrol GTX SAE 20W-50'),
    (v_sku_foli,    'FILTER-OLI-STD', 'Filter Oli Standar',            'Filter',     'pcs', 35000, 'Filter oli universal untuk kendaraan bensin'),
    (v_sku_rem_dp,  'REM-KAMPAS-DP',  'Kampas Rem Depan',              'Rem',        'set',120000, 'Kampas rem depan untuk kendaraan LCGC'),
    (v_sku_rem_blk, 'REM-KAMPAS-BLK', 'Kampas Rem Belakang',           'Rem',        'set', 95000, 'Kampas rem belakang untuk kendaraan LCGC'),
    (v_sku_fudara,  'FILTER-UDARA',   'Filter Udara Universal',        'Filter',     'pcs', 55000, 'Filter udara aftermarket universal'),
    (v_sku_busi,    'BUSI-NGK-STD',   'Busi NGK Standard',             'Electrical', 'pcs', 28000, 'Busi NGK G-Power standar'),
    (v_sku_jasa,    'JASA-GANTI-OLI', 'Jasa Ganti Oli + Filter',       'Jasa',       'job', 50000, 'Jasa penggantian oli mesin dan filter oli')
  ON CONFLICT (sku_code) DO NOTHING;

  -- ── SKU Compatibility ──────────────────────────────────
  INSERT INTO sku_compatibility (sku_id, brand, model_name, year_from, year_to) VALUES
    (v_sku_foli,   'Toyota',  'Avanza', 2012, 2024),
    (v_sku_foli,   'Honda',   'Brio',   2012, 2024),
    (v_sku_rem_dp, 'Honda',   'Brio',   2012, 2024),
    (v_sku_rem_dp, 'Honda',   'Jazz',   2008, 2024),
    (v_sku_rem_blk,'Toyota',  'Avanza', 2012, 2024),
    (v_sku_busi,   'Toyota',  'Innova', 2005, 2024)
  ON CONFLICT DO NOTHING;

  -- ── Mitra Inventory ────────────────────────────────────
  INSERT INTO mitra_inventory (mitra_id, sku_id, qty, retail_price) VALUES
    (v_mitra_1, v_sku_shell,   50, 75000),
    (v_mitra_1, v_sku_castrol, 30, 80000),
    (v_mitra_1, v_sku_foli,    40, 45000),
    (v_mitra_1, v_sku_rem_dp,  20,140000),
    (v_mitra_1, v_sku_busi,    60, 35000),
    (v_mitra_2, v_sku_shell,   15, 78000),
    (v_mitra_2, v_sku_foli,    10, 48000)
  ON CONFLICT (mitra_id, sku_id) DO NOTHING;

  -- ── RFID Batches ───────────────────────────────────────
  INSERT INTO rfid_batches (id, sku_id, qty, supplier, notes) VALUES
    (v_rfid_b1, v_sku_foli,   100, 'PT. Suplai Andalan', 'Batch pertama filter oli'),
    (v_rfid_b2, v_sku_rem_dp,  50, 'PT. Suplai Andalan', 'Batch kampas rem depan')
  ON CONFLICT DO NOTHING;

  -- ── RFID Tags ──────────────────────────────────────────
  INSERT INTO rfid_tags (rfid_uid, batch_id, sku_id, status) VALUES
    ('RFID-FO-0001', v_rfid_b1, v_sku_foli,   'In_Warehouse'),
    ('RFID-FO-0002', v_rfid_b1, v_sku_foli,   'In_Warehouse'),
    ('RFID-FO-0003', v_rfid_b1, v_sku_foli,   'In_Transit'),
    ('RFID-RD-0001', v_rfid_b2, v_sku_rem_dp, 'In_Warehouse'),
    ('RFID-RD-0002', v_rfid_b2, v_sku_rem_dp, 'In_Warehouse')
  ON CONFLICT (rfid_uid) DO NOTHING;

  -- ── B2B Catalog ────────────────────────────────────────
  INSERT INTO b2b_catalog (sku_id, wholesale_price, min_qty) VALUES
    (v_sku_shell,  55000, 10),
    (v_sku_foli,   28000,  5),
    (v_sku_rem_dp, 95000,  5)
  ON CONFLICT DO NOTHING;

  -- ── Service Packages ───────────────────────────────────
  INSERT INTO service_packages (id, mitra_id, name, description, price, duration_min) VALUES
    (v_pkg_1, v_mitra_1, 'Ganti Oli Standar',     'Ganti oli mesin + filter oli',                 125000, 30),
    (v_pkg_2, v_mitra_1, 'Tune Up Ringan',         'Ganti oli + filter udara + busi + cek rem',    350000, 90),
    (v_pkg_3, v_mitra_2, 'Servis Berkala 10.000',  'Paket servis 10.000 km termasuk oli dan filter',275000, 60)
  ON CONFLICT DO NOTHING;

  -- ── Procurement Orders ─────────────────────────────────
  INSERT INTO procurement_orders (id, mitra_id, status, total_amount, notes) VALUES
    (v_proc_1, v_mitra_1, 'Approved', 3250000, 'Restock bulanan oli dan filter'),
    (v_proc_2, v_mitra_2, 'Pending',   950000, 'Stok awal pembukaan')
  ON CONFLICT DO NOTHING;

  INSERT INTO procurement_order_items (procurement_order_id, sku_id, qty, unit_price, subtotal) VALUES
    (v_proc_1, v_sku_shell,   30, 55000, 1650000),
    (v_proc_1, v_sku_foli,    20, 28000,  560000),
    (v_proc_1, v_sku_rem_dp,  10, 95000,  950000),
    (v_proc_2, v_sku_shell,   10, 55000,  550000),
    (v_proc_2, v_sku_foli,    15, 28000,  420000)
  ON CONFLICT DO NOTHING;

  -- ── Wallets ────────────────────────────────────────────
  INSERT INTO wallets (id, owner_id, owner_type, available_balance, holding_balance) VALUES
    (v_wallet_1, v_mitra_1, 'mitra', 2350000, 500000),
    (v_wallet_2, v_mitra_2, 'mitra',       0,       0)
  ON CONFLICT (owner_id) DO NOTHING;

  -- ── Orders ─────────────────────────────────────────────
  INSERT INTO orders (id, order_number, customer_user_id, mitra_id, mechanic_staff_id, vehicle_id, vehicle_plate, service_channel, status, scheduled_at, subtotal, tax_amount, total_amount) VALUES
    (v_order_1, 'ORD-2026-0001', v_user_budi,  v_mitra_1, v_staff_2, v_cv_budi,  'B 1234 ABC', 'Oto-Drop', 'Done',     '2026-03-20 09:00:00+07', 175000, 17500, 192500),
    (v_order_2, 'ORD-2026-0002', v_user_siti,  v_mitra_1, v_staff_3, v_cv_siti,  'D 5678 XYZ', 'Oto-Home', 'Ongoing',  '2026-03-27 10:00:00+07', 350000, 35000, 385000),
    (v_order_3, 'ORD-2026-0003', v_user_ahmad, v_mitra_1, NULL,      v_cv_ahmad, 'L 9012 MNO', 'Oto-Drop', 'Booking',  '2026-03-28 14:00:00+07', 125000, 12500, 137500),
    (v_order_4, 'ORD-2026-0004', v_user_budi,  v_mitra_1, v_staff_2, v_cv_budi,  'B 1234 ABC', 'Oto-Drop', 'Disputed', '2026-03-15 11:00:00+07', 350000, 35000, 385000),
    (v_order_5, 'ORD-2026-0005', v_user_siti,  NULL,      NULL,      v_cv_siti,  'D 5678 XYZ', 'SOS',      'Canceled', '2026-03-22 08:00:00+07',      0,     0,      0)
  ON CONFLICT (order_number) DO NOTHING;

  -- ── Order Items ────────────────────────────────────────
  INSERT INTO order_items (order_id, sku_id, part_name, qty, unit_price, subtotal) VALUES
    (v_order_1, v_sku_shell,   'Oli Mesin Shell Helix HX3 1L', 4, 75000, 300000),
    (v_order_1, v_sku_foli,    'Filter Oli Standar',           1, 45000,  45000),
    (v_order_1, v_sku_jasa,    'Jasa Ganti Oli + Filter',      1, 50000,  50000),
    (v_order_2, v_sku_shell,   'Oli Mesin Shell Helix HX3 1L', 4, 75000, 300000),
    (v_order_2, v_sku_fudara,  'Filter Udara Universal',       1, 55000,  55000),
    (v_order_2, v_sku_jasa,    'Jasa Ganti Oli + Filter',      1, 50000,  50000),
    (v_order_3, v_sku_jasa,    'Jasa Ganti Oli + Filter',      1, 50000,  50000),
    (v_order_4, v_sku_rem_dp,  'Kampas Rem Depan',             1,140000, 140000),
    (v_order_4, v_sku_rem_blk, 'Kampas Rem Belakang',          1,110000, 110000)
  ON CONFLICT DO NOTHING;

  -- ── Order Inspections ──────────────────────────────────
  INSERT INTO order_inspections (order_id, mechanic_id, notes) VALUES
    (v_order_1, v_staff_2, 'Kondisi mesin baik, oli diganti 4L, filter oli baru dipasang.'),
    (v_order_2, v_staff_3, 'Kendaraan dalam kondisi servis, filter udara kotor sudah diganti.')
  ON CONFLICT DO NOTHING;

  -- ── Order Ratings ──────────────────────────────────────
  INSERT INTO order_ratings (order_id, rating, comment) VALUES
    (v_order_1, 5, 'Pelayanan sangat memuaskan, cepat dan bersih.'),
    (v_order_1, 4, 'Mekanik ramah dan profesional.')
  ON CONFLICT DO NOTHING;

  -- ── Service Records ────────────────────────────────────
  INSERT INTO service_records (order_id, vehicle_plate, mileage_in, mileage_out, notes) VALUES
    (v_order_1, 'B 1234 ABC', 44950, 45000, 'Ganti oli mesin 4L + filter oli. Kondisi normal.'),
    (v_order_2, 'D 5678 XYZ', 21980, 22000, 'Ganti oli mesin + filter udara. Sedang dikerjakan.')
  ON CONFLICT DO NOTHING;

  -- ── Ledger Entries ─────────────────────────────────────
  INSERT INTO ledger_entries (tx_group_id, account, direction, amount, tx_type, order_id, wallet_id) VALUES
    (v_txg_1, 'platform_revenue', 'credit',   9625, 'Commission',    v_order_1, NULL),
    (v_txg_1, 'mitra_wallet',     'credit', 182875, 'Income',        v_order_1, v_wallet_1),
    (v_txg_2, 'platform_escrow',  'credit', 192500, 'EscrowRelease', v_order_1, NULL),
    (v_txg_3, 'platform_revenue', 'credit',  19250, 'Commission',    v_order_2, NULL)
  ON CONFLICT DO NOTHING;

  -- ── Wallet Transactions ────────────────────────────────
  INSERT INTO wallet_transactions (wallet_id, tx_type, direction, amount, balance_after, description, order_id) VALUES
    (v_wallet_1, 'Income',     'credit', 182875, 182875,  'Pendapatan order ORD-2026-0001', v_order_1),
    (v_wallet_1, 'Income',     'credit', 365750, 548625,  'Pendapatan order ORD-2026-0002', v_order_2),
    (v_wallet_1, 'Withdrawal', 'debit',  500000, 2350000, 'Penarikan saldo',                NULL)
  ON CONFLICT DO NOTHING;

  -- ── Withdrawal Requests ────────────────────────────────
  INSERT INTO withdrawal_requests (id, wallet_id, mitra_id, amount, status, bank_name, account_no, account_name) VALUES
    (v_wd_1, v_wallet_1, v_mitra_1, 1000000, 'Pending',     'BCA', '1234567890', 'Hendra Wijaya'),
    (v_wd_2, v_wallet_1, v_mitra_1,  500000, 'Transferred', 'BCA', '1234567890', 'Hendra Wijaya')
  ON CONFLICT DO NOTHING;

  -- ── Warranties ─────────────────────────────────────────
  INSERT INTO warranties (order_id, customer_user_id, vehicle_plate, status, expires_at, description) VALUES
    (v_order_1, v_user_budi, 'B 1234 ABC', 'Active',  NOW() + INTERVAL '30 days', 'Garansi penggantian filter oli 30 hari'),
    (v_order_2, v_user_siti, 'D 5678 XYZ', 'Active',  NOW() + INTERVAL '7 days',  'Garansi servis filter udara 30 hari'),
    (v_order_4, v_user_budi, 'B 1234 ABC', 'Expired', NOW() - INTERVAL '10 days', 'Garansi kampas rem (klaim sedang diproses)')
  ON CONFLICT DO NOTHING;

  -- ── Reminders ──────────────────────────────────────────
  INSERT INTO reminders (customer_user_id, vehicle_id, category, title, message, severity, scheduled_at) VALUES
    (v_user_budi,  v_cv_budi,  'oil_change',    'Waktunya Ganti Oli',        'Kendaraan Anda sudah menempuh 5.000 km sejak ganti oli terakhir.', 'warning',  NOW() + INTERVAL '3 days'),
    (v_user_siti,  v_cv_siti,  'tire_rotation', 'Rotasi Ban Disarankan',     'Sudah 10.000 km, segera lakukan rotasi ban.',                     'info',     NOW() + INTERVAL '7 days'),
    (v_user_ahmad, v_cv_ahmad, 'brake_check',   'Kampas Rem Perlu Diperiksa','Deteksi keausan kampas rem melebihi 70%. Segera servis.',          'critical', NOW() + INTERVAL '1 day')
  ON CONFLICT DO NOTHING;

  -- ── Disputes ───────────────────────────────────────────
  INSERT INTO disputes (id, order_id, customer_user_id, mitra_id, status, category, description) VALUES
    (v_dispute_1, v_order_4, v_user_budi, v_mitra_1, 'Open',          'quality', 'Kampas rem yang dipasang tidak sesuai spesifikasi kendaraan, rem berdecit setelah servis.'),
    (v_dispute_2, v_order_1, v_user_budi, v_mitra_1, 'Investigating', 'billing', 'Tagihan tidak sesuai dengan estimasi awal yang diberikan mekanik.')
  ON CONFLICT DO NOTHING;

END $$;

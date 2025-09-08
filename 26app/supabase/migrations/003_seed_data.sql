-- 初期データ投入
-- 作成日: 2025年9月6日

-- 1. システム設定データ
INSERT INTO system_settings (key, value, description, category, is_public) VALUES
('app_name', '"在庫・発注補完システム"', 'アプリケーション名', 'general', true),
('app_version', '"1.0.0"', 'アプリケーションバージョン', 'general', true),
('max_file_size', '10485760', '最大ファイルサイズ（バイト）', 'upload', false),
('allowed_file_types', '["csv", "dat", "txt"]', '許可ファイル形式', 'upload', false),
('csv_encoding', '"shift_jis"', 'CSVファイルエンコーディング', 'csv', false),
('csv_line_ending', '"\\r\\n"', 'CSVファイル改行コード', 'csv', false),
('jan_validation', 'true', 'JANコード検証有効', 'validation', false),
('auto_approve_orders', 'false', '発注書自動承認', 'order', false),
('notification_email', '"admin@example.com"', '通知メールアドレス', 'notification', false);

-- 2. POS出力プロファイルデータ（BCPOS v10対応）

-- 棚卸CSV出力プロファイル
INSERT INTO pos_profiles (id, name, kind, file_format, delimiter, encoding, is_header, description, is_active) VALUES
('550e8400-e29b-41d4-a716-446655440001', 'BCPOS v10 棚卸CSV', 'inventory', 'csv', ',', 'shift_jis', true, 'BCPOS v10用棚卸CSV出力設定', true);

-- 仕入CSV出力プロファイル
INSERT INTO pos_profiles (id, name, kind, file_format, delimiter, encoding, is_header, description, is_active) VALUES
('550e8400-e29b-41d4-a716-446655440002', 'BCPOS v10 仕入CSV', 'purchase', 'csv', ',', 'shift_jis', true, 'BCPOS v10用仕入CSV出力設定', true);

-- 3. POS出力列設定データ

-- 棚卸CSV出力列設定
INSERT INTO pos_profile_fields (profile_id, ord, src_expr, target_name, width, padding, align, format) VALUES
('550e8400-e29b-41d4-a716-446655440001', 1, 'jan', 'JANコード', 13, 'right', 'left', ''),
('550e8400-e29b-41d4-a716-446655440001', 2, 'qty_normalized', '数量', 8, 'right', 'right', ''),
('550e8400-e29b-41d4-a716-446655440001', 3, 'store_code', '店舗コード', 4, 'right', 'left', ''),
('550e8400-e29b-41d4-a716-446655440001', 4, 'counted_at', '取込日時', 14, 'right', 'left', 'YYYYMMDDHHMMSS');

-- 仕入CSV出力列設定
INSERT INTO pos_profile_fields (profile_id, ord, src_expr, target_name, width, padding, align, format) VALUES
('550e8400-e29b-41d4-a716-446655440002', 1, 'product_code', '商品コード', 20, 'right', 'left', ''),
('550e8400-e29b-41d4-a716-446655440002', 2, 'jan_piece', 'JANコード', 13, 'right', 'left', ''),
('550e8400-e29b-41d4-a716-446655440002', 3, 'product_name', '商品名', 50, 'right', 'left', ''),
('550e8400-e29b-41d4-a716-446655440002', 4, 'quantity', '数量', 8, 'right', 'right', ''),
('550e8400-e29b-41d4-a716-446655440002', 5, 'unit_price', '単価', 10, 'right', 'right', '0.00'),
('550e8400-e29b-41d4-a716-446655440002', 6, 'total_amount', '金額', 12, 'right', 'right', '0.00'),
('550e8400-e29b-41d4-a716-446655440002', 7, 'supplier_code', '仕入先コード', 20, 'right', 'left', ''),
('550e8400-e29b-41d4-a716-446655440002', 8, 'expected_delivery_date', '納期', 8, 'right', 'left', 'YYYYMMDD');

-- 4. サンプル仕入先データ
INSERT INTO suppliers (id, code, name, contact_person, phone, email, address, postal_code, city, prefecture, payment_terms, is_active) VALUES
('650e8400-e29b-41d4-a716-446655440001', 'S0001', '○○商事株式会社', '田中太郎', '03-1234-5678', 'tanaka@example.com', '東京都渋谷区1-2-3', '150-0001', '渋谷区', '東京都', 30, true),
('650e8400-e29b-41d4-a716-446655440002', 'S0002', '△△食品株式会社', '佐藤花子', '03-2345-6789', 'sato@example.com', '東京都新宿区4-5-6', '160-0022', '新宿区', '東京都', 45, true),
('650e8400-e29b-41d4-a716-446655440003', 'S0003', '□□飲料株式会社', '鈴木一郎', '03-3456-7890', 'suzuki@example.com', '東京都港区7-8-9', '105-0001', '港区', '東京都', 30, true);

-- 5. サンプル商品データ（BCPOS v10形式）
INSERT INTO products (id, code, name, jan_piece, case_quantity, department_code, tax_category, selling_price, purchase_price, reorder_point, supplier_id, supplier_code, manufacturer, is_inventory_target, note, is_active) VALUES
('750e8400-e29b-41d4-a716-446655440001', 'A000123', 'サンプル商品1', '4901234567890', 12, '0101', '課税', 198, 120, 24, '650e8400-e29b-41d4-a716-446655440001', 'S0001', 'メーカーA', true, '200g', true),
('750e8400-e29b-41d4-a716-446655440002', 'A000124', 'サンプル商品2', '4901234567891', 24, '0101', '課税', 298, 180, 48, '650e8400-e29b-41d4-a716-446655440001', 'S0001', 'メーカーA', true, '500g', true),
('750e8400-e29b-41d4-a716-446655440003', 'A000125', 'サンプル商品3', '4901234567892', 6, '0102', '課税', 398, 250, 12, '650e8400-e29b-41d4-a716-446655440002', 'S0002', 'メーカーB', true, '1L', true),
('750e8400-e29b-41d4-a716-446655440004', 'A000126', 'サンプル商品4', '4901234567893', 1, '0103', '非課税', 98, 60, 5, '650e8400-e29b-41d4-a716-446655440003', 'S0003', 'メーカーC', true, '個装', true);

-- 6. ビュー作成

-- ハンディデータ処理状況ビュー
CREATE VIEW handy_processing_status AS
SELECT 
  hi.id as import_id,
  hi.imported_at,
  hi.source_file,
  hi.store_code,
  hi.total_rows,
  hi.processed_rows,
  hi.error_rows,
  hi.status,
  ROUND((hi.processed_rows::DECIMAL / NULLIF(hi.total_rows, 0)) * 100, 2) as processing_rate,
  u.full_name as processed_by
FROM handy_imports hi
LEFT JOIN users u ON hi.user_id = u.id
ORDER BY hi.imported_at DESC;

-- 換算結果ビュー
CREATE VIEW conversion_results AS
SELECT 
  hr.id as row_id,
  hr.import_id,
  hr.raw_line,
  hr.jan,
  hr.qty_raw,
  hr.qty_normalized,
  hr.store_code,
  hr.counted_at,
  p.name as product_name,
  p.jan_piece,
  p.case_quantity,
  hr.status,
  hr.message,
  CASE 
    WHEN hr.jan = p.jan_piece THEN 'piece'
    ELSE 'unmatched'
  END as jan_type
FROM handy_rows hr
LEFT JOIN products p ON hr.product_id = p.id
ORDER BY hr.import_id, hr.id;

-- 発注提案ビュー（POS在庫値ベース）
CREATE VIEW reorder_suggestions AS
SELECT 
  p.id as product_id,
  p.code as product_code,
  p.name as product_name,
  p.jan_piece,
  p.case_quantity,
  p.reorder_point,
  p.purchase_price,
  s.name as supplier_name,
  s.code as supplier_code,
  -- POS在庫値は外部から取得する想定
  0 as pos_stock_quantity, -- 実際はPOS APIから取得
  CASE 
    WHEN 0 <= p.reorder_point THEN true -- 実際はPOS在庫値と比較
    ELSE false
  END as needs_reorder,
  CASE 
    WHEN 0 <= p.reorder_point THEN p.case_quantity
    ELSE 0
  END as suggested_order_quantity
FROM products p
LEFT JOIN suppliers s ON p.supplier_id = s.id
WHERE p.is_active = true
  AND p.reorder_point > 0;

-- 出力履歴ビュー
CREATE VIEW export_history AS
SELECT 
  ej.id as job_id,
  ej.kind,
  ej.status,
  ej.created_at,
  ej.target_path,
  ej.message,
  pp.name as profile_name,
  u.full_name as created_by,
  CASE 
    WHEN ej.status = 'completed' THEN 'success'
    WHEN ej.status = 'failed' THEN 'error'
    ELSE 'processing'
  END as status_type
FROM export_jobs ej
LEFT JOIN pos_profiles pp ON ej.profile_id = pp.id
LEFT JOIN users u ON ej.user_id = u.id
ORDER BY ej.created_at DESC;

-- 7. 初期管理者ユーザー作成（Supabase Auth経由で作成される想定）
-- 注意: 実際のユーザー作成はSupabase Auth経由で行うため、ここではコメントアウト
/*
INSERT INTO users (id, email, full_name, role, is_active) VALUES
('850e8400-e29b-41d4-a716-446655440001', 'admin@example.com', 'システム管理者', 'admin', true);

INSERT INTO user_profiles (user_id, department, position, phone) VALUES
('850e8400-e29b-41d4-a716-446655440001', 'IT部門', 'システム管理者', '03-0000-0000');
*/

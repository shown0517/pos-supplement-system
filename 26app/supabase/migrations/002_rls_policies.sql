-- Row Level Security (RLS) 設定
-- 作成日: 2025年9月6日

-- 1. ユーザー管理テーブルのRLS設定

-- users テーブル
ALTER TABLE users ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Users can view own profile" ON users FOR SELECT USING (auth.uid() = id);
CREATE POLICY "Admins can view all users" ON users FOR SELECT USING (
  EXISTS (SELECT 1 FROM users WHERE id = auth.uid() AND role = 'admin')
);
CREATE POLICY "Admins can modify users" ON users FOR ALL USING (
  EXISTS (SELECT 1 FROM users WHERE id = auth.uid() AND role = 'admin')
);

-- user_profiles テーブル
ALTER TABLE user_profiles ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Users can view own profile" ON user_profiles FOR ALL USING (auth.uid() = user_id);

-- 2. 商品・仕入先管理テーブルのRLS設定

-- suppliers テーブル
ALTER TABLE suppliers ENABLE ROW LEVEL SECURITY;

CREATE POLICY "All authenticated users can view suppliers" ON suppliers FOR SELECT USING (auth.role() = 'authenticated');
CREATE POLICY "Only admins can modify suppliers" ON suppliers FOR ALL USING (
  EXISTS (SELECT 1 FROM users WHERE id = auth.uid() AND role = 'admin')
);

-- products テーブル
ALTER TABLE products ENABLE ROW LEVEL SECURITY;

CREATE POLICY "All authenticated users can view products" ON products FOR SELECT USING (auth.role() = 'authenticated');
CREATE POLICY "Only admins can modify products" ON products FOR ALL USING (
  EXISTS (SELECT 1 FROM users WHERE id = auth.uid() AND role = 'admin')
);

-- 3. 商品マスタ取込管理テーブルのRLS設定

-- product_imports テーブル
ALTER TABLE product_imports ENABLE ROW LEVEL SECURITY;

CREATE POLICY "All authenticated users can view product imports" ON product_imports FOR SELECT USING (auth.role() = 'authenticated');
CREATE POLICY "Only admins can modify product imports" ON product_imports FOR ALL USING (
  EXISTS (SELECT 1 FROM users WHERE id = auth.uid() AND role = 'admin')
);

-- product_import_rows テーブル
ALTER TABLE product_import_rows ENABLE ROW LEVEL SECURITY;

CREATE POLICY "All authenticated users can view product import rows" ON product_import_rows FOR SELECT USING (auth.role() = 'authenticated');
CREATE POLICY "Only admins can modify product import rows" ON product_import_rows FOR ALL USING (
  EXISTS (SELECT 1 FROM users WHERE id = auth.uid() AND role = 'admin')
);

-- 4. ハンディデータ取込管理テーブルのRLS設定

-- handy_imports テーブル
ALTER TABLE handy_imports ENABLE ROW LEVEL SECURITY;

CREATE POLICY "All authenticated users can view handy imports" ON handy_imports FOR SELECT USING (auth.role() = 'authenticated');
CREATE POLICY "Only inventory users can modify handy imports" ON handy_imports FOR ALL USING (
  EXISTS (SELECT 1 FROM users WHERE id = auth.uid() AND role IN ('admin', 'inventory_manager'))
);

-- handy_rows テーブル
ALTER TABLE handy_rows ENABLE ROW LEVEL SECURITY;

CREATE POLICY "All authenticated users can view handy rows" ON handy_rows FOR SELECT USING (auth.role() = 'authenticated');
CREATE POLICY "Only inventory users can modify handy rows" ON handy_rows FOR ALL USING (
  EXISTS (SELECT 1 FROM users WHERE id = auth.uid() AND role IN ('admin', 'inventory_manager'))
);

-- 5. 発注管理テーブルのRLS設定

-- orders テーブル
ALTER TABLE orders ENABLE ROW LEVEL SECURITY;

CREATE POLICY "All authenticated users can view orders" ON orders FOR SELECT USING (auth.role() = 'authenticated');
CREATE POLICY "Only order users can modify orders" ON orders FOR ALL USING (
  EXISTS (SELECT 1 FROM users WHERE id = auth.uid() AND role IN ('admin', 'inventory_manager', 'order_manager'))
);

-- order_items テーブル
ALTER TABLE order_items ENABLE ROW LEVEL SECURITY;

CREATE POLICY "All authenticated users can view order items" ON order_items FOR SELECT USING (auth.role() = 'authenticated');
CREATE POLICY "Only order users can modify order items" ON order_items FOR ALL USING (
  EXISTS (SELECT 1 FROM users WHERE id = auth.uid() AND role IN ('admin', 'inventory_manager', 'order_manager'))
);

-- 6. POS連携管理テーブルのRLS設定

-- pos_profiles テーブル
ALTER TABLE pos_profiles ENABLE ROW LEVEL SECURITY;

CREATE POLICY "All authenticated users can view pos profiles" ON pos_profiles FOR SELECT USING (auth.role() = 'authenticated');
CREATE POLICY "Only admins can modify pos profiles" ON pos_profiles FOR ALL USING (
  EXISTS (SELECT 1 FROM users WHERE id = auth.uid() AND role = 'admin')
);

-- pos_profile_fields テーブル
ALTER TABLE pos_profile_fields ENABLE ROW LEVEL SECURITY;

CREATE POLICY "All authenticated users can view pos profile fields" ON pos_profile_fields FOR SELECT USING (auth.role() = 'authenticated');
CREATE POLICY "Only admins can modify pos profile fields" ON pos_profile_fields FOR ALL USING (
  EXISTS (SELECT 1 FROM users WHERE id = auth.uid() AND role = 'admin')
);

-- export_jobs テーブル
ALTER TABLE export_jobs ENABLE ROW LEVEL SECURITY;

CREATE POLICY "All authenticated users can view export jobs" ON export_jobs FOR SELECT USING (auth.role() = 'authenticated');
CREATE POLICY "Only inventory users can modify export jobs" ON export_jobs FOR ALL USING (
  EXISTS (SELECT 1 FROM users WHERE id = auth.uid() AND role IN ('admin', 'inventory_manager'))
);

-- 7. システム管理テーブルのRLS設定

-- system_settings テーブル
ALTER TABLE system_settings ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Public settings are viewable by all" ON system_settings FOR SELECT USING (is_public = true);
CREATE POLICY "Only admins can modify settings" ON system_settings FOR ALL USING (
  EXISTS (SELECT 1 FROM users WHERE id = auth.uid() AND role = 'admin')
);

-- audit_logs テーブル
ALTER TABLE audit_logs ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Only admins can view audit logs" ON audit_logs FOR ALL USING (
  EXISTS (SELECT 1 FROM users WHERE id = auth.uid() AND role = 'admin')
);

-- 8. 関数・トリガー作成

-- 更新日時自動更新関数
CREATE OR REPLACE FUNCTION update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = NOW();
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- 各テーブルに更新日時トリガーを設定
CREATE TRIGGER trigger_users_updated_at BEFORE UPDATE ON users FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();
CREATE TRIGGER trigger_user_profiles_updated_at BEFORE UPDATE ON user_profiles FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();
CREATE TRIGGER trigger_suppliers_updated_at BEFORE UPDATE ON suppliers FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();
CREATE TRIGGER trigger_products_updated_at BEFORE UPDATE ON products FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();
CREATE TRIGGER trigger_product_imports_updated_at BEFORE UPDATE ON product_imports FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();
CREATE TRIGGER trigger_product_import_rows_updated_at BEFORE UPDATE ON product_import_rows FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();
CREATE TRIGGER trigger_handy_imports_updated_at BEFORE UPDATE ON handy_imports FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();
CREATE TRIGGER trigger_handy_rows_updated_at BEFORE UPDATE ON handy_rows FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();
CREATE TRIGGER trigger_orders_updated_at BEFORE UPDATE ON orders FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();
CREATE TRIGGER trigger_order_items_updated_at BEFORE UPDATE ON order_items FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();
CREATE TRIGGER trigger_pos_profiles_updated_at BEFORE UPDATE ON pos_profiles FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();
CREATE TRIGGER trigger_pos_profile_fields_updated_at BEFORE UPDATE ON pos_profile_fields FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();
CREATE TRIGGER trigger_export_jobs_updated_at BEFORE UPDATE ON export_jobs FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();
CREATE TRIGGER trigger_system_settings_updated_at BEFORE UPDATE ON system_settings FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

-- ハンディデータ換算関数
CREATE OR REPLACE FUNCTION convert_handy_quantity(
  p_jan VARCHAR(13),
  p_qty_raw INTEGER
) RETURNS INTEGER AS $$
DECLARE
  v_product RECORD;
  v_qty_normalized INTEGER := 0;
BEGIN
  -- 商品マスタからJANコードを検索
  SELECT * INTO v_product
  FROM products
  WHERE jan_piece = p_jan
    AND is_active = true
  LIMIT 1;
  
  IF NOT FOUND THEN
    RETURN -1; -- 商品が見つからない
  END IF;
  
  -- 換算ロジック（単品JANの場合）
  v_qty_normalized := p_qty_raw;
  
  RETURN v_qty_normalized;
END;
$$ LANGUAGE plpgsql;

-- ハンディデータ処理状況更新関数
CREATE OR REPLACE FUNCTION update_handy_import_status()
RETURNS TRIGGER AS $$
DECLARE
  v_total_rows INTEGER;
  v_processed_rows INTEGER;
  v_error_rows INTEGER;
BEGIN
  -- 統計情報を計算
  SELECT 
    COUNT(*),
    COUNT(CASE WHEN status = 'processed' THEN 1 END),
    COUNT(CASE WHEN status = 'error' THEN 1 END)
  INTO v_total_rows, v_processed_rows, v_error_rows
  FROM handy_rows
  WHERE import_id = NEW.import_id;
  
  -- ハンディ取込テーブルを更新
  UPDATE handy_imports
  SET 
    total_rows = v_total_rows,
    processed_rows = v_processed_rows,
    error_rows = v_error_rows,
    status = CASE 
      WHEN v_error_rows > 0 THEN 'completed_with_errors'
      WHEN v_processed_rows = v_total_rows THEN 'completed'
      ELSE 'processing'
    END,
    updated_at = NOW()
  WHERE id = NEW.import_id;
  
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- トリガー設定
CREATE TRIGGER trigger_update_handy_import_status
  AFTER INSERT OR UPDATE ON handy_rows
  FOR EACH ROW
  EXECUTE FUNCTION update_handy_import_status();

-- 発注金額計算関数
CREATE OR REPLACE FUNCTION calculate_order_total(order_id UUID)
RETURNS DECIMAL(12,2) AS $$
DECLARE
  total DECIMAL(12,2) := 0;
BEGIN
  SELECT COALESCE(SUM(quantity * unit_price), 0)
  INTO total
  FROM order_items
  WHERE order_id = $1;
  
  RETURN total;
END;
$$ LANGUAGE plpgsql;

-- 発注金額自動更新トリガー
CREATE OR REPLACE FUNCTION update_order_total()
RETURNS TRIGGER AS $$
BEGIN
  UPDATE orders 
  SET total_amount = calculate_order_total(COALESCE(NEW.order_id, OLD.order_id)),
      updated_at = NOW()
  WHERE id = COALESCE(NEW.order_id, OLD.order_id);
  
  RETURN COALESCE(NEW, OLD);
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trigger_update_order_total
  AFTER INSERT OR UPDATE OR DELETE ON order_items
  FOR EACH ROW
  EXECUTE FUNCTION update_order_total();

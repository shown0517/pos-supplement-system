# データベース設計書（POS中心設計）

## 1. データベース概要

### 1-1. データベース選択
- **プロバイダー**: Supabase (PostgreSQL 15+)
- **理由**: 
  - リアルタイム機能の内蔵
  - 認証システムの統合
  - 自動スケーリング
  - 豊富なAPI機能
  - POS補完システムに適した規模

### 1-2. データベース設計方針（POS中心設計）
- **正規化**: 第3正規形まで適用
- **パフォーマンス**: インデックス最適化
- **セキュリティ**: Row Level Security (RLS) 適用
- **監査**: 全テーブルにcreated_at, updated_at追加
- **POS連携**: CSV出力履歴の管理
- **換算処理**: JANコード突合・入数換算の最適化

## 2. テーブル設計

### 2-1. 認証・ユーザー管理

#### 2-1-1. users テーブル
```sql
CREATE TABLE users (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  email VARCHAR(255) UNIQUE NOT NULL,
  full_name VARCHAR(255) NOT NULL,
  role VARCHAR(50) NOT NULL DEFAULT 'user',
  is_active BOOLEAN DEFAULT true,
  last_login_at TIMESTAMP WITH TIME ZONE,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- インデックス
CREATE INDEX idx_users_email ON users(email);
CREATE INDEX idx_users_role ON users(role);
CREATE INDEX idx_users_is_active ON users(is_active);

-- RLS設定
ALTER TABLE users ENABLE ROW LEVEL SECURITY;
CREATE POLICY "Users can view own profile" ON users FOR SELECT USING (auth.uid() = id);
CREATE POLICY "Admins can view all users" ON users FOR SELECT USING (
  EXISTS (SELECT 1 FROM users WHERE id = auth.uid() AND role = 'admin')
);
```

#### 2-1-2. user_profiles テーブル
```sql
CREATE TABLE user_profiles (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID REFERENCES users(id) ON DELETE CASCADE,
  department VARCHAR(100),
  position VARCHAR(100),
  phone VARCHAR(20),
  avatar_url TEXT,
  preferences JSONB DEFAULT '{}',
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- インデックス
CREATE UNIQUE INDEX idx_user_profiles_user_id ON user_profiles(user_id);

-- RLS設定
ALTER TABLE user_profiles ENABLE ROW LEVEL SECURITY;
CREATE POLICY "Users can view own profile" ON user_profiles FOR ALL USING (auth.uid() = user_id);
```

### 2-2. 商品・仕入先管理（POS連携対応）

#### 2-2-1. suppliers テーブル
```sql
CREATE TABLE suppliers (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  code VARCHAR(20) UNIQUE NOT NULL,
  name VARCHAR(255) NOT NULL,
  contact_person VARCHAR(100),
  phone VARCHAR(20),
  email VARCHAR(255),
  fax VARCHAR(20),
  address TEXT,
  postal_code VARCHAR(10),
  city VARCHAR(100),
  prefecture VARCHAR(50),
  payment_terms INTEGER DEFAULT 30, -- 支払い条件（日数）
  is_active BOOLEAN DEFAULT true,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- インデックス
CREATE UNIQUE INDEX idx_suppliers_code ON suppliers(code);
CREATE INDEX idx_suppliers_name ON suppliers(name);
CREATE INDEX idx_suppliers_is_active ON suppliers(is_active);

-- RLS設定
ALTER TABLE suppliers ENABLE ROW LEVEL SECURITY;
CREATE POLICY "All authenticated users can view suppliers" ON suppliers FOR SELECT USING (auth.role() = 'authenticated');
CREATE POLICY "Only admins can modify suppliers" ON suppliers FOR ALL USING (
  EXISTS (SELECT 1 FROM users WHERE id = auth.uid() AND role = 'admin')
);
```

#### 2-2-2. products テーブル（BCPOS v10連携対応）
```sql
CREATE TABLE products (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  code VARCHAR(20) UNIQUE NOT NULL, -- 商品コード（BCPOS商品コード）
  name VARCHAR(255) NOT NULL, -- 商品名
  jan_piece VARCHAR(13), -- JANコード（単品）
  case_quantity INTEGER, -- 入数（0/空はNULL）
  department_code VARCHAR(10), -- 部門コード
  tax_category VARCHAR(50), -- 税区分（参考用）
  selling_price DECIMAL(10,2), -- 売価（参考用）
  purchase_price DECIMAL(10,2), -- 原価
  reorder_point INTEGER, -- 発注点（0以上、NULL可）
  supplier_id UUID REFERENCES suppliers(id) ON DELETE SET NULL,
  supplier_code VARCHAR(20), -- 仕入先コード（BCPOS仕入先コード）
  manufacturer VARCHAR(255), -- メーカー（参考用）
  is_inventory_target BOOLEAN DEFAULT true, -- 棚卸対象（参考用）
  note TEXT, -- メモ・規格
  is_active BOOLEAN DEFAULT true,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- インデックス
CREATE UNIQUE INDEX idx_products_code ON products(code);
CREATE UNIQUE INDEX idx_products_jan_piece ON products(jan_piece) WHERE jan_piece IS NOT NULL;
CREATE INDEX idx_products_name ON products(name);
CREATE INDEX idx_products_supplier_id ON products(supplier_id);
CREATE INDEX idx_products_supplier_code ON products(supplier_code);
CREATE INDEX idx_products_department_code ON products(department_code);
CREATE INDEX idx_products_is_active ON products(is_active);
CREATE INDEX idx_products_reorder_point ON products(reorder_point);

-- RLS設定
ALTER TABLE products ENABLE ROW LEVEL SECURITY;
CREATE POLICY "All authenticated users can view products" ON products FOR SELECT USING (auth.role() = 'authenticated');
CREATE POLICY "Only admins can modify products" ON products FOR ALL USING (
  EXISTS (SELECT 1 FROM users WHERE id = auth.uid() AND role = 'admin')
);
```

### 2-3. 商品マスタ取込管理

#### 2-3-1. product_imports テーブル
```sql
CREATE TABLE product_imports (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  imported_at TIMESTAMP WITH TIME ZONE NOT NULL,
  source_file VARCHAR(255) NOT NULL,
  total_rows INTEGER DEFAULT 0,
  processed_rows INTEGER DEFAULT 0,
  error_rows INTEGER DEFAULT 0,
  status VARCHAR(50) DEFAULT 'processing', -- 'processing', 'completed', 'failed', 'completed_with_errors'
  user_id UUID REFERENCES users(id) ON DELETE SET NULL,
  notes TEXT,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- インデックス
CREATE INDEX idx_product_imports_imported_at ON product_imports(imported_at);
CREATE INDEX idx_product_imports_status ON product_imports(status);
CREATE INDEX idx_product_imports_user_id ON product_imports(user_id);

-- RLS設定
ALTER TABLE product_imports ENABLE ROW LEVEL SECURITY;
CREATE POLICY "All authenticated users can view product imports" ON product_imports FOR SELECT USING (auth.role() = 'authenticated');
CREATE POLICY "Only admins can modify product imports" ON product_imports FOR ALL USING (
  EXISTS (SELECT 1 FROM users WHERE id = auth.uid() AND role = 'admin')
);
```

#### 2-3-2. product_import_rows テーブル
```sql
CREATE TABLE product_import_rows (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  import_id UUID REFERENCES product_imports(id) ON DELETE CASCADE,
  row_number INTEGER NOT NULL,
  raw_data JSONB NOT NULL, -- CSV行の生データ
  product_code VARCHAR(20),
  jan_code VARCHAR(13),
  product_name VARCHAR(255),
  case_quantity INTEGER,
  department_code VARCHAR(10),
  purchase_price DECIMAL(10,2),
  reorder_point INTEGER,
  supplier_code VARCHAR(20),
  supplier_name VARCHAR(255),
  manufacturer VARCHAR(255),
  note TEXT,
  product_id UUID REFERENCES products(id) ON DELETE SET NULL,
  status VARCHAR(50) DEFAULT 'pending', -- 'pending', 'processed', 'error', 'skipped'
  message TEXT, -- エラーメッセージ
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- インデックス
CREATE INDEX idx_product_import_rows_import_id ON product_import_rows(import_id);
CREATE INDEX idx_product_import_rows_status ON product_import_rows(status);
CREATE INDEX idx_product_import_rows_product_id ON product_import_rows(product_id);
CREATE INDEX idx_product_import_rows_jan_code ON product_import_rows(jan_code);

-- RLS設定
ALTER TABLE product_import_rows ENABLE ROW LEVEL SECURITY;
CREATE POLICY "All authenticated users can view product import rows" ON product_import_rows FOR SELECT USING (auth.role() = 'authenticated');
CREATE POLICY "Only admins can modify product import rows" ON product_import_rows FOR ALL USING (
  EXISTS (SELECT 1 FROM users WHERE id = auth.uid() AND role = 'admin')
);
```

### 2-4. ハンディデータ取込・換算管理

#### 2-4-1. handy_imports テーブル
```sql
CREATE TABLE handy_imports (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  imported_at TIMESTAMP WITH TIME ZONE NOT NULL,
  source_file VARCHAR(255) NOT NULL,
  store_code VARCHAR(10) NOT NULL,
  total_rows INTEGER DEFAULT 0,
  processed_rows INTEGER DEFAULT 0,
  error_rows INTEGER DEFAULT 0,
  status VARCHAR(50) DEFAULT 'processing', -- 'processing', 'completed', 'failed'
  user_id UUID REFERENCES users(id) ON DELETE SET NULL,
  notes TEXT,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- インデックス
CREATE INDEX idx_handy_imports_imported_at ON handy_imports(imported_at);
CREATE INDEX idx_handy_imports_store_code ON handy_imports(store_code);
CREATE INDEX idx_handy_imports_status ON handy_imports(status);
CREATE INDEX idx_handy_imports_user_id ON handy_imports(user_id);

-- RLS設定
ALTER TABLE handy_imports ENABLE ROW LEVEL SECURITY;
CREATE POLICY "All authenticated users can view handy imports" ON handy_imports FOR SELECT USING (auth.role() = 'authenticated');
CREATE POLICY "Only inventory users can modify handy imports" ON handy_imports FOR ALL USING (
  EXISTS (SELECT 1 FROM users WHERE id = auth.uid() AND role IN ('admin', 'inventory_manager'))
);
```

#### 2-4-2. handy_rows テーブル
```sql
CREATE TABLE handy_rows (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  import_id UUID REFERENCES handy_imports(id) ON DELETE CASCADE,
  raw_line VARCHAR(53) NOT NULL, -- 53桁固定長データ
  jan VARCHAR(13), -- 抽出されたJANコード
  qty_raw INTEGER, -- 抽出された数量
  qty_normalized INTEGER, -- 換算後の数量
  store_code VARCHAR(10), -- 抽出された店舗コード
  counted_at TIMESTAMP WITH TIME ZONE, -- 抽出された日時
  product_id UUID REFERENCES products(id) ON DELETE SET NULL,
  status VARCHAR(50) DEFAULT 'pending', -- 'pending', 'processed', 'error'
  message TEXT, -- エラーメッセージ
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- インデックス
CREATE INDEX idx_handy_rows_import_id ON handy_rows(import_id);
CREATE INDEX idx_handy_rows_jan ON handy_rows(jan);
CREATE INDEX idx_handy_rows_status ON handy_rows(status);
CREATE INDEX idx_handy_rows_product_id ON handy_rows(product_id);

-- RLS設定
ALTER TABLE handy_rows ENABLE ROW LEVEL SECURITY;
CREATE POLICY "All authenticated users can view handy rows" ON handy_rows FOR SELECT USING (auth.role() = 'authenticated');
CREATE POLICY "Only inventory users can modify handy rows" ON handy_rows FOR ALL USING (
  EXISTS (SELECT 1 FROM users WHERE id = auth.uid() AND role IN ('admin', 'inventory_manager'))
);
```

### 2-5. 発注管理

#### 2-5-1. orders テーブル
```sql
CREATE TABLE orders (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  order_number VARCHAR(50) UNIQUE NOT NULL,
  supplier_id UUID REFERENCES suppliers(id) ON DELETE RESTRICT,
  status VARCHAR(50) NOT NULL DEFAULT 'draft', -- 'draft', 'pending', 'confirmed', 'shipped', 'delivered', 'cancelled'
  ordered_at TIMESTAMP WITH TIME ZONE,
  expected_delivery_date DATE,
  actual_delivery_date DATE,
  total_amount DECIMAL(12,2) DEFAULT 0,
  notes TEXT,
  created_by UUID REFERENCES users(id) ON DELETE SET NULL,
  approved_by UUID REFERENCES users(id) ON DELETE SET NULL,
  approved_at TIMESTAMP WITH TIME ZONE,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- インデックス
CREATE UNIQUE INDEX idx_orders_order_number ON orders(order_number);
CREATE INDEX idx_orders_supplier_id ON orders(supplier_id);
CREATE INDEX idx_orders_status ON orders(status);
CREATE INDEX idx_orders_ordered_at ON orders(ordered_at);
CREATE INDEX idx_orders_created_by ON orders(created_by);

-- RLS設定
ALTER TABLE orders ENABLE ROW LEVEL SECURITY;
CREATE POLICY "All authenticated users can view orders" ON orders FOR SELECT USING (auth.role() = 'authenticated');
CREATE POLICY "Only order users can modify orders" ON orders FOR ALL USING (
  EXISTS (SELECT 1 FROM users WHERE id = auth.uid() AND role IN ('admin', 'inventory_manager', 'order_manager'))
);
```

#### 2-5-2. order_items テーブル
```sql
CREATE TABLE order_items (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  order_id UUID REFERENCES orders(id) ON DELETE CASCADE,
  product_id UUID REFERENCES products(id) ON DELETE RESTRICT,
  quantity INTEGER NOT NULL,
  unit_price DECIMAL(10,2) NOT NULL,
  total_amount DECIMAL(12,2) NOT NULL,
  received_quantity INTEGER DEFAULT 0,
  notes TEXT,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- インデックス
CREATE INDEX idx_order_items_order_id ON order_items(order_id);
CREATE INDEX idx_order_items_product_id ON order_items(product_id);

-- RLS設定
ALTER TABLE order_items ENABLE ROW LEVEL SECURITY;
CREATE POLICY "All authenticated users can view order items" ON order_items FOR SELECT USING (auth.role() = 'authenticated');
CREATE POLICY "Only order users can modify order items" ON order_items FOR ALL USING (
  EXISTS (SELECT 1 FROM users WHERE id = auth.uid() AND role IN ('admin', 'inventory_manager', 'order_manager'))
);
```

### 2-6. POS連携管理

#### 2-6-1. pos_profiles テーブル
```sql
CREATE TABLE pos_profiles (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  name VARCHAR(100) NOT NULL,
  kind VARCHAR(50) NOT NULL, -- 'inventory', 'purchase'
  file_format VARCHAR(20) DEFAULT 'csv',
  delimiter VARCHAR(10) DEFAULT ',',
  encoding VARCHAR(20) DEFAULT 'shift_jis',
  is_header BOOLEAN DEFAULT true,
  description TEXT,
  is_active BOOLEAN DEFAULT true,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- インデックス
CREATE INDEX idx_pos_profiles_kind ON pos_profiles(kind);
CREATE INDEX idx_pos_profiles_is_active ON pos_profiles(is_active);

-- RLS設定
ALTER TABLE pos_profiles ENABLE ROW LEVEL SECURITY;
CREATE POLICY "All authenticated users can view pos profiles" ON pos_profiles FOR SELECT USING (auth.role() = 'authenticated');
CREATE POLICY "Only admins can modify pos profiles" ON pos_profiles FOR ALL USING (
  EXISTS (SELECT 1 FROM users WHERE id = auth.uid() AND role = 'admin')
);
```

#### 2-6-2. pos_profile_fields テーブル
```sql
CREATE TABLE pos_profile_fields (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  profile_id UUID REFERENCES pos_profiles(id) ON DELETE CASCADE,
  ord INTEGER NOT NULL, -- 列順
  src_expr VARCHAR(255) NOT NULL, -- ソース式
  target_name VARCHAR(100) NOT NULL, -- ターゲット列名
  width INTEGER, -- 固定幅
  padding VARCHAR(10) DEFAULT 'right', -- パディング方向
  align VARCHAR(10) DEFAULT 'left', -- アライメント
  format VARCHAR(100), -- フォーマット
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- インデックス
CREATE INDEX idx_pos_profile_fields_profile_id ON pos_profile_fields(profile_id);
CREATE INDEX idx_pos_profile_fields_ord ON pos_profile_fields(profile_id, ord);

-- RLS設定
ALTER TABLE pos_profile_fields ENABLE ROW LEVEL SECURITY;
CREATE POLICY "All authenticated users can view pos profile fields" ON pos_profile_fields FOR SELECT USING (auth.role() = 'authenticated');
CREATE POLICY "Only admins can modify pos profile fields" ON pos_profile_fields FOR ALL USING (
  EXISTS (SELECT 1 FROM users WHERE id = auth.uid() AND role = 'admin')
);
```

#### 2-6-3. export_jobs テーブル
```sql
CREATE TABLE export_jobs (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  kind VARCHAR(50) NOT NULL, -- 'inventory_csv', 'purchase_csv', 'order_pdf'
  profile_id UUID REFERENCES pos_profiles(id) ON DELETE SET NULL,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  payload JSONB, -- 出力データ
  target_path VARCHAR(255), -- 出力先パス
  status VARCHAR(50) DEFAULT 'pending', -- 'pending', 'processing', 'completed', 'failed'
  message TEXT, -- エラーメッセージ
  user_id UUID REFERENCES users(id) ON DELETE SET NULL,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- インデックス
CREATE INDEX idx_export_jobs_kind ON export_jobs(kind);
CREATE INDEX idx_export_jobs_status ON export_jobs(status);
CREATE INDEX idx_export_jobs_created_at ON export_jobs(created_at);
CREATE INDEX idx_export_jobs_user_id ON export_jobs(user_id);

-- RLS設定
ALTER TABLE export_jobs ENABLE ROW LEVEL SECURITY;
CREATE POLICY "All authenticated users can view export jobs" ON export_jobs FOR SELECT USING (auth.role() = 'authenticated');
CREATE POLICY "Only inventory users can modify export jobs" ON export_jobs FOR ALL USING (
  EXISTS (SELECT 1 FROM users WHERE id = auth.uid() AND role IN ('admin', 'inventory_manager'))
);
```

### 2-7. システム管理

#### 2-7-1. system_settings テーブル
```sql
CREATE TABLE system_settings (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  key VARCHAR(100) UNIQUE NOT NULL,
  value JSONB NOT NULL,
  description TEXT,
  category VARCHAR(50) DEFAULT 'general',
  is_public BOOLEAN DEFAULT false,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- インデックス
CREATE UNIQUE INDEX idx_system_settings_key ON system_settings(key);
CREATE INDEX idx_system_settings_category ON system_settings(category);

-- RLS設定
ALTER TABLE system_settings ENABLE ROW LEVEL SECURITY;
CREATE POLICY "Public settings are viewable by all" ON system_settings FOR SELECT USING (is_public = true);
CREATE POLICY "Only admins can modify settings" ON system_settings FOR ALL USING (
  EXISTS (SELECT 1 FROM users WHERE id = auth.uid() AND role = 'admin')
);
```

#### 2-7-2. audit_logs テーブル
```sql
CREATE TABLE audit_logs (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  table_name VARCHAR(100) NOT NULL,
  record_id UUID NOT NULL,
  action VARCHAR(50) NOT NULL, -- 'INSERT', 'UPDATE', 'DELETE'
  old_values JSONB,
  new_values JSONB,
  user_id UUID REFERENCES users(id) ON DELETE SET NULL,
  ip_address INET,
  user_agent TEXT,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- インデックス
CREATE INDEX idx_audit_logs_table_name ON audit_logs(table_name);
CREATE INDEX idx_audit_logs_record_id ON audit_logs(record_id);
CREATE INDEX idx_audit_logs_action ON audit_logs(action);
CREATE INDEX idx_audit_logs_user_id ON audit_logs(user_id);
CREATE INDEX idx_audit_logs_created_at ON audit_logs(created_at);

-- RLS設定
ALTER TABLE audit_logs ENABLE ROW LEVEL SECURITY;
CREATE POLICY "Only admins can view audit logs" ON audit_logs FOR ALL USING (
  EXISTS (SELECT 1 FROM users WHERE id = auth.uid() AND role = 'admin')
);
```

## 3. ビュー設計（POS中心設計）

### 3-1. ハンディデータ処理状況ビュー
```sql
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
```

### 3-2. 換算結果ビュー
```sql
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
  p.jan_case,
  p.case_quantity,
  hr.status,
  hr.message,
  CASE 
    WHEN hr.jan = p.jan_piece THEN 'piece'
    WHEN hr.jan = p.jan_case THEN 'case'
    ELSE 'unmatched'
  END as jan_type
FROM handy_rows hr
LEFT JOIN products p ON hr.product_id = p.id
ORDER BY hr.import_id, hr.id;
```

### 3-3. 発注提案ビュー（POS在庫値ベース）
```sql
CREATE VIEW reorder_suggestions AS
SELECT 
  p.id as product_id,
  p.code as product_code,
  p.name as product_name,
  p.jan_piece,
  p.jan_case,
  p.case_quantity,
  p.reorder_point,
  p.reorder_quantity,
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
    WHEN 0 <= p.reorder_point THEN p.reorder_quantity
    ELSE 0
  END as suggested_order_quantity
FROM products p
LEFT JOIN suppliers s ON p.supplier_id = s.id
WHERE p.is_active = true
  AND p.reorder_point > 0;
```

### 3-4. 出力履歴ビュー
```sql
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
```

## 4. 関数・トリガー設計（POS中心設計）

### 4-1. ハンディデータ換算関数
```sql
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
  WHERE (jan_piece = p_jan OR jan_case = p_jan)
    AND is_active = true
  LIMIT 1;
  
  IF NOT FOUND THEN
    RETURN -1; -- 商品が見つからない
  END IF;
  
  -- 換算ロジック
  IF p_jan = v_product.jan_piece THEN
    -- 単品JANの場合
    v_qty_normalized := p_qty_raw;
  ELSIF p_jan = v_product.jan_case THEN
    -- ケースJANの場合
    v_qty_normalized := p_qty_raw * v_product.case_quantity;
  ELSE
    RETURN -2; -- JANコードが一致しない
  END IF;
  
  RETURN v_qty_normalized;
END;
$$ LANGUAGE plpgsql;
```

### 4-2. ハンディデータ処理状況更新関数
```sql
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
```

### 4-3. 発注金額計算関数
```sql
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
```

### 4-4. POS CSV出力関数
```sql
CREATE OR REPLACE FUNCTION generate_pos_csv(
  p_profile_id UUID,
  p_data JSONB
) RETURNS TEXT AS $$
DECLARE
  v_profile RECORD;
  v_field RECORD;
  v_csv_content TEXT := '';
  v_row TEXT;
  v_field_value TEXT;
BEGIN
  -- プロファイル情報を取得
  SELECT * INTO v_profile
  FROM pos_profiles
  WHERE id = p_profile_id;
  
  IF NOT FOUND THEN
    RETURN 'ERROR: Profile not found';
  END IF;
  
  -- ヘッダー行を生成
  IF v_profile.is_header THEN
    SELECT STRING_AGG(target_name, v_profile.delimiter ORDER BY ord)
    INTO v_csv_content
    FROM pos_profile_fields
    WHERE profile_id = p_profile_id;
    v_csv_content := v_csv_content || E'\r\n';
  END IF;
  
  -- データ行を生成（実際の実装ではJSONBデータをパース）
  -- ここでは簡略化
  
  RETURN v_csv_content;
END;
$$ LANGUAGE plpgsql;
```

## 5. インデックス最適化

### 5-1. 複合インデックス
```sql
-- 在庫検索用複合インデックス
CREATE INDEX idx_stock_snapshots_product_store_date ON stock_snapshots(product_id, store_code, counted_at DESC);

-- 発注検索用複合インデックス
CREATE INDEX idx_orders_supplier_status_date ON orders(supplier_id, status, ordered_at DESC);

-- 商品検索用複合インデックス
CREATE INDEX idx_products_supplier_active ON products(supplier_id, is_active, name);
```

### 5-2. 部分インデックス
```sql
-- アクティブな商品のみのインデックス
CREATE INDEX idx_products_active ON products(name) WHERE is_active = true;

-- 発注が必要な商品のみのインデックス
CREATE INDEX idx_products_reorder ON products(code, name) WHERE reorder_point > 0;
```

## 6. データベース設定

### 6-1. 接続設定
```sql
-- 接続制限
ALTER SYSTEM SET max_connections = 100;

-- メモリ設定
ALTER SYSTEM SET shared_buffers = '256MB';
ALTER SYSTEM SET effective_cache_size = '1GB';

-- ログ設定
ALTER SYSTEM SET log_statement = 'mod';
ALTER SYSTEM SET log_min_duration_statement = 1000;
```

### 6-2. バックアップ設定
```sql
-- バックアップ設定
ALTER SYSTEM SET archive_mode = on;
ALTER SYSTEM SET archive_command = 'cp %p /backup/archive/%f';
ALTER SYSTEM SET wal_level = replica;
```

---

このデータベース設計を基に、Supabaseでの実装を進めます。

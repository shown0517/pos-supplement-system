-- 在庫・発注補完システム 初期スキーマ（BCPOS v10対応）
-- 作成日: 2025年9月6日

-- 1. 認証・ユーザー管理テーブル

-- ユーザーテーブル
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

-- ユーザープロファイルテーブル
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

-- 2. 商品・仕入先管理テーブル（BCPOS v10連携対応）

-- 仕入先テーブル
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
  payment_terms INTEGER DEFAULT 30,
  is_active BOOLEAN DEFAULT true,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- 商品テーブル（BCPOS v10連携対応）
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

-- 3. 商品マスタ取込管理テーブル

-- 商品マスタ取込履歴テーブル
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

-- 商品マスタ取込詳細テーブル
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

-- 4. ハンディデータ取込・換算管理テーブル

-- ハンディデータ取込履歴テーブル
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

-- ハンディデータ詳細テーブル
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

-- 5. 発注管理テーブル

-- 発注書テーブル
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

-- 発注明細テーブル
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

-- 6. POS連携管理テーブル

-- POS出力プロファイルテーブル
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

-- POS出力列設定テーブル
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

-- 出力ジョブ履歴テーブル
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
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- 7. システム管理テーブル

-- システム設定テーブル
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

-- 監査ログテーブル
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

-- インデックス作成
CREATE UNIQUE INDEX idx_users_email ON users(email);
CREATE INDEX idx_users_role ON users(role);
CREATE INDEX idx_users_is_active ON users(is_active);
CREATE UNIQUE INDEX idx_user_profiles_user_id ON user_profiles(user_id);

CREATE UNIQUE INDEX idx_suppliers_code ON suppliers(code);
CREATE INDEX idx_suppliers_name ON suppliers(name);
CREATE INDEX idx_suppliers_is_active ON suppliers(is_active);

CREATE UNIQUE INDEX idx_products_code ON products(code);
CREATE UNIQUE INDEX idx_products_jan_piece ON products(jan_piece) WHERE jan_piece IS NOT NULL;
CREATE INDEX idx_products_name ON products(name);
CREATE INDEX idx_products_supplier_id ON products(supplier_id);
CREATE INDEX idx_products_supplier_code ON products(supplier_code);
CREATE INDEX idx_products_department_code ON products(department_code);
CREATE INDEX idx_products_is_active ON products(is_active);
CREATE INDEX idx_products_reorder_point ON products(reorder_point);

CREATE INDEX idx_product_imports_imported_at ON product_imports(imported_at);
CREATE INDEX idx_product_imports_status ON product_imports(status);
CREATE INDEX idx_product_imports_user_id ON product_imports(user_id);

CREATE INDEX idx_product_import_rows_import_id ON product_import_rows(import_id);
CREATE INDEX idx_product_import_rows_status ON product_import_rows(status);
CREATE INDEX idx_product_import_rows_product_id ON product_import_rows(product_id);
CREATE INDEX idx_product_import_rows_jan_code ON product_import_rows(jan_code);

CREATE INDEX idx_handy_imports_imported_at ON handy_imports(imported_at);
CREATE INDEX idx_handy_imports_store_code ON handy_imports(store_code);
CREATE INDEX idx_handy_imports_status ON handy_imports(status);
CREATE INDEX idx_handy_imports_user_id ON handy_imports(user_id);

CREATE INDEX idx_handy_rows_import_id ON handy_rows(import_id);
CREATE INDEX idx_handy_rows_jan ON handy_rows(jan);
CREATE INDEX idx_handy_rows_status ON handy_rows(status);
CREATE INDEX idx_handy_rows_product_id ON handy_rows(product_id);

CREATE UNIQUE INDEX idx_orders_order_number ON orders(order_number);
CREATE INDEX idx_orders_supplier_id ON orders(supplier_id);
CREATE INDEX idx_orders_status ON orders(status);
CREATE INDEX idx_orders_ordered_at ON orders(ordered_at);
CREATE INDEX idx_orders_created_by ON orders(created_by);

CREATE INDEX idx_order_items_order_id ON order_items(order_id);
CREATE INDEX idx_order_items_product_id ON order_items(product_id);

CREATE INDEX idx_pos_profiles_kind ON pos_profiles(kind);
CREATE INDEX idx_pos_profiles_is_active ON pos_profiles(is_active);

CREATE INDEX idx_pos_profile_fields_profile_id ON pos_profile_fields(profile_id);
CREATE INDEX idx_pos_profile_fields_ord ON pos_profile_fields(profile_id, ord);

CREATE INDEX idx_export_jobs_kind ON export_jobs(kind);
CREATE INDEX idx_export_jobs_status ON export_jobs(status);
CREATE INDEX idx_export_jobs_created_at ON export_jobs(created_at);
CREATE INDEX idx_export_jobs_user_id ON export_jobs(user_id);

CREATE UNIQUE INDEX idx_system_settings_key ON system_settings(key);
CREATE INDEX idx_system_settings_category ON system_settings(category);

CREATE INDEX idx_audit_logs_table_name ON audit_logs(table_name);
CREATE INDEX idx_audit_logs_record_id ON audit_logs(record_id);
CREATE INDEX idx_audit_logs_action ON audit_logs(action);
CREATE INDEX idx_audit_logs_user_id ON audit_logs(user_id);
CREATE INDEX idx_audit_logs_created_at ON audit_logs(created_at);

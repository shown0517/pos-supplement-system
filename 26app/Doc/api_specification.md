# API仕様書（POS中心設計）

## 1. API概要

### 1-1. 基本情報
- **ベースURL**: `https://pos-supplement-api.example.com/api/v1`
- **認証方式**: JWT (Supabase Auth)
- **データ形式**: JSON
- **文字エンコーディング**: UTF-8（API）、Shift_JIS（CSV出力）

### 1-2. 認証
```typescript
// 認証ヘッダー
Authorization: Bearer <jwt_token>

// 認証エラー
{
  "error": "unauthorized",
  "message": "Invalid or expired token"
}
```

### 1-3. 共通レスポンス形式
```typescript
// 成功レスポンス
{
  "success": true,
  "data": any,
  "message": string,
  "timestamp": string
}

// エラーレスポンス
{
  "success": false,
  "error": string,
  "message": string,
  "details": any,
  "timestamp": string
}
```

## 2. 認証API

### 2-1. ログイン
```typescript
POST /auth/login
Content-Type: application/json

// リクエスト
{
  "email": "user@example.com",
  "password": "password123"
}

// レスポンス
{
  "success": true,
  "data": {
    "user": {
      "id": "uuid",
      "email": "user@example.com",
      "full_name": "User Name",
      "role": "inventory_manager"
    },
    "token": "jwt_token",
    "expires_at": "2024-01-01T00:00:00Z"
  }
}
```

### 2-2. ログアウト
```typescript
POST /auth/logout
Authorization: Bearer <jwt_token>

// レスポンス
{
  "success": true,
  "message": "Logged out successfully"
}
```

### 2-3. トークンリフレッシュ
```typescript
POST /auth/refresh
Authorization: Bearer <jwt_token>

// レスポンス
{
  "success": true,
  "data": {
    "token": "new_jwt_token",
    "expires_at": "2024-01-01T00:00:00Z"
  }
}
```

## 3. 商品管理API（BCPOS v10連携対応）

### 3-1. 商品一覧取得
```typescript
GET /products
Authorization: Bearer <jwt_token>
Query Parameters:
  - page: number (default: 1)
  - limit: number (default: 20)
  - search: string (商品名検索)
  - department_code: string (部門コードフィルタ)
  - supplier_id: string (仕入先フィルタ)
  - is_active: boolean (アクティブ状態フィルタ)

// レスポンス
{
  "success": true,
  "data": {
    "products": [
      {
        "id": "uuid",
        "code": "A000123",
        "name": "商品名",
        "jan_piece": "4901234567890",
        "case_quantity": 12,
        "department_code": "0101",
        "tax_category": "課税",
        "selling_price": 198,
        "purchase_price": 120,
        "reorder_point": 24,
        "supplier": {
          "id": "uuid",
          "code": "S0001",
          "name": "○○商事"
        },
        "manufacturer": "メーカー名",
        "is_inventory_target": true,
        "note": "200g",
        "is_active": true,
        "created_at": "2024-01-01T00:00:00Z"
      }
    ],
    "pagination": {
      "page": 1,
      "limit": 20,
      "total": 100,
      "total_pages": 5
    }
  }
}
```

### 3-2. 商品詳細取得
```typescript
GET /products/{id}
Authorization: Bearer <jwt_token>

// レスポンス
{
  "success": true,
  "data": {
    "id": "uuid",
    "code": "A000123",
    "name": "商品名",
    "jan_piece": "4901234567890",
    "case_quantity": 12,
    "department_code": "0101",
    "tax_category": "課税",
    "selling_price": 198,
    "purchase_price": 120,
    "reorder_point": 24,
    "supplier": {
      "id": "uuid",
      "code": "S0001",
      "name": "○○商事"
    },
    "supplier_code": "S0001",
    "manufacturer": "メーカー名",
    "is_inventory_target": true,
    "note": "200g",
    "is_active": true,
    "created_at": "2024-01-01T00:00:00Z",
    "updated_at": "2024-01-01T00:00:00Z"
  }
}
```

### 3-3. 商品作成
```typescript
POST /products
Authorization: Bearer <jwt_token>
Content-Type: application/json

// リクエスト
{
  "code": "A000123",
  "name": "商品名",
  "jan_piece": "4901234567890",
  "case_quantity": 12,
  "department_code": "0101",
  "tax_category": "課税",
  "selling_price": 198,
  "purchase_price": 120,
  "reorder_point": 24,
  "supplier_id": "uuid",
  "supplier_code": "S0001",
  "manufacturer": "メーカー名",
  "is_inventory_target": true,
  "note": "200g"
}

// レスポンス
{
  "success": true,
  "data": {
    "id": "uuid",
    "code": "A000123",
    "name": "商品名",
    // ... その他の商品情報
  },
  "message": "Product created successfully"
}
```

### 3-4. 商品更新
```typescript
PUT /products/{id}
Authorization: Bearer <jwt_token>
Content-Type: application/json

// リクエスト（更新したい項目のみ）
{
  "name": "更新された商品名",
  "purchase_price": 1100,
  "reorder_point": 15
}

// レスポンス
{
  "success": true,
  "data": {
    "id": "uuid",
    // ... 更新された商品情報
  },
  "message": "Product updated successfully"
}
```

### 3-5. 商品削除
```typescript
DELETE /products/{id}
Authorization: Bearer <jwt_token>

// レスポンス
{
  "success": true,
  "message": "Product deleted successfully"
}
```

### 3-6. 商品マスタCSV取込
```typescript
POST /products/import-csv
Authorization: Bearer <jwt_token>
Content-Type: multipart/form-data

// リクエスト
FormData:
  - file: File (BCPOS v10商品マスタCSVファイル)
  - notes: string (備考)

// レスポンス
{
  "success": true,
  "data": {
    "import_id": "uuid",
    "total_rows": 100,
    "processed_rows": 95,
    "error_rows": 5,
    "status": "processing",
    "errors": [
      {
        "row_number": 10,
        "error": "Invalid JAN code",
        "data": {
          "product_code": "A000123",
          "jan_code": "invalid_jan"
        }
      }
    ],
    "preview": [
      {
        "row_number": 1,
        "product_code": "A000123",
        "jan_code": "4901234567890",
        "product_name": "商品名",
        "case_quantity": 12,
        "department_code": "0101",
        "purchase_price": 120,
        "reorder_point": 24,
        "supplier_code": "S0001",
        "supplier_name": "○○商事",
        "manufacturer": "メーカー名",
        "note": "200g",
        "status": "processed"
      }
    ]
  }
}
```

### 3-7. 商品マスタ取込状況取得
```typescript
GET /products/imports
Authorization: Bearer <jwt_token>
Query Parameters:
  - status: string (処理状況フィルタ)
  - start_date: string (開始日)
  - end_date: string (終了日)
  - page: number (ページ番号)
  - limit: number (件数制限)

// レスポンス
{
  "success": true,
  "data": {
    "imports": [
      {
        "id": "uuid",
        "imported_at": "2024-01-01T00:00:00Z",
        "source_file": "products_20240101.csv",
        "total_rows": 100,
        "processed_rows": 95,
        "error_rows": 5,
        "status": "completed",
        "processing_rate": 95.0,
        "processed_by": "担当者名"
      }
    ],
    "pagination": {
      "page": 1,
      "limit": 20,
      "total": 50,
      "total_pages": 3
    }
  }
}
```

### 3-8. 商品マスタ取込結果詳細取得
```typescript
GET /products/imports/{import_id}/rows
Authorization: Bearer <jwt_token>
Query Parameters:
  - status: string (処理状況フィルタ)
  - page: number (ページ番号)
  - limit: number (件数制限)

// レスポンス
{
  "success": true,
  "data": {
    "rows": [
      {
        "id": "uuid",
        "row_number": 1,
        "product_code": "A000123",
        "jan_code": "4901234567890",
        "product_name": "商品名",
        "case_quantity": 12,
        "department_code": "0101",
        "purchase_price": 120,
        "reorder_point": 24,
        "supplier_code": "S0001",
        "supplier_name": "○○商事",
        "manufacturer": "メーカー名",
        "note": "200g",
        "product_id": "uuid",
        "status": "processed",
        "message": null
      }
    ],
    "pagination": {
      "page": 1,
      "limit": 20,
      "total": 100,
      "total_pages": 5
    }
  }
}
```

## 4. ハンディデータ取込・換算API

### 4-1. ハンディデータ取込
```typescript
POST /handy/upload
Authorization: Bearer <jwt_token>
Content-Type: multipart/form-data

// リクエスト
FormData:
  - file: File (ハンディDATファイル)
  - store_code: string (店舗コード)
  - notes: string (備考)

// レスポンス
{
  "success": true,
  "data": {
    "import_id": "uuid",
    "total_rows": 100,
    "processed_rows": 95,
    "error_rows": 5,
    "status": "processing",
    "errors": [
      {
        "line": 10,
        "error": "Invalid JAN code",
        "data": "invalid_jan"
      }
    ],
    "preview": [
      {
        "jan": "4901002159832",
        "qty_raw": 10,
        "qty_normalized": 10,
        "store_code": "STORE001",
        "counted_at": "2024-01-01T00:00:00Z",
        "product_name": "商品名",
        "status": "processed"
      }
    ]
  }
}
```

### 4-2. ハンディデータ処理状況取得
```typescript
GET /handy/imports
Authorization: Bearer <jwt_token>
Query Parameters:
  - status: string (処理状況フィルタ)
  - store_code: string (店舗コード)
  - start_date: string (開始日)
  - end_date: string (終了日)
  - page: number (ページ番号)
  - limit: number (件数制限)

// レスポンス
{
  "success": true,
  "data": {
    "imports": [
      {
        "id": "uuid",
        "imported_at": "2024-01-01T00:00:00Z",
        "source_file": "handy_data.dat",
        "store_code": "STORE001",
        "total_rows": 100,
        "processed_rows": 95,
        "error_rows": 5,
        "status": "completed",
        "processing_rate": 95.0,
        "processed_by": "担当者名"
      }
    ],
    "pagination": {
      "page": 1,
      "limit": 20,
      "total": 50,
      "total_pages": 3
    }
  }
}
```

### 4-3. 換算結果取得
```typescript
GET /handy/conversion-results
Authorization: Bearer <jwt_token>
Query Parameters:
  - import_id: string (取込ID)
  - status: string (処理状況フィルタ)
  - jan_type: string (JANタイプフィルタ)
  - page: number (ページ番号)
  - limit: number (件数制限)

// レスポンス
{
  "success": true,
  "data": {
    "results": [
      {
        "id": "uuid",
        "import_id": "uuid",
        "raw_line": "          4901002159832  0000100000040202508281544020",
        "jan": "4901002159832",
        "qty_raw": 10,
        "qty_normalized": 10,
        "store_code": "STORE001",
        "counted_at": "2024-01-01T00:00:00Z",
        "product_name": "商品名",
        "jan_piece": "4901002159832",
        "jan_case": "4901002159849",
        "case_quantity": 12,
        "status": "processed",
        "message": null,
        "jan_type": "piece"
      }
    ],
    "pagination": {
      "page": 1,
      "limit": 20,
      "total": 100,
      "total_pages": 5
    }
  }
}
```

### 4-4. ハンディデータ再処理
```typescript
POST /handy/reprocess
Authorization: Bearer <jwt_token>
Content-Type: application/json

// リクエスト
{
  "import_id": "uuid",
  "force_reprocess": false
}

// レスポンス
{
  "success": true,
  "data": {
    "import_id": "uuid",
    "status": "processing",
    "message": "Reprocessing started"
  }
}
```

## 5. POS連携API

### 5-1. POS棚卸CSV出力
```typescript
POST /pos/export-inventory-csv
Authorization: Bearer <jwt_token>
Content-Type: application/json

// リクエスト
{
  "import_id": "uuid",
  "profile_id": "uuid",
  "store_code": "STORE001"
}

// レスポンス
{
  "success": true,
  "data": {
    "job_id": "uuid",
    "status": "processing",
    "download_url": "https://api.example.com/files/inventory-20240101.csv",
    "expires_at": "2024-01-01T01:00:00Z"
  }
}
```

### 5-2. POS仕入CSV出力
```typescript
POST /pos/export-purchase-csv
Authorization: Bearer <jwt_token>
Content-Type: application/json

// リクエスト
{
  "order_id": "uuid",
  "profile_id": "uuid"
}

// レスポンス
{
  "success": true,
  "data": {
    "job_id": "uuid",
    "status": "processing",
    "download_url": "https://api.example.com/files/purchase-20240101.csv",
    "expires_at": "2024-01-01T01:00:00Z"
  }
}
```

### 5-3. POSプロファイル管理
```typescript
GET /pos/profiles
Authorization: Bearer <jwt_token>
Query Parameters:
  - kind: string (プロファイル種別)
  - is_active: boolean (アクティブ状態)

// レスポンス
{
  "success": true,
  "data": [
    {
      "id": "uuid",
      "name": "POS v10 棚卸CSV",
      "kind": "inventory",
      "file_format": "csv",
      "delimiter": ",",
      "encoding": "shift_jis",
      "is_header": true,
      "description": "POS v10用棚卸CSV出力設定",
      "is_active": true,
      "fields": [
        {
          "id": "uuid",
          "ord": 1,
          "src_expr": "jan",
          "target_name": "JANコード",
          "width": 13,
          "padding": "right",
          "align": "left"
        }
      ]
    }
  ]
}
```

### 5-4. 出力履歴取得
```typescript
GET /pos/export-history
Authorization: Bearer <jwt_token>
Query Parameters:
  - kind: string (出力種別)
  - status: string (処理状況)
  - start_date: string (開始日)
  - end_date: string (終了日)
  - page: number (ページ番号)
  - limit: number (件数制限)

// レスポンス
{
  "success": true,
  "data": {
    "exports": [
      {
        "id": "uuid",
        "kind": "inventory_csv",
        "status": "completed",
        "created_at": "2024-01-01T00:00:00Z",
        "target_path": "inventory-20240101.csv",
        "profile_name": "POS v10 棚卸CSV",
        "created_by": "担当者名",
        "status_type": "success"
      }
    ],
    "pagination": {
      "page": 1,
      "limit": 20,
      "total": 100,
      "total_pages": 5
    }
  }
}
```

## 6. 発注管理API（POS連携対応）

### 6-1. 発注提案取得（POS在庫値ベース）
```typescript
GET /orders/suggestions
Authorization: Bearer <jwt_token>
Query Parameters:
  - store_code: string (店舗コード)
  - supplier_id: string (仕入先ID)

// レスポンス
{
  "success": true,
  "data": [
    {
      "product_id": "uuid",
      "product_code": "PROD001",
      "product_name": "商品名",
      "supplier_id": "uuid",
      "supplier_name": "仕入先名",
      "pos_stock_quantity": 5, // POS在庫値
      "reorder_point": 10,
      "suggested_quantity": 50,
      "unit_price": 1000,
      "total_amount": 50000
    }
  ]
}
```

### 5-2. 発注書作成
```typescript
POST /orders
Authorization: Bearer <jwt_token>
Content-Type: application/json

// リクエスト
{
  "supplier_id": "uuid",
  "expected_delivery_date": "2024-01-15",
  "notes": "発注備考",
  "items": [
    {
      "product_id": "uuid",
      "quantity": 50,
      "unit_price": 1000
    }
  ]
}

// レスポンス
{
  "success": true,
  "data": {
    "id": "uuid",
    "order_number": "ORD-2024-001",
    "supplier_id": "uuid",
    "supplier_name": "仕入先名",
    "status": "draft",
    "total_amount": 50000,
    "items": [
      {
        "id": "uuid",
        "product_id": "uuid",
        "product_name": "商品名",
        "quantity": 50,
        "unit_price": 1000,
        "total_amount": 50000
      }
    ],
    "created_at": "2024-01-01T00:00:00Z"
  }
}
```

### 5-3. 発注書一覧取得
```typescript
GET /orders
Authorization: Bearer <jwt_token>
Query Parameters:
  - status: string (ステータスフィルタ)
  - supplier_id: string (仕入先フィルタ)
  - start_date: string (開始日)
  - end_date: string (終了日)
  - page: number (ページ番号)
  - limit: number (件数制限)

// レスポンス
{
  "success": true,
  "data": {
    "orders": [
      {
        "id": "uuid",
        "order_number": "ORD-2024-001",
        "supplier_name": "仕入先名",
        "status": "pending",
        "ordered_at": "2024-01-01T00:00:00Z",
        "expected_delivery_date": "2024-01-15",
        "total_amount": 50000,
        "item_count": 5,
        "created_by_name": "担当者名"
      }
    ],
    "pagination": {
      "page": 1,
      "limit": 20,
      "total": 100,
      "total_pages": 5
    }
  }
}
```

### 5-4. 発注書詳細取得
```typescript
GET /orders/{id}
Authorization: Bearer <jwt_token>

// レスポンス
{
  "success": true,
  "data": {
    "id": "uuid",
    "order_number": "ORD-2024-001",
    "supplier": {
      "id": "uuid",
      "name": "仕入先名",
      "code": "SUP001",
      "contact_person": "担当者名",
      "phone": "03-1234-5678",
      "email": "supplier@example.com"
    },
    "status": "pending",
    "ordered_at": "2024-01-01T00:00:00Z",
    "expected_delivery_date": "2024-01-15",
    "total_amount": 50000,
    "notes": "発注備考",
    "items": [
      {
        "id": "uuid",
        "product": {
          "id": "uuid",
          "code": "4901002159832",
          "name": "商品名"
        },
        "quantity": 50,
        "unit_price": 1000,
        "total_amount": 50000,
        "received_quantity": 0
      }
    ],
    "created_by": {
      "id": "uuid",
      "name": "担当者名"
    },
    "created_at": "2024-01-01T00:00:00Z"
  }
}
```

### 5-5. 発注書更新
```typescript
PUT /orders/{id}
Authorization: Bearer <jwt_token>
Content-Type: application/json

// リクエスト
{
  "status": "confirmed",
  "expected_delivery_date": "2024-01-20",
  "notes": "更新された備考"
}

// レスポンス
{
  "success": true,
  "data": {
    "id": "uuid",
    // ... 更新された発注書情報
  },
  "message": "Order updated successfully"
}
```

### 5-6. 発注書出力
```typescript
POST /orders/{id}/export
Authorization: Bearer <jwt_token>
Content-Type: application/json

// リクエスト
{
  "format": "pdf", // "pdf" or "csv"
  "template": "standard" // "standard" or "custom"
}

// レスポンス
{
  "success": true,
  "data": {
    "download_url": "https://api.example.com/files/order-123.pdf",
    "expires_at": "2024-01-01T01:00:00Z"
  }
}
```

## 6. レポートAPI

### 6-1. 在庫レポート
```typescript
GET /reports/inventory
Authorization: Bearer <jwt_token>
Query Parameters:
  - store_code: string (店舗コード)
  - category: string (カテゴリ)
  - report_type: string (レポート種別)
  - start_date: string (開始日)
  - end_date: string (終了日)

// レスポンス
{
  "success": true,
  "data": {
    "summary": {
      "total_products": 1000,
      "total_value": 5000000,
      "low_stock_items": 50,
      "out_of_stock_items": 10
    },
    "details": [
      {
        "product_code": "4901002159832",
        "product_name": "商品名",
        "current_quantity": 5,
        "reorder_point": 10,
        "status": "low_stock"
      }
    ]
  }
}
```

### 6-2. 発注レポート
```typescript
GET /reports/orders
Authorization: Bearer <jwt_token>
Query Parameters:
  - supplier_id: string (仕入先ID)
  - start_date: string (開始日)
  - end_date: string (終了日)
  - group_by: string (グループ化)

// レスポンス
{
  "success": true,
  "data": {
    "summary": {
      "total_orders": 50,
      "total_amount": 2500000,
      "average_order_value": 50000,
      "on_time_delivery_rate": 0.95
    },
    "by_supplier": [
      {
        "supplier_name": "仕入先名",
        "order_count": 20,
        "total_amount": 1000000,
        "average_order_value": 50000
      }
    ]
  }
}
```

## 7. エラーハンドリング

### 7-1. HTTPステータスコード
- `200`: 成功
- `201`: 作成成功
- `400`: バリデーションエラー
- `401`: 認証エラー
- `403`: 権限エラー
- `404`: リソースが見つからない
- `409`: 競合エラー
- `422`: 処理不可能なエンティティ
- `500`: サーバーエラー

### 7-2. エラーレスポンス例
```typescript
// バリデーションエラー
{
  "success": false,
  "error": "validation_error",
  "message": "Validation failed",
  "details": {
    "field": "email",
    "message": "Invalid email format"
  }
}

// 権限エラー
{
  "success": false,
  "error": "forbidden",
  "message": "Insufficient permissions"
}

// リソースが見つからない
{
  "success": false,
  "error": "not_found",
  "message": "Product not found",
  "details": {
    "resource": "product",
    "id": "uuid"
  }
}
```

## 8. レート制限

### 8-1. 制限設定
- **認証API**: 10回/分
- **商品管理API**: 100回/分
- **在庫管理API**: 50回/分
- **発注管理API**: 30回/分
- **レポートAPI**: 20回/分

### 8-2. レート制限ヘッダー
```http
X-RateLimit-Limit: 100
X-RateLimit-Remaining: 95
X-RateLimit-Reset: 1640995200
```

---

このAPI仕様を基に、Supabase Edge Functionsでの実装を進めます。

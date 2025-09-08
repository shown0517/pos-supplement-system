# Supabase環境構築手順

## 1. Supabaseプロジェクト作成

### 1-1. プロジェクト作成
1. [Supabase Dashboard](https://supabase.com/dashboard) にアクセス
2. "New Project" をクリック
3. プロジェクト設定:
   - **Name**: `pos-supplement-system`
   - **Database Password**: 強力なパスワードを設定
   - **Region**: `Northeast Asia (Tokyo)`
   - **Pricing Plan**: `Free` (開発用)

### 1-2. 環境変数設定
`.env.local` ファイルを作成:
```env
NEXT_PUBLIC_SUPABASE_URL=your_supabase_url
NEXT_PUBLIC_SUPABASE_ANON_KEY=your_supabase_anon_key
SUPABASE_SERVICE_ROLE_KEY=your_service_role_key
```

## 2. データベーススキーマ作成

### 2-1. テーブル作成スクリプト
`supabase/migrations/001_initial_schema.sql` を作成

### 2-2. RLS設定
`supabase/migrations/002_rls_policies.sql` を作成

### 2-3. 初期データ投入
`supabase/migrations/003_seed_data.sql` を作成

## 3. 認証設定

### 3-1. 認証プロバイダー設定
- Email認証を有効化
- パスワードポリシー設定
- メールテンプレート設定

### 3-2. ユーザー管理
- 初期管理者ユーザー作成
- ロール設定

## 4. ストレージ設定

### 4-1. バケット作成
- `csv-uploads`: CSVファイルアップロード用
- `exports`: 出力ファイル用
- `handy-data`: ハンディデータ用

### 4-2. アクセス制御
- RLS設定
- ファイルサイズ制限
- 許可ファイル形式設定

## 5. 接続テスト

### 5-1. データベース接続テスト
```typescript
// test-db-connection.ts
import { createClient } from '@supabase/supabase-js'

const supabase = createClient(
  process.env.NEXT_PUBLIC_SUPABASE_URL!,
  process.env.NEXT_PUBLIC_SUPABASE_ANON_KEY!
)

async function testConnection() {
  try {
    const { data, error } = await supabase.from('users').select('count')
    if (error) throw error
    console.log('✅ Database connection successful')
  } catch (error) {
    console.error('❌ Database connection failed:', error)
  }
}
```

### 5-2. 認証テスト
```typescript
// test-auth.ts
async function testAuth() {
  try {
    const { data, error } = await supabase.auth.signUp({
      email: 'test@example.com',
      password: 'testpassword123'
    })
    if (error) throw error
    console.log('✅ Auth setup successful')
  } catch (error) {
    console.error('❌ Auth setup failed:', error)
  }
}
```

## 6. 次のステップ

1. ✅ Supabaseプロジェクト作成
2. ✅ データベーススキーマ作成
3. ✅ 認証設定
4. ✅ ストレージ設定
5. ⏳ 接続テスト
6. ⏳ MCPサーバー連携テスト

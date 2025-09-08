# 実装計画書（POS中心設計）

## 1. プロジェクト概要

### 1-1. プロジェクト名
在庫・発注補完システム（POS中心設計・MCPサーバー連携版）

### 1-2. 目的
POS（ビジコム v10）を在庫・販売の唯一の真実の源泉（SoT）とし、外付けシステムで「入数換算」「発注管理」「POS I/O（CSV/PDF出力）」を補完することで、最小コストで課題解消を図る。

### 1-3. 開発期間
- **総開発期間**: 8週間（POS補完システムとして簡素化）
- **開始日**: 2025年9月9日
- **完了予定日**: 2025年11月3日

### 1-4. 開発チーム構成
- **プロジェクトマネージャー**: 1名（兼務）
- **フロントエンド開発者**: 1名（兼務）
- **バックエンド開発者**: 1名（兼務）
- **UI/UXデザイナー**: 1名（兼務）
- **テストエンジニア**: 1名（兼務）

## 2. 開発フェーズ（POS中心設計）

### 2-1. フェーズ1: 基盤構築（1週間）
**期間**: 2025年9月9日 - 2025年9月15日

#### 2-1-1. 環境構築
- [ ] 開発環境セットアップ
  - Node.js 18+ インストール
  - Next.js 15+ プロジェクト作成
  - TypeScript設定
  - ESLint/Prettier設定
- [ ] MCPサーバー連携設定
  - MCPクライアントライブラリ導入
  - POS補完システム用設定
  - 通信設定
- [ ] Supabase設定
  - プロジェクト作成
  - データベース初期化（POS連携対応）
  - 認証設定
  - RLS設定

#### 2-1-2. 基本コンポーネント開発
- [ ] デザインシステム構築
  - カラーパレット定義
  - タイポグラフィ設定
  - POS補完システム用コンポーネントライブラリ
- [ ] 共通コンポーネント
  - Button, Card, Input, Select
  - DataTable, Modal, Toast
  - FileUpload, CsvExporter
- [ ] レイアウトコンポーネント
  - Header, Sidebar, Footer
  - レスポンシブ対応

#### 2-1-3. 認証システム
- [ ] ログイン/ログアウト機能
- [ ] ユーザー管理
- [ ] ロールベースアクセス制御
- [ ] セッション管理

**成果物**:
- 開発環境構築完了
- POS補完システム用コンポーネントライブラリ
- 認証システム動作確認

### 2-2. フェーズ2: ハンディデータ取込・換算機能（2週間）
**期間**: 2025年9月16日 - 2025年9月29日

#### 2-2-1. データベース実装（POS連携対応）
- [ ] テーブル作成
  - users, user_profiles
  - suppliers, products（JANコード対応）
  - handy_imports, handy_rows
  - orders, order_items
  - pos_profiles, pos_profile_fields, export_jobs
  - system_settings, audit_logs
- [ ] インデックス最適化
- [ ] ビュー作成（換算結果ビュー）
- [ ] 関数・トリガー実装（換算ロジック）

#### 2-2-2. ハンディデータ処理API
- [ ] ハンディデータ取込API
  - 53桁固定長解析
  - JANコード突合
  - 入数換算処理
  - エラーハンドリング
- [ ] 換算結果管理API
  - 処理状況取得
  - エラー一覧取得
  - 再処理機能
- [ ] ファイルアップロード機能
- [ ] データプレビュー機能

#### 2-2-3. 商品マスタ管理API（POS連携対応）
- [ ] 商品管理API
  - CRUD操作（JANコード対応）
  - 単品JAN/ケースJAN管理
  - 入数設定管理
- [ ] 仕入先管理API
  - CRUD操作
  - 検索・フィルタリング

**成果物**:
- データベース構築完了（POS連携対応）
- ハンディデータ処理API完成
- 商品マスタ管理API完成

### 2-3. フェーズ3: POS連携機能（2週間）
**期間**: 2025年9月30日 - 2025年10月13日

#### 2-3-1. POS連携画面
- [ ] POS連携ダッシュボード
  - 出力状況表示
  - エラー一覧表示
  - 処理状況表示
- [ ] POS CSV出力画面
  - 棚卸CSV出力
  - 仕入CSV出力
  - プロファイル設定
- [ ] 出力履歴画面
  - 出力履歴一覧
  - ダウンロード機能
  - エラーログ表示

#### 2-3-2. POS連携API
- [ ] POS CSV出力API
  - 棚卸CSV生成
  - 仕入CSV生成
  - Shift_JIS/CRLF対応
- [ ] プロファイル管理API
  - プロファイルCRUD
  - 列順設定
  - 文字コード設定
- [ ] 出力履歴管理API
  - 履歴取得
  - ダウンロードURL生成

#### 2-3-3. ハンディデータ取込画面
- [ ] ファイルアップロード画面
  - 53桁固定長ファイル取込
  - プレビュー機能
  - エラー表示・修正
- [ ] 換算結果表示画面
  - 処理結果一覧
  - エラー詳細表示
  - 再処理機能

**成果物**:
- POS連携画面完成
- POS連携API完成
- ハンディデータ取込画面完成

### 2-4. フェーズ4: 発注管理機能（1週間）
**期間**: 2025年10月14日 - 2025年10月20日

#### 2-4-1. 発注管理画面（POS連携対応）
- [ ] 発注一覧画面
  - 発注書一覧表示
  - ステータス管理
  - 検索・フィルタリング
- [ ] 発注書作成画面
  - POS在庫値ベース発注提案
  - 手動発注書作成
  - 発注項目編集
- [ ] 発注書詳細画面
  - 発注書詳細表示
  - 発注書編集
  - POS仕入CSV出力

#### 2-4-2. 発注管理API（POS連携対応）
- [ ] 発注書CRUD API
- [ ] 発注提案API（POS在庫値ベース）
- [ ] 発注書PDF出力API
- [ ] POS仕入CSV出力API

#### 2-4-3. 発注書出力機能
- [ ] PDF生成機能
- [ ] POS仕入CSV出力機能
- [ ] 発注書テンプレート
- [ ] 出力履歴管理

**成果物**:
- 発注管理画面完成（POS連携対応）
- 発注管理API完成
- 発注書出力機能完成

### 2-5. フェーズ5: 統合・テスト（1週間）
**期間**: 2025年10月21日 - 2025年10月27日

#### 2-5-1. 統合テスト
- [ ] ハンディデータ取込テスト
  - 53桁固定長解析テスト
  - JANコード突合テスト
  - 入数換算テスト
- [ ] POS連携テスト
  - CSV出力テスト
  - 文字コードテスト
  - プロファイル設定テスト
- [ ] 発注管理テスト
  - 発注書作成テスト
  - PDF出力テスト
  - POS仕入CSV出力テスト

#### 2-5-2. ユーザー受け入れテスト
- [ ] ハンディデータ取込フロー
- [ ] POS CSV出力フロー
- [ ] 発注管理フロー
- [ ] エラーハンドリングテスト

#### 2-5-3. パフォーマンステスト
- [ ] 大量データ処理テスト
- [ ] 同時アクセステスト
- [ ] メモリ使用量テスト

**成果物**:
- 統合テスト完了
- ユーザー受け入れテスト完了
- パフォーマンステスト完了

### 2-6. フェーズ6: デプロイ・運用開始（1週間）
**期間**: 2025年10月28日 - 2025年11月3日

#### 2-6-1. デプロイ
- [ ] 本番環境構築
  - Vercel設定
  - Supabase本番環境
  - ドメイン設定
- [ ] データ移行
  - 既存データ移行
  - JANコード整備
  - データ検証
- [ ] 本番リリース
  - 段階的リリース
  - 監視設定
  - ログ設定

#### 2-6-2. 運用開始
- [ ] ユーザートレーニング
  - ハンディデータ取込手順
  - POS CSV出力手順
  - 発注管理手順
- [ ] 並行稼働
  - POSとExcelの並行運用
  - データ整合性確認
  - 問題対応

#### 2-6-3. 移行完了
- [ ] 完全移行
  - Excel運用停止
  - POS補完システム単独運用
  - 運用監視

**成果物**:
- 本番環境デプロイ完了
- システム稼働開始
- 移行完了

## 3. MCPサーバー活用計画

### 3-1. フェーズ1での活用
```typescript
// アプリケーション基盤の構築
const appConfig = {
  name: "inventory-management-system",
  template: "business-management",
  features: [
    "authentication",
    "dashboard",
    "data-management",
    "file-upload",
    "pdf-generation"
  ],
  customizations: {
    theme: "professional",
    colorScheme: "blue-gray",
    layout: "sidebar-navigation",
    branding: {
      logo: "/assets/logo.png",
      companyName: "在庫管理システム"
    }
  }
};

// MCPサーバー経由でアプリケーション作成
const appResponse = await mcpClient.createApp(appConfig);
```

### 3-2. フェーズ2での活用
```typescript
// データ管理コンポーネントのカスタマイズ
const dataManagementCustomization = await mcpClient.customizeComponent('data-management', {
  tables: [
    {
      name: 'products',
      columns: ['code', 'name', 'supplier', 'category', 'price', 'reorder_point'],
      actions: ['create', 'read', 'update', 'delete', 'search', 'filter']
    },
    {
      name: 'suppliers',
      columns: ['code', 'name', 'contact', 'phone', 'email'],
      actions: ['create', 'read', 'update', 'delete', 'search']
    }
  ],
  fileUpload: {
    acceptTypes: ['.dat', '.txt', '.csv'],
    maxFileSize: '10MB',
    validation: {
      fixedLength: 53,
      format: 'handy-dat'
    }
  }
});
```

### 3-3. フェーズ3での活用
```typescript
// 在庫管理ダッシュボードのカスタマイズ
const inventoryDashboardCustomization = await mcpClient.customizeComponent('dashboard', {
  widgets: [
    {
      type: 'stat-card',
      title: '総商品数',
      value: 'products_count',
      icon: 'package',
      color: 'blue'
    },
    {
      type: 'stat-card',
      title: '発注必要商品',
      value: 'reorder_items_count',
      icon: 'alert-triangle',
      color: 'yellow'
    },
    {
      type: 'chart',
      title: '在庫状況',
      type: 'bar',
      data: 'inventory_status'
    }
  ],
  layout: 'grid',
  refreshInterval: 30000
});
```

### 3-4. フェーズ4での活用
```typescript
// 発注管理コンポーネントのカスタマイズ
const orderManagementCustomization = await mcpClient.customizeComponent('order-management', {
  orderForm: {
    fields: ['supplier', 'delivery_date', 'notes', 'items'],
    validation: {
      required: ['supplier', 'items'],
      custom: ['delivery_date_future']
    }
  },
  orderList: {
    columns: ['order_number', 'supplier', 'status', 'total_amount', 'created_at'],
    filters: ['status', 'supplier', 'date_range'],
    actions: ['view', 'edit', 'delete', 'export']
  },
  export: {
    formats: ['pdf', 'csv'],
    templates: ['standard', 'detailed']
  }
});
```

## 4. 技術スタック詳細

### 4-1. フロントエンド
```json
{
  "dependencies": {
    "next": "^15.3.5",
    "react": "^19.0.0",
    "react-dom": "^19.0.0",
    "typescript": "^5.0.0",
    "@supabase/supabase-js": "^2.38.0",
    "@supabase/auth-helpers-nextjs": "^0.8.7",
    "@tanstack/react-query": "^5.0.0",
    "@tanstack/react-table": "^8.0.0",
    "react-hook-form": "^7.48.0",
    "@hookform/resolvers": "^3.3.0",
    "zod": "^3.22.0",
    "zustand": "^4.4.0",
    "lucide-react": "^0.294.0",
    "class-variance-authority": "^0.7.0",
    "clsx": "^2.0.0",
    "tailwind-merge": "^2.0.0",
    "recharts": "^2.8.0",
    "jspdf": "^2.5.0",
    "html2canvas": "^1.4.0"
  },
  "devDependencies": {
    "@types/node": "^20.0.0",
    "@types/react": "^18.0.0",
    "@types/react-dom": "^18.0.0",
    "eslint": "^8.0.0",
    "eslint-config-next": "^15.0.0",
    "prettier": "^3.0.0",
    "tailwindcss": "^3.3.0",
    "autoprefixer": "^10.4.0",
    "postcss": "^8.4.0"
  }
}
```

### 4-2. バックエンド
```json
{
  "dependencies": {
    "@supabase/supabase-js": "^2.38.0",
    "jose": "^5.0.0",
    "bcryptjs": "^2.4.0",
    "csv-parser": "^3.0.0",
    "pdfkit": "^0.13.0",
    "nodemailer": "^6.9.0",
    "multer": "^1.4.0",
    "express": "^4.18.0",
    "cors": "^2.8.0",
    "helmet": "^7.0.0",
    "rate-limiter-flexible": "^3.0.0"
  },
  "devDependencies": {
    "@types/express": "^4.17.0",
    "@types/cors": "^2.8.0",
    "@types/multer": "^1.4.0",
    "@types/nodemailer": "^6.4.0",
    "jest": "^29.0.0",
    "@types/jest": "^29.0.0",
    "supertest": "^6.3.0",
    "@types/supertest": "^2.0.0"
  }
}
```

## 5. 品質管理

### 5-1. コード品質
- **ESLint**: コード品質チェック
- **Prettier**: コードフォーマット
- **TypeScript**: 型安全性確保
- **Husky**: Gitフック設定
- **Lint-staged**: ステージング前チェック

### 5-2. テスト戦略
- **単体テスト**: Jest + React Testing Library
- **統合テスト**: Cypress
- **E2Eテスト**: Playwright
- **パフォーマンステスト**: Lighthouse
- **セキュリティテスト**: OWASP ZAP

### 5-3. CI/CD
```yaml
# .github/workflows/ci.yml
name: CI/CD Pipeline

on:
  push:
    branches: [main, develop]
  pull_request:
    branches: [main]

jobs:
  test:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v3
      - uses: actions/setup-node@v3
        with:
          node-version: '18'
      - run: npm ci
      - run: npm run lint
      - run: npm run test
      - run: npm run build

  deploy:
    needs: test
    runs-on: ubuntu-latest
    if: github.ref == 'refs/heads/main'
    steps:
      - uses: actions/checkout@v3
      - uses: actions/setup-node@v3
        with:
          node-version: '18'
      - run: npm ci
      - run: npm run build
      - uses: vercel/action@v1
        with:
          vercel-token: ${{ secrets.VERCEL_TOKEN }}
          vercel-org-id: ${{ secrets.VERCEL_ORG_ID }}
          vercel-project-id: ${{ secrets.VERCEL_PROJECT_ID }}
```

## 6. リスク管理

### 6-1. 技術リスク
| リスク | 影響度 | 発生確率 | 対策 |
|--------|--------|----------|------|
| MCPサーバー連携不具合 | 高 | 中 | フォールバック機能実装 |
| Supabase制限超過 | 中 | 低 | 監視・アラート設定 |
| パフォーマンス問題 | 中 | 中 | 最適化・キャッシュ実装 |
| セキュリティ脆弱性 | 高 | 低 | セキュリティ監査実施 |

### 6-2. スケジュールリスク
| リスク | 影響度 | 発生確率 | 対策 |
|--------|--------|----------|------|
| 要件変更 | 中 | 高 | アジャイル開発手法採用 |
| リソース不足 | 高 | 中 | 外部リソース確保 |
| 技術的課題 | 中 | 中 | プロトタイプ検証 |
| テスト期間不足 | 中 | 低 | 並行テスト実施 |

## 7. 成功基準

### 7-1. 機能要件
- [ ] ハンディデータ取込機能が正常動作
- [ ] 在庫管理機能が正常動作
- [ ] 発注管理機能が正常動作
- [ ] レポート機能が正常動作
- [ ] 認証・認可機能が正常動作

### 7-2. 非機能要件
- [ ] レスポンス時間3秒以内
- [ ] 同時接続10ユーザー対応
- [ ] 稼働率99.5%以上
- [ ] セキュリティ要件満足
- [ ] アクセシビリティ要件満足

### 7-3. ユーザー要件
- [ ] ユーザビリティテスト合格
- [ ] パフォーマンステスト合格
- [ ] セキュリティテスト合格
- [ ] ユーザー満足度80%以上

## 8. 運用計画

### 8-1. 本番環境
- **ホスティング**: Vercel
- **データベース**: Supabase
- **CDN**: Vercel Edge Network
- **監視**: Vercel Analytics + Sentry
- **ログ**: Vercel Logs + Supabase Logs

### 8-2. バックアップ
- **データベース**: 日次自動バックアップ
- **ファイル**: 日次自動バックアップ
- **設定**: 週次自動バックアップ
- **復旧時間**: 4時間以内

### 8-3. メンテナンス
- **定期メンテナンス**: 月1回（第4日曜日 2:00-4:00）
- **緊急メンテナンス**: 必要に応じて
- **セキュリティ更新**: 月1回
- **機能更新**: 四半期1回

---

この実装計画に基づいて、MCPサーバーを活用した在庫管理システムの開発を進めます。

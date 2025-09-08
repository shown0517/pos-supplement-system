# MCPサーバー連携設計書（POS中心設計）

## 1. MCPサーバー概要

### 1-1. 利用するMCPサーバー
- **リポジトリ**: https://github.com/SMZzzzzzz/MCP_try
- **機能**: 汎用デモアプリテンプレート（MCPサーバ対応）
- **技術スタック**: Next.js 15.3.5 + React 19.0.0 + TypeScript 5

### 1-2. MCPサーバーの主要機能（POS中心設計対応）
- `create_demo_app`: POS補完システムアプリケーションの作成
- `customize_component`: POS連携コンポーネントのカスタマイズ
- `generate_sample_data`: POS連携用サンプルデータの生成
- `deploy_app`: POS補完システムのデプロイ

## 2. POS補完システム向けMCP連携設計

### 2-1. MCPサーバー活用方針

#### 2-1-1. アプリケーション基盤の構築
```typescript
// MCPサーバー経由でのPOS補完システム作成
const appConfig = {
  name: "pos-inventory-supplement-system",
  template: "business-management",
  features: [
    "authentication",
    "file-upload",
    "data-conversion",
    "csv-export",
    "pdf-generation",
    "pos-integration"
  ],
  customizations: {
    theme: "professional",
    colorScheme: "blue-gray",
    layout: "sidebar-navigation",
    focus: "pos-integration"
  }
};
```

#### 2-1-2. コンポーネントカスタマイズ
- **認証システム**: POS補完システムに特化したロール管理
- **ファイルアップロード**: ハンディDATファイル取込
- **データ変換**: JANコード突合・入数換算
- **CSV出力**: POS連携用CSV生成
- **PDF生成**: 発注書PDF出力

### 2-2. MCPサーバーとの通信設計

#### 2-2-1. 通信プロトコル
```typescript
// MCPサーバーとの通信インターフェース
interface MCPClient {
  // アプリケーション作成
  createApp(config: AppConfig): Promise<AppResponse>;
  
  // コンポーネントカスタマイズ
  customizeComponent(
    componentId: string, 
    customizations: ComponentCustomization
  ): Promise<ComponentResponse>;
  
  // サンプルデータ生成
  generateSampleData(
    dataType: string, 
    count: number, 
    options: DataOptions
  ): Promise<DataResponse>;
  
  // デプロイ
  deployApp(
    appId: string, 
    target: DeployTarget, 
    config: DeployConfig
  ): Promise<DeployResponse>;
}
```

#### 2-2-2. データフロー設計
```
在庫管理システム → MCPサーバー → 生成されたコンポーネント
     ↓                    ↓                    ↓
要件定義 → テンプレート選択 → カスタマイズ → デプロイ
```

### 2-3. POS補完システム特化コンポーネント

#### 2-3-1. ハンディデータ取込・換算コンポーネント
```typescript
// MCPサーバー経由で生成されるコンポーネント
interface HandyDataProcessor {
  // ファイルアップロード
  uploadFile(file: File): Promise<UploadResult>;
  
  // 53桁固定長解析
  parseHandyData(data: string): Promise<HandyData[]>;
  
  // JANコード突合・換算
  processData(data: HandyData[]): Promise<ProcessedData[]>;
  
  // プレビュー表示
  previewData(data: ProcessedData[]): void;
  
  // POS CSV出力
  exportToPosCsv(data: ProcessedData[]): Promise<CsvExportResult>;
}
```

#### 2-3-2. POS連携ダッシュボード
```typescript
interface PosIntegrationDashboard {
  // 取込状況表示
  displayImportStatus(): void;
  
  // 換算結果表示
  displayConversionResults(): void;
  
  // エラー一覧表示
  displayErrorList(): void;
  
  // POS連携状況
  displayPosIntegrationStatus(): void;
}
```

#### 2-3-3. 発注管理・POS出力コンポーネント
```typescript
interface OrderManagementWithPos {
  // 発注提案（POS在庫値ベース）
  createOrderProposal(posStockData: PosStockData[]): Promise<OrderProposal[]>;
  
  // 発注書作成
  createOrder(supplierId: string, items: OrderItem[]): Promise<Order>;
  
  // 発注書PDF出力
  exportOrderPdf(orderId: string): Promise<PdfExportResult>;
  
  // POS仕入CSV出力
  exportOrderToPosCsv(orderId: string): Promise<CsvExportResult>;
  
  // 出力履歴管理
  getExportHistory(filters: ExportFilters): Promise<ExportJob[]>;
}
```

## 3. MCPサーバー活用の詳細設計

### 3-1. アプリケーション生成フロー

#### 3-1-1. 初期セットアップ
```typescript
// 1. MCPサーバー接続
const mcpClient = new MCPClient('https://mcp-server.example.com');

// 2. POS補完システムアプリケーション作成
const appResponse = await mcpClient.createApp({
  name: 'pos-inventory-supplement-system',
  template: 'business-management',
  features: [
    'authentication',
    'file-upload',
    'data-conversion',
    'csv-export',
    'pdf-generation',
    'pos-integration'
  ],
  customizations: {
    theme: 'professional',
    colorScheme: 'blue-gray',
    layout: 'sidebar-navigation',
    branding: {
      logo: '/assets/logo.png',
      companyName: 'POS補完システム'
    }
  }
});
```

#### 3-1-2. コンポーネントカスタマイズ
```typescript
// ハンディデータ取込コンポーネントのカスタマイズ
const uploaderCustomization = await mcpClient.customizeComponent('file-uploader', {
  acceptTypes: ['.dat', '.txt'],
  maxFileSize: '5MB',
  validation: {
    fixedLength: 53,
    format: 'handy-dat'
  },
  processing: {
    janMatching: true,
    quantityConversion: true,
    posCsvOutput: true
  },
  preview: {
    columns: ['JANコード', '数量', '店舗コード', '取込日時', '換算後数量'],
    pagination: true
  }
});

// POS連携ダッシュボードのカスタマイズ
const dashboardCustomization = await mcpClient.customizeComponent('dashboard', {
  widgets: [
    'import-status',
    'conversion-results',
    'error-list',
    'pos-integration-status'
  ],
  layout: 'grid',
  refreshInterval: 30000
});
```

### 3-2. データ生成とテスト

#### 3-2-1. サンプルデータ生成
```typescript
// 商品マスタサンプルデータ生成（POS連携対応）
const productData = await mcpClient.generateSampleData('products', 1000, {
  fields: {
    code: 'JAN',
    name: 'product-name',
    supplier: 'company',
    janPiece: 'JAN',
    janCase: 'JAN',
    caseQty: 'number',
    purchasePrice: 'currency',
    reorderPoint: 'number'
  },
  locale: 'ja-JP'
});

// ハンディデータサンプル生成
const handyData = await mcpClient.generateSampleData('handy-dat', 100, {
  format: 'fixed-length',
  length: 53,
  fields: {
    jan: { position: 11, length: 13, type: 'JAN' },
    qtyRaw: { position: 28, length: 10, type: 'number' },
    storeCode: { position: 38, length: 4, type: 'alphanumeric' },
    date: { position: 42, length: 6, type: 'date' },
    time: { position: 48, length: 6, type: 'time' }
  }
});

// POS CSVサンプルデータ生成
const posCsvData = await mcpClient.generateSampleData('pos-csv', 50, {
  format: 'csv',
  encoding: 'shift_jis',
  fields: {
    jan: 'JAN',
    quantity: 'number',
    storeCode: 'alphanumeric',
    countedAt: 'datetime'
  }
});
```

### 3-3. デプロイメント設計

#### 3-3-1. 開発環境デプロイ
```typescript
// 開発環境へのデプロイ
const devDeploy = await mcpClient.deployApp(appId, 'vercel', {
  environment: 'development',
  domain: 'inventory-dev.example.com',
  envVars: {
    SUPABASE_URL: process.env.SUPABASE_URL,
    SUPABASE_ANON_KEY: process.env.SUPABASE_ANON_KEY
  }
});
```

#### 3-3-2. 本番環境デプロイ
```typescript
// 本番環境へのデプロイ
const prodDeploy = await mcpClient.deployApp(appId, 'vercel', {
  environment: 'production',
  domain: 'inventory.example.com',
  envVars: {
    SUPABASE_URL: process.env.SUPABASE_URL_PROD,
    SUPABASE_ANON_KEY: process.env.SUPABASE_ANON_KEY_PROD
  },
  customDomain: true,
  ssl: true
});
```

## 4. セキュリティ設計

### 4-1. MCPサーバー通信のセキュリティ
```typescript
// セキュアなMCPクライアント設定
const mcpClient = new MCPClient({
  endpoint: 'https://mcp-server.example.com',
  apiKey: process.env.MCP_API_KEY,
  encryption: {
    enabled: true,
    algorithm: 'AES-256-GCM',
    key: process.env.MCP_ENCRYPTION_KEY
  },
  authentication: {
    type: 'JWT',
    token: process.env.MCP_JWT_TOKEN
  }
});
```

### 4-2. データ保護
- **暗号化**: 機密データの暗号化保存
- **アクセス制御**: ロールベースのアクセス制御
- **監査ログ**: 全操作のログ記録
- **データマスキング**: 個人情報のマスキング

## 5. 監視とメンテナンス

### 5-1. ヘルスチェック
```typescript
// MCPサーバーのヘルスチェック
interface HealthCheck {
  mcpServer: boolean;
  database: boolean;
  storage: boolean;
  authentication: boolean;
}

const healthCheck = await mcpClient.healthCheck();
```

### 5-2. ログ管理
```typescript
// ログ設定
const logger = new MCPLogger({
  level: 'info',
  format: 'json',
  destination: 'console',
  retention: '30d'
});
```

## 6. エラーハンドリング

### 6-1. MCPサーバーエラー処理
```typescript
// エラーハンドリング
try {
  const result = await mcpClient.createApp(config);
} catch (error) {
  if (error instanceof MCPConnectionError) {
    // 接続エラーの処理
    logger.error('MCP server connection failed', error);
  } else if (error instanceof MCPValidationError) {
    // バリデーションエラーの処理
    logger.error('MCP validation failed', error);
  } else {
    // その他のエラーの処理
    logger.error('Unexpected MCP error', error);
  }
}
```

### 6-2. フォールバック機能
```typescript
// フォールバック機能
const fallbackComponents = {
  fileUploader: () => import('./fallback/FileUploader'),
  dashboard: () => import('./fallback/Dashboard'),
  orderManagement: () => import('./fallback/OrderManagement')
};
```

---

この設計書を基に、MCPサーバーを活用した在庫管理システムの実装を進めます。

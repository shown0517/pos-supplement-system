# UI/UX設計書（POS中心設計）

## 1. デザインシステム

### 1-1. デザイン原則
- **シンプルさ**: 直感的で分かりやすいインターフェース
- **効率性**: 最小限のクリックで目的を達成
- **一貫性**: 統一されたデザイン言語
- **アクセシビリティ**: 誰でも使いやすい設計
- **レスポンシブ**: あらゆるデバイスで最適な表示
- **POS連携**: POS補完システムとしての使いやすさ

### 1-2. カラーパレット
```css
/* プライマリカラー */
--primary-50: #eff6ff;
--primary-100: #dbeafe;
--primary-500: #3b82f6;
--primary-600: #2563eb;
--primary-700: #1d4ed8;
--primary-900: #1e3a8a;

/* セカンダリカラー */
--secondary-50: #f8fafc;
--secondary-100: #f1f5f9;
--secondary-500: #64748b;
--secondary-600: #475569;
--secondary-700: #334155;
--secondary-900: #0f172a;

/* ステータスカラー */
--success-500: #10b981;
--warning-500: #f59e0b;
--error-500: #ef4444;
--info-500: #06b6d4;

/* グレースケール */
--gray-50: #f9fafb;
--gray-100: #f3f4f6;
--gray-200: #e5e7eb;
--gray-300: #d1d5db;
--gray-400: #9ca3af;
--gray-500: #6b7280;
--gray-600: #4b5563;
--gray-700: #374151;
--gray-800: #1f2937;
--gray-900: #111827;
```

### 1-3. タイポグラフィ
```css
/* フォントファミリー */
--font-sans: 'Inter', 'Noto Sans JP', sans-serif;
--font-mono: 'JetBrains Mono', 'Consolas', monospace;

/* フォントサイズ */
--text-xs: 0.75rem;    /* 12px */
--text-sm: 0.875rem;   /* 14px */
--text-base: 1rem;     /* 16px */
--text-lg: 1.125rem;   /* 18px */
--text-xl: 1.25rem;    /* 20px */
--text-2xl: 1.5rem;    /* 24px */
--text-3xl: 1.875rem;  /* 30px */
--text-4xl: 2.25rem;   /* 36px */

/* フォントウェイト */
--font-normal: 400;
--font-medium: 500;
--font-semibold: 600;
--font-bold: 700;
```

### 1-4. スペーシング
```css
/* スペーシングスケール */
--space-1: 0.25rem;   /* 4px */
--space-2: 0.5rem;    /* 8px */
--space-3: 0.75rem;   /* 12px */
--space-4: 1rem;      /* 16px */
--space-5: 1.25rem;   /* 20px */
--space-6: 1.5rem;    /* 24px */
--space-8: 2rem;      /* 32px */
--space-10: 2.5rem;   /* 40px */
--space-12: 3rem;     /* 48px */
--space-16: 4rem;     /* 64px */
--space-20: 5rem;     /* 80px */
```

## 2. レイアウト設計

### 2-1. 全体レイアウト
```
┌─────────────────────────────────────────────────────────┐
│ Header (固定)                                           │
├─────────────────────────────────────────────────────────┤
│ Sidebar (固定) │ Main Content (可変)                    │
│                │                                       │
│                │ ┌─────────────────────────────────┐   │
│                │ │ Page Header                     │   │
│                │ ├─────────────────────────────────┤   │
│                │ │ Content Area                    │   │
│                │ │                                 │   │
│                │ │                                 │   │
│                │ │                                 │   │
│                │ └─────────────────────────────────┘   │
└─────────────────────────────────────────────────────────┘
```

### 2-2. ヘッダー設計
```typescript
interface HeaderProps {
  user: User;
  notifications: Notification[];
  onLogout: () => void;
}

// ヘッダーコンポーネント
const Header = ({ user, notifications, onLogout }: HeaderProps) => (
  <header className="bg-white border-b border-gray-200 px-6 py-4">
    <div className="flex items-center justify-between">
      {/* ロゴ・タイトル */}
      <div className="flex items-center space-x-4">
        <img src="/logo.png" alt="Logo" className="h-8 w-8" />
        <h1 className="text-xl font-semibold text-gray-900">
          在庫管理システム
        </h1>
      </div>
      
      {/* 右側メニュー */}
      <div className="flex items-center space-x-4">
        {/* 通知 */}
        <NotificationBell count={notifications.length} />
        
        {/* ユーザーメニュー */}
        <UserMenu user={user} onLogout={onLogout} />
      </div>
    </div>
  </header>
);
```

### 2-3. サイドバー設計（POS中心設計）
```typescript
interface SidebarProps {
  currentPath: string;
  onNavigate: (path: string) => void;
}

const Sidebar = ({ currentPath, onNavigate }: SidebarProps) => (
  <aside className="w-64 bg-gray-50 border-r border-gray-200 min-h-screen">
    <nav className="p-4 space-y-2">
      {/* メインメニュー */}
      <NavItem
        icon="home"
        label="ダッシュボード"
        path="/dashboard"
        isActive={currentPath === '/dashboard'}
        onClick={() => onNavigate('/dashboard')}
      />
      
      <NavItem
        icon="upload"
        label="ハンディデータ取込"
        path="/handy"
        isActive={currentPath.startsWith('/handy')}
        onClick={() => onNavigate('/handy')}
      />
      
      <NavItem
        icon="package"
        label="商品管理"
        path="/products"
        isActive={currentPath.startsWith('/products')}
        onClick={() => onNavigate('/products')}
      />
      
      <NavItem
        icon="shopping-cart"
        label="発注管理"
        path="/orders"
        isActive={currentPath.startsWith('/orders')}
        onClick={() => onNavigate('/orders')}
      />
      
      <NavItem
        icon="download"
        label="POS連携"
        path="/pos"
        isActive={currentPath.startsWith('/pos')}
        onClick={() => onNavigate('/pos')}
      />
      
      <NavItem
        icon="bar-chart"
        label="レポート"
        path="/reports"
        isActive={currentPath.startsWith('/reports')}
        onClick={() => onNavigate('/reports')}
      />
      
      {/* 管理者メニュー */}
      <div className="pt-4 border-t border-gray-200">
        <NavItem
          icon="users"
          label="ユーザー管理"
          path="/users"
          isActive={currentPath.startsWith('/users')}
          onClick={() => onNavigate('/users')}
        />
        
        <NavItem
          icon="settings"
          label="システム設定"
          path="/settings"
          isActive={currentPath.startsWith('/settings')}
          onClick={() => onNavigate('/settings')}
        />
      </div>
    </nav>
  </aside>
);
```

## 3. ページ設計

### 3-1. ダッシュボードページ（POS中心設計）
```typescript
const DashboardPage = () => (
  <div className="p-6 space-y-6">
    {/* ページヘッダー */}
    <div className="flex items-center justify-between">
      <h1 className="text-2xl font-bold text-gray-900">POS補完システム ダッシュボード</h1>
      <div className="flex space-x-3">
        <Button variant="outline" size="sm">
          <RefreshCw className="h-4 w-4 mr-2" />
          更新
        </Button>
        <Button size="sm">
          <Download className="h-4 w-4 mr-2" />
          POS CSV出力
        </Button>
      </div>
    </div>
    
    {/* 統計カード */}
    <div className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-4 gap-6">
      <StatCard
        title="総商品数"
        value="1,234"
        change="+12%"
        changeType="positive"
        icon="package"
      />
      <StatCard
        title="処理済み取込"
        value="95%"
        change="+2%"
        changeType="positive"
        icon="check-circle"
      />
      <StatCard
        title="エラー件数"
        value="5"
        change="-3"
        changeType="positive"
        icon="alert-triangle"
      />
      <StatCard
        title="POS出力履歴"
        value="23"
        change="+8%"
        changeType="positive"
        icon="download"
      />
    </div>
    
    {/* グラフエリア */}
    <div className="grid grid-cols-1 lg:grid-cols-2 gap-6">
      <Card>
        <CardHeader>
          <CardTitle>ハンディデータ処理状況</CardTitle>
        </CardHeader>
        <CardContent>
          <HandyProcessingChart data={handyProcessingData} />
        </CardContent>
      </Card>
      
      <Card>
        <CardHeader>
          <CardTitle>POS連携状況</CardTitle>
        </CardHeader>
        <CardContent>
          <PosIntegrationChart data={posIntegrationData} />
        </CardContent>
      </Card>
    </div>
    
    {/* 最近のアクティビティ */}
    <Card>
      <CardHeader>
        <CardTitle>最近のアクティビティ</CardTitle>
      </CardHeader>
      <CardContent>
        <ActivityList activities={recentActivities} />
      </CardContent>
    </Card>
  </div>
);
```

### 3-2. 商品管理ページ（BCPOS v10連携対応）
```typescript
const ProductsPage = () => (
  <div className="p-6 space-y-6">
    {/* ページヘッダー */}
    <div className="flex items-center justify-between">
      <h1 className="text-2xl font-bold text-gray-900">商品管理</h1>
      <div className="flex space-x-3">
        <Button variant="outline">
          <Upload className="h-4 w-4 mr-2" />
          CSV取込
        </Button>
        <Button>
          <Plus className="h-4 w-4 mr-2" />
          商品追加
        </Button>
      </div>
    </div>
    
    {/* フィルター・検索 */}
    <Card>
      <CardContent className="p-6">
        <div className="grid grid-cols-1 md:grid-cols-4 gap-4">
          <div>
            <Label htmlFor="search">検索</Label>
            <Input
              id="search"
              placeholder="商品名・コード・JANで検索"
              value={searchQuery}
              onChange={(e) => setSearchQuery(e.target.value)}
            />
          </div>
          <div>
            <Label htmlFor="department">部門コード</Label>
            <Select value={departmentFilter} onValueChange={setDepartmentFilter}>
              <SelectTrigger>
                <SelectValue placeholder="部門を選択" />
              </SelectTrigger>
              <SelectContent>
                <SelectItem value="all">すべて</SelectItem>
                <SelectItem value="0101">食品</SelectItem>
                <SelectItem value="0102">飲料</SelectItem>
                <SelectItem value="0103">日用品</SelectItem>
              </SelectContent>
            </Select>
          </div>
          <div>
            <Label htmlFor="supplier">仕入先</Label>
            <Select value={supplierFilter} onValueChange={setSupplierFilter}>
              <SelectTrigger>
                <SelectValue placeholder="仕入先を選択" />
              </SelectTrigger>
              <SelectContent>
                <SelectItem value="all">すべて</SelectItem>
                {suppliers.map(supplier => (
                  <SelectItem key={supplier.id} value={supplier.id}>
                    {supplier.name}
                  </SelectItem>
                ))}
              </SelectContent>
            </Select>
          </div>
          <div className="flex items-end">
            <Button variant="outline" className="w-full">
              <Filter className="h-4 w-4 mr-2" />
              フィルター
            </Button>
          </div>
        </div>
      </CardContent>
    </Card>
    
    {/* 商品テーブル */}
    <Card>
      <CardContent className="p-0">
        <DataTable
          columns={productColumns}
          data={products}
          pagination
          sorting
          filtering
        />
      </CardContent>
    </Card>
  </div>
);
```

### 3-2-1. 商品マスタCSV取込ページ
```typescript
const ProductImportPage = () => (
  <div className="p-6 space-y-6">
    {/* ページヘッダー */}
    <div className="flex items-center justify-between">
      <h1 className="text-2xl font-bold text-gray-900">商品マスタCSV取込</h1>
      <Button variant="outline" onClick={() => navigate('/products')}>
        <ArrowLeft className="h-4 w-4 mr-2" />
        商品管理に戻る
      </Button>
    </div>
    
    {/* 取込状況サマリー */}
    <div className="grid grid-cols-1 md:grid-cols-4 gap-6">
      <Card>
        <CardContent className="p-6">
          <div className="flex items-center">
            <div className="p-2 bg-blue-100 rounded-lg">
              <Upload className="h-6 w-6 text-blue-600" />
            </div>
            <div className="ml-4">
              <p className="text-sm font-medium text-gray-600">総取込件数</p>
              <p className="text-2xl font-bold text-gray-900">1,234</p>
            </div>
          </div>
        </CardContent>
      </Card>
      
      <Card>
        <CardContent className="p-6">
          <div className="flex items-center">
            <div className="p-2 bg-green-100 rounded-lg">
              <CheckCircle className="h-6 w-6 text-green-600" />
            </div>
            <div className="ml-4">
              <p className="text-sm font-medium text-gray-600">処理完了</p>
              <p className="text-2xl font-bold text-gray-900">1,180</p>
            </div>
          </div>
        </CardContent>
      </Card>
      
      <Card>
        <CardContent className="p-6">
          <div className="flex items-center">
            <div className="p-2 bg-yellow-100 rounded-lg">
              <AlertTriangle className="h-6 w-6 text-yellow-600" />
            </div>
            <div className="ml-4">
              <p className="text-sm font-medium text-gray-600">エラー</p>
              <p className="text-2xl font-bold text-gray-900">5</p>
            </div>
          </div>
        </CardContent>
      </Card>
      
      <Card>
        <CardContent className="p-6">
          <div className="flex items-center">
            <div className="p-2 bg-red-100 rounded-lg">
              <XCircle className="h-6 w-6 text-red-600" />
            </div>
            <div className="ml-4">
              <p className="text-sm font-medium text-gray-600">スキップ</p>
              <p className="text-2xl font-bold text-gray-900">49</p>
            </div>
          </div>
        </CardContent>
      </Card>
    </div>
    
    {/* CSVファイルアップロードエリア */}
    <Card>
      <CardHeader>
        <CardTitle>BCPOS v10商品マスタCSV取込</CardTitle>
        <CardDescription>
          BCPOS v10から出力した商品マスタCSVファイルをアップロードしてください
        </CardDescription>
      </CardHeader>
      <CardContent>
        <ProductCsvUploader
          onUpload={handleCsvUpload}
          onPreview={handlePreview}
        />
      </CardContent>
    </Card>
    
    {/* 取込履歴一覧 */}
    <Card>
      <CardHeader>
        <CardTitle>取込履歴一覧</CardTitle>
        <CardDescription>
          商品マスタCSV取込の履歴とステータスを表示します
        </CardDescription>
      </CardHeader>
      <CardContent className="p-0">
        <DataTable
          columns={productImportColumns}
          data={productImports}
          pagination
          sorting
          filtering
        />
      </CardContent>
    </Card>
  </div>
);
```

### 3-3. ハンディデータ取込ページ
```typescript
const HandyDataPage = () => (
  <div className="p-6 space-y-6">
    {/* ページヘッダー */}
    <div className="flex items-center justify-between">
      <h1 className="text-2xl font-bold text-gray-900">ハンディデータ取込</h1>
      <div className="flex space-x-3">
        <Button variant="outline">
          <Download className="h-4 w-4 mr-2" />
          POS CSV出力
        </Button>
        <Button>
          <Upload className="h-4 w-4 mr-2" />
          ファイル取込
        </Button>
      </div>
    </div>
    
    {/* 処理状況サマリー */}
    <div className="grid grid-cols-1 md:grid-cols-4 gap-6">
      <Card>
        <CardContent className="p-6">
          <div className="flex items-center">
            <div className="p-2 bg-blue-100 rounded-lg">
              <Upload className="h-6 w-6 text-blue-600" />
            </div>
            <div className="ml-4">
              <p className="text-sm font-medium text-gray-600">取込済み</p>
              <p className="text-2xl font-bold text-gray-900">95%</p>
            </div>
          </div>
        </CardContent>
      </Card>
      
      <Card>
        <CardContent className="p-6">
          <div className="flex items-center">
            <div className="p-2 bg-green-100 rounded-lg">
              <CheckCircle className="h-6 w-6 text-green-600" />
            </div>
            <div className="ml-4">
              <p className="text-sm font-medium text-gray-600">処理完了</p>
              <p className="text-2xl font-bold text-gray-900">1,180</p>
            </div>
          </div>
        </CardContent>
      </Card>
      
      <Card>
        <CardContent className="p-6">
          <div className="flex items-center">
            <div className="p-2 bg-yellow-100 rounded-lg">
              <AlertTriangle className="h-6 w-6 text-yellow-600" />
            </div>
            <div className="ml-4">
              <p className="text-sm font-medium text-gray-600">エラー</p>
              <p className="text-2xl font-bold text-gray-900">5</p>
            </div>
          </div>
        </CardContent>
      </Card>
      
      <Card>
        <CardContent className="p-6">
          <div className="flex items-center">
            <div className="p-2 bg-red-100 rounded-lg">
              <XCircle className="h-6 w-6 text-red-600" />
            </div>
            <div className="ml-4">
              <p className="text-sm font-medium text-gray-600">未突合</p>
              <p className="text-2xl font-bold text-gray-900">12</p>
            </div>
          </div>
        </CardContent>
      </Card>
    </div>
    
    {/* ファイルアップロードエリア */}
    <Card>
      <CardHeader>
        <CardTitle>ハンディDATファイル取込</CardTitle>
        <CardDescription>
          53桁固定長のハンディDATファイルをアップロードしてください
        </CardDescription>
      </CardHeader>
      <CardContent>
        <HandyDataUploader
          onUpload={handleFileUpload}
          onPreview={handlePreview}
        />
      </CardContent>
    </Card>
    
    {/* 処理結果一覧 */}
    <Card>
      <CardHeader>
        <CardTitle>処理結果一覧</CardTitle>
        <CardDescription>
          ハンディデータの処理結果と換算結果を表示します
        </CardDescription>
      </CardHeader>
      <CardContent className="p-0">
        <DataTable
          columns={handyDataColumns}
          data={handyDataResults}
          pagination
          sorting
          filtering
        />
      </CardContent>
    </Card>
  </div>
);
```

### 3-4. POS連携ページ
```typescript
const PosIntegrationPage = () => (
  <div className="p-6 space-y-6">
    {/* ページヘッダー */}
    <div className="flex items-center justify-between">
      <h1 className="text-2xl font-bold text-gray-900">POS連携</h1>
      <div className="flex space-x-3">
        <Button variant="outline">
          <Settings className="h-4 w-4 mr-2" />
          プロファイル設定
        </Button>
        <Button>
          <Download className="h-4 w-4 mr-2" />
          CSV出力
        </Button>
      </div>
    </div>
    
    {/* 出力状況サマリー */}
    <div className="grid grid-cols-1 md:grid-cols-4 gap-6">
      <Card>
        <CardContent className="p-6">
          <div className="flex items-center">
            <div className="p-2 bg-blue-100 rounded-lg">
              <Download className="h-6 w-6 text-blue-600" />
            </div>
            <div className="ml-4">
              <p className="text-sm font-medium text-gray-600">棚卸CSV</p>
              <p className="text-2xl font-bold text-gray-900">23</p>
            </div>
          </div>
        </CardContent>
      </Card>
      
      <Card>
        <CardContent className="p-6">
          <div className="flex items-center">
            <div className="p-2 bg-green-100 rounded-lg">
              <CheckCircle className="h-6 w-6 text-green-600" />
            </div>
            <div className="ml-4">
              <p className="text-sm font-medium text-gray-600">仕入CSV</p>
              <p className="text-2xl font-bold text-gray-900">15</p>
            </div>
          </div>
        </CardContent>
      </Card>
      
      <Card>
        <CardContent className="p-6">
          <div className="flex items-center">
            <div className="p-2 bg-yellow-100 rounded-lg">
              <Clock className="h-6 w-6 text-yellow-600" />
            </div>
            <div className="ml-4">
              <p className="text-sm font-medium text-gray-600">処理中</p>
              <p className="text-2xl font-bold text-gray-900">3</p>
            </div>
          </div>
        </CardContent>
      </Card>
      
      <Card>
        <CardContent className="p-6">
          <div className="flex items-center">
            <div className="p-2 bg-red-100 rounded-lg">
              <XCircle className="h-6 w-6 text-red-600" />
            </div>
            <div className="ml-4">
              <p className="text-sm font-medium text-gray-600">エラー</p>
              <p className="text-2xl font-bold text-gray-900">1</p>
            </div>
          </div>
        </CardContent>
      </Card>
    </div>
    
    {/* POS CSV出力エリア */}
    <div className="grid grid-cols-1 lg:grid-cols-2 gap-6">
      <Card>
        <CardHeader>
          <CardTitle>棚卸CSV出力</CardTitle>
          <CardDescription>
            ハンディデータからPOS棚卸CSVを生成します
          </CardDescription>
        </CardHeader>
        <CardContent>
          <PosCsvExporter
            type="inventory"
            onExport={handleInventoryCsvExport}
          />
        </CardContent>
      </Card>
      
      <Card>
        <CardHeader>
          <CardTitle>仕入CSV出力</CardTitle>
          <CardDescription>
            発注データからPOS仕入CSVを生成します
          </CardDescription>
        </CardHeader>
        <CardContent>
          <PosCsvExporter
            type="purchase"
            onExport={handlePurchaseCsvExport}
          />
        </CardContent>
      </Card>
    </div>
    
    {/* 出力履歴一覧 */}
    <Card>
      <CardHeader>
        <CardTitle>出力履歴一覧</CardTitle>
        <CardDescription>
          POS CSV出力の履歴とステータスを表示します
        </CardDescription>
      </CardHeader>
      <CardContent className="p-0">
        <DataTable
          columns={posExportColumns}
          data={posExportHistory}
          pagination
          sorting
          filtering
        />
      </CardContent>
    </Card>
  </div>
);
```

### 3-5. 発注管理ページ（POS連携対応）
```typescript
const OrdersPage = () => (
  <div className="p-6 space-y-6">
    {/* ページヘッダー */}
    <div className="flex items-center justify-between">
      <h1 className="text-2xl font-bold text-gray-900">発注管理</h1>
      <div className="flex space-x-3">
        <Button variant="outline">
          <Download className="h-4 w-4 mr-2" />
          POS仕入CSV出力
        </Button>
        <Button>
          <Plus className="h-4 w-4 mr-2" />
          新規発注
        </Button>
      </div>
    </div>
    
    {/* 発注ステータス */}
    <div className="grid grid-cols-1 md:grid-cols-5 gap-4">
      <StatusCard
        title="下書き"
        count={5}
        color="gray"
        icon="edit"
      />
      <StatusCard
        title="発注済み"
        count={12}
        color="blue"
        icon="send"
      />
      <StatusCard
        title="確認済み"
        count={8}
        color="green"
        icon="check"
      />
      <StatusCard
        title="配送中"
        count={3}
        color="yellow"
        icon="truck"
      />
      <StatusCard
        title="完了"
        count={25}
        color="purple"
        icon="check-circle"
      />
    </div>
    
    {/* 発注一覧 */}
    <Card>
      <CardHeader>
        <CardTitle>発注一覧</CardTitle>
        <CardDescription>
          発注書の作成・管理・追跡を行います
        </CardDescription>
      </CardHeader>
      <CardContent className="p-0">
        <DataTable
          columns={orderColumns}
          data={orders}
          pagination
          sorting
          filtering
        />
      </CardContent>
    </Card>
  </div>
);
```

## 4. コンポーネント設計

### 4-1. 共通コンポーネント

#### 4-1-1. ボタンコンポーネント
```typescript
interface ButtonProps {
  variant?: 'primary' | 'secondary' | 'outline' | 'ghost' | 'destructive';
  size?: 'sm' | 'md' | 'lg';
  disabled?: boolean;
  loading?: boolean;
  children: React.ReactNode;
  onClick?: () => void;
}

const Button = ({ 
  variant = 'primary', 
  size = 'md', 
  disabled = false, 
  loading = false,
  children, 
  onClick 
}: ButtonProps) => {
  const baseClasses = "inline-flex items-center justify-center rounded-md font-medium transition-colors focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-ring focus-visible:ring-offset-2 disabled:opacity-50 disabled:pointer-events-none";
  
  const variantClasses = {
    primary: "bg-primary text-primary-foreground hover:bg-primary/90",
    secondary: "bg-secondary text-secondary-foreground hover:bg-secondary/80",
    outline: "border border-input hover:bg-accent hover:text-accent-foreground",
    ghost: "hover:bg-accent hover:text-accent-foreground",
    destructive: "bg-destructive text-destructive-foreground hover:bg-destructive/90"
  };
  
  const sizeClasses = {
    sm: "h-9 px-3 text-sm",
    md: "h-10 px-4 py-2",
    lg: "h-11 px-8 rounded-md"
  };
  
  return (
    <button
      className={`${baseClasses} ${variantClasses[variant]} ${sizeClasses[size]}`}
      disabled={disabled || loading}
      onClick={onClick}
    >
      {loading && <Loader2 className="mr-2 h-4 w-4 animate-spin" />}
      {children}
    </button>
  );
};
```

#### 4-1-2. カードコンポーネント
```typescript
interface CardProps {
  children: React.ReactNode;
  className?: string;
}

const Card = ({ children, className = "" }: CardProps) => (
  <div className={`rounded-lg border bg-card text-card-foreground shadow-sm ${className}`}>
    {children}
  </div>
);

const CardHeader = ({ children, className = "" }: CardProps) => (
  <div className={`flex flex-col space-y-1.5 p-6 ${className}`}>
    {children}
  </div>
);

const CardTitle = ({ children, className = "" }: CardProps) => (
  <h3 className={`text-2xl font-semibold leading-none tracking-tight ${className}`}>
    {children}
  </h3>
);

const CardDescription = ({ children, className = "" }: CardProps) => (
  <p className={`text-sm text-muted-foreground ${className}`}>
    {children}
  </p>
);

const CardContent = ({ children, className = "" }: CardProps) => (
  <div className={`p-6 pt-0 ${className}`}>
    {children}
  </div>
);
```

#### 4-1-3. データテーブルコンポーネント
```typescript
interface DataTableProps<T> {
  columns: ColumnDef<T>[];
  data: T[];
  pagination?: boolean;
  sorting?: boolean;
  filtering?: boolean;
  pageSize?: number;
}

const DataTable = <T,>({ 
  columns, 
  data, 
  pagination = true, 
  sorting = true, 
  filtering = false,
  pageSize = 20 
}: DataTableProps<T>) => {
  const [sorting, setSorting] = useState<SortingState>([]);
  const [columnFilters, setColumnFilters] = useState<ColumnFiltersState>([]);
  const [pagination, setPagination] = useState<PaginationState>({
    pageIndex: 0,
    pageSize: pageSize,
  });
  
  const table = useReactTable({
    data,
    columns,
    onSortingChange: setSorting,
    onColumnFiltersChange: setColumnFilters,
    getCoreRowModel: getCoreRowModel(),
    getPaginationRowModel: getPaginationRowModel(),
    getSortedRowModel: getSortedRowModel(),
    getFilteredRowModel: getFilteredRowModel(),
    state: {
      sorting,
      columnFilters,
      pagination,
    },
  });
  
  return (
    <div className="w-full">
      <div className="rounded-md border">
        <Table>
          <TableHeader>
            {table.getHeaderGroups().map((headerGroup) => (
              <TableRow key={headerGroup.id}>
                {headerGroup.headers.map((header) => (
                  <TableHead key={header.id}>
                    {header.isPlaceholder
                      ? null
                      : flexRender(
                          header.column.columnDef.header,
                          header.getContext()
                        )}
                  </TableHead>
                ))}
              </TableRow>
            ))}
          </TableHeader>
          <TableBody>
            {table.getRowModel().rows?.length ? (
              table.getRowModel().rows.map((row) => (
                <TableRow
                  key={row.id}
                  data-state={row.getIsSelected() && "selected"}
                >
                  {row.getVisibleCells().map((cell) => (
                    <TableCell key={cell.id}>
                      {flexRender(
                        cell.column.columnDef.cell,
                        cell.getContext()
                      )}
                    </TableCell>
                  ))}
                </TableRow>
              ))
            ) : (
              <TableRow>
                <TableCell
                  colSpan={columns.length}
                  className="h-24 text-center"
                >
                  データがありません
                </TableCell>
              </TableRow>
            )}
          </TableBody>
        </Table>
      </div>
      
      {pagination && (
        <div className="flex items-center justify-end space-x-2 py-4">
          <div className="flex-1 text-sm text-muted-foreground">
            {table.getFilteredSelectedRowModel().rows.length} of{" "}
            {table.getFilteredRowModel().rows.length} row(s) selected.
          </div>
          <div className="space-x-2">
            <Button
              variant="outline"
              size="sm"
              onClick={() => table.previousPage()}
              disabled={!table.getCanPreviousPage()}
            >
              前へ
            </Button>
            <Button
              variant="outline"
              size="sm"
              onClick={() => table.nextPage()}
              disabled={!table.getCanNextPage()}
            >
              次へ
            </Button>
          </div>
        </div>
      )}
    </div>
  );
};
```

### 4-2. 専用コンポーネント

#### 4-2-1. 商品マスタCSVアップローダー
```typescript
interface ProductCsvUploaderProps {
  onUpload: (file: File) => Promise<UploadResult>;
  onPreview: (data: ProductImportData[]) => void;
}

const ProductCsvUploader = ({ onUpload, onPreview }: ProductCsvUploaderProps) => {
  const [file, setFile] = useState<File | null>(null);
  const [uploading, setUploading] = useState(false);
  const [previewData, setPreviewData] = useState<ProductImportData[]>([]);
  
  const handleFileSelect = (selectedFile: File) => {
    setFile(selectedFile);
    // CSVファイル解析
    parseProductCsv(selectedFile).then(setPreviewData);
  };
  
  const handleUpload = async () => {
    if (!file) return;
    
    setUploading(true);
    try {
      const result = await onUpload(file);
      if (result.success) {
        onPreview(result.data);
      }
    } catch (error) {
      console.error('Upload failed:', error);
    } finally {
      setUploading(false);
    }
  };
  
  return (
    <Card>
      <CardHeader>
        <CardTitle>BCPOS v10商品マスタCSV取込</CardTitle>
        <CardDescription>
          BCPOS v10から出力した商品マスタCSVファイルをアップロードしてください
        </CardDescription>
      </CardHeader>
      <CardContent className="space-y-4">
        <div className="border-2 border-dashed border-gray-300 rounded-lg p-6">
          <div className="text-center">
            <Upload className="mx-auto h-12 w-12 text-gray-400" />
            <div className="mt-4">
              <label htmlFor="csv-upload" className="cursor-pointer">
                <span className="mt-2 block text-sm font-medium text-gray-900">
                  CSVファイルを選択
                </span>
                <input
                  id="csv-upload"
                  name="csv-upload"
                  type="file"
                  accept=".csv"
                  className="sr-only"
                  onChange={(e) => e.target.files?.[0] && handleFileSelect(e.target.files[0])}
                />
              </label>
              <p className="mt-1 text-xs text-gray-500">
                CSV ファイルのみ（Shift_JIS/CRLF形式）
              </p>
            </div>
          </div>
        </div>
        
        {file && (
          <div className="flex items-center justify-between p-4 bg-gray-50 rounded-lg">
            <div className="flex items-center">
              <FileText className="h-5 w-5 text-gray-400 mr-2" />
              <span className="text-sm font-medium text-gray-900">
                {file.name}
              </span>
              <span className="text-sm text-gray-500 ml-2">
                ({(file.size / 1024).toFixed(1)} KB)
              </span>
            </div>
            <Button
              onClick={handleUpload}
              disabled={uploading}
              size="sm"
            >
              {uploading ? (
                <>
                  <Loader2 className="h-4 w-4 mr-2 animate-spin" />
                  アップロード中...
                </>
              ) : (
                <>
                  <Upload className="h-4 w-4 mr-2" />
                  アップロード
                </>
              )}
            </Button>
          </div>
        )}
        
        {previewData.length > 0 && (
          <div className="space-y-4">
            <div className="flex items-center justify-between">
              <h3 className="text-lg font-medium">プレビュー</h3>
              <Badge variant="outline">
                {previewData.length} 件
              </Badge>
            </div>
            <div className="max-h-64 overflow-auto">
              <Table>
                <TableHeader>
                  <TableRow>
                    <TableHead>商品コード</TableHead>
                    <TableHead>JANコード</TableHead>
                    <TableHead>商品名</TableHead>
                    <TableHead>入数</TableHead>
                    <TableHead>部門コード</TableHead>
                    <TableHead>原価</TableHead>
                    <TableHead>発注点</TableHead>
                    <TableHead>仕入先コード</TableHead>
                    <TableHead>ステータス</TableHead>
                  </TableRow>
                </TableHeader>
                <TableBody>
                  {previewData.map((item, index) => (
                    <TableRow key={index}>
                      <TableCell>{item.product_code}</TableCell>
                      <TableCell>{item.jan_code}</TableCell>
                      <TableCell>{item.product_name}</TableCell>
                      <TableCell>{item.case_quantity}</TableCell>
                      <TableCell>{item.department_code}</TableCell>
                      <TableCell>{item.purchase_price}</TableCell>
                      <TableCell>{item.reorder_point}</TableCell>
                      <TableCell>{item.supplier_code}</TableCell>
                      <TableCell>
                        <Badge 
                          variant={item.status === 'processed' ? 'default' : 'destructive'}
                        >
                          {item.status === 'processed' ? 'OK' : 'エラー'}
                        </Badge>
                      </TableCell>
                    </TableRow>
                  ))}
                </TableBody>
              </Table>
            </div>
          </div>
        )}
      </CardContent>
    </Card>
  );
};
```

#### 4-2-2. ハンディデータアップローダー
```typescript
interface HandyDataUploaderProps {
  onUpload: (file: File) => Promise<UploadResult>;
  onPreview: (data: HandyData[]) => void;
}

const HandyDataUploader = ({ onUpload, onPreview }: HandyDataUploaderProps) => {
  const [file, setFile] = useState<File | null>(null);
  const [uploading, setUploading] = useState(false);
  const [previewData, setPreviewData] = useState<HandyData[]>([]);
  
  const handleFileSelect = (selectedFile: File) => {
    setFile(selectedFile);
    // ファイル解析
    parseHandyData(selectedFile).then(setPreviewData);
  };
  
  const handleUpload = async () => {
    if (!file) return;
    
    setUploading(true);
    try {
      const result = await onUpload(file);
      if (result.success) {
        onPreview(result.data);
      }
    } catch (error) {
      console.error('Upload failed:', error);
    } finally {
      setUploading(false);
    }
  };
  
  return (
    <Card>
      <CardHeader>
        <CardTitle>ハンディデータ取込</CardTitle>
        <CardDescription>
          53桁固定長のハンディDATファイルをアップロードしてください
        </CardDescription>
      </CardHeader>
      <CardContent className="space-y-4">
        <div className="border-2 border-dashed border-gray-300 rounded-lg p-6">
          <div className="text-center">
            <Upload className="mx-auto h-12 w-12 text-gray-400" />
            <div className="mt-4">
              <label htmlFor="file-upload" className="cursor-pointer">
                <span className="mt-2 block text-sm font-medium text-gray-900">
                  ファイルを選択
                </span>
                <input
                  id="file-upload"
                  name="file-upload"
                  type="file"
                  accept=".dat,.txt"
                  className="sr-only"
                  onChange={(e) => e.target.files?.[0] && handleFileSelect(e.target.files[0])}
                />
              </label>
              <p className="mt-1 text-xs text-gray-500">
                DAT, TXT ファイルのみ
              </p>
            </div>
          </div>
        </div>
        
        {file && (
          <div className="flex items-center justify-between p-4 bg-gray-50 rounded-lg">
            <div className="flex items-center">
              <FileText className="h-5 w-5 text-gray-400 mr-2" />
              <span className="text-sm font-medium text-gray-900">
                {file.name}
              </span>
              <span className="text-sm text-gray-500 ml-2">
                ({(file.size / 1024).toFixed(1)} KB)
              </span>
            </div>
            <Button
              onClick={handleUpload}
              disabled={uploading}
              size="sm"
            >
              {uploading ? (
                <>
                  <Loader2 className="h-4 w-4 mr-2 animate-spin" />
                  アップロード中...
                </>
              ) : (
                <>
                  <Upload className="h-4 w-4 mr-2" />
                  アップロード
                </>
              )}
            </Button>
          </div>
        )}
        
        {previewData.length > 0 && (
          <div className="space-y-4">
            <div className="flex items-center justify-between">
              <h3 className="text-lg font-medium">プレビュー</h3>
              <Badge variant="outline">
                {previewData.length} 件
              </Badge>
            </div>
            <div className="max-h-64 overflow-auto">
              <Table>
                <TableHeader>
                  <TableRow>
                    <TableHead>商品コード</TableHead>
                    <TableHead>商品名</TableHead>
                    <TableHead>数量</TableHead>
                    <TableHead>店舗コード</TableHead>
                    <TableHead>取込日時</TableHead>
                  </TableRow>
                </TableHeader>
                <TableBody>
                  {previewData.map((item, index) => (
                    <TableRow key={index}>
                      <TableCell>{item.productCode}</TableCell>
                      <TableCell>{item.productName}</TableCell>
                      <TableCell>{item.quantity}</TableCell>
                      <TableCell>{item.storeCode}</TableCell>
                      <TableCell>{item.countedAt}</TableCell>
                    </TableRow>
                  ))}
                </TableBody>
              </Table>
            </div>
          </div>
        )}
      </CardContent>
    </Card>
  );
};
```

#### 4-2-2. 発注提案コンポーネント
```typescript
interface ReorderSuggestionProps {
  suggestions: ReorderSuggestion[];
  onConfirm: (suggestions: ReorderSuggestion[]) => void;
}

const ReorderSuggestion = ({ suggestions, onConfirm }: ReorderSuggestionProps) => {
  const [selectedItems, setSelectedItems] = useState<Set<string>>(new Set());
  const [quantities, setQuantities] = useState<Record<string, number>>({});
  
  const handleQuantityChange = (productId: string, quantity: number) => {
    setQuantities(prev => ({ ...prev, [productId]: quantity }));
  };
  
  const handleSelectAll = () => {
    if (selectedItems.size === suggestions.length) {
      setSelectedItems(new Set());
    } else {
      setSelectedItems(new Set(suggestions.map(s => s.productId)));
    }
  };
  
  const handleConfirm = () => {
    const selectedSuggestions = suggestions
      .filter(s => selectedItems.has(s.productId))
      .map(s => ({
        ...s,
        quantity: quantities[s.productId] || s.suggestedQuantity
      }));
    onConfirm(selectedSuggestions);
  };
  
  return (
    <Card>
      <CardHeader>
        <CardTitle>発注提案</CardTitle>
        <CardDescription>
          発注点を下回った商品の提案です。必要に応じて数量を調整してください。
        </CardDescription>
      </CardHeader>
      <CardContent>
        <div className="space-y-4">
          <div className="flex items-center justify-between">
            <div className="flex items-center space-x-2">
              <Checkbox
                checked={selectedItems.size === suggestions.length}
                onCheckedChange={handleSelectAll}
              />
              <Label>すべて選択</Label>
            </div>
            <Button onClick={handleConfirm} disabled={selectedItems.size === 0}>
              選択した商品を発注
            </Button>
          </div>
          
          <div className="space-y-2">
            {suggestions.map((suggestion) => (
              <div
                key={suggestion.productId}
                className={`p-4 border rounded-lg ${
                  selectedItems.has(suggestion.productId)
                    ? 'border-primary bg-primary/5'
                    : 'border-gray-200'
                }`}
              >
                <div className="flex items-center space-x-4">
                  <Checkbox
                    checked={selectedItems.has(suggestion.productId)}
                    onCheckedChange={(checked) => {
                      if (checked) {
                        setSelectedItems(prev => new Set([...prev, suggestion.productId]));
                      } else {
                        setSelectedItems(prev => {
                          const newSet = new Set(prev);
                          newSet.delete(suggestion.productId);
                          return newSet;
                        });
                      }
                    }}
                  />
                  
                  <div className="flex-1">
                    <div className="flex items-center justify-between">
                      <div>
                        <h4 className="font-medium">{suggestion.productName}</h4>
                        <p className="text-sm text-gray-500">
                          {suggestion.productCode} | {suggestion.supplierName}
                        </p>
                      </div>
                      <div className="text-right">
                        <p className="text-sm text-gray-500">
                          現在在庫: {suggestion.currentQuantity}
                        </p>
                        <p className="text-sm text-gray-500">
                          発注点: {suggestion.reorderPoint}
                        </p>
                      </div>
                    </div>
                  </div>
                  
                  <div className="flex items-center space-x-2">
                    <Label htmlFor={`quantity-${suggestion.productId}`}>
                      数量:
                    </Label>
                    <Input
                      id={`quantity-${suggestion.productId}`}
                      type="number"
                      min="1"
                      value={quantities[suggestion.productId] || suggestion.suggestedQuantity}
                      onChange={(e) => handleQuantityChange(
                        suggestion.productId, 
                        parseInt(e.target.value) || 0
                      )}
                      className="w-20"
                    />
                    <span className="text-sm text-gray-500">
                      × ¥{suggestion.unitPrice.toLocaleString()}
                    </span>
                  </div>
                </div>
              </div>
            ))}
          </div>
        </div>
      </CardContent>
    </Card>
  );
};
```

## 5. レスポンシブデザイン

### 5-1. ブレークポイント
```css
/* ブレークポイント定義 */
--breakpoint-sm: 640px;   /* スマートフォン */
--breakpoint-md: 768px;   /* タブレット */
--breakpoint-lg: 1024px;  /* デスクトップ */
--breakpoint-xl: 1280px;  /* 大画面デスクトップ */
--breakpoint-2xl: 1536px; /* 超大画面 */
```

### 5-2. モバイル対応
```typescript
// モバイル用サイドバー
const MobileSidebar = () => {
  const [isOpen, setIsOpen] = useState(false);
  
  return (
    <>
      {/* ハンバーガーメニュー */}
      <Button
        variant="ghost"
        size="sm"
        className="md:hidden"
        onClick={() => setIsOpen(true)}
      >
        <Menu className="h-5 w-5" />
      </Button>
      
      {/* サイドバーオーバーレイ */}
      {isOpen && (
        <div className="fixed inset-0 z-50 md:hidden">
          <div className="fixed inset-0 bg-black/50" onClick={() => setIsOpen(false)} />
          <div className="fixed left-0 top-0 h-full w-64 bg-white">
            <Sidebar onNavigate={() => setIsOpen(false)} />
          </div>
        </div>
      )}
    </>
  );
};
```

## 6. アクセシビリティ

### 6-1. キーボードナビゲーション
```typescript
// キーボードショートカット
const useKeyboardShortcuts = () => {
  useEffect(() => {
    const handleKeyDown = (e: KeyboardEvent) => {
      // Ctrl/Cmd + K: 検索
      if ((e.ctrlKey || e.metaKey) && e.key === 'k') {
        e.preventDefault();
        // 検索フォーカス
      }
      
      // Ctrl/Cmd + N: 新規作成
      if ((e.ctrlKey || e.metaKey) && e.key === 'n') {
        e.preventDefault();
        // 新規作成
      }
    };
    
    document.addEventListener('keydown', handleKeyDown);
    return () => document.removeEventListener('keydown', handleKeyDown);
  }, []);
};
```

### 6-2. スクリーンリーダー対応
```typescript
// アクセシブルなテーブル
const AccessibleTable = ({ data, columns }: TableProps) => (
  <Table role="table" aria-label="商品一覧">
    <TableHeader>
      <TableRow>
        {columns.map((column) => (
          <TableHead
            key={column.id}
            scope="col"
            aria-sort={column.sortDirection || 'none'}
          >
            {column.header}
          </TableHead>
        ))}
      </TableRow>
    </TableHeader>
    <TableBody>
      {data.map((row, index) => (
        <TableRow key={row.id} aria-rowindex={index + 2}>
          {columns.map((column) => (
            <TableCell key={column.id}>
              {column.cell(row)}
            </TableCell>
          ))}
        </TableRow>
      ))}
    </TableBody>
  </Table>
);
```

---

このUI/UX設計を基に、MCPサーバーを活用した在庫管理システムの実装を進めます。

# バリデーションルール設計書（BCPOS v10連携対応）

## 1. 概要

### 1-1. 目的
BCPOS v10商品マスタCSV取込時のデータ検証ルールを定義し、データ品質を保証する。

### 1-2. 基本方針
- **厳密性**: データ整合性を最優先
- **柔軟性**: 運用に応じた調整可能
- **透明性**: エラー内容を明確に表示
- **効率性**: バッチ処理での高速検証

## 2. 商品マスタCSV取込バリデーション

### 2-1. ファイル形式バリデーション
```typescript
interface FileValidationRules {
  // ファイル形式
  allowedExtensions: string[]; // ['.csv']
  maxFileSize: number; // 10MB
  encoding: string; // 'shift_jis'
  lineEnding: string; // '\r\n' (CRLF)
  
  // ヘッダー検証
  requiredHeaders: string[];
  headerOrder: string[];
  
  // 行数制限
  maxRows: number; // 100,000
  minRows: number; // 1
}
```

### 2-2. 列レベルバリデーション

#### 2-2-1. 商品コード
```typescript
const productCodeValidation = {
  required: true,
  maxLength: 20,
  pattern: /^[A-Za-z0-9_-]+$/,
  unique: true,
  errorMessages: {
    required: "商品コードは必須です",
    maxLength: "商品コードは20文字以内で入力してください",
    pattern: "商品コードは英数字、ハイフン、アンダースコアのみ使用できます",
    unique: "商品コードが重複しています"
  }
};
```

#### 2-2-2. JANコード
```typescript
const janCodeValidation = {
  required: false,
  pattern: /^\d{13}$/,
  checkDigit: true, // JANコードのチェックディジット検証
  errorMessages: {
    pattern: "JANコードは13桁の数字で入力してください",
    checkDigit: "JANコードのチェックディジットが正しくありません"
  }
};

// JANコードチェックディジット計算
function validateJANCheckDigit(jan: string): boolean {
  if (jan.length !== 13) return false;
  
  const digits = jan.split('').map(Number);
  const checkDigit = digits[12];
  
  let sum = 0;
  for (let i = 0; i < 12; i++) {
    sum += digits[i] * (i % 2 === 0 ? 1 : 3);
  }
  
  const calculatedCheckDigit = (10 - (sum % 10)) % 10;
  return checkDigit === calculatedCheckDigit;
}
```

#### 2-2-3. 商品名
```typescript
const productNameValidation = {
  required: true,
  maxLength: 255,
  minLength: 1,
  errorMessages: {
    required: "商品名は必須です",
    maxLength: "商品名は255文字以内で入力してください",
    minLength: "商品名は1文字以上で入力してください"
  }
};
```

#### 2-2-4. 入数
```typescript
const caseQuantityValidation = {
  required: false,
  type: 'integer',
  min: 1,
  max: 9999,
  allowZero: false,
  allowEmpty: true, // 空の場合はNULL
  errorMessages: {
    type: "入数は整数で入力してください",
    min: "入数は1以上で入力してください",
    max: "入数は9999以下で入力してください",
    allowZero: "入数は0以外で入力してください"
  }
};
```

#### 2-2-5. 部門コード
```typescript
const departmentCodeValidation = {
  required: false,
  maxLength: 10,
  pattern: /^[0-9]+$/,
  errorMessages: {
    maxLength: "部門コードは10文字以内で入力してください",
    pattern: "部門コードは数字のみ使用できます"
  }
};
```

#### 2-2-6. 税区分
```typescript
const taxCategoryValidation = {
  required: false,
  allowedValues: ['課税', '非課税', '軽減税率'],
  errorMessages: {
    allowedValues: "税区分は「課税」「非課税」「軽減税率」のいずれかで入力してください"
  }
};
```

#### 2-2-7. 売価
```typescript
const sellingPriceValidation = {
  required: false,
  type: 'decimal',
  min: 0,
  max: 999999.99,
  decimalPlaces: 2,
  errorMessages: {
    type: "売価は数値で入力してください",
    min: "売価は0以上で入力してください",
    max: "売価は999,999.99以下で入力してください",
    decimalPlaces: "売価は小数点以下2桁まで入力できます"
  }
};
```

#### 2-2-8. 原価
```typescript
const purchasePriceValidation = {
  required: false,
  type: 'decimal',
  min: 0,
  max: 999999.99,
  decimalPlaces: 2,
  errorMessages: {
    type: "原価は数値で入力してください",
    min: "原価は0以上で入力してください",
    max: "原価は999,999.99以下で入力してください",
    decimalPlaces: "原価は小数点以下2桁まで入力できます"
  }
};
```

#### 2-2-9. 発注点
```typescript
const reorderPointValidation = {
  required: false,
  type: 'integer',
  min: 0,
  max: 9999,
  allowEmpty: true, // 空の場合はNULL
  errorMessages: {
    type: "発注点は整数で入力してください",
    min: "発注点は0以上で入力してください",
    max: "発注点は9999以下で入力してください"
  }
};
```

#### 2-2-10. 仕入先コード
```typescript
const supplierCodeValidation = {
  required: false,
  maxLength: 20,
  pattern: /^[A-Za-z0-9_-]+$/,
  errorMessages: {
    maxLength: "仕入先コードは20文字以内で入力してください",
    pattern: "仕入先コードは英数字、ハイフン、アンダースコアのみ使用できます"
  }
};
```

#### 2-2-11. 仕入先名
```typescript
const supplierNameValidation = {
  required: false,
  maxLength: 255,
  errorMessages: {
    maxLength: "仕入先名は255文字以内で入力してください"
  }
};
```

#### 2-2-12. メーカー
```typescript
const manufacturerValidation = {
  required: false,
  maxLength: 255,
  errorMessages: {
    maxLength: "メーカーは255文字以内で入力してください"
  }
};
```

#### 2-2-13. 棚卸対象
```typescript
const inventoryTargetValidation = {
  required: false,
  type: 'boolean',
  allowedValues: ['0', '1', 'true', 'false', ''],
  errorMessages: {
    type: "棚卸対象は0または1で入力してください"
  }
};
```

#### 2-2-14. メモ
```typescript
const noteValidation = {
  required: false,
  maxLength: 1000,
  errorMessages: {
    maxLength: "メモは1000文字以内で入力してください"
  }
};
```

## 3. ビジネスルールバリデーション

### 3-1. 仕入先関連バリデーション
```typescript
const supplierBusinessRules = {
  // 仕入先コードと仕入先名の整合性
  codeNameConsistency: (supplierCode: string, supplierName: string) => {
    if (supplierCode && !supplierName) {
      return "仕入先コードが入力されている場合、仕入先名も入力してください";
    }
    if (!supplierCode && supplierName) {
      return "仕入先名が入力されている場合、仕入先コードも入力してください";
    }
    return null;
  },
  
  // 既存仕入先との突合
  supplierExists: async (supplierCode: string) => {
    if (!supplierCode) return null;
    
    const supplier = await findSupplierByCode(supplierCode);
    if (!supplier) {
      return `仕入先コード「${supplierCode}」が見つかりません`;
    }
    return null;
  }
};
```

### 3-2. 商品関連バリデーション
```typescript
const productBusinessRules = {
  // JANコードの重複チェック
  janCodeUnique: async (janCode: string, productCode: string) => {
    if (!janCode) return null;
    
    const existingProduct = await findProductByJAN(janCode);
    if (existingProduct && existingProduct.code !== productCode) {
      return `JANコード「${janCode}」は既に使用されています（商品コード: ${existingProduct.code}）`;
    }
    return null;
  },
  
  // 商品コードの重複チェック
  productCodeUnique: async (productCode: string) => {
    const existingProduct = await findProductByCode(productCode);
    if (existingProduct) {
      return `商品コード「${productCode}」は既に使用されています`;
    }
    return null;
  }
};
```

### 3-3. 数値関連バリデーション
```typescript
const numericBusinessRules = {
  // 売価と原価の関係
  priceConsistency: (sellingPrice: number, purchasePrice: number) => {
    if (sellingPrice && purchasePrice && sellingPrice < purchasePrice) {
      return "売価は原価以上で設定してください";
    }
    return null;
  },
  
  // 発注点と入数の関係
  reorderPointConsistency: (reorderPoint: number, caseQuantity: number) => {
    if (reorderPoint && caseQuantity && reorderPoint < caseQuantity) {
      return "発注点は入数以上で設定することを推奨します";
    }
    return null;
  }
};
```

## 4. バリデーション実行フロー

### 4-1. バリデーション段階
```typescript
enum ValidationStage {
  FILE_FORMAT = 'file_format',      // ファイル形式チェック
  HEADER_VALIDATION = 'header',     // ヘッダー検証
  COLUMN_VALIDATION = 'column',     // 列レベル検証
  BUSINESS_RULES = 'business',      // ビジネスルール検証
  DATABASE_CONSTRAINTS = 'db'       // データベース制約検証
}
```

### 4-2. バリデーション実行
```typescript
class ProductCsvValidator {
  async validateFile(file: File): Promise<ValidationResult> {
    const result: ValidationResult = {
      isValid: true,
      errors: [],
      warnings: [],
      stage: ValidationStage.FILE_FORMAT
    };
    
    // 1. ファイル形式チェック
    const fileValidation = await this.validateFileFormat(file);
    if (!fileValidation.isValid) {
      result.isValid = false;
      result.errors.push(...fileValidation.errors);
      return result;
    }
    
    // 2. CSV解析
    const csvData = await this.parseCsv(file);
    
    // 3. ヘッダー検証
    const headerValidation = this.validateHeaders(csvData.headers);
    if (!headerValidation.isValid) {
      result.isValid = false;
      result.errors.push(...headerValidation.errors);
      return result;
    }
    
    // 4. 行レベル検証
    const rowValidations = await Promise.all(
      csvData.rows.map((row, index) => this.validateRow(row, index + 2))
    );
    
    const hasRowErrors = rowValidations.some(v => !v.isValid);
    if (hasRowErrors) {
      result.isValid = false;
      result.errors.push(...rowValidations.flatMap(v => v.errors));
    }
    
    // 5. ビジネスルール検証
    const businessValidation = await this.validateBusinessRules(csvData.rows);
    if (!businessValidation.isValid) {
      result.isValid = false;
      result.errors.push(...businessValidation.errors);
    }
    
    return result;
  }
  
  private async validateFileFormat(file: File): Promise<ValidationResult> {
    const result: ValidationResult = { isValid: true, errors: [], warnings: [] };
    
    // ファイル拡張子チェック
    if (!file.name.toLowerCase().endsWith('.csv')) {
      result.isValid = false;
      result.errors.push('ファイルはCSV形式である必要があります');
    }
    
    // ファイルサイズチェック
    if (file.size > 10 * 1024 * 1024) { // 10MB
      result.isValid = false;
      result.errors.push('ファイルサイズは10MB以下である必要があります');
    }
    
    return result;
  }
  
  private validateHeaders(headers: string[]): ValidationResult {
    const result: ValidationResult = { isValid: true, errors: [], warnings: [] };
    
    const requiredHeaders = [
      '商品コード', 'JANコード', '商品名', '規格', '部門コード',
      '税区分', '売価', '原価', '入数', '最小在庫', '発注点',
      '仕入先コード', '仕入先名', 'メーカー', '棚卸対象', 'メモ'
    ];
    
    for (const requiredHeader of requiredHeaders) {
      if (!headers.includes(requiredHeader)) {
        result.isValid = false;
        result.errors.push(`必須列「${requiredHeader}」が見つかりません`);
      }
    }
    
    return result;
  }
  
  private async validateRow(row: any, rowNumber: number): Promise<ValidationResult> {
    const result: ValidationResult = { isValid: true, errors: [], warnings: [] };
    
    // 各列のバリデーション
    const validations = [
      this.validateProductCode(row['商品コード'], rowNumber),
      this.validateJANCode(row['JANコード'], rowNumber),
      this.validateProductName(row['商品名'], rowNumber),
      this.validateCaseQuantity(row['入数'], rowNumber),
      this.validateDepartmentCode(row['部門コード'], rowNumber),
      this.validateTaxCategory(row['税区分'], rowNumber),
      this.validateSellingPrice(row['売価'], rowNumber),
      this.validatePurchasePrice(row['原価'], rowNumber),
      this.validateReorderPoint(row['発注点'], rowNumber),
      this.validateSupplierCode(row['仕入先コード'], rowNumber),
      this.validateSupplierName(row['仕入先名'], rowNumber),
      this.validateManufacturer(row['メーカー'], rowNumber),
      this.validateInventoryTarget(row['棚卸対象'], rowNumber),
      this.validateNote(row['メモ'], rowNumber)
    ];
    
    for (const validation of validations) {
      if (validation) {
        result.isValid = false;
        result.errors.push(validation);
      }
    }
    
    return result;
  }
}
```

## 5. エラーハンドリング

### 5-1. エラーレベル
```typescript
enum ErrorLevel {
  ERROR = 'error',     // 処理を停止する必須エラー
  WARNING = 'warning', // 処理は続行するが注意が必要
  INFO = 'info'        // 参考情報
}
```

### 5-2. エラーレスポンス形式
```typescript
interface ValidationError {
  level: ErrorLevel;
  code: string;
  message: string;
  field?: string;
  rowNumber?: number;
  value?: any;
  suggestion?: string;
}

interface ValidationResult {
  isValid: boolean;
  errors: ValidationError[];
  warnings: ValidationError[];
  totalRows: number;
  validRows: number;
  errorRows: number;
  warningRows: number;
}
```

### 5-3. エラーメッセージの国際化
```typescript
const errorMessages = {
  ja: {
    'PRODUCT_CODE_REQUIRED': '商品コードは必須です',
    'JAN_CODE_INVALID': 'JANコードの形式が正しくありません',
    'SUPPLIER_NOT_FOUND': '仕入先が見つかりません'
  },
  en: {
    'PRODUCT_CODE_REQUIRED': 'Product code is required',
    'JAN_CODE_INVALID': 'JAN code format is invalid',
    'SUPPLIER_NOT_FOUND': 'Supplier not found'
  }
};
```

## 6. パフォーマンス最適化

### 6-1. バッチ処理
```typescript
class BatchValidator {
  private readonly BATCH_SIZE = 1000;
  
  async validateRows(rows: any[]): Promise<ValidationResult[]> {
    const results: ValidationResult[] = [];
    
    for (let i = 0; i < rows.length; i += this.BATCH_SIZE) {
      const batch = rows.slice(i, i + this.BATCH_SIZE);
      const batchResults = await Promise.all(
        batch.map((row, index) => this.validateRow(row, i + index + 2))
      );
      results.push(...batchResults);
    }
    
    return results;
  }
}
```

### 6-2. キャッシュ戦略
```typescript
class CachedValidator {
  private supplierCache = new Map<string, boolean>();
  private productCache = new Map<string, boolean>();
  
  async validateSupplierCode(code: string): Promise<string | null> {
    if (this.supplierCache.has(code)) {
      return this.supplierCache.get(code) ? null : `仕入先コード「${code}」が見つかりません`;
    }
    
    const exists = await this.checkSupplierExists(code);
    this.supplierCache.set(code, exists);
    
    return exists ? null : `仕入先コード「${code}」が見つかりません`;
  }
}
```

## 7. 設定管理

### 7-1. バリデーション設定
```typescript
interface ValidationConfig {
  strictMode: boolean;           // 厳密モード
  allowPartialImport: boolean;   // 部分取込許可
  maxErrorRate: number;          // 最大エラー率（0.1 = 10%）
  autoFixWarnings: boolean;      // 警告の自動修正
  customRules: CustomRule[];     // カスタムルール
}

interface CustomRule {
  name: string;
  field: string;
  condition: (value: any) => boolean;
  message: string;
  level: ErrorLevel;
}
```

### 7-2. 動的設定更新
```typescript
class ValidationConfigManager {
  private config: ValidationConfig;
  
  updateConfig(newConfig: Partial<ValidationConfig>): void {
    this.config = { ...this.config, ...newConfig };
    this.notifyConfigChange();
  }
  
  getConfig(): ValidationConfig {
    return { ...this.config };
  }
}
```

---

このバリデーションルール設計により、BCPOS v10商品マスタCSV取込時のデータ品質を保証し、運用効率を向上させます。

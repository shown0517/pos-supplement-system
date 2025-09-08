# 在庫・発注補完システム 設計書（POS=ビジコム v10 前提 / AIエージェント開発用）

## 0. 目的
- **POS（ビジコム v10 / BCPOS）を在庫・販売の唯一の真実の源泉（SoT）とする。**
- 外付けは「入数換算」「発注管理」「POS I/O（CSV/PDF出力）」に限定。
- 1店舗・POS1台運用を前提に、リプレイスは行わず最小コストで課題解消。

---

## 1. 前提・制約
- BCPOS v10 は**数量を最小単位（バラ）で扱う**前提。ケース/単位換算はPOSに無い。
- ケースJANと単品JANが別に存在し得る。外付け側で入数換算を実施。
- POS連携は「棚卸CSV」「仕入CSV」等のI/Oに従う。外付けはCSV仕様を柔軟に差し替えられる設計とする。

---

## 2. 現行資産の分析結果
### 2.1 Excelブック（資産）
- **全商品リスト**：商品マスタ（商品コード, 品名, 仕入先, 発注点, 単価, 部門コード 等）
- **仕入先ﾃﾞｰﾀ**：仕入先マスタ（仕入先コード, 名称, 連絡先）
- **5.ﾊﾝﾃﾞｨ / 5.ﾊﾝﾃﾞｨ取込用**：ハンディ取込展開用（商品コード, 注文数, 入数, 最終注文数 等）
- **注文書系**：印刷用シート（自動化には不向き）

### 2.2 ハンディDAT（53桁固定長）仕様
例：
```
          4901002159832  0000100000040202508281544020
```
| 桁位置 | 桁数 | 例 | 意味 |
|--------|------|----|------|
| 11–23  | 13   | 4901002159832 | JANコード |
| 28–37  | 10   | 0000100000 | 数量（整数） |
| 38–41  | 4    | 4020 | 店舗コード |
| 42–47  | 6    | 250828 | 日付 YYMMDD |
| 48–53  | 6    | 154402 | 時刻 HHMMSS |

---

## 3. 責任分担とデータの流れ
### 3.1 責任分担
- **POS（BCPOS v10）**：在庫・売上・仕入を保持。公式CSVで入出力。
- **外付け補完**：入数換算、発注点判定、発注書出力、POS CSV生成。

### 3.2 主フロー
1. **棚卸/在庫入力**
   - 入力：ハンディDAT（固定長）
   - 外付け：DAT解析→JAN突合→入数換算→最小単位数量に正規化
   - 出力：POS棚卸CSV（Shift_JIS/CRLF）

2. **発注管理**
   - 入力：POS在庫値＋発注点
   - 外付け：発注提案→確定→発注書PDF＋POS仕入CSV生成
   - POS：仕入CSV取込→入荷確定で在庫反映

---

## 4. 外付けシステム（React + Supabase）設計
### 4.1 役割
- **換算**：ケースJAN/単品JAN, 入数を管理。最小単位数量に変換。
- **発注**：発注点比較・発注履歴保持・PDF出力。
- **I/O生成**：POS取込CSV, 発注書PDF。プロファイルで列順/文字コード設定可能。

### 4.2 データモデル（主要テーブル）
```sql
suppliers(id, code, name, contact_email, tel, fax, address)

products(
  id, code, name, supplier_id,
  jan_piece, jan_case, case_qty,
  purchase_price, dept_code, is_active
)

handy_imports(id, imported_at, source_file, store_code)
handy_rows(id, import_id, raw_line, jan, qty_raw, qty_normalized, status, message)

orders(id, order_no, supplier_id, ordered_at, eta_date, status, total_amount)
order_items(id, order_id, product_id, qty, unit_price, amount)

pos_profiles(id, name, kind, file_format, delimiter, encoding, is_header)
pos_profile_fields(id, profile_id, ord, src_expr, target_name, width, padding, align)

export_jobs(id, kind, profile_id, created_at, payload, target_path, status, message)
```

### 4.3 プロファイル例（POS v10）
- **棚卸CSV**: `JAN(単品)`,`数量(単品換算)`,`店舗コード`,`日時`
- **仕入CSV**: `発注番号`,`JAN(単品)`,`数量`,`単価`,`納入予定日`,`仕入先`

### 4.4 換算ロジック
```
if jan == products.jan_piece: qty_normalized = qty_raw
elif jan == products.jan_case: qty_normalized = qty_raw * case_qty
else: status = 'unmatched_jan'
```

---

## 5. ハンディDATパーサ仕様
- 行長：53桁固定
- 切り出し：
  - jan = line[10:23]
  - qty_raw = int(line[27:37])
  - store_code = line[37:41]
  - yymmdd = line[41:47], hhmmss = line[47:53]

---

## 6. 運用フロー
1. **棚卸**：ハンディDAT → 解析/換算 → `棚卸CSV`出力 → POS取込。  
2. **発注**：提案/確定 → 発注書PDF＋`仕入CSV`出力 → POS取込。  
3. **監査**：未突合・入数不明はエラーリスト化。`export_jobs` に出力履歴保存。

---

## 7. セキュリティ・運用
- Supabase Auth（メール+OTP）。RLSで`orders`, `export_jobs`を制御。
- CSVはShift_JIS+CRLF。列順は`pos_profile_fields`で設定。

---

## 8. AIエージェントへの指示例
- **DATパーサ**: 固定長53桁を`{jan, qty_raw, store_code, counted_at}`に展開。  
- **換算エンジン**: `jan_piece/jan_case/case_qty`で`qty_normalized`を算出。  
- **POS CSV出力**: プロファイル通りの列順・文字コードでCSV生成。  
- **PDFレイアウト**: 発注番号・日付・納入希望日・仕入先・明細・合計を出力。

---

## 9. 今後のTODO
- POS v10 CSVフォーマット（棚卸/仕入）の**正式レイアウト確認**。
- `products` の`case_qty`と`jan_case`整備。
- 少数品目で**DAT→換算→POS取込**検証。
- 並走運用1週間後に切替。

---

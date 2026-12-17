# 移行定義書 (Tài liệu mapping) — <bảng đích>

| Mục | Nội dung |
|---|---|
| Bảng đích (移行先テーブル) | `<tên bảng>` |
| Bảng nguồn (移行元テーブル) | `<bảng chính>` (+ `<master phụ dùng để JOIN>`) |
| Bài | M? |
| Người viết (作成者) | |
| Ngày (作成日) | YYYY-MM-DD |

## 1. Điều kiện trích xuất (抽出条件)

| Mục | Nội dung |
|---|---|
| Phạm vi (対象範囲) | Ví dụ: `del_flg = '0'` |
| Cách kết hợp bảng (結合条件) | Ví dụ: `old_item i JOIN old_m_category_l l ON l.cat_l_cd = i.cat_l_cd` |
| Độ hạt (粒度) | 1 dòng đích = ? dòng nguồn |
| Số dòng kỳ vọng (想定件数) | Con số và SQL tính ra nó |

## 2. Mapping cột (項目マッピング)

> Mỗi cột đích là một dòng. Nếu một cột đích lấy từ nhiều cột nguồn (unpivot, ghép chuỗi), hãy ghi tất cả các cột nguồn.
> 変換ルール phải đủ rõ để **người khác viết lại được SQL** và **tester viết được test case** chỉ từ tài liệu này.

| No | 移行元テーブル<br>Bảng nguồn | 移行元項目<br>Cột nguồn | 変換ルール<br>Quy tắc biến đổi | 移行先テーブル<br>Bảng đích | 移行先項目<br>Cột đích | 備考<br>Ghi chú |
|---|---|---|---|---|---|---|
| 1 | | | | | | |
| 2 | | | | | | |

## 3. Bảng chuyển mã (コード変換表)

| Cột nguồn | Giá trị cũ | Giá trị mới | Ghi chú |
|---|---|---|---|
| | | | |

## 4. Dữ liệu không migrate (移行対象外データ)

| Điều kiện | Số dòng | Lý do |
|---|---|---|
| | | |

## 5. Vấn đề còn mở (課題・確認事項)

| # | Nội dung | Người hỏi | Trả lời |
|---|---|---|---|
| 1 | | | |

---

### Các kiểu 変換ルール thường dùng (gợi ý cách ghi)

| Kiểu | Cách ghi ví dụ |
|---|---|
| Giữ nguyên | `そのまま` / Giữ nguyên |
| Giá trị cố định | `固定値 'TKY'` |
| Bỏ khoảng trắng | `RTRIM`: bỏ khoảng trắng nửa góc bên phải |
| Chuyển mã | `コード変換`: xem bảng mục 3 |
| Đổi định dạng | `YYYYMMDD (INTEGER) → 'YYYY-MM-DD'` |
| Tra cứu master | `old_m_pref.pref_name (結合キー: pref_cd)` |
| Tính toán | `SUM(kingaku) GROUP BY phiếu` |
| Sinh mới | `採番`: `ROW_NUMBER() theo gyo_no trong phiếu` |

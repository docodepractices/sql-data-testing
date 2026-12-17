# Test spec — <tên bảng> (テスト仕様書)

| Mục | Nội dung |
|---|---|
| Đối tượng (対象) | `<bảng đích>` ← `<bảng nguồn>` |
| Căn cứ (参照資料) | `docs/mapping_spec.md` mục `<x.x>` |
| Môi trường (環境) | `db/practice.db` (SQLite) |
| Người thực hiện (実施者) | |
| Ngày thực hiện (実施日) | YYYY-MM-DD |

## 1. Bảng test case

> Query đầy đủ viết ở mục 2, cột "Query kiểm tra" chỉ ghi mã tham chiếu.
> 判定 (Pass/Fail): **OK** khi 実績 = 期待値, **NG** khi khác.

| ID | Mục kiểm tra<br>テスト項目 | Điều kiện tiền đề<br>前提条件 | Query kiểm tra<br>確認SQL | Kết quả mong đợi<br>期待値 | Kết quả thực tế<br>実績 | Pass/Fail<br>判定 |
|---|---|---|---|---|---|---|
| TC-XXX-01 | | | [SQL-01](#sql-01) | | | |
| TC-XXX-02 | | | [SQL-02](#sql-02) | | | |

## 2. Query kiểm tra (確認SQL)

### SQL-01

```sql
-- TC-XXX-01:
```

### SQL-02

```sql
-- TC-XXX-02:
```

## 3. Lỗi phát hiện (不具合一覧)

| ID lỗi | TC | Mô tả hiện tượng (現象) | Dữ liệu liên quan | Nguyên nhân dự đoán (推定原因) |
|---|---|---|---|---|
| BUG-XXX-01 | | | | |

---

### Gợi ý các nhóm kiểm tra (観点) nên có cho mỗi bảng

1. **件数** — số dòng đích = số dòng kỳ vọng từ nguồn (sau khi áp dụng điều kiện lọc)
2. **欠損 / 余剰** — khóa thiếu / thừa (EXCEPT 2 chiều)
3. **キー重複** — khóa duy nhất
4. **必須項目** — NULL ở cột bắt buộc; chuỗi rỗng thay cho NULL
5. **参照整合性** — khóa ngoại tồn tại; bảng cha có con
6. **項目値** — so sánh từng cột với nguồn (sau khi áp dụng quy tắc chuyển đổi)
7. **形式・型** — định dạng (ngày, mã bưu điện...) và `typeof()`
8. **合計** — tổng tiền, tổng theo nhóm (tháng, khách...)
9. **業務ルール** — quy tắc đặc thù (đơn mới nhất, header = tổng chi tiết...)

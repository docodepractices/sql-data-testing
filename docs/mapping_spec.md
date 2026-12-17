# Đặc tả chuyển đổi dữ liệu (データ移行仕様書)

Tài liệu này mô tả **kết quả đúng** mà ETL phải tạo ra. Tester dùng nó làm căn cứ để viết test case và tính **期待値 (kết quả mong đợi)**.

## 1. Tổng quan

```
Hệ thống cũ (nguồn)                      Hệ thống mới (đích)
┌──────────────────────┐                ┌─────────────┐
│ src_order_lines      │ ──┬──────────► │ customers   │
│ (đơn + khách + SP    │   ├──────────► │ orders      │
│  gộp chung 1 dòng)   │   └──────────► │ order_items │
└──────────────────────┘                └─────────────┘
┌──────────────────────┐                ┌─────────────┐
│ src_product_master   │ ─────────────► │ products    │
└──────────────────────┘                └─────────────┘
```

Quan hệ ở đích:

- `orders.customer_code` → `customers.customer_code`
- `order_items.order_no` → `orders.order_no`
- `order_items.product_code` → `products.product_code`

> DB **không** khai báo PK/FK/NOT NULL. Mọi ràng buộc dưới đây phải được kiểm chứng bằng SQL.

## 2. Quy tắc theo bảng

### 2.1 customers

| Mục | Quy tắc |
|---|---|
| Phạm vi | 1 dòng cho mỗi `customer_code` xuất hiện trong `src_order_lines`, **kể cả** khách chỉ có đơn bị hủy |
| Khóa | `customer_code` (duy nhất) |
| Nguồn thông tin | Lấy từ dòng thuộc **đơn mới nhất** của khách: `order_date` lớn nhất, nếu bằng nhau thì `order_no` lớn nhất (tính cả đơn hủy) |
| Chuyển đổi | Giữ nguyên giá trị, không trim, không đổi ký tự |
| `email` | Không bắt buộc. NULL ở nguồn → **NULL** ở đích (không đổi thành `''`) |
| `postal_code` | Dạng `NNN-NNNN`, chữ số nửa góc |
| Cột bắt buộc (NOT NULL) | `customer_code`, `customer_name`, `customer_kana`, `phone`, `postal_code`, `prefecture`, `address` |

### 2.2 products

| Mục | Quy tắc |
|---|---|
| Phạm vi | 1 dòng cho mỗi dòng của `src_product_master` (kể cả `is_active = 0`) |
| Khóa | `product_code` |
| Chuyển đổi | Giữ nguyên tất cả các cột |
| Cột bắt buộc | Tất cả |

### 2.3 orders

| Mục | Quy tắc |
|---|---|
| Phạm vi | 1 dòng cho mỗi `order_no` ở nguồn có `order_status <> 'CANCELLED'` |
| Khóa | `order_no` |
| `order_date` | Đổi `'YYYY/MM/DD'` → `'YYYY-MM-DD'`, phải là ngày hợp lệ |
| `total_amount` | `SUM(line_amount)` của các dòng nguồn thuộc đơn, kiểu số nguyên |
| Cột khác | `customer_code`, `order_status`, `payment_method` giữ nguyên |
| Cột bắt buộc | Tất cả |

### 2.4 order_items

| Mục | Quy tắc |
|---|---|
| Phạm vi | 1 dòng cho mỗi dòng nguồn thuộc đơn **không hủy** |
| Khóa | `(order_no, line_no)`; `line_no` là dãy liên tục 1..n trong mỗi đơn |
| `unit_price` | Lấy từ `src_order_lines.unit_price` (giá **tại thời điểm đặt hàng**), **không** lấy giá hiện hành của master |
| `discount_rate` | Số thực (0, 0.05, 0.1, 0.15, 0.2) |
| `line_amount` | `ROUND(unit_price × quantity × (1 − discount_rate))` → số nguyên yên, làm tròn (≥ 0.5 làm tròn lên); bằng `src_order_lines.line_amount` |
| Cột bắt buộc | Tất cả |

## 3. Kiểu dữ liệu mong đợi (`typeof()`)

| Bảng.cột | Kiểu |
|---|---|
| `orders.total_amount`, `order_items.quantity`, `unit_price`, `line_amount`, `products.unit_price` | `integer` |
| `order_items.discount_rate` | `real` |
| Các cột còn lại | `text` |

## 4. Ghi chú về dữ liệu nguồn

- Nguồn được coi là **đúng**: thông tin của cùng một đơn hoặc cùng một khách nhất quán giữa các dòng, trừ địa chỉ của khách đã chuyển nhà.
- Một số sản phẩm đã **đổi giá** trong năm → giá trong đơn cũ có thể khác giá của master. Điều này hợp lệ.
- Tên khách ghi theo dạng `姓　名`, giữa họ và tên là **khoảng trắng toàn góc** (U+3000). Đây là dữ liệu đúng.

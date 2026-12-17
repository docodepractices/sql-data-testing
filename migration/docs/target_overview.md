# Tổng quan hệ thống mới (新システム 概要)

## 1. Sơ đồ quan hệ

```
                  ┌─────────────┐
                  │  branches   │
                  └──────┬──────┘
          ┌──────────────┼───────────────┐
          ▼              ▼               │
   ┌─────────────┐ ┌─────────────┐       │
   │  employees  │ │  customers  │       │
   └──┬───────┬──┘ └──────┬──────┘       │
      │       │           │              │
      │       ▼           ▼              │
      │  ┌──────────────────────┐        │
      │  │    sales_headers     │◄───────┘
      │  └──────────┬───────────┘
      │             ▼
      │  ┌──────────────────────┐     ┌─────────────┐
      │  │    sales_details     │────►│  products   │
      │  └──────────────────────┘     └──────┬──────┘
      ▼                                      │
┌──────────────┐                     ┌───────┴──────┐
│ sales_targets│                     │  inventory   │──► branches
└──────────────┘                     └──────────────┘
```

| Bảng | Khóa chính | Khóa ngoại |
|---|---|---|
| `branches` | `branch_code` | — |
| `products` | `product_code` | — |
| `employees` | `employee_code` | `branch_code` → branches |
| `customers` | `customer_id` | `branch_code` → branches |
| `sales_headers` | `sales_no` | `branch_code`, `customer_id`, `employee_code` |
| `sales_details` | `(sales_no, line_no)` | `sales_no` → sales_headers, `product_code` → products |
| `sales_targets` | `(employee_code, target_month)` | `employee_code` → employees |
| `inventory` | `(product_code, branch_code)` | `product_code` → products, `branch_code` → branches |

Định nghĩa cột: [`db/target_schema.sql`](../db/target_schema.sql). Quy tắc biến đổi chi tiết: từng file trong [`exercises/`](../exercises/).

## 2. Quy ước chung của hệ thống mới

| Quy ước | Nội dung |
|---|---|
| Mã chi nhánh | Mã chữ 3 ký tự: `'01'` → `TKY`, `'02'` → `OSK`, `'03'` → `FKO` |
| Ngày | `TEXT` dạng `'YYYY-MM-DD'`; tháng dạng `'YYYY-MM'` |
| Số tiền | `INTEGER`, đơn vị yên, không có dấu phẩy |
| Chuỗi | Không có khoảng trắng đệm ở cuối |
| Không có giá trị | `NULL`, không dùng `''` hay `0` thay cho NULL |
| Dữ liệu bị xóa logic / bị hủy ở hệ thống cũ | **Không** migrate (trừ khi đề bài nói khác) |

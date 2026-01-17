# IEEE 754 Single Precision Floating-Point Multiplication (MIPS)

## Đề bài
**Nhân 2 số thực chuẩn IEEE 754 chính xác đơn**

Viết chương trình thực hiện phép **nhân hai số thực chuẩn IEEE 754 Single Precision (32-bit)** mà **không sử dụng các lệnh tính toán số thực của MIPS**.  
Dữ liệu đầu vào được đọc từ file nhị phân **FLOAT2.BIN** lưu trữ trên đĩa.

---

## Giới thiệu

Dự án này mô phỏng phép **nhân số thực theo chuẩn IEEE 754 Single Precision** bằng cách **xử lý bit và số nguyên**, không sử dụng **Floating Point Unit (FPU)** của MIPS.

Chương trình đọc hai số thực từ file nhị phân, tách các thành phần IEEE 754, thực hiện phép nhân và ghép lại kết quả theo đúng chuẩn.

---

## Chuẩn IEEE 754 – Single Precision

Một số thực IEEE 754 32-bit gồm 3 thành phần:

| Thành phần | Số bit | Mô tả |
|-----------|--------|-------|
| **Sign** | 1 | Bit dấu |
| **Exponent** | 8 | Số mũ (bias = 127) |
| **Mantissa** | 23 | Phần trị (fraction) |


---

## Dữ liệu vào

- **Tên file**: `FLOAT2.BIN`
- **Kích thước**: `8 bytes`
- **Cấu trúc file**:
  - 4 bytes đầu: số thực thứ nhất (IEEE 754 single)
  - 4 bytes sau: số thực thứ hai (IEEE 754 single)

**Lưu ý:** File được lưu **dưới dạng nhị phân**, **không phải ASCII**.

---

## Kết quả

- Kết quả là **một số thực IEEE 754 Single Precision (32-bit)**
- Kết quả có thể:
  - In ra màn hình (dạng **hex / nhị phân**)
  - Hoặc ghi ra file nhị phân kết quả

---

## Nguyên lý thực hiện

1. Đọc dữ liệu từ file `FLOAT2.BIN`
2. Tách các thành phần IEEE 754:
   - Bit dấu
   - Exponent
   - Mantissa (thêm bit 1 ẩn)
3. Thực hiện phép nhân:
   - `Sign = Sign1 XOR Sign2`
   - `Exponent = Exp1 + Exp2 − 127`
   - `Mantissa = Mantissa1 × Mantissa2`
4. Chuẩn hóa mantissa
5. Điều chỉnh exponent
6. Xử lý các trường hợp:
   - Zero
   - Overflow / Underflow
7. Ghép các thành phần thành số IEEE 754 hoàn chỉnh

---

## Ràng buộc

- Không sử dụng lệnh số thực của MIPS (`add.s`, `mul.s`, ...)
- Không sử dụng **Floating Point Unit (FPU)**
- Chỉ sử dụng:
  - Lệnh số nguyên
  - Phép dịch bit
  - Phép toán logic

---

## Công nghệ sử dụng

- **Ngôn ngữ**: MIPS Assembly
- **Môi trường**: MARS
- **Dữ liệu**: File nhị phân (`.BIN`)

---

## Hướng dẫn chạy chương trình

1. Mở chương trình bằng **MARS**
2. Đặt file `FLOAT2.BIN` đúng đường dẫn
3. Chạy chương trình
4. Quan sát kết quả đầu ra

---

## Kiến thức áp dụng

- Chuẩn **IEEE 754 Floating Point**
- Biểu diễn số thực ở mức bit
- Xử lý số học mức thấp
- File I/O trong MIPS Assembly

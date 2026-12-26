# Báo cáo sự cố: Đoán mật khẩu qua SMB

## Tóm tắt
_(3 câu: chuyện gì, mức độ, kết luận)_

## Timeline
| Thời gian | Giai đoạn | Bằng chứng log | Bằng chứng gói tin |
|---|---|---|---|
| | Quét cổng | | |
| | Đoán mật khẩu | | |
| | Đăng nhập thành công | | |
| | Leo quyền | | |
| | PowerShell mã hóa | | |

_(Kiểm tra đồng hồ và múi giờ trước khi ghép mốc thời gian.)_

## Phân tích
- IP nguồn, số cổng bị quét, cổng mở:
- Số lần đăng nhập thất bại và tài khoản bị nhắm:
- Brute force hay password spraying, vì sao:
- Có đăng nhập thành công sau chuỗi thất bại không:
- Hành động sau khi truy cập:

_(Chèn ảnh: `![4625](images/ten-anh.png)`)_

## IOC
| Loại | Giá trị |
|---|---|
| IP nguồn | |
| Tài khoản | |
| Dòng lệnh | |

## MITRE ATT&CK
_(Chỉ giữ kỹ thuật bạn có bằng chứng.)_
- T1046 Network Service Discovery
- T1110.001 Password Guessing
- T1110.003 Password Spraying
- T1098 Account Manipulation
- T1059.001 PowerShell

## Đề xuất xử lý
-

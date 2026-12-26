# Báo cáo sự cố: Đoán mật khẩu qua SMB

## Tóm tắt
Ngày 26/12/2026, máy `10.0.2.4` quét cổng máy `10.0.2.3`, đoán mật khẩu qua SMB và đăng nhập thành công bằng tài khoản `labuser`. Mức độ cao, vì sau đó VM1 ghi nhận `labuser` được thêm vào Administrators và có lệnh PowerShell mã hóa (hai hành động do script mô phỏng chạy trực tiếp trên VM1). Kết luận: True Positive trong môi trường lab, cần cô lập máy và chuyển L2.

## Timeline
| Thời gian | Giai đoạn | Bằng chứng log | Bằng chứng gói tin |
|---|---|---|---|
| ≈ 20:36:27 | Quét cổng | Không có trong Security Log đã xem | SYN từ `10.0.2.4` đến nhiều cổng, từ gói 199 |
| 20:31:53 – 20:39:55 | Đoán mật khẩu | 12 event 4625, LogonType 3 | 8 `STATUS_LOGON_FAILURE`, gói 2264–2440 |
| 20:40:16 | Đăng nhập thành công | 4624, `labuser`, type 3 | `Session Setup Response` thành công, gói 2459 |
| 20:42:10 | Leo quyền | 4732, thêm vào Administrators | Không có (thực hiện cục bộ) |
| 20:42:10 | PowerShell mã hóa | 4688, `-EncodedCommand` | Không có (thực hiện cục bộ) |

Giờ lấy theo đồng hồ VM1. Giờ quét được quy đổi từ thời gian tương đối trong pcap (gói thất bại đầu tiên ở 100,2 s khớp event lúc 20:37:27). Đồng hồ VM2 hiển thị theo múi -0800. 4 lần thất bại từ 20:31:53 đến 20:32:47 xảy ra trước khi bắt gói.

## Phân tích
- **IP nguồn, số cổng bị quét, cổng mở:** `10.0.2.4` quét 1000 cổng (1–1000) của `10.0.2.3`. Cổng mở theo Nmap: 135, 139, 445; 997 cổng còn lại bị lọc.
- **Số lần đăng nhập thất bại và tài khoản bị nhắm:** 12 lần, gồm `labuser` 10 (0xc000006a), `labuser2` 1 (0xc000006a), `nosuchuser` 1 (0xc0000064, không tồn tại).
- **Brute force hay password spraying, vì sao:** Brute force, vì phần lớn lần thử dồn vào một tài khoản `labuser`. Có thử thêm 2 tài khoản khác, nhưng không biết mật khẩu đã dùng nên chưa đủ kết luận là password spraying.
- **Có đăng nhập thành công sau chuỗi thất bại không:** Có, lúc 20:40:16, `labuser` từ `10.0.2.4`, 21 giây sau lần thất bại cuối.
- **Hành động sau khi truy cập:** SID của `labuser` (đuôi `-1002`) được thêm vào Administrators; PowerShell chạy lệnh mã hóa, giải mã ra `whoami`. Cả hai event đứng tên `user`, không có bằng chứng được thực hiện qua phiên SMB.

### Ảnh bằng chứng
![Nmap](images/nmap-attack.png)
![Quét SYN](images/wireshark-scan.png)
![4625](images/event-4625.png)
![Đăng nhập thất bại](images/wireshark-logon-failure.png)
![4624](images/event-4624.png)
![Đăng nhập thành công](images/wireshark-logon-success.png)
![4732](images/event-4732.png)
![4688](images/event-4688.png)

## IOC
| Loại | Giá trị |
|---|---|
| IP nguồn | `10.0.2.4` |
| Tài khoản | `labuser` (bị chiếm); `labuser2`, `nosuchuser` (bị thử) |
| Dòng lệnh | `powershell.exe -EncodedCommand dwBoAG8AYQBtAGkA` |

## MITRE ATT&CK
- T1046 Network Service Discovery
- T1110.001 Password Guessing
- T1098 Account Manipulation
- T1059.001 PowerShell

## Đề xuất xử lý
- Cô lập VM1 và chặn `10.0.2.4`.
- Gỡ `labuser` khỏi Administrators, vô hiệu hóa và đặt lại mật khẩu.
- Chuyển L2 kiểm tra thêm hoạt động của `labuser` và `user`.
- Đặt chính sách khóa tài khoản, mật khẩu mạnh, giới hạn cổng 445 bằng tường lửa.
- Cảnh báo khi có 5 lần 4625 trong 5 phút, nhất là khi sau đó có 4624 từ cùng IP.

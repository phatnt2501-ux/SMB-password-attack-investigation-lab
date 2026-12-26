# Phát hiện và điều tra tấn công đoán mật khẩu qua SMB

Home lab SOC Level 1: mô phỏng một chuỗi tấn công giữa hai máy ảo, rồi điều tra bằng cách đối chiếu Windows Security Log với lưu lượng mạng.

## Mô hình lab

```mermaid
flowchart LR
    VM2["VM2 ATTACKER<br/>Nmap, net use"] -- Host-only --> VM1["VM1 TARGET<br/>Security Log, Wireshark"]
    VM1 -- NAT --> NET((Internet))
```

| Máy | Adapter 1 | Adapter 2 |
|---|---|---|
| VM1 | NAT | Host-only |
| VM2 | Host-only | Tắt |

VM2 cần Nmap: cài khi tạm để card NAT, sau đó đổi lại Host-only.

## Chuỗi tấn công và bằng chứng

| Giai đoạn | Log trên VM1 | Gói tin |
|---|---|---|
| Quét cổng | (audit đã bật không ghi) | Nhiều SYN từ một IP |
| Đoán mật khẩu | 4625 | `STATUS_LOGON_FAILURE` |
| Đăng nhập thành công | 4624 | Phiên SMB2 thành công |
| Sau xâm nhập (mô phỏng trực tiếp trên VM1) | 4732, 4688 | Không có |

## Cách chạy

Trên VM1, đặt card Host-only về profile Private:

```powershell
Get-NetConnectionProfile
Set-NetConnectionProfile -InterfaceAlias "<tên card Host-only>" -NetworkCategory Private
```

Các script `.ps1` chạy trong PowerShell quyền Administrator, từ thư mục gốc của repo.

| Bước | Máy | Việc làm |
|---|---|---|
| 1 | VM1 | `powershell -ExecutionPolicy Bypass -File scripts\setup-target.ps1` |
| 2 | VM1 | Mở Wireshark, bắt trên card Host-only |
| 3 | VM2 | `nmap -sS -p 1-1000 <IP_VM1>` |
| 4 | VM2 | `scripts\attack-logon.cmd <IP_VM1>` |
| 5 | VM1 | `powershell -ExecutionPolicy Bypass -File scripts\simulate-post-access.ps1` |
| 6 | VM1 | Dừng bắt gói, lưu pcap |
| 7 | VM1 | `powershell -ExecutionPolicy Bypass -File scripts\analyze.ps1` |
| 8 | VM1 | Lưu bằng chứng, rồi chạy `scripts\cleanup.ps1` như trên |

## Display filter

| Filter | Dùng để |
|---|---|
| `tcp.flags.syn == 1 && tcp.flags.ack == 0` | Phát hiện quét cổng |
| `smb2` | Toàn bộ lưu lượng SMB |
| `smb2.nt_status == 0xc000006d` | Đăng nhập SMB thất bại |

Kết quả điều tra: [report.md](report.md)

Bài luyện thêm về DNS, HTTP và HTTPS: [extras/](extras/)

> Chỉ chạy lab trên máy ảo do bạn sở hữu.
"# SMB-password-attack-investigation-lab" 

# Biến cấu hình

Mặc định của mọi biến nằm trong [defaults/main.yml](../roles/libvirt-exporter/defaults/main.yml), file mẫu là [site.example.yml](../vars/site.example.yml). Truyền bằng `-e @file`, hoặc đặt trong `globals.yml` / `globals.d/`.

| Biến | Mặc định | Ý nghĩa |
|---|---|---|
| `libvirt_exporter_registry`, `_namespace`, `_image_name`, `_tag` | theo `docker_registry`, `docker_namespace` | Ghép thành tên image |
| `libvirt_exporter_image_full` | ghép từ 4 biến trên | Đặt thẳng tên image đầy đủ |
| `libvirt_exporter_hosts` | `compute` | Nhóm host trong inventory |
| `libvirt_exporter_serial` | `0` (tất cả) | Số compute làm mỗi lượt, ví dụ `1` |
| `libvirt_exporter_listen_address`, `_port` | IP `api_interface`, `9000` | Địa chỉ và cổng |
| `libvirt_exporter_container_name` | `libvirt_exporter` | Tên container |
| `libvirt_exporter_dimensions` | mặc định của Kolla | Giới hạn tài nguyên, ví dụ `{mem_limit: 512m}` |
| `libvirt_exporter_extra_args` | `[]` | Cờ thêm, ví dụ `["--web.max-requests=10"]` |
| `libvirt_exporter_extra_volumes`, `_environment` | rỗng | Mount và biến môi trường thêm |
| `libvirt_exporter_enable_ceph` | `true` | Bật thu thập RBD |
| `libvirt_exporter_ceph_clusters` | 1 cụm `primary` | Danh sách cụm: `name`, `conf`, `user`, `keyring`, `pools`; tuỳ chọn `monitors`, `refresh_interval`, `timeout` |
| `libvirt_exporter_ceph_refresh_interval`, `_ceph_timeout` | `10m`, `20s` | Mặc định cho mọi cụm |
| `libvirt_exporter_web_config`, `_web_files` | rỗng | `web.yml` (mật khẩu, TLS) và chứng chỉ đi kèm, xem [cách bật](deployment-guide.md#bật-mật-khẩu-và-https-không-bắt-buộc) |
| `libvirt_exporter_install_polkit_action` | `false` | Cài action `org.libvirt.unix.monitor` nếu compute chưa có |
| `libvirt_exporter_verify_rbd_strict` | `true` | Báo lỗi khi có disk RBD quét hỏng hoặc thuộc cụm chưa khai báo |

**Compute mới thường chưa có action polkit.** Khi đó precheck dừng và báo rõ. Bật `libvirt_exporter_install_polkit_action: true` thì mọi tiến trình trên host mở được socket chỉ đọc đều xem được thông tin VM (đúng mặc định của libvirt). Nếu cần chặt hơn, tự cài policy riêng.


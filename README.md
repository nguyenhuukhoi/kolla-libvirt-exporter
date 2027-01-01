# auto-prometheus-libvirt-exporter

Run [prometheus-libvirt-exporter](https://github.com/nguyenhuukhoi/prometheus-libvirt-exporter) (libvirt and Ceph RBD metrics) as a Docker container on KVM hosts, deployed with plain Ansible. Documentation is in Vietnamese.

Playbook chạy exporter thành container Docker trên các compute. Exporter cho Prometheus biết từng VM dùng bao nhiêu CPU, RAM, mạng, đĩa, và mỗi volume Ceph thật sự chiếm bao nhiêu dung lượng.

- Chỉ cần Ansible và Docker. Image dựng từ `ubuntu:24.04`.
- Image do bạn tự build và đẩy lên registry của mình, chọn được phiên bản Ceph client.
- Thử quyền vào libvirt và Ceph trước khi thay container. Thử hỏng thì container đang chạy vẫn giữ nguyên.
- Container chạy bằng user thường, filesystem chỉ đọc, không có capability nào.

## Yêu cầu

| Máy | Cần có |
|---|---|
| Máy chạy Ansible | Ansible và collection `community.docker` từ 3.6.0. Gói `ansible` đầy đủ có sẵn collection này, `ansible-core` thì cài bằng `requirements.yml` |
| Compute | Docker, Python 3 và `python3-requests`, libvirt có socket `/run/libvirt/libvirt-sock-ro` |
| Máy build | Docker, git, internet hoặc proxy |

## Chạy nhanh

Dành cho người đã có image trên registry và file Ceph trong `/etc/libvirt-exporter/`. Chưa có thì làm theo [hướng dẫn triển khai](docs/deployment-guide.md).

```bash
git clone -b <nhánh-hoặc-tag> https://github.com/nguyenhuukhoi/auto-prometheus-libvirt-exporter.git
cd auto-prometheus-libvirt-exporter
ansible-galaxy collection install -r requirements.yml
cp inventory.example.ini inventory.ini    # sửa IP các compute
cp vars/site.example.yml vars/site.yml    # sửa registry, tag, cụm Ceph

./libvirt-exporter.sh precheck -i inventory.ini -e @vars/site.yml
./libvirt-exporter.sh deploy   -i inventory.ini -e @vars/site.yml
```

Số liệu nằm ở `http://<IP compute>:9000/metrics`.

## Các lệnh

| Lệnh | Việc làm |
|---|---|
| `precheck` | Kiểm biến, file Ceph, Docker, cổng, quyền libvirt. Không đổi gì trên compute |
| `pull` | Kéo image về mọi compute |
| `config` | Chỉ ghi file cấu hình |
| `deploy` | Ghi cấu hình, thử quyền, tạo hoặc thay container, kiểm số liệu. Chạy lại bao nhiêu lần cũng được |
| `check` | Kiểm exporter đang chạy |
| `stop` | Dừng container |
| `destroy` | Xoá container và thư mục cấu hình trên compute |

Thử một compute trước thì thêm `--limit <host>`.

## Tài liệu

| Trang | Nội dung |
|---|---|
| [Hướng dẫn triển khai](docs/deployment-guide.md) | Từng bước có giải thích: build, key Ceph, deploy, kiểm tra, nâng cấp, lỗi dễ gặp |
| [Biến cấu hình](docs/variables.md) | Các biến hay dùng và mặc định |
| [Build image](docs/build-image.md) | Biến khi build, chọn phiên bản Ceph, build qua proxy |
| [CHANGELOG](CHANGELOG.md) | Thay đổi theo phiên bản |

## Góp ý

Báo lỗi hoặc đề xuất qua Issues, gửi thay đổi qua Pull Request. Kèm phiên bản Ansible, Docker và kết quả `precheck`; nhớ xoá mật khẩu và key trước khi dán log.

## Giấy phép

[Apache License 2.0](LICENSE). Tác giả: Nguyen Huu Khoi.

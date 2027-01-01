# kolla-libvirt-exporter

Run [prometheus-libvirt-exporter](https://github.com/nguyenhuukhoi/prometheus-libvirt-exporter) (libvirt and Ceph RBD metrics) as a Kolla container on OpenStack compute nodes, driven by `kolla-ansible`. Documentation is in Vietnamese.

Playbook chạy exporter thành container Kolla trên các compute. Exporter cho Prometheus biết từng VM dùng bao nhiêu CPU, RAM, mạng, đĩa, và mỗi volume Ceph thật sự chiếm bao nhiêu dung lượng.

- Dùng lại module và role có sẵn của `kolla-ansible`, không sửa gì trong cây Kolla.
- Image do bạn tự build và đẩy lên registry của mình, chọn được phiên bản Ceph client.
- Thử quyền vào libvirt và Ceph trước khi thay container. Thử hỏng thì container đang chạy vẫn giữ nguyên.

## Chạy nhanh

Dành cho người đã có image trên registry và file Ceph trong `/etc/libvirt-exporter/`. Chưa có thì làm theo [hướng dẫn triển khai](docs/deployment-guide.md).

```bash
git clone -b <nhánh-hoặc-tag> https://github.com/nguyenhuukhoi/kolla-libvirt-exporter.git
cd kolla-libvirt-exporter
cp vars/site.example.yml vars/site.yml    # sửa registry, tag, cụm Ceph
export KOLLA_VENV=/opt/kolla-venv         # virtualenv của kolla-ansible

sudo -E ./libvirt-exporter.sh precheck -i ~/multinode -e @vars/site.yml
sudo -E ./libvirt-exporter.sh deploy   -i ~/multinode -e @vars/site.yml
```

Số liệu nằm ở `http://<IP compute>:9000/metrics`.

## Các lệnh

| Lệnh | Việc làm |
|---|---|
| `precheck` | Kiểm biến, file Ceph, cổng, quyền libvirt. Không đổi gì trên compute |
| `pull` | Kéo image về mọi compute |
| `config` | Chỉ ghi file cấu hình |
| `deploy` | Ghi cấu hình, thử quyền, tạo hoặc thay container, kiểm số liệu. Chạy lại bao nhiêu lần cũng được |
| `check` | Kiểm exporter đang chạy |
| `stop` | Dừng container |
| `destroy` | Xoá container và `/etc/kolla/libvirt-exporter` |

Thử một compute trước thì thêm `--limit <host>`.

## Tài liệu

| Trang | Nội dung |
|---|---|
| [Hướng dẫn triển khai](docs/deployment-guide.md) | Từng bước có giải thích: build, key Ceph, deploy, kiểm tra, nâng cấp, lỗi dễ gặp |
| [Biến cấu hình](docs/variables.md) | Các biến hay dùng và mặc định |
| [Build image](docs/build-image.md) | Biến khi build, chọn phiên bản Ceph |
| [CHANGELOG](CHANGELOG.md) | Thay đổi theo phiên bản |

## Góp ý

Báo lỗi hoặc đề xuất qua Issues, gửi thay đổi qua Pull Request. Kèm phiên bản Kolla-Ansible và kết quả `precheck`; nhớ xoá mật khẩu và key trước khi dán log.

## Giấy phép

[Apache License 2.0](LICENSE). Tác giả: Nguyen Huu Khoi.

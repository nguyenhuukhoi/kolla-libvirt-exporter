# Build image

Chạy trên máy có Docker và đã đăng nhập registry:

```bash
cd image
REGISTRY=harbor.example.com PUSH=yes ./build.sh
```

| Biến môi trường | Mặc định |
|---|---|
| `GIT_URL`, `GIT_REF` | repo `nguyenhuukhoi/prometheus-libvirt-exporter`, `feat/modernize-exporter` |
| `REGISTRY`, `NAMESPACE`, `IMAGE_NAME` | bắt buộc đặt, `openstack.kolla`, `libvirt-exporter` |
| `BASE_IMAGE` | `<registry>/<namespace>/prometheus-base:2026.1-ubuntu-noble` |
| `CEPH_VERSION` | rỗng = bản mặc định trong repo của `BASE_IMAGE`; `20.2.4` = đúng bản đó, không có trong repo của image nền thì tự lấy từ `download.ceph.com` |
| `CEPH_REPO` | rỗng = `https://download.ceph.com/debian-<bản>`; điền khi dùng mirror nội bộ (phải kèm `CEPH_VERSION`) |
| `TAG` | tự sinh `<bản>-ceph<bản Ceph>`, ví dụ `1.3.0-ceph20.2.4`. Commit nằm trong label `org.opencontainers.image.revision` của image |

Dockerfile này khác Dockerfile trong repo exporter: nó dựa trên image nền Kolla, vì `kolla_container` không có tuỳ chọn `--user`, `--read-only` hay `--cap-drop` như hướng dẫn Docker trong `install-docker.md`. Role không chạy được với image build từ Dockerfile gốc. User trong image là `prometheus` (42472), trùng UID trong `nova_libvirt`.

Chọn bản Ceph client:

```bash
REGISTRY=harbor.example.com ./build.sh                        # theo image nền (20.2.0 với Kolla 2026.1)
REGISTRY=harbor.example.com CEPH_VERSION=20.2.4 ./build.sh    # bản chỉ định
```

Bản chỉ định phải có gói cho hệ điều hành của image nền (Ubuntu 24.04 `noble`), không có thì build dừng và báo lỗi. Key Ceph dạng `Ag…` (aes256k) cần client từ 20.2.4.


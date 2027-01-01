# Build image

Chạy trên máy có Docker và đã đăng nhập registry. Biến phải đứng trước `./build.sh`.

## Ví dụ

```bash
cd image

# 1. Ceph client theo image nền (20.2.0 với Kolla 2026.1)
REGISTRY=harbor.example.com PUSH=yes ./build.sh

# 2. Ceph client bản chỉ định
REGISTRY=harbor.example.com CEPH_VERSION=20.2.4 PUSH=yes ./build.sh

# 3. Chỉ định cả exporter lẫn Ceph client, tự đặt tag
REGISTRY=harbor.example.com \
  GIT_REF=f1bb8220fafa8a3bbde17269d0effe5d039de009 \
  CEPH_VERSION=20.2.4 \
  TAG=1.3.0-f1bb822-ceph20.2.4 \
  PUSH=yes ./build.sh
```

- `CEPH_VERSION` phải có gói cho hệ điều hành của image nền (Ubuntu 24.04 `noble`), không có thì build dừng và báo lỗi. Key Ceph dạng `Ag…` (aes256k) cần client từ 20.2.4.
- `GIT_REF` nhận nhánh, tag hoặc commit đủ 40 ký tự. Commit rút gọn như `f1bb822` sẽ báo `couldn't find remote ref`.
- Hai commit có cùng số bản sẽ sinh ra cùng một tag và ghi đè nhau trên registry. Khi chỉ định commit thì đặt `TAG` riêng như ví dụ 3.

## Chọn phiên bản từ repo chính thức của Ceph

Xem các bản chọn được, tức là bản có gói cho Ubuntu 24.04 `noble`:

```bash
for v in $(curl -s https://download.ceph.com/ | grep -oE 'debian-(19|20|21)\.[0-9]+\.[0-9]+' | sort -Vu); do
  curl -fsI -o /dev/null "https://download.ceph.com/$v/dists/noble/Release" 2>/dev/null && echo "${v#debian-}"
done
```

Ngày 2027-01-01 có: 20.1.0, 20.1.1, 20.2.1, 20.2.2, 20.2.4, 20.2.5, 20.2.6, 21.1.0, 21.1.1, 21.1.2, 21.2.0, 21.2.1, 21.2.2. Số giữa là `2` mới là bản ổn định, `1` là bản thử (RC).

Chọn một bản rồi điền vào `CEPH`:

```bash
CEPH=20.2.4    # hoặc 21.2.2, ...

REGISTRY=harbor.example.com \
  CEPH_VERSION=$CEPH \
  CEPH_REPO=https://download.ceph.com/debian-$CEPH \
  PUSH=yes ./build.sh
```

Log build phải có dòng `Adding Ceph repository https://download.ceph.com/debian-20.2.4 (noble)`.

Bỏ `CEPH_REPO` thì build tìm trong repo của image nền trước, không có mới sang `download.ceph.com`. Ví dụ 19.2.3 có trong repo Ubuntu nên sẽ lấy bản Ubuntu đóng gói.

## Biến môi trường

| Biến | Mặc định |
|---|---|
| `GIT_URL`, `GIT_REF` | repo `nguyenhuukhoi/prometheus-libvirt-exporter`, `feat/modernize-exporter` |
| `REGISTRY`, `NAMESPACE`, `IMAGE_NAME` | bắt buộc đặt, `openstack.kolla`, `libvirt-exporter` |
| `BASE_IMAGE` | `<registry>/<namespace>/prometheus-base:2026.1-ubuntu-noble` |
| `CEPH_VERSION` | rỗng = bản mặc định trong repo của `BASE_IMAGE`; `20.2.4` = đúng bản đó, không có trong repo của image nền thì tự lấy từ `download.ceph.com` |
| `CEPH_REPO` | rỗng = `https://download.ceph.com/debian-<bản>`; điền khi dùng mirror nội bộ (phải kèm `CEPH_VERSION`) |
| `TAG` | tự sinh `<bản>-ceph<bản Ceph>`, ví dụ `1.3.0-ceph20.2.4`. Commit nằm trong label `org.opencontainers.image.revision` của image |

Dockerfile này khác Dockerfile trong repo exporter: nó dựa trên image nền Kolla, vì `kolla_container` không có tuỳ chọn `--user`, `--read-only` hay `--cap-drop` như hướng dẫn Docker trong `install-docker.md`. Role không chạy được với image build từ Dockerfile gốc. User trong image là `prometheus` (42472), trùng UID trong `nova_libvirt`.

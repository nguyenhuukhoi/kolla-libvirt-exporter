# Changelog

## Chưa phát hành

- Role và lệnh `libvirt-exporter.sh` để chạy prometheus-libvirt-exporter thành container Kolla.
- Script build image trên nền Kolla, chọn được phiên bản Ceph client bằng `CEPH_VERSION`.
- Thu thập dung lượng RBD từ một hoặc nhiều cụm Ceph.
- Hỗ trợ mật khẩu (basic auth) và HTTPS qua `web.yml`, dùng `.crt` và `.key` hoặc một file `.pem`. Image có sẵn `htpasswd` và `openssl`.

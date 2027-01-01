# Changelog

## Chưa phát hành

- Role và lệnh `libvirt-exporter.sh` để chạy prometheus-libvirt-exporter thành container Docker, chỉ cần Ansible và collection `community.docker`.
- Script build image trên nền `ubuntu:24.04`, chọn được phiên bản Ceph client bằng `CEPH_VERSION`.
- Thu thập dung lượng RBD từ một hoặc nhiều cụm Ceph.
- Hỗ trợ mật khẩu (basic auth) và HTTPS qua `web.yml`, dùng `.crt` và `.key` hoặc một file `.pem`. Image có sẵn `htpasswd` và `openssl`.

Khác với commit `a0b6005` trở về trước: không còn dùng `kolla-ansible` hay image nền Kolla. Container đổi tên từ `libvirt_exporter` thành `libvirt-exporter`; đang chạy bản cũ thì `destroy` bằng bản cũ trước khi `deploy` bản này.

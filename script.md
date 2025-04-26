# script mô tả về quá trình thực hiện ci pipeline trên gitlab
## yêu cầu thực hiện :
=> phải có đủ 4 stage là setup for code; build code bằng maven; deploy environment; deployversion
- thực hiện từng docker riêng biệt
- biên dịch code bằng maven
- database bằng mariadb
- backend bằng openjdk
- frontend bằng nginx


## yêu cầu ở từng Stages:
### setup for code: chuẩn bị môi trường cho các giai đoạn sau
- kiểm tra kéo các images : nếu chưa thì thực hiện kéo, có rồi thì thông báo
- kiểm thử về docker network : chưa có thì tạo
### build code bằng maven: thực hiện biên dịch mã nguồn bằng container maven
- thực hiện chạy container maven để biên dịch code
- xong thì xóa containercontainer
### deploy environment: thực hiện chạy các container gồm database, backend, frontend
- thực hiện thiết lập các file cần thiết ngoài mã nguồn
- thực hiện chạy container
### deploy version: thực hiện kiểm thử health check và thông báo
- tạo hàm kiểm thử và chạy
- thông báo tên và ứng dụng

# Tiếp theo
## điều chỉnh dev
 - Waterpoint Agile DevOps. 
 - Quy trình của dự án roles của dự án khác với roles của Gitlab.
 - Phân quyền chạy pipeline => Điều kiện chạy pipeline => User có quyền Maintain push lên + tag => chạy không thì thôi => Dev.
 - Logic lại pipeline => Mutil Version. 
 - Biến => điều chỉnh biến, format chuẩn, kiểm tra lại => Những biến nào set cứng, biến nào dynamic. biến nào dùng biến nào loại bỏ được. Ẩn Variables khỏi Dev.
 - Chạy nhiều version kiểm tra thử.
## Pipeline staging
=> Đọc hiểu quy trình
 - Xác định logic staging => Có những gì, nên làm những gì, thứ tự những gì ? Các stage tương tích với nhau.
 - Lựa chọn chiến lược: chiến lược cho từng stage.
 - Lựa chọn tool, cấu trúc pipeline => Tool gì làm gì ? tại sao chọn tool đó, tại sao dùng tool đó trong pipeline. Cấu trúc, triển khai những gì, cái gì auto chạy cái gì manual, cái gì đủ điều kiện mới chạy, .....
 - Xây dựng pipeline.
 - Chạy thử với nhiều vervion.
=> Báo cáo tự động => Match quy trình
### Thử blue green, anary trên staging

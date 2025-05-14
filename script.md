# Pipeline staging
=> Đọc hiểu quy trình
 - Xác định logic staging => Có những gì, nên làm những gì, thứ tự những gì ? Các stage tương tích với nhau.
 - Lựa chọn chiến lược: chiến lược cho từng stage.
 - Lựa chọn tool, cấu trúc pipeline => Tool gì làm gì ? tại sao chọn tool đó, tại sao dùng tool đó trong pipeline. Cấu trúc, triển khai những gì, cái gì auto chạy cái gì manual, cái gì đủ điều kiện mới chạy, .....
 - Xây dựng pipeline.
 - Chạy thử với nhiều vervion.
> Báo cáo tự động => Match quy trình
### Thử blue green, anary trên staging

## tổng hợp yêu cầu ở giai đoạn staging:
 - cấu hình phần cứng, phần mềm, dữ liệu (sao chép từ production đã được ẩn danh)
 - kiểm tra hiệu năng, bảo mật và tích hợp
 - mô phỏng môi trường production. nhằm kiểm tra và đánh giá ứng dụng
 - mô phỏng triển khai trên nhiều server
> đảm bảo các tính năng mới, bản sửa lỗi hoặc cập nhật không gây lỗi khi đưa lên production

# các thông tin có sẵn
- có thông tin:
  - mã nguồn triển khai ứng dụng
  - file setup cho các dịch vụ đi kèm: Frontend, Database
  - images triển khai ứng dụng: Backend, Frontend, Database

- cần thực hiện:
  1. thực hiện cài đặt, cấu hình môi trường
  2. kiểm tra mã nguồn đã triển khai ứng dụng
  3. kiểm tra các image cần cho triển khai ứng dụng
  4. đóng gói ứng dụng thành image, đẩy lên repository
  5. thực hiện triển khai ứng dụng với image được build
  6. thực hiện kiểm thử tải (Load performance), và chờ kiểm thử thủ công
  7. thông báo phiên bản và triển khai phiên bản mới lên.

## phương án triển khai pipeline
 - triển khai Database bằng Daemon
 - triển khai Backend và Frontend bằng docker
 - chạy các kiểm thử, và quét bảo mật bằng docker container
 > phản ánh đúng trạng thái của Production, giúp phát hiện lỗi tiềm ẩn, hỗ trợ kiểm thử tích hợp và hiệu năng

## chiến lược triển khai: thực thi tự động khi code được merge và tag thành công
### ***các Stages trong pipeline***
**1. Build Environment:** Setup môi trường Docker
- cập nhật và cài đặt môi trường docker
- kiểm tra dựa trên listimages.txt và registry để thực hiện kéo các image cần thiết

=> đảm bảo việc deploy lên server mới hay cũ thì dự án đều có đầy đủ những package, images cần thiết để deploy ứng dụng
> thực hiện tự động

**2. Sercurity Detection Source code:** quét Source code để tìm các lỗ hổng có nguy cơ bảo mật thường thấy
- lỗ hỏng bảo mật (vuln) trong các dependency
- cấu hình sai có thể gây rủi ro
- dữ liệu nhạy cảm như API Key, mật khẩu

=> đảm bảo rằng mã nguồn không xuất hiện các lỗ hổng, rủi ro bảo mật
> thực hiện tự động

**3. Sercurity Detection - Scan Base Images-Dockerfiles:**
- thực hiện quét bảo mật với các docker images trong listimages.txt

=> đảm bảo các images được dùng để triển khai ứng dụng không bị lợi dụng bởi kẻ tấn công
> thực hiện tự động

**4. Build Images-Push Images to Registry:**
- tiến hành đóng gói ứng dụng thành docker images để triển khai môi trường khác nhau
- sau khi build, tạo các file bảo mật như SBOM,... để kiểm tra lại khi triển khai lên môi trường mới

=> sau khi hoàn tất các bước chuẩn bị ta sẽ push image lên registry để lưu trữ image và tiến hành triển khai
> thực hiện tự động tạo images, còn việc đẩy image cần tương tác thủ công. đảm bảo image đã được tạo hoàn tất

**5. Deploy Environment:**
- thực hiện triển khai lên môi trường staging dựa vào docker images đã tạo ra trước đó
> tương tác thủ công, xác nhận xem có xóa các docker cũ hay không

**6. DAST - Auto performance test:**
- tạo các bài kiểm tra về sức chịu tải cho ứng dụng

=> có được thông tin dành cho mức chịu tải cho ứng dụng ở môi trường production
> thực hiện tương tác thủ công, đảm bảo tình trạng của docker container thì mới chạy

**7. UAT - Manual Testing:**
- dừng pipeline và thông báo hoàn tất triển khai dành cho kiểm thử thủ công đến nhóm Quality Control

=> nhóm QC sẽ tiến hành kiểm tra thủ công và xác nhận để pipeline tiếp tục
> thực hiện tương tác thủ công

**8. Release Version:**
- thực hiện thông báo Version đã sẳn sàng để Merge to main cho version hiện tại với sự can thiệp từ người dùng

=> nhằm triển khai lên môi trường production
> thực hiện tự động

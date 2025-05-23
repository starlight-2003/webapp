# Pipeline staging
=> Đọc hiểu quy trình
 - ***Xác định logic staging =>***
 -  `Có những gì`, 
 -  `nên làm những gì` => `thứ tự những gì ?` 
 - `Lựa chọn chiến lược: chiến lược cho từng stage.`

 - `Lựa chọn tool, cấu trúc pipeline` => **Tool gì làm gì ? tại sao chọn tool đó, tại sao dùng tool đó trong pipeline. Cấu trúc, triển khai những gì, cái gì auto chạy cái gì manual, cái gì đủ điều kiện mới chạy**, .....
 - `Xây dựng pipeline.`
 - `Chạy thử với nhiều vervion.`
> Báo cáo tự động => Match quy trình
Bảo trì,

>Thử blue green, anary trên staging

## tổng hợp yêu cầu ở giai đoạn staging:
 - cấu hình phần cứng, phần mềm, dữ liệu (sao chép từ production đã được ẩn danh)
 - kiểm tra hiệu năng, bảo mật và tích hợp
 - mô phỏng môi trường production. nhằm kiểm tra và đánh giá ứng dụng
 - mô phỏng triển khai trên nhiều server
=> đảm bảo các tính năng mới, bản sửa lỗi hoặc cập nhật không gây lỗi khi đưa lên production
## question for multi-version staging:
 - `máy chủ: phiên bản mới có hoạt động trên máy chủ không`
 - `mã nguồn: liệu rằng các mã nguồn mới có hoạt động không? có quay lại phiên bản cũ được không`
 - `quy trình: quy trình triển khai có hoạt động không?`
 - `giám sát: giám sát còn hoạt động không? có cần điều chỉnh đựa trên mã nguồn mới không?`
 - `phần mềm: ứng dụng có hoạt động như mong đợi hay không?`
## Question for monitor
## Question for rollback
# xác định Logic Staging: mô phỏng Production -> quy trình hoạt động của ứng dụng
## 1. có những gì?
### thông tin: đối với ứng dụng
  - mã nguồn ứng dụng: java
> những gì đã có
  - file config (những file không thay thế được): 
    - pom.xml: biên dịch ứng dụng -> tạo file "shoe-ShopingCart-0.0.1-SNAPSHOT.jar"
    - application.properties: thiết lập kết nối Database -> chỉnh sửa URL, username, password
  - database: cơ sở dữ liệu sao chép từ production
    - mariadb
  - công cụ: docker quản lý các container công cụ
    - openjdk container -> chạy ứng dụng với file .jar
    - nginx container -> chạy phần frontend kết nối tới backend
  - môi trường: máy ảo VM
    - hệ điều hành: linux ubuntu
    - service: MySQL, docker
    - docker registry: 10.6.18.16
    - 
## 2. Làm những gì để triển khai ứng dụng? Ứng dụng triển khai thế nào ? Ứng dụng cần yêu cầu gì để chạy ?
version 1: triển khai ứng dụng
  - triển khai database
    - Daemon Service
  - Build ứng dụng và Lưu trữ trên Registry
    - chỉnh sửa các file config => Các kết nối, Secret, ....
    - biên dịch ứng dụng => maven => file "shoe-ShopingCart-0.0.1-SNAPSHOT.jar"
    - lưu trữ => phiên bản cụ thể => registry 10.6.18.16
  - triển khai ứng dụng
    - triển khai backend => openjdk => chạy file .jar đã có
    - triển khai frontend => nginx
  - kiểm thử theo Document
    - kiểm thử load performance
    - kiểm thử thủ công
  - thông báo và xác nhận phiên bản hoạt động
    - gửi thông báo 
    - triển khai lại từ đầu tới cuối => build, bảo mật và lưu trữ
### life circle of deploy application:
** => `BackUp` => `Build` > `Stop App` => `Run App` => `Start new round` => `Check` => `CI/CD` =>**

## 3. Thứ tự những gì? Tích hợp thế nào ? 
Version 1: triển khai ứng dụng
  <!-- - Scan Securyti
  -   - Scan code
  -   - Scan base images
  -   - Scan BOM
  - build ứng dụng
  -   - Scan Images
  -   - Push Registry
  - triển khai ứng dụng
  -   - Backup : config, DB,.....
  -   - Stop ứng dụng && Run ứng dụng
  -   - Giám sát quá trình build có lỗi hay không
  -   - Build hoàn tất => kiểm tra app hoạt động chưa
  - kiểm thử tải và kiểm thử thủ công
  -   - QA: DAST, QAcheck
  - thông báo và xác nhận phiên bản hoạt động -->
  - **triển khai database**: thực hiện thủ công
    - Daemon Service => mariadb
  - **Build và lưu trữ**
    - chỉnh sửa các file config => `Các kết nối`, `Secret`, ....
    - biên dịch ứng dụng => `maven` => file "shoe-ShopingCart-0.0.1-SNAPSHOT.jar"
    - lưu trữ => phiên bản cụ thể => registry 10.6.18.16
  - **triển khai ứng dụng**
    - triển khai backend => openjdk => chạy file .jar đã có
    - triển khai frontend => nginx
  - **thông báo và xác nhận phiên bản hoạt động**
    - gửi thông báo 
    - triển khai lại từ đầu tới cuối => `Build`, `Lưu trữ`

Version 2: triển khai, kiểm thử và bảo mật
  <!-- - Scan Securyti
  -   - Scan code
  -   - Scan base images
  -   - Scan BOM
  -   - Scan SecetSecet
  - build ứng dụng
  -   - Scan Images
  -   - Push Registry
  - triển khai ứng dụng
  -   - Backup : config, DB,.....
  -   - Stop ứng dụng && Run ứng dụng
  -   - Giám sát quá trình build có lỗi hay không
  -   - Build hoàn tất => kiểm tra app hoạt động chưa
  - kiểm thử tải và kiểm thử thủ công
  -   - QA: DAST, QAcheck
  - Thông báo và xác nhận phiên bản hoạt động
  - Rollback
  -   - Restore : config, DB,...
  -   - Stop ứng dụng mới && Run ứng dụng cũ
  -   - Giám sát quá trình build có lỗi hay không
  -   - Build hoàn tất => kiểm tra app hoạt động chưa -->

Version 3: lựa chọn chiến lược triển khai cụ thể (blue/green hoặc canary,....)
  <!-- - Scan Securyti
  -   - Scan code
  -   - Scan base images
  -   - Scan BOM
  -   - Scan SecetSecet
  - build ứng dụng
  -   - Scan Images
  -   - Push Registry
  - triển khai ứng dụng
  -   - Backup : config, DB,.....
  -   - Stop ứng dụng && Run ứng dụng
  -   - Giám sát quá trình build có lỗi hay không
  -   - Build hoàn tất => kiểm tra app hoạt động chưa
  - kiểm thử tải và kiểm thử thủ công
  -   - QA: DAST, QAcheck
  - thông báo và xác nhận phiên bản hoạt động -->

## 4. Lựa chọn chiến lược: chiến lược cho từng stage.
Version 1: triển khai với môi trường docker
  - **Build ứng dụng**
    - Chỉnh sửa các thiết lập: `application.properties`
    - Biên dịch ứng dụng: `Dockerfile` => `build Image `
    
    => thực hiện tự động
  - **Lưu trữ ứng dụng**
    - lưu trữ => gắn tag cụ thể => đẩy lên 10.6.18.16

    => thực hiện thủ công -> xác nhận đẩy lên Registry
  - **triển khai ứng dụng**
    - triển khai backend => openjdk => chạy file .jar đã có
    - triển khai frontend => nginx

    => thực hiện tự động
  - **thông báo và xác nhận phiên bản hoạt động**
    - gửi thông báo 
    - triển khai lại từ đầu tới cuối => `Build`, `Bảo mật` và `Lưu trữ`
    => thực hiện thủ công
## 5. Pipeline => Biên dịch
Version 1:
<!-- Build Image:
      stage: build
      tags:
        - node116
      script:
        - sed -i "s/DB_HOST/$DB_HOST/g" $CI_PROJECT_DIR/shoeshop/src/main/resources/application.properties
        - sed -i "s/DB_USER/$db_User/g" $CI_PROJECT_DIR/shoeshop/src/main/resources/application.properties
        - sed -i "s/DB_PASS/$db_Pass/g" $CI_PROJECT_DIR/shoeshop/src/main/resources/application.properties
        - sed -i "s/shoeshop/$Database_Name/g" $CI_PROJECT_DIR/shoeshop/src/main/resources/application.properties
        - cd $CI_PROJECT_DIR/shoeshop

        - echo "Building Docker image"
        - $appBuildScript
        - $appSaveImage
        # kiểm tra ID image
        - docker images | grep $AppImage
        - docker image inspect $AppImage:$AppVersion | grep Id
        - cd ..
      when: manual
      manual_confirmation: "Are you sure you want to build the image?"
    Push Image:
      stage: push
      tags:
        - node116
      script:
        - echo "Pushing Docker image to registry"
        - docker tag $AppImage:$AppVersion $registry/$AppImage:$AppVersion
        - docker push $registry/$AppImage:$AppVersion
      when: manual
      manual_confirmation: "Are you sure you want to push the image to the registry?"
      needs:
        - Build Image
    Deploy Application:
      stage: deploy
      tags:
        - node116
      script:
        - echo "Deploying application to server"
        - $appRunScript
        - cd ..
        - sed -i "s/APP/$AppImage-$AppVersion/g" $CI_PROJECT_DIR/nginx/conf/default.conf
        - $frontendRunScript
    Release Version:
      stage: Notify
      tags:
        - node116
      script:
        - echo "Deployment application completed. Active version:${AppVersion}" -->
CICD => Monitor => Quản lý version => Quản lý SC =>  Cloud 
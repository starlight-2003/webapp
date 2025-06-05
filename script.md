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
# multi-version staging: blue/green
## mục đích:
  1. triển khai với Zero-Downtime
  2. giảm thiểu Downtime cho bảo trì
  3. có thể Rollback tới phiên bản khác

## file cấu hình nginx: là gì? tại sao? hoạt động thế nào? làm sao?
  - giao tiếp với backend thông qua cấu hình: HTTP
  - kết nối thông qua cổng: 8080, 8081
  - request truy cập -> gửi request tới backend -> thông qua tên container backend và cổng (hoặc ip của máy triển khai)

=> thiết lập thành 2 server với /Blue /Green
## cách triển khai Blue/Green bằng Nginx: 
  - tạo image ứng dụng
  - thiết lập kết nối tới đúng nginx
  - 
# Question for monitor

# Question for rollback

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
### version 1: triển khai ứng dụng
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

### Version 2: tích hợp kiểm thử và bảo mật
  - Scan bảo mật: tích hợp trivy
    - Scan mã nguồn: vuln; config; secret
    - Scan công cụ: maven; openjdk; nginx; grafana/k6; aquasec/trivy;....
  - Build ứng dụng: dùng docker
    - chỉnh sửa các file config => Các kết nối, Secret, ....
    - biên dịch ứng dụng => dùng Dockerfile => tạo image
    - Scan image vừa được tạo
  - Lưu trữ trên Registry:
    - gắn lại tag mới cho image
    - đẩy image lên => registry 10.6.18.16:5000/
  - triển khai ứng dụng: tạo container
    - triển khai container => image được build
    - triển khai frontend => nginx
  - kiểm thử theo kịch bản
    - kiểm thử load performance => file k6_script.js
    - kiểm thử thủ công => thông báo và chờ xác nhận
  - thông báo và xác nhận phiên bản triển khai
    - gửi thông báo 
    - triển khai lại từ đầu tới cuối => build, bảo mật và lưu trữ

### Version 3: chiến lược triển khai blue/green hoặc canary
  - Scan bảo mật: tích hợp trivy
    - Scan mã nguồn: vuln; config; secret
    - Scan công cụ: maven; openjdk; nginx; grafana/k6; aquasec/trivy;....
  - Build ứng dụng: dùng docker
    - chỉnh sửa các file config => Các kết nối, Secret, ....
    - biên dịch ứng dụng => dùng Dockerfile => tạo image
    - Scan image vừa được tạo
  - Lưu trữ trên Registry:
    - gắn lại tag mới cho image
    - đẩy image lên => registry 10.6.18.16:5000/
  - triển khai ứng dụng: tạo container
    - triển khai container => image được build
    - triển khai frontend => nginx
  - kiểm thử theo kịch bản
    - kiểm thử load performance => file k6_script.js
    - kiểm thử thủ công => thông báo và chờ xác nhận
  - thông báo và xác nhận phiên bản phát hành: 
    - xác định rõ phiên bản mới
    - triển khai phiên bản mới lên Blue environment
    - Test phiên bản: các kịch bản kiểm thử
    - chuyển đổi phiên bản triển khai: DNS switching, rolling update, 
      - Blue environment thành phiên bản phát hành
      - Green environment thành phiên bản nội bộ 
### full life circle of deploy application:
** => `BackUp` => `Build` > `Stop App` => `Run App` => `Start new round` => `Check` => `CI/CD` =>**

## 3. Thứ tự những gì? Tích hợp thế nào ? 
### Version 1: triển khai ứng dụng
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
    - Build ứng dụng thành docker Image => `Dockerfile`
      - biên dịch ứng dụng => `maven` => tạo file "shoe-ShopingCart-0.0.1-SNAPSHOT.jar"
      - chạy ứng dụng => `openjdk` => chạy file "shoe-ShopingCart-0.0.1-SNAPSHOT.jar"
    - lưu trữ => phiên bản cụ thể => registry 10.6.18.16
  - **triển khai ứng dụng**
    - tạo container với image đã tạo
    - triển khai frontend => nginx
  - **thông báo và xác nhận phát hành phiên bản**
    - gửi thông báo

### Version 2: triển khai, kiểm thử và bảo mật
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
  - **Scan mã nguồn và công cụ** : dùng `trivy`
    - Scan mã nguồn => `vuln`, `config`, `Secret`
    - Scan công cụ => `HIGH`, `CRITICAL`
  - **Build và lưu trữ**
    - chỉnh sửa các file config => `Các kết nối`, `Secret`, ....
    - Build ứng dụng thành docker Image => `Dockerfile` => flag --no-cache
      - biên dịch ứng dụng => `maven` => tạo file "shoe-ShopingCart-0.0.1-SNAPSHOT.jar"
      - chạy ứng dụng => `openjdk` => chạy file "shoe-ShopingCart-0.0.1-SNAPSHOT.jar"
    - Scan image với trivy -> đảm bảo không có lỗ hổng
    - lưu trữ => phiên bản cụ thể => registry 10.6.18.16
  - **triển khai ứng dụng**
    - triển khai backend => openjdk => chạy file .jar đã có
    - triển khai frontend => nginx
  - **kiểm thử**
    - DAST: kiểm thử tải
      - tạo file k6_script.js 
      - chạy file -> mô phỏng lượt truy cập
    - UAT: kiểm thử thủ công
      - gửi thông báo đến ứng dụng
  - **thông báo và xác nhận phát hành phiên bản**
    - gửi thông báo 
    - triển khai lại từ đầu tới cuối => `Build`, `kiểm thử`, `Lưu trữ`

### Version 3: lựa chọn chiến lược triển khai cụ thể (blue/green hoặc canary,....)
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
  - **Scan mã nguồn và công cụ** : dùng `trivy`
    - Scan mã nguồn => `vuln`, `config`, `Secret`
    - Scan công cụ => `HIGH`, `CRITICAL`
  - **Build và lưu trữ**
    - chỉnh sửa các file config => `Các kết nối`, `Secret`, ....
    - Build ứng dụng thành docker Image => `Dockerfile` => flag --no-cache
      - biên dịch ứng dụng => `maven` => tạo file "shoe-ShopingCart-0.0.1-SNAPSHOT.jar"
      - chạy ứng dụng => `openjdk` => chạy file "shoe-ShopingCart-0.0.1-SNAPSHOT.jar"
    - Scan image với trivy -> đảm bảo không có lỗ hổng
    - lưu trữ => phiên bản cụ thể => registry 10.6.18.16
  - **triển khai ứng dụng**
    - triển khai backend => triển khai trên máy còn lại(Blue\Green)
    - triển khai frontend => thiết lập config => chỉnh sửa cổng truy cập
  - **kiểm thử**
    - DAST: kiểm thử tải
      - tạo file k6_script.js 
      - chạy file -> mô phỏng lượt truy cập
    - UAT: kiểm thử thủ công
      - gửi thông báo đến ứng dụng
  - **thông báo và xác nhận phát hành phiên bản**
## 4. Lựa chọn chiến lược: chiến lược cho từng stage.
### Version 1: triển khai với môi trường docker
  - **Build ứng dụng**: dùng Dockerfile
    - Chỉnh sửa các thiết lập: `application.properties`
    - Biên dịch ứng dụng: `Dockerfile` => `build Image `
    
    => thực hiện tự động
  - **Lưu trữ ứng dụng**: đẩy lên registry
    - lưu trữ => gắn tag cụ thể => đẩy lên 10.6.18.16

    => thực hiện thủ công -> xác nhận đẩy lên Registry
  - **triển khai ứng dụng**: chạy container
    - triển khai backend => openjdk => chạy file .jar đã có
    - triển khai frontend => nginx

    => thực hiện tự động
  - **thông báo và xác nhận phiên bản hoạt động**:gửi thông báo
    - gửi thông báo 
    - triển khai lại từ đầu tới cuối => `Build`, `Bảo mật` và `Lưu trữ`
    => thực hiện thủ công

### Version 2: tích hợp trivy, K6 vào pipeline 
- **Scan bảo mật**: dùng trivy để quét bảo mật
  - Scan bảo mật với mã nguồn: `vuln`, `Config`, `Secret`
  - Scan bảo mật với công cụ: `HIGH`, `CRITICAL`
  
  => thực hiện tự động
- **Build Image ứng dụng**: Dùng Dockerfile
  - Chỉnh sửa các thiết lập: `application.properties`
  - Biên dịch ứng dụng: `Dockerfile` => `build Image `
  - Scan bảo mật với Image được Build
  
  => thực hiện tự động
- **Lưu trữ ứng dụng**: đẩy lên registry
  - lưu trữ => gắn tag cụ thể => đẩy lên 10.6.18.16

  => xác nhận thủ công -> xác nhận đẩy lên Registry
- **triển khai ứng dụng**: chạy container
  - triển khai backend => openjdk => chạy file .jar đã có
  - triển khai frontend => nginx

  => xác nhận thủ công
- **kiểm thử**: dùng K6 thực hiện Load Performance Test
  - kịch bản kiểm thử -> tạo file k6_script.js
  - thực hiện thông báo -> kiểm thử thủ công

  => thực hiện tự động, gửi thông báo
- **thông báo và xác nhận phiên bản hoạt động**: gửi thông báo và thực hiện lại build, scan và Push
  - gửi thông báo
  - triển khai lại từ đầu tới cuối => `Build`, `Bảo mật` và `Lưu trữ`
  => xác thực thủ công

### Version 3: chiến lược triển khai Blue/Green
- **Scan bảo mật**: dùng trivy để quét bảo mật
  - Scan bảo mật với mã nguồn: `vuln`, `Config`, `Secret`
  - Scan bảo mật với công cụ: `HIGH`, `CRITICAL`
  
  => thực hiện tự động
- **Build Image ứng dụng**: Dùng Dockerfile
  - Chỉnh sửa các thiết lập: `application.properties`
  - Biên dịch ứng dụng: `Dockerfile` => `build Image `
  - Scan bảo mật với Image được Build
  
  => thực hiện tự động
- **Lưu trữ ứng dụng**: đẩy lên registry
  - lưu trữ => gắn tag cụ thể => đẩy lên 10.6.18.16

  => xác nhận thủ công -> xác nhận đẩy lên Registry
- **triển khai ứng dụng**: chạy container
  - triển khai backend => triển khai ứng dụng trên máy còn lại
  - triển khai frontend => thiết lập config => chỉnh sửa cổng truy cập => triển khai nginx

  => xác nhận thủ công
- **kiểm thử**: dùng K6 thực hiện Load Performance Test
  - kịch bản kiểm thử -> tạo file k6_script.js
  - thực hiện thông báo -> kiểm thử thủ công

  => thực hiện tự động, gửi thông báo
- **thông báo và xác nhận phiên bản hoạt động**: gửi thông báo và thực hiện lại build, scan và Push
  - gửi thông báo
  - triển khai lại từ đầu tới cuối => `Scan`, `Build`, `Bảo mật` và `Lưu trữ`
  => xác thực thủ công
## 5. Pipeline => Biên dịch
Version 1: triển khai ứng dụng cơ bản
  <!--Build Image:
        stage: build
        tags:
          - node116
        script:
          - sed -i "s/DB_HOST/$DB_HOST/g" $CI_PROJECT_DIR/shoeshop/src/main/resources/application.properties
          - sed -i "s/DB_USER/$dbUser/g" $CI_PROJECT_DIR/shoeshop/src/main/resources/application.properties
          - sed -i "s/DB_PASS/$dbPass/g" $CI_PROJECT_DIR/shoeshop/src/main/resources/application.properties
          - sed -i "s/shoeshop/$Database_Name/g" $CI_PROJECT_DIR/shoeshop/src/main/resources/application.properties
          - cat $CI_PROJECT_DIR/shoeshop/src/main/resources/application.properties
          - cd $CI_PROJECT_DIR/shoeshop
          - echo "Building Docker image"
          - $appBuildScript
          - cd ..
      Push Image:
        stage: push
        tags:
          - node116
        script:
          - echo "Pushing Docker image to registry"
          - docker tag $AppImage:$AppVersion 10.6.18.16:5000/$AppImage:$AppVersion
          - docker push 10.6.18.16:5000/$AppImage:$AppVersion
        needs:
          - Build Image
      Deploy Application:
        stage: deploy
        tags:
          - node116
        script:
          - echo "Deploying application to server"
          - docker rm -f $AppImage-$AppVersion
          - $appRunScript
          - cd ..
          - sed -i "s/APP/$AppImage-$AppVersion/g" $CI_PROJECT_DIR/nginx/conf/default.conf
          - docker rm -f $frontendName
          - $frontendRunScript
        when: manual
        manual_confirmation: "Are you sure you want to deploy the application?"
      Release Version:
        stage: Notify
        tags:
          - node116
        script:
          - echo "Deployment application completed. Active version:${AppVersion}" -->

Version 2: tích hợp trivy và k6
<!-- workflow:
      rules: 
        - if: '$CI_PIPELINE_SOURCE == "push" && $CI_COMMIT_BRANCH == "staging"' # && $GITLAB_USER_LOGIN == "test"'
          when: always
        - when: never

    Sercurity Detection Source code:
      stage: Security
      tags:
        - node116
      script:
        - echo "Running security scan on source code"
        - rm -rf $CI_PROJECT_DIR/trivy-cache/*
        #- docker run --rm -v $CI_PROJECT_DIR/trivy-cache:/root/.cache/trivy $registry/aquasec/trivy:latest image --download-db-only
        #- docker run --rm  -v $CI_PROJECT_DIR/shoeshop:/app -v $CI_PROJECT_DIR/trivy-cache:/root/.cache/trivy $registry/aquasec/trivy fs /app --scanners vuln,secret,misconfig --no-progress --skip-dirs .git,vendor --skip-db-update
        #- docker run --rm -v $CI_PROJECT_DIR/shoeshop:/app -v $CI_PROJECT_DIR/trivy-cache:/root/.cache/trivy $registry/aquasec/trivy fs /app --scanners vuln,secret,config  --no-progress --skip-dirs .git,vendor --skip-db-update
        - trivy fs $CI_PROJECT_DIR/shoeshop --scanners vuln,secret,misconfig --no-progress --skip-dirs .git,vendor

    Sercuity Detection - Scan Base Images:
      stage: Security-Base-Images
      tags:
        - node116 
      script:
        - echo "Running security scan on base images"
        #- docker run --rm -v $(pwd)/listimages.txt:/listimages.txt -v $CI_PROJECT_DIR/trivy-cache:/root/.cache/trivy  --entrypoint sh $registry/aquasec/trivy -c 'while read image; do /usr/local/bin/trivy image --severity HIGH,CRITICAL --no-progress --skip-db-update "$image"; done < /listimages.txt'
        - |
          while IFS= read -r image || [ -n "$image"]; do
            echo "Scanning image: $registry/$image"
            trivy image --severity HIGH,CRITICAL --no-progress --skip-db-update "$registry/$image"
          done < $CI_PROJECT_DIR/listimages.txt
    Build Image:
      stage: build
      tags:
        - node116
      script:
        - sed -i "s/DB_HOST/$DB_HOST/g" $CI_PROJECT_DIR/shoeshop/src/main/resources/application.properties
        - sed -i "s/DB_USER/$dbUser/g" $CI_PROJECT_DIR/shoeshop/src/main/resources/application.properties
        - sed -i "s/DB_PASS/$dbPass/g" $CI_PROJECT_DIR/shoeshop/src/main/resources/application.properties
        - sed -i "s/shoeshop/$Database_Name/g" $CI_PROJECT_DIR/shoeshop/src/main/resources/application.properties
        - cd $CI_PROJECT_DIR/shoeshop
        - echo "Building Docker image"
        - $appBuildScript
        #- docker run --rm  -v $CI_PROJECT_DIR/trivy-cache:/root/.cache/trivy $registry/aquasec/trivy image --severity CRITICAL,HIGH --skip-db-update $AppImage:$AppVersion
        - trivy image --severity CRITICAL,HIGH --skip-db-update $AppImage:$AppVersion
    Push Image:
      stage: push
      tags:
        - node116
      script:
        - echo "Pushing Docker image to registry"
        - docker tag $AppImage:$AppVersion $registry/$AppImage:$AppVersion
        - docker push $registry/$AppImage:$AppVersion
      needs:
        - Build Image
    Deploy Application:
      stage: deploy
      tags:
        - node116
      script:
        - echo "Deploying application to server"
        - docker rm -f $AppImage-$AppVersion
        - $appRunScript
        - cd ..
        - sed -i "s/APP/$AppImage-$AppVersion/g" $CI_PROJECT_DIR/nginx/conf/default.conf
        - docker rm -f $frontendName
        - $frontendRunScript
      when: manual
      manual_confirmation: "Are you sure you want to deploy the application?"
    DAST - Auto performance test:
      stage: DAST
      dependencies:
        - Deploy Application
      tags:
        - node116
      script:
        - echo "Running DAST scan"
        - sed -i "s/APP/$AppImage/g" $CI_PROJECT_DIR/k6_script.js
        - docker run --rm  -i $registry/grafana/k6:latest run - < $CI_PROJECT_DIR/k6_script.js
      needs:
        - Deploy Application
    UAT - Manual testing:
      stage: UAT
      tags:
        - node116
      script:
        - echo "Running UAT tests"
      when: manual
    Release Version:
      stage: Notify
      tags:
        - node116
      script:
        - echo "Deployment application completed. Active version:${AppVersion}"
        - echo "Building images for Production..."
        - sed -i "s/DB_HOST/$DB_HOST/g" $CI_PROJECT_DIR/shoeshop/src/main/resources/application.properties
        - sed -i "s/DB_USER/$dbUser/g" $CI_PROJECT_DIR/shoeshop/src/main/resources/application.properties
        - sed -i "s/DB_PASS/$dbPass/g" $CI_PROJECT_DIR/shoeshop/src/main/resources/application.properties
        - sed -i "s/shoeshop/$Database_Name/g" $CI_PROJECT_DIR/shoeshop/src/main/resources/application.properties

        - cd $CI_PROJECT_DIR/shoeshop
        - $appBuildScript

        - echo "Running security scan on base images"
        #- docker run --rm -v $CI_PROJECT_DIR/trivy-cache:/root/.cache/trivy $registry/aquasec/trivy image --severity CRITICAL,HIGH --skip-db-update $AppImage:$AppVersion
        - trivy image --severity CRITICAL,HIGH --skip-db-update $AppImage:$AppVersion

        - echo "Pushing Docker image to registry"
        - docker tag $AppImage:$AppVersion $registry/$AppImage:$AppVersion
        - docker push $registry/$AppImage:$AppVersion
      when: manual
      manual_confirmation: "Are you sure you want to release the version:$AppVersion"
      allow_failure: true -->

Version 3: chiến lược triển khai
<!-- stages:
   - Security
   - Security-Base-Images
   - build
   - push
   - deploy
   - DAST
   - UAT
   - Release
  variables:
    DB_HOST: "10.6.5.116"
    AppImage: "shoeshop"
    frontendName: "nginx"
    CICD_Network: "CICD_Network"
    frontend_http_Port: "80"
    frontend_https_Port: "443"
    New_Port: "8080"
    Old_Port: "8081"
    appBuildScript: "docker build -t $AppImage:$AppVersion -f Dockerfile ."
    appRunScript: "docker run -d --name $AppImage-$AppVersion --restart always -p $New_Port:8080 --network $CICD_Network $AppImage:$AppVersion"
    frontendRunScript: "docker run -d --name $frontendName --restart always -p $frontend_http_Port:80 -p $frontend_https_Port:443 -v $CI_PROJECT_DIR/nginx/conf:/etc/nginx/conf.d:ro --network $CICD_Network $registry/nginx"

  workflow:
  rules:
    - if: '$CI_PIPELINE_SOURCE == "push" && $CI_COMMIT_BRANCH == "staging"' # && $GITLAB_USER_LOGIN == "test"'
      when: always
    - when: never

  Security Detection Source code:
    stage: Security
    tags:
      - node116
    script:
      - echo "Running security scan on source code"
      - rm -rf $CI_PROJECT_DIR/trivy-cache/*
      #- docker run --rm -v $CI_PROJECT_DIR/trivy-cache:/root/.cache/trivy $registry/aquasec/trivy:latest image --download-db-only
      #- docker run --rm  -v $CI_PROJECT_DIR/shoeshop:/app -v $CI_PROJECT_DIR/trivy-cache:/root/.cache/trivy $registry/aquasec/trivy fs /app --scanners vuln,secret,misconfig --no-progress --skip-dirs .git,vendor --skip-db-update
      #- docker run --rm -v $CI_PROJECT_DIR/shoeshop:/app -v $CI_PROJECT_DIR/trivy-cache:/root/.cache/trivy $registry/aquasec/trivy fs /app --scanners vuln,secret,config  --no-progress --skip-dirs .git,vendor --skip-db-update
      - trivy fs $CI_PROJECT_DIR/shoeshop --scanners vuln,secret,misconfig --no-progress --skip-dirs .git,vendor

  Security Detection - Scan Base Images:
    stage: Security-Base-Images
    tags:
      - node116 
    script:
      - echo "Running security scan on base images"
      #- docker run --rm -v $(pwd)/listimages.txt:/listimages.txt -v $CI_PROJECT_DIR/trivy-cache:/root/.cache/trivy  --entrypoint sh $registry/aquasec/trivy -c 'while read image; do /usr/local/bin/trivy image --severity HIGH,CRITICAL --no-progress --skip-db-update "$image"; done < /listimages.txt'
      - |
        while IFS= read -r image || [ -n "$image" ]; do
          echo "Scanning image: $registry/$image"
          trivy image --severity HIGH,CRITICAL --no-progress --skip-db-update "$registry/$image"
        done < $CI_PROJECT_DIR/listimages.txt
  Build Image:
    stage: build
    tags:
      - node116
    script:
      - sed -i "s/DB_HOST/$DB_HOST/g" $CI_PROJECT_DIR/shoeshop/src/main/resources/application.properties
      - sed -i "s/DB_USER/$dbUser/g" $CI_PROJECT_DIR/shoeshop/src/main/resources/application.properties
      - sed -i "s/DB_PASS/$dbPass/g" $CI_PROJECT_DIR/shoeshop/src/main/resources/application.properties
      - sed -i "s/shoeshop/$Database_Name/g" $CI_PROJECT_DIR/shoeshop/src/main/resources/application.properties
      - cd $CI_PROJECT_DIR/shoeshop
      - echo "Building Docker image"
      - $appBuildScript
      #- docker run --rm  -v $CI_PROJECT_DIR/trivy-cache:/root/.cache/trivy $registry/aquasec/trivy image --severity CRITICAL,HIGH --skip-db-update $AppImage:$AppVersion
      - trivy image --severity CRITICAL,HIGH --skip-db-update $AppImage:$AppVersion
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
      - sed -i "s/Port/$New_Port/g" $CI_PROJECT_DIR/nginx/conf/default.conf
      - docker rm -f $frontendName
      - $frontendRunScript
      - docker rm -f $(docker ps --format "{{.ID}}\t{{.Ports}}" | grep "$Old_Port->" | awk '{print $1}') || true
    when: manual
    manual_confirmation: "Are you sure you want to deploy the application?"
  DAST - Auto performance test:
    stage: DAST
    dependencies:
      - Deploy Application
    tags:
      - node116
    script:
      - echo "Running DAST scan"
      - sed -i "s/APP/$AppImage/g" $CI_PROJECT_DIR/k6_script.js
      - sed -i "s/Port/$New_Port/g" $CI_PROJECT_DIR/k6_script.js
      - docker run --rm  -i $registry/grafana/k6:latest run - < $CI_PROJECT_DIR/k6_script.js
    needs:
      - Deploy Application
  UAT - Manual testing:
    stage: UAT
    tags:
      - node116
    script:
      - echo "Running UAT tests"
    when: manual
  Release Version:
    stage: Release
    tags:
      - node116
    script:
      - echo "Deployment application completed. Active version:${AppVersion}"
      - trivy fs $CI_PROJECT_DIR/shoeshop --scanners vuln,secret,misconfig --no-progress --skip-dirs .git,vendor
      - echo "Building images for Production..."
      - sed -i "s/DB_HOST/$DB_HOST/g" $CI_PROJECT_DIR/shoeshop/src/main/resources/application.properties
      - sed -i "s/DB_USER/$dbUser/g" $CI_PROJECT_DIR/shoeshop/src/main/resources/application.properties
      - sed -i "s/DB_PASS/$dbPass/g" $CI_PROJECT_DIR/shoeshop/src/main/resources/application.properties
      - sed -i "s/shoeshop/$Database_Name/g" $CI_PROJECT_DIR/shoeshop/src/main/resources/application.properties

      - cd $CI_PROJECT_DIR/shoeshop
      - $appBuildScript

      - echo "Running security scan on base images"
      #- docker run --rm -v $CI_PROJECT_DIR/trivy-cache:/root/.cache/trivy $registry/aquasec/trivy image --severity CRITICAL,HIGH --skip-db-update $AppImage:$AppVersion
      - trivy image --severity CRITICAL,HIGH --skip-db-update $AppImage:$AppVersion

      - echo "Pushing Docker image to registry"
      - docker tag $AppImage:$AppVersion $registry/$AppImage:$AppVersion
      - docker push $registry/$AppImage:$AppVersion
    when: manual
    manual_confirmation: "Are you sure you want to release the version?"
    allow_failure: true

  -->

CICD => Monitor => Quản lý version => Quản lý SC =>  Cloud 

# giới thiệu về pipeline
Đây là pipeline được triển khai trong môi trường Staging với mục tiêu mô phỏng gần nhất quá trình triển khai thực tế trước khi đưa ứng dụng lên môi trường Production. Pipeline gồm các giai đoạn sau:

- Security: Do ứng dụng được phát triển từ môi trường Dev, cần thực hiện quét bảo mật để đảm bảo không còn tồn tại các lỗ hổng, thiết lập sai, hoặc rò rỉ thông tin nhạy cảm.

- Base Image Scan: Trong môi trường này, pipeline sử dụng các Docker image từ bên ngoài nhằm mô phỏng nhanh các công cụ cần thiết. Cần thực hiện quét bảo mật các image này để đảm bảo không có lỗi hoặc lỗ hổng tồn tại.

- Build: Thực hiện build Docker image cho ứng dụng từ source code.

- Push: Đẩy image đã build lên Docker Registry nội bộ để lưu trữ và phục vụ các bước triển khai sau.

- Deploy: triển khai trên container Blue/Green
  - thiết lập lại config nginx
  - triển khai nginx
  - dừng container cũ

- DAST:Thực hiện kiểm tra bảo mật ứng dụng ở mức động, bao gồm: 
  1. injection
  2. Cross-Site Scripting
  3. xác thực và quản lý phiên
  4. kiểm soát truy cập/ ủy quyền

- User Acceptance Testing (UAT): Thực hiện kiểm thử thủ công bởi nhóm QA, nhằm xác nhận chất lượng phần mềm trước khi phát hành.

- Release: Đánh giá cuối cùng để xác định có nên phát hành image này lên môi trường Production hay không, dựa trên kết quả các bước kiểm thử và quét bảo mật ở trên.

- trivy:
  1. đa năng: hỗ trợ quét trên nhiều nền tảng
  2. dễ sử dụng: cài đặt đơn giản, chỉ cần 1 câu lệnh
  3. phát hiện lỗ hổng: có thể phát hiện các lỗ hổng từ nhỏ đến nghiêm trọng
  4. kiểm tra cấu hình sai: phát hiện các thiết lập sai trên từng nền tảng
  5. tích hợp CI/CD dễ dàng, mã nguồn mở và đáng tin cậy, hiệu năng cao
- K6:
  1. hiệu năng cao và nhẹ: k6 chạy rất nhanh, tiêu tốn ít tài nguyên
  2. kịch bản test bằng javascript: có thể viết test bằng javascript, dễ học, dễ tích hợp, dễ duy trì
  3. tích hợp tốt với CI/CD
  4. hỗ trợ test phân tán và cloud: có thể chạy local hoặc dùng k6 cloud để kiểm thử phân tán, hỗ trợ tải lớn
  5. đo được nhiều chỉ số quan trọng: k6 thu thập các thông tin quan trọng như response time, request/sec, failure rate, percentiles, ....
  6. kịch bản linh hoạt, tái sử dụng: có thể viết logic test phức tạp, gọi API theo kịch bản thực tế như người dùng
- chiến lược triển khai: `Big Bang (triển khai tất cả cùng 1 lúc)`, `Rolling (triển khai dần dần)`, `Recreation (tạo bản sao)`, `Canary (triển khai thử nghiệm)`, `Blue/Green (tạo 2 môi trường)`, `Shadow (tạo bản sao để thử nghiệm)`
- chọn Blue/Green:
  1. giảm rủi ro: dễ dàng rollback đảo lại bằng routing hoặc load balancer
  2. triển khai không gián đoạn (zero downtime): người dùng không bị ảnh hưởng trong khi triển khai
  3. dễ test ở môi trường thật: môi trường Green chạy song song, có thể test với một phần lưu lượng thực tế
  4. Rollback nhanh chóng: không cần khôi phục thủ công, chỉ cần chuyển lại load balancer hoặc DNS
  5. tách biệt môi trường: môi trường mới không ảnh hưởng tới môi trường cũ, dễ phát hiện lỗi riêng biệt
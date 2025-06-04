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

### Version 3: chiến lược triển khai Canary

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

CICD => Monitor => Quản lý version => Quản lý SC =>  Cloud 
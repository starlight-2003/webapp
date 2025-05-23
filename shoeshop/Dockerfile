## build jar file
FROM 10.6.18.16:5000/maven:3.6.1-jdk-13-alpine
WORKDIR /app
COPY . .
RUN mvn clean install -DskipTests=true
## kiểm tra file jar
RUN ls -l /app/shoeshop/target
## Running 
FROM 10.6.18.16:5000/openjdk:17-jdk-alpine
WORKDIR /run 
COPY --from=0 /app/shoeshop/target/shoe-ShopingCart-0.0.1-SNAPSHOT.jar  /run/shoe-ShopingCart-0.0.1-SNAPSHOT.jar
EXPOSE 8080 
ENTRYPOINT ["java", "-jar", "/run/shoe-ShopingCart-0.0.1-SNAPSHOT.jar"]

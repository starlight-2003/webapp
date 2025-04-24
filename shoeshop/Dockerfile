## build jar file
FROM maven:3.6.1-jdk-13-alpine as build
WORKDIR /app
COPY . .
RUN mvn install -DskipTests=true
## Running 
FROM amazoncorretto:8u422-al2023-jre
WORKDIR /run 
COPY --from=build /app/target/shoe-ShopingCart-0.0.1-SNAPSHOT.jar  /run/shoe-ShopingCart-0.0.1-SNAPSHOT.jar
EXPOSE 8080 
ENTRYPOINT java -jar /run/shoe-ShopingCart-0.0.1-SNAPSHOT.jar

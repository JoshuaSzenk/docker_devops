FROM maven:3.8-eclipse-temurin-8 AS builder

WORKDIR /usr/src/app

COPY . .

RUN mvn -B package -DskipTests

FROM eclipse-temurin:8-jre

WORKDIR /usr/src/app

RUN useradd -r -s /bin/false appuser

COPY --from=builder --chown=appuser:appuser /usr/src/app/target/docker-example-1.1.3.jar ./docker-example-1.1.3.jar

USER appuser

EXPOSE 8080

CMD ["java", "-jar", "./docker-example-1.1.3.jar"]

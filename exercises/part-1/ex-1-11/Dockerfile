FROM eclipse-temurin:8-jdk
WORKDIR /usr/src/app
COPY . .
RUN apt-get update && apt-get install -y --no-install-recommends maven && rm -rf /var/lib/apt/lists/* && mvn package
EXPOSE 8080
CMD ["java", "-jar", "./target/docker-example-1.1.3.jar"]

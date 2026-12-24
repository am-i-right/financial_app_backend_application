# syntax=docker/dockerfile:1

FROM maven:3-eclipse-temurin-17 AS build

WORKDIR /build

COPY pom.xml ./
COPY src/ ./src/
COPY config/ ./config/

RUN --mount=type=cache,target=/root/.m2 \
    mvn --batch-mode --no-transfer-progress clean verify


FROM eclipse-temurin:17-jre-noble AS runtime

LABEL org.opencontainers.image.source="https://github.com/am-i-right/financial_app_backend_application"

WORKDIR /app

RUN mkdir -p /app/data /app/exports && \
    chown 10001:10001 /app/data /app/exports

COPY --from=build /build/target/finance-app.jar /app/finance-app.jar

USER 10001:10001

ENTRYPOINT ["java", "-jar", "/app/finance-app.jar"]
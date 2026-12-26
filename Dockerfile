# ---- BUILD STAGE ----
FROM maven:3.9.14-eclipse-temurin-21 AS build
WORKDIR /app
COPY pom.xml .
RUN mvn dependency:go-offline -B
COPY src ./src
RUN mvn clean package -DskipTests

# ---- RUNTIME STAGE ----
FROM eclipse-temurin:21-jre
WORKDIR /app
# Wildcard jar = survives version bumps
COPY --from=build /app/target/*.jar app.jar
EXPOSE 8080
# Tuned for Render's 512MB free tier
ENTRYPOINT ["java", "-XX:MaxRAMPercentage=60", "-XX:+UseSerialGC", "-jar", "/app/app.jar"]
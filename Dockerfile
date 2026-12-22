FROM maven:3.9.16-eclipse-temurin-21 AS builder

WORKDIR /app

# Copy Maven configuration first so Docker can cache dependencies
COPY pom.xml mvnw ./
COPY .mvn .mvn

# Allow Linux to run the Maven wrapper
RUN chmod +x mvnw

RUN ./mvnw -B dependency:go-offline

COPY src ./src

RUN ./mvnw -B -DskipTests package

FROM eclipse-temurin:21-jre AS runtime

WORKDIR /app

COPY --from=builder /app/target/*.jar app.jar

EXPOSE 8080

ENTRYPOINT ["java", "-jar", "app.jar"]
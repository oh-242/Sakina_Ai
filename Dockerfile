FROM maven:latest
WORKDIR /app

# Copy project files
COPY pom.xml .
COPY .mvn .mvn
COPY mvnw .
COPY src ./src

# Build the project
RUN mvn clean package -DskipTests

# Expose the port
EXPOSE 8080

# Run the jar file
CMD ["sh", "-c", "java -jar target/*.jar"]

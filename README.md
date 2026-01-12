# WordWell API

Backend API for WordWell - A minimalist text-based social media platform.

## Tech Stack

- **Java 21**
- **Spring Boot 4.0.1**
- **PostgreSQL 15+**
- **Redis**
- **Flyway** (Database migrations)

## Prerequisites

- Java 21 JDK
- Maven 3.9+
- PostgreSQL 15+
- Redis 7+
- Docker (optional, for local development)

## Getting Started

### 1. Clone the repository
```bash
git clone <repository-url>
cd wordwell-api
```

### 2. Set up the database
```bash
# Create PostgreSQL database
createdb wordwell_dev

# Or using psql
psql -U postgres -c "CREATE DATABASE wordwell_dev;"
```

### 3. Configure environment variables
Create a `.env` file or set these environment variables:
```bash
DB_USERNAME=postgres
DB_PASSWORD=yourpassword
JWT_SECRET=your-256-bit-secret-key
REDIS_HOST=localhost
REDIS_PORT=6379
```

### 4. Run the application
```bash
# Using Maven
mvn spring-boot:run

# Or build and run JAR
mvn clean package
java -jar target/wordwell-api-1.0.0-SNAPSHOT.jar
```

### 5. Access the API
- API Base URL: http://localhost:8080/api
- Swagger UI: http://localhost:8080/api/swagger-ui.html
- Health Check: http://localhost:8080/api/actuator/health

## Project Structure
```
src/main/java/com/wordwell/
├── config/           # Configuration classes
├── controller/       # REST API controllers
├── service/          # Business logic
├── repository/       # Database access (JPA)
├── model/
│   ├── entity/       # JPA entities
│   ├── dto/          # Data Transfer Objects
│   └── enums/        # Enumerations
├── security/         # JWT & Security
├── exception/        # Custom exceptions
└── util/             # Utilities
```

## API Documentation

Once running, visit `/api/swagger-ui.html` for interactive API documentation.

## Testing
```bash
# Run unit tests
mvn test

# Run integration tests
mvn verify
```

## License

Copyright © 2026 WordWell
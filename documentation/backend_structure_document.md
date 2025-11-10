# Backend Structure Document

This document outlines a proposed backend setup for the `flutter-mobile-app-template` project. It explains the architecture, database, APIs, hosting, infrastructure, security, and monitoring strategies in everyday terms.

## 1. Backend Architecture

- **Technology & Framework**
  - Node.js with TypeScript for the server language to benefit from type safety.
  - Express.js as the web framework for a straightforward, well-known RESTful API structure.
  - Folder structure follows a **layered pattern**:
    - **Controllers**: Handle HTTP requests and responses.
    - **Services**: Contain business logic (data validation, orchestration).
    - **Repositories**: Interact with the database, abstracting SQL queries.
    - **Models**: Define data shapes and validation rules.
  - Error handling and logging as middleware to keep controllers clean.

- **Scalability & Performance**
  - Stateless design: each request contains its own authentication token, enabling horizontal scaling (adding more instances behind a load balancer).
  - Use of connection pooling for database access to avoid opening a new connection per request.
  - Caching layer (Redis) to store frequently accessed data (e.g., user profiles, configuration) for faster responses.
  - Asynchronous patterns (async/await) throughout to avoid blocking the event loop.

- **Maintainability**
  - Clear separation of concerns (controllers vs. services vs. repositories).
  - Centralized configuration (environment files) for database URLs, API keys, and platform-specific settings.
  - Automated tests (unit and integration) for each layer to catch regressions early.

## 2. Database Management

- **Type & System**
  - Relational database (SQL) using **PostgreSQL** for structured, transactional data like user accounts, settings, and activity logs.
  - **Redis** as an in-memory NoSQL store for caching session data and rate-limiting counters.

- **Data Structure & Access**
  - PostgreSQL tables accessed via a repository layer using an ORM (TypeORM or Prisma) or query builder (Knex).
  - Redis accessed via a simple client library for Node.js (ioredis).
  - Environment-driven connection settings allow switching between development, staging, and production databases.
  - Regular backups (nightly snapshots) of PostgreSQL and Redis persistence enabled.

## 3. Database Schema

### Human-Friendly Overview

- **Users** table: stores user credentials, profile information, and status flags.
- **Sessions** table: tracks issued refresh tokens tied to user IDs and expiry dates.
- **Profiles** table: extended user information (avatar URL, preferences, locale).
- **Logs** table: application events for debugging and audit trails.

### SQL Schema (PostgreSQL)
```sql
-- Users
CREATE TABLE users (
  id UUID PRIMARY KEY,
  email VARCHAR(255) UNIQUE NOT NULL,
  password_hash VARCHAR(255) NOT NULL,
  is_active BOOLEAN DEFAULT TRUE,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Profiles
CREATE TABLE profiles (
  user_id UUID PRIMARY KEY REFERENCES users(id) ON DELETE CASCADE,
  full_name VARCHAR(255),
  avatar_url TEXT,
  preferred_locale VARCHAR(10) DEFAULT 'en',
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Sessions (for refresh tokens)
CREATE TABLE sessions (
  id UUID PRIMARY KEY,
  user_id UUID REFERENCES users(id) ON DELETE CASCADE,
  refresh_token VARCHAR(512) NOT NULL,
  expires_at TIMESTAMP WITH TIME ZONE NOT NULL,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Logs
CREATE TABLE logs (
  id BIGSERIAL PRIMARY KEY,
  level VARCHAR(20) NOT NULL,
  message TEXT NOT NULL,
  meta JSONB,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);
```  

## 4. API Design and Endpoints

- **Approach**: RESTful endpoints following resource-based URLs and standard HTTP methods (GET, POST, PUT, DELETE).

### Key Endpoints

| Path                   | Method | Purpose                                                  |
|------------------------|--------|----------------------------------------------------------|
| /api/auth/signup       | POST   | Create a new user account.                               |
| /api/auth/login        | POST   | Authenticate user and return JWT & refresh token.        |
| /api/auth/refresh      | POST   | Exchange refresh token for a new JWT.                    |
| /api/users/me          | GET    | Retrieve the current user’s profile (requires JWT).      |
| /api/users/me          | PUT    | Update current user’s profile.                           |
| /api/users/me/avatar   | POST   | Upload or change profile picture.                        |
| /api/config            | GET    | Retrieve app‐wide configuration or feature flags.        |
| /api/logs              | POST   | Send client logs for analysis (rate-limited).            |

- **Communication**
  - Frontend attaches the JWT in the `Authorization: Bearer <token>` header.
  - Responses follow a consistent schema: `{ success: boolean, data: any, error?: { code, message } }`.
  - Input validation errors return HTTP 400 with a list of field errors.

## 5. Hosting Solutions

- **Cloud Provider**: Amazon Web Services (AWS)
  - **ECS (Elastic Container Service)** with Fargate for running Dockerized Node.js containers without managing servers.
  - **RDS (Relational Database Service)** for PostgreSQL, managed backups and automatic minor version upgrades.
  - **ElastiCache** for Redis, enabling replication and automatic failover.
  - **S3** for static file storage (e.g., user-uploaded avatars), served via **CloudFront** CDN.
  - **API Gateway / ALB** (Application Load Balancer) in front of ECS to handle SSL termination and path-based routing.

- **Benefits**
  - High availability with multi-AZ deployments.
  - Automatic scaling based on traffic.
  - Pay-as-you-go cost model, only pay for what you use.
  - Built-in monitoring and alerting via CloudWatch.

## 6. Infrastructure Components

- **Load Balancer** (ALB)
  - Distributes incoming API requests evenly across backend containers.
  - Health checks ensure faulty instances are removed.

- **Caching**
  - Redis (ElastiCache) caches session data and frequently requested config.
  - HTTP response caching via CloudFront for public assets.

- **Content Delivery Network** (CloudFront)
  - Speeds up delivery of static assets (images, avatars) by caching them at edge locations.

- **Container Registry** (ECR)
  - Stores Docker images for the backend service.

- **CI/CD Pipeline**
  - GitHub Actions or AWS CodePipeline to build, test, and deploy container images automatically on push to main.

## 7. Security Measures

- **Authentication & Authorization**
  - JWT for stateless authentication.
  - Refresh tokens stored securely in the database and rotated on use.
  - Role‐based access control (RBAC) can be layered on top for future admin features.

- **Data Encryption**
  - TLS (HTTPS) enforced for all inbound and outbound traffic.
  - At-rest encryption for RDS and ElastiCache.
  - S3 buckets configured with server-side encryption.

- **Input Validation & Sanitization**
  - All incoming data validated against schemas (e.g., using Joi or Zod).
  - Prevents injection attacks and malformed data.

- **Rate Limiting & WAF**
  - API rate limits per IP or user to prevent abuse.
  - AWS WAF (Web Application Firewall) to block common threats (SQL injection, XSS).

- **Secrets Management**
  - AWS Secrets Manager or SSM Parameter Store for database credentials, JWT secrets, and third-party API keys.

## 8. Monitoring and Maintenance

- **Logging & Tracing**
  - Structured JSON logs sent to CloudWatch Logs.
  - Correlation IDs generated per request to trace flow across services.

- **Metrics & Alerts**
  - CloudWatch metrics for CPU, memory, request latency, and error rates.
  - Alerting rules (email/Slack) for high error rates or resource saturation.

- **Error Tracking**
  - Integration with Sentry for capturing unhandled exceptions and performance traces.

- **Maintenance Strategy**
  - Scheduled maintenance windows for minor upgrades.
  - Automated backups and point-in-time restoration for databases.
  - Regular dependency updates and vulnerability scans in the CI pipeline.

## 9. Conclusion and Overall Backend Summary

This backend setup provides a solid foundation for the Flutter mobile app by offering:

- A **scalable, containerized** server architecture with AWS ECS and RDS.
- A **clear, layered code structure** promoting maintainability and testability.
- A **secure**, JWT-based authentication flow with refresh tokens and encrypted data stores.
- A **performant** system leveraging Redis for caching and CloudFront for asset delivery.
- Comprehensive **monitoring, logging, and alerting** to keep the service healthy.

Together, these components ensure reliable, fast, and secure data access for the mobile application, while remaining cost-effective and easy to maintain as the user base grows.
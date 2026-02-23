# User Service API

A RESTful API for user management, authentication, and profile operations.

## Overview

This service handles user registration, authentication via JWT tokens, profile management, and role-based access control. It's designed to be deployed as a microservice within a larger platform architecture.

## Getting Started

### Prerequisites

- Node.js 18+
- npm 9+

### Installation

```bash
npm install
```

### Running Locally

```bash
npm run dev
```

The server starts on `http://localhost:3000` by default. Set the `PORT` environment variable to override.

### Running Tests

```bash
npm test
```

For coverage reports:

```bash
npm test -- --coverage
```

## API Endpoints

| Method | Path | Description |
|--------|------|-------------|
| POST | /api/users | Create a new user |
| GET | /api/users/:id | Get user by ID |
| PUT | /api/users/:id | Update user profile |
| DELETE | /api/users/:id | Delete user |
| POST | /api/auth/login | Authenticate user |
| POST | /api/auth/refresh | Refresh JWT token |

## Architecture

The service follows a layered architecture pattern:

- **Routes** — Express route handlers for HTTP interface
- **Services** — Business logic layer
- **Models** — Data access and validation
- **Middleware** — Auth, logging, error handling

See `docs/architecture.md` for detailed diagrams and design decisions.

## Contributing

See [CONTRIBUTING.md](CONTRIBUTING.md) for guidelines on how to contribute.

## License

MIT — see [LICENSE](LICENSE) for details.

# Architecture

## Overview

The User Service follows a layered architecture:

```
HTTP Request → Routes → Middleware → Services → Models → Database
```

## Design Decisions

- **Express.js** for HTTP handling (lightweight, well-supported)
- **JWT** for stateless authentication
- **Layered architecture** to separate concerns and enable testing

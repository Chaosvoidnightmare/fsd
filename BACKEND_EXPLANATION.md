# Backend Architecture: Node.js & MongoDB

This document explains the backend architecture of the PC Builder Guide website, which uses Node.js, Express, and MongoDB.

## 1. Overview

The backend serves as the bridge between the frontend user interface and the database. It handles API requests to fetch, create, update, and delete data related to PC parts, builds, and guides.

*   **Runtime Environment**: Node.js
*   **Web Framework**: Express.js
*   **Database**: MongoDB
*   **ODM (Object Data Modeling)**: Mongoose

## 2. Server Configuration (`backend/server.js`)

The entry point of the backend application is `backend/server.js`.

*   **Port**: The server runs on port `5000`.
*   **Middleware**:
    *   `cors`: Enables Cross-Origin Resource Sharing, allowing the frontend (running on a different port) to communicate with the backend.
    *   `express.json()`: Parses incoming JSON payloads in requests.
*   **Database Connection**: Connects to a local MongoDB instance at `mongodb://127.0.0.1:27017/pcbuilder`.

## 3. Database Models (`backend/models/`)

Mongoose schemas define the structure of the data stored in MongoDB.

*   **Part (`Part.js`)**: Represents a PC component (e.g., CPU, GPU).
    *   Fields: `name`, `category`, `price`, `manufacturer`, `description`, `availability`, etc.
*   **Build (`Build.js`)**: Represents a complete PC build configuration.
    *   Fields: `name`, `description`, `totalPrice`, `parts` (list of part IDs), etc.
*   **PartGuide (`PartGuide.js`)**: Represents educational guides for parts.
    *   Fields: `title`, `content`, `category`, etc.

## 4. API Routes (`backend/routes/api.js`)

The backend exposes RESTful API endpoints for the frontend to interact with the database. All API routes are prefixed with `/api`.

### Parts
*   `GET /api/parts`: Retrieve all parts.
*   `GET /api/parts/:id`: Retrieve a specific part by ID.
*   `POST /api/parts`: Create a new part.
*   `PUT /api/parts/:id`: Update an existing part.
*   `DELETE /api/parts/:id`: Delete a part.

### Builds
*   `GET /api/builds`: Retrieve all builds.
*   `POST /api/builds`: Create a new build.
*   `PUT /api/builds/:id`: Update an existing build.
*   `DELETE /api/builds/:id`: Delete a build.

### Guides
*   `GET /api/guides`: Retrieve all guides.
*   `POST /api/guides`: Create a new guide.
*   `PUT /api/guides/:id`: Update an existing guide.
*   `DELETE /api/guides/:id`: Delete a guide.

## 5. How It Works

1.  **Request**: The frontend sends an HTTP request (e.g., `GET /api/parts`) to the backend server.
2.  **Routing**: Express receives the request and matches it to the defined route in `api.js`.
3.  **Controller Logic**: The route handler uses Mongoose models to query or modify the MongoDB database.
4.  **Response**: The backend sends back a JSON response containing the requested data or a success/error message.

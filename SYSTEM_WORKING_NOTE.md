# PC Builder Guide - System Working Note

## Overview
The PC Builder Guide is a full-stack web application that helps users explore PC components, view pre-built configurations, and read comprehensive guides about PC building. The system uses a modern client-server architecture with a **Node.js/Express backend**, **MongoDB database**, and a **Vite-powered frontend**.

---

## Backend Architecture

### Technology Stack
- **Runtime**: Node.js
- **Framework**: Express.js (v5.1.0)
- **Database**: MongoDB (via Mongoose ODM v9.0.0)
- **Port**: 5000
- **CORS**: Enabled to allow cross-origin requests from the frontend

### Database Layer
The backend uses **Mongoose** to define three main data models:

1. **Part Model** (`backend/models/Part.js`)
   - Stores individual PC components
   - Fields: name, category, manufacturer, price, availability, description, specifications, image_url
   - Categories: CPU, GPU, RAM, STORAGE, MOTHERBOARD, PSU, CASE, COOLING

2. **Build Model** (`backend/models/Build.js`)
   - Stores complete PC build configurations
   - Contains references to multiple parts and total price calculations

3. **PartGuide Model** (`backend/models/PartGuide.js`)
   - Stores educational guides about PC building
   - Provides tips, recommendations, and best practices

### Server Configuration (`backend/server.js`)
The Express server:
- Connects to MongoDB at `mongodb://127.0.0.1:27017/pcbuilder`
- Applies middleware: **CORS** (for cross-origin requests) and **JSON parsing**
- Routes all API requests through `/api` prefix to the API router
- Runs on **port 5000**

### RESTful API Routes (`backend/routes/api.js`)
The backend implements comprehensive **CRUD operations** for all three resources:

#### Parts Endpoints
- `GET /api/parts` - Retrieve all parts (sorted by category and name)
- `GET /api/parts/:id` - Retrieve a specific part by ID
- `POST /api/parts` - Create a new part
- `PUT /api/parts/:id` - Update an existing part
- `DELETE /api/parts/:id` - Delete a part

#### Builds Endpoints
- `GET /api/builds` - Retrieve all builds
- `POST /api/builds` - Create a new build
- `PUT /api/builds/:id` - Update a build
- `DELETE /api/builds/:id` - Delete a build

#### Guides Endpoints
- `GET /api/guides` - Retrieve all guides
- `POST /api/guides` - Create a new guide
- `PUT /api/guides/:id` - Update a guide
- `DELETE /api/guides/:id` - Delete a guide

All endpoints return JSON responses and include proper error handling with appropriate HTTP status codes (200, 201, 400, 404, 500).

---

## Frontend Architecture

### Technology Stack
- **Build Tool**: Vite (v5.4.11)
- **Languages**: HTML, CSS, JavaScript (Vanilla)
- **Port**: 5173 (development server)
- **Pages**: index.html, parts.html, builds.html, part-info.html, admin.html

### Configuration (`vite.config.js`)
The Vite configuration includes:
- **Proxy setup**: Routes all `/api/*` requests to `http://localhost:5000` (backend server)
- **Multi-page setup**: Configures multiple HTML entry points for different pages
- **External access**: Configured to allow ngrok tunneling for public access

### Core JavaScript (`src/main.js`)
The frontend implements modular functions for different features:

1. **Navigation & Layout**
   - `injectNavbar()` - Dynamically injects navigation menu on all pages
   - `injectFooter()` - Adds footer to all pages
   - Ensures consistent UI across multiple HTML pages

2. **Builds Page**
   - `fetchAndRenderBuilds()` - Fetches builds from `/api/builds` endpoint
   - `renderFilters()` - Creates dynamic filtering UI for budget ranges
   - `renderBuildsList()` - Displays build cards with specifications and prices

3. **Guides Page**
   - `fetchAndRenderPartGuides()` - Fetches guides from `/api/guides` endpoint
   - Renders guide cards with category-based styling and descriptions

4. **Parts Information**
   - `fetchPartInfo()` - Loads all parts from `/api/parts` endpoint
   - `renderCategoryFilter()` - Creates filter buttons for different part categories
   - `renderParts()` - Displays part cards with detailed specifications

5. **Admin Panel** (`src/admin.js`)
   - Provides interface for creating, updating, and deleting parts, builds, and guides
   - Makes POST, PUT, and DELETE requests to the backend API
   - Includes form validation and user feedback

### Data Flow
1. User navigates to a page (e.g., builds.html)
2. On `DOMContentLoaded`, JavaScript initializes and injects common components
3. `fetch()` API calls are made to backend endpoints (e.g., `/api/builds`)
4. Backend queries MongoDB and returns JSON data
5. Frontend JavaScript processes the data and renders dynamic HTML
6. User interactions trigger additional API calls for filtering, creating, updating, or deleting

---

## Communication Flow

```
┌─────────────┐                    ┌─────────────┐                    ┌─────────────┐
│   Browser   │                    │    Vite     │                    │   Express   │
│  (Client)   │◄──────────────────►│   Server    │◄──────────────────►│   Backend   │
│             │   localhost:5173   │  (Proxy)    │   localhost:5000   │             │
└─────────────┘                    └─────────────┘                    └──────┬──────┘
                                                                              │
                                                                              │
                                                                              ▼
                                                                       ┌─────────────┐
                                                                       │   MongoDB   │
                                                                       │  Database   │
                                                                       └─────────────┘
```

### Request Example:
1. User clicks on "Builds" page
2. Browser loads `builds.html` from Vite dev server (port 5173)
3. JavaScript executes `fetch('/api/builds')`
4. Vite proxy forwards request to `http://localhost:5000/api/builds`
5. Express server receives request and routes to `router.get('/builds', ...)`
6. Mongoose queries MongoDB for all builds: `Build.find()`
7. Backend sends JSON response back to frontend
8. Frontend renders build cards dynamically

---

## Key Features

1. **Single Page Application Feel** - Despite using multiple HTML files, shared navigation creates seamless UX
2. **RESTful API Design** - Standard HTTP methods (GET, POST, PUT, DELETE) for all operations
3. **Real-time Filtering** - Client-side filtering for builds by budget and parts by category
4. **Admin CRUD Interface** - Complete management panel for all database entities
5. **Responsive Design** - Modern CSS styling with glassmorphism effects
6. **External Access** - ngrok integration allows public internet access for deployment/testing

---

## Development Workflow

### Starting the Application:
1. **Backend**: Run `npm run dev` in `/backend` directory (starts on port 5000 with nodemon)
2. **Frontend**: Run `npm run dev` in root directory (starts Vite on port 5173)
3. **Database**: Ensure MongoDB is running on default port 27017

### Data Initialization:
- Run `node backend/seed.js` to populate MongoDB with initial data

### Production Build:
- Run `npm run build` to create optimized static files in `/dist` directory

---

## Summary

The PC Builder Guide effectively separates concerns between:
- **Backend** - Handles data persistence, business logic, and exposes RESTful APIs
- **Frontend** - Manages UI/UX, user interactions, and data presentation
- **Database** - Stores persistent data with flexible schema using MongoDB

This architecture provides scalability, maintainability, and clear separation of responsibilities while delivering a smooth user experience for exploring and managing PC building information.

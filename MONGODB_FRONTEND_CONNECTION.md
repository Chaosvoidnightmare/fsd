# MongoDB to Frontend Connection - Complete Data Flow

This document explains how data flows from MongoDB through the backend to the frontend using JSON.

---

## Complete Data Flow Diagram

```
┌─────────────────────────────────────────────────────────────┐
│                         FRONTEND                             │
│                   (JavaScript + HTML)                        │
│                                                              │
│  1. User clicks button or page loads                        │
│  2. JavaScript makes fetch() request                        │
│     fetch('/api/parts')                                     │
└────────────────────────┬────────────────────────────────────┘
                         │ HTTP Request
                         ↓
┌─────────────────────────────────────────────────────────────┐
│                      VITE PROXY                              │
│                                                              │
│  Forwards /api requests to backend                          │
│  http://localhost:5173/api → http://localhost:5000/api     │
└────────────────────────┬────────────────────────────────────┘
                         │
                         ↓
┌─────────────────────────────────────────────────────────────┐
│                    EXPRESS SERVER                            │
│                   (Port 5000)                                │
│                                                              │
│  3. Router matches request to endpoint                      │
│     GET /api/parts → router.get('/parts', ...)             │
└────────────────────────┬────────────────────────────────────┘
                         │
                         ↓
┌─────────────────────────────────────────────────────────────┐
│                    MONGOOSE ODM                              │
│                                                              │
│  4. Part.find() → Query MongoDB                            │
│  5. MongoDB returns BSON documents                          │
│  6. Mongoose converts BSON → JavaScript Objects            │
└────────────────────────┬────────────────────────────────────┘
                         │
                         ↓
┌─────────────────────────────────────────────────────────────┐
│                     MongoDB                                  │
│              (Database: pcbuilder)                          │
│                                                              │
│  Collections:                                               │
│  - parts                                                    │
│  - builds                                                   │
│  - partguides                                               │
└────────────────────────┬────────────────────────────────────┘
                         │ Returns Data
                         ↓
┌─────────────────────────────────────────────────────────────┐
│                  EXPRESS RESPONSE                            │
│                                                              │
│  7. res.json(parts) → Converts to JSON                     │
│  8. Sends JSON response to frontend                         │
└────────────────────────┬────────────────────────────────────┘
                         │ HTTP Response (JSON)
                         ↓
┌─────────────────────────────────────────────────────────────┐
│                      FRONTEND                                │
│                                                              │
│  9. response.json() → Parses JSON                          │
│  10. JavaScript uses data to render HTML                    │
└─────────────────────────────────────────────────────────────┘
```

---

## Step 1: MongoDB Connection (Backend)

**File**: `backend/server.js`

```javascript
const mongoose = require('mongoose');

// MongoDB Connection String
const MONGO_URI = 'mongodb://127.0.0.1:27017/pcbuilder';

// Connect to MongoDB
const startServer = async () => {
    try {
        console.log('Attempting to connect to MongoDB...');
        
        // Mongoose.connect() establishes connection to MongoDB
        await mongoose.connect(MONGO_URI);
        
        console.log('Connected to MongoDB');
        
        // Start Express server only after DB connection succeeds
        app.listen(5000, () => {
            console.log('Server running on port 5000');
        });
    } catch (err) {
        console.error('Could not connect to MongoDB', err);
        process.exit(1);
    }
};

startServer();
```

**What happens here:**
- Mongoose connects to MongoDB running on `localhost:27017`
- Database name: `pcbuilder`
- Connection is asynchronous (uses `async/await`)
- Server starts only after successful database connection

---

## Step 2: Define Data Schema (Mongoose Model)

**File**: `backend/models/Part.js`

```javascript
const mongoose = require('mongoose');

// Define how data should be structured in MongoDB
const partSchema = new mongoose.Schema({
    name: { type: String, required: true },
    category: { type: String, required: true },
    manufacturer: { type: String, required: true },
    price: { type: Number, required: true },
    availability: { type: Boolean, default: true },
    description: { type: String, required: true },
    specifications: { type: Map, of: mongoose.Schema.Types.Mixed, default: {} }
}, { timestamps: true });

// Create Model from Schema
// This creates a 'parts' collection in MongoDB
module.exports = mongoose.model('Part', partSchema);
```

**What happens here:**
- Schema defines the structure of documents in MongoDB
- Mongoose uses this schema to validate data
- Model name 'Part' → Collection name 'parts' (automatically pluralized)

---

## Step 3: Backend API Endpoint (Get Data from MongoDB)

**File**: `backend/routes/api.js`

```javascript
const express = require('express');
const router = express.Router();
const Part = require('../models/Part');

// GET endpoint to fetch all parts
router.get('/parts', async (req, res) => {
    try {
        // 1. Query MongoDB using Mongoose
        const parts = await Part.find().sort({ category: 1, name: 1 });
        
        // 2. Send data as JSON to frontend
        res.json(parts);
        
    } catch (err) {
        // Handle errors
        res.status(500).json({ message: err.message });
    }
});

module.exports = router;
```

**What happens here:**
1. `Part.find()` queries MongoDB 'parts' collection
2. MongoDB returns documents as JavaScript objects
3. `res.json(parts)` automatically converts objects to JSON
4. JSON is sent as HTTP response to frontend

**Example JSON Response:**
```json
[
    {
        "_id": "674d1234abcd5678ef901234",
        "name": "AMD Ryzen 7 5800X",
        "category": "CPU",
        "manufacturer": "AMD",
        "price": 32999,
        "availability": true,
        "description": "8-Core, 16-Thread Desktop Processor",
        "specifications": {
            "Cores": "8",
            "Threads": "16",
            "Base Clock": "3.8 GHz"
        },
        "createdAt": "2024-12-01T10:30:00.000Z",
        "updatedAt": "2024-12-01T10:30:00.000Z"
    },
    {
        "_id": "674d5678abcd1234ef905678",
        "name": "NVIDIA RTX 4070",
        "category": "GPU",
        "manufacturer": "NVIDIA",
        "price": 59999,
        "availability": true,
        "description": "High-performance graphics card",
        "specifications": {
            "VRAM": "12GB GDDR6X",
            "CUDA Cores": "5888"
        }
    }
]
```

---

## Step 4: Frontend Fetches JSON Data

**File**: `src/main.js`

```javascript
async function fetchPartInfo() {
    const container = document.getElementById('part-info-container');
    const API_URL = '/api/parts/';
    
    try {
        // 1. Send HTTP GET request to backend
        const response = await fetch(API_URL);
        
        // 2. Check if request was successful
        if (!response.ok) throw new Error('Failed to fetch');
        
        // 3. Parse JSON response into JavaScript objects
        const data = await response.json();
        
        // 4. Now 'data' is a JavaScript array of objects
        console.log('Received parts:', data);
        
        // 5. Use the data to render HTML
        renderParts(data);
        
    } catch (err) {
        console.error('Error fetching parts:', err);
        container.innerHTML = '<p>Failed to load parts</p>';
    }
}
```

**What happens here:**
1. `fetch('/api/parts/')` sends GET request
2. Vite proxy forwards to `http://localhost:5000/api/parts/`
3. Backend processes request and sends JSON response
4. `response.json()` parses JSON string into JavaScript objects
5. Data is now usable in JavaScript

---

## Step 5: Frontend Renders Data as HTML

**File**: `src/main.js`

```javascript
function renderParts(parts) {
    const container = document.getElementById('part-info-container');
    
    // Convert JavaScript objects to HTML
    container.innerHTML = parts.map(part => `
        <div class="card">
            <h3>${part.name}</h3>
            <p>Category: ${part.category}</p>
            <p>Manufacturer: ${part.manufacturer}</p>
            <p>Price: ₹${part.price.toLocaleString('en-IN')}</p>
            <p>Status: ${part.availability ? 'In Stock' : 'Out of Stock'}</p>
            <p>${part.description}</p>
            
            ${Object.keys(part.specifications).length > 0 ? `
                <div class="specs">
                    <h4>Specifications:</h4>
                    ${Object.entries(part.specifications).map(([key, value]) => `
                        <p>${key}: ${value}</p>
                    `).join('')}
                </div>
            ` : ''}
        </div>
    `).join('');
}
```

**What happens here:**
- JavaScript iterates over the array of parts
- Each part object is converted to HTML
- Data from MongoDB is now visible on the webpage

---

## Complete Example: Create New Part (POST Request)

### Frontend Sends JSON to Backend

**File**: `src/admin.js`

```javascript
async function createPart() {
    // 1. Collect form data
    const partData = {
        name: document.getElementById('name').value,
        category: document.getElementById('category').value,
        manufacturer: document.getElementById('manufacturer').value,
        price: Number(document.getElementById('price').value),
        description: document.getElementById('description').value,
        availability: document.getElementById('availability').checked
    };
    
    try {
        // 2. Send POST request with JSON body
        const response = await fetch('/api/parts', {
            method: 'POST',
            headers: { 
                'Content-Type': 'application/json'  // Tell server we're sending JSON
            },
            body: JSON.stringify(partData)  // Convert JavaScript object to JSON string
        });
        
        // 3. Parse JSON response
        if (!response.ok) throw new Error('Failed to create part');
        const newPart = await response.json();
        
        console.log('Created part:', newPart);
        alert('Part created successfully!');
        
    } catch (err) {
        console.error('Error:', err);
        alert('Failed to create part');
    }
}
```

### Backend Receives JSON and Saves to MongoDB

**File**: `backend/routes/api.js`

```javascript
const Part = require('../models/Part');

router.post('/parts', async (req, res) => {
    try {
        // 1. req.body contains parsed JSON (thanks to express.json() middleware)
        console.log('Received data:', req.body);
        
        // 2. Create new Mongoose document
        const part = new Part(req.body);
        
        // 3. Save to MongoDB
        const newPart = await part.save();
        
        // 4. MongoDB returns saved document with _id
        // 5. Send back as JSON response
        res.status(201).json(newPart);
        
    } catch (err) {
        res.status(400).json({ message: err.message });
    }
});
```

**Backend Server Setup for JSON:**

**File**: `backend/server.js`

```javascript
const express = require('express');
const app = express();

// CRITICAL: This middleware parses incoming JSON
app.use(express.json());

// Without this, req.body would be undefined!
```

---

## Data Format Conversions

### MongoDB → Backend → Frontend

```
MongoDB (BSON)
    ↓ Mongoose converts
JavaScript Object
    ↓ res.json() converts
JSON String
    ↓ Network transfer
JSON String
    ↓ response.json() converts
JavaScript Object
    ↓ Used in frontend
HTML Display
```

**Example at each stage:**

1. **MongoDB (BSON - Binary JSON)**
```
{ _id: ObjectId("674d..."), name: "AMD Ryzen 7", price: 32999 }
```

2. **Backend JavaScript Object**
```javascript
{
    _id: '674d1234abcd5678ef901234',
    name: 'AMD Ryzen 7',
    price: 32999
}
```

3. **JSON String (Over Network)**
```json
{"_id":"674d1234abcd5678ef901234","name":"AMD Ryzen 7","price":32999}
```

4. **Frontend JavaScript Object**
```javascript
{
    _id: '674d1234abcd5678ef901234',
    name: 'AMD Ryzen 7',
    price: 32999
}
```

5. **HTML Display**
```html
<h3>AMD Ryzen 7</h3>
<p>Price: ₹32,999</p>
```

---

## Key Technologies in the Connection

### 1. **Mongoose** (Backend)
- Connects to MongoDB
- Defines schemas
- Queries database
- Returns JavaScript objects

### 2. **Express Middleware** (Backend)
```javascript
app.use(express.json());  // Parses incoming JSON
app.use(cors());          // Allows frontend to connect
```

### 3. **Fetch API** (Frontend)
```javascript
fetch('/api/parts')           // GET request
fetch('/api/parts', {         // POST request
    method: 'POST',
    headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify(data)
})
```

### 4. **Vite Proxy** (Development)
```javascript
// vite.config.js
proxy: {
    '/api': {
        target: 'http://localhost:5000',
        changeOrigin: true
    }
}
```

---

## Complete Working Example

### 1. Start MongoDB
```bash
# MongoDB should be running on localhost:27017
```

### 2. Start Backend
```bash
cd backend
node server.js
# Output: Connected to MongoDB
#         Server running on port 5000
```

### 3. Start Frontend
```bash
npm run dev
# Output: Server running at http://localhost:5173
```

### 4. Frontend Makes Request
```javascript
// User opens http://localhost:5173/part-info.html
// JavaScript automatically runs:
fetch('/api/parts')
```

### 5. Data Flows
```
Browser (5173) → Vite Proxy → Express (5000) → MongoDB
                                                    ↓
Browser ← JSON Response ← Express ← Mongoose ← MongoDB
```

### 6. User Sees Data
```html
<!-- Dynamically generated from MongoDB data -->
<div class="card">
    <h3>AMD Ryzen 7 5800X</h3>
    <p>Price: ₹32,999</p>
    <p>Status: In Stock</p>
</div>
```

---

## Error Handling in the Connection

### Backend Error Handling
```javascript
router.get('/parts', async (req, res) => {
    try {
        const parts = await Part.find();
        res.json(parts);
    } catch (err) {
        // Send error as JSON
        res.status(500).json({ 
            message: 'Database error',
            error: err.message 
        });
    }
});
```

### Frontend Error Handling
```javascript
try {
    const response = await fetch('/api/parts');
    
    if (!response.ok) {
        throw new Error(`HTTP error! status: ${response.status}`);
    }
    
    const data = await response.json();
    renderParts(data);
    
} catch (err) {
    console.error('Error:', err);
    container.innerHTML = '<p>Failed to load data</p>';
}
```

---

## Summary

The complete flow is:

1. **MongoDB** stores data in BSON format
2. **Mongoose** queries MongoDB and converts BSON to JavaScript objects
3. **Express** converts JavaScript objects to JSON using `res.json()`
4. **JSON** is sent over HTTP to frontend
5. **Fetch API** receives JSON and parses it with `response.json()`
6. **JavaScript** uses the data to render HTML
7. **User** sees the data on the webpage

**Key Points:**
- JSON is the data format used for communication
- Mongoose handles MongoDB ↔ JavaScript conversion
- Express handles JavaScript ↔ JSON conversion
- Fetch API handles network communication
- Everything is asynchronous (uses async/await)

---

**End of Documentation**

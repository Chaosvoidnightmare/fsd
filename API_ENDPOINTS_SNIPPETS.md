# API Endpoints - Complete Code Snippets

Complete backend API implementation from the PC Builder Guide project.

**Base URL**: `http://localhost:5000/api`

---

## Table of Contents

1. [Parts Endpoints](#parts-endpoints)
2. [Builds Endpoints](#builds-endpoints)
3. [Guides Endpoints](#guides-endpoints)
4. [Router Setup](#router-setup)
5. [API Testing Examples](#api-testing-examples)

---

## Parts Endpoints

### 1. GET /api/parts - Get All Parts

**File**: `backend/routes/api.js`

```javascript
// Get all parts
router.get('/parts', async (req, res) => {
    try {
        // Find all parts and sort by category and name
        const parts = await Part.find().sort({ category: 1, name: 1 });
        
        // Send JSON response
        res.json(parts);
        
    } catch (err) {
        res.status(500).json({ message: err.message });
    }
});
```

**Response Example**:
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
            "Threads": "16"
        },
        "createdAt": "2024-12-01T10:30:00.000Z",
        "updatedAt": "2024-12-01T10:30:00.000Z"
    }
]
```

---

### 2. GET /api/parts/:id - Get Single Part

```javascript
// Get single part by ID
router.get('/parts/:id', async (req, res) => {
    try {
        // Find part by MongoDB ObjectId
        const part = await Part.findById(req.params.id);
        
        // Check if part exists
        if (!part) {
            return res.status(404).json({ message: 'Part not found' });
        }
        
        res.json(part);
        
    } catch (err) {
        res.status(500).json({ message: err.message });
    }
});
```

**URL Example**: `GET /api/parts/674d1234abcd5678ef901234`

**Response**:
```json
{
    "_id": "674d1234abcd5678ef901234",
    "name": "AMD Ryzen 7 5800X",
    "category": "CPU",
    "manufacturer": "AMD",
    "price": 32999,
    "availability": true,
    "description": "8-Core, 16-Thread Desktop Processor"
}
```

---

### 3. POST /api/parts - Create New Part

```javascript
// Create new part
router.post('/parts', async (req, res) => {
    // Create new Part instance from request body
    const part = new Part(req.body);
    
    try {
        // Save to MongoDB
        const newPart = await part.save();
        
        // Send 201 Created status with new part
        res.status(201).json(newPart);
        
    } catch (err) {
        // Validation errors return 400 Bad Request
        res.status(400).json({ message: err.message });
    }
});
```

**Request Body**:
```json
{
    "name": "Intel Core i9-13900K",
    "category": "CPU",
    "manufacturer": "Intel",
    "price": 54999,
    "availability": true,
    "description": "24-Core Desktop Processor",
    "specifications": {
        "Cores": "24",
        "Threads": "32",
        "Base Clock": "3.0 GHz"
    }
}
```

**Response** (201 Created):
```json
{
    "_id": "674d5678abcd1234ef905678",
    "name": "Intel Core i9-13900K",
    "category": "CPU",
    "manufacturer": "Intel",
    "price": 54999,
    "availability": true,
    "description": "24-Core Desktop Processor",
    "specifications": {
        "Cores": "24",
        "Threads": "32",
        "Base Clock": "3.0 GHz"
    },
    "createdAt": "2024-12-02T10:00:00.000Z",
    "updatedAt": "2024-12-02T10:00:00.000Z"
}
```

---

### 4. PUT /api/parts/:id - Update Existing Part

```javascript
// Update part
router.put('/parts/:id', async (req, res) => {
    try {
        // Find part by ID
        const part = await Part.findById(req.params.id);
        
        if (!part) {
            return res.status(404).json({ message: 'Part not found' });
        }
        
        // Update part with new data
        Object.assign(part, req.body);
        
        // Save updated part
        const updatedPart = await part.save();
        
        res.json(updatedPart);
        
    } catch (err) {
        res.status(400).json({ message: err.message });
    }
});
```

**URL Example**: `PUT /api/parts/674d1234abcd5678ef901234`

**Request Body**:
```json
{
    "price": 29999,
    "availability": false
}
```

**Response**:
```json
{
    "_id": "674d1234abcd5678ef901234",
    "name": "AMD Ryzen 7 5800X",
    "category": "CPU",
    "manufacturer": "AMD",
    "price": 29999,
    "availability": false,
    "description": "8-Core, 16-Thread Desktop Processor",
    "updatedAt": "2024-12-02T11:00:00.000Z"
}
```

---

### 5. DELETE /api/parts/:id - Delete Part

```javascript
// Delete part
router.delete('/parts/:id', async (req, res) => {
    try {
        // Find part by ID
        const part = await Part.findById(req.params.id);
        
        if (!part) {
            return res.status(404).json({ message: 'Part not found' });
        }
        
        // Delete the part
        await part.deleteOne();
        
        res.json({ message: 'Part deleted' });
        
    } catch (err) {
        res.status(500).json({ message: err.message });
    }
});
```

**URL Example**: `DELETE /api/parts/674d1234abcd5678ef901234`

**Response**:
```json
{
    "message": "Part deleted"
}
```

---

## Builds Endpoints

### 1. GET /api/builds - Get All Builds

```javascript
// Get all builds
router.get('/builds', async (req, res) => {
    try {
        const builds = await Build.find();
        res.json(builds);
    } catch (err) {
        res.status(500).json({ message: err.message });
    }
});
```

**Response Example**:
```json
[
    {
        "_id": "674d9876abcd5432ef109876",
        "name": "High-End Gaming PC",
        "category": "Gaming",
        "price": 150000,
        "description": "Top-tier gaming build for 4K gaming",
        "specs": {
            "cpu": "AMD Ryzen 9 7950X",
            "gpu": "NVIDIA RTX 4090",
            "ram": "32GB DDR5",
            "storage": "2TB NVMe SSD"
        },
        "createdAt": "2024-12-01T10:00:00.000Z"
    }
]
```

---

### 2. POST /api/builds - Create New Build

```javascript
// Create build
router.post('/builds', async (req, res) => {
    const build = new Build(req.body);
    
    try {
        const newBuild = await build.save();
        res.status(201).json(newBuild);
    } catch (err) {
        res.status(400).json({ message: err.message });
    }
});
```

**Request Body**:
```json
{
    "name": "Budget Gaming PC",
    "category": "Budget",
    "price": 55000,
    "description": "Affordable 1080p gaming build",
    "specs": {
        "cpu": "AMD Ryzen 5 5600",
        "gpu": "NVIDIA GTX 1660 Super",
        "ram": "16GB DDR4",
        "storage": "512GB SSD"
    }
}
```

---

### 3. PUT /api/builds/:id - Update Build

```javascript
// Update build
router.put('/builds/:id', async (req, res) => {
    try {
        const build = await Build.findById(req.params.id);
        
        if (!build) {
            return res.status(404).json({ message: 'Build not found' });
        }
        
        Object.assign(build, req.body);
        const updatedBuild = await build.save();
        
        res.json(updatedBuild);
    } catch (err) {
        res.status(400).json({ message: err.message });
    }
});
```

---

### 4. DELETE /api/builds/:id - Delete Build

```javascript
// Delete build
router.delete('/builds/:id', async (req, res) => {
    try {
        const build = await Build.findById(req.params.id);
        
        if (!build) {
            return res.status(404).json({ message: 'Build not found' });
        }
        
        await build.deleteOne();
        res.json({ message: 'Build deleted' });
        
    } catch (err) {
        res.status(500).json({ message: err.message });
    }
});
```

---

## Guides Endpoints

### 1. GET /api/guides - Get All Guides

```javascript
// Get all guides
router.get('/guides', async (req, res) => {
    try {
        const guides = await PartGuide.find();
        res.json(guides);
    } catch (err) {
        res.status(500).json({ message: err.message });
    }
});
```

**Response Example**:
```json
[
    {
        "_id": "674daaaa1234bcde5678aaaa",
        "identifier": "cpu",
        "name": "CPU (Processor)",
        "icon": "🖥️",
        "description": "The CPU is the brain of your computer...",
        "tips": [
            "Consider your use case before buying",
            "Match CPU with motherboard socket"
        ],
        "recommendations": {
            "budget": "AMD Ryzen 5 5600",
            "mid": "AMD Ryzen 7 5800X",
            "high": "AMD Ryzen 9 7950X"
        }
    }
]
```

---

### 2. POST /api/guides - Create New Guide

```javascript
// Create guide
router.post('/guides', async (req, res) => {
    const guide = new PartGuide(req.body);
    
    try {
        const newGuide = await guide.save();
        res.status(201).json(newGuide);
    } catch (err) {
        res.status(400).json({ message: err.message });
    }
});
```

**Request Body**:
```json
{
    "identifier": "cooling",
    "name": "CPU Cooler",
    "icon": "❄️",
    "description": "Keeps your CPU temperature in check",
    "tips": [
        "Check CPU socket compatibility",
        "Consider case clearance"
    ],
    "recommendations": {
        "budget": "Cooler Master Hyper 212",
        "mid": "Noctua NH-D15",
        "high": "Corsair iCUE H150i"
    }
}
```

---

### 3. PUT /api/guides/:id - Update Guide

```javascript
// Update guide
router.put('/guides/:id', async (req, res) => {
    try {
        const guide = await PartGuide.findById(req.params.id);
        
        if (!guide) {
            return res.status(404).json({ message: 'Guide not found' });
        }
        
        Object.assign(guide, req.body);
        const updatedGuide = await guide.save();
        
        res.json(updatedGuide);
    } catch (err) {
        res.status(400).json({ message: err.message });
    }
});
```

---

### 4. DELETE /api/guides/:id - Delete Guide

```javascript
// Delete guide
router.delete('/guides/:id', async (req, res) => {
    try {
        const guide = await PartGuide.findById(req.params.id);
        
        if (!guide) {
            return res.status(404).json({ message: 'Guide not found' });
        }
        
        await guide.deleteOne();
        res.json({ message: 'Guide deleted' });
        
    } catch (err) {
        res.status(500).json({ message: err.message });
    }
});
```

---

## Router Setup

### Complete Router File

**File**: `backend/routes/api.js`

```javascript
const express = require('express');
const router = express.Router();

// Import models
const Part = require('../models/Part');
const Build = require('../models/Build');
const PartGuide = require('../models/PartGuide');

// --- Parts Routes ---
router.get('/parts', async (req, res) => { /* ... */ });
router.get('/parts/:id', async (req, res) => { /* ... */ });
router.post('/parts', async (req, res) => { /* ... */ });
router.put('/parts/:id', async (req, res) => { /* ... */ });
router.delete('/parts/:id', async (req, res) => { /* ... */ });

// --- Builds Routes ---
router.get('/builds', async (req, res) => { /* ... */ });
router.post('/builds', async (req, res) => { /* ... */ });
router.put('/builds/:id', async (req, res) => { /* ... */ });
router.delete('/builds/:id', async (req, res) => { /* ... */ });

// --- Guides Routes ---
router.get('/guides', async (req, res) => { /* ... */ });
router.post('/guides', async (req, res) => { /* ... */ });
router.put('/guides/:id', async (req, res) => { /* ... */ });
router.delete('/guides/:id', async (req, res) => { /* ... */ });

module.exports = router;
```

### Using Routes in Server

**File**: `backend/server.js`

```javascript
const express = require('express');
const apiRoutes = require('./routes/api');

const app = express();

// Middleware
app.use(express.json());
app.use(cors());

// Mount API routes at /api prefix
app.use('/api', apiRoutes);

// Start server
app.listen(5000, () => {
    console.log('Server running on port 5000');
});
```

---

## API Testing Examples

### Using cURL

#### GET Request
```bash
curl http://localhost:5000/api/parts
```

#### POST Request
```bash
curl -X POST http://localhost:5000/api/parts \
  -H "Content-Type: application/json" \
  -d '{
    "name": "Test Part",
    "category": "CPU",
    "manufacturer": "Test",
    "price": 10000,
    "description": "Test description"
  }'
```

#### PUT Request
```bash
curl -X PUT http://localhost:5000/api/parts/674d1234abcd5678ef901234 \
  -H "Content-Type: application/json" \
  -d '{
    "price": 12000
  }'
```

#### DELETE Request
```bash
curl -X DELETE http://localhost:5000/api/parts/674d1234abcd5678ef901234
```

---

### Using JavaScript Fetch

#### GET Request
```javascript
fetch('http://localhost:5000/api/parts')
    .then(res => res.json())
    .then(data => console.log(data));
```

#### POST Request
```javascript
fetch('http://localhost:5000/api/parts', {
    method: 'POST',
    headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify({
        name: 'New Part',
        category: 'GPU',
        manufacturer: 'NVIDIA',
        price: 60000,
        description: 'Graphics card'
    })
})
.then(res => res.json())
.then(data => console.log(data));
```

---

### Using Postman

1. **GET All Parts**
   - Method: GET
   - URL: `http://localhost:5000/api/parts`

2. **Create Part**
   - Method: POST
   - URL: `http://localhost:5000/api/parts`
   - Headers: `Content-Type: application/json`
   - Body (raw JSON):
   ```json
   {
       "name": "AMD Ryzen 5",
       "category": "CPU",
       "manufacturer": "AMD",
       "price": 15999,
       "description": "Budget processor"
   }
   ```

3. **Update Part**
   - Method: PUT
   - URL: `http://localhost:5000/api/parts/{id}`
   - Body: Fields to update

4. **Delete Part**
   - Method: DELETE
   - URL: `http://localhost:5000/api/parts/{id}`

---

## HTTP Status Codes Used

| Code | Meaning | When Used |
|------|---------|-----------|
| 200 | OK | Successful GET, PUT requests |
| 201 | Created | Successful POST request |
| 400 | Bad Request | Validation errors |
| 404 | Not Found | Resource doesn't exist |
| 500 | Internal Server Error | Database/server errors |

---

## API Endpoint Summary Table

| Endpoint | Method | Purpose | Auth Required |
|----------|--------|---------|---------------|
| `/api/parts` | GET | Get all parts | No |
| `/api/parts/:id` | GET | Get single part | No |
| `/api/parts` | POST | Create part | No* |
| `/api/parts/:id` | PUT | Update part | No* |
| `/api/parts/:id` | DELETE | Delete part | No* |
| `/api/builds` | GET | Get all builds | No |
| `/api/builds` | POST | Create build | No* |
| `/api/builds/:id` | PUT | Update build | No* |
| `/api/builds/:id` | DELETE | Delete build | No* |
| `/api/guides` | GET | Get all guides | No |
| `/api/guides` | POST | Create guide | No* |
| `/api/guides/:id` | PUT | Update guide | No* |
| `/api/guides/:id` | DELETE | Delete guide | No* |

*Note: In production, POST/PUT/DELETE should require authentication

---

## Error Response Format

All errors follow this JSON format:

```json
{
    "message": "Error description here"
}
```

**Examples**:

404 Error:
```json
{
    "message": "Part not found"
}
```

Validation Error:
```json
{
    "message": "Part validation failed: price: Path `price` is required."
}
```

---

**End of API Endpoints Documentation**

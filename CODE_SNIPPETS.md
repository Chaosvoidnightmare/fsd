# PC Builder Guide - Code Snippets Documentation

This document contains all major code snippets from the PC Builder Guide project, organized by functionality.

---

## Table of Contents

1. [Backend Server Configuration](#1-backend-server-configuration)
2. [Mongoose Schema Definitions](#2-mongoose-schema-definitions)
3. [RESTful API Routes (CRUD Operations)](#3-restful-api-routes-crud-operations)
4. [Frontend Navigation Injection](#4-frontend-navigation-injection)
5. [Build Rendering and Filtering](#5-build-rendering-and-filtering)
6. [Admin Panel CRUD Operations](#6-admin-panel-crud-operations)
7. [Vite Configuration](#7-vite-configuration)

---

## 1. Backend Server Configuration

**File**: `backend/server.js`

```javascript
const express = require('express');
const mongoose = require('mongoose');
const cors = require('cors');
const apiRoutes = require('./routes/api');

const app = express();
const PORT = 5000;

// Middleware
app.use(cors());
app.use(express.json());

// Routes
app.get('/', (req, res) => {
    res.send('Backend is running. Access the frontend at <a href="http://localhost:5173">http://localhost:5173</a>');
});
app.use('/api', apiRoutes);

// Database Connection and Server Start
const startServer = async () => {
    try {
        console.log('Attempting to connect to MongoDB...');
        await mongoose.connect('mongodb://127.0.0.1:27017/pcbuilder');
        console.log('Connected to MongoDB');

        app.listen(PORT, () => {
            console.log(`Server running on port ${PORT}`);
        });
    } catch (err) {
        console.error('Could not connect to MongoDB', err);
        process.exit(1);
    }
};

startServer();
```

**Key Features**:
- Express.js application setup on port 5000
- CORS middleware for cross-origin requests
- JSON body parsing middleware
- Async database connection with error handling
- Graceful error handling with process exit on failure

---

## 2. Mongoose Schema Definitions

### 2.1 Part Schema

**File**: `backend/models/Part.js`

```javascript
const mongoose = require('mongoose');

const partSchema = new mongoose.Schema({
    name: { type: String, required: true },
    category: {
        type: String,
        required: true,
        enum: ['CPU', 'GPU', 'RAM', 'STORAGE', 'MOTHERBOARD', 'PSU', 'CASE', 'COOLING']
    },
    manufacturer: { type: String, required: true },
    price: { type: Number, required: true },
    availability: { type: Boolean, default: true },
    description: { type: String, required: true },
    specifications: { type: Map, of: mongoose.Schema.Types.Mixed, default: {} },
    image_url: { type: String },
}, { timestamps: true });

module.exports = mongoose.model('Part', partSchema);
```

**Schema Features**:
- Required field validation for name, category, manufacturer, price, description
- Enum validation for category (8 predefined categories)
- Default value for availability (true)
- Flexible specifications using Map type
- Automatic timestamps (createdAt, updatedAt)

### 2.2 Build Schema

**File**: `backend/models/Build.js`

```javascript
const mongoose = require('mongoose');

const buildSchema = new mongoose.Schema({
    name: { type: String, required: true },
    description: { type: String, required: true },
    category: {
        type: String,
        required: true,
        enum: ['Gaming', 'Workstation', 'Budget', 'High-End', 'Streaming']
    },
    price: { type: Number, required: true },
    specs: {
        cpu: { type: String, required: true },
        gpu: { type: String, required: true },
        ram: { type: String, required: true },
        storage: { type: String, required: true },
        motherboard: String,
        psu: String,
        case: String,
        cooling: String
    },
    parts: [{ type: mongoose.Schema.Types.ObjectId, ref: 'Part' }]
}, { timestamps: true });

module.exports = mongoose.model('Build', buildSchema);
```

**Schema Features**:
- Build categories: Gaming, Workstation, Budget, High-End, Streaming
- Nested specs object with required core components
- Optional components (motherboard, PSU, case, cooling)
- Reference to Part documents via ObjectId array

### 2.3 PartGuide Schema

**File**: `backend/models/PartGuide.js`

```javascript
const mongoose = require('mongoose');

const partGuideSchema = new mongoose.Schema({
    id: { type: String, required: true, unique: true },
    name: { type: String, required: true },
    icon: { type: String, required: true },
    description: { type: String, required: true },
    tips: [{ type: String }],
    recommendations: {
        budget: { type: String, required: true },
        mid: { type: String, required: true },
        high: { type: String, required: true }
    }
}, { timestamps: true });

module.exports = mongoose.model('PartGuide', partGuideSchema);
```

**Schema Features**:
- Unique ID field for easy reference
- Icon field for visual representation
- Array of buying tips
- Three-tier recommendations (budget, mid-range, high-end)

---

## 3. RESTful API Routes (CRUD Operations)

**File**: `backend/routes/api.js`

### 3.1 Parts Routes

#### GET All Parts
```javascript
// Get all parts
router.get('/parts', async (req, res) => {
    try {
        const parts = await Part.find().sort({ category: 1, name: 1 });
        res.json(parts);
    } catch (err) {
        res.status(500).json({ message: err.message });
    }
});
```

#### GET Single Part
```javascript
// Get single part by ID
router.get('/parts/:id', async (req, res) => {
    try {
        const part = await Part.findById(req.params.id);
        if (!part) return res.status(404).json({ message: 'Part not found' });
        res.json(part);
    } catch (err) {
        res.status(500).json({ message: err.message });
    }
});
```

#### POST Create Part
```javascript
// Create new part
router.post('/parts', async (req, res) => {
    const part = new Part(req.body);
    try {
        const newPart = await part.save();
        res.status(201).json(newPart);
    } catch (err) {
        res.status(400).json({ message: err.message });
    }
});
```

#### PUT Update Part
```javascript
// Update existing part
router.put('/parts/:id', async (req, res) => {
    try {
        const part = await Part.findById(req.params.id);
        if (!part) return res.status(404).json({ message: 'Part not found' });

        Object.assign(part, req.body);
        const updatedPart = await part.save();
        res.json(updatedPart);
    } catch (err) {
        res.status(400).json({ message: err.message });
    }
});
```

#### DELETE Part
```javascript
// Delete part
router.delete('/parts/:id', async (req, res) => {
    try {
        const part = await Part.findById(req.params.id);
        if (!part) return res.status(404).json({ message: 'Part not found' });

        await part.deleteOne();
        res.json({ message: 'Part deleted' });
    } catch (err) {
        res.status(500).json({ message: err.message });
    }
});
```

### 3.2 Builds Routes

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

// Update build
router.put('/builds/:id', async (req, res) => {
    try {
        const build = await Build.findById(req.params.id);
        if (!build) return res.status(404).json({ message: 'Build not found' });

        Object.assign(build, req.body);
        const updatedBuild = await build.save();
        res.json(updatedBuild);
    } catch (err) {
        res.status(400).json({ message: err.message });
    }
});

// Delete build
router.delete('/builds/:id', async (req, res) => {
    try {
        const build = await Build.findById(req.params.id);
        if (!build) return res.status(404).json({ message: 'Build not found' });

        await build.deleteOne();
        res.json({ message: 'Build deleted' });
    } catch (err) {
        res.status(500).json({ message: err.message });
    }
});
```

### 3.3 Guides Routes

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

// Update guide
router.put('/guides/:id', async (req, res) => {
    try {
        const guide = await PartGuide.findById(req.params.id);
        if (!guide) return res.status(404).json({ message: 'Guide not found' });

        Object.assign(guide, req.body);
        const updatedGuide = await guide.save();
        res.json(updatedGuide);
    } catch (err) {
        res.status(400).json({ message: err.message });
    }
});

// Delete guide
router.delete('/guides/:id', async (req, res) => {
    try {
        const guide = await PartGuide.findById(req.params.id);
        if (!guide) return res.status(404).json({ message: 'Guide not found' });

        await guide.deleteOne();
        res.json({ message: 'Guide deleted' });
    } catch (err) {
        res.status(500).json({ message: err.message });
    }
});
```

**API Features**:
- Complete CRUD operations for Parts, Builds, and Guides
- Proper HTTP status codes (200, 201, 400, 404, 500)
- Async/await pattern for all database operations
- Error handling with try-catch blocks
- Resource existence validation before updates/deletes

---

## 4. Frontend Navigation Injection

**File**: `src/main.js`

```javascript
function injectNavbar() {
    const path = window.location.pathname;
    const isActive = (p) => {
        // Handle root path and index.html
        if (p === '/' && (path === '/' || path.endsWith('/index.html'))) return 'active';
        return path.includes(p) ? 'active' : '';
    };

    const navHtml = `
    <nav>
      <div className="container nav-content">
        <a href="/" class="nav-logo">
          PC Builders
        </a>
        <div class="nav-links">
          <a href="/" class="${isActive('/')}">Home</a>
          <a href="/parts.html" class="${isActive('parts')}">Part Guides</a>
          <a href="/builds.html" class="${isActive('builds')}">Example Builds</a>
          <a href="/part-info.html" class="${isActive('part-info')}">Part Info</a>
          <a href="/admin.html" class="${isActive('admin')}" style="color: var(--accent-warning);">Admin</a>
        </div>
      </div>
    </nav>
  `;
    document.body.insertAdjacentHTML('afterbegin', navHtml);
}

function injectFooter() {
    const footerHtml = `
    <footer style="padding: 2rem 0; margin-top: 4rem; border-top: 1px solid var(--border-color); text-align: center; color: var(--text-muted);">
        <div class="container">
            <p>&copy; ${new Date().getFullYear()} PC Builder Guide. Build your dream machine.</p>
        </div>
    </footer>
  `;
    document.body.insertAdjacentHTML('beforeend', footerHtml);
}
```

**Features**:
- Dynamic navigation injection on every page
- Active state detection based on current path
- Reusable across all pages
- Footer with dynamic copyright year
- Template literal for clean HTML generation

---

## 5. Build Rendering and Filtering

**File**: `src/main.js`

```javascript
async function fetchAndRenderBuilds() {
    const buildsContainer = document.getElementById('builds-container');
    if (!buildsContainer) return;

    const API_URL = '/api/builds/';
    let builds = [];
    let currentFilter = 'All';

    // Fetch builds from API
    try {
        const response = await fetch(API_URL);
        if (!response.ok) throw new Error('Failed to fetch builds');
        const data = await response.json();
        builds = data;
    } catch (err) {
        console.error('Error fetching builds:', err);
        buildsContainer.innerHTML = '<p style="color: var(--accent-warning);">Failed to load builds. Please try again later.</p>';
        return;
    }

    // Extract unique categories
    const categories = ['All', ...new Set(builds.map(b => b.category))];
    const filterContainer = document.getElementById('filter-container');

    // Render filter buttons
    function renderFilters() {
        if (!filterContainer) return;
        filterContainer.innerHTML = categories.map(cat => `
      <button 
        class="filter-btn" 
        data-category="${cat}"
        style="
          background-color: ${currentFilter === cat ? 'var(--primary)' : 'var(--bg-card)'};
          color: ${currentFilter === cat ? '#fff' : 'var(--text-main)'};
          border-color: ${currentFilter === cat ? 'var(--primary)' : 'var(--border-color)'};
        "
      >
        ${cat}
      </button>
    `).join('');

        // Add event listeners to filter buttons
        filterContainer.querySelectorAll('.filter-btn').forEach(btn => {
            btn.addEventListener('click', () => {
                currentFilter = btn.dataset.category;
                renderFilters(); // Re-render buttons to update styles
                renderBuildsList(); // Re-render list
            });
        });
    }

    // Render builds list
    function renderBuildsList() {
        const filtered = currentFilter === 'All'
            ? builds
            : builds.filter(b => b.category === currentFilter);

        buildsContainer.innerHTML = filtered.map(build => `
      <div class="card" style="display: flex; flex-direction: column;">
          <div style="display: flex; justify-content: space-between; align-items: baseline; margin-bottom: 1rem;">
              <span style="
                  background-color: rgba(100, 108, 255, 0.1);
                  color: var(--primary);
                  padding: 0.25em 0.75em;
                  border-radius: 999px;
                  font-size: 0.875rem;
                  font-weight: 600;
              ">
                  ${build.category}
              </span>
              <span style="font-size: 1.5rem; font-weight: 700;">
                  ${build.price.toLocaleString('en-IN', { style: 'currency', currency: 'INR', maximumFractionDigits: 0 })}
              </span>
          </div>

          <h3 style="font-size: 1.5rem; margin-bottom: 0.5rem;">${build.name}</h3>
          <p style="color: var(--text-muted); margin-bottom: 1.5rem;">${build.description}</p>

          <div style="margin-top: auto; border-top: 1px solid var(--border-color); padding-top: 1.5rem;">
              <div style="display: grid; gap: 0.75rem; font-size: 0.9rem;">
                  <div style="display: flex; justify-content: space-between;">
                      <span style="color: var(--text-muted);">CPU</span>
                      <span style="font-weight: 500; text-align: right;">${build.specs.cpu}</span>
                  </div>
                  <div style="display: flex; justify-content: space-between;">
                      <span style="color: var(--text-muted);">GPU</span>
                      <span style="font-weight: 500; text-align: right;">${build.specs.gpu}</span>
                  </div>
                  <div style="display: flex; justify-content: space-between;">
                      <span style="color: var(--text-muted);">RAM</span>
                      <span style="font-weight: 500; text-align: right;">${build.specs.ram}</span>
                  </div>
                  <div style="display: flex; justify-content: space-between;">
                      <span style="color: var(--text-muted);">Storage</span>
                      <span style="font-weight: 500; text-align: right;">${build.specs.storage}</span>
                  </div>
              </div>
          </div>
      </div>
    `).join('');
    }

    // Initial render
    renderFilters();
    renderBuildsList();
}
```

**Features**:
- API data fetching with error handling
- Dynamic category extraction from builds
- Interactive filter buttons with state management
- Real-time filtering without page reload
- Price formatting for Indian Rupees (INR)
- Responsive card layout
- Component specifications display

---

## 6. Admin Panel CRUD Operations

**File**: `src/admin.js`

### 6.1 Fetch and Display Parts

```javascript
const API_URL = '/api/parts';
const form = document.getElementById('part-form');
const tableBody = document.getElementById('parts-table-body');
const formTitle = document.getElementById('form-title');
const cancelBtn = document.getElementById('cancel-btn');

let isEditing = false;

// Fetch and display parts
async function fetchParts() {
    try {
        const response = await fetch(API_URL);
        const parts = await response.json();
        renderParts(parts);
    } catch (err) {
        console.error('Error fetching parts:', err);
        alert('Failed to load parts');
    }
}

function renderParts(parts) {
    tableBody.innerHTML = parts.map(part => `
        <tr>
            <td>
                <div style="font-weight: 600;">${part.name}</div>
                <div style="font-size: 0.85rem; color: var(--text-muted);">${part.manufacturer}</div>
            </td>
            <td><span style="background: rgba(100,108,255,0.1); color: var(--primary); padding: 0.2rem 0.5rem; border-radius: 4px; font-size: 0.85rem;">${part.category}</span></td>
            <td>₹${part.price.toLocaleString('en-IN')}</td>
            <td>${part.availability ? '<span style="color: var(--accent-success)">In Stock</span>' : '<span style="color: var(--accent-warning)">Out of Stock</span>'}</td>
            <td>
                <button class="action-btn edit-btn" onclick="editPart('${part._id}')">Edit</button>
                <button class="action-btn delete-btn" onclick="deletePart('${part._id}')">Delete</button>
            </td>
        </tr>
    `).join('');
}
```

### 6.2 Create and Update Part

```javascript
// Handle form submission (Create or Update)
form.addEventListener('submit', async (e) => {
    e.preventDefault();

    const partId = document.getElementById('part-id').value;
    const partData = {
        name: document.getElementById('name').value,
        category: document.getElementById('category').value,
        manufacturer: document.getElementById('manufacturer').value,
        price: Number(document.getElementById('price').value),
        description: document.getElementById('description').value,
        availability: document.getElementById('availability').checked
    };

    try {
        const url = isEditing ? `${API_URL}/${partId}` : API_URL;
        const method = isEditing ? 'PUT' : 'POST';

        const response = await fetch(url, {
            method: method,
            headers: { 'Content-Type': 'application/json' },
            body: JSON.stringify(partData)
        });

        if (!response.ok) throw new Error('Failed to save part');

        resetForm();
        fetchParts();
        alert(isEditing ? 'Part updated successfully' : 'Part created successfully');
    } catch (err) {
        console.error('Error saving part:', err);
        alert('Failed to save part');
    }
});
```

### 6.3 Edit Part

```javascript
// Edit part - Pre-populate form with existing data
window.editPart = async (id) => {
    try {
        const response = await fetch(`${API_URL}/${id}`);
        const part = await response.json();

        document.getElementById('part-id').value = part._id;
        document.getElementById('name').value = part.name;
        document.getElementById('category').value = part.category;
        document.getElementById('manufacturer').value = part.manufacturer;
        document.getElementById('price').value = part.price;
        document.getElementById('description').value = part.description;
        document.getElementById('availability').checked = part.availability;

        isEditing = true;
        formTitle.textContent = 'Edit Part';
        cancelBtn.style.display = 'inline-block';

        // Scroll to form
        form.scrollIntoView({ behavior: 'smooth' });
    } catch (err) {
        console.error('Error fetching part details:', err);
        alert('Failed to load part details');
    }
};
```

### 6.4 Delete Part

```javascript
// Delete part with confirmation
window.deletePart = async (id) => {
    if (!confirm('Are you sure you want to delete this part?')) return;

    try {
        const response = await fetch(`${API_URL}/${id}`, {
            method: 'DELETE'
        });

        if (!response.ok) throw new Error('Failed to delete part');

        fetchParts();
        alert('Part deleted successfully');
    } catch (err) {
        console.error('Error deleting part:', err);
        alert('Failed to delete part');
    }
};
```

### 6.5 Form Reset

```javascript
// Cancel edit and reset form
cancelBtn.addEventListener('click', resetForm);

function resetForm() {
    form.reset();
    document.getElementById('part-id').value = '';
    isEditing = false;
    formTitle.textContent = 'Add New Part';
    cancelBtn.style.display = 'none';
}

// Initial load of parts
fetchParts();
```

**Admin Panel Features**:
- Single form for both create and update operations
- Dynamic mode switching (Add/Edit)
- Pre-population of form fields when editing
- Confirmation dialogs for destructive actions
- Immediate UI updates after operations
- Type conversion for numeric fields
- Smooth scrolling to form when editing
- Success/error notifications via alerts

---

## 7. Vite Configuration

**File**: `vite.config.js`

```javascript
import { defineConfig } from 'vite'

export default defineConfig({
  server: {
    port: 5173,
    proxy: {
      '/api': {
        target: 'http://localhost:5000',
        changeOrigin: true,
        secure: false,
      }
    }
  }
})
```

**Configuration Features**:
- Frontend development server on port 5173
- API request proxying to backend (port 5000)
- Eliminates CORS issues during development
- Automatic request forwarding for `/api` routes
- Change origin enabled for proper headers
- Secure flag disabled for local development

**How It Works**:
1. Frontend makes request to `/api/parts`
2. Vite proxy intercepts the request
3. Request is forwarded to `http://localhost:5000/api/parts`
4. Backend processes and returns response
5. Response is sent back to frontend

---

## Additional Code Snippets

### Part Information Display with Filtering

**File**: `src/main.js`

```javascript
async function fetchPartInfo() {
    const container = document.getElementById('part-info-container');
    const loading = document.getElementById('loading');
    const error = document.getElementById('error');
    const categoryFilter = document.getElementById('category-filter');

    if (!container) return;

    const API_URL = '/api/parts/';
    let currentCategory = 'All';
    let allParts = [];

    async function loadParts() {
        try {
            loading.style.display = 'block';
            error.style.display = 'none';
            container.style.display = 'none';

            const response = await fetch(API_URL);
            if (!response.ok) throw new Error('Failed to fetch');

            const data = await response.json();
            allParts = data;

            renderCategoryFilter();
            renderParts();

            loading.style.display = 'none';
            container.style.display = 'grid';
        } catch (err) {
            console.error('Error fetching parts:', err);
            loading.style.display = 'none';
            error.style.display = 'block';
        }
    }

    function renderCategoryFilter() {
        const categories = ['All', ...new Set(allParts.map(p => p.category))];

        categoryFilter.innerHTML = categories.map(cat => `
            <button 
                class="filter-btn" 
                data-category="${cat}"
                style="
                    background-color: ${currentCategory === cat ? 'var(--primary)' : 'var(--bg-card)'};
                    color: ${currentCategory === cat ? '#fff' : 'var(--text-main)'};
                    border-color: ${currentCategory === cat ? 'var(--primary)' : 'var(--border-color)'};
                "
            >
                ${cat}
            </button>
        `).join('');

        categoryFilter.querySelectorAll('.filter-btn').forEach(btn => {
            btn.addEventListener('click', () => {
                currentCategory = btn.dataset.category;
                renderCategoryFilter();
                renderParts();
            });
        });
    }

    function renderParts() {
        const filtered = currentCategory === 'All'
            ? allParts
            : allParts.filter(p => p.category === currentCategory);

        container.innerHTML = filtered.map(part => `
            <div class="card" style="display: flex; flex-direction: column;">
                <div style="display: flex; justify-content: space-between; align-items: baseline; margin-bottom: 1rem;">
                    <span style="
                        background-color: rgba(100, 108, 255, 0.1);
                        color: var(--primary);
                        padding: 0.25em 0.75em;
                        border-radius: 999px;
                        font-size: 0.875rem;
                        font-weight: 600;
                    ">
                        ${part.category}
                    </span>
                    <span style="
                        font-size: 1.25rem; 
                        font-weight: 700;
                        color: ${part.availability ? 'var(--accent-success)' : 'var(--accent-warning)'};
                    ">
                        ${part.availability ? '✓ In Stock' : '✗ Out of Stock'}
                    </span>
                </div>

                <h3 style="font-size: 1.5rem; margin-bottom: 0.5rem;">${part.name}</h3>
                <p style="color: var(--text-muted); font-size: 0.9rem; margin-bottom: 0.5rem;">by ${part.manufacturer}</p>
                <p style="color: var(--text-muted); margin-bottom: 1.5rem; line-height: 1.6;">${part.description}</p>

                <div style="margin-top: auto; border-top: 1px solid var(--border-color); padding-top: 1.5rem;">
                    <div style="display: flex; justify-content: space-between; align-items: center; margin-bottom: 1rem;">
                        <span style="font-size: 2rem; font-weight: 700; color: var(--primary);">
                            ${part.price.toLocaleString('en-IN', { style: 'currency', currency: 'INR', maximumFractionDigits: 0 })}
                        </span>
                    </div>
                    
                    ${Object.keys(part.specifications).length > 0 ? `
                        <div style="background-color: rgba(255,255,255,0.05); padding: 1rem; border-radius: 8px;">
                            <h4 style="margin-bottom: 0.5rem; font-size: 0.9rem;">Specifications</h4>
                            <div style="display: grid; gap: 0.5rem; font-size: 0.85rem;">
                                ${Object.entries(part.specifications).map(([key, value]) => `
                                    <div style="display: flex; justify-content: space-between;">
                                        <span style="color: var(--text-muted);">${key.replace(/_/g, ' ')}:</span>
                                        <span>${value}</span>
                                    </div>
                                `).join('')}
                            </div>
                        </div>
                    ` : ''}
                </div>
            </div>
        `).join('');
    }

    await loadParts();
}
```

**Features**:
- Loading states for better UX
- Error handling with user-friendly messages
- Category-based filtering
- Dynamic availability indicators
- Conditional specifications rendering
- Price formatting with currency symbols

---

## Initialization Code

**File**: `src/main.js`

```javascript
// Page initialization
document.addEventListener('DOMContentLoaded', () => {
    injectNavbar();
    fetchAndRenderBuilds();
    fetchAndRenderPartGuides();
    fetchPartInfo();
    injectFooter();
});
```

**Features**:
- Executes when DOM is fully loaded
- Injects navigation and footer on all pages
- Calls appropriate render functions based on page elements
- Single entry point for all page-specific functionality

---

## Summary

This document contains all major code snippets from the PC Builder Guide project, demonstrating:

1. **Backend Architecture**: Express server setup, middleware configuration, database connection
2. **Data Models**: Mongoose schemas with validation and relationships
3. **API Implementation**: Complete RESTful CRUD operations for all entities
4. **Frontend Components**: Reusable navigation, filtering systems, dynamic rendering
5. **Admin Functionality**: Full CRUD interface with form management
6. **Configuration**: Development environment setup with Vite proxy

All code follows modern JavaScript best practices including:
- Async/await for asynchronous operations
- Error handling with try-catch blocks
- Template literals for clean HTML generation
- Proper HTTP status codes
- Data validation and sanitization
- Responsive and user-friendly interfaces

---

**End of Code Snippets Documentation**

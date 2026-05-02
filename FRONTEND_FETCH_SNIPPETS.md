# Frontend Fetch API - Code Snippets

Complete collection of frontend fetch code examples from the PC Builder Guide project.

---

## 1. GET Request - Fetch All Parts

**File**: `src/main.js`

```javascript
async function fetchPartInfo() {
    const container = document.getElementById('part-info-container');
    const API_URL = '/api/parts/';
    
    try {
        // Send GET request
        const response = await fetch(API_URL);
        
        // Check if request succeeded
        if (!response.ok) {
            throw new Error('Failed to fetch');
        }
        
        // Parse JSON response
        const data = await response.json();
        
        // Use the data
        console.log('Parts:', data);
        renderParts(data);
        
    } catch (err) {
        console.error('Error fetching parts:', err);
        container.innerHTML = '<p>Failed to load parts</p>';
    }
}
```

---

## 2. GET Request - Fetch Single Part by ID

**File**: `src/admin.js`

```javascript
async function editPart(id) {
    const API_URL = '/api/parts';
    
    try {
        // Fetch specific part using ID
        const response = await fetch(`${API_URL}/${id}`);
        
        if (!response.ok) {
            throw new Error('Part not found');
        }
        
        const part = await response.json();
        
        // Use the part data
        console.log('Part details:', part);
        
        // Example: Pre-populate form
        document.getElementById('name').value = part.name;
        document.getElementById('category').value = part.category;
        document.getElementById('price').value = part.price;
        
    } catch (err) {
        console.error('Error fetching part details:', err);
        alert('Failed to load part details');
    }
}
```

---

## 3. POST Request - Create New Part

**File**: `src/admin.js`

```javascript
async function createPart() {
    const API_URL = '/api/parts';
    
    // Prepare data to send
    const partData = {
        name: document.getElementById('name').value,
        category: document.getElementById('category').value,
        manufacturer: document.getElementById('manufacturer').value,
        price: Number(document.getElementById('price').value),
        description: document.getElementById('description').value,
        availability: document.getElementById('availability').checked
    };
    
    try {
        const response = await fetch(API_URL, {
            method: 'POST',
            headers: {
                'Content-Type': 'application/json'
            },
            body: JSON.stringify(partData)
        });
        
        if (!response.ok) {
            throw new Error('Failed to create part');
        }
        
        const newPart = await response.json();
        
        console.log('Created part:', newPart);
        alert('Part created successfully');
        
        // Refresh the parts list
        fetchParts();
        
    } catch (err) {
        console.error('Error creating part:', err);
        alert('Failed to create part');
    }
}
```

---

## 4. PUT Request - Update Existing Part

**File**: `src/admin.js`

```javascript
async function updatePart(partId) {
    const API_URL = '/api/parts';
    
    // Prepare updated data
    const updatedData = {
        name: document.getElementById('name').value,
        category: document.getElementById('category').value,
        manufacturer: document.getElementById('manufacturer').value,
        price: Number(document.getElementById('price').value),
        description: document.getElementById('description').value,
        availability: document.getElementById('availability').checked
    };
    
    try {
        const response = await fetch(`${API_URL}/${partId}`, {
            method: 'PUT',
            headers: {
                'Content-Type': 'application/json'
            },
            body: JSON.stringify(updatedData)
        });
        
        if (!response.ok) {
            throw new Error('Failed to update part');
        }
        
        const updatedPart = await response.json();
        
        console.log('Updated part:', updatedPart);
        alert('Part updated successfully');
        
        // Refresh the parts list
        fetchParts();
        
    } catch (err) {
        console.error('Error updating part:', err);
        alert('Failed to update part');
    }
}
```

---

## 5. DELETE Request - Delete Part

**File**: `src/admin.js`

```javascript
async function deletePart(id) {
    const API_URL = '/api/parts';
    
    // Confirm before deleting
    if (!confirm('Are you sure you want to delete this part?')) {
        return;
    }
    
    try {
        const response = await fetch(`${API_URL}/${id}`, {
            method: 'DELETE'
        });
        
        if (!response.ok) {
            throw new Error('Failed to delete part');
        }
        
        const result = await response.json();
        
        console.log('Delete result:', result);
        alert('Part deleted successfully');
        
        // Refresh the parts list
        fetchParts();
        
    } catch (err) {
        console.error('Error deleting part:', err);
        alert('Failed to delete part');
    }
}
```

---

## 6. Combined Create/Update Form Handler

**File**: `src/admin.js`

```javascript
// Form submission handler that handles both create and update
form.addEventListener('submit', async (e) => {
    e.preventDefault();
    
    const partId = document.getElementById('part-id').value;
    const isEditing = partId !== '';
    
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
        
        if (!response.ok) {
            throw new Error('Failed to save part');
        }
        
        const savedPart = await response.json();
        
        console.log('Saved part:', savedPart);
        alert(isEditing ? 'Part updated successfully' : 'Part created successfully');
        
        resetForm();
        fetchParts();
        
    } catch (err) {
        console.error('Error saving part:', err);
        alert('Failed to save part');
    }
});
```

---

## 7. Fetch with Loading State

```javascript
async function fetchWithLoading() {
    const container = document.getElementById('part-info-container');
    const loading = document.getElementById('loading');
    const error = document.getElementById('error');
    
    try {
        // Show loading indicator
        loading.style.display = 'block';
        error.style.display = 'none';
        container.style.display = 'none';
        
        const response = await fetch('/api/parts');
        
        if (!response.ok) {
            throw new Error('Failed to fetch');
        }
        
        const data = await response.json();
        
        // Hide loading, show content
        loading.style.display = 'none';
        container.style.display = 'grid';
        
        renderParts(data);
        
    } catch (err) {
        console.error('Error:', err);
        loading.style.display = 'none';
        error.style.display = 'block';
    }
}
```

---

## 8. Fetch All Builds

**File**: `src/main.js`

```javascript
async function fetchAndRenderBuilds() {
    const buildsContainer = document.getElementById('builds-container');
    const API_URL = '/api/builds/';
    
    try {
        const response = await fetch(API_URL);
        
        if (!response.ok) {
            throw new Error('Failed to fetch builds');
        }
        
        const builds = await response.json();
        
        console.log('Builds:', builds);
        renderBuilds(builds);
        
    } catch (err) {
        console.error('Error fetching builds:', err);
        buildsContainer.innerHTML = '<p>Failed to load builds</p>';
    }
}
```

---

## 9. Fetch All Guides

**File**: `src/main.js`

```javascript
async function fetchAndRenderPartGuides() {
    const partsContainer = document.getElementById('parts-container');
    const API_URL = '/api/guides/';
    
    try {
        const response = await fetch(API_URL);
        
        if (!response.ok) {
            throw new Error('Failed to fetch guides');
        }
        
        const guides = await response.json();
        
        console.log('Guides:', guides);
        renderGuides(guides);
        
    } catch (err) {
        console.error('Error fetching guides:', err);
        partsContainer.innerHTML = '<p>Failed to load part guides</p>';
    }
}
```

---

## 10. Fetch with Query Parameters

```javascript
async function fetchPartsByCategory(category) {
    const API_URL = '/api/parts';
    
    try {
        // Add query parameters to URL
        const url = `${API_URL}?category=${encodeURIComponent(category)}`;
        
        const response = await fetch(url);
        
        if (!response.ok) {
            throw new Error('Failed to fetch');
        }
        
        const parts = await response.json();
        
        console.log(`Parts in ${category}:`, parts);
        renderParts(parts);
        
    } catch (err) {
        console.error('Error:', err);
    }
}
```

---

## 11. Fetch from Admin Panel

**File**: `src/admin.js`

```javascript
const API_URL = '/api/parts';

// Fetch all parts for admin table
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

// Render parts in table
function renderParts(parts) {
    const tableBody = document.getElementById('parts-table-body');
    
    tableBody.innerHTML = parts.map(part => `
        <tr>
            <td>${part.name}</td>
            <td>${part.category}</td>
            <td>₹${part.price.toLocaleString('en-IN')}</td>
            <td>${part.availability ? 'In Stock' : 'Out of Stock'}</td>
            <td>
                <button onclick="editPart('${part._id}')">Edit</button>
                <button onclick="deletePart('${part._id}')">Delete</button>
            </td>
        </tr>
    `).join('');
}

// Initial load
fetchParts();
```

---

## 12. Error Handling with Status Codes

```javascript
async function fetchWithDetailedErrorHandling() {
    try {
        const response = await fetch('/api/parts');
        
        // Handle different status codes
        if (response.status === 404) {
            throw new Error('Parts not found');
        } else if (response.status === 500) {
            throw new Error('Server error');
        } else if (!response.ok) {
            throw new Error(`HTTP error! status: ${response.status}`);
        }
        
        const data = await response.json();
        return data;
        
    } catch (err) {
        if (err.name === 'TypeError') {
            console.error('Network error:', err);
            alert('Network error. Please check your connection.');
        } else {
            console.error('Error:', err);
            alert(err.message);
        }
    }
}
```

---

## 13. Fetch with Timeout

```javascript
async function fetchWithTimeout(url, timeout = 5000) {
    const controller = new AbortController();
    const timeoutId = setTimeout(() => controller.abort(), timeout);
    
    try {
        const response = await fetch(url, {
            signal: controller.signal
        });
        
        clearTimeout(timeoutId);
        
        if (!response.ok) {
            throw new Error('Failed to fetch');
        }
        
        const data = await response.json();
        return data;
        
    } catch (err) {
        if (err.name === 'AbortError') {
            console.error('Request timeout');
            alert('Request timed out. Please try again.');
        } else {
            console.error('Error:', err);
            alert('Failed to load data');
        }
    }
}

// Usage
fetchWithTimeout('/api/parts', 3000);
```

---

## 14. Multiple Fetch Requests in Parallel

```javascript
async function fetchAllData() {
    try {
        // Fetch multiple endpoints simultaneously
        const [partsResponse, buildsResponse, guidesResponse] = await Promise.all([
            fetch('/api/parts'),
            fetch('/api/builds'),
            fetch('/api/guides')
        ]);
        
        // Check all responses
        if (!partsResponse.ok || !buildsResponse.ok || !guidesResponse.ok) {
            throw new Error('Failed to fetch data');
        }
        
        // Parse all JSON simultaneously
        const [parts, builds, guides] = await Promise.all([
            partsResponse.json(),
            buildsResponse.json(),
            guidesResponse.json()
        ]);
        
        console.log('Parts:', parts);
        console.log('Builds:', builds);
        console.log('Guides:', guides);
        
        return { parts, builds, guides };
        
    } catch (err) {
        console.error('Error fetching data:', err);
        alert('Failed to load data');
    }
}
```

---

## 15. Fetch with Response Headers

```javascript
async function fetchWithHeaders() {
    try {
        const response = await fetch('/api/parts');
        
        // Check response headers
        const contentType = response.headers.get('content-type');
        console.log('Content-Type:', contentType);
        
        if (!contentType || !contentType.includes('application/json')) {
            throw new Error('Response is not JSON');
        }
        
        const data = await response.json();
        return data;
        
    } catch (err) {
        console.error('Error:', err);
    }
}
```

---

## Common Fetch Patterns Summary

### Basic GET
```javascript
const response = await fetch('/api/parts');
const data = await response.json();
```

### POST with JSON
```javascript
const response = await fetch('/api/parts', {
    method: 'POST',
    headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify(data)
});
```

### PUT with JSON
```javascript
const response = await fetch(`/api/parts/${id}`, {
    method: 'PUT',
    headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify(data)
});
```

### DELETE
```javascript
const response = await fetch(`/api/parts/${id}`, {
    method: 'DELETE'
});
```

### Error Handling
```javascript
try {
    const response = await fetch(url);
    if (!response.ok) throw new Error('Failed');
    const data = await response.json();
} catch (err) {
    console.error(err);
}
```

---

## Key Points

✅ Always use `try-catch` for error handling  
✅ Check `response.ok` before parsing JSON  
✅ Use `await` with `response.json()`  
✅ Set `Content-Type: application/json` for POST/PUT  
✅ Use `JSON.stringify()` to convert objects to JSON  
✅ Handle loading states for better UX  
✅ Use `async/await` for cleaner code  
✅ Provide user feedback (alerts, error messages)  

---

**End of Fetch Snippets**

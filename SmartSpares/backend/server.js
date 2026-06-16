const express = require('express');
const cors = require('cors');
const bodyParser = require('body-parser');
const db = require('./database');

const app = express();
const PORT = process.env.PORT || 3000;

// Middleware
app.use(cors());
app.use(bodyParser.json());

// Health check
app.get('/api/health', (req, res) => {
  res.json({ status: 'SmartSpares Hub Backend is running' });
});

// Get all parts
app.get('/api/parts', (req, res) => {
  db.serialize(() => {
    db.all(`
      SELECT p.*, GROUP_CONCAT(c.compatibility) as compatibility
      FROM parts p
      LEFT JOIN compatibility c ON p.id = c.partId
      GROUP BY p.id
    `, (err, rows) => {
      if (err) {
        res.status(500).json({ error: err.message });
        return;
      }
      
      const parts = rows.map(row => ({
        ...row,
        compatibility: row.compatibility ? row.compatibility.split(',') : []
      }));
      
      res.json(parts);
    });
  });
});

// Get part by ID
app.get('/api/parts/:id', (req, res) => {
  const { id } = req.params;
  
  db.serialize(() => {
    db.get(`
      SELECT p.*, GROUP_CONCAT(c.compatibility) as compatibility
      FROM parts p
      LEFT JOIN compatibility c ON p.id = c.partId
      WHERE p.id = ?
      GROUP BY p.id
    `, [id], (err, row) => {
      if (err) {
        res.status(500).json({ error: err.message });
        return;
      }
      
      if (!row) {
        res.status(404).json({ error: 'Part not found' });
        return;
      }
      
      row.compatibility = row.compatibility ? row.compatibility.split(',') : [];
      res.json(row);
    });
  });
});

// Search parts
app.get('/api/parts/search/:query', (req, res) => {
  const { query } = req.params;
  const searchTerm = `%${query}%`;
  
  db.serialize(() => {
    db.all(`
      SELECT p.*, GROUP_CONCAT(c.compatibility) as compatibility
      FROM parts p
      LEFT JOIN compatibility c ON p.id = c.partId
      WHERE p.name LIKE ? OR p.partNumber LIKE ? OR c.compatibility LIKE ?
      GROUP BY p.id
    `, [searchTerm, searchTerm, searchTerm], (err, rows) => {
      if (err) {
        res.status(500).json({ error: err.message });
        return;
      }
      
      const parts = rows.map(row => ({
        ...row,
        compatibility: row.compatibility ? row.compatibility.split(',') : []
      }));
      
      res.json(parts);
    });
  });
});

// Get parts by category
app.get('/api/parts/category/:category', (req, res) => {
  const { category } = req.params;
  
  db.serialize(() => {
    db.all(`
      SELECT p.*, GROUP_CONCAT(c.compatibility) as compatibility
      FROM parts p
      LEFT JOIN compatibility c ON p.id = c.partId
      WHERE p.category = ?
      GROUP BY p.id
    `, [category], (err, rows) => {
      if (err) {
        res.status(500).json({ error: err.message });
        return;
      }
      
      const parts = rows.map(row => ({
        ...row,
        compatibility: row.compatibility ? row.compatibility.split(',') : []
      }));
      
      res.json(parts);
    });
  });
});

// Reserve part
app.post('/api/parts/:id/reserve', (req, res) => {
  const { id } = req.params;
  const { userRole } = req.body;
  
  db.serialize(() => {
    // Check stock
    db.get('SELECT stockCount FROM parts WHERE id = ?', [id], (err, part) => {
      if (err) {
        res.status(500).json({ error: err.message });
        return;
      }
      
      if (!part) {
        res.status(404).json({ error: 'Part not found' });
        return;
      }
      
      if (part.stockCount <= 0) {
        res.status(400).json({ error: 'Out of stock' });
        return;
      }
      
      // Decrease stock
      db.run('UPDATE parts SET stockCount = stockCount - 1 WHERE id = ?', [id], (err) => {
        if (err) {
          res.status(500).json({ error: err.message });
          return;
        }
        
        // Log reservation
        db.run(
          'INSERT INTO reservations (partId, userRole) VALUES (?, ?)',
          [id, userRole],
          (err) => {
            if (err) {
              res.status(500).json({ error: err.message });
              return;
            }
            
            res.json({ success: true, message: 'Part reserved successfully' });
          }
        );
      });
    });
  });
});

// Get categories
app.get('/api/categories', (req, res) => {
  db.serialize(() => {
    db.all('SELECT DISTINCT category FROM parts ORDER BY category', (err, rows) => {
      if (err) {
        res.status(500).json({ error: err.message });
        return;
      }
      
      const categories = rows.map(row => row.category);
      res.json(categories);
    });
  });
});

// Get availability status
app.get('/api/parts/:id/availability', (req, res) => {
  const { id } = req.params;
  
  db.serialize(() => {
    db.get('SELECT stockCount FROM parts WHERE id = ?', [id], (err, row) => {
      if (err) {
        res.status(500).json({ error: err.message });
        return;
      }
      
      if (!row) {
        res.status(404).json({ error: 'Part not found' });
        return;
      }
      
      let status = 'In Stock';
      if (row.stockCount <= 0) status = 'Out of Stock';
      else if (row.stockCount < 5) status = 'Low Stock';
      
      res.json({ status, stockCount: row.stockCount });
    });
  });
});

// Start server
app.listen(PORT, () => {
  console.log(`SmartSpares Hub Backend running on http://localhost:${PORT}`);
  console.log(`Health check: http://localhost:${PORT}/api/health`);
});

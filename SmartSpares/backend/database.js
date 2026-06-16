const sqlite3 = require('sqlite3').verbose();
const path = require('path');

const dbPath = path.join(__dirname, 'smartspares.db');

const db = new sqlite3.Database(dbPath, (err) => {
  if (err) {
    console.error('Error opening database:', err);
  } else {
    console.log('Connected to SQLite database');
    initializeDatabase();
  }
});

function initializeDatabase() {
  // Create parts table
  db.run(`
    CREATE TABLE IF NOT EXISTS parts (
      id TEXT PRIMARY KEY,
      name TEXT NOT NULL,
      partNumber TEXT NOT NULL,
      category TEXT NOT NULL,
      priceRetail REAL NOT NULL,
      priceMechanic REAL NOT NULL,
      stockCount INTEGER NOT NULL,
      description TEXT,
      imageUrl TEXT
    )
  `, (err) => {
    if (err) console.error('Error creating parts table:', err);
    else console.log('Parts table ready');
  });

  // Create compatibility table
  db.run(`
    CREATE TABLE IF NOT EXISTS compatibility (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      partId TEXT NOT NULL,
      compatibility TEXT NOT NULL,
      FOREIGN KEY(partId) REFERENCES parts(id)
    )
  `, (err) => {
    if (err) console.error('Error creating compatibility table:', err);
    else console.log('Compatibility table ready');
  });

  // Create reservations table
  db.run(`
    CREATE TABLE IF NOT EXISTS reservations (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      partId TEXT NOT NULL,
      userRole TEXT NOT NULL,
      timestamp DATETIME DEFAULT CURRENT_TIMESTAMP,
      FOREIGN KEY(partId) REFERENCES parts(id)
    )
  `, (err) => {
    if (err) console.error('Error creating reservations table:', err);
    else console.log('Reservations table ready');
    
    // Seed initial data if empty
    seedData();
  });
}

function seedData() {
  db.get('SELECT COUNT(*) as count FROM parts', (err, row) => {
    if (err) {
      console.error('Error checking parts:', err);
      return;
    }
    if (row.count === 0) {
      insertMockData();
    }
  });
}

function insertMockData() {
  const mockParts = [
    {
      id: 'p1',
      name: 'High-Flow Air Filter',
      partNumber: 'AF-1001',
      category: 'Engine',
      compatibility: ['Toyota Camry', 'Honda Accord', 'Nissan Altima'],
      priceRetail: 39.99,
      priceMechanic: 29.99,
      stockCount: 24,
      description: 'Reusable high-flow air filter improving performance and throttle response.',
      imageUrl: 'https://images.unsplash.com/photo-1511910849309-1f4b3a1d8f8b?auto=format&fit=crop&w=800&q=60'
    },
    {
      id: 'p2',
      name: 'Ceramic Brake Pads (Rear)',
      partNumber: 'BP-2203',
      category: 'Brakes',
      compatibility: ['Honda Civic', 'Toyota Corolla'],
      priceRetail: 69.99,
      priceMechanic: 54.99,
      stockCount: 6,
      description: 'Low-dust ceramic pads for quiet braking and improved longevity.',
      imageUrl: 'https://images.unsplash.com/photo-1581093588401-1c4b6b4b4f03?auto=format&fit=crop&w=800&q=60'
    },
    {
      id: 'p3',
      name: 'Shock Absorber (Front)',
      partNumber: 'SH-3340',
      category: 'Suspension',
      compatibility: ['Ford F-150', 'Chevy Silverado'],
      priceRetail: 129.99,
      priceMechanic: 99.99,
      stockCount: 0,
      description: 'Durable gas-charged shock absorber for smooth handling.',
      imageUrl: 'https://images.unsplash.com/photo-1542291026-7eec264c27ff?auto=format&fit=crop&w=800&q=60'
    },
    {
      id: 'p4',
      name: '12V Battery (Group 34)',
      partNumber: 'BT-1200',
      category: 'Electrical',
      compatibility: ['Multiple models'],
      priceRetail: 149.99,
      priceMechanic: 119.99,
      stockCount: 3,
      description: 'Maintenance-free lead-acid battery with long life.',
      imageUrl: 'https://images.unsplash.com/photo-1582719478250-8b2a4e3f9b4d?auto=format&fit=crop&w=800&q=60'
    },
    {
      id: 'p5',
      name: 'Universal Phone Mount',
      partNumber: 'AC-900',
      category: 'Accessories',
      compatibility: ['Universal'],
      priceRetail: 19.99,
      priceMechanic: 14.99,
      stockCount: 48,
      description: 'Secure phone mount for dashboards with adjustable grip.',
      imageUrl: 'https://images.unsplash.com/photo-1599058917218-7d6f0f3a8b2b?auto=format&fit=crop&w=800&q=60'
    }
  ];

  mockParts.forEach(part => {
    db.run(
      'INSERT INTO parts VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)',
      [part.id, part.name, part.partNumber, part.category, part.priceRetail, part.priceMechanic, part.stockCount, part.description, part.imageUrl],
      (err) => {
        if (err) console.error('Error inserting part:', err);
      }
    );
    
    part.compatibility.forEach(compat => {
      db.run(
        'INSERT INTO compatibility (partId, compatibility) VALUES (?, ?)',
        [part.id, compat],
        (err) => {
          if (err) console.error('Error inserting compatibility:', err);
        }
      );
    });
  });
  
  console.log('Mock data seeded successfully');
}

module.exports = db;

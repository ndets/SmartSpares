# SmartSpares Hub Backend

Node.js/Express backend server with SQLite database for SmartSpares Hub Flutter application.

## Installation

1. Navigate to the backend folder:
```bash
cd backend
```

2. Install dependencies:
```bash
npm install
```

## Running the Backend

### Development Mode (with auto-reload):
```bash
npm run dev
```

Requires `nodemon` to be installed (included in devDependencies).

### Production Mode:
```bash
npm start
```

The server will start on `http://localhost:3000`

## API Endpoints

### Health Check
- `GET /api/health` - Check if the server is running

### Parts Management
- `GET /api/parts` - Get all parts
- `GET /api/parts/:id` - Get a specific part by ID
- `GET /api/parts/search/:query` - Search parts by name, part number, or compatibility
- `GET /api/parts/category/:category` - Get parts by category
- `GET /api/parts/:id/availability` - Check part availability and stock

### Categories
- `GET /api/categories` - Get all available categories

### Reservations
- `POST /api/parts/:id/reserve` - Reserve a part (requires `userRole` in body)

## Database

The app uses SQLite for data persistence. The database file (`smartspares.db`) is automatically created on first run.

### Database Schema:
- **parts**: Stores part information (id, name, partNumber, category, pricing, stock, description, image)
- **compatibility**: Stores vehicle compatibility tags for parts
- **reservations**: Logs all part reservations with user role and timestamp

### Initial Data
Mock inventory data is automatically seeded on first run.

## Configuration

Currently configured to run on:
- Host: `localhost`
- Port: `3000`

To change the port, set the `PORT` environment variable:
```bash
PORT=5000 npm start
```

## Notes

- The backend serves static mock data initially
- Real-time stock updates are reflected across all connected clients
- CORS is enabled for Flutter app integration
- All responses are JSON formatted

## Troubleshooting

If the Flutter app cannot connect:
1. Ensure the backend is running on port 3000
2. Check that `http://localhost:3000/api/health` is accessible
3. Verify CORS settings if running on different machines (allow-origin)
4. Check Flutter app's `baseUrl` setting in `inventory_provider.dart`

# SmartSpares Hub - Complete Setup Guide

A comprehensive cross-platform Flutter application for mechanics and customers to browse spare parts, check real-time inventory, and view pricing.

## Project Structure

```
SmartSpares/
├── lib/                          # Flutter app source code
│   ├── main.dart                # App entry point
│   ├── models/                  # Data models (Part, etc.)
│   ├── data/                    # Mock data and data services
│   ├── providers/               # State management (ChangeNotifier)
│   ├── screens/                 # UI screens
│   └── widgets/                 # Reusable UI widgets
├── backend/                     # Node.js/Express backend
│   ├── server.js               # Express API server
│   ├── database.js             # SQLite database setup
│   ├── package.json            # Dependencies
│   └── README.md               # Backend documentation
├── pubspec.yaml                # Flutter dependencies
├── APK_BUILD_GUIDE.md          # Android APK build instructions
└── README.md                   # This file
```

## Quick Start

### 1. Flutter Web App

#### Prerequisites:
- Flutter SDK installed (add to PATH)
- Chrome browser

#### Run:
```bash
cd D:\Flutter\SmartSpares
D:\Flutter\flutter\bin\flutter pub get
D:\Flutter\flutter\bin\flutter run -d chrome
```

The app will open at `http://localhost:PORT`

### 2. Backend Server

#### Prerequisites:
- Node.js 14+ installed
- npm package manager

#### Setup:
```bash
cd backend
npm install
```

#### Run:
```bash
npm start
```

Backend will be available at `http://localhost:3000`

Health check: `http://localhost:3000/api/health`

### 3. Connecting Both

- The Flutter app automatically connects to `http://localhost:3000/api`
- If the backend is unavailable, the app falls back to mock data
- For production, update the `baseUrl` in `lib/providers/inventory_provider.dart`

## Key Features

### For Customers:
- Browse spare parts by category (Engine, Brakes, Suspension, Electrical, Accessories)
- Search parts by name, part number, or vehicle compatibility
- View retail pricing and availability status
- Add parts to cart/purchase

### For Mechanics:
- All customer features
- Access to professional/bulk pricing
- Quick "Reserve for Repair" action
- Batch ordering support (mock)

### General Features:
- Real-time inventory synchronization
- Modern, responsive UI with professional color scheme
- Seamless role switching (Customer ↔ Mechanic)
- Cross-platform support (Web, Android, iOS)

## User Roles

### Customer Mode
- Focused on retail shopping
- Standard pricing displayed
- Simple purchase workflow

### Mechanic Mode
- Professional features
- Discounted "Pro" pricing shown
- Direct availability for shop use
- Reserve parts for repairs

## API Endpoints

| Method | Endpoint | Description |
|--------|----------|-------------|
| GET | `/api/parts` | Get all parts |
| GET | `/api/parts/:id` | Get specific part |
| GET | `/api/parts/search/:query` | Search parts |
| GET | `/api/parts/category/:category` | Filter by category |
| POST | `/api/parts/:id/reserve` | Reserve a part |
| GET | `/api/categories` | Get all categories |
| GET | `/api/parts/:id/availability` | Check stock |

## Building for Distribution

### Android APK
See [APK_BUILD_GUIDE.md](APK_BUILD_GUIDE.md) for detailed instructions.

Quick build (debug):
```bash
D:\Flutter\flutter\bin\flutter build apk --debug
```

Production build (release):
```bash
D:\Flutter\flutter\bin\flutter build apk --release
```

Output: `build/app/outputs/flutter-apk/app-release.apk`

### iOS (macOS required)
```bash
flutter build ios --release
```

### Web
```bash
D:\Flutter\flutter\bin\flutter build web --release
```

## Database Schema

SQLite database with three tables:

### Parts Table
```sql
CREATE TABLE parts (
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
```

### Compatibility Table
```sql
CREATE TABLE compatibility (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  partId TEXT NOT NULL,
  compatibility TEXT NOT NULL,
  FOREIGN KEY(partId) REFERENCES parts(id)
)
```

### Reservations Table
```sql
CREATE TABLE reservations (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  partId TEXT NOT NULL,
  userRole TEXT NOT NULL,
  timestamp DATETIME DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY(partId) REFERENCES parts(id)
)
```

## Configuration

### Backend Port
Default: `3000`

To change:
```bash
PORT=5000 npm start
```

### Flutter App Base URL
Edit `lib/providers/inventory_provider.dart`:
```dart
static const String baseUrl = 'http://localhost:3000/api';
```

For remote servers:
```dart
static const String baseUrl = 'https://api.smartspares.com/api';
```

## Development

### Adding New Parts
Insert directly into database or via backend admin endpoint.

### Modifying Data Models
Update models in `lib/models/` and corresponding API endpoints in `backend/server.js`.

### UI Customization
- Colors: Edit theme in `lib/main.dart`
- Fonts: Add to `pubspec.yaml` and `lib/main.dart`
- Screens: Add new files to `lib/screens/`

## Troubleshooting

### Flutter App Issues

**"flutter command not found"**
- Add Flutter to PATH: Set `FLUTTER_HOME` environment variable
- Restart terminal after adding to PATH

**Backend connection fails**
- Ensure backend is running: `npm start`
- Check `baseUrl` in `inventory_provider.dart`
- Verify no network firewall blocking port 3000

**Fallback to mock data**
- App automatically uses mock data if backend is unavailable
- Check browser console for network errors

### Backend Issues

**"npm: command not found"**
- Install Node.js from nodejs.org
- Restart terminal after installation

**Port 3000 already in use**
```bash
PORT=3001 npm start
```

**Database errors**
- Delete `smartspares.db` and restart backend to reinitialize
- Check file permissions in backend folder

## Performance Optimization

### For Web
- Uses Flutter's Skia rendering
- Responsive breakpoints for mobile/tablet/desktop
- Lazy-loading of part images

### For Mobile
- Split APKs by architecture
- Image caching
- Incremental updates

## Security Notes

- Mock credentials (no auth system implemented)
- Cleartext traffic configured for localhost development
- For production, enable HTTPS and authentication
- Store API keys securely (use environment variables)

## License

Open source for demonstration purposes.

## Support & Documentation

- [Flutter Documentation](https://flutter.dev/docs)
- [Express.js Guide](https://expressjs.com/)
- [SQLite Reference](https://www.sqlite.org/docs.html)
- [Provider Package](https://pub.dev/packages/provider)

## Next Steps

1. **Backend Deployment**: Set up on cloud (AWS, Heroku, DigitalOcean)
2. **Authentication**: Add user login/registration
3. **Payments**: Integrate payment gateway (Stripe, PayPal)
4. **Notifications**: Add push notifications
5. **Admin Panel**: Create dashboard for inventory management
6. **Analytics**: Track user behavior and sales

## Contact

For issues or improvements, refer to project documentation or contact the development team.

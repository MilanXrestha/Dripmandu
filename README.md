# 🛍️ Dripmandu – Full-Stack E-Commerce App  
**Modern Clothing E-Commerce Platform built with Flutter, Node.js, Supabase & Firebase**

![Flutter](https://img.shields.io/badge/Flutter-02569B?style=for-the-badge&logo=flutter&logoColor=white)
![Node.js](https://img.shields.io/badge/Node.js-339933?style=for-the-badge&logo=nodedotjs&logoColor=white)
![Supabase](https://img.shields.io/badge/Supabase-3ECF8E?style=for-the-badge&logo=supabase&logoColor=white)
![Firebase](https://img.shields.io/badge/Firebase-FFCA28?style=for-the-badge&logo=firebase&logoColor=black)
![Vercel](https://img.shields.io/badge/Vercel-000000?style=for-the-badge&logo=vercel&logoColor=white)

---

## 📖 Overview

**Dripmandu** is a comprehensive full-stack e-commerce solution designed for the Nepali clothing market. The platform features a customer mobile app, admin desktop application, and robust backend infrastructure with real-time capabilities.

### 🎯 Key Components
- **Customer Mobile App** – Cross-platform Flutter app for iOS & Android
- **Admin Desktop App** – Flutter Desktop application for inventory & user management  
- **Backend API** – Node.js + Express deployed on Vercel with Supabase PostgreSQL

---

## ✨ Features

### 📱 Customer Mobile App
- **🔐 Multi-Provider Authentication** – Email/Password, Google, Facebook, Phone (Firebase Auth)
- **🛒 Shopping Experience** – Cart, Wishlist, Advanced Search & Filters
- **💳 Payment Integration** – eSewa SDK + Cash on Delivery
- **📹 Media Feed** – TikTok-style vertical video reels with smooth playback
- **📥 Download Manager** – Background/foreground queue with progress tracking
- **🌐 Offline Mode** – Local caching with Hive for seamless offline access
- **🔔 Push Notifications** – Real-time updates via Firebase Cloud Messaging
- **🌏 Localization** – Full English/Nepali language support
- **🎨 Theming** – Light/Dark mode with responsive design

### 💼 Admin Desktop Application
- **📊 Analytics Dashboard** – Real-time stats, charts, and insights
- **👥 User Management** – Browse, search, and manage customers
- **💰 Transaction Monitoring** – Payment tracking and filtering
- **🎬 Media Management** – Upload/edit content to Cloudinary/Firebase
- **📢 Notification Center** – Send targeted push notifications
- **🌗 Customization** – Theme switching & multi-language support

---

## 🏗️ Architecture

```
lib/
├── core/
│   ├── network/          # API client, interceptors
│   ├── di/               # Dependency injection
│   └── utils/            # Helpers, constants
├── data/
│   ├── datasources/      # Remote/local data sources
│   ├── models/           # Data models
│   └── repositories/     # Repository implementations
├── domain/
│   ├── entities/         # Business objects
│   ├── repositories/     # Repository contracts
│   └── usecases/         # Business logic
└── presentation/
    ├── blocs/            # State management
    ├── screens/          # UI screens
    └── widgets/          # Reusable components
```

**Design Patterns:**
- 🎯 **Clean Architecture** with separation of concerns
- 🔄 **BLoC Pattern** for state management
- 💉 **Service Locator** (GetIt) for dependency injection
- 🔗 **Repository Pattern** for data abstraction

---

## 🛠️ Tech Stack

| Component | Technology |
|-----------|------------|
| **Mobile/Desktop** | Flutter, Dart |
| **State Management** | BLoC, Cubit |
| **Backend** | Node.js, Express.js |
| **Database** | Supabase (PostgreSQL) |
| **Authentication** | Firebase Auth |
| **Cloud Storage** | Cloudinary, Firebase Storage |
| **Payments** | eSewa SDK |
| **Local Storage** | Hive, Shared Preferences |
| **Push Notifications** | Firebase Cloud Messaging |
| **Deployment** | Vercel |
| **API Communication** | Dio, Proto Buffers |

---

## 🚀 Getting Started

### Prerequisites
- Flutter SDK (3.0+)
- Node.js (16+)
- Git

### Installation

1. **Clone the repository**
```bash
git clone https://github.com/MilanXrestha/Dripmandu.git
cd Dripmandu
```

2. **Install Flutter dependencies**
```bash
flutter pub get
```

3. **Configure environment files**
```bash
# Create .env files for each environment
cp .env.example .env.dev
cp .env.example .env.staging
cp .env.example .env.prod
```

4. **Run the application**
```bash
# Development
flutter run --flavor dev -t lib/main_dev.dart

# Staging
flutter run --flavor staging -t lib/main_staging.dart

# Production
flutter run --flavor prod -t lib/main_prod.dart
```

### Backend Setup
```bash
cd backend
npm install
npm run dev
```

---

## 🔧 Configuration

### Environment Variables
```env
API_BASE_URL=https://api.dripmandu.com
SUPABASE_URL=your_supabase_url
SUPABASE_ANON_KEY=your_supabase_key
FIREBASE_API_KEY=your_firebase_key
CLOUDINARY_URL=your_cloudinary_url
ESEWA_MERCHANT_CODE=your_esewa_code
```

### Build Variants
| Flavor | Purpose | API Endpoint |
|--------|---------|--------------|
| `dev` | Development | `https://dev-api.dripmandu.com` |
| `staging` | Testing | `https://staging-api.dripmandu.com` |
| `prod` | Production | `https://api.dripmandu.com` |

---

## 📦 Key Packages

```yaml
dependencies:
  # Core
  flutter_bloc: ^8.1.3
  get_it: ^7.6.0
  dio: ^5.3.2
  
  # Firebase
  firebase_core: ^2.15.0
  firebase_auth: ^4.7.2
  cloud_firestore: ^4.8.4
  
  # Storage
  hive: ^2.2.3
  hive_flutter: ^1.1.0
  
  # UI
  cached_network_image: ^3.2.3
  shimmer: ^3.0.0
  flutter_screenutil: ^5.8.4
  
  # Payments
  esewa_flutter_sdk: ^2.0.0
```


---

## 🔮 Roadmap

- [ ] AI-powered product recommendations
- [ ] Live chat support with chatbot
- [ ] AR try-on feature
- [ ] Multi-vendor marketplace
- [ ] Real-time order tracking
- [ ] Social commerce integration
- [ ] Advanced analytics dashboard
- [ ] Loyalty rewards program

---

## 🤝 Contributing

Contributions are welcome! Please feel free to submit a Pull Request.

1. Fork the repository
2. Create your feature branch (`git checkout -b feature/AmazingFeature`)
3. Commit your changes (`git commit -m 'Add some AmazingFeature'`)
4. Push to the branch (`git push origin feature/AmazingFeature`)
5. Open a Pull Request

---

## 📄 License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

---

## 👨‍💻 Author

**Milan Shrestha**

[![GitHub](https://img.shields.io/badge/GitHub-100000?style=for-the-badge&logo=github&logoColor=white)](https://github.com/MilanXrestha)
[![LinkedIn](https://img.shields.io/badge/LinkedIn-0077B5?style=for-the-badge&logo=linkedin&logoColor=white)]([https://linkedin.com/in/milanshrestha](https://www.linkedin.com/in/milan-shrestha-45baba370/))
[![Email](https://img.shields.io/badge/Email-D14836?style=for-the-badge&logo=gmail&logoColor=white)](mailto:milan.xtha@gmail.com)

---

<p align="center">Made with ❤️ in Nepal</p>

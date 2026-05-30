# KRYPTHON FITNESS

App profesional de fitness multiplataforma (Android + iOS) construida con Flutter + Firebase.

---

## Estructura del proyecto

```
krypthon/
├── lib/
│   ├── core/           → Provider, Router
│   ├── models/         → UserModel, etc.
│   ├── services/       → AuthService, etc.
│   ├── screens/
│   │   ├── auth/       → LoginScreen
│   │   ├── admin/      → AdminHome, StudentsScreen, CreateStudent...
│   │   └── student/    → StudentHome
│   ├── widgets/        → KrypthonLogo, NeonButton, TextField
│   ├── theme/          → AppTheme, AppColors
│   └── main.dart
├── assets/
├── firebase/           → Firestore + Storage rules
└── pubspec.yaml
```

---

## Configuración Firebase

### 1. Crear proyecto en Firebase Console
- Ir a https://console.firebase.google.com
- Crear proyecto: `krypthon-fitness`
- Activar: Authentication (Email/Password), Firestore, Storage, Messaging

### 2. Instalar FlutterFire CLI
```bash
dart pub global activate flutterfire_cli
```

### 3. Configurar automáticamente
```bash
cd krypthon
flutterfire configure
```
Esto genera `lib/firebase_options.dart` con los valores reales.

### 4. Crear admin manualmente en Firebase Auth
- Ir a Firebase Console → Authentication → Agregar usuario
- Email: admin@krypthon.com / Contraseña: tu eliges
- Copiar el UID generado
- Ir a Firestore → Crear colección `users` → Documento con ese UID:
```json
{
  "email": "admin@krypthon.com",
  "name": "Admin Krypthon",
  "role": "admin",
  "isActive": true,
  "createdAt": "2026-01-01T00:00:00.000Z"
}
```

---

## Compilar

### Instalar dependencias
```bash
flutter pub get
```

### Android APK (debug)
```bash
flutter build apk --debug
# Salida: build/app/outputs/flutter-apk/app-debug.apk
```

### Android APK (release)
```bash
flutter build apk --release
# Salida: build/app/outputs/flutter-apk/app-release.apk
```

### Android App Bundle (para Play Store)
```bash
flutter build appbundle --release
# Salida: build/app/outputs/bundle/release/app-release.aab
```

### iOS (requiere Mac + Xcode)
```bash
flutter build ios --release
# Abrir ios/Runner.xcworkspace en Xcode → Archive → Distribute
```

---

## Fases de desarrollo

| Fase | Estado | Contenido |
|------|--------|-----------|
| **1** | ✅ Completa | Estructura, Firebase, Login, Roles, Routing |
| **2** | 🔜 Próxima | CRUD Rutinas, Nutrición, Progreso |
| **3** | 🔜 Próxima | Mensajes en tiempo real, Notificaciones |
| **4** | 🔜 Próxima | Analytics, Check-in con fotos, Estadísticas |

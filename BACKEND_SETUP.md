# Backend API Setup Guide

To connect your Flutter app to the Laravel backend, follow these steps:

## 1. Start Laravel Backend

In your Laravel project directory:

```bash
cd mcq_scanner_backend
php artisan serve
```

This will start the server at `http://127.0.0.1:8000`

---

## 2. Configure Base URL (Optional)

### For Testing on Emulator
The default configuration should work:
```dart
// In lib/scanner_service.dart
static const String baseUrl = 'http://127.0.0.1:8000';
```

### For Testing on Physical Device
You need to use your computer's IP address. 

**Find your IP:**
- Windows: Open CMD and run `ipconfig` (look for IPv4 Address)
- Mac/Linux: Run `ifconfig` or `ip addr`

**Update the base URL:**
```dart
// In lib/scanner_service.dart
static const String baseUrl = 'http://192.168.1.100:8000'; // Replace with your IP
```

---

## 3. Configure Android Permissions

### Add Internet Permission

Open `android/app/src/main/AndroidManifest.xml` and add:

```xml
<manifest xmlns:android="http://schemas.android.com/apk/res/android">
    <!-- Add this line -->
    <uses-permission android:name="android.permission.INTERNET"/>
    
    <application
        <!-- Add this attribute -->
        android:usesCleartextTraffic="true">
        <!-- Your existing configuration -->
    </application>
</manifest>
```

> **Note:** The `android:usesCleartextTraffic="true"` is necessary for HTTP (non-HTTPS) connections in development.

---

## 4. Testing Steps

1. **Start Laravel server** (as shown in step 1)
2. **Run the Flutter app**
3. **Log in** with `a@a.com` / `admin`
4. **Navigate to Scanner tab**
5. **Select an MCQ sheet image**
6. **Click "ANALYZE SHEET"**
7. **Configure the scan** (enter number of questions, choose answer input timing)
8. **Input correct answers**
9. **View results**

---

## 5. Error Handling

The app automatically handles:

- **Multiple answers detected**: Marked as wrong immediately (error flag)
- **No answer detected (null)**: Marked as wrong immediately (error flag)
- **Network errors**: Shows error message to user
- **Server errors**: Shows error message to user

---

## 6. Production Deployment

When deploying to production:

1. **Update base URL** to your production domain:
   ```dart
   static const String baseUrl = 'https://your-domain.com';
   ```

2. **Remove cleartext traffic** from `AndroidManifest.xml`:
   ```xml
   <!-- Remove this line in production -->
   android:usesCleartextTraffic="true"
   ```

3. **Use HTTPS** for secure communication

---

## Troubleshooting

### Connection Refused Error
- Ensure Laravel server is running
- Check that the IP address and port are correct
- Check firewall settings (allow port 8000)

### Timeout Errors
- Check your network connection
- Ensure Laravel backend is accessible from your device
- Large images may take longer to process

### API Errors
- Check Laravel logs: `storage/logs/laravel.log`
- Enable debug mode in `.env`: `APP_DEBUG=true`
- Test the API with Postman or curl first

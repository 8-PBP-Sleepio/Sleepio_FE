# Sleepio FE

Flutter frontend for Sleepio.

## Google Sign-In setup

The login screen sends the Google `id_token` to the backend endpoint:

```text
POST /api/auth/google
```

Expected backend response shape is the same as normal login:

```json
{
  "status": true,
  "data": {
    "access_token": "...",
    "token_type": "Bearer",
    "user": {}
  }
}
```

### Android

Create an Android OAuth client in Google Cloud or Firebase with:

```text
Package name: com.sleepio.app
```

Use the SHA-1 from the key that signs the build. For debug builds on Windows:

```powershell
keytool -list -v -alias androiddebugkey -keystore "$env:USERPROFILE\.android\debug.keystore" -storepass android -keypass android
```

This machine's current debug SHA-1:

```text
AA:9C:71:60:5E:82:D4:90:F8:FC:F0:8D:01:0A:2C:0D:BB:52:B3:7B
```

Also create a Web OAuth client. Pass that Web client ID when running Flutter:

```powershell
flutter run --dart-define=GOOGLE_CLIENT_ID=YOUR_WEB_CLIENT_ID.apps.googleusercontent.com
```

`GOOGLE_SERVER_CLIENT_ID` is also supported. If it is omitted, the app reuses `GOOGLE_CLIENT_ID` for backend ID-token login.

If you run from VS Code, edit `.vscode/launch.json` and replace `PASTE_WEB_CLIENT_ID_HERE.apps.googleusercontent.com` with the Web OAuth client ID from Google Cloud.

If you run from Android Studio, open Run > Edit Configurations and add this to Additional run args:

```text
--dart-define=GOOGLE_CLIENT_ID=YOUR_WEB_CLIENT_ID.apps.googleusercontent.com
```

### Web

Use the same Web OAuth client ID, then add your local origin in Google Cloud > OAuth client > Authorized JavaScript origins. Example:

```text
http://localhost
http://localhost:7357
```

Run Chrome on a fixed port:

```powershell
flutter run -d chrome --web-hostname localhost --web-port 7357 --dart-define=GOOGLE_CLIENT_ID=YOUR_WEB_CLIENT_ID.apps.googleusercontent.com
```

### Backend note

The backend must verify the Google ID token against the same Web client ID, create or find the user, then return the Sleepio API token.

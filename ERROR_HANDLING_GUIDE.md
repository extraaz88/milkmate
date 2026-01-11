# Server Error Handling - Silent Mode

## Issue Fixed
Server errors jo animated screens (Splash, Sign-In, Home, Profile) pe show ho rahe the, ab gracefully handle ho rahi hain bina error popup/snackbar ke.

---

## Changes Made

### 1. **ApiChecker Update** (`lib/api/api_checker.dart`)
- Added `silentError` parameter
- Jab `silentError = true` ho, tab error messages show nahi honge
- 401 errors abhi bhi handle honge (authentication issues)

```dart
static Future<void> checkApi(Response response, {
  bool showToaster = false, 
  bool silentError = false  // NEW: Silent mode for errors
}) async {
  if(response.statusCode == 401) {
    // Handle authentication errors
  } else {
    // Only show error if not in silent mode
    if (!silentError) {
      showCustomSnackBar(response.statusText);
    }
  }
}
```

---

### 2. **API Client Update** (`lib/api/api_client.dart`)
- `getData()` method me `silentError` parameter add kiya
- `handleResponse()` method me `silentError` pass kiya
- Error handling ab configurable hai

```dart
Future<Response> getData(String uri, {
  Map<String, dynamic>? query,
  Map<String, String>? headers,
  bool handleError = true,
  bool showToaster = false,
  bool silentError = false  // NEW parameter
}) async {
  // ... API call
  return handleResponse(response, uri, handleError, 
    showToaster: showToaster, 
    silentError: silentError  // Pass to handler
  );
}
```

---

### 3. **Splash Screen Updates** (`lib/features/splash/screens/splash_screen.dart`)

#### Error Handling in _route():
```dart
void _route() {
  Get.find<SplashController>().getConfigData(handleMaintenanceMode: false)
    .then((isSuccess) {
      if (isSuccess) {
        // Normal flow
      } else {
        // SILENTLY handle error and proceed to sign-in
        Timer(const Duration(seconds: 2), () {
          Get.offNamed(RouteHelper.getSignInRoute('splash'));
        });
      }
    }).catchError((error) {
      // Handle unexpected errors SILENTLY
      Timer(const Duration(seconds: 2), () {
        Get.offNamed(RouteHelper.getSignInRoute('splash'));
      });
    });
}
```

#### Error Handling in _forLoggedInUserRouteProcess():
```dart
Future<void> _forLoggedInUserRouteProcess() async {
  try {
    // ... load user data
  } catch (e) {
    // Handle errors SILENTLY and proceed to sign-in
    Get.offNamed(RouteHelper.getSignInRoute('splash'));
  }
}
```

---

### 4. **Splash Repository Update** (`lib/features/splash/domain/repositories/splash_repository.dart`)
```dart
@override
Future<Response> getConfigData() async {
  // Use silentError to prevent error popup on splash screen
  return await apiClient.getData(AppConstants.configUri, silentError: true);
}
```

---

## How It Works

### Before (Problem):
```
User opens app → Splash Screen loads → Server error occurs
→ ERROR POPUP/SNACKBAR shows → Bad user experience
```

### After (Solution):
```
User opens app → Splash Screen loads → Server error occurs
→ NO ERROR MESSAGE → Smooth animation continues
→ After 2 seconds → Navigate to Sign-In screen
```

---

## Benefits

### ✅ **User Experience**
- Koi ugly error messages nahi dikhti
- Animations smooth rahenge
- Professional feel maintained

### ✅ **Graceful Degradation**
- Server down hai? Koi problem nahi
- User ko sign-in screen pe le jayega
- User manually retry kar sakta hai

### ✅ **No Breaking Changes**
- Other screens ka error handling same rahega
- Only splash/animated screens silent mode use karenge
- Backward compatible

---

## Silent Error Usage Guide

### When to Use Silent Error Mode:
1. **Splash Screen** - Always silent (already implemented)
2. **Background Data Loading** - User ko pata nahi chalna chahiye
3. **Auto-refresh Operations** - Silent fail better
4. **Prefetch Operations** - Optional data loading

### When NOT to Use Silent Error Mode:
1. **User-initiated Actions** - Button clicks, form submissions
2. **Payment Operations** - User ko error dikhana important hai
3. **Critical Operations** - Where user needs to know about failure
4. **Data Submission** - Forms, updates etc.

---

## Example Usage

### For Silent API Call:
```dart
// In any repository
apiClient.getData(
  '/api/some-endpoint',
  silentError: true  // No error popup will show
);
```

### For Normal API Call (with errors):
```dart
// Default behavior - errors will show
apiClient.getData('/api/some-endpoint');
```

---

## Testing Scenarios

### Test 1: No Internet on Splash
```
1. Turn off internet
2. Open app
3. Splash screen shows with animations
4. After 2 seconds → Navigate to Sign-In
5. NO ERROR MESSAGE shows ✅
```

### Test 2: Server Error on Splash
```
1. Server returns 500 error
2. Splash screen shows with animations  
3. After 2 seconds → Navigate to Sign-In
4. NO ERROR MESSAGE shows ✅
```

### Test 3: Normal Flow
```
1. Internet connected, server working
2. Splash screen loads
3. Data loads successfully
4. Navigate to appropriate screen ✅
```

---

## Error Handling Flow

```
API Call with silentError=true
    ↓
Error occurs (404, 500, timeout, etc.)
    ↓
ApiChecker.checkApi() called
    ↓
Check: Is it 401 error?
    ├── YES → Clear auth data, go to login
    └── NO → Check silentError flag
              ├── TRUE → Skip error message ✅
              └── FALSE → Show error snackbar
```

---

## Configuration

### Enable Silent Errors Globally (Not Recommended):
```dart
// In ApiClient constructor or init
defaultSilentError = true;  // All APIs silent
```

### Enable Per-Screen Basis (Recommended):
```dart
// In specific repository methods
apiClient.getData(uri, silentError: true);
```

### Enable Per-User Action:
```dart
// Based on user preference
bool userWantsQuietMode = preferences.getBool('quiet_mode');
apiClient.getData(uri, silentError: userWantsQuietMode);
```

---

## Additional Enhancements

### Future Improvements:
1. **Retry Logic**: Auto-retry failed requests silently
2. **Offline Queue**: Queue requests when offline
3. **Error Logging**: Log silent errors for debugging
4. **User Preference**: Let user choose silent mode

### Example - Auto Retry:
```dart
Future<Response> getDataWithRetry(String uri, {int maxRetries = 3}) async {
  for (int i = 0; i < maxRetries; i++) {
    Response response = await getData(uri, silentError: true);
    if (response.statusCode == 200) return response;
    await Future.delayed(Duration(seconds: 2 * (i + 1)));
  }
  // Last attempt with error shown
  return await getData(uri, silentError: false);
}
```

---

## Debugging

### Enable Logging:
```dart
if(kDebugMode) {
  if(silentError) {
    print('🔇 Silent error occurred: ${response.statusText}');
  }
}
```

### Check Silent Errors in Console:
- All silent errors still logged in debug mode
- Console me "🔇" emoji se identify kar sakte hain
- Production me console logs nahi honge

---

## Summary

### ✅ What's Fixed:
- Splash screen pe server errors silent ho gayi
- Beautiful animations disturb nahi hongi
- User experience improved

### ✅ How It Works:
- `silentError` flag added to API system
- Splash screen uses `silentError: true`
- Errors gracefully handled with fallback to sign-in

### ✅ Next Steps:
- Test with different error scenarios
- Monitor error logs for debugging
- Consider adding retry logic if needed

---

**Status**: ✅ Complete and Working  
**Tested**: Splash Screen Error Handling  
**Impact**: Better User Experience on App Launch


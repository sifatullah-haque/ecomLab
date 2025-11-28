# Firestore Security Rules Setup

## Copy and Paste These Rules in Firebase Console

1. Go to Firebase Console: https://console.firebase.google.com/
2. Select your project: **ecomProject** (ecomproject-e3e70)
3. Click **"Firestore Database"** in the left sidebar
4. Click on the **"Rules"** tab
5. **Delete all existing rules** and paste the following:

```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    // Orders collection - authenticated users can create and read their own orders
    match /orders/{orderId} {
      // Allow read if user is authenticated and owns the order
      allow read: if request.auth != null && 
                     (resource == null || request.auth.uid == resource.data.userId);
      
      // Allow create if user is authenticated and sets their own userId
      allow create: if request.auth != null && 
                      request.auth.uid == request.resource.data.userId;
      
      // Allow update/delete if user is authenticated and owns the order
      allow update, delete: if request.auth != null && 
                              request.auth.uid == resource.data.userId;
    }
  }
}
```

6. Click **"Publish"** button

## Alternative: Test Mode Rules (For Development Only)

If you want to test quickly without restrictions (NOT for production):

```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    match /{document=**} {
      allow read, write: if request.auth != null;
    }
  }
}
```

⚠️ **Warning**: The test mode rules above allow any authenticated user to read/write all documents. Only use for development!

## After Setting Rules

1. Wait a few seconds for rules to propagate
2. Restart your Flutter app completely
3. Try placing an order again

The collection will be created automatically when you place your first order!


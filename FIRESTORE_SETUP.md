# Firestore Setup Guide

## The Error: "Unable to establish connection on channel"

This error typically occurs when Firestore is not enabled in your Firebase Console. Follow these steps to fix it:

## Step 1: Enable Firestore in Firebase Console

1. Go to [Firebase Console](https://console.firebase.google.com/)
2. Select your project: **ecomProject** (ecomproject-e3e70)
3. In the left sidebar, click on **"Firestore Database"**
4. If you see a "Create database" button, click it
5. Choose **"Start in test mode"** (for development)
6. Select a location (choose the closest to your users)
7. Click **"Enable"**

## Step 2: Set Firestore Security Rules

After enabling Firestore, you need to set up security rules:

1. In Firestore Database, go to the **"Rules"** tab
2. Replace the rules with:

```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    // Orders collection - users can only read/write their own orders
    match /orders/{orderId} {
      allow read, write: if request.auth != null && request.auth.uid == resource.data.userId;
      allow create: if request.auth != null && request.auth.uid == request.resource.data.userId;
    }
  }
}
```

3. Click **"Publish"**

## Step 3: Create Firestore Index (if needed)

If you get an index error, Firebase will provide a link to create it automatically. Click the link and create the index.

Alternatively, manually create an index:
- Collection: `orders`
- Fields: `userId` (Ascending), `orderDate` (Descending)

## Step 4: Rebuild Your App

After enabling Firestore:

```bash
cd /Volumes/Work/ecomProject/clothing
flutter clean
flutter pub get
flutter run
```

## Step 5: Verify Firestore is Working

1. Try placing an order in your app
2. Go to Firebase Console > Firestore Database
3. You should see the `orders` collection with your order data

## Troubleshooting

### If the error persists:

1. **Check Internet Connection**: Make sure your device/emulator has internet access
2. **Check Firebase Project**: Verify you're using the correct Firebase project
3. **Check Authentication**: Make sure the user is logged in before placing orders
4. **Restart the App**: Close and reopen the app after enabling Firestore
5. **Check Logs**: Look for more detailed error messages in the console

### Common Issues:

- **"Permission denied"**: Check your Firestore security rules
- **"Index required"**: Create the composite index as suggested by Firebase
- **"Network error"**: Check your internet connection and Firebase project status

## Testing Firestore Connection

You can test if Firestore is working by checking the Firebase Console:
1. Place an order in the app
2. Go to Firestore Database in Firebase Console
3. You should see a new document in the `orders` collection

If you don't see the order, Firestore might not be enabled or there's a configuration issue.


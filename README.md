# Product List App with Multi-Source Data Repository & Caching

📌 Overview
This Flutter project demonstrates a multi-source data repository layer using a Repository Pattern to
fetch product data from both a cache and a network API. It includes staleness detection, offline
fallback, and state management using the Provider package.

# The app showcases how to:

Load data from cache first for instant UI updates.

Fetch updated data from the network when available.

Handle offline states gracefully.

Allow manual refresh and cache clearing.

🏗 Architecture
Repository Pattern
The architecture follows the Repository Pattern where:

# UI Layer → interacts with the Provider for state management.

# Provider Layer → requests data from the Repository.

# Repository Layer → fetches data from CacheService and/or ApiService.

# CacheService → stores and retrieves data temporarily.

# ApiService → fetches fresh data from the remote API.

////////////////
UI (ProductsScreen)
↓
Provider (ProductProvider)
↓
Repository (ProductRepository)
↙ ↘
CacheService ApiService
# 🛠 State Management
**We use Provider because:**

1. It’s lightweight and easy to integrate.
2. It supports reactive UI updates.
3. t works well with multi-source, asynchronous data flows where the UI can be updated from either
4. cache or network in real-time.
5. It allows us to represent loading states, error states, and data source origins clearly.

# The provider uses an enum LoadingState to track:

* initial → Initial state.
* loadingFromCache → Fetching from local cache.
* loadingFromNetwork → Fetching from remote API.
* loaded → Data successfully loaded.
* error → Failed to load data.

# 💾 Caching & Staleness Detection
We use a CacheEntry<T> model to store:

data → Cached list of products.

timestamp → Time when data was cached.

Cache expiry logic:
bool isStale(Duration maxAge) {
return DateTime.now().difference(timestamp) > maxAge;
}

* Cache lifetime: 5 minutes (_maxAge = Duration(minutes: 5)).
* If data is stale or empty → fetch from network.
* If network fails but cache exists → fallback to cached data.
* If no cache and network fails → show error state.


📋 Testing Different States
Loading from Cache
Run the app once with internet.

Restart the app within 5 minutes.

You should see the "Loading from cache..." status briefly.

Loading from Network
Wait 5 minutes or clear the cache from the menu.

The app fetches data directly from the network.

Offline with Cached Data
Run the app with internet to cache data.

Turn off internet and restart the app.

You will see cached data with a warning:
"No internet connection. Showing saved data."

Offline without Cache
Clear the cache from the menu.

Turn off internet and reload.

You should see the red error box:
"No Internet Connection"

# 📦 Dependencies

This project uses the following Flutter packages:

provider	^6.0.5	State management for handling UI updates based on data changes.
http	^1.2.1	For making network requests to fetch data from the API.
cupertino_icons	^1.0.8	Provides iOS-style icons.

# 📡 API Used
We are using the DummyJSON Products API with randomized pagination for dynamic results:
https://dummyjson.com/products?limit=10&skip=random
# 📂 Project Structure
lib/
├── models/
│ ├── cache_entry.dart
│ └── product.dart
├── providers/
│ └── product_provider.dart
├── repositories/
│ └── product_repository.dart
├── screens/
│ ├── product_card.dart
│ └── products_screen.dart
├── services/
│ ├── api_service.dart
│ └── cache_service.dart
└── main.dart
# 🎯 Features
✅ Repository pattern for clean architecture

✅ Multi-source data fetching (cache + network)

✅ Cache staleness detection

✅ Offline fallback

✅ Manual refresh and cache clear

✅ State-driven UI updates


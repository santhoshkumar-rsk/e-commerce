# E-Commerce App

A simple Flutter e-commerce app with **product listing**, **product details**, **cart**, and **wishlist** features — built using **GetX** for state management, **Dio** for API handling, and **CachedNetworkImage** for image caching.

---

## Features

### Product List
- Fetches products from [FakeStore API](https://fakestoreapi.com/products)
- Displays products in a grid view
- Search, sort by price, and category filter
- Smooth scrolling with cached images

### Product Details
- Shows image, title, price, and description
- Add to Cart button (shows "Added" if already in cart)
- Add or remove from Wishlist

### Cart Page
- Add, remove, or update quantity
- Shows total price
- Checkout button (demo)

### Wishlist Page
- View all saved products
- Add or remove from wishlist
- Add to cart from wishlist

---

## Tech Used
- **Flutter**
- **GetX** (state management)
- **Dio** (API requests)
- **CachedNetworkImage** (image caching)
- **FakeStore API**

---

## Installation

```bash
# Clone this repo
git clone https://github.com/yourusername/flutter_ecommerce_app.git

# Move into folder
cd flutter_ecommerce_app

# Get packages
flutter pub get

# Run the app
flutter run

Firestore collection: products

Each document ID can be auto-generated. Document fields:
- name: string
- description: string
- price: number (double)
- category: string (e.g., "Women", "Men", "Kids", "Accessories")
- imageUrl: string (http URL to hosted image or storage URL)
- sizes: array of strings
- isFeatured: boolean
- stock: number (int)
- createdAt: Firestore timestamp
- oldPrice: number (optional)
- rating: number (optional)
- reviews: number (optional)
- colorHex: array of hex color strings (optional), e.g., ["#FFFFFF", "#000000"]

Sample product documents (8 items)

1) {
  "name": "Laverna Wrap Midi Dress",
  "description": "Elegant wrap midi dress with premium fabric and flattering fit.",
  "price": 4500.0,
  "oldPrice": 5500.0,
  "category": "Women",
  "imageUrl": "https://example.com/images/laverna.jpg",
  "sizes": ["XS","S","M","L","XL"],
  "isFeatured": true,
  "stock": 12,
  "createdAt": firebase.firestore.Timestamp.fromDate(new Date())
}

2) {
  "name": "Formal Men Shoes",
  "description": "Premium formal shoes with cushioned sole.",
  "price": 5490.0,
  "category": "Men",
  "imageUrl": "https://example.com/images/formal_shoe.jpg",
  "sizes": ["39","40","41","42","43"],
  "isFeatured": true,
  "stock": 20,
  "createdAt": firebase.firestore.Timestamp.fromDate(new Date())
}

3) {
  "name": "Womens Summer Sunglasses",
  "description": "Trendy sunglasses with gradient lens.",
  "price": 3290.0,
  "category": "Accessories",
  "imageUrl": "https://example.com/images/sunglasses.jpg",
  "sizes": ["Free"],
  "isFeatured": true,
  "stock": 50,
  "createdAt": firebase.firestore.Timestamp.fromDate(new Date())
}

4) {
  "name": "Kids Tops",
  "description": "Soft and colorful kids top for daily wear.",
  "price": 2890.0,
  "category": "Kids",
  "imageUrl": "https://example.com/images/kids_top.jpg",
  "sizes": ["2Y","4Y","6Y","8Y"],
  "isFeatured": false,
  "stock": 30,
  "createdAt": firebase.firestore.Timestamp.fromDate(new Date())
}

5) {
  "name": "Crystal Ring",
  "description": "A sparkling crystal ring for special moments.",
  "price": 3590.0,
  "category": "Accessories",
  "imageUrl": "https://example.com/images/ring.jpg",
  "sizes": ["6","7","8"],
  "isFeatured": false,
  "stock": 25,
  "createdAt": firebase.firestore.Timestamp.fromDate(new Date())
}

6) {
  "name": "Romantic Perfume 50ml",
  "description": "Soft romantic fragrance for daily freshness.",
  "price": 2490.0,
  "category": "Women",
  "imageUrl": "https://example.com/images/perfume.jpg",
  "sizes": ["50ml"],
  "isFeatured": false,
  "stock": 40,
  "createdAt": firebase.firestore.Timestamp.fromDate(new Date())
}

7) {
  "name": "Anix Gold Watch",
  "description": "Classic gold watch suitable for special events.",
  "price": 5490.0,
  "category": "Accessories",
  "imageUrl": "https://example.com/images/watch.jpg",
  "sizes": ["Free"],
  "isFeatured": true,
  "stock": 15,
  "createdAt": firebase.firestore.Timestamp.fromDate(new Date())
}

8) {
  "name": "Product Rubber Shoe",
  "description": "Comfortable slip-on rubber shoes.",
  "price": 3990.0,
  "category": "Men",
  "imageUrl": "https://example.com/images/rubber_shoe.jpg",
  "sizes": ["39","40","41","42","43"],
  "isFeatured": false,
  "stock": 22,
  "createdAt": firebase.firestore.Timestamp.fromDate(new Date())
}

Upload notes:
- Use the Firebase Console → Firestore → Start collection 'products' and add documents with the above fields.
- For `createdAt` in the console, select `Timestamp` → use current time.
- For `imageUrl`, you can upload images to Firebase Storage and use the public URL, or host images externally.

*** End of seed guide ***
const crypto = require('crypto');
const serviceAccount = require('./serviceAccountKey.json.json');

const projectId = serviceAccount.project_id || 'rinas-fashion-phase1';
const database = '(default)';
const firestoreDocumentPath = `projects/${projectId}/databases/${database}/documents`;
const firestoreBaseUrl =
  `https://firestore.googleapis.com/v1/projects/${projectId}` +
  `/databases/${database}/documents`;

const products = [
  {
    id: 'floral-summer-dress',
    name: 'Floral Summer Dress',
    description: 'Lightweight floral dress with a comfortable relaxed fit.',
    price: 4500,
    category: 'Dresses',
    imageUrl: 'assets/images/products/dress_pink.jpg',
    sizes: ['S', 'M', 'L'],
    isFeatured: true,
    stock: 15,
  },
  {
    id: 'men-classic-linen-shirt',
    name: 'Men Classic Linen Shirt',
    description: 'Breathable linen shirt for casual and smart outfits.',
    price: 3200,
    category: 'Men',
    imageUrl: 'assets/images/products/men_shirt.jpg',
    sizes: ['M', 'L', 'XL'],
    isFeatured: true,
    stock: 20,
  },
  {
    id: 'women-high-waist-jeans',
    name: 'Women High Waist Jeans',
    description: 'Everyday high waist jeans with stretch denim comfort.',
    price: 5200,
    category: 'Women',
    imageUrl: 'assets/images/products/laverna.jpg',
    sizes: ['S', 'M', 'L', 'XL'],
    isFeatured: true,
    stock: 18,
  },
  {
    id: 'formal-leather-shoes',
    name: 'Formal Leather Shoes',
    description: 'Polished leather shoes suitable for office and events.',
    price: 8500,
    category: 'Shoes',
    imageUrl: 'assets/images/products/formal_shoe.jpg',
    sizes: ['40', '41', '42', '43'],
    isFeatured: false,
    stock: 12,
  },
  {
    id: 'mini-shoulder-bag',
    name: 'Mini Shoulder Bag',
    description: 'Compact shoulder bag with a clean modern finish.',
    price: 3900,
    category: 'Bags',
    imageUrl: 'assets/images/products/featured_perfume.jpg',
    sizes: ['One Size'],
    isFeatured: true,
    stock: 22,
  },
  {
    id: 'gold-plated-hoop-earrings',
    name: 'Gold Plated Hoop Earrings',
    description: 'Simple gold plated hoops for daily styling.',
    price: 1800,
    category: 'Accessories',
    imageUrl: 'assets/images/products/ring.jpg',
    sizes: ['One Size'],
    isFeatured: false,
    stock: 30,
  },
  {
    id: 'elegant-evening-dress',
    name: 'Elegant Evening Dress',
    description: 'Elegant long dress designed for parties and functions.',
    price: 9800,
    category: 'Dresses',
    imageUrl: 'assets/images/products/laverna.jpg',
    sizes: ['S', 'M', 'L'],
    isFeatured: true,
    stock: 10,
  },
  {
    id: 'men-slim-fit-chinos',
    name: 'Men Slim Fit Chinos',
    description: 'Slim fit chinos with a soft cotton blend feel.',
    price: 4700,
    category: 'Men',
    imageUrl: 'assets/images/products/category_men.jpg',
    sizes: ['30', '32', '34', '36'],
    isFeatured: false,
    stock: 16,
  },
  {
    id: 'women-casual-blouse',
    name: 'Women Casual Blouse',
    description: 'Soft casual blouse for office wear and weekends.',
    price: 2950,
    category: 'Women',
    imageUrl: 'assets/images/products/category_girls.jpg',
    sizes: ['S', 'M', 'L', 'XL'],
    isFeatured: true,
    stock: 25,
  },
  {
    id: 'comfort-sneakers',
    name: 'Comfort Sneakers',
    description: 'Lightweight sneakers built for all-day comfort.',
    price: 6900,
    category: 'Shoes',
    imageUrl: 'assets/images/products/rubber_shoe.jpg',
    sizes: ['39', '40', '41', '42', '43'],
    isFeatured: false,
    stock: 14,
  },
];

function base64Url(input) {
  return Buffer.from(input)
    .toString('base64')
    .replace(/=/g, '')
    .replace(/\+/g, '-')
    .replace(/\//g, '_');
}

function signJwt() {
  const now = Math.floor(Date.now() / 1000);
  const header = {
    alg: 'RS256',
    typ: 'JWT',
  };
  const payload = {
    iss: serviceAccount.client_email,
    scope: 'https://www.googleapis.com/auth/datastore',
    aud: 'https://oauth2.googleapis.com/token',
    iat: now,
    exp: now + 3600,
  };

  const unsignedToken = `${base64Url(JSON.stringify(header))}.${base64Url(
    JSON.stringify(payload),
  )}`;

  const signature = crypto
    .createSign('RSA-SHA256')
    .update(unsignedToken)
    .sign(serviceAccount.private_key, 'base64')
    .replace(/=/g, '')
    .replace(/\+/g, '-')
    .replace(/\//g, '_');

  return `${unsignedToken}.${signature}`;
}

async function getAccessToken() {
  const response = await fetch('https://oauth2.googleapis.com/token', {
    method: 'POST',
    headers: {
      'Content-Type': 'application/x-www-form-urlencoded',
    },
    body: new URLSearchParams({
      grant_type: 'urn:ietf:params:oauth:grant-type:jwt-bearer',
      assertion: signJwt(),
    }),
  });

  const body = await response.json();
  if (!response.ok) {
    throw new Error(`OAuth failed: ${JSON.stringify(body)}`);
  }

  return body.access_token;
}

function stringArray(values) {
  return {
    arrayValue: {
      values: values.map((value) => ({ stringValue: value })),
    },
  };
}

function productToFirestoreFields(product, createdAt) {
  return {
    name: { stringValue: product.name },
    description: { stringValue: product.description },
    price: { integerValue: product.price },
    category: { stringValue: product.category },
    imageUrl: { stringValue: product.imageUrl },
    sizes: stringArray(product.sizes),
    isFeatured: { booleanValue: product.isFeatured },
    stock: { integerValue: product.stock },
    createdAt: { timestampValue: createdAt },
  };
}

async function requestJson(url, options) {
  const response = await fetch(url, options);
  const text = await response.text();
  const body = text ? JSON.parse(text) : {};

  if (!response.ok) {
    throw new Error(`${response.status} ${response.statusText}: ${JSON.stringify(body)}`);
  }

  return body;
}

async function seedProducts() {
  const token = await getAccessToken();
  const headers = {
    Authorization: `Bearer ${token}`,
    'Content-Type': 'application/json',
  };

  const createdAt = new Date().toISOString();
  const writes = products.map((product) => ({
    update: {
      name: `${firestoreDocumentPath}/products/${product.id}`,
      fields: productToFirestoreFields(product, createdAt),
    },
  }));

  await requestJson(
    `https://firestore.googleapis.com/v1/projects/${projectId}` +
      `/databases/${database}/documents:batchWrite`,
    {
      method: 'POST',
      headers,
      body: JSON.stringify({ writes }),
    },
  );

  console.log(`Seed complete: ${products.length} products added or updated.`);
}

seedProducts().catch((error) => {
  console.error('Seed failed:', error.message);
  process.exit(1);
});

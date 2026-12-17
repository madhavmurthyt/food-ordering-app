# API Contract — Milestones 1, 3, 4 & 5

> Version: 3.0 | Date: 2026-11-23
> Base URL: `{REACT_APP_API_URL}/api` (default: `http://localhost:8080/api`)
> Auth: Bearer token in `Authorization` header (unless noted as Public)

This contract defines the exact REST endpoints Dev 1 (Backend) must implement and Dev 2 (Frontend) must consume for Milestone 1. Both teams can build in parallel against these specs.

---

## Existing Endpoints (unchanged, for reference)

These already work and are NOT changing in M1.

| Method | Path | Auth | Notes |
|--------|------|------|-------|
| POST | `/customer/signup` | Public | Register new customer |
| POST | `/customer/login` | Basic | Login by contact number |
| POST | `/customer/google-login` | Public | Google SSO |
| POST | `/customer/logout` | Bearer | Invalidate token |
| PUT | `/customer` | Bearer | Update name |
| PUT | `/customer/password` | Bearer | Change password |
| GET | `/restaurant` | Public | List all restaurants |
| GET | `/restaurant/{name}` | Public | Search restaurants |
| GET | `/restaurant/{id}` | Public | Restaurant details |
| PUT | `/restaurant/{id}` | Bearer | Update rating |
| GET | `/category` | Public | All categories |
| GET | `/category/{name}` | Public | Category by name |
| GET | `/item/restaurant/{id}` | Public | Items by restaurant |
| GET | `/address/customer` | Bearer | Customer addresses |
| POST | `/address` | Bearer | Save address |
| DELETE | `/address/{id}` | Bearer | Delete address |
| GET | `/states` | Public | All states |
| GET | `/payment` | Public | Payment methods |
| POST | `/order` | Bearer | Place order |
| GET | `/order` | Bearer | Customer's orders |
| GET | `/order/coupon/{name}` | Bearer | Get coupon by name |

---

## New / Modified Endpoints for M1

---

### 1. Login Response Change (M1-03)

**Endpoint:** `POST /customer/login` (MODIFIED response only)
**Auth:** Basic

**Response (200 OK):**
```json
{
  "id": "uuid-string",
  "first_name": "John",
  "last_name": "Doe",
  "contact_number": "1234567890",
  "email_address": "john@example.com",
  "message": "LOGGED IN SUCCESSFULLY",
  "role": "CUSTOMER"
}
```

**Change:** Added `role` field. Same for Google login response.

**Header:** `access-token: <jwt-token>` (unchanged)

---

### 2. Google Login Response Change (M1-03)

**Endpoint:** `POST /customer/google-login` (MODIFIED response only)
**Auth:** Public

**Response (200 OK):**
```json
{
  "id": "uuid-string",
  "first_name": "John",
  "last_name": "Doe",
  "contact_number": null,
  "email_address": "john@gmail.com",
  "message": "LOGGED IN SUCCESSFULLY",
  "role": "CUSTOMER"
}
```

**Change:** Added `role` field.

---

### 3. Email Login (M1-04)

**Endpoint:** `POST /customer/login` (MODIFIED — accepts email as username)
**Auth:** Basic (`email:password` OR `contactNumber:password`)

The backend detects which field was sent:
- If username contains `@` → lookup by email
- Else → lookup by contact_number (existing behavior)

**Responses:** Same as current login response (with `role` field added per M1-03).

**Errors:**
| Status | Code | Message |
|--------|------|---------|
| 401 | ATH-001 | This contact number / email has not been registered |
| 401 | ATH-002 | Password failed |

---

### 4. Admin — Dashboard Stats (M1-06)

**Endpoint:** `GET /admin/dashboard`
**Auth:** Bearer (ADMIN role required)

**Response (200 OK):**
```json
{
  "total_orders": 142,
  "total_revenue": 28450.00,
  "active_users": 87,
  "total_restaurants": 15
}
```

**Errors:**
| Status | Code | Message |
|--------|------|---------|
| 403 | AUT-001 | You are not authorized to perform this operation |

---

### 5. Admin — List Users (M1-03, M1-06)

**Endpoint:** `GET /admin/users?page=0&size=20`
**Auth:** Bearer (ADMIN role required)

**Query params:**
| Param | Type | Default | Description |
|-------|------|---------|-------------|
| page | int | 0 | Zero-indexed page number |
| size | int | 20 | Items per page |

**Response (200 OK):**
```json
{
  "users": [
    {
      "id": "uuid-string",
      "first_name": "John",
      "last_name": "Doe",
      "email": "john@example.com",
      "contact_number": "1234567890",
      "role": "CUSTOMER",
      "auth_provider": "LOCAL"
    }
  ],
  "page": 0,
  "size": 20,
  "total": 87
}
```

---

### 6. Admin — Change User Role (M1-03)

**Endpoint:** `PUT /admin/users/{customerUuid}/role`
**Auth:** Bearer (ADMIN role required)
**Content-Type:** `application/json`

**Request:**
```json
{
  "role": "RESTAURANT_OWNER"
}
```

**Valid roles:** `CUSTOMER`, `RESTAURANT_OWNER`, `DRIVER`, `ADMIN`

**Response (200 OK):**
```json
{
  "id": "uuid-string",
  "first_name": "John",
  "role": "RESTAURANT_OWNER",
  "message": "USER ROLE UPDATED SUCCESSFULLY"
}
```

**Errors:**
| Status | Code | Message |
|--------|------|---------|
| 403 | AUT-001 | You are not authorized to perform this operation |
| 404 | USR-001 | User not found |
| 400 | USR-002 | Invalid role |

---

### 7. Admin — List Restaurants (M1-06)

**Endpoint:** `GET /admin/restaurants?page=0&size=20`
**Auth:** Bearer (ADMIN role required)

**Response (200 OK):**
```json
{
  "restaurants": [
    {
      "id": "uuid-string",
      "restaurant_name": "Pizza Place",
      "photo_url": "https://...",
      "customer_rating": 4.2,
      "average_price_for_two": 350,
      "number_of_customers_rated": 42,
      "status": "ACTIVE",
      "address": {
        "id": "uuid-string",
        "flat_building_name": "123",
        "locality": "Main St",
        "city": "Mumbai",
        "pincode": "400001",
        "state": "Maharashtra"
      }
    }
  ],
  "page": 0,
  "size": 20,
  "total": 15
}
```

---

### 8. Admin — Update Restaurant Status (M1-06)

**Endpoint:** `PUT /admin/restaurants/{restaurantUuid}/status`
**Auth:** Bearer (ADMIN role required)
**Content-Type:** `application/json`

**Request:**
```json
{
  "status": "SUSPENDED"
}
```

**Valid statuses:** `ACTIVE`, `SUSPENDED`

**Response (200 OK):**
```json
{
  "id": "uuid-string",
  "restaurant_name": "Pizza Place",
  "status": "SUSPENDED",
  "message": "RESTAURANT STATUS UPDATED SUCCESSFULLY"
}
```

**Errors:**
| Status | Code | Message |
|--------|------|---------|
| 403 | AUT-001 | You are not authorized to perform this operation |
| 404 | RNF-001 | Restaurant not found |
| 400 | RST-001 | Invalid status |

---

### 9. Admin — List All Orders (M1-06)

**Endpoint:** `GET /admin/orders?page=0&size=20`
**Auth:** Bearer (ADMIN role required)

**Response (200 OK):**
```json
{
  "orders": [
    {
      "id": "uuid-string",
      "customer_name": "John Doe",
      "restaurant_name": "Pizza Place",
      "bill": 450.00,
      "discount": 45.00,
      "date": "2026-11-18T14:30:00",
      "payment": "Credit Card",
      "address": "123, Main St, Mumbai 400001"
    }
  ],
  "page": 0,
  "size": 20,
  "total": 142
}
```

---

## DB Migrations (M1)

Execute in order. All are additive (no data loss).

### V3__rbac.sql
```sql
ALTER TABLE customer ADD COLUMN role VARCHAR(20) DEFAULT 'CUSTOMER' NOT NULL;
```

**Admin bootstrap rule:** On signup (or Google SSO auto-register), if no user with `role = 'ADMIN'` exists yet, the new user is auto-promoted to `ADMIN`. This is checked in `CustomerService.saveCustomer()` and `authenticateWithGoogle()` after persisting the new user.

### V4__email_unique.sql
```sql
ALTER TABLE customer ADD CONSTRAINT customer_email_unique UNIQUE (email);
```

### V5__restaurant_status.sql
```sql
ALTER TABLE restaurant ADD COLUMN status VARCHAR(20) DEFAULT 'ACTIVE' NOT NULL;
```

---

## New Java Classes (M1)

| Class | Module | Owner | Card |
|-------|--------|-------|------|
| `RoleGuard.java` | service/business | Dev 1 | M1-03 |
| `AdminController.java` | api/controller | Dev 1 | M1-06 |
| `AdminService.java` | service/business | Dev 1 | M1-06 |

---

## New React Files (M1)

| File | Owner | Card |
|------|-------|------|
| `src/common/utils/AuthGuard.js` | Dev 2 | M1-05 |
| `src/screens/admin/Admin.js` | Dev 2 | M1-07 |
| `src/screens/admin/DashboardTab.js` | Dev 2 | M1-07 |
| `src/screens/admin/RestaurantsTab.js` | Dev 2 | M1-07 |
| `src/screens/admin/UsersTab.js` | Dev 2 | M1-07 |
| `src/screens/admin/OrdersTab.js` | Dev 2 | M1-07 |

---

## Frontend Config.js Additions (M1)

```javascript
{ "name": "Admin Dashboard",       "uri": "/api/admin/dashboard" },
{ "name": "Admin Users",           "uri": "/api/admin/users" },
{ "name": "Admin User Role",       "uri": "/api/admin/users" },
{ "name": "Admin Restaurants",     "uri": "/api/admin/restaurants" },
{ "name": "Admin Restaurant Status", "uri": "/api/admin/restaurants" },
{ "name": "Admin Orders",          "uri": "/api/admin/orders" }
```

---

## Role Guard Behavior

All existing endpoints remain `CUSTOMER`-accessible (no behavioral change). New endpoints require specific roles:

| Path prefix | Required role |
|-------------|---------------|
| `/api/admin/*` | `ADMIN` |
| `/api/restaurant/mine` | `RESTAURANT_OWNER` |
| `/api/restaurant/{uuid}` (PUT, owner ops) | `RESTAURANT_OWNER` (own restaurant only) |
| `/api/restaurant/{uuid}/item/*` (owner ops) | `RESTAURANT_OWNER` (own restaurant only) |
| `/api/invite/{token}` | Public |
| `/api/order/{uuid}/status` (PUT) | `ADMIN` or `RESTAURANT_OWNER` |
| `/api/customer/favorites/*` | Any authenticated user |
| `/api/driver/*` (future) | `DRIVER` |
| Everything else | Any authenticated user |

---

## New Endpoints for M3 — Launch Readiness

---

### 10. Admin — Create Restaurant (M3-01)

**Endpoint:** `POST /admin/restaurants`
**Auth:** Bearer (ADMIN role required)
**Content-Type:** `application/json`

**Request:**
```json
{
  "restaurant_name": "Pizza Palace",
  "photo_url": "https://images.unsplash.com/...",
  "average_price_for_two": 350,
  "address": {
    "flat_building_name": "123, Food Street",
    "locality": "Koramangala",
    "city": "Bangalore",
    "pincode": "560034",
    "state_uuid": "uuid-of-karnataka"
  },
  "category_uuids": ["uuid-cat-1", "uuid-cat-2"]
}
```

**Response (201 Created):**
```json
{
  "id": "uuid-string",
  "restaurant_name": "Pizza Palace",
  "status": "ACTIVE",
  "message": "RESTAURANT CREATED SUCCESSFULLY"
}
```

**Notes:**
- Admin-created restaurants default to `ACTIVE` (skip approval)
- `owner_id` left NULL (admin-managed until an owner is invited)

**Errors:**
| Status | Code | Message |
|--------|------|---------|
| 403 | AUT-001 | You are not authorized to perform this operation |
| 400 | RST-002 | Restaurant name is required |
| 404 | SNF-001 | State not found |

---

### 11. Admin — Add Menu Items (M3-01)

**Endpoint:** `POST /admin/restaurants/{restaurantUuid}/items`
**Auth:** Bearer (ADMIN role required)
**Content-Type:** `application/json`

**Request:**
```json
{
  "items": [
    {
      "item_name": "Margherita Pizza",
      "price": 299,
      "type": "VEG"
    },
    {
      "item_name": "Chicken Tikka Pizza",
      "price": 449,
      "type": "NON_VEG"
    }
  ]
}
```

**Response (201 Created):**
```json
{
  "items": [
    { "id": "uuid-1", "item_name": "Margherita Pizza", "price": 299, "type": "VEG" },
    { "id": "uuid-2", "item_name": "Chicken Tikka Pizza", "price": 449, "type": "NON_VEG" }
  ],
  "message": "2 ITEMS ADDED SUCCESSFULLY"
}
```

**Errors:**
| Status | Code | Message |
|--------|------|---------|
| 403 | AUT-001 | You are not authorized to perform this operation |
| 404 | RNF-001 | Restaurant not found |
| 400 | ITM-001 | Item name is required |
| 400 | ITM-002 | Price must be greater than 0 |
| 400 | ITM-003 | Type must be VEG or NON_VEG |

---

### 12. Admin — Edit Menu Item (M3-01)

**Endpoint:** `PUT /admin/restaurants/{restaurantUuid}/items/{itemUuid}`
**Auth:** Bearer (ADMIN role required)
**Content-Type:** `application/json`

**Request:**
```json
{
  "item_name": "Margherita Pizza (Large)",
  "price": 349,
  "type": "VEG"
}
```

**Response (200 OK):**
```json
{
  "id": "uuid-string",
  "item_name": "Margherita Pizza (Large)",
  "price": 349,
  "type": "VEG",
  "message": "ITEM UPDATED SUCCESSFULLY"
}
```

---

### 13. Admin — Delete Menu Item (M3-01)

**Endpoint:** `DELETE /admin/restaurants/{restaurantUuid}/items/{itemUuid}`
**Auth:** Bearer (ADMIN role required)

**Response (200 OK):**
```json
{
  "id": "uuid-string",
  "message": "ITEM DELETED SUCCESSFULLY"
}
```

---

### 14. Admin — Update Restaurant Status (M3-02, extended)

**Endpoint:** `PUT /admin/restaurants/{restaurantUuid}/status` (MODIFIED — adds PENDING)
**Auth:** Bearer (ADMIN role required)

**Request:**
```json
{
  "status": "ACTIVE"
}
```

**Valid statuses:** `PENDING`, `ACTIVE`, `SUSPENDED`

**Change from M1:** Added `PENDING` as a valid status. Self-registered restaurants start as `PENDING`. Admin approves by setting to `ACTIVE`.

---

### 15. Admin — Generate Invite Link (M3-03)

**Endpoint:** `POST /admin/restaurants/{restaurantUuid}/invite`
**Auth:** Bearer (ADMIN role required)

**Response (201 Created):**
```json
{
  "token": "abc123-unique-token",
  "restaurant_name": "Pizza Palace",
  "invite_url": "/invite/abc123-unique-token",
  "expires_at": "2026-11-28T19:00:00",
  "message": "INVITE LINK GENERATED SUCCESSFULLY"
}
```

**Notes:**
- Token is a UUID, expires in 7 days
- Single-use: once claimed, cannot be reused
- Admin can generate a new one if the old one expires

**Errors:**
| Status | Code | Message |
|--------|------|---------|
| 403 | AUT-001 | You are not authorized to perform this operation |
| 404 | RNF-001 | Restaurant not found |

---

### 16. Public — Validate Invite Token (M3-03)

**Endpoint:** `GET /invite/{token}`
**Auth:** Public (no auth required)

**Response (200 OK):**
```json
{
  "restaurant_name": "Pizza Palace",
  "status": "valid"
}
```

**Error responses:**
```json
{ "status": "expired", "message": "This invite link has expired" }
{ "status": "used", "message": "This invite link has already been used" }
{ "status": "invalid", "message": "Invalid invite link" }
```

---

### 17. Public — Claim Invite (M3-03)

**Endpoint:** `POST /invite/{token}/claim`
**Auth:** Bearer (any authenticated user)

**Description:** After the user signs up or logs in from the invite page, they call this to link themselves as the restaurant owner.

**Response (200 OK):**
```json
{
  "restaurant_id": "uuid-string",
  "restaurant_name": "Pizza Palace",
  "role": "RESTAURANT_OWNER",
  "message": "YOU ARE NOW THE OWNER OF THIS RESTAURANT"
}
```

**Side effects:**
- User's role set to `RESTAURANT_OWNER`
- Restaurant's `owner_id` set to the user's ID
- Invite token marked as used

**Errors:**
| Status | Code | Message |
|--------|------|---------|
| 400 | INV-001 | Invite link has expired |
| 400 | INV-002 | Invite link has already been used |
| 400 | INV-003 | Restaurant already has an owner |
| 404 | INV-004 | Invalid invite link |

---

### 18. Owner — Create Restaurant (M3-04)

**Endpoint:** `POST /restaurant`
**Auth:** Bearer (RESTAURANT_OWNER role required)
**Content-Type:** `application/json`

**Request:** Same shape as Admin Create (endpoint 10), minus `category_uuids` (admin assigns later).

**Response (201 Created):**
```json
{
  "id": "uuid-string",
  "restaurant_name": "My Biryani House",
  "status": "PENDING",
  "message": "RESTAURANT CREATED — PENDING ADMIN APPROVAL"
}
```

**Notes:**
- Owner-created restaurants default to `PENDING`
- `owner_id` auto-set to current user

---

### 19. Owner — Get My Restaurants (M3-04)

**Endpoint:** `GET /restaurant/mine`
**Auth:** Bearer (RESTAURANT_OWNER role required)

**Response (200 OK):**
```json
{
  "restaurants": [
    {
      "id": "uuid-string",
      "restaurant_name": "My Biryani House",
      "status": "PENDING",
      "photo_url": "https://...",
      "customer_rating": 0,
      "number_of_customers_rated": 0,
      "average_price_for_two": 400
    }
  ]
}
```

---

### 20. Owner — CRUD Menu Items (M3-04)

Same as Admin endpoints 11–13, but on the owner path and scoped to own restaurants:

| Method | Path | Notes |
|--------|------|-------|
| POST | `/restaurant/{uuid}/item` | Add item (own restaurant only) |
| PUT | `/restaurant/{uuid}/item/{itemUuid}` | Edit item (own restaurant only) |
| DELETE | `/restaurant/{uuid}/item/{itemUuid}` | Delete item (own restaurant only) |

Returns 403 if the restaurant's `owner_id` doesn't match the authenticated user.

---

## New Endpoints for M4 — Order Tracking & Favorites

---

### 21. Order Status — Get (M4-01)

**Endpoint:** `GET /order/{orderUuid}/status`
**Auth:** Bearer (any authenticated user)

**Response (200 OK):**
```json
{
  "id": "uuid-string",
  "status": "PREPARING",
  "status_updated_at": "2026-11-23T14:30:00",
  "date": "2026-11-23T12:00:00"
}
```

**Errors:**
| Status | Code | Message |
|--------|------|---------|
| 404 | ONF-001 | Order not found |

---

### 22. Order Status — Update (M4-01)

**Endpoint:** `PUT /order/{orderUuid}/status`
**Auth:** Bearer (ADMIN or RESTAURANT_OWNER role required)

**Request:**
```json
{
  "status": "CONFIRMED"
}
```

**Valid statuses (forward-only):** `PLACED` → `CONFIRMED` → `PREPARING` → `OUT_FOR_DELIVERY` → `DELIVERED`

**Response (200 OK):**
```json
{
  "id": "uuid-string",
  "status": "CONFIRMED",
  "status_updated_at": "2026-11-23T14:35:00",
  "message": "ORDER STATUS UPDATED SUCCESSFULLY"
}
```

**Errors:**
| Status | Code | Message |
|--------|------|---------|
| 400 | OST-001 | Invalid status |
| 400 | OST-002 | Cannot move status backward |
| 404 | ONF-001 | Order not found |

**Notes:**
- Status can only advance forward in the flow, never backward
- Frontend polls this endpoint every 30 seconds (MUI Stepper UI)

---

### 23. Customer — Add Favorite (M4-02)

**Endpoint:** `POST /customer/favorites/{restaurantUuid}`
**Auth:** Bearer (any authenticated user)

**Response (201 Created):**
```json
{
  "id": "restaurant-uuid",
  "message": "RESTAURANT ADDED TO FAVORITES"
}
```

**Duplicate handling:** Returns 200 with `"Restaurant is already in your favorites"` if already favorited.

**Errors:**
| Status | Code | Message |
|--------|------|---------|
| 404 | RNF-001 | Restaurant not found |

---

### 24. Customer — Remove Favorite (M4-02)

**Endpoint:** `DELETE /customer/favorites/{restaurantUuid}`
**Auth:** Bearer (any authenticated user)

**Response (200 OK):**
```json
{
  "id": "restaurant-uuid",
  "message": "RESTAURANT REMOVED FROM FAVORITES"
}
```

**Errors:**
| Status | Code | Message |
|--------|------|---------|
| 404 | RNF-001 | Restaurant not found |
| 404 | — | Restaurant is not in your favorites |

---

### 25. Customer — List Favorites (M4-02)

**Endpoint:** `GET /customer/favorites`
**Auth:** Bearer (any authenticated user)

**Response (200 OK):**
```json
{
  "restaurants": [
    {
      "id": "uuid-string",
      "restaurant_name": "Pizza Palace",
      "photo_url": "https://...",
      "customer_rating": 4.5,
      "average_price_for_two": 350,
      "number_of_customers_rated": 120
    }
  ]
}
```

---

### 27. Admin — Assign Categories to Restaurant (BUG-006)

**Endpoint:** `POST /admin/restaurants/{uuid}/categories`
**Auth:** Bearer (ADMIN role required)

**Request:**
```json
{
  "category_uuids": ["cat-uuid-1", "cat-uuid-2"]
}
```

**Response (200 OK):**
```json
{
  "id": "restaurant-uuid",
  "restaurant_name": "Pizza Palace",
  "categories_assigned": ["Italian", "Fast Food"],
  "categories_not_found": ["bad-uuid"],
  "message": "2 CATEGORIES ASSIGNED SUCCESSFULLY"
}
```

**Errors:**
| Status | Code | Message |
|--------|------|---------|
| 400 | CAT-001 | At least one category UUID is required |
| 404 | RNF-001 | Restaurant not found |

---

### 28. Owner — Edit Restaurant (BUG-007)

**Endpoint:** `PUT /restaurant/{uuid}`
**Auth:** Bearer (RESTAURANT_OWNER, own restaurant only)

**Request:**
```json
{
  "restaurant_name": "Updated Name",
  "photo_url": "https://...",
  "average_price_for_two": 500
}
```

All fields optional — only provided fields are updated.

**Response (200 OK):**
```json
{
  "id": "uuid",
  "restaurant_name": "Updated Name",
  "photo_url": "https://...",
  "average_price_for_two": 500,
  "status": "PENDING",
  "message": "RESTAURANT UPDATED SUCCESSFULLY"
}
```

**Errors:**
| Status | Code | Message |
|--------|------|---------|
| 403 | AUT-001 | Not authorized (not the owner) |
| 404 | RNF-001 | Restaurant not found |

---

### 29. Owner — Incoming Orders (BUG-008)

**Endpoint:** `GET /restaurant/{uuid}/orders`
**Auth:** Bearer (RESTAURANT_OWNER, own restaurant only)

**Response (200 OK):**
```json
{
  "orders": [
    {
      "id": "order-uuid",
      "bill": 450.0,
      "discount": 0,
      "date": "2026-11-29T12:00:00",
      "status": "PLACED",
      "customer_name": "John Doe",
      "address": "123, MG Road, Bangalore",
      "items": [
        { "item_name": "Pizza", "quantity": 2, "price": 225 }
      ]
    }
  ],
  "count": 1
}
```

**Errors:**
| Status | Code | Message |
|--------|------|---------|
| 403 | AUT-001 | Not authorized (not the owner) |
| 404 | RNF-001 | Restaurant not found |

---

## New Endpoints for M5 — Bulk Operations

---

### 26. Admin — Bulk Restaurant Import (M5-03)

**Endpoint:** `POST /admin/restaurants/import`
**Auth:** Bearer (ADMIN role required)
**Content-Type:** `multipart/form-data`
**Field:** `file` (CSV)

**CSV Columns:**

| Column | Required | Notes |
|--------|----------|-------|
| `name` | Yes | Restaurant name |
| `photo_url` | No | Image URL |
| `avg_price` | No | Average price for two (integer) |
| `flat_buil_number` | No | Address line |
| `locality` | No | Address locality |
| `city` | No | Address city |
| `pincode` | No | Address pincode |
| `state` | No | State name (case-insensitive match) |
| `category` | No | Pipe-separated: `Indian\|Chinese` |
| `status` | No | PENDING/ACTIVE/SUSPENDED (default: ACTIVE) |

**Response (200 OK):**
```json
{
  "imported_count": 8,
  "error_count": 2,
  "imported": [
    { "line": 2, "id": "uuid-string", "restaurant_name": "Pizza Palace", "status": "ACTIVE" }
  ],
  "errors": [
    { "line": 5, "message": "Missing restaurant name" },
    { "line": 9, "message": "Unknown state: Atlantis" }
  ],
  "message": "8 restaurants imported, 2 rows skipped"
}
```

**Errors:**
| Status | Code | Message |
|--------|------|---------|
| 400 | IMP-001 | CSV file is empty |
| 400 | IMP-002 | CSV file has no header row |
| 400 | IMP-003 | CSV must have a 'name' column |
| 400 | IMP-004 | Failed to read CSV |

**Notes:**
- Bad rows are skipped, not rolled back — partial success is expected
- State and category matched by name (case-insensitive)
- Multiple categories separated by pipe `|` character

---

## New Endpoints for M6 — Guest Checkout

---

### 30. Guest — Place Order (M6-01)

**Endpoint:** `POST /order/guest`
**Auth:** None (public endpoint)

**Request:**
```json
{
  "guest_name": "Jane Doe",
  "guest_email": "jane@example.com",
  "guest_phone": "9876543210",
  "restaurant_id": "restaurant-uuid",
  "bill": 450.0,
  "discount": 0,
  "payment_id": "payment-uuid",
  "coupon_id": "coupon-uuid",
  "address": {
    "flat_buil_number": "123, Building A",
    "locality": "MG Road",
    "city": "Bangalore",
    "pincode": "560001",
    "state_uuid": "state-uuid"
  },
  "item_quantities": [
    {"item_id": "item-uuid", "quantity": 2, "price": 225}
  ]
}
```

**Validation:**
- `guest_email` or `guest_phone` required (at least one)
- `address` object required with `city`, `pincode`, `state_uuid`
- `restaurant_id` required

**Response (201 Created):**
```json
{
  "id": "order-uuid",
  "status": "ORDER SUCCESSFULLY PLACED",
  "message": "Track your order at GET /api/order/{order-uuid}/status"
}
```

**Errors:**
| Status | Code | Message |
|--------|------|---------|
| 400 | GCO-001 | guest_email or guest_phone is required |
| 400 | GCO-002 | Inline address is required for guest orders |
| 400 | GCO-003 | Address must include city, pincode, and state_uuid |
| 400 | SAR-001 | No field can be empty |
| 404 | RNF-001 | Restaurant not found |
| 404 | ANF-002 | State not found |

---

### 31. Order Status — Public Access (M6-01)

**Endpoint:** `GET /order/{orderUuid}/status`
**Auth:** Optional (works with or without Bearer token — UUID is access control for guest orders)

**Response (200 OK):**
```json
{
  "id": "order-uuid",
  "status": "PLACED",
  "status_updated_at": null,
  "date": "2026-11-30T16:15:41.015131"
}
```

**Notes:** This endpoint previously required auth. Now auth is optional — if a Bearer token is provided it is validated, otherwise the endpoint works without it. The order UUID serves as the access token for guest tracking.

---

### 32. Auth — Forgot Password (f02)

**Endpoint:** `POST /auth/forgot-password`
**Auth:** None (public endpoint)

**Request:**
```json
{
  "email": "user@example.com"
}
```

**Response (200 OK — always, even if email not found):**
```json
{
  "message": "If an account with that email exists, a password reset link has been sent."
}
```

**Behavior:**
- Generates a UUID token, stores SHA-256 hash in `password_reset_token` table
- Token expires in 1 hour, single-use
- Rate limit: max 3 requests per email per hour (silently ignored after limit)
- Sends email via JavaMailSender if SMTP configured; logs reset link to console otherwise
- Always returns 200 to prevent user enumeration

**Errors:**
| Status | Code | Message |
|--------|------|---------|
| 400 | FPW-001 | Email is required |

---

### 33. Auth — Reset Password (f02)

**Endpoint:** `POST /auth/reset-password`
**Auth:** None (token-based)

**Request:**
```json
{
  "token": "uuid-from-email-link",
  "new_password": "NewPass1!"
}
```

**Response (200 OK):**
```json
{
  "message": "PASSWORD RESET SUCCESSFULLY"
}
```

**Validation:**
- Password: min 8 chars, one uppercase, one digit, one special char (#@$%&*!^)
- Token must be valid (exists, not expired, not used)

**Errors:**
| Status | Code | Message |
|--------|------|---------|
| 400 | RPW-001 | Token is required |
| 400 | RPW-002 | New password is required |
| 400 | RPW-003 | Password must be at least 8 chars with one uppercase, one digit, and one special character |
| 400 | RPW-004 | Invalid or expired reset token |

---

### 34. Customer — Facebook Login (f03)

**Endpoint:** `POST /customer/facebook-login`
**Auth:** None (public)

**Request:**
```json
{
  "access_token": "facebook-user-access-token"
}
```

**Response (200 OK):**
Same as Google login — returns LoginResponse with `access-token` header.

**Behavior:**
- Verifies token with Facebook Graph API (`/me?fields=id,name,email`)
- If email matches existing user, links account (sets auth_provider=FACEBOOK, provider_id)
- If new user, creates account with Facebook profile data
- Returns JWT access token in `access-token` response header

**Config:** `FACEBOOK_APP_ID`, `FACEBOOK_APP_SECRET` env vars. Returns ATH-005 when not configured.

**Errors:**
| Status | Code | Message |
|--------|------|---------|
| 401 | ATH-005 | Facebook access token is required |
| 401 | ATH-005 | Invalid Facebook access token |

---

### 35. Customer — Apple Login (f03)

**Endpoint:** `POST /customer/apple-login`
**Auth:** None (public)

**Request:**
```json
{
  "identity_token": "apple-identity-token-jwt"
}
```

**Response (200 OK):**
Same as Google login — returns LoginResponse with `access-token` header.

**Behavior:**
- Decodes Apple identity token (JWT), validates issuer (`https://appleid.apple.com`) and audience (`APPLE_CLIENT_ID`)
- If email matches existing user, links account (sets auth_provider=APPLE, provider_id=sub)
- If new user, creates account with Apple token claims
- Returns JWT access token in `access-token` response header

**Config:** `APPLE_CLIENT_ID`, `APPLE_TEAM_ID`, `APPLE_KEY_ID` env vars. Returns ATH-006 when not configured.

**Errors:**
| Status | Code | Message |
|--------|------|---------|
| 401 | ATH-006 | Apple identity token is required |
| 401 | ATH-006 | Invalid Apple identity token |

---

## DB Migrations (M3–M6)

Execute after M1 migrations. All are additive.

### V6__restaurant_owner.sql
```sql
ALTER TABLE restaurant ADD COLUMN owner_id INTEGER REFERENCES customer(id);
```

### V7__invite_tokens.sql
```sql
CREATE TABLE invite_tokens (
    id SERIAL PRIMARY KEY,
    uuid VARCHAR(200) NOT NULL,
    token VARCHAR(200) NOT NULL UNIQUE,
    restaurant_id INTEGER NOT NULL REFERENCES restaurant(id),
    expires_at TIMESTAMP NOT NULL,
    used_at TIMESTAMP,
    used_by INTEGER REFERENCES customer(id),
    CONSTRAINT invite_tokens_uuid_unique UNIQUE (uuid)
);
```

### V8__restaurant_pending_status.sql
```sql
-- No schema change needed: status column (V5) already accepts any VARCHAR.
-- This migration documents the PENDING status convention:
-- PENDING = self-registered, awaiting admin approval
-- ACTIVE  = approved and visible in public listing
-- SUSPENDED = admin-suspended, hidden from public listing
-- Application enforces: GET /api/restaurant excludes WHERE status != 'ACTIVE'
COMMENT ON COLUMN restaurant.status IS 'PENDING | ACTIVE | SUSPENDED';
```

### V9__order_status.sql
```sql
ALTER TABLE orders ADD COLUMN status VARCHAR(30) DEFAULT 'PLACED' NOT NULL;
ALTER TABLE orders ADD COLUMN status_updated_at TIMESTAMP;
```

### V10__customer_favorites.sql
```sql
CREATE TABLE customer_favorite (
    id SERIAL PRIMARY KEY,
    customer_id INTEGER NOT NULL REFERENCES customer(id) ON DELETE CASCADE,
    restaurant_id INTEGER NOT NULL REFERENCES restaurant(id) ON DELETE CASCADE,
    created_at TIMESTAMP NOT NULL DEFAULT NOW(),
    CONSTRAINT customer_favorite_unique UNIQUE (customer_id, restaurant_id)
);
```

### V11__fix_item_types.sql
```sql
UPDATE item SET type = 'VEG' WHERE type = '0';
UPDATE item SET type = 'NON_VEG' WHERE type = '1';
```

### V12__guest_checkout.sql
```sql
ALTER TABLE orders ALTER COLUMN customer_id DROP NOT NULL;
ALTER TABLE orders ADD COLUMN guest_name VARCHAR(100);
ALTER TABLE orders ADD COLUMN guest_email VARCHAR(200);
ALTER TABLE orders ADD COLUMN guest_phone VARCHAR(20);
```

### V13__password_reset_tokens.sql
```sql
CREATE TABLE password_reset_token (
    id SERIAL PRIMARY KEY,
    customer_id INTEGER NOT NULL REFERENCES customer(id) ON DELETE CASCADE,
    token_hash VARCHAR(64) NOT NULL,
    expires_at TIMESTAMP NOT NULL,
    used BOOLEAN NOT NULL DEFAULT FALSE,
    created_at TIMESTAMP NOT NULL DEFAULT NOW()
);
CREATE INDEX idx_password_reset_token_hash ON password_reset_token(token_hash);
CREATE INDEX idx_password_reset_token_customer ON password_reset_token(customer_id);
```

---

## New Java Classes (M3–M6)

| Class | Module | Owner | Card |
|-------|--------|-------|------|
| `RestaurantOwnerController.java` | api/controller | Dev 1 | M3-04 |
| `RestaurantOwnerService.java` | service/business | Dev 1 | M3-04 |
| `InviteTokenEntity.java` | service/entity | Dev 1 | M3-03 |
| `InviteTokenDao.java` | service/dao | Dev 1 | M3-03 |
| `InviteController.java` | api/controller | Dev 1 | M3-03 |
| `CustomerFavoriteController.java` | api/controller | Dev 1 | M4-02 |
| `CustomerFavoriteEntity.java` | service/entity | Dev 1 | M4-02 |
| `CustomerFavoriteDao.java` | service/dao | Dev 1 | M4-02 |

---

## New React Files (M3)

| File | Owner | Card |
|------|-------|------|
| `src/screens/admin/RestaurantForm.js` | Dev 2 | M3-01 |
| `src/screens/admin/MenuItemManager.js` | Dev 2 | M3-01 |
| `src/screens/admin/InviteLinkDialog.js` | Dev 2 | M3-03 |
| `src/screens/invite/InvitePage.js` | Dev 2 | M3-03 |
| `src/screens/owner/MyRestaurants.js` | Dev 2 | M3-05 |
| `src/screens/owner/RestaurantEditor.js` | Dev 2 | M3-05 |
| `src/screens/owner/MenuManager.js` | Dev 2 | M3-05 |
| `src/screens/owner/OwnerOrders.js` | Dev 2 | M3-05 |
| `src/screens/marketing/ForRestaurants.js` | Dev 2 | M3-06 |

---

## Frontend Config.js Additions (M3)

```javascript
{ "name": "Admin Create Restaurant",    "uri": "/api/admin/restaurants" },
{ "name": "Admin Restaurant Items",     "uri": "/api/admin/restaurants" },
{ "name": "Admin Restaurant Invite",    "uri": "/api/admin/restaurants" },
{ "name": "Validate Invite",            "uri": "/api/invite" },
{ "name": "Claim Invite",               "uri": "/api/invite" },
{ "name": "Owner My Restaurants",       "uri": "/api/restaurant/mine" },
{ "name": "Owner Restaurant Item",      "uri": "/api/restaurant" },
{ "name": "Order Status",              "uri": "/api/order" },
{ "name": "Customer Favorites",        "uri": "/api/customer/favorites" },
{ "name": "Admin Import Restaurants",  "uri": "/api/admin/restaurants/import" },
```

---

## New Endpoints for M6 — Restaurant Hours (f05)

### 36. Owner — Set Restaurant Hours (f05-BE)

Sets the weekly schedule for a restaurant (7 day entries, Sunday=0 through Saturday=6).

| Field | Value |
|-------|-------|
| **Method** | `PUT` |
| **Path** | `/owner/restaurants/{restaurantUuid}/hours` |
| **Auth** | Bearer token, role `RESTAURANT_OWNER` |

**Request Body:**

```json
{
  "hours": [
    { "day_of_week": 0, "open_time": "09:00", "close_time": "22:00", "is_closed": true },
    { "day_of_week": 1, "open_time": "09:00", "close_time": "22:00", "is_closed": false },
    { "day_of_week": 2, "open_time": "09:00", "close_time": "22:00", "is_closed": false },
    { "day_of_week": 3, "open_time": "09:00", "close_time": "22:00", "is_closed": false },
    { "day_of_week": 4, "open_time": "09:00", "close_time": "22:00", "is_closed": false },
    { "day_of_week": 5, "open_time": "10:00", "close_time": "23:00", "is_closed": false },
    { "day_of_week": 6, "open_time": "10:00", "close_time": "23:00", "is_closed": false }
  ]
}
```

**Success Response — `200 OK`:**

```json
{
  "restaurant_id": "<uuid>",
  "hours": [
    { "day_of_week": 0, "day_name": "Sunday", "open_time": "09:00", "close_time": "22:00", "is_closed": true },
    ...
  ],
  "message": "RESTAURANT HOURS UPDATED SUCCESSFULLY"
}
```

**Error Responses:**

| Code | Status | Message |
|------|--------|---------|
| `RNF-001` | 404 | Restaurant not found |
| `AUT-001` | 403 | You are not authorized to perform this operation |
| `RHR-001` | 400 | Exactly 7 day entries required (Sunday=0 through Saturday=6) |

---

### 37. Public — Get Restaurant Hours (f05-BE)

Returns the weekly schedule and a computed `currently_open` boolean.

| Field | Value |
|-------|-------|
| **Method** | `GET` |
| **Path** | `/restaurants/{restaurantUuid}/hours` |
| **Auth** | None (public) |

**Success Response — `200 OK`:**

```json
{
  "restaurant_id": "<uuid>",
  "restaurant_name": "Pizza Place",
  "hours": [
    { "day_of_week": 0, "day_name": "Sunday", "open_time": "09:00", "close_time": "22:00", "is_closed": true },
    { "day_of_week": 1, "day_name": "Monday", "open_time": "09:00", "close_time": "22:00", "is_closed": false },
    ...
  ],
  "currently_open": true
}
```

**Error Responses:**

| Code | Status | Message |
|------|--------|---------|
| `RNF-001` | 404 | Restaurant not found |

---

### Order Placement — Restaurant Closed Check (f05-BE)

Both `POST /order` (authenticated) and `POST /order/guest` (guest checkout) now
check the restaurant's hours before accepting an order. If the restaurant is
currently closed, the request is rejected.

**Error Response — `400 Bad Request`:**

```json
{
  "code": "RHR-002",
  "message": "Restaurant is currently closed"
}
```

---

### V14__restaurant_hours.sql

```sql
CREATE TABLE restaurant_hours (
    id SERIAL PRIMARY KEY,
    restaurant_id INTEGER NOT NULL REFERENCES restaurant(id) ON DELETE CASCADE,
    day_of_week INTEGER NOT NULL CHECK (day_of_week >= 0 AND day_of_week <= 6),
    open_time TIME,
    close_time TIME,
    is_closed BOOLEAN NOT NULL DEFAULT false,
    CONSTRAINT restaurant_hours_unique UNIQUE (restaurant_id, day_of_week)
);
```

---

## New Endpoints for M6 — Item Image Upload (f04)

### 38. Owner — Upload Menu Item Image (f04-BE)

Uploads an image for a menu item. Accepts multipart/form-data, max 5 MB, JPEG/PNG/WebP only.
Generates a 200x200 thumbnail automatically.

| Field | Value |
|-------|-------|
| **Method** | `POST` |
| **Path** | `/owner/menu-items/{itemId}/image` |
| **Auth** | Bearer token, role `RESTAURANT_OWNER` |
| **Content-Type** | `multipart/form-data` |

**Request:** multipart field `file` (max 5 MB, JPEG/PNG/WebP)

**Success Response — `200 OK`:**

```json
{
  "item_id": "<uuid>",
  "image_url": "/api/images/abc123.jpg",
  "thumbnail_url": "/api/images/thumb_abc123.jpg",
  "message": "IMAGE UPLOADED SUCCESSFULLY"
}
```

**Error Responses:**

| Code | Status | Message |
|------|--------|---------|
| `IMG-001` | 400 | File is required |
| `IMG-002` | 400 | File exceeds maximum size of 5 MB |
| `IMG-003` | 400 | Only JPEG, PNG, and WebP images are allowed |
| `INF-001` | 404 | Item not found |
| `AUT-001` | 403 | You are not authorized to perform this operation |

---

### 39. Public — Serve Image (f04-BE)

Serves uploaded images from the storage directory with cache headers.

| Field | Value |
|-------|-------|
| **Method** | `GET` |
| **Path** | `/images/{filename}` |
| **Auth** | None (public) |

**Success Response — `200 OK`:** Binary image data with appropriate Content-Type and `Cache-Control: public, max-age=86400` header.

**Error Responses:**

| Code | Status | Message |
|------|--------|---------|
| `IMG-004` | 404 | Image not found |

---

### 40. Owner — Delete Menu Item Image (f04-BE)

Removes the image files and nulls the DB columns.

| Field | Value |
|-------|-------|
| **Method** | `DELETE` |
| **Path** | `/owner/menu-items/{itemId}/image` |
| **Auth** | Bearer token, role `RESTAURANT_OWNER` |

**Success Response — `200 OK`:**

```json
{
  "item_id": "<uuid>",
  "message": "IMAGE DELETED SUCCESSFULLY"
}
```

**Error Responses:**

| Code | Status | Message |
|------|--------|---------|
| `INF-001` | 404 | Item not found |
| `IMG-005` | 404 | No image found for this item |
| `AUT-001` | 403 | You are not authorized to perform this operation |

---

### V15__menu_item_images.sql

```sql
ALTER TABLE item ADD COLUMN image_url VARCHAR(500);
ALTER TABLE item ADD COLUMN thumbnail_url VARCHAR(500);
```

---

## New Endpoints for M6 — Customer Order History (f13)

### 41. Customer — Order History (f13-BE)

**`GET /customer/orders`** — Paginated list of past orders for the logged-in customer, newest first.

**Auth:** Bearer token required (CUSTOMER or ADMIN)

**Query Params:**

| Param | Type | Default | Description |
|-------|------|---------|-------------|
| `page` | int | 0 | Page number (0-based) |
| `size` | int | 10 | Page size (max 50) |

**Response `200 OK`:**

```json
{
  "orders": [
    {
      "id": "order-uuid",
      "restaurant_name": "Pizza Place",
      "items": [
        { "item_name": "Margherita", "quantity": 2, "price": 350 }
      ],
      "total": 700.0,
      "status": "DELIVERED",
      "created_at": "2026-12-15T18:30:00"
    }
  ],
  "page": 0,
  "size": 10,
  "total_items": 25,
  "total_pages": 3
}
```

**Error Responses:**

| Code | Status | Message |
|------|--------|---------|
| `ATHR-001` | 401 | Customer is not Logged in |
| `ATHR-002` | 401 | Customer is logged out. Log in again |
| `ATHR-003` | 401 | Your session is expired. Log in again |

---

### 42. Customer — Order Detail (f13-BE)

**`GET /customer/orders/{orderId}`** — Full detail for a specific order. Verifies the order belongs to the requesting customer.

**Auth:** Bearer token required (CUSTOMER or ADMIN)

**Path Params:**

| Param | Type | Description |
|-------|------|-------------|
| `orderId` | string | Order UUID |

**Response `200 OK`:**

```json
{
  "id": "order-uuid",
  "restaurant_name": "Pizza Place",
  "items": [
    { "item_name": "Margherita", "quantity": 2, "price": 350 }
  ],
  "total": 700.0,
  "discount": 0.0,
  "status": "DELIVERED",
  "created_at": "2026-12-15T18:30:00",
  "address": {
    "flat_building_name": "123 Main St",
    "locality": "Downtown",
    "city": "Bangalore",
    "pincode": "560001"
  },
  "payment": "Cash on Delivery"
}
```

**Error Responses:**

| Code | Status | Message |
|------|--------|---------|
| `ATHR-001` | 401 | Customer is not Logged in |
| `ONF-001` | 404 | Order not found |
| `ONF-002` | 403 | You are not authorized to view this order |

---

## New Endpoints for M6 — Search by Cuisine (f06)

### 43. Public — List All Cuisine Categories (f06-BE)

**`GET /categories`** — Returns all cuisine categories, sorted alphabetically.

**Auth:** None (public endpoint)

**Response `200 OK`:**

```json
{
  "categories": [
    { "id": "category-uuid", "name": "Indian" },
    { "id": "category-uuid", "name": "Italian" }
  ]
}
```

---

### 44. Restaurant Listing — Cuisine Filter (f06-BE)

**`GET /restaurant?cuisine={categoryUuid}`** — Existing restaurant listing now supports optional cuisine filtering.

**Query Params:**

| Param | Type | Required | Description |
|-------|------|----------|-------------|
| `cuisine` | string | No | Comma-separated category UUIDs to filter by. Returns restaurants that have at least one matching category. |

When `cuisine` is omitted, returns all active restaurants sorted by rating (existing behavior). When provided, returns only matching restaurants.

**Response `200 OK`:** Same structure as existing `GET /restaurant`.

---

### V16__seed_cuisines.sql

```sql
-- Seed 12 cuisine categories (skip if already exists)
INSERT INTO category (uuid, category_name) SELECT uuid_generate_v4()::text, 'Indian'        WHERE NOT EXISTS (SELECT 1 FROM category WHERE LOWER(category_name)='indian');
INSERT INTO category (uuid, category_name) SELECT uuid_generate_v4()::text, 'Chinese'       WHERE NOT EXISTS (SELECT 1 FROM category WHERE LOWER(category_name)='chinese');
-- ... etc.
```

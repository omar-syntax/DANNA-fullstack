# DHANA API and Website Integration

## 1. Architecture

The project has:

- **Backend:** Laravel API in `backend/`
- **Website:** React/Vite frontend in `frontend/`
- **API routes:** `backend/routes/api.php`
- **Controllers:** `backend/app/Http/Controllers/Api/`
- **Frontend HTTP client:** `frontend/src/api.js`
- **Frontend authentication state:** `frontend/src/AuthContext.jsx`

The website communicates with Laravel using `fetch()` requests. API responses are JSON.

## 2. API base URL

The frontend reads `VITE_API_BASE_URL`.

- Development default: `http://127.0.0.1:8000`
- Production default: same-origin requests, unless `VITE_API_BASE_URL` is configured

Requests are built as:

```text
{API_BASE_URL}{path}
```

Example:

```text
GET /api/user
```

## 3. Authentication and sessions

The website uses Laravel Sanctum's **stateful cookie/session authentication**. It does not send a Bearer token from the React application.

### Login flow

1. For every mutating request, the frontend calls:

```text
GET /sanctum/csrf-cookie
```

2. Laravel sets the `XSRF-TOKEN` cookie.
3. The frontend sends the decoded cookie value in the `X-XSRF-TOKEN` header.
4. The request includes cookies using `credentials: include`.
5. Laravel creates/uses the authenticated web session.

### Authentication endpoints

| Method | Endpoint | Auth | Purpose |
|---|---|---|---|
| POST | `/api/login` | Public | Authenticate dashboard user |
| GET | `/api/user` | Authenticated | Return current user and hospital |
| POST | `/api/logout` | Authenticated | Invalidate session |
| PATCH | `/api/user/password` | Authenticated, active account | Change password |
| POST | `/api/forgot-password` | Public | Send password reset link |
| POST | `/api/reset-password` | Public | Reset password |

Login accepts:

```json
{
  "email": "user@example.com",
  "password": "password"
}
```

Successful login returns:

```json
{
  "user": {
    "id": 1,
    "name": "User",
    "email": "user@example.com",
    "role": "hospital_admin",
    "status": "active",
    "hospital_id": 1,
    "hospital": {}
  }
}
```

The login controller rejects accounts that are not authorized by their status, role, or hospital approval state.

## 4. Frontend request behavior

`frontend/src/api.js` provides `apiRequest(path, options)`.

It automatically:

- Adds `Accept: application/json`.
- Adds `Content-Type: application/json` for JSON request bodies.
- Preserves `FormData` requests without overriding their content type.
- Includes cookies on every request.
- Initializes CSRF before `POST`, `PATCH`, `PUT`, and `DELETE` requests.
- Sends `X-XSRF-TOKEN` for mutating requests.
- Parses JSON responses.
- Converts failed responses to `ApiError` objects containing `message`, `status`, and `errors`.
- Dispatches `dhana:unauthorized` when a protected request returns `401`.

The `AuthProvider` calls `/api/user` when the website loads. It stores the current user in React state and redirects the UI to an unauthenticated state when the session expires.

A tab marker in `sessionStorage` is used to avoid reusing an old cookie session in a newly opened browser tab.

## 5. Authorization middleware

Configured in `backend/bootstrap/app.php`:

- `auth:sanctum`: requires an authenticated session.
- `account.active`: requires an active account, with restricted lifecycle access handled separately.
- `role.super_admin`: only project-owner administrators.
- `role.hospital`: hospital administrators and hospital staff.

The API also performs ownership checks inside controllers. Hospital users can only access records belonging to their own hospital.

## 6. Public endpoints

These endpoints do not require an authenticated user:

| Method | Endpoint | Purpose |
|---|---|---|
| POST | `/api/login` | Dashboard login |
| POST | `/api/forgot-password` | Request password reset |
| POST | `/api/reset-password` | Complete password reset |
| POST | `/api/hospitals` | Submit a hospital registration |
| POST | `/api/staff-invitations/accept` | Accept a staff invitation |

### Hospital registration

`POST /api/hospitals` creates:

1. A hospital with `pending_review` status.
2. A hospital administrator with `pending` status.
3. A hospital lifecycle registration event.

It accepts hospital profile fields, contact information, password and optional logo upload.

### Staff invitation acceptance

`POST /api/staff-invitations/accept` accepts `email`, `token`, `password`, and `password_confirmation`. A valid invitation creates an active `hospital_staff` account.

## 7. Shared authenticated hospital endpoints

These endpoints require authentication and an active account:

| Method | Endpoint | Purpose |
|---|---|---|
| GET | `/api/hospitals` | List accessible hospitals |
| GET | `/api/hospitals/{hospital}` | View an accessible hospital |
| PATCH | `/api/hospitals/{hospital}` | Update basic hospital information |
| GET | `/api/hospital/lifecycle-status` | View rejected/suspended registration status |
| GET | `/api/hospital/rejected-registration/profile` | View rejected registration profile |
| PATCH | `/api/hospital/rejected-registration/profile` | Update rejected registration profile |
| POST | `/api/hospital/rejected-registration/resubmit` | Resubmit rejected registration |

A super administrator can access all hospitals. A hospital user is restricted to the user's own `hospital_id`.

## 8. Super administrator endpoints

Prefix: `/api/admin`

Required middleware: authenticated, active account, `role.super_admin`.

### Dashboard and audit

| Method | Endpoint | Purpose |
|---|---|---|
| GET | `/api/admin/analytics` | Counts for hospitals, incubators, equipment, services and reviews |
| GET | `/api/admin/audit-logs` | Paginated hospital/account audit events |
| GET | `/api/admin/users` | List hospital administrators and staff |

`/api/admin/audit-logs` supports:

```text
?type=hospital|account
?search=term
?page=1
```

The endpoint combines `hospital_lifecycle_events` and `user_account_status_events` and returns 25 records per page.

### Hospital administration

| Method | Endpoint | Purpose |
|---|---|---|
| GET | `/api/admin/hospital-requests` | List pending hospital registrations |
| POST | `/api/admin/hospitals/{hospital}/approve` | Approve hospital |
| POST | `/api/admin/hospitals/{hospital}/reject` | Reject hospital; requires `reason` |
| POST | `/api/admin/hospitals/{hospital}/suspend` | Suspend hospital; requires `reason` |
| POST | `/api/admin/hospitals/{hospital}/reactivate` | Reactivate hospital |
| GET | `/api/admin/hospitals/{hospital}/accounts` | List hospital accounts |
| GET | `/api/admin/hospitals/{hospital}/users` | List suspended hospital accounts |
| POST | `/api/admin/hospitals/{hospital}/users/{user}/activate` | Activate a suspended account |
| GET | `/api/admin/hospitals/{hospital}/lifecycle-history` | View hospital status history |
| GET | `/api/admin/hospitals/{hospital}/user-status-history` | View account status history |

### Data review administration

| Method | Endpoint | Purpose |
|---|---|---|
| GET | `/api/admin/data-reviews` | List review submissions |
| GET | `/api/admin/data-reviews/{submission}` | View submission and history |
| POST | `/api/admin/data-reviews/{submission}/approve` | Approve submission |
| POST | `/api/admin/data-reviews/{submission}/request-changes` | Request changes; requires `reason` |

Review filters:

```text
?hospital_id=1
?type=hospital_profile|incubator_unit|hospital_equipment|medical_service
?status=pending_review|approved_for_publication|changes_requested
```

## 9. Hospital workspace endpoints

Prefix: `/api/hospital`

Required middleware: authenticated, active account, `role.hospital`.

### Workspace and profile

| Method | Endpoint | Purpose |
|---|---|---|
| GET | `/api/hospital/workspace` | Dashboard summary for the current hospital |
| GET | `/api/hospital/profile` | View hospital profile |
| PATCH | `/api/hospital/profile` | Update hospital profile; hospital admin only |

The workspace response includes hospital status, logo, incubator totals, equipment count, service count, staff count and recent reviews.

Profile updates support JSON fields and optional multipart `logo` upload. Logo files are stored on Laravel's public disk and returned as `logo_url`.

### Staff management

| Method | Endpoint | Purpose |
|---|---|---|
| GET | `/api/hospital/staff` | List hospital staff and invitations |
| POST | `/api/hospital/staff/invitations` | Invite staff; hospital admin only |
| POST | `/api/hospital/staff/{staffId}/deactivate` | Suspend staff account |
| POST | `/api/hospital/staff/{staffId}/reactivate` | Reactivate staff account |

Staff invitations expire after 30 minutes. Invitation tokens are stored as SHA-256 hashes.

### Incubator units

| Method | Endpoint | Purpose |
|---|---|---|
| GET | `/api/hospital/incubator-units` | List current hospital's units |
| GET | `/api/hospital/incubator-units/{incubatorUnit}` | View a unit |
| POST | `/api/hospital/incubator-units` | Create a unit; hospital admin only |
| PATCH | `/api/hospital/incubator-units/{incubatorUnit}` | Update a unit |
| DELETE | `/api/hospital/incubator-units/{incubatorUnit}` | Delete a unit; hospital admin only |

Hospital admins can manage all fields. Hospital staff can update only `available_capacity` and must not exceed `total_capacity`.

### Equipment

| Method | Endpoint | Purpose |
|---|---|---|
| GET | `/api/hospital/equipment` | List equipment |
| POST | `/api/hospital/equipment` | Create equipment; hospital admin only |
| GET | `/api/hospital/equipment/{equipment}` | View equipment |
| PATCH | `/api/hospital/equipment/{equipment}` | Update equipment |
| DELETE | `/api/hospital/equipment/{equipment}` | Delete equipment; hospital admin only |

Equipment supports:

- Tracking modes: `shared_quantity`, `individual`
- Operational statuses: `operational`, `needs_maintenance`, `out_of_service`, `unknown`
- Availability statuses: `available`, `in_use`, `unavailable`, `unknown`

Hospital staff can update only operational and availability statuses.

### Medical services

| Method | Endpoint | Purpose |
|---|---|---|
| GET | `/api/hospital/services` | List services |
| POST | `/api/hospital/services` | Create service; hospital admin only |
| GET | `/api/hospital/services/{medicalService}` | View service |
| PATCH | `/api/hospital/services/{medicalService}` | Update service; hospital admin only |
| DELETE | `/api/hospital/services/{medicalService}` | Delete service; hospital admin only |

Service statuses are:

```text
offered
temporarily_unavailable
not_confirmed
```

### Data review submission

| Method | Endpoint | Purpose |
|---|---|---|
| GET | `/api/hospital/data-reviews` | List local records and review status |
| POST | `/api/hospital/data-reviews/{type}/{recordId}` | Submit a record for review |

Supported types:

```text
hospital_profile
incubator_unit
hospital_equipment
medical_service
```

The backend creates a snapshot and SHA-256 hash. The administrator can approve only if the record has not changed since submission. Only one pending submission is allowed for a record.

## 10. Response conventions

Successful collection responses generally use:

```json
{
  "data": []
}
```

Successful single-resource responses generally use:

```json
{
  "data": {}
}
```

Actions also return a message:

```json
{
  "message": "Operation completed.",
  "data": {}
}
```

Validation failures use Laravel's JSON validation format, normally HTTP `422`:

```json
{
  "message": "The given data was invalid.",
  "errors": {
    "field": ["The field is required."]
  }
}
```

Common status codes:

- `201`: resource created
- `401`: unauthenticated or expired session
- `403`: authenticated but not authorized
- `404`: resource not found or not owned by the current hospital
- `409`: state conflict, such as duplicate pending review
- `422`: validation failure
- `503`: external mail/storage service unavailable

## 11. Website pages and API usage

The React website calls the API through `apiRequest`:

- Authentication pages: login, logout, forgot password, reset password, password change
- Admin dashboard: analytics, hospitals, audit logs
- Hospital dashboard: workspace summary
- Hospital profile: profile read/update and logo upload
- Incubator units page: unit CRUD
- Equipment page: equipment CRUD
- Medical services page: service CRUD
- Staff page: staff listing, invitations and account activation/deactivation
- Data reviews pages: hospital submissions and admin decisions
- Registration pages: hospital registration and staff invitation acceptance

The frontend does not directly access the database. All authorization, validation, ownership checks and persistence are handled by Laravel controllers and models.

## 12. Current limitations

The current API is for the administration website. It currently has no mobile-customer API for:

- Mobile user registration/login
- Public hospital browsing
- Public incubator search
- Reservations or bookings
- Payments
- Mobile notifications

Those features would require new routes, controllers, authentication behavior and database tables.

[Uploading README.md…]()
# Campus Lost & Found Platform

## Project Overview

Campus Lost & Found is a backend application concept for a university community. Students and university staff can report lost or found belongings in one central place instead of relying on scattered messages and informal announcements.

The intended users are students, university staff, and administrators. The main goal is to make it easier to publish, discover, and organize reports about lost and found items.

## Planned Features

- Register users and store their account information.
- Create lost-item and found-item reports.
- Search and filter reports by title, location, type, and status.
- Organize items into categories such as electronics, books, and personal belongings.
- Update an item's status when it is claimed or resolved.

## Database Design

### Tables

- **users**: Stores each account's name, unique email, password hash, role, and creation time.
- **profiles**: Stores optional additional information for a user, such as phone number, department, and bio.
- **items**: Stores lost/found reports, including title, description, type, status, location, and the user who reported the item.
- **categories**: Stores reusable item category names.
- **item_categories**: Junction table that associates items with categories.

### Relationships

- **One-to-one:** `users` to `profiles`. `profiles.user_id` is a foreign key and is also `UNIQUE`, so a user can have at most one profile. A user may have no profile because profile creation is optional.
- **One-to-many:** `users` to `items`. One user can report many items, while each item has exactly one reporting user. The foreign key is `items.reported_by`.
- **Many-to-many:** `items` to `categories`, implemented through `item_categories`. One item can have multiple categories, and one category can be assigned to multiple items.

### Constraints and design decisions

- Every table has a primary key. `item_categories` uses the composite primary key `(item_id, category_id)`.
- `users.email` and `categories.category_name` are `UNIQUE`.
- Required values use `NOT NULL`; optional profile details and item descriptions can be `NULL`.
- Defaults are used for `users.role`, `items.item_status`, and creation timestamps.
- `CHECK` constraints restrict user roles, item types, and item statuses to supported values.
- Deleting a user cascades to their profile. Deleting a user who has reported items is restricted to avoid silently deleting item reports. Deleting an item or category removes its junction-table associations.

## How to Set Up the Database

1. Create a new, empty PostgreSQL database, for example `campus_lost_found`.
2. Open that database in pgAdmin and open **Query Tool**.
3. Open `db.sql`, copy its contents into Query Tool, and execute it.
4. Refresh **Schemas → public → Tables**. You should see `users`, `profiles`, `items`, `categories`, and `item_categories`.

The script creates tables only. It does not create a database, user account, password, or sample records.

## Verification

Run these checks in the same empty test database after executing `db.sql`. Use invented test data only.

### 1. Valid inserts and relationship check

```sql
INSERT INTO users (full_name, email, password_hash)
VALUES ('Test Student', 'student1@example.test', 'not-a-real-password-hash')
RETURNING user_id;
```

Use the returned `user_id` (assume it is `1` in a fresh test database) in the next statements:

```sql
INSERT INTO profiles (user_id, department, bio)
VALUES (1, 'Computing', 'Test profile');

INSERT INTO items (reported_by, title, item_type, location)
VALUES (1, 'Black backpack', 'lost', 'Library');

INSERT INTO categories (category_name)
VALUES ('Bags')
RETURNING category_id;

INSERT INTO item_categories (item_id, category_id)
VALUES (1, 1);
```

**Expected result:** The inserts succeed when the referenced IDs exist. The profile, item, category, and association are stored.

### 2. Duplicate email check

```sql
INSERT INTO users (full_name, email, password_hash)
VALUES ('Another Student', 'student1@example.test', 'fake-hash');
```

**Expected result:** PostgreSQL rejects the insert because `users.email` must be unique.

### 3. Missing required value check

```sql
INSERT INTO items (reported_by, title, item_type, location)
VALUES (1, 'Water bottle', 'found', NULL);
```

**Expected result:** PostgreSQL rejects the insert because `items.location` is `NOT NULL`.

### 4. Invalid foreign key check

```sql
INSERT INTO items (reported_by, title, item_type, location)
VALUES (999999, 'Unknown item', 'lost', 'Cafeteria');
```

**Expected result:** PostgreSQL rejects the insert because user `999999` does not exist.

### 5. Invalid CHECK value check

```sql
INSERT INTO items (reported_by, title, item_type, location)
VALUES (1, 'Unknown item type', 'borrowed', 'Cafeteria');
```

**Expected result:** PostgreSQL rejects the insert because `item_type` must be either `lost` or `found`.

### 6. Duplicate profile check (one-to-one relationship)

After the first profile insert succeeds, try:

```sql
INSERT INTO profiles (user_id, department)
VALUES (1, 'Engineering');
```

**Expected result:** PostgreSQL rejects the insert because `profiles.user_id` is unique; a user can have at most one profile.

Record the actual results from your own PostgreSQL run before submitting. The expected results above are not a claim that the checks have already been executed on your machine.

## Example JOIN Query

This query returns item reports with the name of the user who reported each item:

```sql
SELECT
    i.item_id,
    i.title,
    i.item_type,
    i.item_status,
    i.location,
    u.full_name AS reported_by
FROM items AS i
JOIN users AS u
    ON i.reported_by = u.user_id
ORDER BY i.created_at DESC;
```

## Future Development

The next stage is to build an Express.js REST API. Planned backend work includes user authentication, item-report endpoints, category endpoints, search and filtering, and status updates. The API will use PostgreSQL to persist and retrieve the data.

## Author

Bereket Kefeni

-- Campus Lost & Found Platform
-- PostgreSQL database schema
-- Run this script in a newly created, empty database.

CREATE TABLE users (
    user_id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    full_name VARCHAR(100) NOT NULL,
    email VARCHAR(255) NOT NULL UNIQUE,
    password_hash TEXT NOT NULL,
    role VARCHAR(20) NOT NULL DEFAULT 'student',
    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT users_role_check
        CHECK (role IN ('student', 'staff', 'admin'))
);

-- A profile is an optional extension of a user.
-- UNIQUE(user_id) makes the relationship one-to-one.
CREATE TABLE profiles (
    profile_id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    user_id INTEGER NOT NULL UNIQUE,
    phone_number VARCHAR(25),
    department VARCHAR(100),
    bio TEXT,

    CONSTRAINT profiles_user_fk
        FOREIGN KEY (user_id)
        REFERENCES users (user_id)
        ON DELETE CASCADE
);

-- Each item is reported by exactly one user; a user may report many items.
CREATE TABLE items (
    item_id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    reported_by INTEGER NOT NULL,
    title VARCHAR(150) NOT NULL,
    description TEXT,
    item_type VARCHAR(10) NOT NULL,
    item_status VARCHAR(20) NOT NULL DEFAULT 'open',
    location VARCHAR(150) NOT NULL,
    date_occurred DATE,
    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT items_reported_by_fk
        FOREIGN KEY (reported_by)
        REFERENCES users (user_id)
        ON DELETE RESTRICT,

    CONSTRAINT items_type_check
        CHECK (item_type IN ('lost', 'found')),

    CONSTRAINT items_status_check
        CHECK (item_status IN ('open', 'claimed', 'resolved'))
);

CREATE TABLE categories (
    category_id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    category_name VARCHAR(80) NOT NULL UNIQUE,
    description TEXT
);

-- Junction table: an item can have many categories, and a category
-- can be assigned to many items. The composite PK prevents duplicates.
CREATE TABLE item_categories (
    item_id INTEGER NOT NULL,
    category_id INTEGER NOT NULL,

    CONSTRAINT item_categories_pk
        PRIMARY KEY (item_id, category_id),

    CONSTRAINT item_categories_item_fk
        FOREIGN KEY (item_id)
        REFERENCES items (item_id)
        ON DELETE CASCADE,

    CONSTRAINT item_categories_category_fk
        FOREIGN KEY (category_id)
        REFERENCES categories (category_id)
        ON DELETE CASCADE
);

-- Helpful indexes for common lookups and joins.
CREATE INDEX items_reported_by_idx ON items (reported_by);
CREATE INDEX items_status_idx ON items (item_status);
CREATE INDEX item_categories_category_idx ON item_categories (category_id);

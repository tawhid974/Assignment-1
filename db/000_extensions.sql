-- Enable useful extensions
CREATE EXTENSION IF NOT EXISTS pgcrypto; -- gen_random_uuid
CREATE EXTENSION IF NOT EXISTS citext;   -- case-insensitive text
CREATE EXTENSION IF NOT EXISTS btree_gin; -- useful for gin index sorts
CREATE EXTENSION IF NOT EXISTS uuid-ossp; -- uuid_generate_v4

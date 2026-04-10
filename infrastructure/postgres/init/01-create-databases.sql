-- Creates the service databases for local development.
-- Runs only on first init of the postgres_data volume.

SELECT 'CREATE DATABASE auth_service'
WHERE NOT EXISTS (SELECT FROM pg_database WHERE datname = 'auth_service')\gexec

SELECT 'CREATE DATABASE user_service'
WHERE NOT EXISTS (SELECT FROM pg_database WHERE datname = 'user_service')\gexec

SELECT 'CREATE DATABASE commerce_service'
WHERE NOT EXISTS (SELECT FROM pg_database WHERE datname = 'commerce_service')\gexec

SELECT 'CREATE DATABASE order_service'
WHERE NOT EXISTS (SELECT FROM pg_database WHERE datname = 'order_service')\gexec

SELECT 'CREATE DATABASE payment_service'
WHERE NOT EXISTS (SELECT FROM pg_database WHERE datname = 'payment_service')\gexec

SELECT 'CREATE DATABASE axulith'
WHERE NOT EXISTS (SELECT FROM pg_database WHERE datname = 'axulith')\gexec


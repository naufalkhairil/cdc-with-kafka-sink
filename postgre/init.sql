-- Create database
CREATE DATABASE inventory;

-- Connect to the database
\c inventory;

-- Create debezium user
CREATE USER debezium WITH PASSWORD 'debezium';

-- Grant replication privileges for CDC
ALTER USER debezium WITH REPLICATION;

-- Create example table
CREATE TABLE products (
    id SERIAL PRIMARY KEY,
    name VARCHAR(255) NOT NULL,
    price DECIMAL(10, 2),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Grant permissions to debezium user
GRANT ALL ON DATABASE inventory TO debezium;
GRANT USAGE ON SCHEMA public TO debezium;
GRANT SELECT ON ALL TABLES IN SCHEMA public TO debezium;
GRANT SELECT ON products TO debezium;
CREATE PUBLICATION cdc_postgres FOR TABLE public.products;

-- Insert sample data
INSERT INTO products (name, price) VALUES 
    ('Laptop', 999.99),
    ('Mouse', 29.99),
    ('Keyboard', 79.99);

INSERT INTO products (name, price) VALUES ('Laptop Asus', 123);

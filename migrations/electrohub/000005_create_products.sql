-- +goose Up

CREATE TABLE products (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    name VARCHAR(255) NOT NULL,
    category VARCHAR(100) NOT NULL,
    price NUMERIC(12, 2) NOT NULL,
    available_stock INTEGER NOT NULL DEFAULT 0,
    last_update_date TIMESTAMPTZ,
    supplier_id UUID NOT NULL,
    image_id UUID NOT NULL DEFAULT '00000000-0000-0000-0000-000000000000',

    CONSTRAINT fk_product_supplier
        FOREIGN KEY (supplier_id)
        REFERENCES suppliers(id)
        ON DELETE RESTRICT,

    CONSTRAINT chk_product_name
        CHECK (length(trim(name)) > 0),

    CONSTRAINT chk_product_category
        CHECK (length(trim(category)) > 0),

    CONSTRAINT chk_product_price
        CHECK (price >= 0),

    CONSTRAINT chk_product_stock
        CHECK (available_stock >= 0)
);

CREATE INDEX IF NOT EXISTS idx_products_supplier_id
    ON products(supplier_id);

CREATE INDEX IF NOT EXISTS idx_products_available
    ON products(id)
    WHERE available_stock > 0;

CREATE UNIQUE INDEX IF NOT EXISTS uq_product_image_not_empty
    ON products(image_id)
    WHERE image_id <> '00000000-0000-0000-0000-000000000000';

-- +goose Down

DROP TABLE products;
-- +goose Up

CREATE TABLE suppliers (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    name VARCHAR(255) NOT NULL,
    address_id UUID NOT NULL,
    phone_number VARCHAR(20) NOT NULL,

    CONSTRAINT fk_supplier_address
        FOREIGN KEY (address_id)
        REFERENCES addresses(id)
        ON DELETE RESTRICT,

    CONSTRAINT chk_supplier_name
        CHECK (length(trim(name)) > 0),

    CONSTRAINT chk_supplier_phone
        CHECK (length(trim(phone_number)) > 0)
);

CREATE INDEX IF NOT EXISTS idx_suppliers_address_id
    ON suppliers(address_id);

-- +goose Down

DROP TABLE suppliers;
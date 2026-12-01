-- +goose Up

CREATE TABLE clients (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    client_name VARCHAR(100) NOT NULL,
    client_surname VARCHAR(100) NOT NULL,
    birthday DATE NOT NULL,
    gender VARCHAR(20) NOT NULL,
    registration_date TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    address_id UUID NOT NULL,

    CONSTRAINT fk_client_address
        FOREIGN KEY (address_id)
        REFERENCES addresses(id)
        ON DELETE RESTRICT,

    CONSTRAINT chk_client_name
        CHECK (length(trim(client_name)) > 0),

    CONSTRAINT chk_client_surname
        CHECK (length(trim(client_surname)) > 0),

    CONSTRAINT chk_client_gender
        CHECK (gender IN ('male', 'female', 'other'))
);

CREATE INDEX IF NOT EXISTS idx_clients_full_name
    ON clients(client_name, client_surname);

CREATE INDEX IF NOT EXISTS idx_clients_address_id
    ON clients(address_id);

-- +goose Down

DROP TABLE clients;
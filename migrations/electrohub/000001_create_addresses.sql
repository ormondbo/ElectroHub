-- +goose Up

CREATE TABLE addresses (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    country VARCHAR(100) NOT NULL,
    city VARCHAR(100) NOT NULL,
    street VARCHAR(255) NOT NULL,

    CONSTRAINT chk_address_country
        CHECK (length(trim(country)) > 0),

    CONSTRAINT chk_address_city
        CHECK (length(trim(city)) > 0),

    CONSTRAINT chk_address_street
        CHECK (length(trim(street)) > 0)
);

-- +goose Down

DROP TABLE addresses;
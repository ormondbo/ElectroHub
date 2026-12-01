-- +goose Up
    
CREATE TABLE images (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    image BYTEA NOT NULL,

    CONSTRAINT chk_image_not_empty
        CHECK (octet_length(image) > 0)
);

-- +goose Down

DROP TABLE images;
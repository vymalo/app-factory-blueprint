CREATE TABLE app_items (
    id UUID NOT NULL,
    owner_sub TEXT NOT NULL,
    title TEXT NOT NULL,
    notes TEXT,
    status TEXT NOT NULL DEFAULT 'active',
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    PRIMARY KEY (id)
);

ALTER TABLE app_items ADD CONSTRAINT app_items_status_enum_check CHECK (status IN ('active', 'archived'));


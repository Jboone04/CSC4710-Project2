-- Run once against the database created by database/flooring_business.sql.
-- Set accepted_at when accepting the quote and creating its order.
ALTER TABLE FlooringOrder
    ADD COLUMN accepted_at DATETIME NULL,
    ADD COLUMN scheduled_installation_date DATE NULL;

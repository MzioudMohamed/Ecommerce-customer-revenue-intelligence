-- Create clean schema
CREATE SCHEMA IF NOT EXISTS clean;

-- Verify schema creation
SELECT schema_name
FROM information_schema.schemata
WHERE schema_name IN ('staging', 'clean');
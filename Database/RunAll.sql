-- Execute all database scripts in order
-- Run this script to set up the complete database

:r "01_CreateDatabase.sql"
:r "02_Functions.sql"
:r "03_StoredProcedures.sql"
:r "04_Views.sql"
:r "05_Triggers.sql"
:r "06_SampleData.sql"

PRINT 'Database setup completed successfully!';
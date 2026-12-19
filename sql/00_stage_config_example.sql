-- Example only; create in a development schema and substitute your own values.
-- First configure a least-privilege Snowflake storage integration for S3.
CREATE FILE FORMAT IF NOT EXISTS my_csv_format
    TYPE = CSV FIELD_DELIMITER = ',' SKIP_HEADER = 1 FIELD_OPTIONALLY_ENCLOSED_BY = '"';
CREATE STAGE IF NOT EXISTS my_stage
    URL = 's3://your-bucket/instacart/'
    STORAGE_INTEGRATION = your_storage_integration
    FILE_FORMAT = my_csv_format;
-- Verify the stage before executing the staging-table COPY INTO commands in README.
LIST @my_stage;

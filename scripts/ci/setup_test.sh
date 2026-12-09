# Setup a test database on a postgres server

# Wait for postgress
until pg_isready -h $POSTGRES_HOST -p $POSTGRES_PORT -U $POSTGRES_USER; do
    echo "Waiting for PostgreSQL to start..."
    sleep 1
done

cp config/development.example.toml config/development.toml

for sql_file in ./tests/fixtures/*.sql; do
    psql -h $POSTGRES_HOST -p $POSTGRES_PORT -U $POSTGRES_USER -d $POSTGRES_DB -f "$sql_file"
done

psql -h $POSTGRES_HOST -p $POSTGRES_PORT -U $POSTGRES_USER -d $POSTGRES_DB -c '\dt external_url_archiver.internet_archive_urls'
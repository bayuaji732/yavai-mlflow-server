#!/bin/bash

# Set default values for HOST and PORT if not provided
HOST=${HOST:-"0.0.0.0"}
PORT=${PORT:-5000}

MLFLOW_S3_ENDPOINT_URL=${MLFLOW_S3_ENDPOINT_URL:-"http://localhost:9000"}
AWS_ACCESS_KEY_ID=${AWS_ACCESS_KEY_ID:-"minioaccesskey"}
AWS_SECRET_ACCESS_KEY=${AWS_SECRET_ACCESS_KEY:-"miniosecretkey"}
MC_ALIAS=${MC_ALIAS:-"myminio"}
BUCKET_NAME=${BUCKET_NAME:-"mlflow"}

POSTGRES_HOST=${POSTGRES_HOST:-"localhost"}
POSTGRES_PORT=${POSTGRES_PORT:-"5432"}
POSTGRES_DB=${POSTGRES_DB:-"mlflow"}
POSTGRES_USER=${POSTGRES_USER:-"mlflowuser"}
POSTGRES_PASSWORD=${POSTGRES_PASSWORD:-"mlflowpassword"}

# Validate required variables
if [ -z "$BUCKET_NAME" ]; then
    echo "Error: BUCKET_NAME is required"
    exit 1
fi

echo "Running as user: $(whoami) (UID: $(id -u))"

echo "Configuring MinIO client..."
mc alias set $MC_ALIAS $MLFLOW_S3_ENDPOINT_URL $AWS_ACCESS_KEY_ID $AWS_SECRET_ACCESS_KEY

echo "Ensuring bucket exists..."
if mc ls $MC_ALIAS/$BUCKET_NAME >/dev/null 2>&1; then
    echo "Bucket $BUCKET_NAME already exists"
else
    echo "Creating bucket $BUCKET_NAME..."
    mc mb $MC_ALIAS/$BUCKET_NAME
fi

echo "Waiting for PostgreSQL to be ready..."
max_attempts=30
attempt=0
until PGPASSWORD=$POSTGRES_PASSWORD psql -h $POSTGRES_HOST -p $POSTGRES_PORT -U $POSTGRES_USER -d postgres -c '\q' >/dev/null 2>&1; do
    attempt=$((attempt + 1))
    if [ $attempt -eq $max_attempts ]; then
        echo "Error: PostgreSQL not ready after $max_attempts attempts"
        exit 1
    fi
    echo "Waiting for PostgreSQL... (attempt $attempt/$max_attempts)"
    sleep 2
done

echo "PostgreSQL is ready!"

# Construct backend store URI
BACKEND_STORE_URI="postgresql://$POSTGRES_USER:$POSTGRES_PASSWORD@$POSTGRES_HOST:$POSTGRES_PORT/$POSTGRES_DB"

echo "Starting MLflow server..."
echo "  Backend Store: $BACKEND_STORE_URI"
echo "  Artifact Root: s3://$BUCKET_NAME"
echo "  Host: $HOST"
echo "  Port: $PORT"
echo "  Running as: $(whoami)"

# Serve the model using MLflow
exec mlflow server \
  --backend-store-uri "$BACKEND_STORE_URI" \
  --default-artifact-root s3://$BUCKET_NAME \
  -h $HOST \
  -p $PORT
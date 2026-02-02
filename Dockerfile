# Use the official MLflow image as the base image
FROM ghcr.io/mlflow/mlflow:v3.5.1

# Install and upgrade necessary Python packages
RUN pip install --upgrade pip && \
    pip install --no-cache-dir \
    boto3 \
    psycopg2-binary

# Install MinIO client
RUN apt-get update && \
    apt-get install -y wget postgresql-client && \
    wget https://dl.min.io/client/mc/release/linux-amd64/mc && \
    chmod +x mc && \
    mv mc /usr/local/bin/ && \
    rm -rf /var/lib/apt/lists/*

# Entry point script
COPY entrypoint.sh /entrypoint.sh 
RUN chmod +x /entrypoint.sh

# Expose MLflow port
EXPOSE 5000

# Set the entrypoint to the script
ENTRYPOINT ["/entrypoint.sh"]
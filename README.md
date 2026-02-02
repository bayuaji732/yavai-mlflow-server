# MLflow Tracking Server Image for YAVAI Platform

This Docker image serves as an MLflow deployment for the Yavai platform. It's designed to streamline the deployment process by providing all necessary dependencies pre-installed. 

## Features

- Utilizes the official MLflow image as the base image.
- Installs additional dependencies required for mlflow ui on the Yavai platform.
- Exposes port for accessing the MLflow UI
- Includes an entrypoint script for easier configuration.

## Usage

### Building the Image

```bash
docker build -t end2endai/yavai-mlflow-server:3.5.1 .
```

## Running the Container

### Option 1: Multi-line format (recommended for readability)

```bash
docker run -d \
  --name user_12345 \
  --restart unless-stopped \
  -m 2g \
  --cpus=2 \
  -p 12345:5000 \
  -e MLFLOW_S3_ENDPOINT_URL=http://localhost:9000 \
  -e AWS_ACCESS_KEY_ID=minioaccesskey \
  -e AWS_SECRET_ACCESS_KEY=miniosecretkey \
  -e MC_ALIAS=myminio \
  -e BUCKET_NAME=mlflow \
  -e POSTGRES_HOST=localhost \
  -e POSTGRES_PORT=5432 \
  -e POSTGRES_DB=mlflow \
  -e POSTGRES_USER=mlflowuser \
  -e POSTGRES_PASSWORD=mlflowpassword \
  end2endai/yavai-mlflow-server:3.5.1
```

### Option 2: Using environment file (cleanest)

1. Create a file named `mlflow.env`:

```env
MLFLOW_S3_ENDPOINT_URL=http://localhost:9000
AWS_ACCESS_KEY_ID=minioaccesskey
AWS_SECRET_ACCESS_KEY=miniosecretkey
MC_ALIAS=myminio
BUCKET_NAME=mlflow
POSTGRES_HOST=localhost
POSTGRES_PORT=5432
POSTGRES_DB=mlflow
POSTGRES_USER=mlflowuser
POSTGRES_PASSWORD=mlflowpassword
```

2. Run the container:

```bash
docker run -d \
  --name user_12345 \
  --restart unless-stopped \
  -m 2g \
  --cpus=2 \
  -p 12345:5000 \
  --env-file mlflow.env \
  end2endai/yavai-mlflow-server:3.5.1
```

## Environment Variables

| Variable | Default | Description |
|----------|---------|-------------|
| `HOST` | `0.0.0.0` | Server host |
| `PORT` | `5000` | Server port |
| `MLFLOW_S3_ENDPOINT_URL` | `http://localhost:9000` | MinIO/S3 endpoint URL |
| `AWS_ACCESS_KEY_ID` | `minioaccesskey` | MinIO/S3 access key |
| `AWS_SECRET_ACCESS_KEY` | `miniosecretkey` | MinIO/S3 secret key |
| `MC_ALIAS` | `myminio` | MinIO Client alias |
| `BUCKET_NAME` | `mlflow` | S3 bucket name for artifacts |
| `POSTGRES_HOST` | `localhost` | PostgreSQL host |
| `POSTGRES_PORT` | `5432` | PostgreSQL port |
| `POSTGRES_DB` | `mlflow` | PostgreSQL database name |
| `POSTGRES_USER` | `mlflowuser` | PostgreSQL user |
| `POSTGRES_PASSWORD` | `mlflowpassword` | PostgreSQL password |


## Customization:
- You can modify the entrypoint.sh script to include additional startup configurations if needed.
- Adjust the Dockerfile to include any extra dependencies required for your specific MLflow ui needs.

## Version Information:
- MLflow Version: 3.5.1

Feel free to customize this image according to your specific requirements or reach out for further assistance.

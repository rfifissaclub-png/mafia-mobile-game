#!/usr/bin/env bash
# Build and (optionally) push Docker image for MAFIA backend.
# Usage: ./scripts/deploy.sh [image_name]
set -e
cd "$(dirname "$0")/../backend_server"
IMAGE="${1:-mafia-backend:latest}"
docker build -t "$IMAGE" .
echo "Built $IMAGE. Run with: docker run -p 3000:3000 $IMAGE"
# Push example: docker tag "$IMAGE" your-registry/mafia-backend:latest && docker push your-registry/mafia-backend:latest

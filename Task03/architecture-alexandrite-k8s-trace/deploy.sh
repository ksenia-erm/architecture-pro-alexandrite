#!/bin/bash

set -e

echo "Building Docker images..."
docker build -t service-a:latest -f services/service-a/Dockerfile services/service-a
docker build -t service-b:latest -f services/service-b/Dockerfile services/service-b

echo "Loading images into Kubernetes..."
kind load docker-image service-a:latest service-b:latest 2>/dev/null || echo "Note: kind not available, using imagePullPolicy: IfNotPresent"

echo "Deploying Jaeger..."
kubectl apply -f k8s/jaeger-simple.yaml

echo "Waiting for Jaeger to be ready..."
kubectl wait --for=condition=ready pod -l app=jaeger --timeout=120s

echo "Deploying services..."
kubectl apply -f k8s/services.yaml

echo "Waiting for services to be ready..."
kubectl wait --for=condition=ready pod -l app=service-a --timeout=120s
kubectl wait --for=condition=ready pod -l app=service-b --timeout=120s

echo "Deployment complete!"
echo ""
echo "To test, run:"
echo "kubectl exec -it \$(kubectl get pods -l app=service-a -o jsonpath='{.items[0].metadata.name}') -- wget -qO- http://service-a:8080"
echo ""
echo "To open Jaeger UI, run:"
echo "kubectl port-forward svc/simplest-query 16686:16686"
echo "Then open: http://localhost:16686"


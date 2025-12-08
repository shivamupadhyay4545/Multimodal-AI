#!/bin/bash

echo "🚀 Multi-Modal RAG System Setup"
echo "================================"

# Check if .env exists
if [ ! -f .env ]; then
    echo "❌ .env file not found!"
    echo "Creating .env from .env.example..."
    cp .env.example .env
    echo "⚠️  Please edit .env and add your OPENAI_API_KEY"
    echo "   Then run this script again."
    exit 1
fi

# Check if OpenAI API key is set
if grep -q "your_openai_api_key_here" .env; then
    echo "⚠️  Please set your OPENAI_API_KEY in .env file"
    exit 1
fi

echo "✓ Configuration found"

# Download TTS models if not present
echo ""
echo "📥 Checking TTS models..."
if [ ! -d "tts-service/models/voices" ] || [ ! -f "tts-service/models/voices/en_US-amy-medium.onnx" ]; then
    echo "Downloading TTS models..."
    cd tts-service
    python3 download_models.py
    cd ..
    echo "✓ TTS models downloaded"
else
    echo "✓ TTS models already present"
fi

# Build and start services
echo ""
echo "🔨 Building Docker containers..."
docker-compose build

echo ""
echo "🚀 Starting all services..."
docker-compose up -d

echo ""
echo "⏳ Waiting for services to be ready..."
sleep 10

# Check service health
echo ""
echo "🔍 Checking service health..."

services=("orchestrator:8081" "asr-service:8001" "tts-service:8000" "frontend:3000")
all_healthy=true

for service in "${services[@]}"; do
    name="${service%%:*}"
    port="${service##*:}"
    
    if [ "$name" = "frontend" ]; then
        # Frontend is nginx, just check if port is open
        if nc -z localhost $port 2>/dev/null; then
            echo "✓ $name is running"
        else
            echo "❌ $name is not responding"
            all_healthy=false
        fi
    else
        # Check API services
        if curl -s "http://localhost:$port/" > /dev/null 2>&1; then
            echo "✓ $name is running"
        else
            echo "❌ $name is not responding"
            all_healthy=false
        fi
    fi
done

echo ""
if [ "$all_healthy" = true ]; then
    echo "✅ All services are healthy!"
    echo ""
    echo "🌐 Access the application at: http://localhost:3000"
    echo ""
    echo "📝 Quick start:"
    echo "   1. Open http://localhost:3000 in your browser"
    echo "   2. Login with any username"
    echo "   3. Upload a PDF document"
    echo "   4. Click '🎤 Start Recording' and ask a question"
    echo ""
    echo "🔧 Useful commands:"
    echo "   docker-compose logs -f          # View logs"
    echo "   docker-compose ps               # Check status"
    echo "   docker-compose down             # Stop all services"
    echo "   docker-compose restart <service> # Restart a service"
else
    echo "⚠️  Some services are not healthy. Check logs:"
    echo "   docker-compose logs -f"
fi

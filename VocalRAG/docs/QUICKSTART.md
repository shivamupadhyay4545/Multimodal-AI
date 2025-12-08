# ⚡ Quick Start Guide

Get your Multi-Modal RAG system running in 5 minutes!

## Prerequisites
- Docker & Docker Compose installed
- OpenAI API key
- Microphone access

## 🚀 Three Simple Steps

### 1. Configure
```bash
cd multimodal-rag
cp .env.example .env
nano .env  # Add your OPENAI_API_KEY
```

### 2. Setup & Run
```bash
./setup.sh
```

This will:
- Download TTS models
- Build all Docker containers
- Start all services
- Check health

### 3. Use!
Open browser: **http://localhost:3000**

1. **Login** with any username
2. **Upload** a PDF document
3. **Record** your voice question
4. **Listen** to the answer!

## 🛠️ Useful Commands

```bash
# View logs
docker-compose logs -f

# Check status
docker-compose ps

# Restart service
docker-compose restart orchestrator

# Stop everything
docker-compose down

# Rebuild after changes
docker-compose build
docker-compose up -d
```

## 🔧 Troubleshooting

**Services won't start?**
```bash
docker-compose logs -f
```

**Microphone not working?**
- Grant browser permission
- Try HTTPS (some browsers require it)

**No response from voice query?**
- Check OpenAI API key in .env
- Ensure you uploaded a PDF first

## 📚 Full Documentation
See [README.md](README.md) for complete documentation.

---

**Need Help?** Check the logs first: `docker-compose logs -f`

# 🎤 Multi-Modal RAG System

A complete multi-modal Retrieval Augmented Generation (RAG) system that allows users to upload PDFs and ask questions via voice, receiving spoken responses.

## 🏗️ Architecture

```
┌─────────────┐
│  Frontend   │ (React/HTML)
│  Port: 3000 │
└──────┬──────┘
       │
       ↓
┌─────────────────────────────────┐
│   Main Orchestrator (FastAPI)   │
│        Port: 8081               │
│  - Auth, PDF Processing         │
│  - BM25 Index, RAG Pipeline     │
│  - ChatGPT Integration          │
└─────┬──────────────┬────────────┘
      │              │
      ↓              ↓
┌──────────┐   ┌──────────┐   ┌──────────┐
│   ASR    │   │   TTS    │   │ MongoDB  │
│ (Whisper)│   │ (Piper)  │   │ Port:    │
│Port: 8001│   │Port: 8000│   │ 27017    │
└──────────┘   └──────────┘   └──────────┘
```

## 🚀 Features

- **Voice Interaction**: Record questions via microphone
- **ASR (Automatic Speech Recognition)**: Whisper Tiny model
- **Document Upload**: PDF parsing and chunking
- **BM25 Retrieval**: Fast document search
- **RAG Pipeline**: Context-aware answers using ChatGPT
- **TTS (Text-to-Speech)**: Natural voice responses using Piper
- **Simple Authentication**: Username-based login
- **MongoDB Storage**: Persistent document and index storage

## 📋 Project Structure

```
multimodal-rag/
├── asr-service/          # Whisper ASR service
│   ├── main.py
│   ├── requirements.txt
│   └── Dockerfile
├── tts-service/          # Piper TTS service
│   ├── main.py
│   ├── requirements.txt
│   ├── download_models.py
│   └── Dockerfile
├── orchestrator/         # Main backend service
│   ├── main.py
│   ├── bm25.py
│   ├── requirements.txt
│   └── Dockerfile
├── frontend/            # Web interface
│   ├── index.html
│   └── Dockerfile
├── docker-compose.yml   # Orchestration
└── .env                 # Configuration
```

## 🛠️ Setup Instructions

### Prerequisites
- Docker & Docker Compose
- OpenAI API Key
- Microphone access in browser

### Step 1: Clone and Configure

```bash
# Navigate to project directory
cd multimodal-rag

# Create .env file from example
cp .env.example .env

# Edit .env and add your OpenAI API key
nano .env
```

### Step 2: Download TTS Models

```bash
# Download Piper voice models
cd tts-service
python3 download_models.py
cd ..
```

This will download the `en_US-amy-medium` voice model to `tts-service/models/voices/`.

### Step 3: Build and Run

```bash
# Build all services
docker-compose build

# Start all services
docker-compose up -d

# Check if all services are running
docker-compose ps
```

Expected output:
```
NAME            IMAGE                      STATUS
asr-service     multimodal-rag-asr         Up
tts-service     multimodal-rag-tts         Up
orchestrator    multimodal-rag-orch        Up
frontend        multimodal-rag-frontend    Up
mongodb         mongo:5.0                  Up
```

### Step 4: Access the Application

Open your browser and navigate to:
```
http://localhost:3000
```

## 📖 Usage Guide

### 1. Login
- Enter a username (no password required)
- Click "Login"

### 2. Upload PDF Documents
- Click "Choose File" and select a PDF
- Click "Upload PDF"
- Wait for processing (text extraction + chunking)

### 3. Ask Voice Questions
- Click "🎤 Start Recording"
- Speak your question clearly
- Click "⏹️ Stop Recording"
- Wait for the system to:
  - Transcribe your voice
  - Search relevant document chunks
  - Generate an answer
  - Convert answer to speech
- Listen to the response!

## 🔧 API Endpoints

### Orchestrator (Port 8081)
- `POST /api/login` - User login
- `POST /api/upload-pdf` - Upload and process PDF
- `POST /api/voice-query` - Complete voice query pipeline
- `GET /api/documents` - List user's documents

### ASR Service (Port 8001)
- `POST /asr` - Transcribe audio to text

### TTS Service (Port 8000)
- `POST /tts` - Convert text to speech

## 🎯 Implementation Plan

### Phase 1: Setup ✅
- [x] ASR Service with Whisper Tiny
- [x] TTS Service with Piper
- [x] Docker containers for all services

### Phase 2: Backend ✅
- [x] FastAPI orchestrator
- [x] MongoDB integration
- [x] Simple authentication
- [x] PDF processing and chunking
- [x] BM25 implementation
- [x] ChatGPT integration
- [x] Voice query pipeline

### Phase 3: Frontend ✅
- [x] Login interface
- [x] PDF upload
- [x] Voice recording
- [x] Audio playback
- [x] Document listing

### Phase 4: Integration ✅
- [x] Docker Compose orchestration
- [x] Service communication
- [x] End-to-end testing

## 🧪 Testing

### Test ASR Service
```bash
curl -X POST "http://localhost:8001/asr" \
  -F "audio=@test_audio.wav"
```

### Test TTS Service
```bash
curl -X POST "http://localhost:8000/tts" \
  -F "text=Hello, this is a test" \
  --output output.wav
```

### Test Full Pipeline
1. Open browser at `http://localhost:3000`
2. Login with username
3. Upload a PDF document
4. Record a voice question
5. Receive spoken response

## 🔍 Troubleshooting

### Services won't start
```bash
# Check logs
docker-compose logs -f

# Rebuild specific service
docker-compose build orchestrator
docker-compose up -d orchestrator
```

### ASR/TTS not working
- Ensure microphone permissions are granted in browser
- Check HTTPS (some browsers require HTTPS for mic access)
- Verify services are running: `docker-compose ps`

### MongoDB connection issues
```bash
# Restart MongoDB
docker-compose restart mongodb
```

### OpenAI API errors
- Verify API key in `.env` file
- Check OpenAI account has credits
- Review orchestrator logs: `docker-compose logs orchestrator`

## 🎨 Customization

### Change Voice Model
Edit `tts-service/main.py` and update:
```python
VOICE_MODEL = "/app/models/voices/YOUR_VOICE.onnx"
VOICE_CONFIG = "/app/models/voices/YOUR_VOICE.onnx.json"
```

### Adjust BM25 Parameters
Edit `orchestrator/bm25.py`:
```python
BM25(corpus, k1=1.5, b=0.75)  # Adjust k1 and b
```

### Change Chunk Size
Edit `orchestrator/main.py`:
```python
def chunk_text(text: str, chunk_size: int = 500):  # Adjust chunk_size
```

### Modify Top-K Retrieval
Edit `orchestrator/main.py`:
```python
relevant_chunks = bm25_search(query, username, top_k=8)  # Adjust top_k
```

## 📊 Performance Notes

- **ASR**: Whisper Tiny processes ~30-60s of audio per second
- **TTS**: Piper generates speech in real-time
- **BM25**: Fast retrieval, <100ms for typical corpora
- **ChatGPT**: Response time varies (1-5s typical)

## 🔐 Security Notes

⚠️ **This is a demo system. For production:**
- Add proper authentication with passwords
- Implement HTTPS
- Add rate limiting
- Validate all inputs
- Add CORS restrictions
- Secure MongoDB with authentication
- Store API keys securely (not in .env)

## 📝 Future Enhancements

- [ ] Add multiple voice models
- [ ] Support more document formats (DOCX, TXT)
- [ ] Implement vector embeddings (FAISS/ChromaDB)
- [ ] Add conversation history
- [ ] Multi-language support
- [ ] Real-time streaming responses
- [ ] User document management (delete, update)
- [ ] Advanced analytics dashboard

## 🤝 Contributing

Feel free to:
- Report bugs
- Suggest features
- Submit pull requests

## 📄 License

MIT License - feel free to use this project for learning and development!

## 🙏 Credits

- **Whisper**: OpenAI's speech recognition model
- **Piper**: High-quality TTS by Rhasspy
- **FastAPI**: Modern Python web framework
- **MongoDB**: Document database
- **ChatGPT**: Language model by OpenAI

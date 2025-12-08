# 📋 Multi-Modal RAG System - Project Plan

## 🎯 Project Goal

Create a complete multi-modal RAG system where users can:
1. Upload PDF documents
2. Ask questions via voice
3. Receive answers in spoken form

## 🏗️ System Architecture

### Components Overview

```
Frontend (Port 3000)
    ↓
Orchestrator API (Port 8081)
    ├→ ASR Service (Port 8001) - Whisper Tiny
    ├→ TTS Service (Port 8000) - Piper
    ├→ MongoDB (Port 27017)
    └→ OpenAI API (ChatGPT)
```

### Data Flow

#### Document Upload Flow
```
1. User selects PDF in Frontend
2. Frontend sends PDF as base64/multipart to Orchestrator
3. Orchestrator:
   - Decodes PDF
   - Extracts text using PyPDF2
   - Chunks text (500 words per chunk)
   - Stores in MongoDB:
     * documents collection: metadata + full text
     * chunks collection: individual chunks for BM25
4. Return success to Frontend
```

#### Voice Query Flow
```
1. User records voice in Frontend (MediaRecorder API)
2. Frontend sends audio file to Orchestrator
3. Orchestrator sends audio to ASR Service
4. ASR Service (Whisper) returns transcribed text
5. Orchestrator performs BM25 search:
   - Retrieves user's document chunks from MongoDB
   - Builds BM25 index
   - Gets top-8 relevant chunks
6. Orchestrator calls ChatGPT:
   - Sends chunks as context
   - Sends user query
   - Gets answer
7. Orchestrator sends answer to TTS Service
8. TTS Service (Piper) returns WAV audio
9. Orchestrator returns audio to Frontend
10. Frontend plays audio response
```

## 📦 Service Details

### 1. ASR Service (Whisper)

**Technology**: OpenAI Whisper Tiny

**Responsibilities**:
- Accept audio files (WAV, MP3, OGG, etc.)
- Transcribe to text
- Return JSON: `{"text": "...", "language": "..."}`

**Key Files**:
- `asr-service/main.py` - FastAPI app
- `asr-service/requirements.txt` - Dependencies (whisper, torch)
- `asr-service/Dockerfile` - Container setup

**Endpoints**:
- `POST /asr` - Transcribe audio

### 2. TTS Service (Piper)

**Technology**: Piper TTS (Rhasspy)

**Responsibilities**:
- Accept text input
- Generate natural speech
- Return WAV audio file

**Key Files**:
- `tts-service/main.py` - FastAPI app
- `tts-service/requirements.txt` - Dependencies (piper-tts)
- `tts-service/Dockerfile` - Container setup
- `tts-service/download_models.py` - Model downloader

**Endpoints**:
- `POST /tts` - Generate speech

**Voice Model**: en_US-amy-medium

### 3. Main Orchestrator

**Technology**: FastAPI + MongoDB + OpenAI

**Responsibilities**:
- User authentication (username-based)
- PDF upload and processing
- BM25 indexing and retrieval
- RAG pipeline orchestration
- Service coordination

**Key Files**:
- `orchestrator/main.py` - Main API
- `orchestrator/bm25.py` - BM25 implementation
- `orchestrator/requirements.txt` - Dependencies
- `orchestrator/Dockerfile` - Container setup

**Endpoints**:
- `POST /api/login` - Simple login
- `POST /api/upload-pdf` - PDF processing
- `POST /api/voice-query` - Full voice pipeline
- `GET /api/documents` - List documents

**MongoDB Collections**:
- `users` - User information
- `documents` - Document metadata
- `chunks` - Text chunks for BM25

### 4. Frontend

**Technology**: HTML + Vanilla JavaScript

**Responsibilities**:
- User interface
- Voice recording (MediaRecorder API)
- Audio playback
- File upload
- API communication

**Key Files**:
- `frontend/index.html` - Single-page app
- `frontend/Dockerfile` - Nginx container

**Features**:
- Login form
- PDF upload area
- Voice recording button
- Audio playback controls
- Document list display

## 🔄 Implementation Phases

### Phase 1: Setup Services ✅
- [x] Create ASR service with Whisper
- [x] Create TTS service with Piper
- [x] Download TTS voice models
- [x] Test individual services

### Phase 2: Build Orchestrator ✅
- [x] Setup FastAPI app
- [x] Implement authentication (username-based)
- [x] Integrate MongoDB
- [x] PDF processing (PyPDF2)
- [x] Text chunking
- [x] BM25 implementation
- [x] OpenAI integration
- [x] Voice query pipeline

### Phase 3: Create Frontend ✅
- [x] HTML/CSS layout
- [x] Login interface
- [x] PDF upload functionality
- [x] Voice recording (MediaRecorder)
- [x] Audio playback
- [x] API integration
- [x] Error handling

### Phase 4: Docker Integration ✅
- [x] Individual Dockerfiles
- [x] Docker Compose configuration
- [x] Network setup
- [x] Volume management
- [x] Environment variables

### Phase 5: Testing & Documentation ✅
- [x] Create README
- [x] Write setup instructions
- [x] Create setup script
- [x] Document API endpoints
- [x] Troubleshooting guide

## 🛠️ Technical Decisions

### Why Whisper Tiny?
- Fast inference (~real-time on CPU)
- Good accuracy for English
- Low memory footprint
- Easy Docker deployment

### Why Piper TTS?
- High-quality voices
- Fast generation
- No API costs
- Offline capable
- Multiple language support

### Why BM25 vs Vector Embeddings?
- **BM25 Pros**:
  - No embedding costs
  - Fast indexing
  - Works well for keyword search
  - Simple implementation
- **Vector Cons**:
  - Requires embedding API calls
  - Higher latency
  - More complex setup

### Why MongoDB?
- Flexible schema for documents/chunks
- Easy integration with Python
- Good for unstructured data
- Simple deployment with Docker

### Why Username-Only Auth?
- Demo simplicity
- Focus on core functionality
- Easy testing
- Can be upgraded later

## 📊 Data Models

### User
```python
{
    "username": str,
    "created_at": datetime
}
```

### Document
```python
{
    "doc_id": str (UUID),
    "username": str,
    "filename": str,
    "text": str,  # Full extracted text
    "num_chunks": int,
    "uploaded_at": datetime
}
```

### Chunk
```python
{
    "doc_id": str,
    "chunk_id": int,
    "text": str,
    "username": str
}
```

## 🔐 Security Considerations

**Current Implementation** (Demo):
- Username-only authentication
- No password required
- No HTTPS
- No rate limiting
- API keys in .env file

**For Production**:
- Add password authentication (bcrypt)
- Implement JWT tokens
- Add HTTPS (TLS certificates)
- Rate limiting (per user/IP)
- Input validation & sanitization
- CORS restrictions
- MongoDB authentication
- Secrets management (Vault, AWS Secrets)

## 🚀 Deployment Steps

1. **Prepare Environment**
   ```bash
   cd multimodal-rag
   cp .env.example .env
   # Edit .env with OPENAI_API_KEY
   ```

2. **Download TTS Models**
   ```bash
   cd tts-service
   python3 download_models.py
   cd ..
   ```

3. **Build & Start**
   ```bash
   docker-compose build
   docker-compose up -d
   ```

4. **Verify**
   ```bash
   docker-compose ps
   # All services should show "Up"
   ```

5. **Access**
   - Frontend: http://localhost:3000
   - Orchestrator: http://localhost:8081
   - ASR: http://localhost:8001
   - TTS: http://localhost:8000

## 📈 Performance Metrics

| Component | Processing Time | Notes |
|-----------|----------------|-------|
| PDF Upload | 1-5s | Depends on PDF size |
| Text Chunking | <1s | For typical documents |
| ASR (Whisper Tiny) | 0.5-2s | For 3-10s audio |
| BM25 Search | <100ms | For <10k chunks |
| ChatGPT | 1-5s | Depends on context size |
| TTS (Piper) | 0.5-2s | Real-time generation |
| **Total Voice Query** | **5-15s** | End-to-end |

## 🔧 Configuration Options

### Adjust Chunk Size
`orchestrator/main.py`:
```python
def chunk_text(text: str, chunk_size: int = 500):
```
- Smaller chunks: More precise but more chunks
- Larger chunks: Better context but less precise

### Change Top-K Retrieval
`orchestrator/main.py`:
```python
relevant_chunks = bm25_search(query, username, top_k=8)
```
- More chunks: Better context, slower
- Fewer chunks: Faster, may miss context

### Adjust BM25 Parameters
`orchestrator/bm25.py`:
```python
BM25(corpus, k1=1.5, b=0.75)
```
- k1: Term frequency saturation (1.2-2.0)
- b: Document length normalization (0.5-1.0)

### Change ChatGPT Model
`orchestrator/main.py`:
```python
model="gpt-4o-mini"  # or "gpt-4", "gpt-3.5-turbo"
```

### Switch Voice Model
`tts-service/download_models.py`:
- Browse: https://huggingface.co/rhasspy/piper-voices
- Download different voice models
- Update paths in `main.py`

## 🧪 Testing Strategy

### Unit Tests
- Test BM25 algorithm
- Test PDF parsing
- Test chunking logic

### Integration Tests
- Test service communication
- Test MongoDB operations
- Test API endpoints

### End-to-End Tests
1. Login → Success
2. Upload PDF → Chunks created
3. Voice query → Audio response
4. Document listing → Shows uploaded docs

### Manual Testing Checklist
- [ ] Can login with username
- [ ] Can upload PDF
- [ ] Can see uploaded documents
- [ ] Can record voice
- [ ] Receives transcribed query
- [ ] Gets relevant answer
- [ ] Hears audio response
- [ ] Response is accurate

## 📝 Future Enhancements

### Short Term
- [ ] Add document deletion
- [ ] Support DOCX, TXT formats
- [ ] Add conversation history
- [ ] Improve error messages
- [ ] Add loading indicators

### Medium Term
- [ ] Vector embeddings (FAISS)
- [ ] Hybrid search (BM25 + Vector)
- [ ] Real-time streaming
- [ ] Multiple voice options
- [ ] Multi-language support

### Long Term
- [ ] User management dashboard
- [ ] Analytics & insights
- [ ] Mobile app
- [ ] Collaborative features
- [ ] Custom model fine-tuning

## 🎓 Learning Outcomes

Building this project teaches:
- Multi-service Docker architecture
- FastAPI web development
- MongoDB integration
- Audio processing (ASR/TTS)
- RAG pipeline implementation
- BM25 algorithm
- API integration (OpenAI)
- Frontend audio APIs
- Service orchestration
- Error handling across services

## 💡 Key Takeaways

1. **Service Isolation**: Each service has one responsibility
2. **API Design**: Clear, RESTful endpoints
3. **Error Handling**: Graceful failures at each stage
4. **User Experience**: Feedback at every step
5. **Scalability**: Easy to add more features
6. **Debugging**: Logs and health checks essential
7. **Documentation**: Critical for maintenance

---

**Project Status**: ✅ Complete and Ready for Deployment

**Next Steps**: 
1. Set OpenAI API key
2. Run setup script
3. Test end-to-end
4. Customize as needed

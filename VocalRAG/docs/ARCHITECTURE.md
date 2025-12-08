# System Architecture Diagram

## High-Level Architecture

```
┌─────────────────────────────────────────────────────────────────┐
│                         USER BROWSER                            │
│                      (http://localhost:3000)                    │
│                                                                 │
│  ┌──────────────┐  ┌──────────────┐  ┌──────────────┐        │
│  │   Login      │  │  Upload PDF  │  │ Voice Query  │        │
│  │   Interface  │  │   Interface  │  │  Interface   │        │
│  └──────────────┘  └──────────────┘  └──────────────┘        │
└────────────────────────────┬────────────────────────────────────┘
                             │
                    HTTP POST/GET
                             │
                             ▼
┌─────────────────────────────────────────────────────────────────┐
│              MAIN ORCHESTRATOR (Port 8081)                      │
│                        FastAPI                                  │
│                                                                 │
│  ┌──────────────────┐  ┌──────────────────┐                   │
│  │  Authentication  │  │  PDF Processing  │                   │
│  │  (username)      │  │  (PyPDF2)        │                   │
│  └──────────────────┘  └──────────────────┘                   │
│                                                                 │
│  ┌──────────────────┐  ┌──────────────────┐                   │
│  │  BM25 Search     │  │  RAG Pipeline    │                   │
│  │  (retrieval)     │  │  (ChatGPT)       │                   │
│  └──────────────────┘  └──────────────────┘                   │
│                                                                 │
│  Connects to: MongoDB, ASR, TTS, OpenAI                        │
└───┬─────────────┬─────────────┬──────────────┬─────────────────┘
    │             │             │              │
    │             │             │              │
    ▼             ▼             ▼              ▼
┌─────────┐  ┌─────────┐  ┌─────────┐  ┌──────────────┐
│ MongoDB │  │   ASR   │  │   TTS   │  │  OpenAI API  │
│  :27017 │  │  :8001  │  │  :8000  │  │  (ChatGPT)   │
│         │  │         │  │         │  │              │
│ ┌─────┐ │  │ Whisper │  │  Piper  │  │ gpt-4o-mini  │
│ │users│ │  │  Tiny   │  │   TTS   │  │              │
│ ├─────┤ │  │         │  │         │  │              │
│ │docs │ │  │ audio → │  │ text →  │  │ context +    │
│ ├─────┤ │  │  text   │  │  audio  │  │ query →      │
│ │chunk│ │  │         │  │         │  │  answer      │
│ └─────┘ │  │         │  │         │  │              │
└─────────┘  └─────────┘  └─────────┘  └──────────────┘
```

## Data Flow Diagram

### 1. Document Upload Flow

```
User                Frontend              Orchestrator           MongoDB
 │                     │                       │                    │
 │  Select PDF         │                       │                    │
 ├────────────────────>│                       │                    │
 │                     │  POST /upload-pdf     │                    │
 │                     ├──────────────────────>│                    │
 │                     │                       │                    │
 │                     │                       │  Extract text      │
 │                     │                       │  (PyPDF2)          │
 │                     │                       │                    │
 │                     │                       │  Chunk text        │
 │                     │                       │  (500 words)       │
 │                     │                       │                    │
 │                     │                       │  Store document    │
 │                     │                       ├───────────────────>│
 │                     │                       │                    │
 │                     │                       │  Store chunks      │
 │                     │                       ├───────────────────>│
 │                     │  Success response     │                    │
 │                     │<──────────────────────┤                    │
 │  ✓ Upload complete  │                       │                    │
 │<────────────────────┤                       │                    │
```

### 2. Voice Query Flow

```
User       Frontend    Orchestrator    ASR      MongoDB    ChatGPT    TTS
 │            │             │           │          │          │        │
 │ Record     │             │           │          │          │        │
 │ voice      │             │           │          │          │        │
 ├───────────>│             │           │          │          │        │
 │            │ POST        │           │          │          │        │
 │            │ voice-query │           │          │          │        │
 │            ├────────────>│           │          │          │        │
 │            │             │           │          │          │        │
 │            │             │ POST /asr │          │          │        │
 │            │             ├──────────>│          │          │        │
 │            │             │           │          │          │        │
 │            │             │ text      │          │          │        │
 │            │             │<──────────┤          │          │        │
 │            │             │                      │          │        │
 │            │             │ Get user chunks      │          │        │
 │            │             ├─────────────────────>│          │        │
 │            │             │                      │          │        │
 │            │             │ chunks               │          │        │
 │            │             │<─────────────────────┤          │        │
 │            │             │                      │          │        │
 │            │             │ BM25 search          │          │        │
 │            │             │ (top 8 chunks)       │          │        │
 │            │             │                      │          │        │
 │            │             │ Send context + query │          │        │
 │            │             ├──────────────────────┼─────────>│        │
 │            │             │                      │          │        │
 │            │             │ answer               │          │        │
 │            │             │<─────────────────────┼──────────┤        │
 │            │             │                                 │        │
 │            │             │ POST /tts (answer)              │        │
 │            │             ├─────────────────────────────────┼───────>│
 │            │             │                                 │        │
 │            │             │ audio WAV                       │        │
 │            │             │<────────────────────────────────┼────────┤
 │            │             │                                 │        │
 │            │ audio + metadata                              │        │
 │            │<────────────┤                                 │        │
 │            │                                               │        │
 │ Play audio │                                               │        │
 │<───────────┤                                               │        │
 │            │                                               │        │
```

## Component Details

### Frontend (Port 3000)
```
┌─────────────────────────────┐
│       index.html            │
│                             │
│  ┌─────────────────────┐   │
│  │  Login Section      │   │
│  │  - Username input   │   │
│  │  - Login button     │   │
│  └─────────────────────┘   │
│                             │
│  ┌─────────────────────┐   │
│  │  Upload Section     │   │
│  │  - File picker      │   │
│  │  - Upload button    │   │
│  │  - Document list    │   │
│  └─────────────────────┘   │
│                             │
│  ┌─────────────────────┐   │
│  │  Voice Section      │   │
│  │  - Record button    │   │
│  │  - Audio player     │   │
│  │  - Query/Answer     │   │
│  └─────────────────────┘   │
│                             │
│  Uses:                      │
│  - MediaRecorder API        │
│  - Fetch API                │
│  - Audio API                │
└─────────────────────────────┘
```

### ASR Service (Port 8001)
```
┌─────────────────────────────┐
│    Whisper Tiny Model       │
│                             │
│  Input: Audio file          │
│   (WAV, MP3, OGG, etc.)     │
│                             │
│  Processing:                │
│   1. Load audio             │
│   2. Transcribe             │
│   3. Return text            │
│                             │
│  Output: JSON               │
│   {                         │
│     "text": "...",          │
│     "language": "en"        │
│   }                         │
│                             │
│  Performance:               │
│   ~1-2s for 10s audio       │
└─────────────────────────────┘
```

### TTS Service (Port 8000)
```
┌─────────────────────────────┐
│    Piper TTS Engine         │
│                             │
│  Voice: en_US-amy-medium    │
│                             │
│  Input: Text string         │
│                             │
│  Processing:                │
│   1. Text → phonemes        │
│   2. Phonemes → audio       │
│   3. Generate WAV           │
│                             │
│  Output: WAV audio file     │
│                             │
│  Performance:               │
│   Real-time generation      │
│   High quality voice        │
└─────────────────────────────┘
```

### Orchestrator (Port 8081)
```
┌─────────────────────────────────────┐
│      Main Backend Service           │
│                                     │
│  Endpoints:                         │
│  ┌───────────────────────────────┐ │
│  │ POST /api/login               │ │
│  │ - Username auth               │ │
│  │ - Session creation            │ │
│  └───────────────────────────────┘ │
│                                     │
│  ┌───────────────────────────────┐ │
│  │ POST /api/upload-pdf          │ │
│  │ - PDF parsing (PyPDF2)        │ │
│  │ - Text extraction             │ │
│  │ - Chunking (500 words)        │ │
│  │ - MongoDB storage             │ │
│  └───────────────────────────────┘ │
│                                     │
│  ┌───────────────────────────────┐ │
│  │ POST /api/voice-query         │ │
│  │ - ASR call (audio → text)     │ │
│  │ - BM25 search (get chunks)    │ │
│  │ - ChatGPT call (generate)     │ │
│  │ - TTS call (text → audio)     │ │
│  └───────────────────────────────┘ │
│                                     │
│  BM25 Implementation:               │
│  - Custom algorithm                 │
│  - Fast retrieval                   │
│  - Configurable k1, b params        │
└─────────────────────────────────────┘
```

### MongoDB (Port 27017)
```
┌─────────────────────────────┐
│    Database: multimodal_rag │
│                             │
│  Collections:               │
│                             │
│  ┌─────────────────────┐   │
│  │  users              │   │
│  │  - username         │   │
│  │  - created_at       │   │
│  └─────────────────────┘   │
│                             │
│  ┌─────────────────────┐   │
│  │  documents          │   │
│  │  - doc_id           │   │
│  │  - username         │   │
│  │  - filename         │   │
│  │  - text (full)      │   │
│  │  - num_chunks       │   │
│  │  - uploaded_at      │   │
│  └─────────────────────┘   │
│                             │
│  ┌─────────────────────┐   │
│  │  chunks             │   │
│  │  - doc_id           │   │
│  │  - chunk_id         │   │
│  │  - text             │   │
│  │  - username         │   │
│  └─────────────────────┘   │
└─────────────────────────────┘
```

## Network Architecture

```
┌──────────────────────────────────────────┐
│         Docker Network: app-network      │
│                                          │
│  ┌────────────┐    ┌────────────┐      │
│  │  Frontend  │    │Orchestrator│      │
│  │   :3000    │◄───┤   :8081    │      │
│  └────────────┘    └──────┬─────┘      │
│                            │            │
│         ┌──────────────────┼─────────┐  │
│         │                  │         │  │
│    ┌────▼────┐      ┌─────▼──┐  ┌──▼──┐│
│    │   ASR   │      │  TTS   │  │Mongo││
│    │  :8001  │      │ :8000  │  │:2701││
│    └─────────┘      └────────┘  └─────┘│
│                                          │
└──────────────────────────────────────────┘
          │
          ▼
   ┌──────────────┐
   │  OpenAI API  │
   │  (External)  │
   └──────────────┘
```

## Security Architecture

```
┌─────────────────────────────────────────┐
│           Current (Demo)                │
├─────────────────────────────────────────┤
│  ✗ No password authentication           │
│  ✗ No HTTPS                             │
│  ✗ No rate limiting                     │
│  ✓ Session-based access                 │
│  ✓ User data isolation                  │
│  ✓ CORS configured                      │
└─────────────────────────────────────────┘

┌─────────────────────────────────────────┐
│        Production Ready                 │
├─────────────────────────────────────────┤
│  ✓ Password + JWT authentication        │
│  ✓ HTTPS/TLS encryption                 │
│  ✓ Rate limiting (per user/IP)          │
│  ✓ Input validation & sanitization      │
│  ✓ MongoDB authentication               │
│  ✓ API key management (Vault)           │
│  ✓ CORS restrictions                    │
│  ✓ Logging & monitoring                 │
└─────────────────────────────────────────┘
```

---

This architecture provides:
- **Scalability**: Easy to add more services
- **Maintainability**: Clear separation of concerns
- **Reliability**: Health checks and error handling
- **Flexibility**: Easy to swap components
- **Performance**: Optimized for low latency

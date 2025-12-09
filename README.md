# Multimodal Interaction System

A unified platform combining AI-powered food recognition and vocal interaction with documents. This project integrates state-of-the-art models for computer vision, speech processing, and natural language understanding.

## 🌟 Features

### 1. Food Lens
**Identify food and get gourmet recipes.**
*   **Visual Recognition**: Uses a **ResNet50** model (PyTorch) to identify ingredients from images.
*   **Recipe Generation**: Leverages **Groq (Llama3)** to suggest recipes based on detected ingredients.

### 2. Vocal RAG
**Talk to your documents.**
*   **Voice Interface**: Real-time speech-to-text (**Whisper**) and text-to-speech (**Piper TTS**).
*   **Knowledge Base**: Upload PDFs to build a searchable knowledge base using **BM25** indexing.
*   **Intelligent Answers**: Retrieval Augmented Generation (RAG) pipeline using **GPT-4o** to answer questions based on your documents.

## 🏗️ Architecture

The system is built as a set of Dockerized microservices:

*   **Landing Page**: Nginx-based unified entry point.
*   **Orchestrator**: FastAPI backend managing the RAG pipeline and service coordination.
*   **ASR Service**: OpenAI Whisper model for speech recognition.
*   **TTS Service**: Piper TTS for high-quality speech synthesis.
*   **Food Recognition Backend**: Flask service for image processing.
*   **MongoDB**: Persistent storage for user data and document chunks.

## 🚀 Quick Start

### Prerequisites
*   [Docker](https://www.docker.com/) and Docker Compose installed.
*   API Keys for **OpenAI** and **Groq**.

### Configuration
1.  Ensure you have a `.env` file in the project root.
2.  Add your API keys:
    ```env
    OPENAI_API_KEY=your_openai_key
    GROQ_API_KEY=your_groq_key
    ```

### Running the System
Run the following command in the project root:

```bash
docker-compose up --build
```

Wait for all containers to start. The AI models (Whisper, Piper) may take a few moments to initialize.

## 🌐 Access Points

| Service | URL | Description |
| :--- | :--- | :--- |
| **Main Hub** | `http://localhost:8080` | **Start Here**. A unified landing page to launch either app. |
| **Food Lens** | `http://localhost:5000` | Direct link to the Food Recognition app. |
| **Vocal RAG** | `http://localhost:3000` | Direct link to the Vocal RAG app. |

## 📄 Documentation
*   [USAGE.md](./USAGE.md) - Detailed user guide and system flow.
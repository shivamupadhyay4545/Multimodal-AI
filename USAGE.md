# User Guide: Multimodal Interaction System

## 🚀 How to Run

1.  **Prerequisites**: Ensure you have [Docker](https://www.docker.com/) and Docker Compose installed.
2.  **Configuration**:
    *   Check your `.env` file in the root directory.
    *   Ensure `GROQ_API_KEY` and `OPENAI_API_KEY` are set (your environment appears to be pre-configured).
3.  **Start System**:
    Run the following command in your terminal at the project root (`d:\multimodal-interaction`):
    ```bash
    docker-compose up --build
    ```
4.  **Wait**:
    *   Wait for the containers to build and start.
    *   The `tts-service` and `asr-service` might take a moment to initialize models.

---

## 🌐 How to Access

Once running, the system exposes the following endpoints:

| Service | URL | Description |
| :--- | :--- | :--- |
| **Main Hub** | `http://localhost:8080` | **Start Here**. A unified landing page to launch either app. |
| **Food Lens** | `http://localhost:5000` | Direct link to the Food Recognition app. |
| **Vocal RAG** | `http://localhost:3000` | Direct link to the Vocal RAG app. |

---

## 🔄 System Flow

### 1. Unified Landing Page
*   **Role**: Simple portal (Nginx) to direct you to the right application.

### 2. Application 1: Food Lens
*   **Goal**: Identify food and get recipes.
*   **Flow**:
    1.  **Upload**: You upload an image (e.g., a photo of vegetables).
    2.  **Recognition**: The Flask backend uses a **PyTorch ResNet50** model to identify ingredients (e.g., "tomato, onion").
    3.  **Suggestion**: The system sends these ingredients to **Groq (Llama3)** to generate a gourmet recipe.
    4.  **Result**: You see the detected ingredients and the generated recipe.

### 3. Application 2: Vocal RAG
*   **Goal**: Talk to your documents.
*   **Flow**:
    1.  **Login**: Enter any username (creates a generic session).
    2.  **Upload PDF**: Upload a document to the Knowledge Base.
        *   *Backend*: Orchestrator chunks text and indexes it using **BM25**.
    3.  **Voice Query**: Click "Start Recording" and ask a question.
        *   *ASR*: Audio -> **Whisper** Service -> Text Query.
        *   *RAG*: Orchestrator searches your PDF chunks (BM25) -> Sends Context + Query to **GPT-4o**.
        *   *Answer*: GPT-4o generates a text answer.
        *   *TTS*: Text Answer -> **Piper TTS** Service -> Audio Response.
    4.  **Response**: The frontend plays the audio answer and displays the text.

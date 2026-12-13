# 🛡️ BreachWatch AI

### Agentic AI–Powered Cybersecurity Incident Triage & Breach Reporting

![Python](https://img.shields.io/badge/Python-3.11-blue?logo=python)
![LangGraph](https://img.shields.io/badge/Agentic_AI-LangGraph-green)
![Gemini](https://img.shields.io/badge/LLM-Google_Gemini-blue?logo=google)
![FastAPI](https://img.shields.io/badge/API-FastAPI-009688?logo=fastapi)
![Streamlit](https://img.shields.io/badge/UI-Streamlit-FF4B4B?logo=streamlit)
![scikit-learn](https://img.shields.io/badge/ML-scikit--learn-orange?logo=scikitlearn)
![SQLite](https://img.shields.io/badge/Database-SQLite-003B57?logo=sqlite)

## 📌 Overview

BreachWatch AI is a cybersecurity decision-support platform that combines machine learning, agentic AI and Retrieval-Augmented Generation (RAG) to help security teams assess incidents, estimate containment effort, identify incident categories and prepare breach-reporting documentation.

The system integrates structured incident data with organizational policies and response playbooks, providing a human-in-the-loop workflow in which a Data Protection Officer (DPO) reviews decisions before reporting drafts are prepared. It is a decision-support prototype, not an autonomous regulatory filing service.

## ✨ Key Features

- **Intelligent incident triage:** Clean and analyze incident records and analyst notes.
- **Predictive ML:** Estimate harm probability, containment effort and incident category using three specialized models.
- **Agentic orchestration:** Coordinate assessment stages through LangGraph and Google Gemini.
- **RAG knowledge base:** Retrieve relevant policy and procedure passages from PDF documents using semantic search.
- **Reporting deadline tracking:** Calculate applicable reporting clocks from configured procedures.
- **Human-in-the-loop approval:** Pause the assessment for DPO review before proceeding with reporting drafts.
- **Response assistant:** Provide conversational incident and policy support with conversation memory.
- **Role-based access:** Separate permissions for security analysts, DPOs and customer communications agents.
- **Audit trail:** Persist assessment runs, decisions, chat turns and LLM call records.
- **Interactive dashboard:** Manage incidents, review decisions and access response assistance through Streamlit.



---
## 📸 Output Screenshots



[![s1](s1.png)](s1.png)



[![s2](s2.png)](s2.png)

[![s3](s3.png)](s3.png)
[![s4](s4.png)](s4.png)
[![s5](s5.png)](s5.png)
[![s6](s6.png)](s6.png)
[![s7](s7.png)](s7.png)
[![s8](s8.png)](s8.png)
[![s9](s9.png)](s9.png)
[![s10](s10.png)](s10.png)
[![s11](s11.png)](s11.png)
[![s12](s12.png)](s12.png)
[![s13](s13.png)](s13.png)
[![s14](s14.png)](s14.png)
[![s15](s15.png)](s15.png)



---







## 🏗️ System Architecture

```mermaid
flowchart TD
    A[Incident datasets and analyst notes] --> B[Data cleaning and feature engineering]
    B --> C[Three ML models]
    D[Policy and procedure PDFs] --> E[PDF extraction and chunking]
    E --> F[Sentence Transformers and ChromaDB]
    C --> G[LangGraph assessment workflow]
    F --> G
    H[Google Gemini] --> G
    G --> I[DPO review and decision]
    I --> J[Reporting and communication drafts]
    G --> K[SQLite persistence and audit records]
    J --> K
    K <--> L[FastAPI service]
    L <--> M[Streamlit dashboard]
```

## 🤖 Machine Learning Models

| Model | Algorithm | Purpose | Evaluation score |
|---|---|---|---|
| Harm probability | HistGradientBoostingClassifier | Estimate probability of harm | ROC-AUC: **0.8850** |
| Containment effort | HistGradientBoostingRegressor with log-transformed target | Estimate containment hours | R²: **0.7309** |
| Incident classification | Word and character TF-IDF + LinearSVC | Classify incident type from text | Macro F1: **0.8810** |

### Evaluation results

| Metric | Recorded result | Required threshold |
|---|---:|---:|
| Harm ROC-AUC | 0.8850 | 0.75 |
| Effort R² | 0.7309 | 0.55 |
| Classification macro F1 | 0.8810 | 0.75 |
| Classification accuracy | 88.63% | — |
| Containment effort MAE | 5.0081 hours | — |

All three primary metrics exceed their configured thresholds in the supplied `Project/output/model_metrics.json` report. These are recorded project evaluation results, not independently reproduced benchmarks or production guarantees.

## 🧠 Agentic AI & RAG

The five-agent assessment coordinates planning, harm assessment, incident identification, reporting-duty checks and assessment composition. The workflow then requests a DPO decision and supports drafting customer notices and regulator filings where appropriate.

The knowledge pipeline extracts PDF text, splits it into chunks, generates embeddings using `all-MiniLM-L6-v2` and stores searchable vectors in ChromaDB. Retrieved policy context supports the assessment and response assistant.

## 🛠️ Technology Stack

| Layer | Technologies |
|---|---|
| Language | Python |
| Data engineering | Pandas, NumPy |
| Machine learning | scikit-learn, Joblib |
| Agentic AI | LangGraph, Google Gemini |
| RAG | ChromaDB, Sentence Transformers, PyPDF, PyTorch |
| Backend | FastAPI, Uvicorn, Pydantic |
| Frontend | Streamlit |
| Persistence | SQLite, SQLAlchemy, LangGraph SQLite checkpointing |
| Testing | Pytest, HTTPX |

## 📂 Project Structure

```text
Tarka-AI-/
├── README.md
├── .gitignore
└── Project/
    ├── access/              # Authentication and permissions
    ├── agentic/             # Agents, graph, nodes and state
    ├── api/                 # REST API routes and schemas
    ├── chat/                # Response assistant and memory
    ├── config/              # Application configuration
    ├── dashboard/           # Streamlit dashboard components
    ├── data/                # Datasets and policy documents
    ├── data_pipeline/       # Cleaning and feature engineering
    ├── knowledge/           # PDF processing and vector indexing
    ├── modeling/            # ML training and evaluation
    ├── persistence/         # Database and repository layer
    ├── tools/               # Prediction, retrieval and deadline tools
    ├── run_database_setup.py
    ├── run_data_pipeline.py
    ├── run_model_training.py
    ├── run_knowledge_indexing.py
    ├── run_api_service.py
    ├── run_dashboard.py
    ├── requirements.txt
    └── tests.py
```

Generated `database/`, `processed/` and `output/` directories are recreated locally and excluded by the supplied root `.gitignore`.

## 🚀 Getting Started

### 1. Clone the repository

```bash
git clone https://github.com/yashpandey1234/Tarka-AI-.git
cd Tarka-AI-/Project
```

### 2. Create a virtual environment

```bash
python -m venv .venv
```

Windows PowerShell:

```powershell
.\.venv\Scripts\Activate.ps1
```

Linux/macOS:

```bash
source .venv/bin/activate
```

### 3. Install dependencies

```bash
python -m pip install -r requirements.txt
```

### 4. Configure environment variables

Create a local `Project/.env` file containing:

```dotenv
GEMINI_API_KEY=your_gemini_api_key
GEMINI_MODEL=your_supported_gemini_model
```

Never commit this file or real credentials.

### 5. Initialize the application

Run these commands from the `Project` directory in order:

```bash
python run_database_setup.py
python run_data_pipeline.py
python run_model_training.py
python run_knowledge_indexing.py
```

### 6. Start the backend

```bash
python run_api_service.py
```

- API: http://localhost:8081
- Swagger documentation: http://localhost:8081/docs

### 7. Launch the dashboard

In a second terminal, activate the same environment and run from `Project/`:

```bash
python -m streamlit run run_dashboard.py
```

Open http://localhost:8501 in your browser.

## 🧪 Testing

```bash
python -m pytest tests.py -v
```

The supplied test suite targets data processing, models, knowledge retrieval, application services and workflow behavior. Run the tests locally to verify the current environment.

## 🔐 Security & Responsible Use

The application includes salted PBKDF2 password hashing, role-based authorization and audit logging. Review and replace seeded demonstration credentials before any deployment. Do not expose the local prototype publicly without a security review. Use only authorized, appropriately sanitized incident datasets and documents. Reporting drafts and deadline calculations require qualified human review.

## 🔮 Future Enhancements

- Integration with authorized enterprise incident management systems.
- Model drift monitoring and improved probability calibration.
- Expanded policy retrieval evaluation and observability.
- Containerized deployment and automated CI testing.

---

**BreachWatch AI — Combining predictive intelligence, agentic workflows and human oversight for cybersecurity incident response.**

# DOCENT

Ask questions about your own documents and get answers that cite the exact file and page.

## ABOUT

Upload one or more PDFs, Word files, PowerPoint decks or text files, then ask questions in plain
language. Docent finds the *passages* that are actually relevant and asks a *language model* to answer
using only those passages. Every answer points back to its source, like
`[Source: report.pdf, page 4]`, so you can check it.

The search part runs on your own computer. Only the final question and the matching passages are
sent to the language model (Groq).

There are two ways to use it: a web app built with Next.js, or a simpler all-in-one Streamlit app.

## FEATURES

- Reads PDF, DOCX, PPTX and TXT, and remembers the page or slide each passage came from
- Answers only from your documents, with a *citation* for every claim
- Can focus on a single document or search all of them
- Remembers the conversation, so follow-up questions work
- Optional web search when you ask for it (for example "compare with the official documentation")
- Export a conversation as Markdown (Streamlit app)

## HOW IT WORKS

1. **Read:** text is pulled out of each file, page by page or slide by slide.
2. **Split:** the text is cut into small overlapping pieces (500 characters, 50 overlap).
3. **Embed:** each piece is turned into a *vector* with the `all-MiniLM-L6-v2` model, locally.
4. **Index:** the vectors go into a *FAISS* index. If FAISS isn't installed, a plain NumPy index is used
   instead.
5. **Answer:** your question is embedded the same way, the closest pieces are found, and they're
   sent to the model with instructions to answer only from them and cite each source.

## ARCHITECTURE

```mermaid
flowchart TB
    F[PDF, DOCX, PPTX, TXT] --> X[Extract text by page]
    X --> C[Split into chunks]
    C --> E[Embed locally with MiniLM]
    E --> I[(FAISS index)]
    Q[Your question] --> QE[Embed question]
    QE --> I
    I --> K[Closest chunks]
    K --> P[Prompt with sources]
    P --> G[Groq model]
    G --> A[Answer with citations]
```

Both the Next.js app (through the FastAPI server) and the Streamlit app use this same pipeline.

## TECH STACK

<p align="center">
  <img src="https://img.shields.io/badge/Python-000000?style=flat-square&logo=python&logoColor=white" alt="Python">
  <img src="https://img.shields.io/badge/FastAPI-000000?style=flat-square&logo=fastapi&logoColor=white" alt="FastAPI">
  <img src="https://img.shields.io/badge/Streamlit-000000?style=flat-square&logo=streamlit&logoColor=white" alt="Streamlit">
  <img src="https://img.shields.io/badge/Next.js-000000?style=flat-square&logo=nextdotjs&logoColor=white" alt="Next.js">
  <img src="https://img.shields.io/badge/React-000000?style=flat-square&logo=react&logoColor=white" alt="React">
  <img src="https://img.shields.io/badge/Tailwind%20CSS-000000?style=flat-square&logo=tailwindcss&logoColor=white" alt="Tailwind CSS">
  <img src="https://img.shields.io/badge/FAISS-000000?style=flat-square" alt="FAISS">
  <img src="https://img.shields.io/badge/Sentence%20Transformers-000000?style=flat-square" alt="Sentence Transformers">
  <img src="https://img.shields.io/badge/Groq-000000?style=flat-square" alt="Groq">
</p>

| Layer | Technology |
|---|---|
| API | Python, FastAPI |
| Search | sentence-transformers (all-MiniLM-L6-v2), FAISS, LangChain text splitters |
| Language model | Groq, Llama 3.3 70B, through the OpenAI-compatible API |
| Reading files | pypdf, python-docx, python-pptx |
| Interfaces | Next.js, React, Tailwind CSS, React Bits; Streamlit |

## GETTING STARTED

You need Python 3.10+, Node.js 20+ (for the web app) and a free Groq API key from
[console.groq.com](https://console.groq.com).

```bash
git clone https://github.com/Iamshi-vissa/Docent.git
cd Docent
python -m venv venv
source venv/bin/activate          # Windows: .\venv\Scripts\Activate.ps1
pip install -r requirements.txt
cp .env.example .env              # then paste your GROQ_API_KEY into .env
```

The first run downloads the *embedding* model (about 90 MB).

### OPTION A: WEB APP

Start the API in one terminal:

```bash
uvicorn api:app --host 127.0.0.1 --port 8000 --reload
```

Start the web app in a second terminal:

```bash
cd next-app
npm install
npm run dev
```

Open <http://localhost:3000>.

The web app talks to the API at `http://localhost:8000` by default. If your API runs somewhere
else, set `NEXT_PUBLIC_API_URL` in `next-app/.env.local` and restart `npm run dev`.

If uploading in the sidebar says it can't reach the API, the API terminal is usually the place to
look: it either isn't running or crashed on start (for example because `python-multipart` is
missing; `pip install -r requirements.txt` installs it).

### OPTION B: STREAMLIT APP

```bash
streamlit run app.py
```

Open <http://localhost:8501>.

## SETTINGS

Put these in `.env`:

| Variable | Needed | What it does |
|---|---|---|
| `GROQ_API_KEY` | yes | Your Groq API key |
| `GROQ_MODEL` | no | Model name, default `llama-3.3-70b-versatile` |
| `ALLOWED_ORIGINS` | no | Sites allowed to call the API, comma separated. Default: any |

## DEPLOYING

The web app and the API are deployed separately. Vercel only runs the Next.js app; it can't run
the API (PyTorch and the embedding model are far over its size limit). The API runs on a free
Hugging Face Space using the `Dockerfile` in this repo.

**1. Create the Space.** On [huggingface.co/new-space](https://huggingface.co/new-space) pick
*Docker* → *Blank*, CPU basic (free). Call it e.g. `docent-api`.

**2. Add its settings.** In the Space, open *Settings → Variables and secrets*:

- secret `GROQ_API_KEY` = your Groq key
- variable `ALLOWED_ORIGINS` = your Vercel URL, e.g. `https://docent-rouge.vercel.app`

**3. Connect GitHub to the Space.** Create a *write* token at
[huggingface.co/settings/tokens](https://huggingface.co/settings/tokens). In this GitHub repo, open
*Settings → Secrets and variables → Actions* and add:

- secret `HF_TOKEN` = that token
- variable `HF_SPACE` = `your-hf-username/docent-api`

Then go to *Actions → Sync API to Hugging Face Space → Run workflow*. After that it runs by itself
whenever the API files change on `main`. The Space takes a few minutes to build; when it's done,
`https://your-hf-username-docent-api.hf.space/api/health` returns `{"status": "ok", ...}`.

**4. Point the web app at it.** In Vercel, open *Settings → Environment Variables* and add
`NEXT_PUBLIC_API_URL` = `https://your-hf-username-docent-api.hf.space`, then redeploy. The value is
baked in at build time, so it only takes effect after a new deployment.

The Groq key belongs on the Space, not on Vercel. Never add it as a `NEXT_PUBLIC_` variable; those
are visible to anyone who opens the site.

Free Spaces go to sleep after about two days without use. The first request after that wakes it
up, which takes a minute or so; uploads fail until it's awake.

## API

| Endpoint | What it does |
|---|---|
| `POST /api/upload` | Add a document |
| `POST /api/query` | Ask a question |
| `GET /api/documents` | List loaded documents |
| `POST /api/reset` | Clear everything |
| `GET /api/health` | Check the API is running |

Interactive docs are at <http://localhost:8000/docs>.

## PROJECT STRUCTURE

```
api.py           FastAPI server used by the web app
app.py           Streamlit app
ingest.py        reading files, splitting and indexing
retriever.py     finding the most relevant passages
chat.py          building the prompt and calling Groq
web_search.py    optional web search
styles.py        Streamlit styling
next-app/        Next.js web app
```

## STATUS

Works end to end with both interfaces. Things worth improving:

- There are no automated tests yet
- Documents are kept in memory, so they're lost when the API restarts
- Everyone using a deployed API shares one document index: other visitors can query your
  uploads, and *Reset* clears them for everybody

## REFERENCES

- P. Lewis et al., "Retrieval-Augmented Generation for Knowledge-Intensive NLP Tasks", NeurIPS 2020
- N. Reimers and I. Gurevych, "Sentence-BERT: Sentence Embeddings using Siamese BERT-Networks",
  EMNLP 2019
- [FAISS](https://faiss.ai/) and the
  [all-MiniLM-L6-v2 model card](https://huggingface.co/sentence-transformers/all-MiniLM-L6-v2)

## LICENSE

MIT. See [LICENSE](LICENSE).

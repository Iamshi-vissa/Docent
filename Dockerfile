# Runs only the FastAPI backend (api.py). Built for Hugging Face Spaces,
# but works anywhere that runs a container and sets $PORT (Render, Railway...).
FROM python:3.11-slim

# Spaces run the container as uid 1000
RUN useradd -m -u 1000 user
USER user
ENV HOME=/home/user \
    PATH=/home/user/.local/bin:$PATH \
    PYTHONUNBUFFERED=1
WORKDIR $HOME/app

# CPU-only torch first, otherwise sentence-transformers pulls the CUDA build (several GB)
RUN pip install --no-cache-dir torch --index-url https://download.pytorch.org/whl/cpu
COPY --chown=user requirements-api.txt .
RUN pip install --no-cache-dir -r requirements-api.txt

# Bake the embedding model into the image so the first upload doesn't have to download it
RUN python -c "from sentence_transformers import SentenceTransformer; SentenceTransformer('all-MiniLM-L6-v2')"

COPY --chown=user api.py ingest.py retriever.py chat.py web_search.py ./

EXPOSE 7860
CMD ["sh", "-c", "uvicorn api:app --host 0.0.0.0 --port ${PORT:-7860}"]

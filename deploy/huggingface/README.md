---
title: Docent API
emoji: 📚
colorFrom: yellow
colorTo: red
sdk: docker
app_port: 7860
pinned: false
---

# Docent API

Backend for [Docent](https://github.com/Iamshi-vissa/Docent): the FastAPI server that reads
uploaded documents, indexes them and answers questions with Groq.

This Space is synced from the GitHub repo, so make changes there rather than here.

Settings (Space → Settings → Variables and secrets):

- `GROQ_API_KEY` (secret, required)
- `ALLOWED_ORIGINS` (variable): the frontend URL, e.g. `https://docent-rouge.vercel.app`
- `GROQ_MODEL` (variable, optional)

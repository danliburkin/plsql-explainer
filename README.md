# PL/SQL Explainer

A web tool that takes legacy PL/SQL code and explains it in plain English — written for someone with no programming background.

Built for the real problem: large enterprise codebases full of undocumented PL/SQL that nobody fully understands anymore.

![Python](https://img.shields.io/badge/Python-3.10+-blue?style=flat-square)
![Gemini](https://img.shields.io/badge/LLM-Gemini%201.5%20Flash-green?style=flat-square)
![Flask](https://img.shields.io/badge/Backend-Flask-lightgrey?style=flat-square)

---

## What it does

Paste any PL/SQL procedure, package, or function. Get back a clear, structured explanation in plain English — what it does, step by step, and what changes in the database.

**Two modes:**

| Mode | Use when |
|------|----------|
| **Explain** | You just want to understand what the code does |
| **+ Schema** | You have table definitions / ERD — the explanation will use real business meaning from your data model |

**Input options:** paste directly or drag & drop a `.sql` file.

---

## Demo

See [`examples/sample_input.sql`](examples/sample_input.sql) and [`examples/sample_output.md`](examples/sample_output.md) for a real example using a credit risk exposure package.

---

## Setup

**1. Clone**
```bash
git clone https://github.com/danliburkin/plsql-explainer.git
cd plsql-explainer
```

**2. Install dependencies**
```bash
pip install -r requirements.txt
```

**3. Get a Gemini API key**

Free tier at [aistudio.google.com](https://aistudio.google.com). No credit card needed.

**4. Configure**
```bash
cp .env.example .env
# Edit .env and paste your key
```

**5. Run**
```bash
python app.py
```

Open [http://localhost:5000](http://localhost:5000)

---

## Project structure

```
plsql-explainer/
├── app.py                  # Flask backend + Gemini prompts
├── templates/
│   └── index.html          # Single-page UI
├── examples/
│   ├── sample_input.sql    # Example PL/SQL (credit risk package)
│   └── sample_output.md    # Example explanation output
├── requirements.txt
├── .env.example
└── .gitignore
```

---

## Background

This tool was extracted from a production workflow where LLMs were used to reverse-engineer and refactor 2,700+ lines of undocumented legacy PL/SQL — cutting estimated effort from 2 weeks to 4 days.

---

## License

MIT

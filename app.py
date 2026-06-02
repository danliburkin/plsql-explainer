import os
import anthropic
from flask import Flask, request, jsonify, render_template
from dotenv import load_dotenv

load_dotenv()

app = Flask(__name__)
client = anthropic.Anthropic(api_key=os.environ["ANTHROPIC_API_KEY"])
MODEL = "claude-haiku-4-5-20251001"

EXPLAIN_PROMPT = """
You are explaining PL/SQL code to a 15-year-old with no programming background.
Use simple, everyday language. No jargon. If you must use a technical term, explain it immediately.
Break your explanation into short paragraphs. Use analogies where helpful.

Structure your response as:
1. **What this code does** (1-2 sentences, the simplest possible summary)
2. **Step by step** (walk through what happens, in order)
3. **The end result** (what does the database look like after this runs?)

PL/SQL Code:
{code}
"""

CONTEXT_PROMPT = """
You are explaining PL/SQL code to a 15-year-old with no programming background.
Use simple, everyday language. No jargon. If you must use a technical term, explain it immediately.
Break your explanation into short paragraphs. Use analogies where helpful.

You have been given the database schema (table definitions and relationships) to help you understand 
what the data means in business terms. Use this context to make the explanation more meaningful.

Structure your response as:
1. **What this code does** (1-2 sentences, the simplest possible summary)
2. **The data it works with** (briefly explain the relevant tables/fields in plain English)
3. **Step by step** (walk through what happens, in order, using real business meaning)
4. **The end result** (what changes in the database? what does the business gain?)

Database Schema / ERD:
{schema}

PL/SQL Code:
{code}
"""

@app.route("/")
def index():
    return render_template("index.html")

@app.route("/explain", methods=["POST"])
def explain():
    data = request.get_json()
    code = data.get("code", "").strip()
    schema = data.get("schema", "").strip()
    mode = data.get("mode", "explain")

    if not code:
        return jsonify({"error": "No PL/SQL code provided."}), 400

    if mode == "context" and not schema:
        return jsonify({"error": "Context mode requires schema/ERD input."}), 400

    if mode == "context":
        prompt = CONTEXT_PROMPT.format(code=code, schema=schema)
    else:
        prompt = EXPLAIN_PROMPT.format(code=code)

    try:
        response = client.messages.create(
            model=MODEL,
            max_tokens=4096,
            messages=[{"role": "user", "content": prompt}],
        )
        return jsonify({"result": response.content[0].text})
    except Exception as e:
        return jsonify({"error": str(e)}), 500

if __name__ == "__main__":
    app.run(debug=True, port=5000)

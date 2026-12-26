import json, sqlite3
from flask import Flask, request
from flask_cors import CORS

app = Flask(__name__)
CORS(app)

def db():
    con = sqlite3.connect("relief.db")
    con.execute("create table if not exists records(id text primary key, type text, data text)")
    return con

@app.post("/records")
def add():
    r = request.get_json()
    con = db()
    with con:
        con.execute("insert or ignore into records values(?,?,?)", (r["id"], r["type"], json.dumps(r["data"])))
    con.close()
    return {"ok": True}

FAQ = {"shelter": "Sample: Government High School Johi, 1.8 km east.",
       "cnic": "A village elder or field officer can vouch for your household.",
       "priority": "Priority uses vulnerability, damage, family size and zone risk."}

@app.post("/chat")
def chat():
    q = request.get_json().get("q", "").lower()
    hit = next((a for k, a in FAQ.items() if k in q), None)
    return {"answer": hit or "I do not know. Please talk to a person. In an emergency use SOS."}

if __name__ == "__main__":
    app.run(host="0.0.0.0", port=5000)

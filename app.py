from flask import Flask, jsonify

app = Flask(__name__)


@app.get("/")
def homepage():
    return jsonify({"message": "GreenGrid Energy API"})


@app.get("/health")
def health():
    return jsonify({"status": "healthy"})


@app.get("/api/facilities")
def facilities():
    return jsonify([
        {"id": 1, "name": "Solar Farm Alpha"},
        {"id": 2, "name": "Wind Farm Beta"},
        {"id": 3, "name": "Hydro Station Gamma"},
    ])


@app.get("/version")
def version():
    return jsonify({"version": "1.0.0"})


if __name__ == "__main__":
    app.run(host="0.0.0.0", port=5000)

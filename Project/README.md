# BreachWatch AI — Incident Triage and Breach Reporting

BreachWatch AI helps a security operations desk triage open incidents and meet its breach-reporting deadlines. It:

- cleans five raw incident extracts
- trains three models: harm probability, containment effort and attack type
- indexes the company's procedure PDFs for search
- works out every running reporting clock
- runs a five-agent assessment that stops for the Data Protection Officer (DPO) before anything is filed
- serves all of this through a REST API and a Streamlit dashboard

The project must pass all 50 tests in `tests.py`. **Nobody edits `tests.py` or `config/config.py`.**

---

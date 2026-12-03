FROM python:3.11-slim

RUN apt-get update && apt-get install -y --no-install-recommends git && rm -rf /var/lib/apt/lists/*

WORKDIR /app
RUN git clone https://github.com/CEOHaak/Haak_Anvil.git /app/haak_anvil
RUN pip install --no-cache-dir -e "/app/haak_anvil[docx]" fastapi uvicorn

COPY app.py /app/app.py
EXPOSE 8000

CMD ["uvicorn", "app:app", "--host", "0.0.0.0", "--port", "8000"]
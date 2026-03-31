FROM python:3.12-slim

WORKDIR /app
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt
COPY . .

RUN useradd -r ctf
USER ctf

EXPOSE 3000
CMD ["python", "app.py"]

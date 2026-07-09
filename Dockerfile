FROM python:3.12-slim-bookworm
WORKDIR /app
# ffmpeg is required by utils.py's HLS snippet extraction, which shells out
# to the system `ffmpeg` binary directly (separate from moviepy's bundled
# imageio-ffmpeg, which only covers regular file trims).
RUN apt-get update && apt-get install -y --no-install-recommends ffmpeg \
    && rm -rf /var/lib/apt/lists/*
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt
COPY . .
EXPOSE 8501
CMD ["streamlit", "run", "app.py", "--server.address=0.0.0.0", "--server.headless=true"]

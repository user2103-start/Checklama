FROM ubuntu:24.04

ENV DEBIAN_FRONTEND=noninteractive
ENV TZ=Etc/UTC

RUN apt-get update \
    && apt-get install -y --no-install-recommends curl ca-certificates python3 tzdata \
    && rm -rf /var/lib/apt/lists/*

# 1. Install Blood
RUN curl -fsSLO https://github.com/anomalyco/blood/raw/HEAD/tools/install/install.sh \
    && sh install.sh
ENV PATH="/root/.blood/bin:${PATH}"

# 2. Install Ollama
RUN curl -fsSL https://ollama.com/install.sh | sh

WORKDIR /app
COPY . .

# 3. Blood packages install karo
RUN blood pkg add http && blood pkg lock

# 4. Dummy HTTP server (Render port bind ke liye) + Ollama + Model pull + Bot
CMD ["sh", "-c", "python3 -m http.server ${PORT:-10000} & ollama serve & sleep 5 && ollama pull llama3.2:1b && blood run"]

FROM ollama/ollama:latest AS ollama_src
FROM ubuntu:24.04

ENV DEBIAN_FRONTEND=noninteractive
ENV TZ=Etc/UTC
ENV PATH="/root/.blood/bin:/usr/local/bin:${PATH}"

RUN apt-get update \
    && apt-get install -y --no-install-recommends curl ca-certificates python3 \
    && rm -rf /var/lib/apt/lists/*

# 1. Install Blood
RUN curl -fsSLO https://github.com/anomalyco/blood/raw/HEAD/tools/install/install.sh \
    && sh install.sh

# 2. Copy Ollama binary from official image (no install.sh)
COPY --from=ollama_src /bin/ollama /usr/local/bin/ollama

WORKDIR /app
COPY . .

# 3. Blood packages
RUN blood pkg add http && blood pkg lock

CMD ["sh", "-c", "python3 -m http.server ${PORT:-10000} & ollama serve & sleep 5 && ollama pull llama3.2:1b && blood run"]

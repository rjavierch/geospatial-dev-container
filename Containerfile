FROM nvcr.io/nvidia/rapidsai/notebooks:26.06-cuda13-py3.14

USER root

# Install system dependencies
RUN apt-get update && apt-get install -y --no-install-recommends \
    bash-completion \
    which \
    tree \
    vim \
    nano \
    curl \
    less \
    jq \
    ripgrep \
    fd-find \
    procps \
    && ln -s /usr/bin/fdfind /usr/local/bin/fd \
    && rm -rf /var/lib/apt/lists/*

# Install conda environment
COPY environment.yml /tmp/environment.yml
RUN CONDA_OVERRIDE_CUDA="13.0" mamba env update -n base -f /tmp/environment.yml -y && \
    mamba clean --all -y && \
    rm /tmp/environment.yml

ENV SHELL=/bin/bash

RUN mkdir -p /home/rapids/.local/share /home/rapids/.local/state /home/rapids/.config /home/rapids/.claude && \
    chown -R rapids:conda /home/rapids/.local /home/rapids/.config /home/rapids/.claude

USER rapids

# Install opencode
RUN ARCH=$(uname -m | sed 's/x86_64/x64/;s/aarch64/arm64/') && \
    curl -fsSL "https://github.com/anomalyco/opencode/releases/latest/download/opencode-linux-${ARCH}.tar.gz" \
        -o /tmp/opencode.tar.gz && \
    tar -xz -C /tmp -f /tmp/opencode.tar.gz && \
    mv /tmp/opencode /usr/local/bin/opencode && \
    chmod +x /usr/local/bin/opencode && \
    rm /tmp/opencode.tar.gz

RUN curl -fsSL https://claude.ai/install.sh | bash
ENV PATH="/home/rapids/.local/bin:${PATH}"

WORKDIR /home/rapids

EXPOSE 8888 8787 8786 8501

HEALTHCHECK --interval=30s --timeout=5s --retries=3 \
  CMD curl -f http://localhost:8888/api || exit 1

CMD ["jupyter-lab", \
     "--ip=0.0.0.0", \
     "--port=8888", \
     "--no-browser", \
     "--notebook-dir=/home/rapids", \
     "--ServerApp.token=", \
     "--ServerApp.password="]
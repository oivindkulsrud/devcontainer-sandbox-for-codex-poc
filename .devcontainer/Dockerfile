FROM mcr.microsoft.com/devcontainers/javascript-node:1-20-bullseye

# Install additional tools
RUN apt-get update && export DEBIAN_FRONTEND=noninteractive \
    && apt-get -y install --no-install-recommends \
        python3-pip \
        curl \
        git \
        make \
    && apt-get clean -y && rm -rf /var/lib/apt/lists/*

# Install OpenAI Codex globally
RUN npm install -g @openai/codex nodemon

# Install pip and upgrade (for optional Python tools)
RUN pip3 install --upgrade pip setuptools

# Set up Node environment
ENV NODE_ENV=development

WORKDIR /workspace

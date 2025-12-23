FROM node:18

WORKDIR /app

# Copy dependency files first
COPY package.json package-lock.json* ./

# Install dependencies
RUN npm ci --silent --legacy-peer-deps || npm install --no-audit --no-fund --legacy-peer-deps

# Copy source
COPY . .

# 🔒 Prevent compiler downloads
ENV HARDHAT_SKIP_COMPILERS_DOWNLOAD=true

# ✅ Compile at build time (internet allowed here)
RUN npx hardhat compile

# Run tests at container runtime (offline safe)
CMD ["npx", "hardhat", "test", "--no-compile"]

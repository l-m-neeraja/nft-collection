# Use a stable Node.js image
FROM node:18-alpine

# Set working directory
WORKDIR /app

# Copy dependency files first (better layer caching)
COPY package.json package-lock.json* ./

# Install dependencies
RUN npm install

# Copy rest of the project
COPY . .

# Compile smart contracts
RUN npx hardhat compile

# Default command: run test suite
CMD ["npx", "hardhat", "test"]

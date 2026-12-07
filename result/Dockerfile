# Base image: official Node.js, slim variant (Debian without extra packages)
FROM node:26-slim
RUN apt-get update \
 && apt-get upgrade -y --no-install-recommends \
 && rm -rf /var/lib/apt/lists/*

# Working directory inside the container
WORKDIR /app

# Dependencies first: this layer is rebuilt only when package.json changes
COPY package*.json .
RUN npm ci \
&& npm cache clean --force \
&& rm -rf /usr/local/lib/node_modules/npm /usr/local/bin/npm /usr/local/bin/npx
USER 1000
# Application code
COPY . .

# vote listens on port 4000 (hardcoded in app.py)
EXPOSE 4000

# Production server instead of Flask's built-in one
CMD [ "node", "server.js" ]
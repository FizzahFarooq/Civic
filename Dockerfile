FROM node:20-alpine
WORKDIR /app
COPY CivicAI/package*.json ./
RUN npm install --omit=dev
COPY CivicAI/ .
EXPOSE 3000
CMD ["node", "server/index.js"]

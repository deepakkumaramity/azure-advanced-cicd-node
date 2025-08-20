# Node runtime
FROM node:20-alpine AS base
WORKDIR /app
COPY app/package*.json ./app/
RUN npm ci --prefix app
COPY app ./app
EXPOSE 3000
CMD ["npm", "--prefix", "app", "start"]

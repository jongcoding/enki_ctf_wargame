FROM node:20-alpine

WORKDIR /app
COPY package.json .
RUN npm install --production
COPY . .

RUN addgroup -S ctf && adduser -S ctf -G ctf
USER ctf

EXPOSE 3000
CMD ["node", "app.js"]

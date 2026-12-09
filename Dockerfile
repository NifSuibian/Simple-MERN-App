FROM node:20-alpine AS backend
WORKDIR /app
COPY package*.json ./
RUN npm install --omit=dev
COPY app.js ./
COPY db ./db
COPY models ./models
COPY routes ./routes
COPY controllers ./controllers
EXPOSE 3000
CMD ["node", "app.js"]

FROM node:20-alpine AS frontend-build
WORKDIR /app
COPY client/package*.json ./
RUN npm install
COPY client/ ./
RUN grep -rl "http://localhost:3000" src/ | xargs sed -i 's|http://localhost:3000||g'
RUN npm run build

FROM nginx:alpine AS frontend
COPY --from=frontend-build /app/dist /usr/share/nginx/html
RUN printf 'server {\n  listen 80;\n  location / {\n    root /usr/share/nginx/html;\n    index index.html;\n    try_files $uri $uri/ /index.html;\n  }\n  location /api/ {\n    proxy_pass http://mern-backend:3000;\n    proxy_set_header Host $host;\n    proxy_set_header X-Real-IP $remote_addr;\n  }\n}\n' > /etc/nginx/conf.d/default.conf
EXPOSE 80
CMD ["nginx", "-g", "daemon off;"]

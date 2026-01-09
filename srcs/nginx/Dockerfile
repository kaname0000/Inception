FROM debian:bullseye

RUN apt-get update && apt-get install -y nginx openssl \
    && rm -rf /var/lib/apt/lists/*
RUN mkdir -p /etc/nginx/certs
RUN openssl req -x509 -nodes \
  -out /etc/nginx/certs/cert.pem \
  -keyout /etc/nginx/certs/privkey.pem \
  -subj "/C=FR/ST=Paris/L=Paris/O=42/OU=42/CN=${DOMAIN}/UID=okaname"

COPY nginx.conf /etc/nginx/nginx.conf

EXPOSE 443

CMD ["nginx", "-g", "daemon off;"]

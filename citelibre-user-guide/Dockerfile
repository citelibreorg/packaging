# CiteLibre user guide: static pages, no build step. Runs without root on the port 8080.
# docker build -t citelibre/user-guide:1.0.0-SNAPSHOT citelibre-user-guide
FROM nginxinc/nginx-unprivileged:1.27-alpine
COPY nginx.conf /etc/nginx/conf.d/default.conf
COPY site/ /usr/share/nginx/html/

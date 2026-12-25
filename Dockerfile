FROM php:8.3-apache

# 1. Instala dependências básicas (curl) e o socat do backports (versão 1.8.0+)
RUN apt-get update \
    && apt-get install -y curl \
    && echo "deb http://deb.debian.org/debian bookworm-backports main" > /etc/apt/sources.list.d/backports.list \
    && apt-get update \
    && apt-get install -y -t bookworm-backports socat \
    && rm -rf /var/lib/apt/lists/*

# 2. Instala o Tailscale (script oficial)
RUN curl -fsSL https://tailscale.com/install.sh | sh

# 3. Copia o script de inicialização
COPY tailscale_start.sh /usr/local/bin/tailscale_start.sh
RUN chmod +x /usr/local/bin/tailscale_start.sh

# 4. Extensões do PHP
RUN docker-php-ext-install pdo pdo_mysql

# 5. Copia o projeto
COPY src/ /var/www/html/
WORKDIR /var/www/html

EXPOSE 80

# 6. Inicia Tailscale + socat em background e Apache em foreground
CMD ["/bin/sh", "-c", "/usr/local/bin/tailscale_start.sh & exec apache2-foreground"]
FROM php:8.3-apache

# Habilita o repositório backports e instala o socat atualizado (1.8.0+)
RUN echo "deb http://deb.debian.org/debian bookworm-backports main" > /etc/apt/sources.list.d/backports.list \
    && apt-get update \
    && apt-get install -y -t bookworm-backports socat \
    && rm -rf /var/lib/apt/lists/*

# Copia o script de inicialização
COPY tailscale_start.sh /usr/local/bin/tailscale_start.sh
RUN chmod +x /usr/local/bin/tailscale_start.sh

# Extensões do PHP
RUN docker-php-ext-install pdo pdo_mysql

# Copia o projeto
COPY src/ /var/www/html/
WORKDIR /var/www/html

# Expõe a porta HTTP do Apache
EXPOSE 80

# Inicia o Tailscale + socat em background e o Apache em foreground
CMD ["/bin/sh", "-c", "/usr/local/bin/tailscale_start.sh & exec apache2-foreground"]
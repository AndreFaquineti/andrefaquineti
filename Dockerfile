FROM php:8.3-apache

# Instala Tailscale (o socat não é mais necessário)
RUN curl -fsSL https://tailscale.com/install.sh | sh

# Copia o script de inicialização
COPY tailscale_start.sh /usr/local/bin/tailscale_start.sh
RUN chmod +x /usr/local/bin/tailscale_start.sh

# Extensões do PHP
RUN docker-php-ext-install pdo pdo_mysql

# Copia o projeto
COPY src/ /var/www/html/
WORKDIR /var/www/html

EXPOSE 80

# Inicia o Tailscale (background) + Apache (foreground)
CMD ["/bin/sh", "-c", "/usr/local/bin/tailscale_start.sh & exec apache2-foreground"]
FROM alpine:latest

RUN apk update && apk add --no-cache \
    openssh-server \
    openssh-client \
    bash \
    sudo \
    shadow \
    nano \
    vim \
    curl \
    wget \
    git \
    htop \
    tree \
    iputils \
    net-tools

RUN adduser -D -s /bin/bash devuser && \
    echo "devuser:devpass" | chpasswd && \
    echo "root:rootpass"   | chpasswd && \
    addgroup devuser wheel && \
    echo "devuser ALL=(ALL) NOPASSWD: ALL" >> /etc/sudoers

RUN ssh-keygen -A && \
    sed -i 's/^#\?PermitRootLogin.*/PermitRootLogin yes/'          /etc/ssh/sshd_config && \
    sed -i 's/^#\?PasswordAuthentication.*/PasswordAuthentication yes/' /etc/ssh/sshd_config && \
    sed -i 's/^#\?PermitEmptyPasswords.*/PermitEmptyPasswords no/' /etc/ssh/sshd_config

RUN mkdir -p /home/devuser/workspace && \
    chown -R devuser:devuser /home/devuser

WORKDIR /home/devuser/workspace

EXPOSE 22 8080 3165

CMD ["/usr/sbin/sshd", "-D", "-e"]
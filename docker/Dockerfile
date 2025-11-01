FROM centos:7

# CentOS 7 is EOL, so we need to use vault.centos.org archived repos
RUN cd /etc/yum.repos.d/ && \
    sed -i 's/mirrorlist/#mirrorlist/g' /etc/yum.repos.d/CentOS-* && \
    sed -i 's|#baseurl=http://mirror.centos.org|baseurl=http://vault.centos.org|g' /etc/yum.repos.d/CentOS-*

# Update repositories and install essential packages
RUN yum update -y && \
    yum install -y \
    logrotate \
    cronie \
    vim \
    less \
    which \
    sudo \
    && yum clean all

# Create a user for development (optional, good practice)
RUN useradd -m -s /bin/bash developer && \
    echo "developer ALL=(ALL) NOPASSWD:ALL" >> /etc/sudoers

# Create directories for log rotation demos
RUN mkdir -p /var/log/demo /var/log/demo/archive

# Set working directory
WORKDIR /workspace

# Keep container running
CMD ["/bin/bash"]

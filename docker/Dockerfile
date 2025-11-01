FROM centos:7

# CentOS 7 is EOL, so we need to use vault.centos.org archived repos
RUN cd /etc/yum.repos.d/ && \
    sed -i 's/mirrorlist/#mirrorlist/g' /etc/yum.repos.d/CentOS-* && \
    sed -i 's|#baseurl=http://mirror.centos.org|baseurl=http://vault.centos.org|g' /etc/yum.repos.d/CentOS-*

# Install EPEL for additional packages like libfaketime
RUN yum install -y epel-release && \
    sed -i 's/mirrorlist/#mirrorlist/g' /etc/yum.repos.d/epel.repo && \
    sed -i 's|#baseurl=http://download.fedoraproject.org/pub|baseurl=http://archives.fedoraproject.org/pub/archive|g' /etc/yum.repos.d/epel.repo

# Update repositories and install essential packages
RUN yum update -y && \
    yum install -y \
    logrotate \
    vim \
    less \
    which \
    sudo \
    libfaketime \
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

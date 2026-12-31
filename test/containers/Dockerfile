ARG PROFILE=fedora
ARG FEDORA=registry.fedoraproject.org/fedora:44@sha256:ec3e1c1d904bd7493182ad0467cc017c1108a4c97f254c3cd8a88eeff9526057
ARG OMARCHY=omarchy-container:local

FROM ${FEDORA} AS tools
ADD --checksum=sha256:bba408ec5f668e4a50d9819c558374a4dd6bd6939ce33cd82e2de23b9d6b38a7 \
    https://github.com/jdx/ruby/releases/download/4.1.0-2/ruby-4.1.0.x86_64_linux.tar.gz /ruby.tar.gz
ADD --checksum=sha256:b98d9f3b398399417924a8f999b36a3bad6f970d0758897f7299abf437e18f84 \
    https://github.com/twpayne/chezmoi/releases/download/v2.75.0/chezmoi_2.75.0_linux_amd64.tar.gz /chezmoi.tar.gz
RUN mkdir /tools && tar -C /tools --strip-components=1 -xzf /ruby.tar.gz \
    && tar -C /tools/bin -xzf /chezmoi.tar.gz chezmoi

FROM ${FEDORA} AS fedora
RUN dnf -y install git-core zsh dconf dbus-daemon && dnf clean all \
    && useradd --create-home tester

FROM ${OMARCHY} AS omarchy

FROM ${PROFILE}
COPY --from=tools /tools /opt/tools
ENV HOME=/home/tester PATH=/opt/tools/bin:$PATH
USER tester
WORKDIR /home/tester

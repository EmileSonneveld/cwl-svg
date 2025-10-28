# docker build -t cwl-svg .
# docker run -it --rm --network host cwl-svg
# Unsafe and deprecated, just to make the example run
FROM python:2

ENV DEBIAN_FRONTEND=noninteractive

RUN sed -i -e 's|deb.debian.org/debian|archive.debian.org/debian|g' \
           -e 's|security.debian.org/debian-security|archive.debian.org/debian-security|g' \
           /etc/apt/sources.list && \
    printf 'Acquire::Check-Valid-Until "0";\nAcquire::AllowInsecureRepositories "true";\n' \
      > /etc/apt/apt.conf.d/99no-check-valid

RUN apt-get -o Acquire::Check-Valid-Until=false update && \
    apt-get install -y --no-install-recommends curl ca-certificates gnupg

# Avoid the sleep that got added to old dependencies.
RUN curl -fsSL https://deb.nodesource.com/setup_14.x \
 | grep -v '^[[:space:]]*sleep[[:space:]][0-9]\+' \
 | bash - \
 && apt-get install -y --no-install-recommends nodejs

RUN mkdir -p /opt && \
    cd /opt && \
    git clone https://github.com/rabix/cwl-svg && \
    cd cwl-svg && \
    npm install

WORKDIR /opt/cwl-svg
ENTRYPOINT [ "npm", "start" ]
# To create an image for specific versions of Ruby and ActiveRecord, run e.g.:

# docker build -t udi278 --build-arg ruby_version=2.7.8 --build-arg activerecord_version=5.2 .
# docker run --name udc278 -dit udi278
# docker exec -it udc278 bash
# docker stop udc278 && docker remove udc278

ARG ruby_version=3.3.14
ARG activerecord_version=7.1
ARG bundler_version=4.0.9
ARG debian_version=trixie

FROM ruby:${ruby_version}-${debian_version}

ARG ruby_version
ARG activerecord_version
ARG bundler_version
ARG debian_version

ENV WORKDIR=/app
WORKDIR ${WORKDIR}

# The official images for Ruby <= 3.0 exist only on bullseye, which is past LTS.
# Debian keeps its packages on archive.debian.org.
RUN if [ "${debian_version}" = "bullseye" ]; then \
    sed -i -E 's#http://(deb|security)\.debian\.org/#http://archive.debian.org/#' /etc/apt/sources.list; \
  fi

RUN apt update && \
  apt upgrade -qy && \
  apt install -qy default-mysql-client postgresql-client freetds-dev less vim && \
  rm -rf /var/lib/apt/lists/*

ENV BUNDLE_GEMFILE="${WORKDIR}/gemfiles/activerecord_${activerecord_version}.gemfile"

# Use this version of Bundler, not the one in the lockfile's BUNDLED WITH.
ENV BUNDLER_VERSION="${bundler_version}"
RUN gem install -v ${bundler_version} bundler
ADD . ${WORKDIR}
RUN bundle install

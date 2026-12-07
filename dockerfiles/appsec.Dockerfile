#####################
# BUILD ARGS
#########

ARG BASE=akamai/base

#####################
# BUILDER
#########

FROM node:24-alpine3.24 AS builder

RUN apk add --no-cache git \
  # install cli-appsec from git
  # (akamai install does not add the --production flag, which increases
  # the footprint of the package since devDependencies are installed)
  && git clone --depth 1 https://github.com/akamai/cli-appsec.git \
  && cd cli-appsec \
  # Update npm dependencies to fix vulnerabilities
  && npm pkg set dependencies.figlet="^1.11.3" dependencies.cross-spawn="^7.1.0" \
    overrides.cross-spawn="^7.1.0" overrides.form-data="^4.0.6" overrides.axios="^1.13.2" \
    overrides.flatted="^3.4.2" overrides.uuid="^11.1.1" \
  && npm install --production \
  # git dir not needed, drops a few hundred KB (just a few hundred, thanks to shallow clone)
  && rm -rf /cli/.akamai-cli/src/cli-appsec/.git

#####################
# FINAL
#########

FROM $BASE

RUN apk add --no-cache nodejs \
  && mkdir -p /cli/.akamai-cli/src

COPY --from=builder /cli-appsec /cli/.akamai-cli/src/cli-appsec

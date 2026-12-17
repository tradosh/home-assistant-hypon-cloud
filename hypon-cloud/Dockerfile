# Supervisor 2026.04+ no longer supplies BUILD_FROM, so name the base image here.
# The Home Assistant base image is multi-platform, so this covers every arch.
FROM ghcr.io/home-assistant/base:latest

RUN apk add --no-cache mosquitto-clients

# Copy data for add-on
COPY run.sh /
COPY scripts/ /scripts/

RUN chmod a+x /run.sh

CMD [ "/run.sh" ]
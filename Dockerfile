FROM python:3.12-slim

RUN apt-get update && apt-get install -y \
    git curl bash nano openssh-client ca-certificates docker.io \
    && rm -rf /var/lib/apt/lists/*

RUN useradd -m -s /bin/bash hermes

USER hermes
WORKDIR /home/hermes

RUN pip install --user 'hermes-agent[acp]'

ENV PATH="/home/hermes/.local/bin:${PATH}"

USER root
COPY docker-entrypoint.sh /usr/local/bin/hermes-entrypoint
COPY hermes-wrapper.sh /usr/local/bin/hermes-wrapper
RUN chmod +x /usr/local/bin/hermes-entrypoint /usr/local/bin/hermes-wrapper \
    && mv /home/hermes/.local/bin/hermes /home/hermes/.local/bin/hermes-real \
    && cp /usr/local/bin/hermes-wrapper /home/hermes/.local/bin/hermes \
    && chown hermes:hermes /home/hermes/.local/bin/hermes /home/hermes/.local/bin/hermes-real

WORKDIR /workspace

ENTRYPOINT ["hermes-entrypoint"]
CMD ["bash", "-lc", "hermes dashboard --host 0.0.0.0 --port 8787 --insecure"]

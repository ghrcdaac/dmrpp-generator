FROM opendap/besd:3.22.1-45.54-el9 AS base
HEALTHCHECK NONE

RUN yum -y update && \
    yum -y upgrade

RUN yum install -y nano && \
    yum install -y wget && \
    yum install -y gcc

ARG UV_VERSION='0.13.7'
ARG HOME='/home/worker'
WORKDIR ${HOME}

ADD https://astral.sh/uv/${UV_VERSION}/install.sh /uv-installer.sh
RUN sh /uv-installer.sh && rm /uv-installer.sh
ENV PATH="${HOME}/.local/bin/:$PATH"

ARG BUILD=${HOME}/build
WORKDIR ${BUILD}

COPY pyproject.toml uv.lock ./
COPY ./src ./src
COPY ./tests ./tests
COPY site.conf /etc/bes/
COPY bes.conf /etc/bes/
COPY README.md .

RUN uv sync --all-groups
ENV PATH="${BUILD}/.venv/bin:$PATH"

RUN uv run pytest --cov=src --cov-report=lcov:coverage/lcov.info
CMD ["python", "./src/generate_dmrpp.py"]
ENTRYPOINT []
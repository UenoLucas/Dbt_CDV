FROM python:3.10-slim-bookworm

WORKDIR /app

RUN apt-get update \
    && apt-get install -y --no-install-recommends git \
    && rm -rf /var/lib/apt/lists/*

COPY requirements.txt ./
RUN python -m pip install --no-cache-dir -r requirements.txt

ENV DBT_TARGET_PATH=/tmp/dbt-target

ENTRYPOINT ["dbt"]
CMD ["debug", "--profiles-dir", "."]

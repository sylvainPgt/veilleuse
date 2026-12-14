FROM python:3.12-slim
WORKDIR /srv
ENV PYTHONDONTWRITEBYTECODE=1 PYTHONUNBUFFERED=1
COPY requirements.txt requirements.lock.txt ./
RUN pip install --no-cache-dir -r requirements.txt -c requirements.lock.txt
COPY app ./app
RUN groupadd --system --gid 10001 veilleuse \
    && useradd --system --uid 10001 --gid veilleuse --create-home veilleuse \
    && install -d -o veilleuse -g veilleuse /srv/data
USER veilleuse
EXPOSE 8000
HEALTHCHECK --interval=30s --timeout=3s CMD python -c "import urllib.request,sys; sys.exit(0 if urllib.request.urlopen('http://127.0.0.1:8000/api/health').status==200 else 1)"
# --no-access-log : l'identifiant secret des soirées apparaît dans les URL WebSocket,
# il ne doit pas finir dans les journaux. --ws-max-size borne les messages entrants.
CMD ["uvicorn", "app.main:app", "--host", "0.0.0.0", "--port", "8000", "--proxy-headers", "--forwarded-allow-ips=*", "--no-access-log", "--ws-max-size", "262144"]

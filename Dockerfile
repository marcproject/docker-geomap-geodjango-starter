# Base OSGeo fija para estabilidad de GDAL
FROM ghcr.io/osgeo/gdal:ubuntu-small-3.8.4

# Instalación de dependencias: netcat para el start.sh y libpq para Postgres
RUN apt-get update && apt-get install -y \
    libpq-dev \
    wget \
    netcat-openbsd \
    && rm -rf /var/lib/apt/lists/*

# Instalación de Miniforge (Conda)
RUN wget https://github.com/conda-forge/miniforge/releases/latest/download/Miniforge3-Linux-x86_64.sh -O /tmp/miniforge.sh \
    && bash /tmp/miniforge.sh -b -p /opt/conda \
    && rm /tmp/miniforge.sh
ENV PATH=/opt/conda/bin:$PATH

WORKDIR /app

# Entorno Conda
COPY environment.yml /app/
RUN conda env create -f environment.yml

# Instalamos django-environ y cors-headers
RUN /opt/conda/envs/geodjango-sismos/bin/pip install --no-cache-dir \
    django-environ==0.11.2 \
    django-cors-headers==4.3.1

# Limpieza
RUN conda clean -afy

# Copia de archivos del proyecto
COPY . /app

ENV DJANGO_SETTINGS_MODULE=geomap.settings
ENV PYTHONUNBUFFERED=1

EXPOSE 8000

CMD ["bash", "/app/start.sh"]
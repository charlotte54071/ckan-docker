###############################################################################
# Build stage
###############################################################################
ARG CKAN_VERSION_BUILD_STAGE=2.11.0
ARG CKAN_VERSION_BUILD_SPATIAL=2.11.0
ARG CKAN_VERSION_RUNTIME_STAGE=2.11.0

FROM ckan/ckan-base:${CKAN_VERSION_BUILD_STAGE} as extbuild

USER root

# Install curl
RUN apt-get update && apt-get install -y --no-install-recommends curl

# ckanext-hierarchy ###########################################################
ARG CKANEXT_HIERARCHY_VERSION="abb4e2d"
ENV CKANEXT_HIERARCHY_VERSION=${CKANEXT_HIERARCHY_VERSION}

RUN set -ex && \
    mkdir -p /wheels && \
    pip install -r https://raw.githubusercontent.com/ckan/ckanext-hierarchy/${CKANEXT_HIERARCHY_VERSION}/dev-requirements.txt

RUN set -ex && \
  pip wheel --wheel-dir=/wheels -r https://raw.githubusercontent.com/ckan/ckanext-hierarchy/${CKANEXT_HIERARCHY_VERSION}/requirements.txt && \
  pip wheel --wheel-dir=/wheels git+https://github.com/ckan/ckanext-hierarchy.git@${CKANEXT_HIERARCHY_VERSION}#egg=ckanext-hierarchy && \
  curl -o /wheels/ckanext-hierarchy.txt https://raw.githubusercontent.com/ckan/ckanext-hierarchy/${CKANEXT_HIERARCHY_VERSION}/requirements.txt && \
  ls -lah /wheels

  # ckanext-envvars
ENV ENVVARS_GIT_URL=https://github.com/ckan/ckanext-envvars/
ENV ENVVARS_GIT_BRANCH=v0.0.6

RUN set -ex && \
  pip3 wheel --wheel-dir=/wheels git+${ENVVARS_GIT_URL}@${ENVVARS_GIT_BRANCH}#egg=ckanext-envvars

# ckanext-scheming ############################################################
ARG CKANEXT_SCHEMING_VERSION="27035f4"
ENV CKANEXT_SCHEMING_VERSION=${CKANEXT_SCHEMING_VERSION}

RUN set -ex && \
  pip wheel --wheel-dir=/wheels git+https://github.com/ckan/ckanext-scheming.git@${CKANEXT_SCHEMING_VERSION}#egg=ckanext-scheming

# ckanext-geoview #############################################################
ARG CKANEXT_GEOVIEW_VERSION="v0.2.2"
ENV CKANEXT_GEOVIEW_VERSION=${CKANEXT_GEOVIEW_VERSION}

RUN set -ex && \
    curl -o /wheels/ckanext-geoview-dev-requirements.txt \
        https://raw.githubusercontent.com/ckan/ckanext-geoview/${CKANEXT_GEOVIEW_VERSION}/dev-requirements.txt && \
    pip install -r /wheels/ckanext-geoview-dev-requirements.txt && \
    pip wheel --wheel-dir=/wheels git+https://github.com/ckan/ckanext-geoview.git@${CKANEXT_GEOVIEW_VERSION}#egg=ckanext-geoview

# ckanext-datesearch ##########################################################
ARG CKANEXT_DATESEARCH_VERSION="1.1.0"
ENV CKANEXT_DATESEARCH_VERSION=${CKANEXT_DATESEARCH_VERSION}

RUN set -ex && \
  pip wheel --wheel-dir=/wheels git+https://github.com/MarijaKnezevic/ckanext-datesearch.git@${CKANEXT_DATESEARCH_VERSION}#egg=ckanext-datesearch

# ckanext-theme-sddi #############################################################
ARG CKANEXT_THEME_SDDI_VERSION="v3.7.0"
ENV CKANEXT_THEME_SDDI_VERSION=${CKANEXT_THEME_SDDI_VERSION}
ENV CKANEXT_THEME_SDDI_GITHUB_URL="https://github.com/charlotte54071/ckanext-theme-sddi"

RUN set -ex && \
    curl -o /wheels/ckanext-theme-sddi-dev-requirements.txt \
        ${CKANEXT_THEME_SDDI_GITHUB_URL}/raw/${CKANEXT_THEME_SDDI_VERSION}/requirements.txt && \
    pip install -r /wheels/ckanext-theme-sddi-dev-requirements.txt && \
    pip wheel --wheel-dir=/wheels \
        git+${CKANEXT_THEME_SDDI_GITHUB_URL}.git@${CKANEXT_THEME_SDDI_VERSION}#egg=ckanext-theme-sddi

# ckanext-relation ############################################################
ARG CKANEXT_RELATION_VERSION="1.1.0"
ENV CKANEXT_RELATION_VERSION=${CKANEXT_RELATION_VERSION}

RUN set -ex && \
  pip wheel --wheel-dir=/wheels \
    git+https://github.com/tum-gis/ckanext-relation-sddi.git@${CKANEXT_RELATION_VERSION}#egg=ckanext-relation && \
  pip wheel --wheel-dir=/wheels -r \
    https://raw.githubusercontent.com/tum-gis/ckanext-relation-sddi/${CKANEXT_RELATION_VERSION}/requirements.txt && \
  curl -o /wheels/ckanext-relation.txt \
    https://raw.githubusercontent.com/tum-gis/ckanext-relation-sddi/${CKANEXT_RELATION_VERSION}/requirements.txt && \
  ls -lah /wheels

# ckanext-dcat ##########################################################
ARG CKANEXT_DCAT_VERSION="v1.5.1"
ENV CKANEXT_DCAT_VERSION=${CKANEXT_DCAT_VERSION}
ENV CKANEXT_DCAT_GITHUB_URL="https://github.com/ckan/ckanext-dcat"

RUN set -ex && \
    curl -o /wheels/ckanext-dcat-requirements.txt \
        https://raw.githubusercontent.com/ckan/ckanext-dcat/${CKANEXT_DCAT_VERSION}/requirements.txt && \
    pip install -r /wheels/ckanext-dcat-requirements.txt && \
    pip wheel --wheel-dir=/wheels \
        git+${CKANEXT_DCAT_GITHUB_URL}.git@${CKANEXT_DCAT_VERSION}#egg=ckanext-dcat

# ckanext-spatial #############################################################
ENV CKANEXT_SPATIAL_GITHUB_URL="https://github.com/ckan/ckanext-spatial"
ENV CKANEXT_SPATIAL_VERSION="v2.2.0"

RUN set -ex && \
  curl -o /wheels/ckanext-spatial-requirements.txt \
    https://raw.githubusercontent.com/ckan/ckanext-spatial/${CKANEXT_SPATIAL_VERSION}/requirements-py2.txt && \
  pip wheel --wheel-dir=/wheels \
    git+${CKANEXT_SPATIAL_GITHUB_URL}.git@${CKANEXT_SPATIAL_VERSION}#egg=ckanext-spatial



###############################################################################
# Runtime stage
###############################################################################
FROM ckan/ckan-base:${CKAN_VERSION_RUNTIME_STAGE} as runtime

ENV CKAN__PLUGINS "envvars image_view text_view webpage_view datastore \
  tracking \
  hierarchy_display hierarchy_form \
  relation \
  spatial_metadata spatial_query \
  datesearch \
  scheme_sddi \
  theme_sddi \
  scheming_datasets \
  geo_view geojson_view wmts_view shp_view  \
  heroslideradmin  \
  dcat dcat_json_interface chat"

USER root

# Copy python wheels from build stage
COPY --from=extbuild /wheels ${APP_DIR}/ext_wheels

# ckanext-envvars ############################################################
RUN set -ex && \
  pip install --no-index --find-links=${APP_DIR}/ext_wheels ckanext-envvars

# ckanext-hierarchy ###########################################################
RUN set -ex && \
  pip install --find-links=${APP_DIR}/ext_wheels -r ${APP_DIR}/ext_wheels/ckanext-hierarchy.txt && \
  pip install --no-index --find-links=${APP_DIR}/ext_wheels ckanext-hierarchy

# ckanext-scheming ############################################################
RUN set -ex && \
  pip install --no-index --find-links=${APP_DIR}/ext_wheels ckanext-scheming

# ckanext-geoview #############################################################
RUN set -ex && \
  pip install --no-index --find-links=${APP_DIR}/ext_wheels ckanext-geoview

# ckanext-datesearch ##########################################################
RUN set -ex && \
  pip install --no-index --find-links=${APP_DIR}/ext_wheels ckanext-datesearch

# ckanext-theme-sddi ##########################################################
RUN set -ex && \
pip install --no-index --find-links=${APP_DIR}/ext_wheels ckanext-theme-sddi

# ckanext-relation ############################################################
RUN set -ex && \
  pip install --no-index --find-links=${APP_DIR}/ext_wheels ckanext-relation

# ckanext-heroslideradmin #############################################################
RUN set -ex && \
  pip install -e "git+https://github.com/dathere/ckanext-heroslideradmin.git@4b60e00#egg=ckanext-heroslideradmin"

# ckanext-scheme-sddi ############################################################
RUN set -ex && \
pip install -e "git+https://github.com/charlotte54071/ckanext-scheme-sddi@c5cd32f#egg=ckanext-scheme-sddi"

# ckanext-dcat ##########################################################
RUN set -ex && \
pip install --find-links=${APP_DIR}/ext_wheels -r ${APP_DIR}/ext_wheels/ckanext-dcat-requirements.txt && \
pip install --no-index --find-links=${APP_DIR}/ext_wheels ckanext-dcat

# ckanext-spatial #############################################################
RUN set -ex && \
  pip3 install -e 'git+https://github.com/ckan/ckanext-spatial.git#egg=ckanext-spatial' && \
  pip3 install -r 'https://raw.githubusercontent.com/ckan/ckanext-spatial/master/requirements.txt'

# ckanext-chat ################################################################
RUN set -ex && \
  pip install -e "git+https://github.com/charlotte54071/ckanext-chat.git@b250174#egg=ckanext-chat" && \
  pip install -r "https://raw.githubusercontent.com/charlotte54071/ckanext-chat/main/requirements.txt"

# Configure CKAN settings
RUN set -ex && \
  ckan config-tool "${CKAN_INI}" "ckan.spatial.srid = 4326" && \
  ckan config-tool "${CKAN_INI}" "ckanext.spatial.search_backend = solr-bbox" && \
  ckan config-tool "${CKAN_INI}" "ckanext.spatial.use_postgis_sorting = true" && \
  ckan config-tool "${CKAN_INI}" "ckanext.dcat.enable_content_negotiation = True" && \
  ckan config-tool "${CKAN_INI}" "scheming.dataset_schemas = ckanext.scheme_sddi:sddi_dataset.yaml ckanext.scheme_sddi:sddi_device.yaml ckanext.scheme_sddi:sddi_digital_twin.yaml ckanext.scheme_sddi:sddi_geoobject.yaml ckanext.scheme_sddi:sddi_method.yaml ckanext.scheme_sddi:sddi_online_application.yaml ckanext.scheme_sddi:sddi_online_service.yaml ckanext.scheme_sddi:sddi_project.yaml ckanext.scheme_sddi:sddi_software.yaml" && \
  ckan config-tool "${CKAN_INI}" "scheming.presets = ckanext.scheming:presets.json ckanext.scheme_sddi:sddi_presets.json" && \
  ckan config-tool "${CKAN_INI}" "scheming.dataset_fallback = false" && \
  ckan config-tool "${CKAN_INI}" "ckanext.proxy_connect_timeout = 7200s" && \
  ckan config-tool "${CKAN_INI}" "ckanext.proxy_read_timeout = 7200s" && \
  ckan config-tool "${CKAN_INI}" "ckanext.proxy_send_timeout = 7000s" && \
  ckan config-tool "${CKAN_INI}" "ckanext.send_timeout = 7000s" && \
  ckan config-tool "${CKAN_INI}" "ckanext.chat.schema_aware = true" && \
  ckan config-tool "${CKAN_INI}" "ckanext.chat.supported_schemas = dataset,device,digitaltwin,geoobject,method,onlineapplication,onlineservice,project,software" && \
  ckan config-tool "${CKAN_INI}" "ckanext.chat.schema_context_enhancement = true" && \
  ckan config-tool "${CKAN_INI}" "PERMANENT_SESSION_LIFETIME = 6000" && \
  ckan config-tool "${CKAN_INI}" "ckan.tracking_enabled = true" 


COPY docker-entrypoint.d/ /docker-entrypoint.d/
RUN chmod +x /docker-entrypoint.d/50-chat.sh
#Loading of main categories and organisations
# if is not workig then try manually with ckan -c /srv/app/ckan.ini theme-sddi init_data
#The folder location is /usr/local/lib/python3.10/site-packages/ckanext/theme_sddi
# RUN ckan -c /srv/app/ckan.ini theme-sddi init_data

USER ckan

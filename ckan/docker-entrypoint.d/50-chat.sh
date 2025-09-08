#!/usr/bin/env bash
set -euo pipefail

: "${CKAN_INI:?CKAN_INI not set}"

: "${CKANEXT_CHAT_API_TOKEN:?Missing CKANEXT_CHAT_API_TOKEN}"
: "${CKANEXT_CHAT_COMPLETION_URL:?Missing CKANEXT_CHAT_COMPLETION_URL}"
: "${CKANEXT_CHAT_DEPLOYMENT:?Missing CKANEXT_CHAT_DEPLOYMENT}"
: "${CKANEXT_CHAT_API_VERSION:?Missing CKANEXT_CHAT_API_VERSION}"

echo "[50-chat] Writing chat config to $CKAN_INI ..."

ckan config-tool "$CKAN_INI" \
  "ckanext.chat.schema_aware = true" \
  "ckanext.chat.supported_schemas = dataset,device,digitaltwin,geoobject,method,onlineapplication,onlineservice,project,software" \
  "ckanext.chat.schema_context_enhancement = true" \
  "ckanext.chat.tracking_enabled = true" \
  "ckanext.chat.completion_url = ${CKANEXT_CHAT_COMPLETION_URL}" \
  "ckanext.chat.api_token = ${CKANEXT_CHAT_API_TOKEN}" \
  "ckanext.chat.deployment = ${CKANEXT_CHAT_DEPLOYMENT}" \
  "ckanext.chat.api_version = ${CKANEXT_CHAT_API_VERSION}"

echo "[50-chat] Done."

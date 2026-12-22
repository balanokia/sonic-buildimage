#!/usr/bin/env bash
# Register the container with the SONiC feature framework, then let supervisord's
# dependent-startup chain bring the topovalid processes up.

if [ "${RUNTIME_OWNER}" == "" ]; then
    RUNTIME_OWNER="local"
fi

CTR_SCRIPT="/usr/share/sonic/scripts/container_startup.py"
if test -f ${CTR_SCRIPT}
then
    ${CTR_SCRIPT} -f topovalid -o ${RUNTIME_OWNER} -v ${IMAGE_VERSION}
fi

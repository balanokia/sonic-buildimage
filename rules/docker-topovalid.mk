# Docker image for topovalid (topology assurance)
#
# Opt-in container (INCLUDE_TOPOVALID, default n), modelled on docker-stp and
# docker-lldp.  It reads LLDP neighbor data from APPL_DB (lldp_syncd output) and
# operator intent from CONFIG_DB and writes STATE_DB (verdicts, a leased overlay,
# acknowledgements) plus events.  Only in mode operator-override, after the operator
# acknowledged it, does topovalid-assured also write CONFIG_DB: PORT admin_status
# of ports that fail the identity check and are eligible (no other table).  It never writes
# APPL_DB or ASIC_DB, runs no configuration or shell commands and needs no extra
# capabilities: every write is a Redis write through swsscommon.

DOCKER_TOPOVALID_STEM = docker-topovalid
DOCKER_TOPOVALID = $(DOCKER_TOPOVALID_STEM).gz
DOCKER_TOPOVALID_DBG = $(DOCKER_TOPOVALID_STEM)-$(DBG_IMAGE_MARK).gz

$(DOCKER_TOPOVALID)_PATH = $(DOCKERS_PATH)/$(DOCKER_TOPOVALID_STEM)

$(DOCKER_TOPOVALID)_DEPENDS += $(LIBSWSSCOMMON) $(PYTHON3_SWSSCOMMON)

$(DOCKER_TOPOVALID)_DBG_DEPENDS = $($(DOCKER_CONFIG_ENGINE_TRIXIE)_DBG_DEPENDS)
$(DOCKER_TOPOVALID)_DBG_DEPENDS += $(LIBSWSSCOMMON_DBG)

$(DOCKER_TOPOVALID)_DBG_IMAGE_PACKAGES = $($(DOCKER_CONFIG_ENGINE_TRIXIE)_DBG_IMAGE_PACKAGES)

$(DOCKER_TOPOVALID)_PYTHON_WHEELS += $(TOPOVALID_PY3)
$(DOCKER_TOPOVALID)_LOAD_DOCKERS += $(DOCKER_CONFIG_ENGINE_TRIXIE)

# manifest.json is generated from these variables (rules/functions: generate_manifest)
$(DOCKER_TOPOVALID)_VERSION = 1.0.0
$(DOCKER_TOPOVALID)_PACKAGE_NAME = topovalid
$(DOCKER_TOPOVALID)_SERVICE_REQUIRES = database
$(DOCKER_TOPOVALID)_SERVICE_AFTER = database lldp
# Stop before swss on warm/fast shutdown so no verdict or overlay write races teardown.
$(DOCKER_TOPOVALID)_WARM_SHUTDOWN_BEFORE = swss
$(DOCKER_TOPOVALID)_FAST_SHUTDOWN_BEFORE = swss

ifeq ($(INCLUDE_TOPOVALID), y)
SONIC_DOCKER_IMAGES += $(DOCKER_TOPOVALID)
SONIC_INSTALL_DOCKER_IMAGES += $(DOCKER_TOPOVALID)

SONIC_DOCKER_DBG_IMAGES += $(DOCKER_TOPOVALID_DBG)
SONIC_INSTALL_DOCKER_DBG_IMAGES += $(DOCKER_TOPOVALID_DBG)
endif

$(DOCKER_TOPOVALID)_CONTAINER_NAME = topovalid
# No NET_ADMIN, no host network, not privileged: the container only talks to Redis.
$(DOCKER_TOPOVALID)_RUN_OPT += -t
$(DOCKER_TOPOVALID)_RUN_OPT += -v /etc/sonic:/etc/sonic:ro
$(DOCKER_TOPOVALID)_RUN_OPT += -v /etc/localtime:/etc/localtime:ro

SONIC_TRIXIE_DOCKERS += $(DOCKER_TOPOVALID)
SONIC_TRIXIE_DBG_DOCKERS += $(DOCKER_TOPOVALID_DBG)

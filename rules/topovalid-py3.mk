# sonic-topovalid python3 wheel (in-tree, pattern: rules/sonic_bgpcfgd.mk)

TOPOVALID_PY3 = sonic_topovalid-1.0.0-py3-none-any.whl
$(TOPOVALID_PY3)_SRC_PATH = $(SRC_PATH)/sonic-topovalid
$(TOPOVALID_PY3)_PYTHON_VERSION = 3
$(TOPOVALID_PY3)_DEPENDS += $(SONIC_PY_COMMON_PY3)
$(TOPOVALID_PY3)_DEBS_DEPENDS += $(LIBSWSSCOMMON) $(PYTHON3_SWSSCOMMON)
SONIC_PYTHON_WHEELS += $(TOPOVALID_PY3)

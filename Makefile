export TARGET := iphone:clang:latest:14.0
export ARCHS = arm64 arm64e

INSTALL_TARGET_PROCESSES = SpringBoard

include $(THEOS)/makefiles/common.mk

TWEAK_NAME = HomeBarSiri

HomeBarSiri_FILES = Sources/Tweak.swift Sources/Ivars.swift Sources/Dynamic.swift Sources/Interfaces.swift Sources/Tweak.S
HomeBarSiri_CFLAGS = -fobjc-arc

include $(THEOS_MAKE_PATH)/tweak.mk
SUBPROJECTS += HomeBarSiri_Siri
include $(THEOS_MAKE_PATH)/aggregate.mk
